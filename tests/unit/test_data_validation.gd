extends RefCounted
## Guards against impossible or broken mission configurations.

var r


func _code(layout: Array, p: Array) -> String:
	var x := int(floor(float(p[0])))
	var y := int(floor(float(p[1])))
	if y < 0 or y >= layout.size() or x < 0 or x >= (layout[y] as String).length():
		return "#"
	return (layout[y] as String)[x]


func _all_missions() -> Array:
	var all := GameData.missions.duplicate()
	all.append(GameData.get_mission("dev_playground"))
	return all


func test_all_missions_are_consistent() -> void:
	r.check(GameData.missions.size() > 0, "at least one mission")
	for m: Dictionary in _all_missions():
		var id: String = m["id"]
		var layout: Array = m["layout"]
		r.check(GameData.get_neighborhood(m["neighborhood"]).size() > 0, "%s neighborhood exists" % id)
		var t := float(m["time_limit"])
		r.check(t >= 60 and t <= 180, "%s time limit within 60-180s" % id)
		r.check(layout.any(func(row: String) -> bool: return row.contains("E")), "%s has an exit" % id)
		r.check(_code(layout, m["player_start"]) != "#", "%s player starts on floor" % id)
		var main_item: String = m["objectives"]["main"].get("item", "")
		var has_main := false
		for it: Dictionary in m["items"]:
			r.check(GameData.get_item(it["id"]).size() > 0, "%s item %s defined" % [id, it["id"]])
			r.check((it["spots"] as Array).size() > 0, "%s item %s has spots" % [id, it["id"]])
			for s: Array in it["spots"]:
				r.check(_code(layout, s) != "#", "%s item %s spot %s not in a wall" % [id, it["id"], str(s)])
			has_main = has_main or it["id"] == main_item
		r.check(main_item == "" or has_main, "%s main item is placed" % id)
		r.eq((m["objectives"]["secondary"] as Array).size(), 2, "%s has two secondary objectives" % id)
		for o: Dictionary in m["owners"]:
			r.check(GameData.get_owner_profile(o["id"]).size() > 0, "%s owner %s defined" % [id, o["id"]])
			for step: Dictionary in o["routine"]:
				r.check(_code(layout, step["at"]) != "#", "%s routine point %s on floor" % [id, str(step["at"])])


func _exit_cells(layout: Array) -> Array:
	var cells := []
	for y in layout.size():
		for x in (layout[y] as String).length():
			if (layout[y] as String)[x] == "E":
				cells.append(Vector2(x + 0.5, y + 0.5))
	return cells


func test_phase2_content_is_consistent() -> void:
	var needs_point := ["phone", "visitor", "alarm_clock"]
	var known := ["phone", "power_cut", "visitor", "alarm_clock", "owner_relocate"]
	for m: Dictionary in _all_missions():
		var id: String = m["id"]
		var layout: Array = m["layout"]
		for d: Dictionary in m.get("doors", []):
			var rc: Array = d["rect"]
			for dx in int(rc[2]):
				for dy in int(rc[3]):
					r.check(_code(layout, [rc[0] + dx, rc[1] + dy]) != "#", "%s door %s is in a doorway" % [id, str(rc)])
		for c: Dictionary in m.get("cameras", []):
			r.check(_code(layout, c["at"]) != "#", "%s camera %s on floor" % [id, str(c["at"])])
		for dog: Dictionary in m.get("dogs", []):
			r.check(GameData.get_dog_profile(dog["type"]).size() > 0, "%s dog type %s defined" % [id, dog["type"]])
			for step: Dictionary in dog["routine"]:
				r.check(_code(layout, step["at"]) != "#", "%s dog point %s on floor" % [id, str(step["at"])])
		var ev: Dictionary = m.get("events", {})
		var points: Dictionary = ev.get("points", {})
		for type: String in ev.get("pool", []):
			r.check(known.has(type), "%s event %s known" % [id, type])
			if needs_point.has(type):
				r.check(points.has(type), "%s event %s has a location" % [id, type])
		for type: String in points:
			r.check(_code(layout, points[type]) != "#", "%s event point %s on floor" % [id, type])
		if points.has("visitor"):
			var v := Vector2(float(points["visitor"][0]), float(points["visitor"][1]))
			for e: Vector2 in _exit_cells(layout):
				r.check(v.distance_to(e) >= 2.0, "%s visitor event does not block the exit" % id)


func test_characters_look_distinct() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	var seen := {}
	for id: String in data["owners"]:
		var key := JSON.stringify(data["owners"][id].get("look", {}), "", true)
		r.check(not seen.has(key), "%s does not look like %s" % [id, seen.get(key, "")])
		seen[key] = id
	var breeds := {}
	for kind: String in data["dogs"]:
		var breed: String = data["dogs"][kind].get("look", {}).get("breed", "")
		r.check(DogVisual.BREEDS.has(breed), "%s has a known breed" % kind)
		r.check(not breeds.has(breed), "%s breed is unique" % kind)
		breeds[breed] = kind


func test_all_sounds_load() -> void:
	for name: String in Sfx.SOUNDS:
		r.check(Sfx.has_sound(name), "sound %s loads" % name)
		r.check(Sfx.variant_count(name) == maxi(1, Sfx.SOUNDS[name]), "sound %s has every variant" % name)
	var dog := Dog.new()
	var barks := {}
	for kind: String in ["sleeper", "barker", "chaser"]:
		dog.kind = kind
		r.check(Sfx.has_sound(dog.bark_sound()), "%s bark exists" % kind)
		barks[dog.bark_sound()] = true
	r.check(barks.size() == 3, "each dog type barks differently")
	dog.free()
