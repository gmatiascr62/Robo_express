extends Node
## Measures how long each campaign mission takes with nobody in the way
## (owners, dogs and cameras frozen and moved off), walking at normal speed
## without upgrades:
##   main = steal the main item and go back to the door,
##   full = also collect loot (nearest first) until the "Escapar con $X" goal.
## Used to set time_limit (tools/design/set_time_limits.py). Prints one JSON line
## per mission with the worst time over several seeds.
## godot --headless --path . --fixed-fps 60 res://tests/tools/measure_times.tscn

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0
const SEEDS := 8


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = "user://measure_save.json"
	var only := OS.get_environment("BOT_MISSIONS")
	for m_data: Dictionary in GameData.missions:
		var id: String = m_data["id"]
		if only != "" and not only.split(",").has(id):
			continue
		var worst_main := 0.0
		var worst_full := 0.0
		var fails := 0
		for seed_value in range(1, SEEDS + 1):
			var a := await _run(id, seed_value, false)
			var b := await _run(id, seed_value, true)
			if a < 0.0 or b < 0.0:
				fails += 1
			worst_main = maxf(worst_main, a)
			worst_full = maxf(worst_full, b)
		print("MEASURE ", JSON.stringify({"id": id, "main": snappedf(worst_main, 0.1),
			"full": snappedf(worst_full, 0.1), "fails": fails, "limit": m_data["time_limit"]}))
	SaveManager.delete_all()
	get_tree().quit()


## Seconds used, or -1 if the run did not escape.
func _run(id: String, seed_value: int, full: bool) -> float:
	get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = id
	m.seed_value = seed_value
	add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().physics_frame
	m.hud.drive_player_input = false
	m.threats.set_active(false)
	for n: Node2D in m.owners + m.dogs:
		n.global_position = Vector2(-5000, -5000)
	m.time_left = 999.0
	var main_id: String = m.mission["objectives"]["main"]["item"]
	var goal := 0
	if full:
		for o: Dictionary in m.mission["objectives"].get("secondary", []):
			if o.get("type") == "loot_value":
				goal = int(o["value"])
	var exit: Vector2 = m.house["exit_rect"].get_center() + Vector2(0, -20)
	var map: RID = (m.house["region"] as NavigationRegion2D).get_navigation_map()
	var t := 0.0
	while m.phase == MissionController.Phase.PLAYING and t < 400.0:
		await get_tree().physics_frame
		t += DT
		var inv := m.player.inventory
		var waypoint := exit
		if not inv.has_item(main_id) or inv.total_value() < goal:
			waypoint = _next_target(m, main_id, goal)
		if waypoint == exit and m.player.in_exit_zone:
			m.request_escape()
			continue
		var path := NavigationServer2D.map_get_path(map, m.player.global_position, waypoint, true)
		var next := waypoint
		for p in path:
			if p.distance_to(m.player.global_position) > 10.0:
				next = p
				break
		var dir := next - m.player.global_position
		m.player.touch_vector = dir.normalized() if dir.length() > 6.0 else Vector2.ZERO
	var used := 999.0 - m.time_left
	var ok: bool = m.last_outcome.get("reason", "") == "escaped" and m.last_outcome.get("main_done", false)
	get_tree().paused = false
	m.queue_free()
	await get_tree().process_frame
	return used if ok else -1.0


## Main item first if it is the closest; otherwise the nearest loot that fits.
func _next_target(m: MissionController, main_id: String, goal: int) -> Vector2:
	var inv := m.player.inventory
	var best := Vector2.INF
	var best_d := INF
	for n in m.entities.get_children():
		if not (n is Stealable) or n.collected:
			continue
		var is_main: bool = n.item_id == main_id
		if not is_main and (inv.total_value() >= goal or not inv.can_fit(int(GameData.get_item(n.item_id).get("slots", 1)))):
			continue
		var d: float = n.global_position.distance_to(m.player.global_position)
		if d < best_d:
			best_d = d
			best = n.global_position
	return best if best != Vector2.INF else (m.house["exit_rect"] as Rect2).get_center()
