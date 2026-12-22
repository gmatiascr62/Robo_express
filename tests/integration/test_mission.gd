extends RefCounted
## Plays mission 1 in the real scene tree: navigation, collisions, stealing,
## owner detection, catching, timeout and escape.

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0

var r


func _start(seed_value: int = 7) -> MissionController:
	r.get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m01"
	m.seed_value = seed_value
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


func _frames(n: int) -> void:
	for i in n:
		await r.get_tree().physics_frame


func _path(m: MissionController, from: Vector2, to: Vector2) -> PackedVector2Array:
	var map: RID = (m.house["region"] as NavigationRegion2D).get_navigation_map()
	return NavigationServer2D.map_get_path(map, from, to, true)


## Drives the player along the navmesh using the analog input (like the joystick).
func _walk_to(m: MissionController, target: Vector2, tilt: float = 1.0, timeout: float = 25.0) -> bool:
	var path := _path(m, m.player.global_position, target)
	if path.is_empty():
		return false
	var i := 0
	var t := 0.0
	while t < timeout:
		await r.get_tree().physics_frame
		t += DT
		if m.phase != MissionController.Phase.PLAYING:
			m.player.touch_vector = Vector2.ZERO
			# Reaching the door with the main item ends the mission by itself.
			return m.last_outcome.get("reason", "") == "escaped"
		while i < path.size() and m.player.global_position.distance_to(path[i]) < 8.0:
			i += 1
		if i >= path.size():
			m.player.touch_vector = Vector2.ZERO
			return true
		m.player.touch_vector = (path[i] - m.player.global_position).normalized() * tilt
	m.player.touch_vector = Vector2.ZERO
	return false


func _item(m: MissionController, id: String) -> Stealable:
	for n in m.entities.get_children():
		if n is Stealable and n.item_id == id:
			return n
	return null


func _exit_point(m: MissionController) -> Vector2:
	var rect: Rect2 = m.house["exit_rect"]
	return rect.get_center() + Vector2(0, -20)


func test_navigation_reaches_everything() -> void:
	var m := await _start()
	var start := m.player.global_position
	var exit := _exit_point(m)
	for n in m.entities.get_children():
		if n is Stealable:
			var p := _path(m, start, n.global_position)
			r.check(p.size() > 0 and p[-1].distance_to(n.global_position) < 40.0, "item %s reachable" % n.item_id)
	r.check(_path(m, start, exit).size() > 0, "exit reachable")
	for o in m.owners:
		for step: Dictionary in o.routine:
			var p := _path(m, start, step["at"])
			r.check(p.size() > 0 and p[-1].distance_to(step["at"]) < 40.0, "routine point %s reachable" % str(step["at"]))
	await _end(m)


func test_full_run_steal_and_escape() -> void:
	var m := await _start()
	var watch := _item(m, "gold_watch")
	r.check(watch != null, "gold watch spawned")
	var money_before := GameState.money()
	r.check(await _walk_to(m, watch.global_position), "walked to the gold watch (collisions ok)")
	await _frames(int(1.5 / DT) + 30)
	r.check(m.player.inventory.has_item("gold_watch"), "gold watch stolen automatically")
	r.check(not is_instance_valid(watch) or watch.collected, "item removed from the world")
	r.check(m.tracker.main_done(m.player.inventory), "main objective done")
	r.check(await _walk_to(m, _exit_point(m)), "walked back to the exit")
	await _frames(5)
	r.check(m.player.in_exit_zone, "player inside exit zone")
	m.request_escape()
	await _frames(3)
	r.eq(m.last_outcome.get("reason"), "escaped", "mission ended by escape")
	r.check(m.last_outcome.get("main_done", false), "outcome has main objective")
	r.check(m.last_report["stars"][0], "main star saved")
	r.check(GameState.money() > money_before, "loot and stars paid")
	r.check(GameState.data["unlocked_missions"].size() >= 1, "progress saved")
	await _end(m)


func test_leaving_item_range_cancels_steal() -> void:
	var m := await _start()
	var watch := _item(m, "gold_watch")
	await _walk_to(m, watch.global_position)
	await _frames(20)
	r.check(m.player.steal_progress > 0.0, "steal in progress")
	await _walk_to(m, watch.global_position + Vector2(0, 160))
	await _frames(2)
	r.check(not m.player.inventory.has_item("gold_watch"), "not stolen after walking away")
	r.eq(watch.progress, 0.0, "progress reset")
	await _end(m)


func test_owner_cannot_see_through_walls() -> void:
	var m := await _start()
	var o: HouseOwner = m.owners[0]
	o.set_physics_process(false)
	o.asleep = false
	# Owner in the living room facing left; player in the bedroom behind the wall.
	o.global_position = HouseBuilder.tile_to_world([9.0, 1.9])
	o.facing = Vector2.LEFT
	m.player.global_position = HouseBuilder.tile_to_world([5.5, 1.9])
	await _frames(2)
	r.check(not o.has_line_of_sight(m.player.global_position), "wall blocks line of sight")
	# Through the doorway: the closed door blocks sight, the open door does not.
	o.global_position = HouseBuilder.tile_to_world([10.0, 3.9])
	m.player.global_position = HouseBuilder.tile_to_world([5.0, 3.9])
	await _frames(5)
	r.check(not o.has_line_of_sight(m.player.global_position), "closed door blocks line of sight")
	o.global_position = HouseBuilder.tile_to_world([8.2, 3.9])
	await _frames(5)
	r.check(o.has_line_of_sight(m.player.global_position), "door opens when someone approaches")
	await _end(m)


func test_awake_owner_detects_chases_and_catches() -> void:
	var m := await _start()
	var o: HouseOwner = m.owners[0]
	# Wake him up in the hallway, looking at the player.
	o._step_index = 3
	o._step_arrived = true
	o._step_timer = 0.0
	o.routine[3]["duration"] = 999.0
	o.routine[3]["facing"] = Vector2.RIGHT
	o.global_position = HouseBuilder.tile_to_world([8.0, 9.0])
	m.player.global_position = HouseBuilder.tile_to_world([12.0, 9.0])
	var saw_suspicious := false
	var t := 0.0
	while t < 6.0 and o.state != HouseOwner.State.CHASE:
		await r.get_tree().physics_frame
		t += DT
		saw_suspicious = saw_suspicious or o.state == HouseOwner.State.SUSPICIOUS
	r.check(saw_suspicious, "progressive detection went through suspicion")
	r.eq(o.state, HouseOwner.State.CHASE, "owner chases after full detection")
	r.check(m.tracker.discovered, "discovery recorded")
	m.open_inventory()
	r.check(m.phase != MissionController.Phase.INVENTORY, "inventory blocked during chase")
	var money_before := GameState.money()
	t = 0.0
	while t < 8.0 and m.phase == MissionController.Phase.PLAYING:
		await r.get_tree().physics_frame
		t += DT
	r.eq(m.last_outcome.get("reason"), "caught", "standing still gets you caught")
	r.eq(GameState.money(), money_before, "no money change when caught")
	await _end(m)


func test_noise_wakes_sleeping_owner_but_sneaking_does_not() -> void:
	var m := await _start()
	var o: HouseOwner = m.owners[0]
	await _frames(10)
	r.check(o.asleep, "owner starts asleep")
	# Sneak right behind the sofa sleeper.
	m.player.global_position = o.global_position + Vector2(70, 50)
	m.player.touch_vector = Vector2(0.3, 0)
	await _frames(30)
	m.player.touch_vector = Vector2.ZERO
	r.check(o.asleep, "sneaking nearby does not wake him")
	# Running next to him does.
	m.player.global_position = o.global_position + Vector2(-60, 60)
	m.player.touch_vector = Vector2(1, 0)
	m.player.touch_run = true
	await _frames(20)
	m.player.touch_run = false
	m.player.touch_vector = Vector2.ZERO
	r.check(not o.asleep, "running nearby wakes him")
	await _end(m)


func test_inventory_pauses_and_drop_leaves_item() -> void:
	var m := await _start()
	var watch := _item(m, "gold_watch")
	await _walk_to(m, watch.global_position)
	await _frames(int(1.5 / DT) + 30)
	m.open_inventory()
	r.eq(m.phase, MissionController.Phase.INVENTORY, "inventory open")
	r.check(r.get_tree().paused, "simulation paused while browsing the backpack")
	var t_before := m.time_left
	await _frames(10)
	r.eq(m.time_left, t_before, "timer stopped while paused")
	m.drop_item(0)
	r.check(not m.player.inventory.has_item("gold_watch"), "item removed from backpack")
	m._close_inventory()
	r.check(not r.get_tree().paused, "resumed after closing")
	await _frames(2)
	r.check(_item(m, "gold_watch") != null, "dropped item lies on the floor")
	await _end(m)


func test_time_up_loses_loot() -> void:
	var m := await _start()
	m.player.inventory.add(Inventory.make_entry("phone", GameData.get_item("phone"), false))
	var money_before := GameState.money()
	m.time_left = 0.2
	await _frames(30)
	r.eq(m.last_outcome.get("reason"), "time_up", "mission ends when time runs out")
	r.eq(m.last_outcome.get("loot_value"), 0, "loot lost")
	r.eq(GameState.money(), money_before, "money unchanged")
	await _end(m)


func test_escape_without_main_objective_requires_confirmation() -> void:
	var m := await _start()
	m.player.inventory.add(Inventory.make_entry("phone", GameData.get_item("phone"), false))
	await _walk_to(m, _exit_point(m))
	await _frames(3)
	m.request_escape()
	await _frames(2)
	r.check(m.hud.has_modal(), "confirmation shown")
	r.check(m.phase != MissionController.Phase.FINISHED, "not finished before confirming")
	m.hud._close_confirm()
	await _frames(3)
	r.eq(m.phase, MissionController.Phase.PLAYING, "cancel returns to gameplay")
	await _end(m)


func test_loot_glows_apart_from_furniture() -> void:
	var m := await _start()
	var main_glow := Color()
	var loot_glow := Color()
	for n in m.entities.get_children():
		if n is Stealable:
			if n.is_main:
				main_glow = n.glow_color()
			else:
				loot_glow = n.glow_color()
	r.check(main_glow == Stealable.GLOW_MAIN, "main item glows gold")
	r.check(loot_glow == Stealable.GLOW_LOOT, "regular loot glows cyan")
	r.check(main_glow != loot_glow, "main item and loot look different")
	await _end(m)


func test_backpack_widget_shows_fill() -> void:
	var m := await _start()
	var bag: BackpackWidget = m.hud.bag_button
	r.check(bag.state() == 0 and bag.used == 0, "backpack starts empty")
	var inv := m.player.inventory
	var e := Inventory.make_entry("watch", GameData.items["watch"], false)
	inv.add(e)
	m.hud.refresh_status()
	r.check(bag.used == 1 and bag.state() == 1, "backpack shows 1 slot used")
	r.check(bag.bar_color() == Color("67d17f"), "bar is green with room left")
	r.check(m.hud.bag_label.text == Format.money(e["value"]), "loot value under the backpack")
	var w := BackpackWidget.new()
	w.set_contents(8, 10, [])
	r.check(w.bar_color() == Color("ffcf3f"), "bar turns yellow when almost full")
	w.set_contents(10, 10, [])
	r.check(w.state() == 3 and w.bar_color() == Color("e84a3c"), "bar turns red when full")
	w.free()
	var pause_rect := m.hud.pause_button.get_global_rect()
	r.check(not pause_rect.intersects(m.hud.bag_label.get_global_rect()), "loot value does not overlap pause")
	r.check(not pause_rect.intersects(bag.get_global_rect()), "backpack does not overlap pause")
	await _end(m)
