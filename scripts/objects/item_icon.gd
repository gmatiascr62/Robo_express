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
		"painting":
			_box(canvas, Rect2(center + Vector2(-22, -16) * s, Vector2(44, 32) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-17, -11) * s, Vector2(34, 22) * s), Color("8fd3f4"))
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-17, 11) * s, center + Vector2(-5, -4) * s,
				center + Vector2(4, 6) * s, center + Vector2(10, 0) * s, center + Vector2(17, 11) * s]), Color("3fae5a"))
			canvas.draw_circle(center + Vector2(9, -6) * s, 3.5 * s, Color("ffcf3f"))
		"guitar":
			canvas.draw_line(center + Vector2(0, -2) * s, center + Vector2(0, -24) * s, OUTLINE, 7 * s)
			canvas.draw_line(center + Vector2(0, -2) * s, center + Vector2(0, -24) * s, Color("5e3b1a"), 4 * s)
			canvas.draw_circle(center + Vector2(0, 4) * s, 12 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, 4) * s, 10 * s, color)
			canvas.draw_circle(center + Vector2(0, -6) * s, 8 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, -6) * s, 6 * s, color)
			canvas.draw_circle(center + Vector2(0, 2) * s, 3.5 * s, OUTLINE)
		"camera":
			_box(canvas, Rect2(center + Vector2(-16, -10) * s, Vector2(32, 22) * s), color)
			_box(canvas, Rect2(center + Vector2(-8, -15) * s, Vector2(12, 5) * s), color)
			canvas.draw_circle(center + Vector2(0, 1) * s, 8 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, 1) * s, 5.5 * s, Color("5aa9e6"))
		"piggy":
			canvas.draw_circle(center, 13 * s, OUTLINE)
			canvas.draw_circle(center, 11 * s, color)
			canvas.draw_circle(center + Vector2(12, 1) * s, 5 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(12, 1) * s, 3.5 * s, color.darkened(0.15))
			canvas.draw_rect(Rect2(center + Vector2(-4, -12) * s, Vector2(8, 3) * s), OUTLINE)
			canvas.draw_circle(center + Vector2(5, -3) * s, 1.8 * s, OUTLINE)
		"trophy":
			_box(canvas, Rect2(center + Vector2(-10, 10) * s, Vector2(20, 6) * s), Color("5e3b1a"))
			canvas.draw_rect(Rect2(center + Vector2(-3, 2) * s, Vector2(6, 8) * s), color.darkened(0.2))
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-12, -14) * s, center + Vector2(12, -14) * s,
				center + Vector2(7, 2) * s, center + Vector2(-7, 2) * s]), color)
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(-12, -14) * s, center + Vector2(12, -14) * s,
				center + Vector2(7, 2) * s, center + Vector2(-7, 2) * s, center + Vector2(-12, -14) * s]), OUTLINE, 3 * s)
		"sculpture":
			_box(canvas, Rect2(center + Vector2(-12, 10) * s, Vector2(24, 7) * s), Color("9aa3ad"))
			canvas.draw_circle(center + Vector2(0, -12) * s, 8 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, -12) * s, 6 * s, color)
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-9, 10) * s, center + Vector2(-5, -5) * s,
				center + Vector2(5, -5) * s, center + Vector2(9, 10) * s]), color)
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(-9, 10) * s, center + Vector2(-5, -5) * s,
				center + Vector2(5, -5) * s, center + Vector2(9, 10) * s]), OUTLINE, 3 * s)
		"gold_bar":
			var bar := PackedVector2Array([
				center + Vector2(-16, 8) * s, center + Vector2(-10, -8) * s,
				center + Vector2(10, -8) * s, center + Vector2(16, 8) * s])
			canvas.draw_colored_polygon(bar, color)
			bar.append(bar[0])
			canvas.draw_polyline(bar, OUTLINE, 3 * s)
			canvas.draw_line(center + Vector2(-7, -3) * s, center + Vector2(4, -3) * s, Color.WHITE, 2 * s)
		"vase":
			canvas.draw_circle(center + Vector2(0, 4) * s, 12 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, 4) * s, 10 * s, color)
			_box(canvas, Rect2(center + Vector2(-5, -16) * s, Vector2(10, 12) * s), color)
			canvas.draw_line(center + Vector2(-9, 4) * s, center + Vector2(9, 4) * s, Color("f2d16b"), 3 * s)
		"perfume":
			_box(canvas, Rect2(center + Vector2(-10, -4) * s, Vector2(20, 18) * s), color)
			_box(canvas, Rect2(center + Vector2(-3, -12) * s, Vector2(6, 8) * s), Color("f2d16b"))
			canvas.draw_rect(Rect2(center + Vector2(-6, 0) * s, Vector2(4, 10) * s), Color(1, 1, 1, 0.6))
		"crown":
			var c := PackedVector2Array([
				center + Vector2(-16, 10) * s, center + Vector2(-16, -10) * s, center + Vector2(-8, 0) * s,
				center + Vector2(0, -14) * s, center + Vector2(8, 0) * s, center + Vector2(16, -10) * s,
				center + Vector2(16, 10) * s])
			canvas.draw_colored_polygon(c, color)
			c.append(c[0])
			canvas.draw_polyline(c, OUTLINE, 3 * s)
			canvas.draw_circle(center + Vector2(0, 4) * s, 3.5 * s, Color("e84a3c"))
			canvas.draw_circle(center + Vector2(-9, 5) * s, 2.5 * s, Color("3a8dde"))
			canvas.draw_circle(center + Vector2(9, 5) * s, 2.5 * s, Color("3fae5a"))
		"egg":
			canvas.draw_circle(center + Vector2(0, 3) * s, 12 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, -5) * s, 9 * s, OUTLINE)
			canvas.draw_circle(center + Vector2(0, 3) * s, 10 * s, color)
			canvas.draw_circle(center + Vector2(0, -5) * s, 7 * s, color)
			canvas.draw_line(center + Vector2(-10, 0) * s, center + Vector2(10, 0) * s, Color("ffcf3f"), 3 * s)
			canvas.draw_circle(center + Vector2(0, 7) * s, 2.5 * s, Color("e84a3c"))
		"stamp":
			_box(canvas, Rect2(center + Vector2(-12, -14) * s, Vector2(24, 28) * s), Color.WHITE)
			canvas.draw_rect(Rect2(center + Vector2(-8, -10) * s, Vector2(16, 16) * s), color)
			canvas.draw_circle(center + Vector2(0, -2) * s, 4 * s, Color("ffcf3f"))
		"violin":
			canvas.draw_line(center + Vector2(0, -4) * s, center + Vector2(0, -24) * s, OUTLINE, 6 * s)
			for cy in [6.0, -6.0]:
				canvas.draw_circle(center + Vector2(0, cy) * s, 9 * s, OUTLINE)
				canvas.draw_circle(center + Vector2(0, cy) * s, 7 * s, color)
			canvas.draw_line(center + Vector2(0, -10) * s, center + Vector2(0, 12) * s, Color("2f2f40"), 2 * s)
		"record":
			canvas.draw_circle(center, 14 * s, OUTLINE)
			canvas.draw_circle(center, 12 * s, color)
			canvas.draw_arc(center, 8 * s, 0.0, TAU, 20, color.darkened(0.25), 1.5 * s)
			canvas.draw_circle(center, 4 * s, Color("e84a3c"))
		_:
			_box(canvas, Rect2(center + Vector2(-14, -12) * s, Vector2(28, 24) * s), color)
			canvas.draw_rect(Rect2(center + Vector2(-14, -4) * s, Vector2(28, 4) * s), Color("f2d16b"))


static func _box(canvas: CanvasItem, r: Rect2, color: Color) -> void:
	canvas.draw_rect(r, color)
	canvas.draw_rect(r, OUTLINE, false, 3.0)
