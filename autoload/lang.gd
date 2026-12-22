extends Node
## Chooses the game language at start (phone language or the AJUSTES choice).

var catalog: Translation


func _ready() -> void:
	# Translation is done only by Loc.t(). Godot's automatic translation of
	# Label/Button texts would use the fallback locale ("en") on a Spanish phone,
	# because there is no "es" catalog, and show a mix of both languages.
	get_tree().root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	catalog = Loc.load_catalog()
	TranslationServer.add_translation(catalog)
	apply()


## Applies GameState's "language" setting ("auto", "es" or "en").
func apply() -> void:
	var setting := String(GameState.data["settings"].get("language", "auto"))
	TranslationServer.set_locale(Loc.resolve(setting, OS.get_locale_language()))
