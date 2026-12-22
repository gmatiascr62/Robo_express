extends RefCounted
## Plays the tutorial house the way a new player would, and checks the
## automatic escape at the front door.

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0

var r


func _start(id: String) -> MissionController:
	r.get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = id
	m.seed_value = 3
	r.add_child(m)
	var guard := 0
	while m.phase != MissionController.Phase.PLAYING and guard < 120:
		await r.get_tree().physics_frame
		guard += 1
	m.hud.drive_player_input = false
	return m


func _end(m: MissionController) -> void:
	r.get_tree().paused = false
	m.queue_free()
	await r.get_tree().process_frame


func _walk_to(m: MissionController, target: Vector2, tilt: float = 1.0, timeout: float = 40.0) -> bool:
	var map: RID = (m.house["region"] as NavigationRegion2D).get_navigation_map()
	var path := NavigationServer2D.map_get_path(map, m.player.global_position, target, true)
	if path.is_empty():
		return false
	var i := 0
	var t := 0.0
	while t < timeout:
		await r.get_tree().physics_frame
		t += DT
		if m.phase != MissionController.Phase.PLAYING:
			m.player.touch_vector = Vector2.ZERO
			return m.phase == MissionController.Phase.FINISHED
		while i < path.size() and m.player.global_position.distance_to(path[i]) < 8.0:
			i += 1
		if i >= path.size():
			m.player.touch_vector = Vector2.ZERO
			return true
		m.player.touch_vector = (path[i] - m.player.global_position).normalized() * tilt
	m.player.touch_vector = Vector2.ZERO
	return false


func _wait_step(m: MissionController, id: String, timeout: float = 20.0) -> bool:
	var t := 0.0
	while m.tutorial.current_id() != id and t < timeout:
		await r.get_tree().physics_frame
		t += DT
	return m.tutorial.current_id() == id


func _item(m: MissionController, main: bool) -> Stealable:
	for n in m.entities.get_children():
		if n is Stealable and n.is_main == main:
			return n
	return null


func test_tutorial_can_be_played_start_to_end() -> void:
	var m := await _start("tutorial")
	r.check(m.tutorial != null, "tutorial director present")
	r.eq(m.tutorial.current_id(), "move", "starts with moving")
	r.check(m.hud.hint.text.contains("joystick"), "explains the joystick")
	await r.get_tree().physics_frame
	await r.get_tree().physics_frame
	r.check(m.owners[0].asleep, "the owner sleeps")

	var phone := _item(m, false)
	r.check(await _walk_to(m, phone.global_position + Vector2(0, 20)), "walked to the phone")
	r.check(await _wait_step(m, "backpack"), "stealing the phone leads to the backpack step")
	m.open_inventory()
	await r.get_tree().process_frame
	await r.get_tree().process_frame
	m._close_inventory()
	r.check(await _wait_step(m, "main"), "opening the backpack leads to the main item")
	await r.get_tree().process_frame
	r.check(m.tutorial.arrow.visible, "arrow points at the watch")

	var watch := _item(m, true)
	r.check(await _walk_to(m, watch.global_position + Vector2(0, 24), 0.45), "sneaked to the watch")
	r.check(await _wait_step(m, "hide"), "stealing the watch wakes the owner")
	r.check(not m.owners[0].asleep, "owner awake")
	r.eq(m.phase, MissionController.Phase.PLAYING, "not caught while sneaking")

	var spot: HidingSpot = m.house["hiding_spots"][0]
	r.check(await _walk_to(m, spot.global_position + Vector2(0, -50), 0.6), "walked to the wardrobe")
	r.eq(m.context_action(), "OCULTAR", "OCULTAR offered next to the wardrobe")
	m.request_action()
	r.check(m.player.is_hidden, "hidden")
	r.check(await _wait_step(m, "wait"), "wait step")
	r.check(await _wait_step(m, "leave", 40.0), "owner walked around and went back to sleep")
	r.check(m.owners[0].asleep, "asleep again")
	r.eq(m.phase, MissionController.Phase.PLAYING, "never discovered while hidden")
	m.request_action()
	r.check(await _wait_step(m, "escape"), "leaving the wardrobe leads to the escape step")

	var exit_center: Vector2 = (m.house["exit_rect"] as Rect2).get_center()
	await _walk_to(m, exit_center, 0.5)
	var t := 0.0
	while m.phase != MissionController.Phase.FINISHED and t < 3.0:
		await r.get_tree().physics_frame
		t += DT
	r.eq(m.last_outcome.get("reason"), "escaped", "escaped just by reaching the door")
	r.check(m.last_outcome.get("main_done", false), "with the watch")
	r.check(m.last_outcome.get("tutorial", false), "marked as tutorial")
	r.check(GameState.data["tutorial"]["house_done"], "tutorial remembered")
	r.eq(GameState.money(), 0, "tutorial gives no money")
	r.eq(GameState.total_stars(), 0, "tutorial gives no stars")
	await _end(m)


func test_tutorial_does_not_escape_early() -> void:
	var m := await _start("tutorial")
	var watch := _item(m, true)
	m.player.global_position = watch.global_position + Vector2(0, 20)
	var t := 0.0
	while not m.tracker.main_done(m.player.inventory) and t < 8.0:
		await r.get_tree().physics_frame
		t += DT
	m.player.global_position = (m.house["exit_rect"] as Rect2).get_center()
	for i in 20:
		await r.get_tree().physics_frame
	r.eq(m.phase, MissionController.Phase.PLAYING, "the tutorial waits for its last step before escaping")
	await _end(m)


func test_door_escapes_automatically_with_main_item() -> void:
	var m := await _start("m01")
	m.threats.set_active(false)
	var exit_center: Vector2 = (m.house["exit_rect"] as Rect2).get_center()
	# Without the main item: stays, offers ESCAPAR and says what is missing.
	m.player.global_position = exit_center
	for i in 10:
		await r.get_tree().physics_frame
	r.eq(m.phase, MissionController.Phase.PLAYING, "no automatic escape without the main item")
	r.eq(m.context_action(), "ESCAPAR", "ESCAPAR button to leave anyway")
	r.check(m.hud.toast.text.contains("Te falta"), "toast says what is missing")
	# With it: walking onto the mat escapes.
	m.player.global_position = exit_center + Vector2(0, -200)
	for i in 5:
		await r.get_tree().physics_frame
	var main_id: String = m.mission["objectives"]["main"]["item"]
	m.player.inventory.add(Inventory.make_entry(main_id, GameData.items[main_id], true))
	m.player.global_position = exit_center
	for i in 10:
		await r.get_tree().physics_frame
	r.eq(m.last_outcome.get("reason"), "escaped", "escaped automatically at the door")
	r.check(m.last_outcome.get("main_done", false), "main objective done")
	await _end(m)
