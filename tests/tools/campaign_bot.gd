extends Node
## Difficulty probe: a naive bot sneaks straight to the main item and back to
## the exit in every campaign mission, ignoring owners, dogs and cameras.
## It reports how each attempt ended. Not a pass/fail test: a careless bot
## should lose often, and the runs must finish without script errors.
## godot --headless --path . --fixed-fps 60 res://tests/tools/campaign_bot.tscn

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = "user://bot_save.json"
	var tilts := {"sigilo": 0.5, "caminando": 1.0}
	# BOT_WAIT=10,25 adds "patient" runs that sneak after waiting N seconds at the start.
	var waits := [0.0]
	for w in OS.get_environment("BOT_WAIT").split(",", false):
		waits.append(float(w))
	var only := OS.get_environment("BOT_MISSIONS")
	for m_data: Dictionary in GameData.missions:
		var id: String = m_data["id"]
		if only != "" and not only.split(",").has(id):
			continue
		for wait: float in waits:
			for style: String in tilts:
				if wait > 0.0 and style != "sigilo":
					continue
				var summary := {}
				for seed_value in range(1, 7):
					var result := await _run(id, seed_value, tilts[style], wait)
					summary[result] = int(summary.get(result, 0)) + 1
				var label := style if wait == 0.0 else "espera %ds" % int(wait)
				print("%s %-9s %s" % [id, label, str(summary)])
	SaveManager.delete_all()
	get_tree().quit()


func _run(id: String, seed_value: int, tilt: float, wait: float = 0.0) -> String:
	get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	GameState.data["unlocked_missions"] = GameData.missions.map(func(m: Dictionary) -> String: return m["id"])
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = id
	m.seed_value = seed_value
	add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await get_tree().physics_frame
	m.hud.drive_player_input = false
	var main_id: String = m.mission["objectives"]["main"]["item"]
	var target := Vector2.ZERO
	for n in m.entities.get_children():
		if n is Stealable and n.item_id == main_id:
			target = n.global_position
	var exit: Vector2 = m.house["exit_rect"].get_center() + Vector2(0, -20)
	var t := 0.0
	var waypoint := target
	var max_detection := 0.0
	var dog_woke := false
	while m.phase == MissionController.Phase.PLAYING and t < 200.0:
		await get_tree().physics_frame
		t += DT
		if m.player.inventory.has_item(main_id):
			waypoint = exit
			if m.player.in_exit_zone:
				m.request_escape()
				continue
		for c in m.threats.cameras:
			max_detection = maxf(max_detection, c.detection)
		for d in m.threats.dogs:
			dog_woke = dog_woke or not d.is_asleep()
		if t < wait:
			m.player.touch_vector = Vector2.ZERO
			continue
		var map: RID = (m.house["region"] as NavigationRegion2D).get_navigation_map()
		var path := NavigationServer2D.map_get_path(map, m.player.global_position, waypoint, true)
		var next := waypoint
		for p in path:
			if p.distance_to(m.player.global_position) > 10.0:
				next = p
				break
		var dir := next - m.player.global_position
		m.player.touch_vector = dir.normalized() * tilt if dir.length() > 6.0 else Vector2.ZERO
	var outcome: Dictionary = m.last_outcome
	var label: String = outcome.get("reason", "sin_terminar")
	if label == "escaped":
		var sec: Array = outcome.get("secondary", [false, false])
		label = "escapó(%d★)" % (1 + int(sec[0]) + int(sec[1]))
	if label == "caught" and OS.get_environment("BOT_WHERE") != "":
		var tile := (m.player.global_position / Layers.TILE).floor()
		label += "@%d,%d%s%s" % [tile.x, tile.y, " robado" if m.player.inventory.has_item(main_id) else "",
			" inmovilizado" if m.tracker.pinned else ""]
		var near: HouseOwner = null
		for o in m.threats.owners:
			if near == null or o.global_position.distance_to(m.player.global_position) < near.global_position.distance_to(m.player.global_position):
				near = o
		if near != null:
			label += " por " + String(near.profile.get("name", "?"))
	if not m.threats.cameras.is_empty():
		label += " cámara≤%d%%" % roundi(max_detection * 100.0)
	if m.threats.dogs.any(func(d: Dog) -> bool: return d.kind == "sleeper"):
		label += " perro despierto" if dog_woke else " perro dormido"
	get_tree().paused = false
	m.queue_free()
	await get_tree().process_frame
	return label
