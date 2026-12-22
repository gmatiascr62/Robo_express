class_name TutorialArrow
extends Node2D
## Bouncing yellow arrow that points down at something in the house (tutorial).

var _t := 0.0


func _ready() -> void:
	z_index = 50
	z_as_relative = false


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var lift := -46.0 - absf(sin(_t * 4.0)) * 16.0
	var pts := PackedVector2Array([
		Vector2(-12, lift - 34), Vector2(12, lift - 34), Vector2(12, lift - 16),
		Vector2(24, lift - 16), Vector2(0, lift + 6), Vector2(-24, lift - 16), Vector2(-12, lift - 16)])
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_colored_polygon(pts, Color("ffcf3f"))
	draw_polyline(outline, Color("2a2233"), 4.0, true)
	# Ring on the floor at the target.
	var a := 0.5 + 0.3 * sin(_t * 4.0)
	draw_arc(Vector2.ZERO, 30.0 + 4.0 * sin(_t * 4.0), 0.0, TAU, 32, Color(1.0, 0.81, 0.25, a), 4.0, true)
