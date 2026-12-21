class_name Stealable
extends Area2D
## A pickup that the player steals automatically by staying in range.
## The Player drives the progress; this node only reports and displays it.

var item_id := ""
var item: Dictionary = {}
var is_main := false
var progress := 0.0
var blocked := false  # backpack full
var collected := false
var _t := 0.0


func setup(p_item_id: String, data: Dictionary, p_is_main: bool, steal_range: float) -> void:
	item_id = p_item_id
	item = data
	is_main = p_is_main
	collision_layer = Layers.INTERACT
	collision_mask = Layers.PLAYER
	var shape := CircleShape2D.new()
	shape.radius = steal_range
	($Range as CollisionShape2D).shape = shape


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func slots() -> int:
	return int(item.get("slots", 1))


func steal_time() -> float:
	return float(item.get("steal_time", 1.0))


func make_entry() -> Dictionary:
	return Inventory.make_entry(item_id, item, is_main)


func set_progress(value: float, is_blocked: bool = false) -> void:
	progress = value
	blocked = is_blocked


func collect() -> void:
	collected = true
	set_deferred("monitoring", false)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "scale", Vector2(1.6, 1.6), 0.2)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.chain().tween_callback(queue_free)


func _on_body_entered(body: Node) -> void:
	if body is Player and not collected:
		body.register_stealable(self)


func _on_body_exited(body: Node) -> void:
	if body is Player:
		body.unregister_stealable(self)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Loot must read at a glance as "this can be stolen", unlike the furniture:
## a pulsing glow ring on the floor, a white sticker outline and sparkles.
## Gold for the main objective, cyan for regular loot.
const GLOW_MAIN := Color("ffcf3f")
const GLOW_LOOT := Color("5fe0ff")


func glow_color() -> Color:
	return GLOW_MAIN if is_main else GLOW_LOOT


func _draw() -> void:
	var bob := sin(_t * 3.0) * 2.0
	var glow := glow_color()
	var pulse := 0.5 + 0.5 * sin(_t * (4.0 if is_main else 3.0))
	# Floor: soft glow pool and a pulsing ring.
	draw_set_transform(Vector2(0, 26), 0, Vector2(1, 0.42))
	for i in 4:
		draw_circle(Vector2.ZERO, 34.0 - i * 6.0, Color(glow, 0.07 + 0.03 * i))
	draw_arc(Vector2.ZERO, 26.0 + 6.0 * pulse, 0, TAU, 40, Color(glow, 0.85 - 0.5 * pulse), 4.0)
	draw_circle(Vector2.ZERO, 14, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO)
	# Halo behind the icon.
	var halo := 26.0 if is_main else 22.0
	draw_circle(Vector2(0, bob), halo + 4.0 * pulse, Color(glow, 0.2 + 0.15 * pulse))
	# Sticker: dark rim, colored ring, white face, then the icon on top.
	draw_circle(Vector2(0, bob), halo - 1.0, Color(0.08, 0.07, 0.1))
	draw_circle(Vector2(0, bob), halo - 3.5, glow)
	draw_circle(Vector2(0, bob), halo - 7.0, Color(1, 1, 1, 0.95))
	ItemIcon.draw(self, item.get("icon", "box"), Color(item.get("color", "#ffffff")), Vector2(0, bob), 0.8 if is_main else 0.72)
	# Sparkles orbiting.
	for i in 3:
		var a := _t * 1.4 + i * TAU / 3.0
		var tw := 0.5 + 0.5 * sin(_t * 5.0 + i * 2.1)
		_draw_sparkle(Vector2(cos(a) * (halo + 6.0), sin(a) * (halo + 2.0) - 4.0 + bob), 3.0 + 4.0 * tw, tw)
	if is_main:
		_draw_star(Vector2(halo - 4.0, -halo + 2.0 + bob), 8)
	if progress > 0.0:
		var c := Vector2(0, -40)
		draw_circle(c, 15, Color(0.08, 0.07, 0.1, 0.8))
		draw_arc(c, 11, -PI / 2, -PI / 2 + TAU * clampf(progress, 0, 1), 32, Color("ffcf3f"), 5)
	if blocked:
		draw_circle(Vector2(0, -40), 13, Color("e84a3c"))
		draw_line(Vector2(-6, -46), Vector2(6, -34), Color.WHITE, 3)
		draw_line(Vector2(6, -46), Vector2(-6, -34), Color.WHITE, 3)


func _draw_sparkle(c: Vector2, r: float, alpha: float) -> void:
	var col := Color(1, 1, 1, 0.35 + 0.65 * alpha)
	var pts := PackedVector2Array([
		c + Vector2(0, -r), c + Vector2(r * 0.25, -r * 0.25), c + Vector2(r, 0), c + Vector2(r * 0.25, r * 0.25),
		c + Vector2(0, r), c + Vector2(-r * 0.25, r * 0.25), c + Vector2(-r, 0), c + Vector2(-r * 0.25, -r * 0.25)])
	draw_colored_polygon(pts, col)


func _draw_star(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var a := -PI / 2 + i * PI / 5
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, Color("ffcf3f"))
	pts.append(pts[0])
	draw_polyline(pts, Color(0.08, 0.07, 0.1), 2)
