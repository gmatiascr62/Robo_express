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


func _draw() -> void:
	var bob := sin(_t * 3.0) * 2.0
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_circle(Vector2(0, 30), 16, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	if is_main:
		var glow := 0.35 + 0.15 * sin(_t * 4.0)
		draw_circle(Vector2(0, bob), 26, Color(1, 0.85, 0.2, glow))
	ItemIcon.draw(self, item.get("icon", "box"), Color(item.get("color", "#ffffff")), Vector2(0, bob))
	if is_main:
		_draw_star(Vector2(16, -18 + bob), 7)
	if progress > 0.0:
		var c := Vector2(0, -34)
		draw_circle(c, 15, Color(0.08, 0.07, 0.1, 0.8))
		draw_arc(c, 11, -PI / 2, -PI / 2 + TAU * clampf(progress, 0, 1), 32, Color("ffcf3f"), 5)
	if blocked:
		draw_circle(Vector2(0, -34), 13, Color("e84a3c"))
		draw_line(Vector2(-6, -40), Vector2(6, -28), Color.WHITE, 3)
		draw_line(Vector2(6, -40), Vector2(-6, -28), Color.WHITE, 3)


func _draw_star(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var a := -PI / 2 + i * PI / 5
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, Color("ffcf3f"))
	pts.append(pts[0])
	draw_polyline(pts, Color(0.08, 0.07, 0.1), 2)
