class_name CharacterVisual
extends Node2D
## Procedural cartoon renderer for the thief and the house owners.
## Classic cartoon style: thick dark outlines, bright colors with a shaded
## underside, big expressive faces and exaggerated bobbing.
## Each owner gets a silhouette of their own through `look`:
##   hair: short | long | bun | curly | spiky (bald: true for a bald head)
##   hat: chef | cap | tiara        glasses | sunglasses | earrings: bool
##   coat / apron / tie / bow_tie: colors     shoes: color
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
	"shoes": Color("3a2a22"), "mustache": false, "bald": false, "hair_style": "short",
}

var _t := 0.0
var _once: StringName = &""
var _once_left := 0.0


func set_look(data: Dictionary) -> void:
	for k: String in data:
		var v: Variant = data[k]
		look[k] = Color(v) if v is String and String(v).begins_with("#") else v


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


func _col(key: String, fallback: Color) -> Color:
	var v: Variant = look.get(key, null)
	return v if v is Color else fallback


func _draw() -> void:
	var a := current_anim()
	if a == &"sleep":
		_draw_sleeping()
		return
	var step := 0.0
	var bob := 0.0
	var squash := 1.0
	var arm_lift := 0.0
	var lean := 0.0
	match a:
		&"walk", &"run", &"sneak":
			step = sin(_t)
			bob = -absf(sin(_t)) * (5.0 if a == &"run" else 3.0)
			lean = 0.12 if a == &"run" else 0.0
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
	var side := facing == Facing.LEFT or facing == Facing.RIGHT
	draw_set_transform(Vector2(0, bob), lean if side else 0.0, Vector2(-1 if flip else 1, squash))

	var shirt: Color = look["shirt"]
	var pants: Color = look["pants"]
	var coat := _col("coat", Color.TRANSPARENT)
	var sleeve := coat if coat.a > 0.0 else shirt
	var rx := 12.0 if side else 15.0
	var swing := step * 5.0
	var hy := lerpf(-1.0, -24.0, arm_lift)

	# Legs and shoes.
	var leg_dx := 4.0 if side else 6.5
	for i in 2:
		var sgn := -1.0 if i == 0 else 1.0
		var off := step * 5.0 * sgn
		var lx := leg_dx * sgn + (off if side else 0.0)
		var ly := 0.0 if side else off * 0.6
		_rbox(Rect2(lx - 4.5, ly, 9, 14), pants, 3)
		var shoe := Vector2(lx + (2.5 if side else 0.0), 15 + ly)
		_ellipse(shoe, 7 if side else 6, 4.5, _col("shoes", Color("3a2a22")), true)
		draw_circle(shoe + Vector2(-1.5, -1.5), 1.6, Color(1, 1, 1, 0.35))

	# Far arm (side view) behind the body.
	if side:
		_arm(Vector2(-2, -12), Vector2(-7 - swing, hy + 1), sleeve.darkened(0.15))

	# Backpack behind the body when facing down / to the side.
	if is_thief and facing == Facing.DOWN:
		_ellipse(Vector2(0, -9), 19, 15, look["bag"], true)
	if is_thief and side:
		_ellipse(Vector2(-13, -7), 9, 14, look["bag"], true)
		draw_line(Vector2(-13, -16), Vector2(-13, 2), Color(look["bag"]).darkened(0.3), 2)

	# Torso: shaded underside, highlight, outline.
	_torso(rx, coat.a > 0.0 and not side, shirt, coat)
	if is_thief:
		for y: float in [-11.0, -5.0, 1.0, 7.0]:
			var dy := (y + 4.0) / 13.0
			if absf(dy) < 1.0:
				var hw := rx * sqrt(1.0 - dy * dy) - 1.5
				draw_line(Vector2(-hw, y), Vector2(hw, y), look["stripe"], 3.0)
	elif not side and facing != Facing.UP:
		_front_details(rx)
	_ellipse(Vector2(0, -4), rx, 13, Color.TRANSPARENT, true)

	# Backpack on the back when facing up.
	if is_thief and facing == Facing.UP:
		var bag := Rect2(-13, -17, 26, 25)
		_rbox(bag, look["bag"], 6)
		_rbox(Rect2(-13, -17, 26, 9), Color(look["bag"]).darkened(0.25), 4)
		draw_circle(Vector2(0, -7), 3, Color("f2d16b"))

	# Arms.
	if side:
		_arm(Vector2(2, -12), Vector2(7 + swing, hy + 1), sleeve)
	else:
		for sgn: float in [-1.0, 1.0]:
			var hyy: float = hy + (swing * sgn * 0.5 if arm_lift == 0.0 else sin(_t + sgn) * 3.0)
			_arm(Vector2(sgn * (rx - 4), -12), Vector2(sgn * (rx + 3), hyy), sleeve)

	_draw_head(Vector2(0, -26), side, a)
	draw_set_transform(Vector2.ZERO)

	if a == &"caught":
		for i in 3:
			var ang := _t * 0.6 + i * TAU / 3.0
			_star(Vector2(cos(ang) * 16, -48 + sin(ang) * 5), 5.5, Color("ffcf3f"))
	if a == &"tired" or a == &"scared":
		var dc := Vector2(15, -38 + fmod(_t, 3.0) * 2.0)
		draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -6), dc + Vector2(3.5, 0), dc + Vector2(-3.5, 0)]), Color("8fd3f4"))
		draw_circle(dc, 3.5, Color("8fd3f4"))


func _torso(rx: float, open_coat: bool, shirt: Color, coat: Color) -> void:
	var base := coat if coat.a > 0.0 else shirt
	_ellipse(Vector2(0, -4), rx, 13, base.darkened(0.22), false)
	_ellipse(Vector2(0, -5.5), rx - 1.5, 11, base, false)
	_ellipse(Vector2(-rx * 0.35, -10), rx * 0.3, 3, base.lightened(0.3), false)
	if open_coat:
		# Shirt visible in a V under the collar.
		draw_colored_polygon(PackedVector2Array([Vector2(-6, -16), Vector2(6, -16), Vector2(0, 2)]), shirt)
		draw_polyline(PackedVector2Array([Vector2(-6, -16), Vector2(0, 2), Vector2(6, -16)]), OUTLINE, 2)


func _front_details(rx: float) -> void:
	var apron := _col("apron", Color.TRANSPARENT)
	if apron.a > 0.0:
		_rbox(Rect2(-rx + 4, -8, 2 * rx - 8, 15), apron, 4, 2)
		draw_line(Vector2(-5, -16), Vector2(-5, -8), apron, 2)
		draw_line(Vector2(5, -16), Vector2(5, -8), apron, 2)
	var tie := _col("tie", Color.TRANSPARENT)
	if tie.a > 0.0:
		var pts := PackedVector2Array([Vector2(-2.5, -16), Vector2(2.5, -16), Vector2(3.5, -2), Vector2(0, 2), Vector2(-3.5, -2)])
		draw_colored_polygon(pts, tie)
		pts.append(pts[0])
		draw_polyline(pts, OUTLINE, 1.5)
	var bow := _col("bow_tie", Color.TRANSPARENT)
	if bow.a > 0.0:
		for sgn: float in [-1.0, 1.0]:
			var pts := PackedVector2Array([Vector2(0, -15), Vector2(sgn * 7, -19), Vector2(sgn * 7, -11)])
			draw_colored_polygon(pts, bow)
			pts.append(pts[0])
			draw_polyline(pts, OUTLINE, 1.5)
		draw_circle(Vector2(0, -15), 2.2, bow.darkened(0.3))


func _arm(shoulder: Vector2, hand: Vector2, sleeve: Color) -> void:
	draw_line(shoulder, hand, OUTLINE, 8)
	draw_line(shoulder, hand.lerp(shoulder, 0.25), sleeve, 4.5)
	draw_circle(hand, 5.5, OUTLINE)
	draw_circle(hand, 4, look["skin"])


func _draw_head(c: Vector2, side: bool, a: StringName) -> void:
	var skin: Color = look["skin"]
	var hair: Color = look["hair"]
	var style: String = look.get("hair_style", "short")
	var bald: bool = look.get("bald", false)
	var up := facing == Facing.UP
	# Long hair falls behind the head.
	if not is_thief and not bald and style == "long":
		var back := c + Vector2(-4 if side else 0, 5)
		_ellipse(back, 15 if side else 17, 16, hair, true)
	# Ears.
	if not up:
		var ear_x: Array = [-3.0] if side else [-14.5, 14.5]
		for ex: float in ear_x:
			draw_circle(c + Vector2(ex, 2), 4.5, OUTLINE)
			draw_circle(c + Vector2(ex, 2), 3, skin.darkened(0.08))
			if look.get("earrings", false):
				draw_circle(c + Vector2(ex, 7.5), 2.2, Color("ffcf3f"))
	# Head.
	draw_circle(c, 16.5, OUTLINE)
	draw_circle(c, 14.5, skin)
	draw_circle(c + Vector2(4, 4), 11, skin.darkened(0.05))
	draw_circle(c + Vector2(-1, -1), 11, skin)
	if side and not up:
		draw_circle(c + Vector2(14, 2), 4.5, OUTLINE)
		draw_circle(c + Vector2(14, 2), 3, skin)
	if is_thief:
		_beanie(c, side)
	elif bald:
		draw_arc(c, 13, PI * 0.78, PI * 1.08, 6, hair, 5)
		draw_arc(c, 13, -PI * 0.08, PI * 0.22, 6, hair, 5)
		draw_circle(c + Vector2(-5, -8), 3, Color(1, 1, 1, 0.45))
	elif up:
		draw_circle(c, 14.5, hair)
		if style == "bun":
			_bun(c + Vector2(0, -2))
	else:
		_hair(c, side, hair, style)
	_hat(c, side)
	if up:
		return
	_face(c, side, a)


func _hair(c: Vector2, side: bool, hair: Color, style: String) -> void:
	var cap := _arc_points(c, 15, PI * 1.02, TAU * 0.99, 14)
	if side:
		cap.append(c + Vector2(-15, 4))
	draw_colored_polygon(cap, hair)
	draw_polyline(cap, OUTLINE, 2)
	match style:
		"spiky":
			for i in 5:
				var ang := PI * (1.15 + i * 0.175)
				var base := c + Vector2(cos(ang), sin(ang)) * 13
				var tip := c + Vector2(cos(ang), sin(ang)) * 21
				var n := Vector2(cos(ang + PI / 2), sin(ang + PI / 2)) * 4
				var pts := PackedVector2Array([base - n, tip, base + n])
				draw_colored_polygon(pts, hair)
				draw_polyline(pts, OUTLINE, 2)
		"curly":
			for i in 7:
				var ang := PI * (1.0 + i / 6.0)
				var p := c + Vector2(cos(ang), sin(ang)) * 14
				draw_circle(p, 6, OUTLINE)
				draw_circle(p, 4.5, hair)
		"bun":
			_bun(c + Vector2(0, -13))
		_:
			# Fringe bumps.
			for i in 3:
				var p := c + Vector2(-8 + i * 8, -7) + (Vector2(4, 0) if side else Vector2.ZERO)
				draw_circle(p, 4.5, hair)
	draw_circle(c + Vector2(-6, -10), 2.5, hair.lightened(0.35))


func _bun(p: Vector2) -> void:
	draw_circle(p, 7.5, OUTLINE)
	draw_circle(p, 6, look["hair"])
	draw_circle(p + Vector2(-2, -2), 2, Color(look["hair"]).lightened(0.35))


func _beanie(c: Vector2, side: bool) -> void:
	var dark := Color("1d1d2b")
	var dome := _arc_points(c, 15.5, PI, TAU, 14)
	draw_colored_polygon(dome, dark)
	draw_polyline(dome, OUTLINE, 2)
	_rbox(Rect2(c + Vector2(-16, -6), Vector2(32, 6)), Color("2f2f45"), 3, 2)
	var pom := c + Vector2(-6 if side else 0, -17)
	draw_circle(pom, 5.5, OUTLINE)
	draw_circle(pom, 4, Color("e84a3c"))


func _hat(c: Vector2, side: bool) -> void:
	match String(look.get("hat", "")):
		"chef":
			for p: Vector2 in [Vector2(-8, -21), Vector2(0, -25), Vector2(8, -21)]:
				draw_circle(c + p, 8.5, OUTLINE)
			for p: Vector2 in [Vector2(-8, -21), Vector2(0, -25), Vector2(8, -21)]:
				draw_circle(c + p, 7, Color.WHITE)
			_rbox(Rect2(c + Vector2(-13, -16), Vector2(26, 8)), Color.WHITE, 3, 2)
		"cap":
			var col := _col("hat_color", Color("2c3e50"))
			var dome := _arc_points(c + Vector2(0, -3), 15, PI, TAU, 12)
			draw_colored_polygon(dome, col)
			draw_polyline(dome, OUTLINE, 2)
			if side:
				_rbox(Rect2(c + Vector2(8, -6), Vector2(14, 5)), col.darkened(0.2), 2, 2)
			else:
				_ellipse(c + Vector2(0, -3), 15, 4, col.darkened(0.2), true)
				draw_circle(c + Vector2(0, -10), 3, Color("ffcf3f"))
		"tiara":
			var pts := PackedVector2Array()
			for i in 7:
				pts.append(c + Vector2(-10 + i * 3.33, -12 if i % 2 == 0 else -19))
			pts.append(c + Vector2(10, -10))
			pts.append(c + Vector2(-10, -10))
			draw_colored_polygon(pts, Color("ffcf3f"))
			draw_polyline(pts, OUTLINE, 1.5)
			draw_circle(c + Vector2(0, -15), 2, Color("ff5fa2"))


func _face(c: Vector2, side: bool, a: StringName) -> void:
	var ey := c.y + 1
	var eyes: Array = [8.0] if side else [-5.5, 5.5]
	if is_thief:
		# The classic black mask with eye holes.
		_rbox(Rect2(Vector2(-2.0 if side else -15.0, ey - 5.5), Vector2(17.0 if side else 30.0, 10)), Color("141218"), 5, 0)
	var mood := _mood(a)
	for ex: float in eyes:
		if a == &"caught":
			var xc := OUTLINE if not is_thief else Color.WHITE
			draw_line(Vector2(ex - 3, ey - 3), Vector2(ex + 3, ey + 3), xc, 2.5)
			draw_line(Vector2(ex + 3, ey - 3), Vector2(ex - 3, ey + 3), xc, 2.5)
			continue
		var big := mood == "scared"
		var er := 4.8 if big else 4.0
		if look.get("sunglasses", false):
			continue
		_ellipse(Vector2(ex, ey), er - 0.5, er, Color.WHITE, false)
		var look_dx := 1.5 if side else (sin(_t * 0.2) * 1.2 if a == &"look" else 0.0)
		draw_circle(Vector2(ex + look_dx, ey + 0.5), 2.4 if big else 2.1, OUTLINE)
		draw_circle(Vector2(ex + look_dx - 0.8, ey - 0.6), 0.9, Color.WHITE)
		if mood == "sleepy":
			draw_rect(Rect2(Vector2(ex - er, ey - er - 1), Vector2(er * 2, er + 1)), look["skin"])
			draw_line(Vector2(ex - er, ey), Vector2(ex + er, ey), OUTLINE, 1.5)
	# Eyebrows tell the mood.
	if not is_thief or a != &"caught":
		for ex: float in eyes:
			var inner := -1.0 if ex < 0.0 else 1.0
			if side:
				inner = -1.0
			var y0 := ey - 7.0
			var tilt := 0.0
			match mood:
				"angry": tilt = 2.5
				"scared": tilt = -2.0
				"suspicious": tilt = 2.0 if ex > 0.0 or side else -1.5
			if mood == "scared":
				y0 -= 2.5
			var brow := _col("hair", OUTLINE) if not is_thief else Color("f2c49b")
			if look.get("bald", false) and not is_thief:
				brow = brow.darkened(0.3)
			draw_line(Vector2(ex - 3.5 * inner, y0 - tilt * 0.5), Vector2(ex + 3.5 * inner, y0 + tilt * 0.5), OUTLINE, 3.5)
			draw_line(Vector2(ex - 3.0 * inner, y0 - tilt * 0.5), Vector2(ex + 3.0 * inner, y0 + tilt * 0.5), brow, 1.5)
	if look.get("glasses", false):
		for ex: float in eyes:
			draw_arc(Vector2(ex, ey), 5.8, 0, TAU, 16, OUTLINE, 1.8)
		if not side:
			draw_line(Vector2(-0.5, ey), Vector2(0.5, ey), OUTLINE, 1.8)
		else:
			draw_line(Vector2(2.2, ey), Vector2(-3, ey - 1), OUTLINE, 1.8)
	if look.get("sunglasses", false):
		for ex: float in eyes:
			_rbox(Rect2(Vector2(ex - 5.5, ey - 3.5), Vector2(11, 7.5)), Color("141218"), 3, 0)
			draw_line(Vector2(ex - 3, ey - 1.5), Vector2(ex - 0.5, ey - 1.5), Color(1, 1, 1, 0.5), 1.5)
		if not side:
			draw_line(Vector2(-1, ey - 1), Vector2(1, ey - 1), Color("141218"), 2)
	# Cheeks and nose.
	var skin: Color = look["skin"]
	if not side and not is_thief:
		draw_circle(Vector2(-9, ey + 5), 3, Color(1, 0.4, 0.45, 0.35))
		draw_circle(Vector2(9, ey + 5), 3, Color(1, 0.4, 0.45, 0.35))
	if not side:
		_ellipse(Vector2(0, ey + 4), 2.5, 2, skin.darkened(0.18), false)
	# Mustache and mouth.
	var mx := 9.0 if side else 0.0
	if look.get("mustache", false):
		for sgn: float in [-1.0, 1.0]:
			_ellipse(Vector2(mx + sgn * 4.5, ey + 7.5), 5.5, 3, Color(look["hair"]), true)
	var my := ey + (11.0 if look.get("mustache", false) else 9.0)
	match mood:
		"happy":
			var smile := _arc_points(Vector2(mx, my - 2), 5, 0.1, PI - 0.1, 8)
			draw_colored_polygon(smile, Color("5c1f2a"))
			draw_polyline(smile, OUTLINE, 1.5)
			draw_circle(Vector2(mx, my + 1.5), 2, Color("ff7a8a"))
		"scared":
			_ellipse(Vector2(mx, my), 3, 3.8, Color("5c1f2a"), true)
		"angry":
			_rbox(Rect2(Vector2(mx - 5, my - 2), Vector2(10, 5)), Color("5c1f2a"), 2, 1)
			draw_line(Vector2(mx - 4, my - 0.5), Vector2(mx + 4, my - 0.5), Color.WHITE, 1.5)
		"suspicious":
			draw_line(Vector2(mx - 3, my), Vector2(mx + 4, my - 1.5), OUTLINE, 2)
		"sleepy":
			draw_line(Vector2(mx - 3, my), Vector2(mx + 3, my), OUTLINE, 2)
		_:
			draw_arc(Vector2(mx, my - 3), 4, 0.35, PI - 0.35, 8, OUTLINE, 2)


func _mood(a: StringName) -> String:
	match a:
		&"celebrate", &"steal": return "happy"
		&"scared", &"caught": return "scared"
		&"tired": return "sleepy"
		&"look": return "suspicious"
		&"run": return "happy" if is_thief else "angry"
	return "neutral"


func _draw_sleeping() -> void:
	# Lying on the side, breathing, with floating Zzz handled by the owner overlay.
	var breathe := 1.0 + sin(_t * 0.3) * 0.04
	_ellipse(Vector2(0, 12), 30, 8, Color(0, 0, 0, 0.25), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, breathe))
	_rbox(Rect2(18, -6, 18, 12), look["pants"], 5)
	var body := _col("coat", look["shirt"])
	_ellipse(Vector2(6, 0), 22, 12, body.darkened(0.2), false)
	_ellipse(Vector2(6, -1.5), 20, 10, body, false)
	_ellipse(Vector2(6, 0), 22, 12, Color.TRANSPARENT, true)
	# Blanket over the legs.
	_rbox(Rect2(14, -10, 26, 20), Color("5b8fd9"), 6)
	draw_set_transform(Vector2.ZERO)
	var c := Vector2(-20, -2)
	draw_circle(c, 14, OUTLINE)
	draw_circle(c, 12, look["skin"])
	if not look.get("bald", false):
		var cap := _arc_points(c, 12.5, PI * 1.05, TAU * 0.95, 10)
		draw_colored_polygon(cap, look["hair"])
	draw_arc(c + Vector2(-4, 1), 2.5, 0.2, PI - 0.2, 6, OUTLINE, 2)
	draw_arc(c + Vector2(4, 1), 2.5, 0.2, PI - 0.2, 6, OUTLINE, 2)
	draw_circle(c + Vector2(0, 7), 2, Color("5c1f2a"))
	if look.get("mustache", false):
		_ellipse(c + Vector2(0, 5.5), 6, 2.5, Color(look["hair"]), false)


static var _boxes := {}


func _rbox(r: Rect2, color: Color, radius: float = 4.0, border: float = W) -> void:
	var key := "%s|%d|%d" % [color.to_html(), int(radius), int(border)]
	var sb: StyleBoxFlat = _boxes.get(key)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = color
		sb.set_corner_radius_all(int(radius))
		sb.border_color = OUTLINE
		sb.set_border_width_all(int(border))
		sb.anti_aliasing = true
		_boxes[key] = sb
	draw_style_box(sb, r)


func _ellipse(c: Vector2, rx: float, ry: float, color: Color, outline_only: bool) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var ang := TAU * i / 24.0
		pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
	if color.a > 0.0:
		draw_colored_polygon(pts, color)
	if outline_only:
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
	pts.append(pts[0])
	draw_polyline(pts, OUTLINE, 1.5)
