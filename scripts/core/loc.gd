class_name Loc
extends RefCounted
## Translations. The game is written in Spanish (the source language); English
## comes from data/i18n/en.json ({"texto en español": "English text"}), loaded
## by the Lang autoload. Wrap every player-facing string in Loc.t(...).
## Format strings are translated before formatting, then filled with %.

const CATALOG_PATH := "res://data/i18n/en.json"


static func t(text: String) -> String:
	# Spanish is the source text. Returning it directly also avoids Godot's
	# fallback locale ("en"), which would show English for a Spanish phone.
	if lang() == "es":
		return text
	return String(TranslationServer.translate(text))


## "es" or "en": the language the game is shown in.
static func lang() -> String:
	return "es" if TranslationServer.get_locale().begins_with("es") else "en"


## "auto" follows the phone: Spanish if the phone is in Spanish, else English.
static func resolve(setting: String, phone_language: String) -> String:
	if setting == "es" or setting == "en":
		return setting
	return "es" if phone_language.begins_with("es") else "en"


static func load_catalog() -> Translation:
	var tr := Translation.new()
	tr.locale = "en"
	var f := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if f == null:
		push_error("Falta el catálogo de traducciones: %s" % CATALOG_PATH)
		return tr
	var data: Variant = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		for key: String in data:
			if not key.begins_with("_"):
				tr.add_message(key, String(data[key]))
	return tr
