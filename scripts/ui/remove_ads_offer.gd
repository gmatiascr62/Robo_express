class_name RemoveAdsOffer
extends VBoxContainer
## "QUITAR ANUNCIOS" (one-time Google Play purchase) plus "RESTAURAR COMPRAS".
## Hidden unless Google Play Billing really works on this device (Billing
## autoload); once owned it only shows that interstitials are off. The game
## never decides that something was bought: it waits for Billing, which only
## trusts what Google Play reports.

## Set before adding to the tree when the offer sits on the art background.
var on_dark := false
var _buy: Button
var _restore: Button
var _owned_label: Label
var _note: Label
var _busy := false


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 6)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	_buy = UiTheme.button("", _on_buy, 380)
	_buy.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.YELLOW))
	row.add_child(_buy)
	_restore = UiTheme.button("RESTAURAR COMPRAS", _on_restore, 320)
	row.add_child(_restore)
	_owned_label = UiTheme.label("Anuncios entre misiones: quitados. ¡Gracias por tu apoyo!", 22,
		Color.WHITE if on_dark else UiTheme.GREEN.darkened(0.25), on_dark)
	_owned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_owned_label)
	_note = UiTheme.label("", 18, Color.WHITE if on_dark else UiTheme.INK.lightened(0.3), on_dark)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_note)
	Billing.state_changed.connect(_refresh)
	Billing.purchase_result.connect(_on_result)
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	var owned := Billing.owns_remove_ads()
	visible = owned or Billing.is_available()
	_owned_label.visible = owned
	_buy.visible = not owned
	_restore.visible = not owned
	_buy.disabled = _busy
	_restore.disabled = _busy
	_buy.text = Loc.t("QUITAR ANUNCIOS · %s") % Billing.price_text()
	if not owned and not _busy:
		_note.text = Loc.t("Pago único: quita los anuncios entre misiones. Los anuncios con premio siguen siendo opcionales.")
	elif owned:
		_note.text = ""


func _on_buy() -> void:
	_busy = true
	_note.text = Loc.t("Abriendo Google Play…")
	_refresh()
	Billing.buy()


func _on_restore() -> void:
	_busy = true
	_note.text = Loc.t("Consultando tus compras…")
	_refresh()
	Billing.restore()


func _on_result(kind: String) -> void:
	if not is_inside_tree():
		return
	_busy = false
	var messages := {
		"purchased": "¡Listo! Ya no hay anuncios entre misiones.",
		"restored": "Compra restaurada: sin anuncios entre misiones.",
		"pending": "El pago está pendiente: se activa cuando Google Play lo confirme.",
		"canceled": "Compra cancelada.",
		"not_found": "No hay compras para restaurar en esta cuenta.",
		"error": "No se pudo completar. Probá de nuevo más tarde.",
	}
	_refresh()
	_note.text = Loc.t(String(messages.get(kind, messages["error"])))
	if kind == "purchased" or kind == "restored":
		Sfx.play("win")
