class_name DogVisual
extends Node2D
## Procedural cartoon dog. Anims: idle, walk, run, bark, sit, sleep.
## Each dog type is a breed with its own silhouette (coat.breed):
##   basset   (sleeper): long low body, droopy ears, heavy eyelids
##   terrier  (barker):  small and fluffy, perky ears, beard
##   doberman (chaser):  big, pointy ears, tan markings, spiked collar

const OUTLINE := Color(0.08, 0.07, 0.1)
const BREEDS := {
	"basset": {"rx": 22.0, "ry": 9.0, "leg": 6.0, "head": Vector2(11, 9.5)},
	"terrier": {"rx": 15.0, "ry": 9.5, "leg": 8.0, "head": Vector2(10, 9.5)},
	"doberman": {"rx": 18.0, "ry": 9.5, "leg": 11.0, "head": Vector2(10, 8.5)},
}

var anim: StringName = &"idle"
var facing_left := false
var facing_up := false
var coat := {"body": Color("d9a066"), "spot": Color("8a5a2b"), "collar": Color("e84a3c"),
	"spots": true, "big": false, "breed": "terrier"}
var _t := 0.0


func set_coat(data: Dictionary) -> void:
	for k: String in data:
		var v: Variant = data[k]
		coat[k] = Color(v) if v is String and String(v).begins_with("#") else v


func _process(delta: float) -> void:
	var speed := 1.0
	match anim:
		&"walk": speed = 2.5
		&"run": speed = 4.5
		&"bark": speed = 3.0
	_t += delta * speed * TAU
	queue_redraw()


func _draw() -> void:
	var breed: String = coat.get("breed", "terrier")
	var b: Dictionary = BREEDS.get(breed, BREEDS["terrier"])
	var body: Color = coat["body"]
	var spot: Color = coat["spot"]
	var k := 1.2 if coat.get("big", false) else 1.0
	_ellipse(Vector2(0, 12), (b["rx"] + 6.0) * k, 6, Color(0, 0, 0, 0.25), false)
	if anim == &"sleep":
		_draw_sleep(breed, b, body, spot, k)
		return
	var moving := anim == &"walk" or anim == &"run"
	var bob := -absf(sin(_t)) * (4.0 if anim == &"run" else 2.0) if moving else 0.0
	if anim == &"bark":
		bob = -absf(sin(_t)) * 3.0
	draw_set_transform(Vector2(0, bob), 0, Vector2((-1 if facing_left else 1) * k, k))
	var rx: float = b["rx"]
	var ry: float = b["ry"]
	var leg: float = b["leg"]
	var by := 10.0 - leg - ry * 0.55
	var step := sin(_t) * 4.0 if moving else 0.0
	var sit := anim == &"sit"

	# Far legs (darker), tail, body, belly, spots, near legs.
	var leg_x: Array = [-rx * 0.3, rx * 0.45] if sit else [-rx + 6.0, rx - 6.0]
	for i in 2:
		var x: float = leg_x[i] + 3.0
		_leg(Vector2(x, by + ry * 0.3), leg, -step if i == 0 else step, body.darkened(0.25), sit and i == 0)
	_tail(breed, Vector2(-rx + 2, by - 2), body, spot)
	if sit:
		_ellipse(Vector2(-3, by - 3), rx * 0.75, ry + 3, body, true)
		_ellipse(Vector2(-1, by + 1), rx * 0.5, ry * 0.6, body.lightened(0.22), false)
	else:
		_ellipse(Vector2(0, by), rx, ry, body, true)
		_ellipse(Vector2(1, by + ry * 0.35), rx * 0.7, ry * 0.45, body.lightened(0.22), false)
		_ellipse(Vector2(-rx * 0.3, by - ry * 0.45), rx * 0.35, 2.5, body.lightened(0.3), false)
	if coat.get("spots", false) and not sit:
		_ellipse(Vector2(-rx * 0.35, by - 2), 6, 4.5, spot, false)
		_ellipse(Vector2(rx * 0.25, by - 4), 4, 3, spot, false)
	for i in 2:
		var x: float = leg_x[i]
		_leg(Vector2(x, by + ry * 0.3), leg, step if i == 0 else -step, body, sit and i == 0)

	# Head.
	var head := Vector2(rx - 1, by - ry - 2) if not facing_up else Vector2(rx - 5, by - ry - 6)
	if sit:
		head = Vector2(rx * 0.45, by - ry - 8)
	_head(breed, b, head, body, spot)
	draw_set_transform(Vector2.ZERO)


func _leg(top: Vector2, length: float, swing: float, color: Color, folded: bool) -> void:
	var foot := top + Vector2(swing * 0.5, length)
	if folded:
		foot = top + Vector2(5, length * 0.5)
	draw_line(top, foot, OUTLINE, 8)
	draw_line(top, foot, color, 4.5)
	_ellipse(foot + Vector2(1.5, 0.5), 4.5, 3, color.lightened(0.15), true)


func _tail(breed: String, base: Vector2, body: Color, spot: Color) -> void:
	var wag := sin(_t * 3.0) * 0.6
	match breed:
		"doberman":
			var tip := base + Vector2(-5, -6).rotated(wag * 0.4)
			draw_line(base, tip, OUTLINE, 7)
			draw_line(base, tip, body, 3.5)
		"basset":
			var pts := PackedVector2Array()
			for i in 6:
				var u := i / 5.0
				pts.append(base + Vector2(-14 * u, -10 * u + sin(u * PI) * -3).rotated(wag * 0.5))
			draw_polyline(pts, OUTLINE, 7)
			draw_polyline(pts, body, 3.5)
			draw_circle(pts[pts.size() - 1], 2.2, Color.WHITE)
		_:
			var tip := base + Vector2(-6, -11).rotated(wag)
			draw_line(base, tip, OUTLINE, 7)
			draw_line(base, tip, body, 3.5)
			draw_circle(tip, 3.5, OUTLINE)
			draw_circle(tip, 2.2, body.lightened(0.2))


func _head(breed: String, b: Dictionary, head: Vector2, body: Color, spot: Color) -> void:
	var hs: Vector2 = b["head"]
	var angry := anim == &"bark" or (anim == &"run" and breed != "basset")
	# Ears behind (pointy ones) or after (droopy ones).
	if breed == "doberman":
		for dx: float in [-5.0, 2.0]:
			_tri(head + Vector2(dx - 3, -hs.y + 3), head + Vector2(dx, -hs.y - 11), head + Vector2(dx + 4, -hs.y + 2), body)
			draw_line(head + Vector2(dx - 0.5, -hs.y + 1), head + Vector2(dx, -hs.y - 7), spot, 2)
	elif breed == "terrier":
		_tri(head + Vector2(-8, -hs.y + 4), head + Vector2(-5, -hs.y - 7), head + Vector2(-1, -hs.y + 2), spot)
		_tri(head + Vector2(0, -hs.y + 2), head + Vector2(4, -hs.y - 6), head + Vector2(6, -hs.y + 4), spot)
	_ellipse(head, hs.x, hs.y, body, true)
	_ellipse(head + Vector2(-3, -3), hs.x * 0.45, hs.y * 0.3, body.lightened(0.25), false)
	# Snout.
	var muzzle := Color("c98a4b") if breed == "doberman" else body.lightened(0.18)
	var sn := head + Vector2(hs.x * 0.75, 2.5)
	var snw := 8.0 if breed == "doberman" else 6.5
	_ellipse(sn, snw, 5, muzzle, true)
	draw_circle(sn + Vector2(snw - 1.5, -1.5), 3, OUTLINE)
	draw_circle(sn + Vector2(snw - 2.5, -2.5), 1, Color(1, 1, 1, 0.7))
	if breed == "terrier":
		for i in 3:
			draw_circle(sn + Vector2(-2 + i * 3, 5), 2.6, body.lightened(0.3))
	# Mouth: barking jaws, running tongue.
	if anim == &"bark":
		var jaw := PackedVector2Array([sn + Vector2(-3, 3), sn + Vector2(snw, 3), sn + Vector2(snw - 2, 9), sn + Vector2(-2, 7)])
		draw_colored_polygon(jaw, Color("5c1f2a"))
		draw_polyline(jaw, OUTLINE, 1.5)
		_tri(sn + Vector2(1, 3), sn + Vector2(2.5, 6), sn + Vector2(4, 3), Color.WHITE)
	elif anim == &"run" or anim == &"walk" and breed == "terrier":
		var tg := sn + Vector2(1, 5 + absf(sin(_t)) * 1.5)
		_ellipse(tg, 2.5, 4, Color("ff7a8a"), true)
	# Eye.
	var eye := head + Vector2(2, -2)
	draw_circle(eye, 3.6, OUTLINE)
	draw_circle(eye, 2.6, Color.WHITE)
	draw_circle(eye + Vector2(0.8, 0.3), 1.6, OUTLINE)
	draw_circle(eye + Vector2(0.2, -0.5), 0.6, Color.WHITE)
	if breed == "basset" and not angry:
		# Heavy, sleepy eyelid.
		var lid := _arc_points(eye, 3.8, PI, TAU, 8)
		draw_colored_polygon(lid, body)
		draw_line(eye + Vector2(-3.8, 0), eye + Vector2(3.8, 0), OUTLINE, 1.5)
	if breed == "doberman":
		draw_circle(eye + Vector2(0, -5), 1.8, Color("c98a4b"))
	if angry:
		draw_line(eye + Vector2(-4, -6), eye + Vector2(3, -3.5), OUTLINE, 2.5)
	# Droopy ears hang over the side of the head.
	if breed == "basset":
		var swing := sin(_t * 1.5) * 1.5 if anim == &"walk" or anim == &"run" else 0.0
		_ellipse(head + Vector2(-5 + swing * 0.3, 5), 4.5, 10, coat["spot"], true)
	# Collar.
	var cc: Color = coat["collar"]
	var c0 := head + Vector2(-hs.x * 0.7, hs.y * 0.55)
	var c1 := head + Vector2(hs.x * 0.1, hs.y + 1.5)
	draw_line(c0, c1, OUTLINE, 6)
	draw_line(c0, c1, cc, 3.5)
	if breed == "doberman":
		for i in 3:
			var p := c0.lerp(c1, 0.2 + i * 0.3)
			_tri(p + Vector2(-1.5, 0), p + Vector2(0, -4), p + Vector2(1.5, 0), Color("dfe3ea"))
	else:
		draw_circle(c1 + Vector2(0, 2.5), 2.8, OUTLINE)
		draw_circle(c1 + Vector2(0, 2.5), 1.8, Color("ffcf3f"))


func _draw_sleep(breed: String, b: Dictionary, body: Color, spot: Color, k: float) -> void:
	var breathe := 1.0 + sin(_t * 0.3) * 0.05
	draw_set_transform(Vector2.ZERO, 0, Vector2(k, k * breathe))
	var rx: float = b["rx"] * 0.85
	_ellipse(Vector2(2, 2), rx, 11, body, true)
	_ellipse(Vector2(4, 5), rx * 0.6, 4, body.lightened(0.2), false)
	# Tail tucked along the back.
	var pts := _arc_points(Vector2(2, 2), rx - 1, -PI * 0.15, PI * 0.25, 6)
	draw_polyline(pts, OUTLINE, 6)
	draw_polyline(pts, body.darkened(0.1), 3)
	if coat.get("spots", false):
		_ellipse(Vector2(6, -3), 5, 3.5, spot, false)
	var head := Vector2(-rx + 2, 0)
	_ellipse(head, 9, 8, body, true)
	_ellipse(head + Vector2(-6, 3), 5, 3.5, body.lightened(0.18), true)
	draw_circle(head + Vector2(-10, 2), 2, OUTLINE)
	draw_arc(head + Vector2(-1, -1), 2.5, 0.2, PI - 0.2, 6, OUTLINE, 1.8)
	if breed == "basset":
		_ellipse(head + Vector2(3, 4), 4, 8, spot, true)
	elif breed == "doberman":
		_tri(head + Vector2(1, -6), head + Vector2(4, -15), head + Vector2(6, -5), body)
	else:
		_tri(head + Vector2(0, -6), head + Vector2(3, -13), head + Vector2(6, -5), spot)
	draw_set_transform(Vector2.ZERO)


func _tri(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var pts := PackedVector2Array([a, b, c])
	draw_colored_polygon(pts, color)
	pts.append(a)
	draw_polyline(pts, OUTLINE, 2)


func _arc_points(c: Vector2, r: float, from: float, to: float, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var ang := lerpf(from, to, float(i) / n)
		pts.append(c + Vector2(cos(ang), sin(ang)) * r)
	return pts


func _ellipse(c: Vector2, rx: float, ry: float, color: Color, outline: bool) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
	if outline:
		pts.append(pts[0])
		draw_polyline(pts, OUTLINE, 2.5)
