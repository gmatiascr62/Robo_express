extends ScreenBase
## AJUSTES: music and sound volume, FPS counter, privacy, credits and resetting progress.

var _modal: Control


func _init() -> void:
	screen_title = "AJUSTES"


func _build(box: VBoxContainer) -> void:
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(800, 0)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	panel.add_child(v)
	v.add_child(_volume_row("Música", "music", GameState.music_volume()))
	v.add_child(_volume_row("Efectos", "sfx", GameState.sfx_volume()))
	var lang := UiTheme.button(_language_text(), func() -> void:
		var order := ["auto", "es", "en"]
		GameState.set_language(order[(order.find(GameState.language_setting()) + 1) % order.size()])
		# Rebuild the screen so every text shows in the new language.
		get_tree().reload_current_scene(), 360)
	var toggles := HBoxContainer.new()
	toggles.alignment = BoxContainer.ALIGNMENT_CENTER
	toggles.add_theme_constant_override("separation", 20)
	v.add_child(toggles)
	toggles.add_child(lang)
	var fps := UiTheme.button(_fps_text(), func() -> void: pass, 360)
	fps.pressed.connect(func() -> void:
		GameState.set_show_fps(not GameState.show_fps())
		fps.text = _fps_text())
	toggles.add_child(fps)
	if AdManager.can_change_consent():
		var consent := UiTheme.button("PRIVACIDAD DE ANUNCIOS", AdManager.change_consent, 400)
		consent.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(consent)
	# "Quitar anuncios" + "Restaurar compras" (hidden where Billing is unavailable).
	v.add_child(RemoveAdsOffer.new())
	var links := HBoxContainer.new()
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	links.add_theme_constant_override("separation", 20)
	v.add_child(links)
	var privacy_url := String(_app_info().get("privacy_url", ""))
	if privacy_url != "":
		links.add_child(UiTheme.button("POLÍTICA DE PRIVACIDAD", func() -> void: OS.shell_open(privacy_url), 380))
	links.add_child(UiTheme.button("CRÉDITOS", _show_credits, 240))
	var reset := UiTheme.button("BORRAR PROGRESO", _ask_reset, 340)
	reset.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.RED.lightened(0.25)))
	reset.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(reset)
	var version_text := "Robo Express v%s" % ProjectSettings.get_setting("application/config/version", "?")
	if OS.is_debug_build():
		version_text += Loc.t("  ·  anuncios: %s") % Loc.t(AdManager.provider.provider_name())
	var version := UiTheme.label(version_text, 18, UiTheme.INK.lightened(0.35))
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(version)


## Language names stay in their own language; only "AUTOMÁTICO" is translated.
static func _language_text() -> String:
	var names := {"auto": Loc.t("AUTOMÁTICO"), "es": "ESPAÑOL", "en": "ENGLISH"}
	return Loc.t("IDIOMA: ") + String(names.get(GameState.language_setting(), "?"))


static func _fps_text() -> String:
	return Loc.t("CONTADOR DE FPS: ") + Loc.t("SÍ" if GameState.show_fps() else "NO")


func _volume_row(text: String, kind: String, value: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var l := UiTheme.label(text, 30)
	l.custom_minimum_size.x = 170
	row.add_child(l)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(420, 56)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_slider(slider)
	row.add_child(slider)
	var pct := UiTheme.label("%d%%" % roundi(value * 100.0), 26)
	pct.custom_minimum_size.x = 90
	row.add_child(pct)
	slider.value_changed.connect(func(v: float) -> void:
		pct.text = "%d%%" % roundi(v * 100.0)
		GameState.set_volume(kind, v, false))
	slider.drag_ended.connect(func(_changed: bool) -> void:
		GameState.save()
		if kind == "sfx":
			Sfx.play("steal"))
	return row


static func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.8, 0.77, 0.7)
	track.border_color = UiTheme.INK
	track.set_border_width_all(3)
	track.set_corner_radius_all(8)
	track.content_margin_top = 8
	track.content_margin_bottom = 8
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = UiTheme.YELLOW
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var img := Image.create(44, 44, false, Image.FORMAT_RGBA8)
	for y in 44:
		for x in 44:
			var d := Vector2(x - 21.5, y - 21.5).length()
			if d <= 21.0:
				img.set_pixel(x, y, UiTheme.INK if d > 17.0 else Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	slider.add_theme_icon_override("grabber", tex)
	slider.add_theme_icon_override("grabber_highlight", tex)


func _ask_reset() -> void:
	var parts := UiTheme.modal(self, Vector2(620, 0))
	_modal = parts[0]
	var box: VBoxContainer = parts[1]
	var t := UiTheme.label("¿Borrar todo el progreso?", 32)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var d := UiTheme.label("Se pierden el dinero, las estrellas, las misiones y las mejoras. No se puede deshacer.", 22)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size.x = 560
	box.add_child(d)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	row.add_child(UiTheme.button("CANCELAR", _close_modal, 220))
	var yes := UiTheme.button("BORRAR", func() -> void:
		var music := GameState.music_volume()
		var sfx := GameState.sfx_volume()
		GameState.reset_progress()
		# Audio preferences are not "progress": keep them.
		GameState.set_volume("music", music, false)
		GameState.set_volume("sfx", sfx)
		_close_modal()
		refresh_header()
		show_toast("Progreso borrado"), 220)
	yes.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.RED.lightened(0.25)))
	row.add_child(yes)


static func _app_info() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/app.json"))
	return parsed if parsed is Dictionary else {}


## Credits plus the license notices the MIT components require.
static func credits_text() -> String:
	var lines: Array = _app_info().get("credits", [])
	var out := "\n".join(PackedStringArray(lines.map(func(l: String) -> String: return Loc.t(l))))
	out += "\n\n── Godot Engine ──\n" + Engine.get_license_text()
	var poing := FileAccess.get_file_as_string("res://data/licenses/poing_godot_admob.txt")
	if poing != "":
		out += "\n── godot-admob-android (Poing Studios) ──\n" + poing
	var billing := FileAccess.get_file_as_string("res://data/licenses/godot_google_play_billing.txt")
	if billing != "":
		out += "\n── godot-google-play-billing ──\n" + billing
	out += "\n" + Loc.t("Google Mobile Ads SDK: sujeto a las condiciones de Google (developers.google.com/admob/terms).")
	out += "\n" + Loc.t("Google Play Billing Library: sujeta a las condiciones de Google (developer.android.com/google/play/billing).")
	return out


func _show_credits() -> void:
	var parts := UiTheme.modal(self, Vector2(900, 0))
	_modal = parts[0]
	var box: VBoxContainer = parts[1]
	var t := UiTheme.label("CRÉDITOS Y LICENCIAS", 32)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(840, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var text := UiTheme.label(credits_text(), 18)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 800
	scroll.add_child(text)
	var close := UiTheme.button("CERRAR", _close_modal, 220)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(close)


func _close_modal() -> void:
	if _modal:
		_modal.queue_free()
		_modal = null


func go_back() -> void:
	if _modal:
		_close_modal()
	else:
		super.go_back()
