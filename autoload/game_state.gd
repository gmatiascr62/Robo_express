extends Node
## Player progress for the whole game (money, stars, upgrades, settings).
## Wraps the save dictionary and persists it through SaveManager.

signal changed

var data: Dictionary = {}
var current_mission_id := "m01"


func _ready() -> void:
	data = SaveManager.load_data()


func save() -> void:
	SaveManager.save_data(data)
	changed.emit()


func reset_progress() -> void:
	data = SaveSchema.default_data()
	save()


func money() -> int:
	return int(data["money"])


func total_stars() -> int:
	return Progression.total_stars(data)


func mission_stars(id: String) -> Array:
	return Progression.get_stars(data, id)


func is_mission_playable(id: String) -> bool:
	var mission := GameData.get_mission(id)
	if mission.is_empty() or not data["unlocked_missions"].has(id):
		return false
	var hood := GameData.get_neighborhood(mission.get("neighborhood", ""))
	return total_stars() >= int(hood.get("unlock_stars", 0))


## First playable mission whose main objective is not done yet, else the last playable one.
func next_mission_id() -> String:
	var last := ""
	for m: Dictionary in GameData.missions:
		var id: String = m["id"]
		if not is_mission_playable(id):
			continue
		last = id
		if not mission_stars(id)[0]:
			return id
	return last


func upgrade_level(kind: String) -> int:
	return int(data["upgrades"].get(kind, 0))


func backpack_capacity() -> int:
	return int(Progression.upgrade_value(GameData.balance, "backpack", upgrade_level("backpack")))


func speed_multiplier() -> float:
	return 1.0 + Progression.upgrade_value(GameData.balance, "shoes", upgrade_level("shoes"))


func steal_speed_multiplier() -> float:
	return 1.0 + Progression.upgrade_value(GameData.balance, "gloves", upgrade_level("gloves"))


func sfx_volume() -> float:
	return float(data["settings"]["sfx_volume"])


func apply_mission_result(mission: Dictionary, outcome: Dictionary) -> Dictionary:
	var hood := GameData.get_neighborhood(mission.get("neighborhood", ""))
	if String(mission["id"]).begins_with("dev_"):
		# Development missions never touch the real progress.
		return Progression.apply_result(data.duplicate(true), mission, hood, outcome, "")
	var report := Progression.apply_result(data, mission, hood, outcome,
			GameData.next_mission_id(mission["id"]))
	if not report["duplicate"]:
		save()
	return report
