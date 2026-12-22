extends RefCounted
## Phase 3: shop, upgrades, neighborhoods and the mission ladder.

var r


func test_buy_upgrade_charges_and_levels_up() -> void:
	var save := SaveSchema.default_data()
	var bal := GameData.balance
	save["money"] = 900
	var res := Progression.buy_upgrade(save, bal, "backpack")
	r.check(not res["ok"], "cannot buy without enough money")
	r.eq(res["reason"], "money", "reason: money")
	r.eq(save["money"], 900, "money untouched on failure")
	r.eq(save["upgrades"]["backpack"], 0, "level untouched on failure")
	save["money"] = 4000
	res = Progression.buy_upgrade(save, bal, "backpack")
	r.check(res["ok"], "buy backpack level 1")
	r.eq(save["money"], 3000, "charged $1.000")
	r.eq(Progression.upgrade_value(bal, "backpack", save["upgrades"]["backpack"]), 15.0, "15 slots")
	res = Progression.buy_upgrade(save, bal, "backpack")
	r.eq(save["money"], 600, "charged $2.400 for level 2")
	r.eq(Progression.upgrade_value(bal, "backpack", save["upgrades"]["backpack"]), 20.0, "20 slots")


func test_upgrade_prices_match_spec_and_cap() -> void:
	var bal := GameData.balance
	# Twice the prices of the design document (balance pass after playtesting).
	var spec := {
		"backpack": [1000, 2400, 5000, 9000],
		"shoes": [1200, 2800, 5600, 10000],
		"gloves": [800, 2000, 4400, 8000],
	}
	for kind: String in spec:
		r.eq(Progression.upgrade_max_level(bal, kind), 4, "%s has four levels" % kind)
		for lvl in 4:
			r.eq(Progression.upgrade_price(bal, kind, lvl), spec[kind][lvl], "%s price level %d" % [kind, lvl + 1])
		r.eq(Progression.upgrade_price(bal, kind, 4), -1, "%s no price past max" % kind)
	var save := SaveSchema.default_data()
	save["money"] = 999999
	for i in 4:
		Progression.buy_upgrade(save, bal, "gloves")
	var res := Progression.buy_upgrade(save, bal, "gloves")
	r.check(not res["ok"], "cannot buy past level 4")
	r.eq(res["reason"], "max", "reason: max")
	r.eq(save["money"], 999999 - 15200, "only four purchases charged")
	r.eq(Progression.upgrade_value(bal, "gloves", 4), 0.5, "gloves +50% at max (total, not stacked)")
	r.check(not Progression.buy_upgrade(save, bal, "jetpack")["ok"], "unknown upgrade rejected")


func test_neighborhood_unlock_by_stars() -> void:
	var save := SaveSchema.default_data()
	var res := GameData.get_neighborhood("residencial")
	r.check(Progression.is_neighborhood_unlocked(save, GameData.get_neighborhood("tranquilo")), "tranquilo open from start")
	r.check(not Progression.is_neighborhood_unlocked(save, res), "residencial locked at 0 stars")
	for i in 6:
		save["mission_stars"]["x%d" % i] = [true, true, true]
	r.eq(Progression.total_stars(save), 18, "18 stars")
	r.check(Progression.is_neighborhood_unlocked(save, res), "residencial opens at 18 stars")
	r.check(not Progression.is_neighborhood_unlocked(save, GameData.get_neighborhood("exclusivo")), "exclusivo still locked")


func test_mission_ladder() -> void:
	var saved := GameState.data
	GameState.data = SaveSchema.default_data()
	var ids := GameData.missions.map(func(m: Dictionary) -> String: return m["id"])
	var expected_ids := []
	for i in ids.size():
		expected_ids.append("m%02d" % (i + 1))
	r.eq(ids, expected_ids, "missions in order m01..m%02d" % ids.size())
	r.check(GameState.is_mission_playable("m01"), "m01 playable at start")
	r.check(not GameState.is_mission_playable("m02"), "m02 locked at start")
	r.eq(GameState.next_mission_id(), "m01", "next is m01")
	# Escaping without the main objective does not unlock the next one.
	var m1 := GameData.get_mission("m01")
	var hood := GameData.get_neighborhood("tranquilo")
	Progression.apply_result(GameState.data, m1, hood, {"run_id": "a", "escaped": true, "main_done": false, "secondary": [true, true], "loot_value": 100}, "m02")
	r.check(not GameState.is_mission_playable("m02"), "m02 still locked without main objective")
	Progression.apply_result(GameState.data, m1, hood, {"run_id": "b", "escaped": true, "main_done": true, "secondary": [false, false], "loot_value": 100}, "m02")
	r.check(GameState.is_mission_playable("m02"), "m02 unlocked after main objective")
	r.eq(GameState.next_mission_id(), "m02", "next is m02")
	# Numbers restart at 1 in each neighborhood and never exceed its planned count;
	# neighborhoods come in order (all Tranquilo, then Residencial, then Exclusivo).
	var counts := {}
	var hood_order := ["tranquilo", "residencial", "exclusivo"]
	var last_hood := 0
	for m: Dictionary in GameData.missions:
		var h: String = m["neighborhood"]
		r.check(hood_order.has(h), "%s: known neighborhood" % m["id"])
		r.check(hood_order.find(h) >= last_hood, "%s: neighborhoods in order" % m["id"])
		last_hood = hood_order.find(h)
		counts[h] = int(counts.get(h, 0)) + 1
		r.eq(int(m["number"]), counts[h], "%s: number within its neighborhood" % m["id"])
	for h: String in counts:
		r.check(counts[h] <= int(GameData.get_neighborhood(h)["mission_count"]), "%s: no more missions than planned" % h)
	GameState.data = saved


func test_not_pinned_objective() -> void:
	var t := ObjectiveTracker.new({"main": {}, "secondary": [{"type": "not_pinned"}, {"type": "loot_value", "value": 10}]})
	var inv := Inventory.new(10)
	r.check(t.secondary_results(inv)[0], "not pinned yet")
	t.pinned = true
	r.check(not t.secondary_results(inv)[0], "pinned fails it")
	r.check(t.is_failed(t.secondary[0]), "reported as failed")
