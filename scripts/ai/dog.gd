class_name Dog
extends CharacterBody2D
## House dog with its own vision, hearing and navigation. Three kinds:
## - sleeper (dormilón): sleeps; loud noises wake it up and it barks.
## - barker (ladrador): patrols; when it spots the thief it barks to alert owners.
## - chaser (perseguidor): chases the thief, pins him briefly and alerts owners.
## Dogs never detect the player through walls (raycast) unless they hear him.

signal barked(who: Dog, at: Vector2, spot: HidingSpot)

enum State { SLEEP, PATROL, ALERT, BARK, CHASE, COOLDOWN, RETURN }

const PERCEPTION_INTERVAL := 0.1
const CONE_RAYS := 10
const FAR_SKIP := 800.0
const BARK_INTERVAL := 0.7

var profile: Dictionary = {}
var kind := "barker"
var routine: Array[Dictionary] = []
var player: Player
var rng := RandomNumberGenerator.new()

var state: int = State.PATROL
var state_time := 0.0
var suspicion := 0.0
var sees_player := false
var facing := Vector2.DOWN
var cone_points := PackedVector2Array()
var vision_scale := 1.0
var bark_flash := 0.0  # seconds the "¡GUAU!" bubble stays visible

var _step_index := 0
var _step_arrived := true
var _step_timer := 0.0
var _perception_timer := 0.0
var _bark_timer := 0.0
var _lost_time := 0.0
var _last_known := Vector2.ZERO
var _alert_point := Vector2.ZERO
var _bark_spot: HidingSpot = null
var _last_nav_target := Vector2.INF
var _stuck_time := 0.0

@onready var nav: NavigationAgent2D = $Nav
@onready var visual: DogVisual = $Visual


func setup(p_profile: Dictionary, routine_data: Array, seed_value: int) -> void:
	profile = p_profile
	kind = profile.get("kind", "barker")
	rng.seed = seed_value
	routine.clear()
	for s: Dictionary in routine_data:
		var dur: Array = s.get("duration", [3, 5])
		routine.append({
			"at": HouseBuilder.tile_to_world(s["at"]),
			"facing": HouseOwner.FACINGS.get(s.get("facing", "down"), Vector2.DOWN),
			"range": dur,
			"duration": rng.randf_range(float(dur[0]), float(dur[-1])),
		})
	if not routine.is_empty():
		position = routine[0]["at"]
		facing = routine[0]["facing"]
	state = State.SLEEP if kind == "sleeper" else State.PATROL


func _ready() -> void:
	collision_layer = Layers.NPCS
	collision_mask = Layers.WALLS | Layers.FURNITURE
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	visual.set_coat(profile.get("look", {}))
	nav.path_desired_distance = 10.0
	nav.target_desired_distance = 12.0
	_perception_timer = rng.randf() * PERCEPTION_INTERVAL


func p(key: String, fallback: float) -> float:
	return float(profile.get(key, fallback))


func is_asleep() -> bool:
	return state == State.SLEEP


func is_threat() -> bool:
	return state in [State.BARK, State.CHASE]


func _physics_process(delta: float) -> void:
	state_time += delta
	bark_flash = maxf(0.0, bark_flash - delta)
	_perception_timer -= delta
	if _perception_timer <= 0.0:
		_perception_timer += PERCEPTION_INTERVAL
		_perceive(PERCEPTION_INTERVAL)
	match state:
		State.SLEEP: velocity = Vector2.ZERO
		State.PATROL: _process_patrol(delta)
		State.ALERT: _process_alert(delta)
		State.BARK: _process_bark(delta)
		State.CHASE: _process_chase()
		State.COOLDOWN: _process_cooldown(delta)
		State.RETURN: _process_return()
	_update_visual()


# --- Perception ---------------------------------------------------------------

func _perceive(dt: float) -> void:
	if player == null:
		return
	var to_p := player.global_position - global_position
	var dist := to_p.length()
	if dist > FAR_SKIP:
		sees_player = false
		cone_points = PackedVector2Array()
		return
	_update_cone()
	sees_player = _can_see(to_p, dist)
	if sees_player:
		var proximity := lerpf(1.6, 0.6, clampf(dist / vision_range(), 0.0, 1.0))
		suspicion = minf(1.0, suspicion + p("detection_rate", 1.4) * dt * proximity)
		_last_known = player.global_position
		_lost_time = 0.0
	else:
		_lost_time += dt
		if state != State.CHASE:
			suspicion = maxf(0.0, suspicion - 0.3 * dt)
	if not sees_player and player.controls_enabled and player.noise_radius > 0.0:
		on_noise(player.global_position, player.noise_radius)
	if sees_player and suspicion >= 1.0 and state in [State.PATROL, State.ALERT, State.RETURN]:
		if kind == "chaser":
			_set_state(State.CHASE)
			_bark(player.global_position)
		else:
			_bark_spot = null
			_set_state(State.BARK)


func vision_range() -> float:
	return p("vision_range", 250) * vision_scale


func _can_see(to_p: Vector2, dist: float) -> bool:
	if state == State.SLEEP or player.is_hidden or not player.controls_enabled or dist > vision_range():
		return false
	if dist > 50.0 and absf(facing.angle_to(to_p)) > deg_to_rad(p("vision_angle", 120)) / 2.0:
		return false
	return _los(player.global_position)


func _los(target: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, target, Layers.VISION_BLOCK)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func on_noise(at: Vector2, radius: float) -> void:
	var mult := p("sleep_hearing", 0.6) if state == State.SLEEP else p("hearing", 1.0)
	if not _los(at):
		radius *= 0.6
	if global_position.distance_to(at) > radius * mult:
		return
	match state:
		State.SLEEP:
			# Woken up by a loud noise: bark at it.
			_alert_point = at
			_bark_spot = null
			_set_state(State.BARK)
		State.PATROL, State.RETURN:
			_alert_point = at
			suspicion = maxf(suspicion, 0.35)
			_set_state(State.ALERT)
		State.ALERT:
			_alert_point = at


## The dog saw the thief jump into a hiding spot: sniff it and bark there.
func sniff_spot(spot: HidingSpot) -> void:
	if state == State.SLEEP:
		return
	_bark_spot = spot
	_alert_point = spot.global_position
	_set_state(State.BARK)


func _update_cone() -> void:
	if state == State.SLEEP:
		cone_points = PackedVector2Array()
		return
	var space := get_world_2d().direct_space_state
	var half := deg_to_rad(p("vision_angle", 120)) / 2.0
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in CONE_RAYS + 1:
		var ang := facing.angle() - half + 2.0 * half * i / CONE_RAYS
		var end := global_position + Vector2.from_angle(ang) * vision_range()
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(global_position, end, Layers.VISION_BLOCK))
		pts.append((hit["position"] if not hit.is_empty() else end) - global_position)
	cone_points = pts


# --- States -----------------------------------------------------------------------

func _set_state(s: int) -> void:
	state = s
	state_time = 0.0
	_bark_timer = 0.0
	_last_nav_target = Vector2.INF
	_stuck_time = 0.0


## Each breed barks differently: terrier yaps, doberman booms, basset woofs.
func bark_sound() -> String:
	match kind:
		"chaser": return "bark_big"
		"sleeper": return "bark_low"
	return "bark"


func _bark(at: Vector2) -> void:
	bark_flash = 0.5
	Sfx.play(bark_sound())
	barked.emit(self, at, _bark_spot)


func _process_patrol(delta: float) -> void:
	if routine.is_empty():
		velocity = Vector2.ZERO
		return
	var step: Dictionary = routine[_step_index]
	if not _step_arrived:
		if _move_to(step["at"], p("walk_speed", 100)):
			_step_arrived = true
			_step_timer = 0.0
		return
	velocity = Vector2.ZERO
	facing = step["facing"]
	_step_timer += delta
	if _step_timer >= float(step["duration"]):
		_step_index = (_step_index + 1) % routine.size()
		var dur: Array = routine[_step_index]["range"]
		routine[_step_index]["duration"] = rng.randf_range(float(dur[0]), float(dur[-1]))
		_step_arrived = false


func _process_alert(delta: float) -> void:
	# Walk towards what it heard, sniff around, then go back.
	if global_position.distance_to(_alert_point) > 40.0 and state_time < 4.0:
		_move_to(_alert_point, p("walk_speed", 100))
	else:
		velocity = Vector2.ZERO
		if fmod(state_time, 0.9) < delta:
			facing = facing.rotated(PI / 2.0 * (1 if rng.randf() < 0.5 else -1))
	if state_time > 6.0:
		_set_state(State.RETURN)


func _process_bark(_delta: float) -> void:
	var target := _alert_point
	if sees_player:
		target = player.global_position
	elif _bark_spot != null and is_instance_valid(_bark_spot):
		target = _bark_spot.global_position
		var access := _bark_spot.access_point(global_position)
		if global_position.distance_to(access) > 16.0:
			_move_to(access, p("walk_speed", 100) * 1.4)
	if velocity.length() < 1.0 or sees_player:
		velocity = Vector2.ZERO
	var dir := target - global_position
	if dir.length() > 4.0:
		facing = dir.normalized()
	_bark_timer -= get_physics_process_delta_time()
	if _bark_timer <= 0.0:
		_bark_timer = BARK_INTERVAL
		_bark(target)
	var give_up := 2.5 if _bark_spot == null else 5.0
	if not sees_player and state_time > give_up and _lost_time > 1.5:
		_bark_spot = null
		suspicion = 0.5
		_set_state(State.ALERT)


func _process_chase() -> void:
	var target := player.global_position if sees_player else _last_known
	var reached := _move_to(target, p("chase_speed", 240))
	if sees_player and not player.is_hidden and player.pinned_time <= 0.0 \
			and global_position.distance_to(player.global_position) <= p("catch_distance", 34):
		velocity = Vector2.ZERO
		player.pin(p("pin_time", 1.6))
		_bark(player.global_position)
		_set_state(State.COOLDOWN)
		return
	if not sees_player and (reached or _lost_time > 3.0):
		suspicion = 0.5
		_alert_point = _last_known
		_set_state(State.ALERT)


func _process_cooldown(delta: float) -> void:
	velocity = Vector2.ZERO
	_bark_timer -= delta
	if _bark_timer <= 0.0 and state_time < 1.5:
		_bark_timer = BARK_INTERVAL
		_bark(player.global_position)
	if state_time > p("cooldown", 3.5):
		suspicion = 0.4
		_set_state(State.RETURN)


func _process_return() -> void:
	if routine.is_empty():
		_set_state(State.PATROL)
		return
	var target: Vector2 = routine[0]["at"] if kind == "sleeper" else routine[_step_index]["at"]
	if _move_to(target, p("walk_speed", 100)):
		_step_arrived = true
		_step_timer = 0.0
		if kind == "sleeper":
			facing = routine[0]["facing"]
			suspicion = 0.0
			_set_state(State.SLEEP)
		else:
			_set_state(State.PATROL)


func _move_to(target: Vector2, speed: float) -> bool:
	if target.distance_to(_last_nav_target) > 4.0:
		nav.target_position = target
		_last_nav_target = target
		_stuck_time = 0.0
	if nav.is_navigation_finished():
		velocity = Vector2.ZERO
		return true
	var dir := global_position.direction_to(nav.get_next_path_position())
	velocity = dir * speed
	move_and_slide()
	if dir != Vector2.ZERO:
		facing = dir
	if get_real_velocity().length() < speed * 0.1:
		_stuck_time += get_physics_process_delta_time()
		if _stuck_time > 1.5:
			velocity = Vector2.ZERO
			return true
	else:
		_stuck_time = 0.0
	return false


func _update_visual() -> void:
	visual.facing_left = facing.x < -0.2
	visual.facing_up = facing.y < -0.7
	if state == State.SLEEP:
		visual.anim = &"sleep"
	elif bark_flash > 0.0:
		visual.anim = &"bark"
	elif state == State.COOLDOWN:
		visual.anim = &"sit"
	elif velocity.length() > 10.0:
		visual.anim = &"run" if state == State.CHASE else &"walk"
	else:
		visual.anim = &"idle"


func freeze() -> void:
	velocity = Vector2.ZERO
	set_physics_process(false)
