class_name StarIcon
extends Control
## A single star (filled or empty), for labels like "★ 12" without relying on
## the font having the glyph.

var filled := true
var radius := 14.0


func _init(p_radius: float = 14.0, p_filled: bool = true) -> void:
	radius = p_radius
	filled = p_filled
	custom_minimum_size = Vector2(radius * 2.2, radius * 2.2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c := size / 2.0
	var pts := PackedVector2Array()
	for k in 10:
		var rr := radius if k % 2 == 0 else radius * 0.45
		var a := -PI / 2 + k * PI / 5
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, UiTheme.YELLOW if filled else Color(0.75, 0.72, 0.68))
	pts.append(pts[0])
	draw_polyline(pts, UiTheme.INK, 3.0)
