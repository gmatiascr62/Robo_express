extends Node
## Captures reference screenshots of key screens (needs a real renderer):
##   xvfb-run godot --path . --rendering-driver opengl3 res://tests/tools/screenshots.tscn
## Output folder: env SHOT_DIR (default user://screenshots).

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
var out_dir := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	out_dir = OS.get_environment("SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://screenshots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	SaveManager.save_path = "user://shots_save.json"
	SaveManager.delete_all()
	GameState.data = SaveSchema.default_data()
	# SHOT_LANG=en|es forces the language (default: Spanish, as in the store).
	GameState.data["settings"]["language"] = OS.get_environment("SHOT_LANG") if OS.get_environment("SHOT_LANG") != "" else "es"
	Lang.apply()
	if OS.get_environment("SHOT_MISSIONS") != "":
		# SHOT_MISSIONS=m11,m12: only the start of those missions.
		await _mission_starts(OS.get_environment("SHOT_MISSIONS").split(","), 60)
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "tutorial":
		await _tutorial_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "store":
		await _store_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "fps":
		GameState.data["settings"]["show_fps"] = true
		FpsOverlay.apply()
		var settings: Control = load("res://scenes/ui/settings.tscn").instantiate()
		add_child(settings)
		await _wait(1.2)
		await _shot("88_settings_fps")
		settings.queue_free()
		await _mission_starts(["m50"], 89)
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "backpack":
		await _backpack_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "characters":
		await _character_sheet()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "exclusivo":
		await _exclusivo_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "residencial":
		await _residencial_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "phase5":
		await _phase5_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "phase4":
		await _phase4_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOT_ONLY") == "phase3":
		await _phase3_shots()
		get_tree().quit()
		return

	var menu: Control = load("res://scenes/ui/main_menu.tscn").instantiate()
	add_child(menu)
	await _shot("01_menu")
	menu.queue_free()

	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m01"
	m.seed_value = 7
	add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	await _wait(0.6)
	await _shot("02_start")

	m.hud.drive_player_input = false
	var watch: Stealable
	for n in m.entities.get_children():
		if n is Stealable and n.item_id == "gold_watch":
			watch = n
	m.player.global_position = watch.global_position + Vector2(0, 30)
	await _wait(0.8)
	await _shot("03_stealing")

	await _wait(1.0)
	var o: HouseOwner = m.owners[0]
	m.player.global_position = HouseBuilder.tile_to_world([12.0, 4.6])
	m.player.touch_vector = Vector2(0.3, 0)
	await _wait(0.4)
	m.player.touch_vector = Vector2.ZERO
	await _shot("04_sleeping_owner")

	o._set_suspicious(m.player.global_position)
	await _wait(0.5)
	await _shot("05_suspicious")
	o._start_chase()
	m.player.touch_vector = Vector2(0, 1)
	m.player.touch_run = true
	await _wait(0.5)
	await _shot("06_chase")
	m.player.touch_run = false
	m.player.touch_vector = Vector2.ZERO

	o.freeze()
	o.state = HouseOwner.State.ROUTINE
	m.open_inventory()
	await _wait(0.3)
	await _shot("07_inventory")
	m._close_inventory()

	m.player.global_position = HouseBuilder.tile_to_world([10.9, 10.6])
	await _wait(0.3)
	await _shot("08_exit")
	m.request_escape()
	await _wait(1.6)
	await _shot("09_results")
	get_tree().paused = false
	m.queue_free()
	await get_tree().process_frame
	await _phase2_shots()
	await _phase3_shots()
	get_tree().quit()


func _phase2_shots() -> void:
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "dev_playground"
	m.seed_value = 3
	add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	m.hud.drive_player_input = false
	m.threats.events.schedule.clear()
	var o: HouseOwner = m.threats.owners[0]
	o.set_physics_process(false)
	for d in m.threats.dogs:
		d.set_physics_process(false)
	# Hidden in the bedroom wardrobe, door open.
	m.player.global_position = HouseBuilder.tile_to_world([6.0, 2.6])
	await _wait(0.4)
	m.request_action()
	await _wait(0.5)
	await _shot("10_hidden")
	m.request_action()
	# Hallway camera detecting (yellow), then alarm.
	m.player.global_position = HouseBuilder.tile_to_world([24.5, 8.5])
	await _wait(1.1)
	await _shot("11_camera_detecting")
	await _wait(1.4)
	await _shot("12_alarm")
	m.player.global_position = HouseBuilder.tile_to_world([13.5, 9.2])
	m.threats.alarm.time_left = 0.01
	await _wait(0.3)
	# Barking dog in the kitchen.
	var barker: Dog
	for d in m.threats.dogs:
		if d.kind == "barker":
			barker = d
	barker.set_physics_process(true)
	barker.global_position = HouseBuilder.tile_to_world([21.0, 4.5])
	barker.facing = Vector2.RIGHT
	m.player.global_position = HouseBuilder.tile_to_world([24.0, 6.2])
	await _wait(1.0)
	await _shot("13_dog_barking")
	# Power cut.
	m.player.global_position = HouseBuilder.tile_to_world([13.5, 5.2])
	m.threats._on_event_started("power_cut")
	await _wait(0.6)
	await _shot("14_power_cut")
	get_tree().paused = false
	m.queue_free()


func _phase3_shots() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 2350
	GameState.data["mission_stars"]["m01"] = [true, true, false]
	GameState.data["mission_stars"]["m02"] = [true, false, false]
	GameState.data["unlocked_missions"] = ["m01", "m02", "m03"]
	GameState.data["upgrades"]["backpack"] = 1
	for pair: Array in [["15_menu_progress", "res://scenes/ui/main_menu.tscn"],
			["16_neighborhoods", "res://scenes/ui/neighborhoods.tscn"],
			["18_shop", "res://scenes/ui/shop.tscn"],
			["19_settings", "res://scenes/ui/settings.tscn"]]:
		var screen: Control = load(pair[1]).instantiate()
		add_child(screen)
		await _wait(0.3)
		await _shot(pair[0])
		if pair[0] == "16_neighborhoods":
			screen.open_briefing("m03")
			await _wait(0.2)
			await _shot("17_briefing")
		screen.queue_free()
		await get_tree().process_frame
	var n := 20
	for id: String in ["m02", "m03", "m04", "m05"]:
		var m: MissionController = MISSION_SCENE.instantiate()
		m.mission_id = id
		m.seed_value = 5
		add_child(m)
		while m.phase != MissionController.Phase.PLAYING:
			await get_tree().process_frame
		await _wait(0.8)
		await _shot("%d_%s_start" % [n, id])
		n += 1
		get_tree().paused = false
		m.queue_free()
		await get_tree().process_frame


func _phase5_shots() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 5400
	var ids := ["m01", "m02", "m03", "m04", "m05", "m06", "m07"]
	GameState.data["unlocked_missions"] = ids
	for id: String in ids.slice(0, 6):
		GameState.data["mission_stars"][id] = [true, id < "m04", false]
	var hoods: Control = load("res://scenes/ui/neighborhoods.tscn").instantiate()
	add_child(hoods)
	await _wait(0.3)
	await _shot("40_neighborhoods_10")
	hoods.open_briefing("m07")
	await _wait(0.2)
	await _shot("41_briefing_m07")
	hoods.queue_free()
	await get_tree().process_frame
	var settings: Control = load("res://scenes/ui/settings.tscn").instantiate()
	add_child(settings)
	await _wait(0.3)
	await _shot("47_settings")
	settings._show_credits()
	await _wait(0.2)
	await _shot("48_credits")
	settings.queue_free()
	await get_tree().process_frame
	await _mission_starts(["m06", "m07", "m08", "m09", "m10"], 42)


func _residencial_shots() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 9800
	var ids := []
	for i in range(1, 15):
		ids.append("m%02d" % i)
	GameState.data["unlocked_missions"] = ids
	for id: String in ids.slice(0, 13):
		GameState.data["mission_stars"][id] = [true, true, id < "m08"]
	var hoods: Control = load("res://scenes/ui/neighborhoods.tscn").instantiate()
	add_child(hoods)
	await _wait(0.5)
	await _shot("75_residencial")
	hoods._scroll.scroll_vertical = 10000
	await _wait(0.3)
	await _shot("76_residencial_scrolled")
	hoods.queue_free()
	await get_tree().process_frame


## The HUD backpack empty, with some loot, almost full and full, plus loot in flight.
func _backpack_shots() -> void:
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m04"
	m.seed_value = 5
	add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	await _wait(0.5)
	await _shot("90_bag_empty")
	var items: Dictionary = GameData.items
	var fill := [["watch", "phone", "necklace"], ["notebook", "painting"], ["diamond", "console"]]
	var n := 91
	for group: Array in fill:
		for id: String in group:
			var e := Inventory.make_entry(id, items[id], false)
			if m.player.inventory.used_slots() + int(e["slots"]) <= m.player.inventory.capacity:
				m.player.inventory.add(e)
				m.hud.fly_loot(m.player.global_position + Vector2(0, -30), e)
		m.hud.refresh_status()
		await _wait(0.35)
		await _shot("%d_bag_flying" % n)
		await _wait(1.2)
		await _shot("%d_bag_%d" % [n, m.player.inventory.used_slots()])
		n += 1
	get_tree().paused = false
	m.queue_free()
	await get_tree().process_frame


## Sheet of every owner, the thief in each animation and the three dog types.
func _character_sheet() -> void:
	var bg := ColorRect.new()
	bg.color = Color("d9a066")
	bg.size = Vector2(1280, 720)
	add_child(bg)
	var root := Node2D.new()
	add_child(root)
	var owners: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))["owners"]
	var dogs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))["dogs"]
	var i := 0
	for id: String in owners:
		var v := CharacterVisual.new()
		v.is_thief = false
		v.set_look(owners[id].get("look", {}))
		v.position = Vector2(50 + (i % 13) * 96, 80 + (i / 13) * 110)
		v.scale = Vector2(1.5, 1.5)
		v.facing = [CharacterVisual.Facing.DOWN, CharacterVisual.Facing.RIGHT][i % 2]
		v.anim = [&"idle", &"walk", &"look", &"run"][i % 4]
		root.add_child(v)
		i += 1
	var anims := [&"idle", &"walk", &"sneak", &"run", &"steal", &"caught", &"celebrate", &"scared", &"tired"]
	for k in anims.size():
		var v := CharacterVisual.new()
		v.position = Vector2(50 + k * 96, 330)
		v.scale = Vector2(1.5, 1.5)
		v.facing = [CharacterVisual.Facing.DOWN, CharacterVisual.Facing.RIGHT, CharacterVisual.Facing.LEFT, CharacterVisual.Facing.UP][k % 4]
		v.anim = anims[k]
		root.add_child(v)
	var sleeper := CharacterVisual.new()
	sleeper.is_thief = false
	sleeper.set_look(owners["don_roberto"]["look"])
	sleeper.position = Vector2(50 + 9 * 96 + 30, 330)
	sleeper.scale = Vector2(1.5, 1.5)
	sleeper.anim = &"sleep"
	root.add_child(sleeper)
	var dog_anims := [&"idle", &"walk", &"run", &"bark", &"sit", &"sleep"]
	var row := 0
	for kind: String in dogs:
		for k in dog_anims.size():
			var d := DogVisual.new()
			d.set_coat(dogs[kind].get("look", {}))
			d.position = Vector2(70 + k * 130 + (0 if row < 2 else 0), 450 + row * 95)
			d.scale = Vector2(1.6, 1.6)
			d.anim = dog_anims[k]
			d.facing_left = k == 2
			d.facing_up = k == 4 and row == 1
			root.add_child(d)
		row += 1
	await _wait(0.6)
	await _shot("98_characters")


func _exclusivo_shots() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 24500
	var ids := []
	for i in range(1, 30):
		ids.append("m%02d" % i)
	GameState.data["unlocked_missions"] = ids
	for id: String in ids.slice(0, 28):
		GameState.data["mission_stars"][id] = [true, true, id < "m20"]
	var hoods: Control = load("res://scenes/ui/neighborhoods.tscn").instantiate()
	add_child(hoods)
	await _wait(0.5)
	await _shot("95_exclusivo")
	hoods._scroll.scroll_vertical = 100000
	await _wait(0.3)
	await _shot("96_exclusivo_bottom")
	hoods.open_briefing("m29")
	await _wait(0.2)
	await _shot("97_briefing_m29")
	hoods.queue_free()
	await get_tree().process_frame


func _mission_starts(ids: Array, first: int) -> void:
	var n := first
	for id: String in ids:
		var m: MissionController = MISSION_SCENE.instantiate()
		m.mission_id = id
		m.seed_value = 5
		add_child(m)
		while m.phase != MissionController.Phase.PLAYING:
			await get_tree().process_frame
		await _wait(0.8)
		await _shot("%d_%s_start" % [n, id])
		n += 1
		get_tree().paused = false
		m.queue_free()
		await get_tree().process_frame


func _phase4_shots() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 1200
	await _wait(1.0)
	var shop: Control = load("res://scenes/ui/shop.tscn").instantiate()
	add_child(shop)
	await _wait(0.4)
	await _shot("30_shop_rewarded_offer")
	shop.queue_free()
	await get_tree().process_frame
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m01"
	m.seed_value = 7
	add_child(m)
	get_tree().current_scene = m
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	m.hud.drive_player_input = false
	m.finish("caught")
	await _wait(1.6)
	await _shot("31_results_rewarded_offer")
	AdManager.show_rewarded("results", 250, func(_g: bool, _a: int) -> void: pass)
	await _wait(1.0)
	await _shot("32_simulated_rewarded_ad")
	await _wait(5.0)
	await _shot("33_simulated_rewarded_done")
	get_tree().current_scene = null
	get_tree().paused = false
	m.queue_free()


# --- Google Play screenshots (SHOT_ONLY=store, best at --resolution 1920x1080) ---

func _store_mission(id: String) -> MissionController:
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = id
	m.seed_value = 5
	add_child(m)
	get_tree().current_scene = m
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	m.hud.drive_player_input = false
	m._hint_index = 99
	m.hud.show_hint("")
	if m.hud._toast_tween:
		m.hud._toast_tween.kill()
	m.hud.toast.text = ""
	return m


func _store_end(m: MissionController) -> void:
	get_tree().current_scene = null
	get_tree().paused = false
	m.queue_free()
	await get_tree().process_frame


## Center of the walkable tile closest to `tile` (no wall, no furniture).
func _floor(m: MissionController, tile: Vector2) -> Vector2:
	var layout: Array = m.mission["layout"]
	var best := Vector2.ZERO
	var best_d := INF
	for y in layout.size():
		for x in (layout[y] as String).length():
			if (layout[y] as String)[x] == "#":
				continue
			var blocked := false
			for f: Dictionary in m.mission["furniture"]:
				var r: Array = f["rect"]
				if x >= r[0] and x < r[0] + r[2] and y >= r[1] and y < r[1] + r[3]:
					blocked = true
			var d := Vector2(x + 0.5, y + 0.5).distance_to(tile)
			if not blocked and d < best_d:
				best_d = d
				best = Vector2(x + 0.5, y + 0.5)
	return best * Layers.TILE


func _main_item(m: MissionController) -> Stealable:
	for n in m.entities.get_children():
		if n is Stealable and n.is_main:
			return n
	return null


func _pose_owner(o: HouseOwner, at: Vector2, face: Vector2, anim: StringName = &"idle") -> void:
	o.freeze()
	o.global_position = at
	o.facing = face.normalized()
	o._update_cone()
	o.visual.set_facing_from_vector(face)
	o.visual.anim = anim


func _pose_dog(d: Dog, at: Vector2, face: Vector2, state: int) -> void:
	d.freeze()
	d.global_position = at
	d.facing = face.normalized()
	d.state = state
	d._update_cone()
	d._update_visual()


func _tutorial_shots() -> void:
	GameState.data = SaveSchema.default_data()
	var menu: Control = load("res://scenes/ui/main_menu.tscn").instantiate()
	add_child(menu)
	await _wait(0.6)
	await _shot("t00_menu")
	menu.queue_free()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "tutorial"
	m.seed_value = 3
	add_child(m)
	get_tree().current_scene = m
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().process_frame
	m.hud.drive_player_input = false
	await _wait(1.0)
	await _shot("t01_move")
	var phone := _main_or_extra(m, false)
	m.player.global_position = phone.global_position + Vector2(0, 90)
	await _wait(0.4)
	await _shot("t02_steal")
	m.player.global_position = phone.global_position + Vector2(0, 20)
	await _wait(2.5)
	await _shot("t03_backpack")
	m.open_inventory()
	await _wait(0.3)
	m._close_inventory()
	await _wait(0.4)
	var watch := _main_or_extra(m, true)
	m.player.global_position = watch.global_position + Vector2(-60, 70)
	await _wait(0.6)
	await _shot("t04_main")
	m.player.global_position = watch.global_position + Vector2(0, 20)
	while m.tutorial.current_id() != "hide":
		await get_tree().process_frame
	await _wait(0.5)
	await _shot("t05_hide")
	var spot: HidingSpot = m.house["hiding_spots"][0]
	m.player.global_position = spot.global_position + Vector2(0, -50)
	await _wait(0.3)
	m.request_action()
	await _wait(3.5)
	await _shot("t06_wait")
	while m.tutorial.current_id() != "leave":
		await get_tree().process_frame
	m.request_action()
	await _wait(0.5)
	await _shot("t07_escape")
	m.player.global_position = (m.house["exit_rect"] as Rect2).get_center()
	await _wait(2.0)
	await _shot("t08_results")
	get_tree().current_scene = null
	get_tree().paused = false
	m.queue_free()


func _main_or_extra(m: MissionController, main: bool) -> Stealable:
	for n in m.entities.get_children():
		if n is Stealable and n.is_main == main:
			return n
	return null


func _store_shots() -> void:
	# 1. Stealing the crown in a mansion while the owner looks the other way.
	var m := await _store_mission("m26")
	var item := _main_item(m)
	var tile := item.global_position / Layers.TILE
	m.threats.set_active(false)
	m.player.global_position = item.global_position + Vector2(40, 36)
	var o: HouseOwner = m.owners[0]
	_pose_owner(o, _floor(m, tile + Vector2(-5, 2)), Vector2.LEFT)
	for d: Dog in m.dogs:
		d.freeze()
	await _wait(1.4)
	await _shot("s01_stealing")
	await _store_end(m)

	# 2. Hiding in a wardrobe while the butler checks the room.
	m = await _store_mission("m28")
	m.threats.set_active(false)
	var spot: HidingSpot = m.house["hiding_spots"][0]
	var best := INF
	for hs: HidingSpot in m.house["hiding_spots"]:
		var dd := hs.global_position.distance_to(m.player.global_position)
		if dd < best:
			best = dd
			spot = hs
	m.player.global_position = spot.global_position + Vector2(0, 50)
	await _wait(0.2)
	m.player.hide_in(spot)
	var ernesto: HouseOwner = m.owners[1]
	var stile := spot.global_position / Layers.TILE
	var at := _floor(m, stile + Vector2(1.5, -2.5))
	_pose_owner(ernesto, at, spot.global_position - at, &"look")
	ernesto._set_suspicious(spot.global_position)
	ernesto.freeze()
	await _wait(1.0)
	await _shot("s02_hiding")
	await _store_end(m)

	# 3. Chase: the owner and the doberman after the thief, loot in the bag.
	m = await _store_mission("m21")
	var mauro: HouseOwner = m.owners[0]
	var dog: Dog = m.dogs[0]
	var start := m.player.global_position / Layers.TILE
	m.player.global_position = _floor(m, start + Vector2(0, -4))
	var e := Inventory.make_entry("trophy", GameData.items["trophy"], true)
	m.player.inventory.add(e)
	m.hud.refresh_status()
	mauro.global_position = m.player.global_position + Vector2(-260, -10)
	dog.global_position = m.player.global_position + Vector2(-170, 20)
	mauro._start_chase()
	dog._set_state(Dog.State.CHASE)
	m.player.touch_vector = Vector2(1, 0.15)
	m.player.touch_run = true
	await _wait(0.45)
	m.threats.freeze_all()
	await _shot("s03_chase")
	await _store_end(m)

	# 4. Three dogs, three breeds.
	m = await _store_mission("m43")
	m.threats.set_active(false)
	for ow: HouseOwner in m.owners:
		ow.global_position = Vector2(-5000, -5000)
	var p0 := m.player.global_position / Layers.TILE + Vector2(0, -3)
	m.player.global_position = _floor(m, p0)
	var poses := [[Vector2(-4, -1), Vector2.RIGHT, Dog.State.SLEEP], [Vector2(4, -1), Vector2.LEFT, Dog.State.BARK], [Vector2(3, 1.5), Vector2.LEFT, Dog.State.ALERT]]
	for i in mini(3, m.dogs.size()):
		var dg: Dog = m.dogs[i]
		var pose: Array = poses[["sleeper", "barker", "chaser"].find(dg.kind)]
		_pose_dog(dg, _floor(m, p0 + pose[0]), pose[1], pose[2])
	await _wait(0.8)
	await _shot("s04_dogs")
	await _store_end(m)

	# 5. Security cameras and the alarm going off.
	m = await _store_mission("m33")
	var cam: Node2D = m.threats.cameras[0]
	m.player.global_position = _floor(m, cam.global_position / Layers.TILE + Vector2(-2, 3))
	m.threats.alarm.trigger(m.player.global_position)
	await _wait(0.6)
	m.threats.freeze_all()
	m.threats.alarm.set_physics_process(false)
	await _shot("s05_alarm")
	await _store_end(m)

	# 6. Results with three stars.
	m = await _store_mission("m01")
	m.threats.freeze_all()
	for id: String in ["gold_watch", "phone", "notebook"]:
		if GameData.items.has(id):
			m.player.inventory.add(Inventory.make_entry(id, GameData.items[id], id == m.mission["objectives"]["main"]["item"]))
	m.finish("escaped")
	await _wait(1.8)
	await _shot("s06_results")
	await _store_end(m)

	# 7. Neighborhoods with progress, Exclusivo tab.
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 18400
	var ids := []
	for i in range(1, 32):
		ids.append("m%02d" % i)
	GameState.data["unlocked_missions"] = ids
	for id: String in ids.slice(0, 30):
		GameState.data["mission_stars"][id] = [true, true, id < "m22"]
	var hoods: Control = load("res://scenes/ui/neighborhoods.tscn").instantiate()
	add_child(hoods)
	await _wait(0.6)
	await _shot("s07_neighborhoods")
	hoods.queue_free()
	await get_tree().process_frame

	# 8. Shop with some upgrades bought.
	GameState.data["upgrades"] = {"backpack": 2, "shoes": 1, "gloves": 1}
	var shop: Control = load("res://scenes/ui/shop.tscn").instantiate()
	add_child(shop)
	await _wait(0.6)
	await _shot("s08_shop")
	shop.queue_free()
	await get_tree().process_frame

	# 9. Main menu.
	var menu: Control = load("res://scenes/ui/main_menu.tscn").instantiate()
	add_child(menu)
	await _wait(0.8)
	await _shot("s09_menu")
	menu.queue_free()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("saved ", name)
