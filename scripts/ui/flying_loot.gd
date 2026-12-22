class_name FlyingLoot
extends Control
## The stolen item's icon and its "+$value" flying from the thief to the HUD
## backpack, shrinking as it goes. Calls `landed` when it arrives.

signal landed

var icon := "box"
var color := Color.WHITE
var text := ""


static func launch(parent: Control, from: Vector2, to: Vector2, entry: Dictionary, duration: float = 0.6) -> FlyingLoot:
	var f := FlyingLoot.new()
	f.icon = entry.get("icon", "box")
	f.color = Color(entry.get("color", "#ffffff"))
	f.text = "+" + Format.money(int(entry.get("value", 0)))
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.size = Vector2(1, 1)
	f.position = from
	parent.add_child(f)
	# Pop up first, then arc into the bag.
	var up := from + Vector2(0, -60)
	var tw := f.create_tween()
	tw.tween_property(f, "position", up, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(f, "position", to, duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(f, "scale", Vector2(0.45, 0.45), duration).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		f.landed.emit()
		f.queue_free())
	return f


func _draw() -> void:
	draw_circle(Vector2.ZERO, 24, Color(0.08, 0.07, 0.1))
	draw_circle(Vector2.ZERO, 21, Color.WHITE)
	ItemIcon.draw(self, icon, color, Vector2.ZERO, 0.75)
	var font := ThemeDB.fallback_font
	var fs := 26
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(-tw / 2.0, -32)
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(0.08, 0.07, 0.1))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("ffcf3f"))
