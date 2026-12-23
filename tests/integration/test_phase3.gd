extends RefCounted
## Campaign missions (2 onwards) in the real scene: everything reachable, the start is safe and
## a bot (with threats frozen) can steal the main item and escape in time.

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")
const DT := 1.0 / 60.0
var IDS: Array = []

var r


func _start(id: String, seed_value: int = 3) -> MissionController:
	r.get_tree().paused = false
	GameState.data = SaveSchema.default_data()
	GameState.data["unlocked_missions"] = _all_ids()
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = id
	m.seed_value = seed_value
	r.add_child(m)
	var guard := 0
	while m.phase != MissionController.Phase.PLAYING and guard < 120:
		await r.get_tree().physics_frame
		guard += 1
	m.hud.drive_player_input = false
	return m


static func _all_ids() -> Array:
	var out := []
	for m: Dictionary in GameData.missions:
		out.append(m["id"])
	return out


func _ids() -> Array:
	if IDS.is_empty():
		IDS = _all_ids().filter(func(id: String) -> bool: return id != "m01")
		var only := OS.get_environment("MISSIONS")
		if only != "":
			IDS = IDS.filter(func(id: String) -> bool: return only.split(",").has(id))
	return IDS


func _end(m: MissionController) -> void:
	r.get_tree().paused = false
	m.queue_free()
	await r.get_tree().process_frame


func _path(m: MissionController, from: Vector2, to: Vector2) -> PackedVector2Array:
	var map: RID = (m.house["region"] as NavigationRegion2D).get_navigation_map()
	return NavigationServer2D.map_get_path(map, from, to, true)


func _reaches(m: MissionController, from: Vector2, to: Vector2) -> bool:
	var p := _path(m, from, to)
	return p.size() > 0 and p[-1].distance_to(to) < 40.0


func _walk_to(m: MissionController, target: Vector2, timeout: float = 30.0) -> bool:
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
		m.player.touch_vector = (path[i] - m.player.global_position).normalized()
	m.player.touch_vector = Vector2.ZERO
	return false


func test_missions_are_reachable_and_start_safe() -> void:
	for id: String in _ids():
		var m := await _start(id)
		var start := m.player.global_position
		r.eq(m.context_action(), "", "%s: no action button at the start" % id)
		r.check(_reaches(m, start, m.house["exit_rect"].get_center() + Vector2(0, -20)), "%s: exit reachable" % id)
		for it: Dictionary in m.mission["items"]:
			for s: Array in it["spots"]:
				var p := HouseBuilder.tile_to_world(s)
				r.check(_reaches(m, start, p), "%s: %s spot %s reachable" % [id, it["id"], str(s)])
		for o: Dictionary in m.mission["owners"]:
			for step: Dictionary in o["routine"]:
				var p := HouseBuilder.tile_to_world(step["at"])
				r.check(_reaches(m, start, p), "%s: owner point %s reachable" % [id, str(step["at"])])
		for d: Dictionary in m.mission.get("dogs", []):
			for step: Dictionary in d["routine"]:
				var p := HouseBuilder.tile_to_world(step["at"])
				r.check(_reaches(m, start, p), "%s: dog point %s reachable" % [id, str(step["at"])])
		var hides := 0
		for f: Dictionary in m.mission["furniture"]:
			hides += int(f.get("hide", false))
		r.check(hides >= 2, "%s: at least two hiding spots" % id)
		await _end(m)


func test_bot_can_finish_each_mission_in_time() -> void:
	for id: String in _ids():
		for seed_value in [3, 11]:
			var m := await _start(id, seed_value)
			# Freeze threats and move NPCs out of the way: this checks the layout, not stealth.
			m.threats.set_active(false)
			for n: Node2D in m.owners + m.dogs:
				n.global_position = Vector2(-5000, -5000)
			var main_id: String = m.mission["objectives"]["main"]["item"]
			var item: Stealable = null
			for n in m.entities.get_children():
				if n is Stealable and n.item_id == main_id:
					item = n
			r.check(item != null, "%s: main item spawned" % id)
			r.check(await _walk_to(m, item.global_position), "%s/%d: walked to %s" % [id, seed_value, main_id])
			var waited := 0.0
			while not m.player.inventory.has_item(main_id) and waited < 6.0:
				await r.get_tree().physics_frame
				waited += DT
			r.check(m.player.inventory.has_item(main_id), "%s/%d: main item stolen" % [id, seed_value])
			r.check(await _walk_to(m, m.house["exit_rect"].get_center() + Vector2(0, -20)), "%s/%d: back at the exit" % [id, seed_value])
			await r.get_tree().physics_frame
			m.request_escape()
			await r.get_tree().physics_frame
			r.eq(m.last_outcome.get("reason"), "escaped", "%s/%d: escaped" % [id, seed_value])
			var limit := float(m.mission["time_limit"])
			# Time limits come from tests/tools/measure_times (direct run x 1.5 to 2).
			r.check(float(m.last_outcome.get("time_left", 0)) > limit * 0.25,
				"%s/%d: straight run leaves a quarter of the time (%.0f s left of %.0f)" % [id, seed_value, m.last_outcome.get("time_left", 0), limit])
			await _end(m)


func test_secondary_loot_is_reachable_with_base_backpack() -> void:
	# The loot objective must be achievable with the starting 10-slot backpack.
	for id: String in _ids():
		var m: Dictionary = GameData.get_mission(id)
		var target := 0
		for o: Dictionary in m["objectives"]["secondary"]:
			if o["type"] == "loot_value":
				target = int(o["value"])
		if target == 0:
			continue
		var items := []
		for it: Dictionary in m["items"]:
			items.append(GameData.get_item(it["id"]))
		# Best value within 10 slots (tiny knapsack).
		var best := []
		best.resize(11)
		best.fill(0)
		for it: Dictionary in items:
			for cap in range(10, int(it["slots"]) - 1, -1):
				best[cap] = maxi(best[cap], best[cap - int(it["slots"])] + int(it["value"]))
		r.check(best[10] >= target, "%s: $%d of loot fits in 10 slots (best $%d)" % [id, target, best[10]])
		var main_value := int(GameData.get_item(m["objectives"]["main"]["item"])["value"])
		r.check(main_value < target, "%s: the main item alone does not complete the loot objective" % id)


func test_upgrades_apply_inside_missions() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["upgrades"] = {"backpack": 2, "shoes": 3, "gloves": 4}
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m01"
	m.seed_value = 1
	r.add_child(m)
	while m.phase != MissionController.Phase.PLAYING:
		await r.get_tree().physics_frame
	r.eq(m.player.inventory.capacity, 20, "backpack level 2 = 20 slots")
	r.check(is_equal_approx(m.player.speed_mult, 1.3), "shoes level 3 = +30% speed")
	r.check(is_equal_approx(m.player.steal_mult, 1.5), "gloves level 4 = +50% steal speed")
	await _end(m)


func test_shop_screen_buys_and_settings_persist() -> void:
	GameState.data = SaveSchema.default_data()
	GameState.data["money"] = 1100
	var shop: Control = load("res://scenes/ui/shop.tscn").instantiate()
	r.add_child(shop)
	await r.get_tree().process_frame
	shop._buy("gloves")
	r.eq(GameState.upgrade_level("gloves"), 1, "gloves bought from the shop screen")
	r.eq(GameState.money(), 300, "$800 charged")
	shop._buy("shoes")
	r.eq(GameState.upgrade_level("shoes"), 0, "cannot buy shoes with $300")
	r.eq(SaveManager.load_data()["upgrades"]["gloves"], 1, "purchase saved to disk")
	shop.queue_free()

	var settings: Control = load("res://scenes/ui/settings.tscn").instantiate()
	r.add_child(settings)
	await r.get_tree().process_frame
	GameState.set_volume("music", 0.25)
	GameState.set_volume("sfx", 0.0)
	r.check(is_equal_approx(SaveManager.load_data()["settings"]["music_volume"], 0.25), "music volume saved")
	r.check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "sfx muted at 0%")
	r.check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))), 0.25), "music bus follows the slider")
	GameState.set_volume("music", 0.8)
	GameState.set_volume("sfx", 0.8)
	settings.queue_free()

	var hoods: Control = load("res://scenes/ui/neighborhoods.tscn").instantiate()
	r.add_child(hoods)
	await r.get_tree().process_frame
	await r.get_tree().process_frame
	r.eq(hoods._grid.get_child_count(), GameState.missions_in("tranquilo").size(), "one card per Barrio Tranquilo mission")
	hoods.selected = "residencial"
	hoods._refresh()
	await r.get_tree().process_frame
	r.eq(hoods._grid.get_child_count(), 0, "locked neighborhood shows no missions")
	r.check(hoods._footer.text.contains("18"), "and says how many stars are needed")
	hoods.queue_free()
	await r.get_tree().process_frame


func test_credits_include_required_licenses() -> void:
	var text: String = load("res://scripts/ui/settings_screen.gd").credits_text()
	r.check(text.contains("Godot Engine"), "credits name Godot")
	r.check(text.contains("Permission is hereby granted"), "MIT notice included")
	r.check(text.contains("Poing Studios"), "AdMob bridge credited with its license")
	r.check(text.contains("godot-google-play-billing"), "Play Billing plugin credited with its license")
	r.check(text.contains("Copyright (c) 2020 Godot Engine contributors"), "Play Billing MIT notice included")
