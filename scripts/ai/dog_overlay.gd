extends Node2D
## Dog vision cone (below characters) or status bubble (above everything).

@export var draw_cone := true
var _t := 0.0
@onready var dog: Dog = get_parent()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	if draw_cone:
		if dog.cone_points.size() >= 3:
			var col := Color(1, 1, 0.85, 0.09)
			if dog.state == Dog.State.ALERT:
				col = Color(1, 0.85, 0.2, 0.16)
			elif dog.is_threat():
				col = Color(1, 0.25, 0.2, 0.18)
			draw_colored_polygon(dog.cone_points, col)
		return
	var top := Vector2(0, -40)
	if dog.state == Dog.State.SLEEP:
		var k := fmod(_t * 0.5, 1.0)
		_text(font, top + Vector2(6 + k * 16, 6 - k * 22), "z", 16, Color(1, 1, 1, 1.0 - k))
	elif dog.bark_flash > 0.0:
		_text(font, top + Vector2(-34, -4), Loc.t("¡GUAU!"), 22, Color("ffcf3f"))
	elif dog.state == Dog.State.CHASE:
		_text(font, top + Vector2(-5, 0), "!", 26, Color("e84a3c"))
	elif dog.state == Dog.State.ALERT:
		_text(font, top + Vector2(-6, 0), "?", 24, Color("ffcf3f"))


func _text(font: Font, pos: Vector2, text: String, size: int, col: Color) -> void:
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.08, 0.07, 0.1, col.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
