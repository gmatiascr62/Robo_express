class_name UiTheme
extends RefCounted
## Shared cartoon UI theme: chunky buttons with thick dark borders.

const INK := Color(0.08, 0.07, 0.1)
const YELLOW := Color("ffcf3f")
const CREAM := Color("fff4dc")
const RED := Color("e84a3c")
const GREEN := Color("3fae5a")

static var _theme: Theme


static func get_theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font_size = 24
	t.set_stylebox("normal", "Button", box(YELLOW))
	t.set_stylebox("hover", "Button", box(YELLOW.lightened(0.2)))
	t.set_stylebox("pressed", "Button", box(YELLOW.darkened(0.15)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("disabled", "Button", box(Color("b9b4a8")))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(0.3, 0.3, 0.3))
	t.set_font_size("font_size", "Button", 28)
	t.set_stylebox("panel", "PanelContainer", box(CREAM, 22, 5))
	t.set_color("font_color", "Label", INK)
	_theme = t
	return t


static func box(color: Color, radius: int = 16, border: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.border_color = INK
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_offset = Vector2(0, 5)
	sb.shadow_size = 1
	return sb


static func label(text: String, size: int = 24, color: Color = INK, outline: bool = false) -> Label:
	var l := Label.new()
	l.text = Loc.t(text)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline:
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_outline_color", INK)
	return l


static func button(text: String, callback: Callable, min_width: float = 220.0) -> Button:
	var b := Button.new()
	b.text = Loc.t(text)
	b.custom_minimum_size = Vector2(min_width, 72)
	b.pressed.connect(func() -> void:
		Sfx.play("click")
		callback.call())
	return b


## Full-screen dim layer with a centered panel; returns [root, content VBox].
static func modal(parent: Control, min_size: Vector2 = Vector2(560, 0)) -> Array:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	parent.add_child(root)
	return [root, vbox]
