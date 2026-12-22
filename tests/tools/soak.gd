extends Node
## Soak test: runs the dev playground untouched for whole missions with
## several seeds and reports events, final state and NPCs that never moved.
## godot --headless --path . --fixed-fps 60 res://tests/tools/soak.tscn

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = "user://soak_save.json"
	for run in 10:
		var seed_value := run % 5 + 1
		var stay_hidden := run >= 5
		get_tree().paused = false
		GameState.data = SaveSchema.default_data()
		var m: MissionController = MISSION_SCENE.instantiate()
		m.mission_id = "dev_playground"
		m.seed_value = seed_value
		add_child(m)
		while m.phase != MissionController.Phase.PLAYING:
			await get_tree().physics_frame
		m.hud.drive_player_input = false
		if stay_hidden:
			# Hide unseen in the study wardrobe for the whole mission.
			m.player.global_position = HouseBuilder.tile_to_world([10.0, 12.4])
			await get_tree().physics_frame
			await get_tree().physics_frame
			m.request_action()
		var agents: Array = m.threats.owners + m.threats.dogs
		var travelled := {}
		var last := {}
		for a: Node2D in agents:
			travelled[a] = 0.0
			last[a] = a.global_position
		var states := {}
		var t := 0.0
		# The bot wanders slowly around the hallway, sneaking.
		while m.phase == MissionController.Phase.PLAYING and t < 200.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			if not stay_hidden:
				m.player.touch_vector = Vector2(sin(t * 0.4), cos(t * 0.23) * 0.3) * 0.5
			for a: Node2D in agents:
				travelled[a] += a.global_position.distance_to(last[a])
				last[a] = a.global_position
			var o: HouseOwner = m.threats.owners[0]
			states[HouseOwner.State.keys()[o.state]] = true
		var moves := []
		for a: Node2D in agents:
			moves.append("%s=%d" % [a.name, int(travelled[a])])
		print("%s seed %d: end=%s t=%.1f events=%s alarm=%d owner_states=%s moved=%s" % [
			"HIDDEN" if stay_hidden else "WANDER", seed_value, m.last_outcome.get("reason", "?"), t,
			str(m.threats.events.history.map(func(e: Dictionary) -> String: return "%s@%.0f" % [e["type"], e["time"]])),
			m.threats.alarm.times_triggered, str(states.keys()), ", ".join(moves)])
		get_tree().paused = false
		m.queue_free()
		await get_tree().process_frame
	SaveManager.delete_all()
	get_tree().quit()
