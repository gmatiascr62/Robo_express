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


func _draw() -> void:
	var style: Array = STYLES.get(type, [Color.GRAY, Color.DARK_GRAY, false])
	var base: Color = style[0]
	var detail: Color = style[1]
	var r := Rect2(-size / 2.0 + Vector2(4, 4), size - Vector2(8, 8))
	# Drop shadow, body, outline.
	draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.25))
	draw_rect(r, base)
	match type:
		"bed":
			draw_rect(Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, 26)), detail)
			draw_rect(Rect2(r.position + Vector2(0, 44), Vector2(r.size.x, r.size.y - 44)), base.darkened(0.15))
		"sofa":
			draw_rect(Rect2(r.position, Vector2(r.size.x, 16)), detail)
			for i in 3:
				draw_rect(Rect2(r.position + Vector2(8 + i * (r.size.x - 16) / 3.0, 20), Vector2((r.size.x - 16) / 3.0 - 6, r.size.y - 26)), base.lightened(0.15))
		"tv_stand":
			draw_rect(Rect2(r.position + Vector2(10, -8), Vector2(r.size.x - 20, 30)), detail)
			draw_rect(Rect2(r.position + Vector2(14, -4), Vector2(r.size.x - 28, 22)), Color("5aa9e6"))
		"plant":
			draw_rect(Rect2(r.position + Vector2(14, 26), Vector2(r.size.x - 28, r.size.y - 26)), detail)
			draw_circle(r.get_center() + Vector2(0, -6), 20, base)
			draw_circle(r.get_center() + Vector2(-10, -14), 12, base.lightened(0.2))
		"fridge":
			draw_line(r.position + Vector2(0, r.size.y * 0.4), r.position + Vector2(r.size.x, r.size.y * 0.4), OUTLINE, 3)
			draw_rect(Rect2(r.end - Vector2(14, r.size.y * 0.5), Vector2(5, 24)), detail)
		"counter":
			for i in int(r.size.x / 64.0):
				draw_rect(Rect2(r.position + Vector2(8 + i * 64, 10), Vector2(44, 30)), detail.lightened(0.3))
			draw_circle(r.position + Vector2(r.size.x - 40, 26), 12, Color("2f2f40"))
		"toilet":
			draw_circle(r.get_center() + Vector2(0, 4), 18, detail)
			draw_rect(Rect2(r.position + Vector2(6, 0), Vector2(r.size.x - 12, 14)), base.darkened(0.08))
		"bathtub":
			draw_rect(r.grow(-8), detail)
		"wardrobe", "dresser", "nightstand":
			draw_line(Vector2(0, r.position.y + 4), Vector2(0, r.end.y - 4), detail, 3)
			draw_circle(Vector2(-6, 0), 3, Color("f2d16b"))
			draw_circle(Vector2(6, 0), 3, Color("f2d16b"))
		"table", "coffee_table":
			draw_rect(r.grow(-6), base.lightened(0.12))
		"shoe_rack":
			for i in 4:
				draw_rect(Rect2(r.position + Vector2(8 + i * 26, 14), Vector2(18, 12)), detail)
	draw_rect(r, OUTLINE, false, 4.0)
