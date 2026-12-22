extends Node2D
## Draws an owner's vision cone (below characters) or status indicator
## (above everything): "Zzz" asleep, "?" suspicious, yellow "?" investigating,
## red "!" chasing, plus a small suspicion meter.

@export var draw_cone := true

var _t := 0.0
@onready var who: HouseOwner = get_parent()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if draw_cone:
		_draw_cone()
	else:
		_draw_indicator()


func _draw_cone() -> void:
	if who.cone_points.size() < 3:
		return
	var col := Color(1, 1, 0.85, 0.13)
	match who.state:
		HouseOwner.State.SUSPICIOUS, HouseOwner.State.INVESTIGATE, HouseOwner.State.SEARCH, HouseOwner.State.INSPECT:
			col = Color(1, 0.85, 0.2, 0.2)
		HouseOwner.State.CHASE:
			col = Color(1, 0.25, 0.2, 0.22)
	draw_colored_polygon(who.cone_points, col)


func _draw_indicator() -> void:
	var font := ThemeDB.fallback_font
	var top := Vector2(0, -58)
	if who.asleep:
		for i in 3:
			var k := fmod(_t * 0.6 + i / 3.0, 1.0)
			var pos := top + Vector2(8 + k * 22, 10 - k * 30)
			_outlined(font, pos, "z" if i % 2 == 0 else "Z", 18 + i * 3, Color(1, 1, 1, 1.0 - k))
		return
	match who.state:
		HouseOwner.State.SUSPICIOUS:
			_bubble(top, "?", Color.WHITE)
		HouseOwner.State.INVESTIGATE, HouseOwner.State.SEARCH, HouseOwner.State.INSPECT:
			_bubble(top, "?", Color("ffcf3f"))
		HouseOwner.State.DISTRACTED:
			_bubble(top, "...", Color("bfe8ff"))
		HouseOwner.State.CHASE:
			_bubble(top + Vector2(0, -absf(sin(_t * 10.0)) * 4.0), "!", Color("e84a3c"))
	if who.state != HouseOwner.State.CHASE and who.suspicion > 0.02:
		var r := Rect2(-18, -36, 36, 6)
		draw_rect(r, Color(0.08, 0.07, 0.1))
		var fill := Color("ffcf3f").lerp(Color("e84a3c"), who.suspicion)
		draw_rect(Rect2(r.position + Vector2(1, 1), Vector2((r.size.x - 2) * who.suspicion, 4)), fill)


func _bubble(c: Vector2, text: String, col: Color) -> void:
	draw_circle(c, 15, Color(0.08, 0.07, 0.1))
	draw_circle(c, 12, col)
	var font := ThemeDB.fallback_font
	var size := 24
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, c + Vector2(-w / 2.0, 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.08, 0.07, 0.1))


func _outlined(font: Font, pos: Vector2, text: String, size: int, col: Color) -> void:
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0.08, 0.07, 0.1, col.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
