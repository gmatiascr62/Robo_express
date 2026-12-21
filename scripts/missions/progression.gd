class_name Progression
extends RefCounted
## Pure progression/economy rules, operating on the save dictionary.
## Kept free of nodes so it can be unit-tested.


static func upgrade_value(balance: Dictionary, kind: String, level: int) -> float:
	var levels: Array = balance.get("upgrades", {}).get(kind, {}).get("levels", [0])
	return float(levels[clampi(level, 0, levels.size() - 1)])


static func get_stars(save: Dictionary, mission_id: String) -> Array:
	return (save["mission_stars"].get(mission_id, [false, false, false]) as Array).duplicate()


static func total_stars(save: Dictionary) -> int:
	var total := 0
	for id: String in save["mission_stars"]:
		for s: bool in save["mission_stars"][id]:
			total += int(s)
	return total


## Applies a finished mission to the save.
## outcome keys: run_id, escaped, main_done, secondary (Array[bool]), loot_value.
## Returns a report: loot_money, stars, new_stars, star_reward, unlocked, duplicate.
static func apply_result(save: Dictionary, mission: Dictionary, neighborhood: Dictionary,
		outcome: Dictionary, next_id: String) -> Dictionary:
	var id: String = mission["id"]
	var report := {
		"loot_money": 0,
		"stars": get_stars(save, id),
		"new_stars": [false, false, false],
		"star_reward": 0,
		"unlocked": "",
		"duplicate": false,
	}
	var run_id: String = outcome.get("run_id", "")
	if run_id != "" and run_id == save.get("last_run_id", ""):
		report["duplicate"] = true
		return report
	save["last_run_id"] = run_id
	save["stats"]["missions_finished"] += 1
	if not outcome.get("escaped", false):
		return report

	save["stats"]["missions_escaped"] += 1
	var loot := maxi(0, int(outcome.get("loot_value", 0)))
	save["money"] += loot
	report["loot_money"] = loot
	if not outcome.get("main_done", false):
		return report

	var secondary: Array = outcome.get("secondary", [false, false])
	var earned := [true, bool(secondary[0]), bool(secondary[1])]
	var stars: Array = report["stars"]
	var reward_each := int(neighborhood.get("star_reward", 0))
	for i in 3:
		if earned[i] and not stars[i]:
			stars[i] = true
			report["new_stars"][i] = true
			report["star_reward"] += reward_each
	save["mission_stars"][id] = stars
	save["money"] += report["star_reward"]
	if next_id != "" and not save["unlocked_missions"].has(next_id):
		save["unlocked_missions"].append(next_id)
		report["unlocked"] = next_id
	return report
