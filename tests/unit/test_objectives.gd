extends RefCounted

var r


func test_mission_one_objectives() -> void:
	var t := ObjectiveTracker.new(GameData.get_mission("m01")["objectives"])
	var inv := Inventory.new(10)
	r.check(not t.main_done(inv), "main not done at start")
	r.eq(t.secondary_results(inv), [false, true], "loot pending, not-discovered holds")
	inv.add(Inventory.make_entry("gold_watch", GameData.get_item("gold_watch"), true))
	r.check(t.main_done(inv), "main done after stealing the gold watch")
	r.check(not t.secondary_results(inv)[0], "gold watch alone is not enough loot (non-trivial)")
	inv.add(Inventory.make_entry("phone", GameData.get_item("phone"), false))
	r.check(t.secondary_results(inv)[0], "watch + phone reaches $500")
	t.discovered = true
	r.check(not t.secondary_results(inv)[1], "discovered fails the stealth objective")
	r.check(t.is_failed(t.secondary[1]), "reported as failed")
