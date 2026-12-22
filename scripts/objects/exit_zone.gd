class_name ExitZone
extends Area2D
## Front door area. While the player is inside, the HUD offers ESCAPAR.

var _t := 0.0
var _size := Vector2.ONE


func setup(rect: Rect2) -> void:
	# Extend a bit into the house so the button appears just before the mat.
	var r := rect.grow_individual(0, 40, 0, 0)
	position = r.get_center()
	_size = r.size
	collision_layer = Layers.INTERACT
	collision_mask = Layers.PLAYER
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	add_child(cs)
	body_entered.connect(func(b: Node) -> void:
		if b is Player: b.in_exit_zone = true)
	body_exited.connect(func(b: Node) -> void:
		if b is Player: b.in_exit_zone = false)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	# Front door, drawn on the wall below the mat, plus a pulsing arrow.
	var door := Rect2(Vector2(-_size.x / 2 + 6, _size.y / 2 - 4), Vector2(_size.x - 12, 54))
	draw_rect(door, Color("b0623a"))
	draw_rect(door, Color(0.08, 0.07, 0.1), false, 4)
	draw_circle(door.position + Vector2(door.size.x - 14, 28), 4, Color("f2d16b"))
	var a := 0.5 + 0.5 * sin(_t * 5.0)
	var y := 6.0 + sin(_t * 5.0) * 4.0
	var pts := PackedVector2Array([Vector2(-14, y), Vector2(14, y), Vector2(0, y + 16)])
	draw_colored_polygon(pts, Color(0.4, 1, 0.5, a))
