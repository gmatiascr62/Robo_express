class_name HouseOwner
extends CharacterBody2D
## Home owner AI. Finite state machine:
## ROUTINE -> SUSPICIOUS -> INVESTIGATE -> RETURN -> ROUTINE
##              \-> CHASE -> SEARCH -> RETURN
## Vision is a cone checked with raycasts (no seeing through walls).
## Detection is progressive through `suspicion` (0..1).

signal discovered_player(who: HouseOwner)
signal caught_player(who: HouseOwner)
signal state_changed(who: HouseOwner, new_state: int)

enum State { ROUTINE, SUSPICIOUS, INVESTIGATE, CHASE, SEARCH, RETURN }

const PERCEPTION_INTERVAL := 0.1
const CONE_RAYS := 14
const SUSPICIOUS_THRESHOLD := 0.25
const FAR_SKIP := 900.0
const CLOSE_SENSE := 56.0
const FACINGS := {"down": Vector2.DOWN, "up": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}

var profile: Dictionary = {}
var routine: Array[Dictionary] = []
var player: Player
var rng := RandomNumberGenerator.new()

var state: int = State.ROUTINE
var state_time := 0.0
var suspicion := 0.0
var sees_player := false
var asleep := false
var has_discovered := false
var focus_point := Vector2.ZERO
var last_known := Vector2.ZERO
var lost_sight_time := 0.0
var facing := Vector2.DOWN
var cone_points := PackedVector2Array()

var _step_index := 0
var _step_arrived := true
var _step_timer := 0.0
var _perception_timer := 0.0
var _suspicious_duration := 1.5
var _look_timer := 0.0
var _search_target := Vector2.ZERO
var _search_wait := 0.0
var _has_search_target := false
var _last_nav_target := Vector2.INF
var _stuck_time := 0.0

@onready var nav: NavigationAgent2D = $Nav
@onready var visual: CharacterVisual = $Visual


func setup(p_profile: Dictionary, routine_data: Array, seed_value: int) -> void:
	profile = p_profile
	rng.seed = seed_value
	routine.clear()
	for s: Dictionary in routine_data:
		var dur: Array = s.get("duration", [3, 3])
		routine.append({
			"action": s.get("action", "wait"),
			"at": HouseBuilder.tile_to_world(s["at"]),
			"facing": FACINGS.get(s.get("facing", "down"), Vector2.DOWN),
			"range": dur,
			"duration": rng.randf_range(float(dur[0]), float(dur[-1])),
		})
	if not routine.is_empty():
		position = routine[0]["at"]
		facing = routine[0]["facing"]
	_step_arrived = true


func _ready() -> void:
	collision_layer = Layers.NPCS
	collision_mask = Layers.WALLS | Layers.FURNITURE
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	visual.is_thief = false
	visual.set_look(profile.get("look", {}))
	nav.path_desired_distance = 10.0
	nav.target_desired_distance = 12.0
	nav.radius = HouseBuilder.NAV_AGENT_RADIUS
	# Spread perception ticks between owners.
	_perception_timer = rng.randf() * PERCEPTION_INTERVAL


func p(key: String, fallback: float) -> float:
	return float(profile.get(key, fallback))


func _physics_process(delta: float) -> void:
	state_time += delta
	_perception_timer -= delta
	if _perception_timer <= 0.0:
		_perception_timer += PERCEPTION_INTERVAL
		_perceive(PERCEPTION_INTERVAL)
	match state:
		State.ROUTINE: _process_routine(delta)
		State.SUSPICIOUS: _process_suspicious()
		State.INVESTIGATE: _process_investigate(delta)
		State.CHASE: _process_chase()
		State.SEARCH: _process_search(delta)
		State.RETURN: _process_return()
	_update_visual()


# --- Perception -------------------------------------------------------------

func _perceive(dt: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var to_p := player.global_position - global_position
	var dist := to_p.length()
	if dist > FAR_SKIP:
		sees_player = false
		cone_points = PackedVector2Array()
		suspicion = maxf(0.0, suspicion - p("suspicion_decay", 0.3) * dt)
		return
	_update_cone()
	sees_player = player.controls_enabled and _can_see(to_p, dist)
	if sees_player:
		var proximity := lerpf(1.6, 0.5, clampf(dist / p("vision_range", 300), 0.0, 1.0))
		var visibility: float = {Player.Mode.IDLE: 0.8, Player.Mode.SNEAK: 0.7,
				Player.Mode.WALK: 1.0, Player.Mode.RUN: 1.4}[player.mode]
		var alert := 1.5 if state in [State.SUSPICIOUS, State.INVESTIGATE, State.SEARCH] else 1.0
		suspicion = minf(1.0, suspicion + p("detection_rate", 1.0) * dt * proximity * visibility * alert)
		last_known = player.global_position
	elif state != State.CHASE:
		suspicion = maxf(0.0, suspicion - p("suspicion_decay", 0.3) * dt)

	# Continuous footstep noise.
	if not sees_player and player.controls_enabled and player.noise_radius > 0.0:
		on_noise(player.global_position, player.noise_radius)

	if state == State.CHASE:
		lost_sight_time = 0.0 if sees_player else lost_sight_time + dt
		return
	if sees_player:
		if suspicion >= 1.0:
			_start_chase()
		elif suspicion >= SUSPICIOUS_THRESHOLD and state in [State.ROUTINE, State.RETURN]:
			_set_suspicious(player.global_position)
		elif state == State.INVESTIGATE or state == State.SEARCH:
			focus_point = player.global_position
			if state == State.SEARCH:
				_change_state(State.INVESTIGATE)


func _can_see(to_p: Vector2, dist: float) -> bool:
	if asleep or dist > p("vision_range", 300):
		return false
	var half := PI / 2.0 if state == State.CHASE else deg_to_rad(p("vision_angle", 90)) / 2.0
	if dist > CLOSE_SENSE and absf(facing.angle_to(to_p)) > half:
		return false
	return has_line_of_sight(player.global_position)


func has_line_of_sight(target: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, target, Layers.VISION_BLOCK)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## Called for one-shot noises (and footsteps). Walls muffle sound.
func on_noise(at: Vector2, radius: float) -> void:
	var mult := p("sleep_hearing", 0.5) if asleep else p("hearing", 1.0)
	if not has_line_of_sight(at):
		radius *= 0.6
	if global_position.distance_to(at) > radius * mult:
		return
	match state:
		State.ROUTINE, State.RETURN:
			suspicion = maxf(suspicion, SUSPICIOUS_THRESHOLD + 0.05)
			_set_suspicious(at)
		State.SUSPICIOUS, State.INVESTIGATE:
			focus_point = at
		State.SEARCH:
			focus_point = at
			_change_state(State.INVESTIGATE)
		State.CHASE:
			if not sees_player:
				last_known = at


func _update_cone() -> void:
	if asleep:
		cone_points = PackedVector2Array()
		return
	var space := get_world_2d().direct_space_state
	var half := deg_to_rad(p("vision_angle", 90)) / 2.0
	var reach := p("vision_range", 300)
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in CONE_RAYS + 1:
		var ang := facing.angle() - half + (2.0 * half) * i / CONE_RAYS
		var end := global_position + Vector2.from_angle(ang) * reach
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(global_position, end, Layers.VISION_BLOCK))
		pts.append((hit["position"] if not hit.is_empty() else end) - global_position)
	cone_points = pts


# --- State machine ----------------------------------------------------------

func _change_state(s: int) -> void:
	state = s
	state_time = 0.0
	_look_timer = 0.0
	_has_search_target = false
	_last_nav_target = Vector2.INF
	_stuck_time = 0.0
	state_changed.emit(self, s)


func _set_suspicious(at: Vector2) -> void:
	var was_asleep := asleep
	asleep = false
	focus_point = at
	_suspicious_duration = p("suspicious_time", 1.5) + (1.2 if was_asleep else 0.0)
	_change_state(State.SUSPICIOUS)
	Sfx.play("suspicious")


func _start_chase() -> void:
	asleep = false
	suspicion = 1.0
	lost_sight_time = 0.0
	last_known = player.global_position
	_change_state(State.CHASE)
	Sfx.play("alert")
	if not has_discovered:
		has_discovered = true
		discovered_player.emit(self)


func _process_routine(delta: float) -> void:
	if routine.is_empty():
		velocity = Vector2.ZERO
		return
	var step: Dictionary = routine[_step_index]
	if not _step_arrived:
		asleep = false
		if _move_to(step["at"], p("walk_speed", 100)):
			_step_arrived = true
			_step_timer = 0.0
		return
	velocity = Vector2.ZERO
	facing = step["facing"]
	asleep = step["action"] == "sleep"
	_step_timer += delta
	if _step_timer >= float(step["duration"]):
		_step_index = (_step_index + 1) % routine.size()
		var next: Dictionary = routine[_step_index]
		var dur: Array = next["range"]
		next["duration"] = rng.randf_range(float(dur[0]), float(dur[-1]))
		_step_arrived = false
		asleep = false


func _process_suspicious() -> void:
	velocity = Vector2.ZERO
	var to_focus := focus_point - global_position
	if to_focus.length() > 4.0:
		facing = to_focus.normalized()
	if state_time >= _suspicious_duration:
		_change_state(State.INVESTIGATE)


func _process_investigate(delta: float) -> void:
	if global_position.distance_to(focus_point) > 20.0 and not _move_to(focus_point, p("walk_speed", 100) * 1.25):
		return
	velocity = Vector2.ZERO
	_look_around(delta)
	if _look_timer >= 2.4:
		_change_state(State.RETURN)


func _process_chase() -> void:
	var target := player.global_position if sees_player else last_known
	var reached := _move_to(target, p("chase_speed", 200))
	var d := global_position.distance_to(player.global_position)
	if player.controls_enabled and d <= p("catch_distance", 36) and has_line_of_sight(player.global_position):
		velocity = Vector2.ZERO
		caught_player.emit(self)
		return
	if not sees_player and (reached or lost_sight_time > 3.0):
		_change_state(State.SEARCH)
		suspicion = 0.6


func _process_search(delta: float) -> void:
	if state_time >= p("search_time", 6.0):
		_change_state(State.RETURN)
		return
	if not _has_search_target:
		var offset := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60.0, 220.0)
		_search_target = NavigationServer2D.map_get_closest_point(nav.get_navigation_map(), last_known + offset)
		_has_search_target = true
		_search_wait = 0.0
		_last_nav_target = Vector2.INF
	if _move_to(_search_target, p("walk_speed", 100) * 1.3):
		_look_around(delta)
		_search_wait += delta
		if _search_wait > 0.9:
			_has_search_target = false


func _process_return() -> void:
	if routine.is_empty():
		_change_state(State.ROUTINE)
		return
	if _move_to(routine[_step_index]["at"], p("walk_speed", 100)):
		_step_arrived = true
		_step_timer = 0.0
		_change_state(State.ROUTINE)


func _look_around(delta: float) -> void:
	_look_timer += delta
	if fmod(_look_timer, 0.8) < delta:
		facing = facing.rotated(PI / 2.0 * (1 if rng.randf() < 0.5 else -1))


## Moves along the navigation path. Returns true once the target is reached
## (or the owner is stuck, so callers never wait forever).
func _move_to(target: Vector2, speed: float) -> bool:
	if target.distance_to(_last_nav_target) > 4.0:
		nav.target_position = target
		_last_nav_target = target
		_stuck_time = 0.0
	if nav.is_navigation_finished():
		velocity = Vector2.ZERO
		return true
	var next := nav.get_next_path_position()
	var dir := global_position.direction_to(next)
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
	visual.set_facing_from_vector(facing)
	if asleep:
		visual.anim = &"sleep"
	elif velocity.length() > 10.0:
		visual.anim = &"run" if state == State.CHASE else &"walk"
	elif state == State.SUSPICIOUS or state == State.INVESTIGATE or state == State.SEARCH:
		visual.anim = &"look"
	else:
		visual.anim = &"idle"


func freeze() -> void:
	velocity = Vector2.ZERO
	set_physics_process(false)
