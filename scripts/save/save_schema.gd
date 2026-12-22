class_name SaveSchema
extends RefCounted
## Versioned save format. Bump CURRENT_VERSION and add a step in migrate()
## whenever the structure changes, so old saves keep working.

const CURRENT_VERSION := 2


static func default_data() -> Dictionary:
	return {
		"version": CURRENT_VERSION,
		"money": 0,
		# mission_id -> [main_star, secondary_1_star, secondary_2_star]
		"mission_stars": {},
		"unlocked_missions": ["m01"],
		"upgrades": {"backpack": 0, "shoes": 0, "gloves": 0},
		"settings": {"music_volume": 0.8, "sfx_volume": 0.8, "show_fps": false, "language": "auto"},
		"tutorial": {"completed": false, "house_done": false},
		# Kept now so Phase 4 (ads) can enforce limits without a migration.
		"ads": {
			"rewarded_day": "",
			"rewarded_count": 0,
			"last_interstitial_unix": 0,
			"missions_since_interstitial": 0,
			# Only ever set by a verified Play Billing purchase (not implemented yet).
			"remove_ads_owned": false,
		},
		"stats": {"missions_finished": 0, "missions_escaped": 0},
		# Guards against applying the same mission result twice.
		"last_run_id": "",
	}


## Returns a save upgraded to CURRENT_VERSION with every missing key filled in.
static func migrate(raw: Dictionary) -> Dictionary:
	var version := int(raw.get("version", 0))
	var data := raw.duplicate(true)
	# v2 (Phase 4): ads.missions_since_interstitial. Missing keys are filled with
	# defaults by _merge_into below; starting at 0 means an existing player sees no
	# interstitial until three more missions are finished.
	# Future migrations go here, e.g.:
	# if version < 3:
	#     data["new_field"] = ...
	if version > CURRENT_VERSION:
		push_warning("Partida guardada con una versión más nueva (%d)." % version)
	var result := default_data()
	_merge_into(result, data)
	result["version"] = CURRENT_VERSION
	_sanitize(result)
	return result


static func _merge_into(target: Dictionary, source: Dictionary) -> void:
	for key: Variant in source:
		if target.has(key) and target[key] is Dictionary and source[key] is Dictionary:
			_merge_into(target[key], source[key])
		else:
			target[key] = source[key]


static func _sanitize(data: Dictionary) -> void:
	data["money"] = maxi(0, int(data["money"]))
	if not String(data["settings"].get("language", "")) in ["auto", "es", "en"]:
		data["settings"]["language"] = "auto"
	for kind: String in data["upgrades"]:
		data["upgrades"][kind] = clampi(int(data["upgrades"][kind]), 0, 4)
	for id: String in data["mission_stars"]:
		var stars: Array = data["mission_stars"][id]
		var fixed: Array = [false, false, false]
		for i in mini(3, stars.size()):
			fixed[i] = bool(stars[i])
		data["mission_stars"][id] = fixed
