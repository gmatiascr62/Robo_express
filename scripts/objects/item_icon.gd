class_name ItemIcon
extends RefCounted
## Draws simple cartoon icons for items (placeholder art), shared by the
## world pickups and the backpack UI.

const OUTLINE := Color(0.08, 0.07, 0.1)


static func draw(canvas: CanvasItem, icon: String, color: Color, center: Vector2, s: float = 1.0) -> void:
	match icon:
		"watch":
			canvas.draw_rect(Rect2(center + Vector2(-5, -16) * s, Vector2(10, 32) * s), Color("5e3b1a"))
			canvas.draw_circle(center, 12 * s, OUTLINE)
			canvas.draw_circle(center, 9 * s, color)
			canvas.draw_circle(center, 6 * s, Color.WHITE)
			canvas.draw_line(center, center + Vector2(0, -5) * s, OUTLINE, 2 * s)
			canvas.draw_line(center, center + Vector2(4, 0) * s, OUTLINE, 2 * s)
		"phone":
			_box(canvas, Rect2(center + Vector2(-8, -14) * s, Vector2(16, 28) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-5, -10) * s, Vector2(10, 18) * s), Color("bfe8ff"))
		"notebook":
			_box(canvas, Rect2(center + Vector2(-18, -12) * s, Vector2(36, 22) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-14, -9) * s, Vector2(28, 15) * s), Color("bfe8ff"))
			_box(canvas, Rect2(center + Vector2(-20, 10) * s, Vector2(40, 6) * s), color.darkened(0.2))
		"tv":
			_box(canvas, Rect2(center + Vector2(-26, -18) * s, Vector2(52, 34) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-21, -13) * s, Vector2(42, 24) * s), Color("5aa9e6"))
		"diamond":
			var pts := PackedVector2Array([
				center + Vector2(0, -14) * s, center + Vector2(13, -2) * s,
				center + Vector2(0, 14) * s, center + Vector2(-13, -2) * s])
			canvas.draw_colored_polygon(pts, color)
			pts.append(pts[0])
			canvas.draw_polyline(pts, OUTLINE, 3 * s)
		"necklace":
			canvas.draw_arc(center + Vector2(0, -4) * s, 12 * s, 0.2, PI - 0.2, 16, OUTLINE, 5 * s)
			canvas.draw_arc(center + Vector2(0, -4) * s, 12 * s, 0.2, PI - 0.2, 16, color, 3 * s)
			canvas.draw_circle(center + Vector2(0, 10) * s, 5 * s, Color("ff5fa2"))
		"console":
			_box(canvas, Rect2(center + Vector2(-20, -10) * s, Vector2(40, 20) * s), color)
			canvas.draw_circle(center + Vector2(-10, 0) * s, 4 * s, Color("e84a3c"))
			canvas.draw_circle(center + Vector2(10, 0) * s, 4 * s, Color("3fae5a"))
		_:
			_box(canvas, Rect2(center + Vector2(-14, -12) * s, Vector2(28, 24) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-14, -4) * s, Vector2(28, 4) * s), Color("f2d16b"))


static func _box(canvas: CanvasItem, r: Rect2, color: Color) -> void:
	canvas.draw_rect(r, color)
	canvas.draw_rect(r, OUTLINE, false, 3.0)
