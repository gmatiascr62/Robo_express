extends Control
## Main menu (minimal in Phase 1; neighborhoods/shop/settings arrive in Phase 3).

const MISSION_SCENE := "res://scenes/mission/mission.tscn"


func _ready() -> void:
	get_tree().paused = false
	theme = UiTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("5b8fd9")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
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
		var b := UiTheme.button(label, func() -> void: pass, 200)
		b.disabled = true
		b.tooltip_text = "Próximamente"
		more.add_child(b)
	var soon := UiTheme.label("Barrios, tienda y ajustes: próximamente", 18, Color(1, 1, 1, 0.8))
	soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(soon)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
