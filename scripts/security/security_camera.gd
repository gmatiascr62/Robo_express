class_name SecurityCamera
extends Node2D
## Fixed or sweeping security camera with a visible vision cone.
## Detection takes ~2 s of continuous sight (green -> yellow -> red); leaving
## the cone makes it drop gradually. Full detection requests the alarm.
## Never sees through walls, closed doors or tall furniture.

signal alarm_requested(at: Vector2)

const DETECT_TIME := 2.0
const DECAY_PER_SEC := 0.35
const RED_HOLD := 4.0
const CHECK_INTERVAL := 0.1
const CONE_RAYS := 12
const OUTLINE := Color(0.08, 0.07, 0.1)

var base_angle := 0.0
var sweep := 0.0          # total sweep in radians (0 = fixed)
var sweep_speed := 0.6    # radians per second
var reach := 320.0
var fov := deg_to_rad(60)
var angle := 0.0
var detection := 0.0
var enabled := true
var player: Player
var cone_points := PackedVector2Array()
var sees_player := false

var _t := 0.0
var _phase := 0.0
var _red_time := 0.0
var _check := 0.0


func setup(data: Dictionary) -> void:
	position = HouseBuilder.tile_to_world(data["at"])
	base_angle = deg_to_rad(float(data.get("facing", 90)))
	sweep = deg_to_rad(float(data.get("sweep", 0)))
	sweep_speed = deg_to_rad(float(data.get("speed", 35)))
	reach = float(data.get("range", 320))
	fov = deg_to_rad(float(data.get("fov", 60)))
	angle = base_angle
	z_index = 5


func set_enabled(value: bool) -> void:
	enabled = value
	if not value:
		detection = 0.0
		_red_time = 0.0
		sees_player = false
		cone_points = PackedVector2Array()
	queue_redraw()


func is_red() -> bool:
	return _red_time > 0.0


func _physics_process(delta: float) -> void:
	_t += delta
	if not enabled:
		return
	if sweep > 0.0:
		# Ping-pong sweep; slows down while it is detecting someone.
		_phase += delta * (0.35 if detection > 0.0 else 1.0)
		angle = base_angle + sin(_phase * sweep_speed / (sweep / 2.0)) * sweep / 2.0
	if _red_time > 0.0:
		_red_time -= delta
		if _red_time <= 0.0:
			detection = 0.0
	_check -= delta
	if _check <= 0.0:
		_check = CHECK_INTERVAL
		_update(CHECK_INTERVAL)
	queue_redraw()


func _update(dt: float) -> void:
	_update_cone()
	sees_player = _can_see_player()
	if _red_time > 0.0:
		return
	if sees_player:
		detection = minf(1.0, detection + dt / DETECT_TIME)
		if detection >= 1.0:
			_red_time = RED_HOLD
			Sfx.play("camera")
			alarm_requested.emit(player.global_position)
	else:
		detection = maxf(0.0, detection - DECAY_PER_SEC * dt)


func _can_see_player() -> bool:
	if player == null or player.is_hidden or not player.controls_enabled:
		return false
	var to_p := player.global_position - global_position
	if to_p.length() > reach or absf(Vector2.from_angle(angle).angle_to(to_p)) > fov / 2.0:
		return false
	var q := PhysicsRayQueryParameters2D.create(global_position, player.global_position, Layers.VISION_BLOCK)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _update_cone() -> void:
	var space := get_world_2d().direct_space_state
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in CONE_RAYS + 1:
		var a := angle - fov / 2.0 + fov * i / CONE_RAYS
		var end := global_position + Vector2.from_angle(a) * reach
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(global_position, end, Layers.VISION_BLOCK))
		pts.append((hit["position"] if not hit.is_empty() else end) - global_position)
	cone_points = pts


func state_color() -> Color:
	if _red_time > 0.0:
		return Color("e84a3c")
	if detection > 0.0:
		return Color("ffcf3f")
	return Color("3fae5a")


func _draw() -> void:
	var col := state_color()
	if enabled and cone_points.size() >= 3:
		var fill := col
		fill.a = 0.18 + 0.12 * detection
		draw_colored_polygon(cone_points, fill)
	# Camera body (rotates with the cone).
	draw_set_transform(Vector2.ZERO, angle)
	draw_rect(Rect2(-12, -9, 22, 18), Color("d9dde3"))
	draw_rect(Rect2(-12, -9, 22, 18), OUTLINE, false, 3)
	draw_rect(Rect2(10, -6, 8, 12), Color("4a4a5c"))
	draw_rect(Rect2(10, -6, 8, 12), OUTLINE, false, 2)
	draw_set_transform(Vector2.ZERO)
	var led := col if enabled else Color(0.3, 0.3, 0.3)
	if enabled and fmod(_t, 1.0) < 0.5:
		led = led.lightened(0.4)
	draw_circle(Vector2(0, -14), 4, OUTLINE)
	draw_circle(Vector2(0, -14), 3, led)
