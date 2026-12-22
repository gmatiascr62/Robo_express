class_name MissionController
extends Node2D
## Builds and runs one mission: house, items, owners, timer, objectives,
## escape and results. Mid-mission progress is never saved: leaving the
## mission (or closing the app) simply discards the current loot.

signal finished(outcome: Dictionary)

enum Phase { LOADING, PLAYING, INVENTORY, PAUSED, FINISHED }

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const STEALABLE_SCENE := preload("res://scenes/objects/stealable.tscn")
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const SHOP_SCENE := "res://scenes/ui/shop.tscn"

## Set before adding to the tree to force a mission/seed (tests).
var mission_id := ""
var seed_value := -1

var mission: Dictionary
var phase: int = Phase.LOADING
var time_left := 0.0
var tracker: ObjectiveTracker
var player: Player
var owners: Array[HouseOwner] = []
var dogs: Array[Dog] = []
var threats: ThreatCoordinator
var darkness: CanvasModulate
var hud: Hud
var house: Dictionary
var entities: Node2D
var rng := RandomNumberGenerator.new()
var last_outcome: Dictionary = {}
var last_report: Dictionary = {}

var _warning_time := 10.0
var _last_warn_second := -1
var _hint_index := 0
var _run_id := ""
var _start_position := Vector2.ZERO
var _leaving := false
var _was_in_exit := false
## Only in the tutorial house.
var tutorial: TutorialDirector


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = false
	if mission_id == "":
		mission_id = GameState.current_mission_id
	mission = GameData.get_mission(mission_id)
	if mission.is_empty():
		push_error("Misión no encontrada: %s" % mission_id)
		return
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	_run_id = "%s-%d-%d" % [mission_id, Time.get_unix_time_from_system(), rng.randi()]
	_warning_time = float(GameData.balance.get("mission", {}).get("warning_time", 10))
	time_left = float(mission.get("time_limit", 60))
	tracker = ObjectiveTracker.new(mission.get("objectives", {}))

	# The navigation map belongs to the viewport's World2D and outlives this scene,
	# so remember its iteration to know when *this* house has been synced.
	var world_map := get_world_2d().navigation_map
	var map_iteration := NavigationServer2D.map_get_iteration_id(world_map)
	house = HouseBuilder.build(mission, self)
	HouseBuilder.bake_navigation(house["region"], house["bounds"])

	entities = Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	add_child(entities)

	var exit := ExitZone.new()
	exit.name = "Exit"
	exit.setup(house["exit_rect"])
	add_child(exit)

	darkness = CanvasModulate.new()
	darkness.color = Color.WHITE
	add_child(darkness)

	_spawn_items()
	_spawn_player()
	threats = ThreatCoordinator.new()
	threats.name = "Threats"
	add_child(threats)
	threats.setup(mission, house, entities, self, player, tracker, rng)
	owners = threats.owners
	dogs = threats.dogs
	threats.player_discovered.connect(_on_discovered)
	threats.player_caught.connect(_on_caught)

	hud = preload("res://scenes/ui/hud.tscn").instantiate()
	add_child(hud)
	hud.bind(player, tracker)
	_connect_hud()
	threats.toast.connect(hud.show_toast)
	threats.alarm_changed.connect(hud.set_alarm)
	threats.lights_changed.connect(_on_lights_changed)
	var relay := InputRelay.new()
	relay.target = self
	add_child(relay)
	hud.show_toast(mission.get("title", ""), Color.WHITE)
	_show_hint(0)
	if mission.get("tutorial", false):
		tutorial = TutorialDirector.new()
		tutorial.name = "Tutorial"
		tutorial.setup(self)
		add_child(tutorial)

	# Let the navigation map sync before owners and dogs start moving.
	set_physics_process(false)
	var map := (house["region"] as NavigationRegion2D).get_navigation_map()
	var guard := 0
	var exit_point: Vector2 = (house["exit_rect"] as Rect2).get_center()
	while guard < 120 and not _navigation_ready(map, map_iteration, exit_point):
		await get_tree().physics_frame
		guard += 1
	await get_tree().physics_frame
	threats.set_active(true)
	set_physics_process(true)
	phase = Phase.PLAYING
	Music.set_state("stealth")


## True once the map holds this house: synced after it was built and able to
## route from the start to the exit.
func _navigation_ready(map: RID, old_iteration: int, exit_point: Vector2) -> bool:
	var it := NavigationServer2D.map_get_iteration_id(map)
	if it == 0 or it == old_iteration:
		return false
	var path := NavigationServer2D.map_get_path(map, _start_position, exit_point, true)
	return path.size() > 0 and path[-1].distance_to(exit_point) < 64.0


# --- Spawning ----------------------------------------------------------------

func _spawn_items() -> void:
	var main_item: String = mission.get("objectives", {}).get("main", {}).get("item", "")
	var steal_range := float(GameData.balance.get("player", {}).get("steal_range", 58))
	for def: Dictionary in mission.get("items", []):
		var spots: Array = def.get("spots", [])
		if spots.is_empty():
			continue
		var id: String = def["id"]
		var is_main := id == main_item
		# Optional items may be absent; the main item always exists.
		if not is_main and rng.randf() > float(def.get("chance", 1.0)):
			continue
		var spot: Array = spots[rng.randi() % spots.size()]
		spawn_stealable(id, HouseBuilder.tile_to_world(spot), is_main, steal_range)


func spawn_stealable(id: String, at: Vector2, is_main: bool, steal_range: float = 58.0) -> Stealable:
	var s: Stealable = STEALABLE_SCENE.instantiate()
	s.setup(id, GameData.get_item(id), is_main, steal_range)
	s.position = at
	entities.add_child(s)
	return s


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.setup(GameData.balance, GameState.backpack_capacity(),
			GameState.speed_multiplier(), GameState.steal_speed_multiplier())
	player.position = HouseBuilder.tile_to_world(mission.get("player_start", [1, 1]))
	_start_position = player.position
	entities.add_child(player)
	player.item_stolen.connect(_on_item_stolen)
	player.steal_blocked.connect(func(msg: String) -> void:
		Sfx.play("full")
		hud.show_toast(msg, UiTheme.RED))
	player.pinned.connect(func() -> void:
		tracker.pinned = true
		hud.show_toast("¡El perro te agarró!", UiTheme.RED))

	var cam := Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	var b: Rect2 = house["bounds"]
	cam.limit_left = int(b.position.x)
	cam.limit_top = int(b.position.y)
	cam.limit_right = int(b.end.x)
	cam.limit_bottom = int(b.end.y)
	# Zoom so that a small house is not dwarfed on wide screens.
	var view := get_viewport_rect().size
	var fit := maxf(view.x / b.size.x, view.y / b.size.y)
	var z := clampf(maxf(1.0, fit), 1.0, 1.3)
	cam.zoom = Vector2(z, z)
	player.add_child(cam)


func _connect_hud() -> void:
	hud.action_pressed.connect(request_action)
	hud.inventory_requested.connect(open_inventory)
	hud.inventory_closed.connect(_close_inventory)
	hud.drop_requested.connect(drop_item)
	hud.pause_requested.connect(pause)
	hud.resume_requested.connect(resume)
	hud.restart_requested.connect(func() -> void: _after_results(restart))
	hud.menu_requested.connect(go_to_menu)
	hud.continue_requested.connect(func() -> void: _after_results(_continue))
	hud.shop_requested.connect(func() -> void: _after_results(go_to.bind(SHOP_SCENE)))


# --- Loop --------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if phase != Phase.PLAYING:
		return
	time_left -= delta
	var warn := time_left <= _warning_time
	hud.set_time(time_left, warn)
	if warn and int(ceil(time_left)) != _last_warn_second:
		_last_warn_second = int(ceil(time_left))
		Sfx.play("warn")
	if time_left <= 0.0:
		time_left = 0.0
		finish("time_up")
		return
	_check_auto_escape()
	if phase != Phase.PLAYING:
		return
	hud.set_action(context_action())
	if _hint_index == 0 and player.global_position.distance_to(_start_position) > 180.0:
		_show_hint(1)


## Reaching the front door with the main item escapes right away. Without it,
## the ESCAPAR button stays available to leave anyway (no stars).
func _check_auto_escape() -> void:
	var in_exit := player.in_exit_zone and not player.is_hidden and player.pinned_time <= 0.0
	var entered := in_exit and not _was_in_exit
	_was_in_exit = in_exit
	if not in_exit:
		return
	if tutorial != null and not tutorial.allows_auto_escape():
		return
	if tracker.main_done(player.inventory):
		finish("escaped")
	elif entered:
		hud.show_toast(Loc.t("Te falta: %s. Tocá ESCAPAR para irte igual") % Loc.t(_main_item_name()), UiTheme.YELLOW)


func _main_item_name() -> String:
	var id: String = mission.get("objectives", {}).get("main", {}).get("item", "")
	return GameData.get_item(id).get("name", id)


## Called by InputRelay, which keeps receiving input while the tree is paused.
func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if phase == Phase.PLAYING:
			pause()
		elif phase == Phase.PAUSED:
			resume()
		elif phase == Phase.INVENTORY:
			_close_inventory()
	elif event.is_action_pressed("inventory"):
		if phase == Phase.PLAYING:
			open_inventory()
		elif phase == Phase.INVENTORY:
			_close_inventory()
	elif event.is_action_pressed("action") and phase == Phase.PLAYING:
		request_action()


func _notification(what: int) -> void:
	# Pause when the app goes to background or Android "back" is pressed.
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST]:
		if phase == Phase.PLAYING:
			pause()


class InputRelay extends Node:
	var target: MissionController

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _unhandled_input(event: InputEvent) -> void:
		target.handle_input(event)


func is_chase_active() -> bool:
	return threats.any_chase()


## The contextual button: SALIR (leave hiding) > ESCAPAR (front door) > OCULTAR.
func context_action() -> String:
	if player.is_hidden:
		return "SALIR"
	if player.pinned_time > 0.0:
		return ""
	if player.in_exit_zone:
		return "ESCAPAR"
	if player.can_hide():
		return "OCULTAR"
	return ""


func request_action() -> void:
	if phase != Phase.PLAYING:
		return
	match context_action():
		"SALIR":
			player.leave_hiding()
		"ESCAPAR":
			request_escape()
		"OCULTAR":
			player.hide_in(player.nearest_hiding_spot())


func _on_lights_changed(dark: bool) -> void:
	var tw := create_tween()
	tw.tween_property(darkness, "color", Color(0.32, 0.32, 0.5) if dark else Color.WHITE, 0.4)


# --- Player intents -------------------------------------------------------------

func open_inventory() -> void:
	if phase != Phase.PLAYING:
		return
	if is_chase_active():
		hud.show_toast("¡No hay tiempo! Te están persiguiendo", UiTheme.RED)
		return
	phase = Phase.INVENTORY
	get_tree().paused = true
	hud.open_inventory()


func _close_inventory() -> void:
	hud.close_modal()
	if phase == Phase.INVENTORY:
		phase = Phase.PLAYING
		get_tree().paused = false


func drop_item(index: int) -> void:
	var e := player.inventory.remove_at(index)
	if e.is_empty():
		return
	Sfx.play("drop")
	# Dropped items stay on the floor (and can be picked up again).
	var s := spawn_stealable(e["item_id"], player.global_position + Vector2(0, 30), e["is_main"])
	s.call_deferred("set_progress", 0.0)
	hud.refresh_status()
	if phase == Phase.INVENTORY:
		hud.open_inventory()


func pause() -> void:
	if phase != Phase.PLAYING:
		return
	phase = Phase.PAUSED
	get_tree().paused = true
	hud.open_pause()


func resume() -> void:
	if phase != Phase.PAUSED:
		return
	hud.close_modal()
	phase = Phase.PLAYING
	get_tree().paused = false


func request_escape() -> void:
	if phase != Phase.PLAYING or not player.in_exit_zone:
		return
	if tracker.main_done(player.inventory):
		finish("escaped")
		return
	get_tree().paused = true
	phase = Phase.PAUSED
	hud.confirm("¿Escapar sin el objetivo principal?\nVendés el botín, pero no ganás estrellas.",
			"ESCAPAR", "SEGUIR", func() -> void:
				phase = Phase.PLAYING
				get_tree().paused = false
				finish("escaped"))
	# If the player cancels, the confirm closes; restore play.
	_wait_confirm_cancel()


func _wait_confirm_cancel() -> void:
	while hud.has_modal() and phase == Phase.PAUSED:
		await get_tree().process_frame
	if phase == Phase.PAUSED:
		phase = Phase.PLAYING
		get_tree().paused = false


# --- Events ----------------------------------------------------------------------

func _on_item_stolen(entry: Dictionary) -> void:
	hud.fly_loot(player.global_position + Vector2(0, -30), entry)
	hud.refresh_status()
	if entry["is_main"] and tutorial == null:
		hud.show_toast("¡Objetivo conseguido! Volvé a la puerta", UiTheme.GREEN.lightened(0.3))
		_show_hint(2)


func _on_discovered() -> void:
	tracker.discovered = true
	player.react_scared()
	hud.show_toast("¡TE DESCUBRIERON!", UiTheme.RED)
	hud.refresh_status()


func _on_caught() -> void:
	if phase != Phase.PLAYING:
		return
	tracker.caught = true
	finish("caught")


## Tutorial hints (only until the first mission is completed):
## 0 = how to move, 1 = how to steal (after moving away from the door),
## 2 = how to escape (after stealing the main item).
func _show_hint(index: int) -> void:
	if mission.get("tutorial", false):
		return
	var hints: Array = mission.get("hints", [])
	if index < _hint_index:
		return
	_hint_index = index
	# Hints teach each mission's new mechanic until its main objective is done once.
	if GameState.mission_stars(mission_id)[0] or index >= hints.size():
		hud.show_hint("")
		return
	hud.show_hint(hints[index])


# --- End of mission ------------------------------------------------------------

## reason: "escaped", "caught" or "time_up". Safe to call more than once.
func finish(reason: String) -> void:
	if phase == Phase.FINISHED:
		return
	phase = Phase.FINISHED
	var escaped := reason == "escaped"
	var inv := player.inventory
	last_outcome = {
		"run_id": _run_id,
		"reason": reason,
		"escaped": escaped,
		"caught": reason == "caught",
		"main_done": escaped and tracker.main_done(inv),
		"secondary": tracker.secondary_results(inv),
		"loot_value": inv.total_value() if escaped else 0,
		"time_left": time_left,
		"practice": GameData.is_practice(mission_id),
		"tutorial": mission.get("tutorial", false),
	}
	threats.freeze_all()
	Music.stop()
	if escaped:
		player.celebrate()
		Sfx.play("win")
	elif reason == "caught":
		player.set_caught()
		Sfx.play("caught")
	else:
		player.controls_enabled = false
		Sfx.play("lose")
	if escaped and last_outcome["main_done"] and not GameState.data["tutorial"]["completed"]:
		GameState.data["tutorial"]["completed"] = true
	if not GameData.is_practice(mission_id):
		AdManager.on_mission_finished()
	last_report = GameState.apply_mission_result(mission, last_outcome)
	finished.emit(last_outcome)
	var status := tracker.status(inv)
	await get_tree().create_timer(0.9).timeout
	get_tree().paused = true
	var next := _next_mission()
	var ad_reward := 0 if last_outcome["practice"] else AdManager.reward_for(mission.get("neighborhood", ""))
	hud.show_results(last_outcome, last_report, status, next != "" and GameState.is_mission_playable(next), ad_reward)


## Leaving the results screen is the only moment an interstitial may appear
## (AdManager decides; with no ad loaded it continues immediately).
func _after_results(then: Callable) -> void:
	if _leaving:
		return
	_leaving = true
	if phase == Phase.FINISHED:
		AdManager.maybe_show_interstitial(then)
	else:
		then.call()


func restart() -> void:
	Music.stop(0.2)
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	go_to(MENU_SCENE)


func go_to(scene: String) -> void:
	Music.stop(0.3)
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)


## The tutorial leads to the first mission (its "next" field).
func _next_mission() -> String:
	if mission.has("next"):
		return String(mission["next"])
	return GameData.next_mission_id(mission_id)


func _continue() -> void:
	var next := _next_mission()
	if next != "" and GameState.is_mission_playable(next):
		GameState.current_mission_id = next
		restart()
	else:
		go_to_menu()
