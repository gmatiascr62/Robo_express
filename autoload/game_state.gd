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
	# A Google Play purchase is not "progress": it survives a reset (and is
	# re-checked with Google Play at every start anyway).
	var owned := bool(data.get("ads", {}).get("remove_ads_owned", false))
	data = SaveSchema.default_data()
	data["ads"]["remove_ads_owned"] = owned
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


func music_volume() -> float:
	return float(data["settings"]["music_volume"])


func show_fps() -> bool:
	return bool(data["settings"].get("show_fps", false))


func language_setting() -> String:
	return String(data["settings"].get("language", "auto"))


## "auto", "es" or "en".
func set_language(value: String) -> void:
	data["settings"]["language"] = value
	Lang.apply()
	save()


func set_show_fps(value: bool) -> void:
	data["settings"]["show_fps"] = value
	FpsOverlay.apply()
	save()


## Changes a volume ("music" or "sfx", 0..1) and applies it right away.
## Pass persist=false while a slider is being dragged and save at the end.
func set_volume(kind: String, value: float, persist: bool = true) -> void:
	data["settings"][kind + "_volume"] = clampf(value, 0.0, 1.0)
	if kind == "music":
		Music.apply_volume()
	else:
		Sfx.apply_volume()
	if persist:
		save()


func upgrade_price(kind: String) -> int:
	return Progression.upgrade_price(GameData.balance, kind, upgrade_level(kind))


func upgrade_max_level(kind: String) -> int:
	return Progression.upgrade_max_level(GameData.balance, kind)


func buy_upgrade(kind: String) -> Dictionary:
	var result := Progression.buy_upgrade(data, GameData.balance, kind)
	if result["ok"]:
		save()
	return result


func is_neighborhood_unlocked(id: String) -> bool:
	return Progression.is_neighborhood_unlocked(data, GameData.get_neighborhood(id))


func missions_in(neighborhood_id: String) -> Array:
	return GameData.missions.filter(func(m: Dictionary) -> bool:
		return m.get("neighborhood", "") == neighborhood_id)


func apply_mission_result(mission: Dictionary, outcome: Dictionary) -> Dictionary:
	var hood := GameData.get_neighborhood(mission.get("neighborhood", ""))
	if GameData.is_practice(String(mission["id"])):
		# Practice houses never touch the real progress (only remember the tutorial).
		if mission["id"] == "tutorial" and outcome.get("escaped", false) and not data["tutorial"]["house_done"]:
			data["tutorial"]["house_done"] = true
			save()
		return Progression.apply_result(data.duplicate(true), mission, hood, outcome, "")
	var report := Progression.apply_result(data, mission, hood, outcome,
			GameData.next_mission_id(mission["id"]))
	if not report["duplicate"]:
		save()
	return report
