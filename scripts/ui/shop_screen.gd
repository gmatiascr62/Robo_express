extends ScreenBase
## TIENDA: three permanent upgrades bought with in-game money only, plus the
## optional real-money "Quitar anuncios" (RemoveAdsOffer, Google Play).

const UPGRADES := [
	{"kind": "backpack", "name": "Mochila", "desc": "Más espacio para el botín"},
	{"kind": "shoes", "name": "Zapatillas", "desc": "Te movés más rápido"},
	{"kind": "gloves", "name": "Guantes", "desc": "Robás más rápido"},
]

var _row: HBoxContainer


func _init() -> void:
	screen_title = "TIENDA"


func _build(box: VBoxContainer) -> void:
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(center)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 24)
	center.add_child(_row)
	var hood: String = GameData.get_mission(GameState.next_mission_id()).get("neighborhood", "tranquilo")
	var offer := RewardedOffer.new("shop", AdManager.reward_for(hood), func(_amount: int) -> void:
		Sfx.play("win")
		_refresh())
	offer.on_dark = true
	box.add_child(offer)
	var note := UiTheme.label("Las mejoras son permanentes y solo se compran con el dinero del juego.", 20, Color.WHITE, true)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)
	# Real-money purchase (Google Play), only shown where Billing works.
	var remove_ads := RemoveAdsOffer.new()
	remove_ads.on_dark = true
	box.add_child(remove_ads)
	_refresh()


func _refresh() -> void:
	for c in _row.get_children():
		c.queue_free()
	for u: Dictionary in UPGRADES:
		_row.add_child(_card(u))
	refresh_header()


static func value_text(kind: String, level: int) -> String:
	var v := Progression.upgrade_value(GameData.balance, kind, level)
	if kind == "backpack":
		return Loc.t("%d espacios") % int(v)
	if kind == "shoes":
		return Loc.t("+%d%% velocidad") % roundi(v * 100.0)
	return Loc.t("+%d%% velocidad de robo") % roundi(v * 100.0)


func _card(u: Dictionary) -> PanelContainer:
	var kind: String = u["kind"]
	var level := GameState.upgrade_level(kind)
	var max_level := GameState.upgrade_max_level(kind)
	var price := GameState.upgrade_price(kind)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 400)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var icon := UpgradeIcon.new(kind)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(icon)
	var name_label := UiTheme.label(u["name"], 34)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_label)
	var desc := UiTheme.label(u["desc"], 20, UiTheme.INK.lightened(0.3))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(desc)
	var pips := LevelPips.new(level, max_level)
	pips.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(pips)
	var now := UiTheme.label(Loc.t("Ahora: ") + value_text(kind, level), 22)
	now.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(now)
	var next_text := Loc.t("Nivel máximo") if price < 0 else Loc.t("Siguiente: ") + value_text(kind, level + 1)
	var next := UiTheme.label(next_text, 22, UiTheme.GREEN.darkened(0.25))
	next.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(next)
	var buy := UiTheme.button(Loc.t("MÁXIMO") if price < 0 else Loc.t("COMPRAR ") + Format.money(price), func() -> void:
		_buy(kind), 300)
	buy.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buy.disabled = price < 0 or GameState.money() < price
	if price >= 0 and GameState.money() >= price:
		buy.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.GREEN.lightened(0.2)))
	v.add_child(buy)
	return panel


func _buy(kind: String) -> void:
	var res := GameState.buy_upgrade(kind)
	if res["ok"]:
		Sfx.play("win")
		show_toast("¡Mejora comprada!", UiTheme.GREEN.lightened(0.3))
	elif res["reason"] == "money":
		show_toast("No te alcanza la plata", UiTheme.RED.lightened(0.3))
	_refresh()


## Filled/empty boxes showing the purchased level.
class LevelPips extends Control:
	var level := 0
	var max_level := 4

	func _init(p_level: int, p_max: int) -> void:
		level = p_level
		max_level = p_max
		custom_minimum_size = Vector2(p_max * 44, 26)

	func _draw() -> void:
		for i in max_level:
			var r := Rect2(i * 44 + 4, 2, 36, 22)
			draw_rect(r, UiTheme.GREEN if i < level else Color(0.8, 0.77, 0.7))
			draw_rect(r, UiTheme.INK, false, 3.0)


## Simple drawn icon for each upgrade.
class UpgradeIcon extends Control:
	var kind := ""

	func _init(p_kind: String) -> void:
		kind = p_kind
		custom_minimum_size = Vector2(96, 84)

	func _draw() -> void:
		var c := size / 2.0
		match kind:
			"backpack":
				draw_rect(Rect2(c + Vector2(-26, -24), Vector2(52, 54)), Color("8a5a2b"))
				draw_rect(Rect2(c + Vector2(-26, -24), Vector2(52, 54)), UiTheme.INK, false, 4.0)
				draw_rect(Rect2(c + Vector2(-18, 4), Vector2(36, 18)), Color("a86f3c"))
				draw_rect(Rect2(c + Vector2(-18, 4), Vector2(36, 18)), UiTheme.INK, false, 3.0)
				draw_arc(c + Vector2(0, -24), 14, PI, TAU, 12, UiTheme.INK, 5.0)
			"shoes":
				var pts := PackedVector2Array([c + Vector2(-36, 18), c + Vector2(-30, -16), c + Vector2(-8, -16),
					c + Vector2(0, 0), c + Vector2(34, 6), c + Vector2(38, 18)])
				draw_colored_polygon(pts, UiTheme.RED)
				pts.append(pts[0])
				draw_polyline(pts, UiTheme.INK, 4.0)
				draw_rect(Rect2(c + Vector2(-38, 18), Vector2(78, 8)), Color.WHITE)
				draw_rect(Rect2(c + Vector2(-38, 18), Vector2(78, 8)), UiTheme.INK, false, 3.0)
				for i in 3:
					draw_line(c + Vector2(-60, -10 + i * 10), c + Vector2(-44, -10 + i * 10), UiTheme.INK, 3.0)
			_:
				# Glove: four rounded fingers, a palm, a thumb and a cuff.
				var glove := Color("f4f1e8")
				for i in 4:
					var fx := -20.0 + i * 13.0
					var top := -30.0 + absf(i - 1.5) * 4.0
					var finger := Rect2(c + Vector2(fx - 5.5, top), Vector2(11, 34 - top * 0.2))
					draw_rect(finger, glove)
					draw_rect(finger, UiTheme.INK, false, 3.0)
					draw_circle(c + Vector2(fx, top), 5.5, glove)
					draw_arc(c + Vector2(fx, top), 5.5, PI, TAU, 8, UiTheme.INK, 3.0)
				var palm := Rect2(c + Vector2(-27, -2), Vector2(54, 30))
				draw_rect(palm, glove)
				draw_rect(palm, UiTheme.INK, false, 3.0)
				draw_set_transform(c + Vector2(-26, 8), -0.6)
				draw_rect(Rect2(-6, -16, 12, 26), glove)
				draw_rect(Rect2(-6, -16, 12, 26), UiTheme.INK, false, 3.0)
				draw_set_transform(Vector2.ZERO)
				var cuff := Rect2(c + Vector2(-24, 28), Vector2(48, 12))
				draw_rect(cuff, UiTheme.RED)
				draw_rect(cuff, UiTheme.INK, false, 3.0)
