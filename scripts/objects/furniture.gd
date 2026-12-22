class_name Furniture
extends StaticBody2D
## Solid furniture piece drawn procedurally (placeholder cartoon art).
## Opaque pieces (wardrobes, fridges...) also block vision.

const OUTLINE := Color(0.08, 0.07, 0.1)
## type -> [base color, detail color, blocks vision]
const STYLES := {
	"bed": [Color("5b8fd9"), Color("f4f1e8"), false],
	"nightstand": [Color("a86f3c"), Color("f2d16b"), false],
	"dresser": [Color("a86f3c"), Color("7a4d26"), false],
	"wardrobe": [Color("8a5a2b"), Color("5e3b1a"), true],
	"sofa": [Color("7fb069"), Color("5e8f4b"), false],
	"tv_stand": [Color("5e3b1a"), Color("2f2f40"), false],
	"coffee_table": [Color("c08a52"), Color("a86f3c"), false],
	"plant": [Color("3fae5a"), Color("b0623a"), false],
	"counter": [Color("e6e1d3"), Color("9aa3ad"), false],
	"fridge": [Color("f4f7fa"), Color("9aa3ad"), true],
	"table": [Color("c08a52"), Color("a86f3c"), false],
	"toilet": [Color("ffffff"), Color("bcd4e6"), false],
	"bathtub": [Color("ffffff"), Color("8fd3f4"), false],
	"shoe_rack": [Color("8a5a2b"), Color("e84a3c"), false],
}

var type := ""
var size := Vector2.ONE


func setup(p_type: String, rect: Rect2) -> void:
	type = p_type
	size = rect.size
	position = rect.get_center()
	var style: Array = STYLES.get(type, [Color.GRAY, Color.DARK_GRAY, false])
	collision_layer = Layers.FURNITURE | (Layers.VISION_BLOCK if style[2] else 0)
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = size - Vector2(8, 8)
	($Shape as CollisionShape2D).shape = shape


static var _boxes := {}


## Rounded cartoon panel with a thick dark outline and a lit top edge.
func _panel(r: Rect2, c: Color, radius: int = 8, border: int = 4) -> void:
	var key := "%s|%d|%d" % [c.to_html(), radius, border]
	var sb: StyleBoxFlat = _boxes.get(key)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = c
		sb.border_color = OUTLINE
		sb.set_border_width_all(border)
		sb.set_corner_radius_all(radius)
		sb.anti_aliasing = true
		_boxes[key] = sb
	draw_style_box(sb, r)
	if r.size.y > 18 and r.size.x > 18:
		var hl := Rect2(r.position + Vector2(border + 3, border + 2), Vector2(r.size.x - 2 * border - 6, 4))
		draw_rect(hl, c.lightened(0.35))


func _knob(p: Vector2, c: Color = Color("f2d16b")) -> void:
	draw_circle(p, 4.5, OUTLINE)
	draw_circle(p, 3, c)


func _draw() -> void:
	var style: Array = STYLES.get(type, [Color.GRAY, Color.DARK_GRAY, false])
	var base: Color = style[0]
	var detail: Color = style[1]
	var r := Rect2(-size / 2.0 + Vector2(4, 4), size - Vector2(8, 8))
	# Soft drop shadow towards the bottom-right.
	draw_style_box(_shadow(), Rect2(r.position + Vector2(5, 8), r.size))
	match type:
		"bed":
			_panel(r, base.darkened(0.25), 10)
			_panel(Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, r.size.y - 12)), base, 8, 3)
			var pw := (r.size.x - 24) / 2.0 if r.size.x > 90 else r.size.x - 20
			for i in (2 if r.size.x > 90 else 1):
				_panel(Rect2(r.position + Vector2(10 + i * (pw + 4), 10), Vector2(pw, 24)), detail, 10, 3)
			var fold := r.position.y + 42
			draw_rect(Rect2(r.position.x + 9, fold, r.size.x - 18, 8), base.lightened(0.25))
			draw_line(Vector2(r.position.x + 9, fold), Vector2(r.end.x - 9, fold), OUTLINE, 2)
			for k in 3:
				var y := fold + 18 + k * 18
				if y < r.end.y - 10:
					draw_line(Vector2(r.position.x + 18, y), Vector2(r.end.x - 18, y), base.darkened(0.12), 2)
		"sofa":
			_panel(r, detail, 12)
			_panel(Rect2(r.position + Vector2(0, 0), Vector2(r.size.x, 18)), detail.darkened(0.1), 8, 3)
			var n := maxi(2, int(r.size.x / 56.0))
			var cw := (r.size.x - 20) / n
			for i in n:
				_panel(Rect2(r.position + Vector2(10 + i * cw, 20), Vector2(cw - 4, r.size.y - 30)), base, 8, 3)
			_panel(Rect2(r.position + Vector2(0, 14), Vector2(12, r.size.y - 14)), detail.darkened(0.15), 5, 3)
			_panel(Rect2(Vector2(r.end.x - 12, r.position.y + 14), Vector2(12, r.size.y - 14)), detail.darkened(0.15), 5, 3)
		"tv_stand":
			_panel(Rect2(r.position + Vector2(0, r.size.y * 0.45), Vector2(r.size.x, r.size.y * 0.55)), base, 6)
			for i in 2:
				_knob(Vector2(r.position.x + r.size.x * (0.3 + 0.4 * i), r.end.y - r.size.y * 0.25), Color("9aa3ad"))
			var tv := Rect2(r.position + Vector2(10, -6), Vector2(r.size.x - 20, r.size.y * 0.55))
			_panel(tv, detail, 5)
			var screen := tv.grow(-6)
			draw_rect(screen, Color("4d8fd1"))
			draw_colored_polygon(PackedVector2Array([screen.position, screen.position + Vector2(screen.size.x * 0.35, 0),
				screen.position + Vector2(0, screen.size.y * 0.8)]), Color(1, 1, 1, 0.25))
		"plant":
			var pot := Rect2(r.position + Vector2(r.size.x * 0.25, r.size.y * 0.5), Vector2(r.size.x * 0.5, r.size.y * 0.5))
			_panel(pot, detail, 6)
			draw_rect(Rect2(pot.position + Vector2(4, 4), Vector2(pot.size.x - 8, 6)), detail.lightened(0.3))
			var c := r.get_center() + Vector2(0, -6)
			var leaves := [Vector2(-14, -4), Vector2(14, -4), Vector2(0, -16), Vector2(-8, 8), Vector2(9, 8)]
			for lp: Vector2 in leaves:
				draw_circle(c + lp, 15, OUTLINE)
			for lp: Vector2 in leaves:
				draw_circle(c + lp, 12, base)
			for lp: Vector2 in leaves:
				draw_circle(c + lp + Vector2(-3, -4), 5, base.lightened(0.3))
		"fridge":
			_panel(r, base, 8)
			var split := r.position.y + r.size.y * 0.38
			draw_line(Vector2(r.position.x + 3, split), Vector2(r.end.x - 3, split), OUTLINE, 3)
			_panel(Rect2(Vector2(r.end.x - 16, r.position.y + 10), Vector2(6, split - r.position.y - 18)), detail, 3, 2)
			_panel(Rect2(Vector2(r.end.x - 16, split + 10), Vector2(6, 28)), detail, 3, 2)
			draw_circle(Vector2(r.position.x + 14, r.position.y + 14), 5, Color("e84a3c"))
		"counter":
			_panel(r, detail.darkened(0.05), 6)
			draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, 14)), base)
			draw_line(Vector2(r.position.x + 4, r.position.y + 18), Vector2(r.end.x - 4, r.position.y + 18), OUTLINE, 2)
			var doors := int(r.size.x / 64.0)
			for i in doors:
				var d := Rect2(r.position + Vector2(8 + i * 64, 24), Vector2(48, r.size.y - 30))
				if d.end.x < r.end.x - 4:
					draw_rect(d, detail.lightened(0.15))
					_knob(Vector2(d.get_center().x, d.position.y + 8), Color("e6e1d3"))
			# Sink and stove on the counter top.
			if r.size.x >= 120:
				_panel(Rect2(r.position + Vector2(12, 2), Vector2(36, 16)), Color("bcd4e6"), 6, 2)
				for k in 2:
					draw_circle(Vector2(r.end.x - 22 - k * 22, r.position.y + 10), 7, OUTLINE)
					draw_circle(Vector2(r.end.x - 22 - k * 22, r.position.y + 10), 4, Color("e84a3c"))
		"toilet":
			_panel(Rect2(r.position + Vector2(6, 0), Vector2(r.size.x - 12, 16)), base.darkened(0.06), 5, 3)
			var bc := r.get_center() + Vector2(0, 6)
			draw_circle(bc, 20, OUTLINE)
			draw_circle(bc, 17, base)
			draw_circle(bc, 11, detail)
		"bathtub":
			_panel(r, base, 16)
			_panel(r.grow(-8), detail, 12, 3)
			draw_circle(r.position + Vector2(18, 18), 5, Color("9aa3ad"))
			for k in 3:
				draw_circle(r.get_center() + Vector2(-14 + k * 14, 2 - (k % 2) * 6), 5, Color(1, 1, 1, 0.75))
		"wardrobe":
			_panel(r, base, 6)
			draw_line(Vector2(0, r.position.y + 6), Vector2(0, r.end.y - 6), OUTLINE, 3)
			draw_rect(Rect2(r.position + Vector2(8, 12), Vector2(r.size.x / 2 - 14, r.size.y - 24)), base.lightened(0.08))
			draw_rect(Rect2(Vector2(6, r.position.y + 12), Vector2(r.size.x / 2 - 14, r.size.y - 24)), base.lightened(0.08))
			_knob(Vector2(-7, 0))
			_knob(Vector2(7, 0))
		"dresser", "nightstand":
			_panel(r, base, 6)
			var rows := 3 if r.size.y > 50 else 2
			var dh := (r.size.y - 12) / rows
			for k in rows:
				var dr := Rect2(r.position + Vector2(7, 6 + k * dh), Vector2(r.size.x - 14, dh - 4))
				draw_rect(dr, detail if type == "dresser" else base.darkened(0.12))
				draw_rect(dr, OUTLINE, false, 2)
				_knob(dr.get_center(), Color("f2d16b"))
			if type == "nightstand" and r.size.x >= 40:
				draw_circle(r.position + Vector2(r.size.x - 14, 8), 7, OUTLINE)
				draw_circle(r.position + Vector2(r.size.x - 14, 8), 5, Color("fff3a8"))
		"table", "coffee_table":
			_panel(r, base.darkened(0.1), 10)
			if type == "table":
				_panel(r.grow(-6), Color("f4f1e8"), 8, 2)
				var plates := maxi(1, int(r.size.x / 60.0))
				for i in plates:
					var pc := Vector2(r.position.x + (i + 0.5) * r.size.x / plates, r.get_center().y)
					draw_circle(pc, 10, OUTLINE)
					draw_circle(pc, 8, Color.WHITE)
					draw_circle(pc, 4, Color("e6e1d3"))
			else:
				draw_rect(r.grow(-8), base.lightened(0.12))
				draw_circle(r.get_center(), 6, Color("e84a3c"))
		"shoe_rack":
			_panel(r, base, 6)
			for i in int((r.size.x - 10) / 26.0):
				var sh := Rect2(r.position + Vector2(8 + i * 26, 12), Vector2(18, 14))
				_panel(sh, detail if i % 2 == 0 else Color("5aa9e6"), 6, 2)
		_:
			_panel(r, base, 6)


static var _shadow_box: StyleBoxFlat


static func _shadow() -> StyleBoxFlat:
	if _shadow_box == null:
		_shadow_box = StyleBoxFlat.new()
		_shadow_box.bg_color = Color(0, 0, 0, 0.22)
		_shadow_box.set_corner_radius_all(10)
	return _shadow_box
