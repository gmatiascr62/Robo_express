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
	get_tree().quit()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("saved ", name)
