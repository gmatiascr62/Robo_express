class_name CharacterVisual
extends Node2D
## Procedural cartoon renderer for the thief and the house owners.
## Placeholder art: thick outlines, bright colors, exaggerated bobbing.
## Final sprite sheets can replace this node without touching gameplay code,
## as long as they expose `facing`, `anim` and `play_once()`.

enum Facing { DOWN, UP, LEFT, RIGHT }

const OUTLINE := Color(0.08, 0.07, 0.1)
const W := 3.0

var facing: int = Facing.DOWN
## idle, walk, sneak, run, steal, caught, celebrate, scared, tired, sleep, look
var anim: StringName = &"idle"
var is_thief := true
var look := {
	"skin": Color("f2c49b"), "shirt": Color("ffffff"), "stripe": Color("1d1d2b"),
	"pants": Color("2c2c3e"), "hair": Color("1d1d2b"), "bag": Color("b0763c"),
	"mustache": false, "bald": false,
}

var _t := 0.0
var _once: StringName = &""
var _once_left := 0.0


func set_look(data: Dictionary) -> void:
	for k: String in data:
		look[k] = Color(data[k]) if data[k] is String else data[k]


func set_facing_from_vector(v: Vector2) -> void:
	if v.length_squared() < 0.0001:
		return
	if absf(v.x) > absf(v.y) * 1.1:
		facing = Facing.RIGHT if v.x > 0 else Facing.LEFT
	else:
		facing = Facing.DOWN if v.y > 0 else Facing.UP


## Plays a short animation that overrides `anim` for `duration` seconds.
func play_once(name: StringName, duration: float) -> void:
	_once = name
	_once_left = duration


func current_anim() -> StringName:
	return _once if _once_left > 0.0 else anim


func _process(delta: float) -> void:
	_once_left = maxf(0.0, _once_left - delta)
	var a := current_anim()
	var speed := 1.0
	match a:
		&"walk": speed = 2.2
		&"sneak": speed = 1.2
		&"run": speed = 3.6
		&"steal": speed = 4.0
		&"scared", &"celebrate": speed = 2.5
	_t += delta * speed * TAU
	queue_redraw()


func _draw() -> void:
	var a := current_anim()
	if a == &"sleep":
		_draw_sleeping()
		return
	var step := 0.0
	var bob := 0.0
	var squash := 1.0
	var arm_lift := 0.0
	match a:
		&"walk", &"run", &"sneak":
			step = sin(_t)
			bob = -absf(sin(_t)) * (5.0 if a == &"run" else 3.0)
		&"idle", &"look":
			bob = sin(_t * 0.25) * 1.2
		&"tired":
			bob = sin(_t * 0.6) * 2.0
			squash = 0.94
		&"steal":
			arm_lift = 0.6 + 0.4 * sin(_t)
		&"celebrate":
			bob = -absf(sin(_t)) * 14.0
			arm_lift = 1.0
		&"scared":
			bob = -absf(sin(_t * 2.0)) * 8.0
			arm_lift = 1.0
		&"caught":
			squash = 0.8
	if a == &"sneak":
		squash = 0.88

	# Shadow (does not bob).
	_ellipse(Vector2(0, 16), 18, 7, Color(0, 0, 0, 0.28), false)

	var flip := facing == Facing.LEFT
	draw_set_transform(Vector2(0, bob), 0, Vector2(-1 if flip else 1, squash))
	var side := facing == Facing.LEFT or facing == Facing.RIGHT

	# Legs and shoes.
	var leg_dx := 4.0 if side else 7.0
	for i in 2:
		var sgn := -1.0 if i == 0 else 1.0
		var off := step * 5.0 * sgn
		var lx := leg_dx * sgn + (off if side else 0.0)
		var ly := 0.0 if side else off * 0.6
		draw_rect(Rect2(lx - 4, 2 + ly, 8, 12), look["pants"])
		_ellipse(Vector2(lx + (2 if side else 0), 15 + ly), 6, 4, OUTLINE, false)

	# Backpack behind the body when facing down / to the side.
	if is_thief and facing == Facing.DOWN:
		_ellipse(Vector2(0, -8), 19, 15, look["bag"], true)
	if is_thief and side:
		_ellipse(Vector2(-13, -6), 9, 14, look["bag"], true)

	# Body.
	var rx := 12.0 if side else 15.0
	_ellipse(Vector2(0, -4), rx, 13, look["shirt"], false)
	if is_thief:
		for y: float in [-11.0, -5.0, 1.0, 7.0]:
			var dy := (y + 4.0) / 13.0
			if absf(dy) < 1.0:
				var hw := rx * sqrt(1.0 - dy * dy) - 1.5
				draw_line(Vector2(-hw, y), Vector2(hw, y), look["stripe"], 3.0)
	_ellipse(Vector2(0, -4), rx, 13, Color.TRANSPARENT, true)

	# Backpack on the back when facing up.
	if is_thief and facing == Facing.UP:
		var bag := Rect2(-13, -16, 26, 24)
		draw_rect(bag, look["bag"])
		draw_rect(Rect2(-13, -16, 26, 8), Color(look["bag"]).darkened(0.25))
		draw_rect(bag, OUTLINE, false, W)
		draw_circle(Vector2(0, -6), 2.5, Color("f2d16b"))

	# Hands.
	var swing := step * 5.0
	var hy := lerpf(-2.0, -22.0, arm_lift)
	if side:
		draw_circle(Vector2(6 + swing, hy + 2), 5, OUTLINE)
		draw_circle(Vector2(6 + swing, hy + 2), 3.5, look["skin"])
	else:
		for sgn in [-1.0, 1.0]:
			var hx: float = sgn * (rx + 2)
			var hyy: float = hy + (swing * sgn * 0.5 if arm_lift == 0.0 else sin(_t + sgn) * 3.0)
			draw_circle(Vector2(hx, hyy), 5, OUTLINE)
			draw_circle(Vector2(hx, hyy), 3.5, look["skin"])

	_draw_head(Vector2(0, -24), side, a)
	draw_set_transform(Vector2.ZERO)

	if a == &"caught":
		for i in 3:
			var ang := _t * 0.6 + i * TAU / 3.0
			_star(Vector2(cos(ang) * 16, -44 + sin(ang) * 5), 5, Color("ffcf3f"))
	if a == &"tired" or a == &"scared":
		draw_circle(Vector2(14, -34 + fmod(_t, 3.0) * 2.0), 3.5, Color("8fd3f4"))


func _draw_head(c: Vector2, side: bool, a: StringName) -> void:
	var skin: Color = look["skin"]
	draw_circle(c, 14, OUTLINE)
	draw_circle(c, 12, skin)
	if side:
		# Nose.
		draw_circle(c + Vector2(12, 2), 4.5, OUTLINE)
		draw_circle(c + Vector2(12, 2), 3, skin)
	if is_thief:
		# Beanie.
		draw_colored_polygon(_arc_points(c, 13, PI, TAU, 12), Color("1d1d2b"))
		draw_rect(Rect2(c + Vector2(-13, -5), Vector2(26, 4)), Color("2c2c3e"))
	elif not look.get("bald", false):
		draw_colored_polygon(_arc_points(c, 13, PI, TAU, 12), look["hair"])
	else:
		draw_arc(c, 12, PI * 0.8, PI * 1.05, 6, look["hair"], 5)
		draw_arc(c, 12, -PI * 0.05, PI * 0.2, 6, look["hair"], 5)
	if facing == Facing.UP:
		return
	var ey := c.y + 1
	if is_thief:
		# The classic black mask.
		var mx0 := -2.0 if side else -13.0
		draw_rect(Rect2(Vector2(mx0, ey - 5), Vector2(15.0 if side else 26.0, 9)), Color("141218"))
	var eyes: Array = [7.0] if side else [-5.5, 5.5]
	for ex: float in eyes:
		if a == &"caught":
			draw_line(Vector2(ex - 3, ey - 3), Vector2(ex + 3, ey + 3), OUTLINE if not is_thief else Color.WHITE, 2)
			draw_line(Vector2(ex + 3, ey - 3), Vector2(ex - 3, ey + 3), OUTLINE if not is_thief else Color.WHITE, 2)
			continue
		var big := a == &"scared"
		draw_circle(Vector2(ex, ey), 4.5 if big else 3.5, Color.WHITE)
		draw_circle(Vector2(ex + (1.5 if side else 0.0), ey + 0.5), 2.0 if big else 1.8, OUTLINE)
	if look.get("mustache", false):
		var mx := 8.0 if side else 0.0
		_ellipse(Vector2(mx - 4, ey + 7), 5, 2.5, Color(look["hair"]), false)
		_ellipse(Vector2(mx + 4, ey + 7), 5, 2.5, Color(look["hair"]), false)
	elif a == &"celebrate" or a == &"steal":
		draw_arc(Vector2(3.0 if side else 0.0, ey + 6), 4, 0.2, PI - 0.2, 8, OUTLINE, 2)
	elif a == &"scared" or a == &"caught":
		draw_circle(Vector2(3.0 if side else 0.0, ey + 8), 3, OUTLINE)


func _draw_sleeping() -> void:
	# Lying on the side, breathing, with floating Zzz handled by the owner overlay.
	var breathe := 1.0 + sin(_t * 0.3) * 0.04
	_ellipse(Vector2(0, 12), 30, 8, Color(0, 0, 0, 0.25), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, breathe))
	_ellipse(Vector2(6, 0), 22, 12, look["shirt"], false)
	_ellipse(Vector2(6, 0), 22, 12, Color.TRANSPARENT, true)
	draw_rect(Rect2(20, -6, 16, 12), look["pants"])
	draw_rect(Rect2(20, -6, 16, 12), OUTLINE, false, W)
	draw_set_transform(Vector2.ZERO)
	var c := Vector2(-20, -2)
	draw_circle(c, 13, OUTLINE)
	draw_circle(c, 11, look["skin"])
	draw_line(c + Vector2(-6, 0), c + Vector2(-2, 0), OUTLINE, 2)
	draw_line(c + Vector2(2, 0), c + Vector2(6, 0), OUTLINE, 2)
	if look.get("mustache", false):
		_ellipse(c + Vector2(0, 6), 6, 2.5, Color(look["hair"]), false)


func _ellipse(c: Vector2, rx: float, ry: float, color: Color, outline_only: bool) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var ang := TAU * i / 24.0
		pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
	if color.a > 0.0:
		draw_colored_polygon(pts, color)
	if outline_only or color.a >= 0.99:
		pts.append(pts[0])
		draw_polyline(pts, OUTLINE, W)


func _arc_points(c: Vector2, r: float, from: float, to: float, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var ang := lerpf(from, to, float(i) / n)
		pts.append(c + Vector2(cos(ang), sin(ang)) * r)
	return pts


func _star(c: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var ang := -PI / 2 + i * PI / 5
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	draw_colored_polygon(pts, color)
