class_name VirtualJoystick
extends Control
## Floating analog joystick for the left side of the screen.
## Touching anywhere inside this control places the stick there.
## Small tilt = sneak, full tilt = walk (handled by Player).

var radius := 92.0
var knob_radius := 40.0
var output := Vector2.ZERO

var _index := -1
var _center := Vector2.ZERO
var _knob := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func rest_center() -> Vector2:
	return Vector2(radius + 70, size.y - radius - 60)


func release() -> void:
	_index = -1
	_knob = Vector2.ZERO
	output = Vector2.ZERO
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var local: Vector2 = event.position - get_global_rect().position
		if event.pressed and _index == -1 and Rect2(Vector2.ZERO, size).has_point(local):
			_index = event.index
			_center = local
			_set_knob(local)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _index:
			release()
	elif event is InputEventScreenDrag and event.index == _index:
		_set_knob(event.position - get_global_rect().position)
		get_viewport().set_input_as_handled()


func _set_knob(local: Vector2) -> void:
	var off := (local - _center).limit_length(radius)
	_knob = off
	var v := off / radius
	output = Vector2.ZERO if v.length() < 0.12 else v
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var c := _center if _index != -1 else rest_center()
	draw_circle(c, radius + 4, Color(0.08, 0.07, 0.1, 0.35))
	draw_circle(c, radius, Color(1, 1, 1, 0.18))
	draw_arc(c, radius * 0.6, 0, TAU, 40, Color(1, 1, 1, 0.25), 2)
	draw_circle(c + _knob, knob_radius + 4, Color(0.08, 0.07, 0.1, 0.8))
	draw_circle(c + _knob, knob_radius, Color(1, 0.81, 0.25, 0.95))
