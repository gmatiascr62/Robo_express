class_name HidingSpot
extends Area2D
## Makes a piece of furniture usable as a hiding place (wardrobe, bed...).
## Child of the Furniture node, so (0,0) is the furniture center.

var furniture_size := Vector2.ONE
var occupied := false
var inspected := 0.0  # seconds left of the "being searched" shake
var player_near := false
var _t := 0.0


func setup(size: Vector2) -> void:
	furniture_size = size
	collision_layer = Layers.INTERACT
	collision_mask = Layers.PLAYER
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size + Vector2(88, 88)
	cs.shape = r
	add_child(cs)
	body_entered.connect(func(b: Node) -> void:
		if b is Player:
			player_near = true
			b.register_hiding_spot(self))
	body_exited.connect(func(b: Node) -> void:
		if b is Player:
			player_near = false
			b.unregister_hiding_spot(self))


## Where searchers stand to check this spot: the closest point just outside it.
func access_point(from: Vector2) -> Vector2:
	var half := furniture_size / 2.0 + Vector2(36, 36)
	var local := (from - global_position)
	local = Vector2(clampf(local.x, -half.x, half.x), clampf(local.y, -half.y, half.y))
	if absf(local.x) < half.x and absf(local.y) < half.y:
		# Inside: push to the nearest edge.
		if half.x - absf(local.x) < half.y - absf(local.y):
			local.x = signf(local.x if local.x != 0 else 1.0) * half.x
		else:
			local.y = signf(local.y if local.y != 0 else 1.0) * half.y
	return global_position + local


func _process(delta: float) -> void:
	_t += delta
	inspected = maxf(0.0, inspected - delta)
	if occupied or player_near or inspected > 0.0:
		queue_redraw()


func _draw() -> void:
	var shake := Vector2(sin(_t * 60.0) * 3.0, 0) if inspected > 0.0 else Vector2.ZERO
	if inspected > 0.0:
		draw_rect(Rect2(-furniture_size / 2 + Vector2(4, 4) + shake, furniture_size - Vector2(8, 8)), Color(1, 1, 1, 0.15))
	if occupied:
		# Peeking eyes that blink every few seconds.
		if fmod(_t, 3.0) > 0.15:
			for x: float in [-7.0, 7.0]:
				draw_circle(Vector2(x, 0) + shake, 5, Color.WHITE)
				draw_circle(Vector2(x + 1.5, 0.5) + shake, 2.2, Color(0.08, 0.07, 0.1))
	elif player_near:
		var r := Rect2(-furniture_size / 2 - Vector2(2, 2), furniture_size + Vector2(4, 4))
		draw_rect(r, Color(1, 1, 1, 0.35 + 0.25 * sin(_t * 5.0)), false, 3.0)
