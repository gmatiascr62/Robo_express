extends RefCounted
## Phase 2 mechanics in the real scene tree, using the dev playground house:
## hiding spots, doors, cameras, alarm, dogs, random events and music.

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0

var r


func _start(seed_value: int = 3) -> MissionController:
	r.get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "dev_playground"
	m.seed_value = seed_value
	r.add_child(m)
	var guard := 0
	while m.phase != MissionController.Phase.PLAYING and guard < 120:
		await r.get_tree().physics_frame
		guard += 1
	m.hud.drive_player_input = false
	# No scheduled random events unless a test triggers them.
	m.threats.events.schedule.clear()
	return m


func _end(m: MissionController) -> void:
	r.get_tree().paused = false
	m.queue_free()
	await r.get_tree().process_frame


func _frames(n: int) -> void:
	for i in n:
		await r.get_tree().physics_frame


func _seconds(s: float) -> void:
	await _frames(int(s / DT))


func _w(x: float, y: float) -> Vector2:
	return HouseBuilder.tile_to_world([x, y])


## Freezes every agent except the ones listed.
func _only(m: MissionController, keep: Array) -> void:
	for n: Node in m.threats.owners + m.threats.dogs + m.threats.cameras:
		n.set_physics_process(keep.has(n))


func _dog(m: MissionController, kind: String) -> Dog:
	for d in m.threats.dogs:
		if d.kind == kind:
			return d
	return null


func _door_at(m: MissionController, x: float, y: float) -> Door:
	var best: Door = null
	for d: Door in m.house["doors"]:
		if best == null or d.global_position.distance_to(_w(x, y)) < best.global_position.distance_to(_w(x, y)):
			best = d
	return best


func test_hide_unseen_regenerates_and_exits() -> void:
	var m := await _start()
	_only(m, [])
	m.player.global_position = _w(6.0, 2.6)  # in front of the bedroom wardrobe
	await _frames(4)
	r.eq(m.context_action(), "OCULTAR", "OCULTAR offered next to a wardrobe")
	var before := m.player.global_position
	m.player.stamina = 10.0
	m.request_action()
	r.check(m.player.is_hidden, "player hidden")
	r.check(m.tracker.hid_undetected, "hiding unseen counts for the objective")
	r.eq(m.context_action(), "SALIR", "button switches to SALIR")
	m.player.touch_vector = Vector2(1, 0)
	await _seconds(1.0)
	m.player.touch_vector = Vector2.ZERO
	r.check(m.player.stamina > 30.0, "stamina recovers fast while hidden (25%/s)")
	r.check(m.player.global_position.distance_to(m.player.hiding_spot.global_position) < 1.0, "cannot move while hidden")
	m.request_action()
	r.check(not m.player.is_hidden, "left the hiding spot")
	r.check(m.player.global_position.distance_to(before) < 1.0, "back where he entered")
	await _end(m)


func test_owner_who_saw_you_hide_checks_the_spot() -> void:
	var m := await _start()
	var o: HouseOwner = m.threats.owners[0]
	_only(m, [o])
	o.routine[0]["duration"] = 999.0
	o.global_position = _w(3.5, 5.5)
	o.facing = (_w(6.0, 2.6) - o.global_position).normalized()
	o.routine[0]["at"] = o.global_position
	o.routine[0]["facing"] = o.facing
	m.player.global_position = _w(6.0, 2.6)
	await _frames(8)
	r.check(o.sees_player, "owner sees the thief")
	m.request_action()
	r.check(m.player.is_hidden, "thief hid in front of her")
	r.eq(o.state, HouseOwner.State.INSPECT, "owner goes to check the hiding spot")
	r.check(not m.tracker.hid_undetected, "seen hiding does not count as undetected")
	var t := 0.0
	while t < 8.0 and m.phase == MissionController.Phase.PLAYING:
		await r.get_tree().physics_frame
		t += DT
	r.eq(m.last_outcome.get("reason"), "caught", "found inside the wardrobe")
	await _end(m)


func test_unseen_hiding_is_safe_from_passing_owner() -> void:
	var m := await _start()
	var o: HouseOwner = m.threats.owners[0]
	_only(m, [o])
	m.player.global_position = _w(6.0, 2.6)
	await _frames(3)
	m.request_action()
	# Owner walks right past the wardrobe.
	o.global_position = _w(3.0, 2.6)
	o.facing = Vector2.RIGHT
	await _seconds(2.0)
	r.check(o.state != HouseOwner.State.CHASE and o.state != HouseOwner.State.INSPECT, "owner does not notice a hidden thief")
	r.eq(m.phase, MissionController.Phase.PLAYING, "mission continues")
	await _end(m)


func test_doors_open_and_close_without_trapping() -> void:
	var m := await _start()
	_only(m, [])
	var door := _door_at(m, 5.0, 7.5)
	m.player.global_position = _w(13.5, 8.8)
	await _seconds(1.5)
	r.check(not door.is_open, "door closed when nobody is near")
	m.player.global_position = door.global_position + Vector2(0, 50)
	await _frames(5)
	r.check(door.is_open, "door opens when the thief approaches")
	m.player.global_position = door.global_position
	await _seconds(2.0)
	r.check(door.is_open, "door never closes on someone standing in it")
	m.player.global_position = _w(13.5, 8.8)
	await _seconds(1.5)
	r.check(not door.is_open, "door closes after a short delay")
	await _end(m)


func test_camera_triggers_alarm_owners_investigate_and_cooldown() -> void:
	var m := await _start()
	var o: HouseOwner = m.threats.owners[0]
	var cam: SecurityCamera = m.threats.cameras[1]  # fixed hallway camera
	_only(m, [cam, o])
	m.player.global_position = _w(24.5, 8.5)
	await _seconds(1.0)
	r.check(cam.detection > 0.3 and cam.detection < 1.0, "detection is progressive (yellow)")
	r.check(not m.threats.alarm.active, "no alarm before ~2 s")
	await _seconds(1.3)
	r.check(m.threats.alarm.active, "alarm after full detection")
	r.check(m.tracker.alarm_triggered, "no_alarm objective failed")
	r.check(o.state in [HouseOwner.State.INVESTIGATE, HouseOwner.State.CHASE], "owner heads to investigate")
	r.eq(Music.state, "chase", "alarm switches music to chase layer")
	o.set_physics_process(false)
	m.player.global_position = _w(13.5, 9.2)  # out of view
	await _seconds(AlarmSystem.DURATION)
	r.check(not m.threats.alarm.active, "alarm turns off after 10 s")
	r.check(not m.threats.alarm.trigger(Vector2.ZERO), "cooldown prevents immediate re-trigger")
	await _end(m)


func test_camera_detection_decays_when_leaving_view() -> void:
	var m := await _start()
	var cam: SecurityCamera = m.threats.cameras[1]
	_only(m, [cam])
	m.player.global_position = _w(24.5, 8.5)
	await _seconds(1.0)
	var peak := cam.detection
	m.player.global_position = _w(13.5, 9.2)
	await _seconds(1.0)
	r.check(cam.detection < peak and cam.detection > 0.0, "detection drops gradually")
	await _end(m)


func test_camera_cannot_see_through_walls() -> void:
	var m := await _start()
	var cam: SecurityCamera = m.threats.cameras[1]
	_only(m, [cam])
	m.player.global_position = _w(24.5, 6.4)  # kitchen, behind the hallway wall
	await _seconds(2.5)
	r.eq(cam.detection, 0.0, "wall hides the thief from the camera")
	await _end(m)


func test_sleeping_dog_sneak_vs_run() -> void:
	var m := await _start()
	var dog := _dog(m, "sleeper")
	var o: HouseOwner = m.threats.owners[0]
	_only(m, [dog, o])
	o.global_position = _w(8.0, 8.5)
	m.player.global_position = _w(4.5, 12.6)
	m.player.touch_vector = Vector2(0.3, 0)
	await _seconds(0.8)
	m.player.touch_vector = Vector2.ZERO
	r.check(dog.is_asleep(), "sneaking does not wake the sleeping dog")
	m.player.global_position = _w(3.6, 12.4)
	m.player.touch_vector = Vector2(1, 0)
	m.player.touch_run = true
	await _seconds(0.4)
	m.player.touch_run = false
	m.player.touch_vector = Vector2.ZERO
	await _frames(5)
	r.check(not dog.is_asleep(), "running wakes it up")
	r.check(m.tracker.dog_barked, "it barks")
	r.check(o.state in [HouseOwner.State.SUSPICIOUS, HouseOwner.State.INVESTIGATE, HouseOwner.State.CHASE], "the bark alerts the owner")
	await _end(m)


func test_chaser_dog_pins_but_does_not_end_mission() -> void:
	var m := await _start()
	var dog := _dog(m, "chaser")
	_only(m, [dog])
	dog.global_position = _w(17.0, 11.5)
	dog.facing = Vector2.RIGHT
	m.player.global_position = _w(20.5, 11.5)
	var pinned := false
	var t := 0.0
	while t < 5.0 and not pinned:
		await r.get_tree().physics_frame
		t += DT
		pinned = m.player.pinned_time > 0.0
	r.check(pinned, "chaser dog reaches and pins the thief")
	r.check(m.tracker.dog_barked, "and barks")
	r.eq(m.phase, MissionController.Phase.PLAYING, "being pinned is not a capture")
	m.player.touch_vector = Vector2(-1, 0)
	var p0 := m.player.global_position
	await _frames(10)
	r.check(m.player.global_position.distance_to(p0) < 1.0, "cannot move while pinned")
	await _seconds(2.0)
	r.check(m.player.global_position.distance_to(p0) > 10.0, "free again after the pin")
	r.eq(dog.state, Dog.State.COOLDOWN, "dog cools down after pinning")
	m.player.touch_vector = Vector2.ZERO
	await _end(m)


func test_power_cut_and_phone_events() -> void:
	var m := await _start()
	var o: HouseOwner = m.threats.owners[0]
	_only(m, [o] + m.threats.cameras)
	m.threats._on_event_started("power_cut")
	r.check(not m.threats.cameras[0].enabled, "cameras go off during the power cut")
	r.check(is_equal_approx(o.vision_scale, ThreatCoordinator.POWER_CUT_VISION), "owners see less in the dark")
	m.threats._on_event_ended("power_cut")
	r.check(m.threats.cameras[0].enabled and o.vision_scale == 1.0, "everything back after the power cut")
	await _frames(2)
	r.eq(o.state, HouseOwner.State.ROUTINE, "owner in routine")
	m.threats._on_event_started("phone")
	r.eq(o.state, HouseOwner.State.DISTRACTED, "the phone distracts the owner")
	await _end(m)


func test_event_director_runtime_rules() -> void:
	var rng := RandomNumberGenerator.new()
	for seed_value in 30:
		rng.seed = seed_value
		var d := EventDirector.new()
		d.setup({"count": [2, 2], "pool": ["phone", "power_cut", "visitor"]}, 90.0, rng)
		var starts: Array = []
		d.event_started.connect(func(_t: String) -> void: starts.append(d.elapsed))
		var overlap := false
		var t := 0.0
		while t < 90.0:
			var was_active := d.active != ""
			var n_before := starts.size()
			d._physics_process(0.1)
			if was_active and starts.size() > n_before:
				overlap = true
			t += 0.1
		r.check(not overlap, "seed %d: never two events at once" % seed_value)
		for i in starts.size():
			r.check(starts[i] >= EventDirector.FIRST_SAFE, "seed %d: no event in the first 10 s" % seed_value)
			if i > 0:
				r.check(starts[i] - starts[i - 1] >= EventDirector.MIN_GAP - 0.01, "seed %d: 20 s between events" % seed_value)
		d.free()
