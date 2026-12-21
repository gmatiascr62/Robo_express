extends RefCounted

var r
var mission := {"id": "m01", "neighborhood": "tranquilo"}
var hood := {"star_reward": 200}


func _outcome(run: String, escaped: bool, main: bool, sec: Array, loot: int) -> Dictionary:
	return {"run_id": run, "escaped": escaped, "main_done": main, "secondary": sec, "loot_value": loot}


func test_escape_without_main_keeps_loot_no_stars() -> void:
	var save := SaveSchema.default_data()
	var rep := Progression.apply_result(save, mission, hood, _outcome("a", true, false, [true, true], 450), "m02")
	r.eq(save["money"], 450, "loot sold")
	r.eq(rep["stars"], [false, false, false], "no stars without main objective")
	r.eq(rep["star_reward"], 0, "no star reward")
	r.check(not save["unlocked_missions"].has("m02"), "next mission stays locked")


func test_stars_paid_once() -> void:
	var save := SaveSchema.default_data()
	var rep := Progression.apply_result(save, mission, hood, _outcome("a", true, true, [true, false], 550), "m02")
	r.eq(rep["new_stars"], [true, true, false], "two new stars")
	r.eq(rep["star_reward"], 400, "200 per new star")
	r.eq(save["money"], 950, "loot + star reward")
	r.check(save["unlocked_missions"].has("m02"), "next mission unlocked")
	# Repeat with the same stars: loot again, no star reward.
	rep = Progression.apply_result(save, mission, hood, _outcome("b", true, true, [true, false], 300), "m02")
	r.eq(rep["star_reward"], 0, "repeated stars are not paid again")
	r.eq(save["money"], 1250, "only loot added on repeat")
	# Third star later.
	rep = Progression.apply_result(save, mission, hood, _outcome("c", true, true, [false, true], 0), "m02")
	r.eq(rep["new_stars"], [false, false, true], "only the missing star is new")
	r.eq(rep["star_reward"], 200, "paid for the new star only")
	r.eq(Progression.total_stars(save), 3, "three stars total")


func test_duplicate_result_ignored() -> void:
	var save := SaveSchema.default_data()
	Progression.apply_result(save, mission, hood, _outcome("same", true, true, [true, true], 500), "")
	var money: int = save["money"]
	var rep := Progression.apply_result(save, mission, hood, _outcome("same", true, true, [true, true], 500), "")
	r.check(rep["duplicate"], "second application flagged as duplicate")
	r.eq(save["money"], money, "money not duplicated")


func test_caught_or_timeout_loses_only_loot() -> void:
	var save := SaveSchema.default_data()
	save["money"] = 1000
	save["upgrades"]["shoes"] = 2
	save["mission_stars"]["m01"] = [true, false, false]
	Progression.apply_result(save, mission, hood, _outcome("x", false, true, [true, true], 900), "m02")
	r.eq(save["money"], 1000, "money kept")
	r.eq(save["upgrades"]["shoes"], 2, "upgrades kept")
	r.eq(save["mission_stars"]["m01"], [true, false, false], "stars kept")


func test_upgrade_levels_are_totals() -> void:
	var bal := {"upgrades": {"shoes": {"levels": [0.0, 0.1, 0.2, 0.3, 0.4]}, "backpack": {"levels": [10, 15, 20, 25, 30]}}}
	r.eq(Progression.upgrade_value(bal, "shoes", 2), 0.2, "level 2 = +20% total")
	r.eq(Progression.upgrade_value(bal, "backpack", 4), 30.0, "max backpack")
	r.eq(Progression.upgrade_value(bal, "backpack", 9), 30.0, "level clamped")
