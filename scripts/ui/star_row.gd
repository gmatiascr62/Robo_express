class_name StarRow
extends Control
## Three stars. `earned` = filled, `fresh` = newly earned (pulses).

var earned: Array = [false, false, false]
var fresh: Array = [false, false, false]
var star_size := 34.0
var _t := 0.0


func _init(p_size: float = 34.0) -> void:
	star_size = p_size
	custom_minimum_size = Vector2(star_size * 7, star_size * 2.3)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	for i in 3:
		var c := Vector2(size.x / 2.0 + (i - 1) * star_size * 2.3, size.y / 2.0)
		var s := star_size * (1.0 + (0.12 * sin(_t * 6.0) if fresh[i] else 0.0))
		var pts := PackedVector2Array()
		for k in 10:
			var rr := s if k % 2 == 0 else s * 0.45
			var a := -PI / 2 + k * PI / 5
			pts.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(pts, Color("ffcf3f") if earned[i] else Color(0.75, 0.72, 0.68))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.08, 0.07, 0.1), 4)
