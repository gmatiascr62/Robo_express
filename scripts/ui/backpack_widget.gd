class_name BackpackWidget
extends TouchButton
## HUD backpack: a cartoon bag that fills up as you steal (flat and saggy when
## empty, round when half full, bulging with loot poking out when full), a
## capacity bar underneath (green, yellow when almost full, red when full)
## and a bounce whenever loot lands in it. Tap to open the inventory.

const OUTLINE := Color(0.08, 0.07, 0.1)
const BAG := Color("c98b4f")
const BAR_H := 22.0

var used := 0
var capacity := 10
## Colors of the stolen items, newest last (the top ones poke out of the bag).
var item_colors: Array[Color] = []
var _fill := 0.0  # displayed fill, eases toward used / capacity
var _bounce := 0.0
var _t := 0.0


func _ready() -> void:
	super._ready()
	set_process(true)


func set_contents(p_used: int, p_capacity: int, colors: Array[Color]) -> void:
	used = p_used
	capacity = maxi(1, p_capacity)
	item_colors = colors
	queue_redraw()


func target_fill() -> float:
	return clampf(float(used) / capacity, 0.0, 1.0)


## 0 = empty, 1 = some loot, 2 = more than half, 3 = full.
func state() -> int:
	if used <= 0:
		return 0
	if used >= capacity:
		return 3
	return 2 if target_fill() > 0.5 else 1


func bar_color() -> Color:
	var f := target_fill()
	if f >= 1.0:
		return Color("e84a3c")
	if f >= 0.7:
		return Color("ffcf3f")
	return Color("67d17f")


## Called when loot lands in the bag.
func bump() -> void:
	_bounce = 1.0


func _hit(pos: Vector2) -> bool:
	return get_global_rect().grow(8).has_point(pos)


func _process(delta: float) -> void:
	_t += delta
	_fill = move_toward(_fill, target_fill(), delta * 2.5)
	_bounce = maxf(0.0, _bounce - delta * 2.2)
	queue_redraw()


func _draw() -> void:
	var bag_area := Vector2(size.x, size.y - BAR_H - 6)
	var c := Vector2(size.x / 2.0, bag_area.y * 0.56)
	var f := _fill
	# Bounce: squash then stretch, damped.
	var b := sin(_bounce * PI * 3.0) * _bounce
	var full_wobble := sin(_t * 9.0) * 0.03 if state() == 3 else 0.0
	var sx := 1.0 + 0.12 * b + full_wobble
	var sy := 1.0 - 0.12 * b - full_wobble
	if held:
		sx *= 0.94
		sy *= 0.94
	var s := minf(bag_area.x / 110.0, bag_area.y / 104.0)
	draw_set_transform(c + Vector2(0, -6 * b), 0, Vector2(sx, sy) * s)
	_draw_bag(f)
	draw_set_transform(Vector2.ZERO)
	_draw_bar(Rect2(Vector2(6, size.y - BAR_H), Vector2(size.x - 12, BAR_H)))


func _draw_bag(f: float) -> void:
	# Body width/height grow with the fill; an empty bag sags.
	var w := 30.0 + 13.0 * f
	var h := 34.0 + 6.0 * f
	var sag := (1.0 - minf(1.0, f * 3.0)) * 7.0
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		var x := cos(a) * w
		var y := sin(a) * h
		if y > 0.0:
			y -= sag * absf(x) / w * 0.8  # flat bottom corners when empty
			x *= 1.0 + 0.08 * f
		pts.append(Vector2(x, y + 8))
	# Straps behind.
	for sgn: float in [-1.0, 1.0]:
		draw_line(Vector2(sgn * w * 0.55, -h + 10), Vector2(sgn * (w + 4), 4), OUTLINE, 8)
		draw_line(Vector2(sgn * w * 0.55, -h + 10), Vector2(sgn * (w + 4), 4), BAG.darkened(0.35), 4)
	# Loot poking out of the top.
	var shown := item_colors.slice(maxi(0, item_colors.size() - 3))
	var poke := 6.0 + 16.0 * f
	for i in shown.size():
		var px := (i - (shown.size() - 1) / 2.0) * 16.0
		var p := Vector2(px, -h + 12 - poke + (i % 2) * 5)
		draw_circle(p, 10, OUTLINE)
		draw_circle(p, 8, shown[i])
		draw_circle(p + Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.6))
	# Body.
	var shadow := pts.duplicate()
	for i in shadow.size():
		shadow[i] += Vector2(3, 5)
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.3))
	draw_colored_polygon(pts, BAG)
	# Shading: darker lower band and a highlight.
	var low := PackedVector2Array()
	for p in pts:
		if p.y > 18:
			low.append(p)
	if low.size() > 2:
		draw_colored_polygon(low, BAG.darkened(0.15))
	draw_circle(Vector2(-w * 0.45, -h * 0.35 + 8), 6, BAG.lightened(0.3))
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, OUTLINE, 4)
	# Empty bag wrinkles.
	if f < 0.2:
		for i in 3:
			var x := -12.0 + i * 12.0
			draw_line(Vector2(x, 22), Vector2(x + 3, 34), BAG.darkened(0.35), 2)
	# Flap: closed when empty, lifted by the loot when full.
	var lift := 10.0 * maxf(0.0, f - 0.5) * 2.0
	var flap := PackedVector2Array([
		Vector2(-w * 0.8, -h + 14), Vector2(w * 0.8, -h + 14 - lift * 0.4),
		Vector2(w * 0.7, -h * 0.1 - lift), Vector2(-w * 0.7, -h * 0.1)])
	draw_colored_polygon(flap, BAG.darkened(0.2))
	flap.append(flap[0])
	draw_polyline(flap, OUTLINE, 3)
	# Buckle and front pocket.
	var buckle := Vector2(0, -h * 0.1 - lift * 0.5)
	draw_rect(Rect2(buckle + Vector2(-6, -4), Vector2(12, 10)), OUTLINE)
	draw_rect(Rect2(buckle + Vector2(-4, -2), Vector2(8, 6)), Color("f2d16b"))
	var pocket := Rect2(Vector2(-w * 0.5, 14), Vector2(w, h * 0.45))
	draw_rect(pocket, BAG.darkened(0.08))
	draw_rect(pocket, OUTLINE, false, 2.5)
	# Full: a sweat drop of effort and stitches about to pop.
	if state() == 3:
		var d := Vector2(w + 8, -h + 4 + fmod(_t * 18.0, 10.0))
		draw_circle(d, 4, Color("8fd3f4"))
		draw_colored_polygon(PackedVector2Array([d + Vector2(-3, -1), d + Vector2(0, -9), d + Vector2(3, -1)]), Color("8fd3f4"))


func _draw_bar(r: Rect2) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.07, 0.1, 0.85)
	bg.set_corner_radius_all(int(r.size.y / 2))
	draw_style_box(bg, r)
	var inner := r.grow(-4)
	var fw := inner.size.x * clampf(_fill, 0.0, 1.0)
	if fw > 2.0:
		var fill := StyleBoxFlat.new()
		fill.bg_color = bar_color()
		fill.set_corner_radius_all(int(inner.size.y / 2))
		draw_style_box(fill, Rect2(inner.position, Vector2(maxf(fw, inner.size.y), inner.size.y)))
		draw_rect(Rect2(inner.position + Vector2(4, 2), Vector2(maxf(0.0, fw - 8), 3)), Color(1, 1, 1, 0.35))
	var text := "%d/%d" % [used, capacity]
	var font := ThemeDB.fallback_font
	var fs := 17
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var tp := r.get_center() + Vector2(-tw / 2.0, fs * 0.36)
	draw_string_outline(font, tp, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, OUTLINE)
	draw_string(font, tp, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
