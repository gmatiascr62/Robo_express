class_name TouchButton
extends Control
## Round multitouch button (works while another finger holds the joystick).

signal pressed
signal released

@export var text := ""
@export var color := Color("ffcf3f")
@export var font_size := 22

var held := false
var _index := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if held:
			_release()
		return
	if event is InputEventScreenTouch:
		var inside := _hit(event.position)
		if event.pressed and _index == -1 and inside:
			_index = event.index
			held = true
			queue_redraw()
			pressed.emit()
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _index:
			_release()


func _hit(pos: Vector2) -> bool:
	var r := get_global_rect()
	return pos.distance_to(r.get_center()) <= minf(r.size.x, r.size.y) * 0.5 + 10.0


func _release() -> void:
	_index = -1
	held = false
	queue_redraw()
	released.emit()


func set_text(t: String) -> void:
	text = t
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0
	var col := color.darkened(0.2) if held else color
	draw_circle(c + Vector2(0, 5), r, Color(0, 0, 0, 0.3))
	draw_circle(c, r, Color(0.08, 0.07, 0.1))
	draw_circle(c, r - 4, col)
	var font := ThemeDB.fallback_font
	var shown := Loc.t(text)
	var w := font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, c + Vector2(-w / 2.0, font_size * 0.35), shown, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.08, 0.07, 0.1))
