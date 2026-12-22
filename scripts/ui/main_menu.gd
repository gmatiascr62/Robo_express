extends Control
## Main menu: play the next mission (the tutorial the first time), or open
## neighborhoods, shop, settings and the tutorial.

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

	var stats := UiTheme.label(Loc.t("%s   ·   %d estrellas") % [Format.money(GameState.money()), GameState.total_stars()], 30, Color.WHITE, true)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(stats)

	var next_id := GameState.next_mission_id()
	var next := GameData.get_mission(next_id)
	var stars := GameState.mission_stars(next_id) if next_id != "" else [false, false, false]
	var info := UiTheme.label(Loc.t("Misión %d: %s") % [int(next.get("number", 1)), Loc.t(next.get("title", "-"))], 26, Color.WHITE, true)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	var row := StarRow.new(18)
	row.earned = stars
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row)

	var play := UiTheme.button("JUGAR", func() -> void:
		GameState.current_mission_id = "tutorial" if first_play_goes_to_tutorial() else next_id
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
	var screens := {
		"BARRIOS": "res://scenes/ui/neighborhoods.tscn",
		"TIENDA": "res://scenes/ui/shop.tscn",
		"AJUSTES": "res://scenes/ui/settings.tscn",
	}
	for label: String in screens:
		var path: String = screens[label]
		var b := UiTheme.button(label, func() -> void:
			get_tree().change_scene_to_file(path), 180)
		if Loc.lang() == "en":
			# "NEIGHBORHOODS" is much longer than "BARRIOS": keep the row on screen.
			b.add_theme_font_size_override("font_size", 24)
			b.custom_minimum_size.x = 150
		more.add_child(b)
	var tut := UiTheme.button("TUTORIAL", func() -> void:
		GameState.current_mission_id = "tutorial"
		get_tree().change_scene_to_file(MISSION_SCENE), 240)
	tut.custom_minimum_size.y = 56
	tut.add_theme_font_size_override("font_size", 22)
	tut.add_theme_stylebox_override("normal", UiTheme.box(Color("8fc1e3")))
	tut.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(tut)


## A brand-new player starts with the tutorial house the first time they tap JUGAR.
static func first_play_goes_to_tutorial() -> bool:
	return not GameState.data["tutorial"].get("house_done", false) and GameState.total_stars() == 0


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
