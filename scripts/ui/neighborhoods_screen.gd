extends ScreenBase
## BARRIOS: pick a neighborhood (unlocked by total stars) and one of its missions.

var selected := "tranquilo"
var _tabs: HBoxContainer
var _grid: GridContainer
var _scroll: ScrollContainer
var _footer: Label
var _modal: Control


func _init() -> void:
	screen_title = "BARRIOS"


func _build(box: VBoxContainer) -> void:
	# Open the neighborhood of the next mission by default.
	var next := GameData.get_mission(GameState.next_mission_id())
	selected = next.get("neighborhood", "tranquilo")
	_tabs = HBoxContainer.new()
	_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	_tabs.add_theme_constant_override("separation", 16)
	box.add_child(_tabs)
	# Scrolls when a neighborhood has more than two rows of missions.
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 12
	box.add_child(_scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(center)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 16)
	center.add_child(_grid)
	_footer = UiTheme.label("", 22, Color.WHITE, true)
	_footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_footer)
	_refresh()


func _refresh() -> void:
	for c in _tabs.get_children():
		c.queue_free()
	for c in _grid.get_children():
		c.queue_free()
	for hood: Dictionary in GameData.neighborhoods:
		_tabs.add_child(_hood_tab(hood))
	var hood := GameData.get_neighborhood(selected)
	var missions := GameState.missions_in(selected)
	if not GameState.is_neighborhood_unlocked(selected):
		_footer.text = Loc.t("Conseguí %d estrellas en total para desbloquear %s.") % [int(hood["unlock_stars"]), Loc.t(hood["name"])]
		return
	var next_card: Control = null
	for m: Dictionary in missions:
		var card := _mission_card(m)
		_grid.add_child(card)
		if m["id"] == GameState.next_mission_id():
			next_card = card
	_scroll.scroll_vertical = 0
	if next_card:
		_scroll_to.call_deferred(next_card)
	var planned := int(hood.get("mission_count", missions.size()))
	if missions.size() < planned:
		_footer.text = Loc.t("%s: %d de %d misiones disponibles. ¡Pronto llegan más!") % [Loc.t(hood["name"]), missions.size(), planned]
	else:
		_footer.text = Loc.t("Premio por cada estrella nueva: %s") % Format.money(int(hood["star_reward"]))
	if missions.is_empty():
		_footer.text = Loc.t("Las misiones de %s están en preparación.") % Loc.t(hood["name"])


func _hood_tab(hood: Dictionary) -> Button:
	var id: String = hood["id"]
	var unlocked := GameState.is_neighborhood_unlocked(id)
	var text: String = Loc.t(hood["name"])
	if not unlocked:
		text += Loc.t("  (%d estrellas)") % int(hood["unlock_stars"])
	var b := UiTheme.button(text, func() -> void:
		selected = id
		_refresh(), 340)
	b.custom_minimum_size.y = 64
	b.add_theme_font_size_override("font_size", 22)
	var color := UiTheme.YELLOW if id == selected else Color("f4e6c3")
	if not unlocked:
		color = Color("b9b4a8")
	b.add_theme_stylebox_override("normal", UiTheme.box(color))
	b.add_theme_stylebox_override("hover", UiTheme.box(color.lightened(0.15)))
	return b


func _scroll_to(card: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(card):
		_scroll.ensure_control_visible(card)


func _mission_card(m: Dictionary) -> Button:
	var id: String = m["id"]
	var playable := GameState.is_mission_playable(id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(220, 210)
	var color := UiTheme.CREAM if playable else Color("b9b4a8")
	if id == GameState.next_mission_id() and playable:
		color = UiTheme.YELLOW
	b.add_theme_stylebox_override("normal", UiTheme.box(color, 18, 4))
	b.add_theme_stylebox_override("hover", UiTheme.box(color.lightened(0.12), 18, 4))
	b.add_theme_stylebox_override("pressed", UiTheme.box(color.darkened(0.1), 18, 4))
	b.pressed.connect(func() -> void:
		Sfx.play("click")
		if playable:
			open_briefing(id)
		else:
			show_toast("Completá la misión anterior para desbloquearla", UiTheme.RED.lightened(0.3)))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_right = -10
	v.offset_top = 10
	v.offset_bottom = -6
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var num := UiTheme.label(Loc.t("MISIÓN %d") % int(m["number"]), 20, UiTheme.INK.lightened(0.25))
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(num)
	var title := UiTheme.label(m["title"] if playable else "Bloqueada", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(190, 66)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.add_child(title)
	var stars := StarRow.new(14)
	stars.earned = GameState.mission_stars(id)
	stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(stars)
	for c in v.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func open_briefing(id: String) -> void:
	var m := GameData.get_mission(id)
	var parts := UiTheme.modal(self, Vector2(700, 0))
	_modal = parts[0]
	var box: VBoxContainer = parts[1]
	var title := UiTheme.label(Loc.t("Misión %d: %s") % [int(m["number"]), Loc.t(m["title"])], 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var desc := UiTheme.label(m.get("description", ""), 22)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size.x = 640
	box.add_child(desc)
	box.add_child(UiTheme.label(Loc.t("Tiempo: %s") % Format.time(float(m["time_limit"])), 22, UiTheme.INK.lightened(0.2)))
	var tracker := ObjectiveTracker.new(m["objectives"])
	var earned := GameState.mission_stars(id)
	var objs := [tracker.main] + tracker.secondary
	for i in objs.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(StarIcon.new(13, earned[i] if i < earned.size() else false))
		var prefix := Loc.t("Principal: ") if i == 0 else ""
		row.add_child(UiTheme.label(prefix + tracker.describe(objs[i]), 22))
		box.add_child(row)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	box.add_child(buttons)
	buttons.add_child(UiTheme.button("CERRAR", close_briefing, 220))
	var play := UiTheme.button("JUGAR", func() -> void: start_mission(id), 260)
	play.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.GREEN.lightened(0.2)))
	buttons.add_child(play)


func close_briefing() -> void:
	if _modal:
		_modal.queue_free()
		_modal = null


func go_back() -> void:
	if _modal:
		close_briefing()
	else:
		super.go_back()
