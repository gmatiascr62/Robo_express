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
	if OS.get_environment("SHOT_MISSIONS") != "":
		# SHOT_MISSIONS=m11,m12: only the start of those missions.
		await _mission_starts(OS.get_environment("SHOT_MISSIONS").split(","), 60)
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


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("saved ", name)
