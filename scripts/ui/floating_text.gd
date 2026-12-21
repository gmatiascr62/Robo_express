class_name FloatingText
extends Label
## "+$300" popups that float up and fade.


static func spawn(parent: Node, at: Vector2, text: String, color: Color = Color("ffcf3f")) -> void:
	var l := FloatingText.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1))
	l.position = at - Vector2(40, 20)
	l.z_index = 30
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 50, 0.9)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.tween_callback(l.queue_free)
