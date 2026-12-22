class_name Progression
extends RefCounted
## Pure progression/economy rules, operating on the save dictionary.
## Kept free of nodes so it can be unit-tested.


static func upgrade_value(balance: Dictionary, kind: String, level: int) -> float:
	var levels: Array = balance.get("upgrades", {}).get(kind, {}).get("levels", [0])
	return float(levels[clampi(level, 0, levels.size() - 1)])


## Number of purchasable levels for an upgrade (level 0 is the free starting one).
static func upgrade_max_level(balance: Dictionary, kind: String) -> int:
	return (balance.get("upgrades", {}).get(kind, {}).get("prices", []) as Array).size()


## Price to go from `level` to `level + 1`, or -1 when already at the top.
static func upgrade_price(balance: Dictionary, kind: String, level: int) -> int:
	var prices: Array = balance.get("upgrades", {}).get(kind, {}).get("prices", [])
	if level < 0 or level >= prices.size():
		return -1
	return int(prices[level])


## Buys the next level of an upgrade if affordable. Mutates `save` only on success.
## Returns {ok, reason ("", "unknown", "max", "money"), price, level}.
static func buy_upgrade(save: Dictionary, balance: Dictionary, kind: String) -> Dictionary:
	if not balance.get("upgrades", {}).has(kind):
		return {"ok": false, "reason": "unknown", "price": -1, "level": 0}
	var level := int(save["upgrades"].get(kind, 0))
	var price := upgrade_price(balance, kind, level)
	if price < 0:
		return {"ok": false, "reason": "max", "price": -1, "level": level}
	if int(save["money"]) < price:
		return {"ok": false, "reason": "money", "price": price, "level": level}
	save["money"] = int(save["money"]) - price
	save["upgrades"][kind] = level + 1
	return {"ok": true, "reason": "", "price": price, "level": level + 1}


static func is_neighborhood_unlocked(save: Dictionary, neighborhood: Dictionary) -> bool:
	return total_stars(save) >= int(neighborhood.get("unlock_stars", 0))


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
