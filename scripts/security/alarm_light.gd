class_name AlarmLight
extends Node2D
## Wall siren that flashes while the alarm is active.

var active := false
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if active:
		queue_redraw()


func set_active(v: bool) -> void:
	active = v
	queue_redraw()


func _draw() -> void:
	var on := active and fmod(_t, 0.4) < 0.2
	if active:
		# Rotating beacon: steady glow plus a sweeping beam.
		draw_circle(Vector2.ZERO, 60 if on else 44, Color(1, 0.2, 0.15, 0.3 if on else 0.18))
		var a := _t * 8.0
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,
			Vector2.from_angle(a - 0.3) * 110, Vector2.from_angle(a + 0.3) * 110]), Color(1, 0.3, 0.2, 0.25))
	draw_circle(Vector2.ZERO, 11, Color(0.08, 0.07, 0.1))
	draw_circle(Vector2.ZERO, 8, Color("ff3b2f") if active else Color("7a2a26"))
