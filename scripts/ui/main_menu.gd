extends Control
## Main menu (minimal in Phase 1; neighborhoods/shop/settings arrive in Phase 3).

const MISSION_SCENE := "res://scenes/mission/mission.tscn"
const BACKGROUND := preload("res://assets/branding/splash.png")


func _ready() -> void:
	get_tree().paused = false
	theme = UiTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var base := ColorRect.new()
	base.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color.BLACK)
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	# Cover art: fills the screen (cropping on very wide/tall screens).
	var art := TextureRect.new()
	art.texture = BACKGROUND
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(art)

	# The menu sits in the bright empty area on the right of the illustration.
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.anchor_left = 0.5
	add_child(center)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)

	var title := UiTheme.label("ROBO EXPRESS", 76, UiTheme.YELLOW, true)
	title.add_theme_constant_override("outline_size", 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var stats := UiTheme.label("%s   ·   %d estrellas" % [Format.money(GameState.money()), GameState.total_stars()], 30, Color.WHITE, true)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(stats)

	var next_id := GameState.next_mission_id()
	var next := GameData.get_mission(next_id)
	var stars := GameState.mission_stars(next_id) if next_id != "" else [false, false, false]
	var info := UiTheme.label("Misión %d: %s" % [int(next.get("number", 1)), next.get("title", "-")], 26, Color.WHITE, true)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	var row := StarRow.new(18)
	row.earned = stars
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row)

	var play := UiTheme.button("JUGAR", func() -> void:
		GameState.current_mission_id = next_id
		get_tree().change_scene_to_file(MISSION_SCENE), 320)
	play.custom_minimum_size.y = 88
	play.add_theme_font_size_override("font_size", 40)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.disabled = next_id == ""
	box.add_child(play)

	var more := HBoxContainer.new()
	more.alignment = BoxContainer.ALIGNMENT_CENTER
	more.add_theme_constant_override("separation", 16)
	box.add_child(more)
	for label in ["BARRIOS", "TIENDA", "AJUSTES"]:
		var b := UiTheme.button(label, func() -> void: pass, 180)
		b.disabled = true
		b.tooltip_text = "Próximamente"
		more.add_child(b)
	if OS.is_debug_build():
		# Development only (hidden in release builds): Phase 2 playground.
		var dev := UiTheme.button("CASA DE PRUEBAS", func() -> void:
			GameState.current_mission_id = "dev_playground"
			get_tree().change_scene_to_file(MISSION_SCENE), 300)
		dev.custom_minimum_size.y = 56
		dev.add_theme_font_size_override("font_size", 20)
		dev.add_theme_stylebox_override("normal", UiTheme.box(Color("8fc1e3")))
		dev.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(dev)
	var soon := UiTheme.label("Barrios, tienda y ajustes: próximamente", 18, Color.WHITE, true)
	soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(soon)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
