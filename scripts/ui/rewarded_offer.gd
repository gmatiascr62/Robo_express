class_name RewardedOffer
extends VBoxContainer
## Optional "watch an ad for money" button. Only visible while AdManager can
## really offer a rewarded ad (loaded, under the daily limit, not in gameplay).
## Money is added by AdManager when the SDK confirms the reward.

var placement := ""
var amount := 0
var on_granted: Callable
## Set before adding to the tree when the offer sits on the art background.
var on_dark := false
var _button: Button
var _note: Label
var _busy := false
var _used := false


func _init(p_placement: String, p_amount: int, p_on_granted: Callable = Callable()) -> void:
	placement = p_placement
	amount = p_amount
	on_granted = p_on_granted
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 4)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_button = UiTheme.button(Loc.t("VER ANUNCIO: +%s") % Format.money(amount), _watch, 360)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.add_theme_stylebox_override("normal", UiTheme.box(Color("8fc1e3")))
	_button.add_theme_stylebox_override("hover", UiTheme.box(Color("8fc1e3").lightened(0.15)))
	add_child(_button)
	_note = UiTheme.label("", 18, Color.WHITE if on_dark else UiTheme.INK.lightened(0.3), on_dark)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_note)
	AdManager.rewarded_availability_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	var available := not _used and not _busy and AdManager.can_offer_rewarded()
	visible = available or _busy or _used
	_button.visible = not _used
	_button.disabled = _busy
	if not _used:
		_note.text = Loc.t("Opcional · quedan %d hoy") % AdManager.rewarded_remaining_today()


func _watch() -> void:
	if _busy:
		return
	_busy = true
	_refresh()
	AdManager.show_rewarded(placement, amount, func(granted: bool, got: int) -> void:
		_busy = false
		if granted:
			_used = true
			_note.text = Loc.t("¡Recompensa recibida: +%s!") % Format.money(got)
			_note.add_theme_color_override("font_color", UiTheme.GREEN.lightened(0.4) if on_dark else UiTheme.GREEN.darkened(0.2))
			if on_granted.is_valid():
				on_granted.call(got)
		elif is_inside_tree():
			_note.text = Loc.t("Sin recompensa (el anuncio no se completó)")
		_refresh())
