class_name DogVisual
extends Node2D
## Procedural cartoon dog (placeholder art). Anims: idle, walk, run, bark, sit, sleep.

const OUTLINE := Color(0.08, 0.07, 0.1)

var anim: StringName = &"idle"
var facing_left := false
var facing_up := false
var coat := {"body": Color("d9a066"), "spot": Color("8a5a2b"), "collar": Color("e84a3c"), "spots": true, "big": false}
var _t := 0.0


func set_coat(data: Dictionary) -> void:
	for k: String in data:
		coat[k] = Color(data[k]) if data[k] is String else data[k]


func _process(delta: float) -> void:
	var speed := 1.0
	match anim:
		&"walk": speed = 2.5
		&"run": speed = 4.5
		&"bark": speed = 3.0
	_t += delta * speed * TAU
	queue_redraw()


func _draw() -> void:
	var body: Color = coat["body"]
	var k := 1.2 if coat.get("big", false) else 1.0
	_ellipse(Vector2(0, 12), 22 * k, 6, Color(0, 0, 0, 0.25), false)
	if anim == &"sleep":
		var breathe := 1.0 + sin(_t * 0.3) * 0.05
		draw_set_transform(Vector2.ZERO, 0, Vector2(k, k * breathe))
		_ellipse(Vector2(0, 2), 18, 11, body, true)
		_ellipse(Vector2(-12, 0), 9, 8, body, true)
		draw_line(Vector2(-16, -1), Vector2(-11, -1), OUTLINE, 2)
		_ellipse(Vector2(-6, -6), 5, 4, coat["spot"], false)
		draw_set_transform(Vector2.ZERO)
		return
	var bob := -absf(sin(_t)) * (4.0 if anim == &"run" else 2.0) if anim in [&"walk", &"run"] else 0.0
	if anim == &"bark":
		bob = -absf(sin(_t)) * 3.0
	draw_set_transform(Vector2(0, bob), 0, Vector2((-1 if facing_left else 1) * k, k))
	var step := sin(_t) * 4.0 if anim in [&"walk", &"run"] else 0.0
	# Legs.
	for x: float in [-10.0, -4.0, 6.0, 12.0]:
		var off := step if int(x) % 4 == 0 else -step
		draw_line(Vector2(x, 2), Vector2(x + off * 0.5, 12), OUTLINE, 6)
		draw_line(Vector2(x, 2), Vector2(x + off * 0.5, 11), body.darkened(0.1), 3)
	# Tail (wags).
	var wag := sin(_t * 3.0) * 0.6
	draw_line(Vector2(-16, -2), Vector2(-16, -2) + Vector2(-9, -6).rotated(wag), OUTLINE, 6)
	draw_line(Vector2(-16, -2), Vector2(-16, -2) + Vector2(-9, -6).rotated(wag), body, 3)
	# Body.
	if anim == &"sit":
		_ellipse(Vector2(-2, -2), 13, 12, body, true)
	else:
		_ellipse(Vector2(0, -2), 18, 10, body, true)
	if coat.get("spots", false):
		_ellipse(Vector2(-6, -5), 6, 4, coat["spot"], false)
	# Head.
	var head := Vector2(16, -12) if not facing_up else Vector2(10, -16)
	_ellipse(head, 10, 9, body, true)
	_ellipse(head + Vector2(8, 3), 6, 4, body.lightened(0.15), true)
	draw_circle(head + Vector2(13, 2), 2.5, OUTLINE)
	draw_circle(head + Vector2(2, -2), 2.2, OUTLINE)
	# Ear.
	_ellipse(head + Vector2(-5, -2), 4, 7, coat["spot"], true)
	# Collar.
	draw_line(head + Vector2(-8, 6), head + Vector2(2, 9), coat["collar"], 4)
	if anim == &"bark":
		draw_circle(head + Vector2(11, 7), 3.5, Color("c0392b"))
	draw_set_transform(Vector2.ZERO)


func _ellipse(c: Vector2, rx: float, ry: float, color: Color, outline: bool) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
	if outline:
		pts.append(pts[0])
		draw_polyline(pts, OUTLINE, 2.5)
