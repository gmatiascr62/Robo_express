extends RefCounted
## Language: automatic choice, English catalog coverage and English formatting.

var r


func _catalog() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Loc.CATALOG_PATH))


func _placeholders(s: String) -> Array:
	var re := RegEx.create_from_string("%[-0-9.]*[sdf%]")
	return re.search_all(s).map(func(m: RegExMatch) -> String: return m.get_string())


func test_resolve_follows_phone_unless_forced() -> void:
	r.eq(Loc.resolve("auto", "es"), "es", "Spanish phone -> Spanish")
	r.eq(Loc.resolve("auto", "en"), "en", "English phone -> English")
	r.eq(Loc.resolve("auto", "pt"), "en", "any other language -> English")
	r.eq(Loc.resolve("auto", ""), "en", "unknown -> English")
	r.eq(Loc.resolve("es", "fr"), "es", "forced Spanish")
	r.eq(Loc.resolve("en", "es"), "en", "forced English")


func test_save_has_language_setting() -> void:
	r.eq(SaveSchema.default_data()["settings"]["language"], "auto", "default is automatic")
	var old := SaveSchema.default_data()
	old["settings"].erase("language")
	r.eq(SaveSchema.migrate(old)["settings"].get("language"), "auto", "old saves get automatic")
	old["settings"]["language"] = "klingon"
	r.eq(SaveSchema.migrate(old)["settings"]["language"], "auto", "unknown value -> automatic")


func test_catalog_placeholders_match() -> void:
	var cat := _catalog()
	var bad := []
	for k: String in cat:
		if not k.begins_with("_") and _placeholders(k) != _placeholders(String(cat[k])):
			bad.append(k)
	r.eq(bad, [], "English keeps the same %d/%s as Spanish")


func test_every_data_text_is_translated() -> void:
	var cat := _catalog()
	var missing := []
	var all: Array = GameData.missions.duplicate()
	all.append(GameData.get_mission("tutorial"))
	for m: Dictionary in all:
		for t: String in [m["title"], m["description"]] + Array(m.get("hints", [])):
			if not cat.has(t):
				missing.append(t)
	for it: Dictionary in GameData.items.values():
		if not cat.has(it["name"]):
			missing.append(it["name"])
	for n: Dictionary in GameData.neighborhoods:
		if not cat.has(n["name"]):
			missing.append(n["name"])
	r.eq(missing, [], "missions, items and neighborhoods have English")


func test_every_code_text_is_translated() -> void:
	var cat := _catalog()
	var re := RegEx.create_from_string("Loc\\.t\\(\"((?:[^\"\\\\]|\\\\.)*)\"")
	var missing := []
	for dir: String in ["res://scripts", "res://autoload"]:
		for path in _gd_files(dir):
			for m in re.search_all(FileAccess.get_file_as_string(path)):
				var s := m.get_string(1).c_unescape()
				if not cat.has(s):
					missing.append(s)
	r.eq(missing, [], "every Loc.t(\"...\") text has English")


func _gd_files(dir: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_gd_files(dir.path_join(d)))
	return out


func test_english_mode() -> void:
	TranslationServer.set_locale("en")
	r.eq(Loc.lang(), "en", "English active")
	r.eq(Loc.t("JUGAR"), "PLAY", "button translated")
	r.eq(Loc.t("Misión %d: %s") % [1, Loc.t("La siesta de Don Roberto")], "Mission 1: Don Roberto's Nap", "format + mission title")
	r.eq(Format.money(52400), "$52,400", "English thousands separator")
	r.eq(Loc.t("Texto que no existe"), "Texto que no existe", "unknown text stays as is")
	var tracker := ObjectiveTracker.new(GameData.get_mission("m01")["objectives"])
	r.check(tracker.describe(tracker.main).begins_with("Steal: "), "objective in English")
	TranslationServer.set_locale("es")
	r.eq(Loc.t("JUGAR"), "JUGAR", "back to Spanish")
	r.eq(Format.money(52400), "$52.400", "Spanish thousands separator")


func test_set_language_applies_and_saves() -> void:
	GameState.set_language("en")
	r.eq(TranslationServer.get_locale(), "en", "English applied")
	r.eq(SaveManager.load_data()["settings"]["language"], "en", "choice saved")
	GameState.set_language("es")
	r.eq(Loc.lang(), "es", "Spanish applied")
	GameState.data["settings"]["language"] = "auto"
	TranslationServer.set_locale("es")


## A phone in Spanish must not get English through Godot's automatic translation
## of Label/Button texts (bug seen on a real phone in version 0.10.0).
func test_no_automatic_translation_of_controls() -> void:
	r.eq(ProjectSettings.get_setting("internationalization/locale/fallback"), "es", "fallback locale is Spanish")
	var l := UiTheme.label("JUGAR")
	(Engine.get_main_loop() as SceneTree).root.add_child(l)
	TranslationServer.set_locale("es")
	r.eq(l.atr("JUGAR"), "JUGAR", "Spanish phone: label not auto-translated")
	TranslationServer.set_locale("es_AR")
	r.eq(l.atr("JUGAR"), "JUGAR", "es_AR: label not auto-translated")
	r.eq(Loc.t("JUGAR"), "JUGAR", "es_AR counts as Spanish")
	TranslationServer.set_locale("en")
	r.eq(l.atr("JUGAR"), "JUGAR", "English: only Loc.t translates (no double translation)")
	TranslationServer.set_locale("es")
	l.free()
