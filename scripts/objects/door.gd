class_name Door
extends StaticBody2D
## Interior door that opens automatically when any character approaches and
## closes again after a short delay once nobody is near.
## It is NOT solid (characters never get stuck): when closed it only blocks
## vision and muffles sound (VISION_BLOCK layer), which is what matters for
## stealth. Navigation ignores it, so owners and dogs always path through.

signal opened(by_player: bool)

const CLOSE_DELAY := 1.0
const THICKNESS := 12.0
const OUTLINE := Color(0.08, 0.07, 0.1)

var size := Vector2.ONE
var horizontal := true
var is_open := false
var open_amount := 0.0
var _empty_time := 0.0
var _sensor: Area2D
var _shape: CollisionShape2D


func setup(rect: Rect2) -> void:
	position = rect.get_center()
	size = rect.size
	horizontal = size.x >= size.y
	collision_layer = Layers.VISION_BLOCK
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var panel := RectangleShape2D.new()
	panel.size = Vector2(size.x, THICKNESS) if horizontal else Vector2(THICKNESS, size.y)
	_shape.shape = panel
	add_child(_shape)
	_sensor = Area2D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = Layers.PLAYER | Layers.NPCS
	var cs := CollisionShape2D.new()
	var zone := RectangleShape2D.new()
	zone.size = Vector2(size.x + 10, 150) if horizontal else Vector2(150, size.y + 10)
	cs.shape = zone
	_sensor.add_child(cs)
	add_child(_sensor)
	_sensor.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not is_open:
		_set_open(true)
		opened.emit(body is Player)
	_empty_time = 0.0


func _physics_process(delta: float) -> void:
	if is_open:
		if _sensor.has_overlapping_bodies():
			_empty_time = 0.0
		else:
			_empty_time += delta
			if _empty_time >= CLOSE_DELAY:
				_set_open(false)
	var target := 1.0 if is_open else 0.0
	if not is_equal_approx(open_amount, target):
		open_amount = move_toward(open_amount, target, delta * 5.0)
		queue_redraw()


func _set_open(value: bool) -> void:
	is_open = value
	_empty_time = 0.0
	_shape.set_deferred("disabled", value)


func _draw() -> void:
	var length := (size.x if horizontal else size.y) - 6.0
	var hinge := Vector2(-size.x / 2 + 3, 0) if horizontal else Vector2(0, -size.y / 2 + 3)
	var dir := Vector2.RIGHT.rotated(open_amount * PI / 2) if horizontal else Vector2.DOWN.rotated(-open_amount * PI / 2)
	var normal := dir.orthogonal() * (THICKNESS / 2.0)
	var end := hinge + dir * length
	var pts := PackedVector2Array([hinge + normal, end + normal, end - normal, hinge - normal])
	draw_colored_polygon(pts, Color("b0763c"))
	pts.append(pts[0])
	draw_polyline(pts, OUTLINE, 3.0)
	draw_circle(hinge + dir * (length - 12), 3.0, Color("f2d16b"))
