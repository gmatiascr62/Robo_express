extends RefCounted
## Guards against impossible or broken mission configurations.

var r


func _code(layout: Array, p: Array) -> String:
	var x := int(floor(float(p[0])))
	var y := int(floor(float(p[1])))
	if y < 0 or y >= layout.size() or x < 0 or x >= (layout[y] as String).length():
		return "#"
	return (layout[y] as String)[x]


func test_all_missions_are_consistent() -> void:
	r.check(GameData.missions.size() > 0, "at least one mission")
	for m: Dictionary in GameData.missions:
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
