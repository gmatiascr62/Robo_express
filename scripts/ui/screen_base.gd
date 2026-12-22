class_name ScreenBase
extends Control
## Shared layout for menu screens: dimmed cover art, a header with a back
## button, the screen title and the player's money and stars.
## Subclasses override `_build(content)` and call `refresh_header()` after
## changing money or stars.

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const MISSION_SCENE := "res://scenes/mission/mission.tscn"
const BACKGROUND := preload("res://assets/branding/splash.png")

var screen_title := ""
var content: VBoxContainer
var _money: Label
var _stars: Label
var _toast: Label
var _toast_tween: Tween


func _ready() -> void:
	get_tree().paused = false
	theme = UiTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var base := ColorRect.new()
	base.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color.BLACK)
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	var art := TextureRect.new()
	art.texture = BACKGROUND
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.modulate = Color(0.45, 0.45, 0.55)
	add_child(art)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	column.add_child(header)
	var back := UiTheme.button("< VOLVER", go_back, 200)
	header.add_child(back)
	var title := UiTheme.label(screen_title, 46, UiTheme.YELLOW, true)
	title.add_theme_constant_override("outline_size", 12)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(title)
	var wallet_panel := PanelContainer.new()
	wallet_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.CREAM, 16, 4))
	header.add_child(wallet_panel)
	var wallet := HBoxContainer.new()
	wallet.add_theme_constant_override("separation", 8)
	wallet_panel.add_child(wallet)
	_money = UiTheme.label("", 26)
	wallet.add_child(_money)
	wallet.add_child(StarIcon.new(15))
	_stars = UiTheme.label("", 26)
	wallet.add_child(_stars)
	refresh_header()

	content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	column.add_child(content)

	_toast = UiTheme.label("", 32, UiTheme.YELLOW, true)
	_toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.position.y -= 70
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast)

	_build(content)


## Override in subclasses.
func _build(_box: VBoxContainer) -> void:
	pass


func refresh_header() -> void:
	if _money:
		_money.text = Format.money(GameState.money()) + "   "
		_stars.text = str(GameState.total_stars())


func show_toast(text: String, color: Color = UiTheme.YELLOW) -> void:
	_toast.text = Loc.t(text)
	_toast.add_theme_color_override("font_color", color)
	_toast.modulate.a = 1.0
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)


func go_back() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)


func start_mission(id: String) -> void:
	GameState.current_mission_id = id
	get_tree().change_scene_to_file(MISSION_SCENE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
