extends Node
## Chooses the game language at start (phone language or the AJUSTES choice).

var catalog: Translation


func _ready() -> void:
	catalog = Loc.load_catalog()
	TranslationServer.add_translation(catalog)
	apply()


## Applies GameState's "language" setting ("auto", "es" or "en").
func apply() -> void:
	var setting := String(GameState.data["settings"].get("language", "auto"))
	TranslationServer.set_locale(Loc.resolve(setting, OS.get_locale_language()))
