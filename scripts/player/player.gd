class_name Player
extends CharacterBody2D
## The thief. Reads analog input (virtual joystick or keyboard), manages
## stamina, footstep noise and automatic stealing.

signal item_stolen(entry: Dictionary)
signal steal_blocked(reason: String)
signal noise_emitted(at: Vector2, radius: float)
signal hid(spot: HidingSpot)
signal unhid(spot: HidingSpot)
signal pinned

enum Mode { IDLE, SNEAK, WALK, RUN }
const MODE_NAMES := {Mode.IDLE: "idle", Mode.SNEAK: "sneak", Mode.WALK: "walk", Mode.RUN: "run"}

var cfg: Dictionary = {}
var stamina_cfg: Dictionary = {}
var inventory := Inventory.new(10)
var speed_mult := 1.0
var steal_mult := 1.0

## Set by the HUD every frame from the touch controls.
var touch_vector := Vector2.ZERO
var touch_run := false

var mode: int = Mode.IDLE
var stamina := 100.0
var exhausted := false
var noise_radius := 0.0
var in_exit_zone := false
var controls_enabled := true

var is_hidden := false
var hiding_spot: HidingSpot = null
var pinned_time := 0.0
var _hide_return := Vector2.ZERO
var _spots: Array[HidingSpot] = []
var _step_time := 0.0

var steal_target: Stealable = null
var steal_progress := 0.0
var _nearby: Array[Stealable] = []
var _blocked_warned := false

@onready var visual: CharacterVisual = $Visual


func setup(balance: Dictionary, capacity: int, p_speed_mult: float, p_steal_mult: float) -> void:
	cfg = balance.get("player", {})
	stamina_cfg = balance.get("stamina", {})
	inventory = Inventory.new(capacity)
	speed_mult = p_speed_mult
	steal_mult = p_steal_mult
	stamina = float(stamina_cfg.get("max", 100))


func _ready() -> void:
	collision_layer = Layers.PLAYER
	collision_mask = Layers.WALLS | Layers.FURNITURE
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func register_stealable(s: Stealable) -> void:
	if not _nearby.has(s):
		_nearby.append(s)


func unregister_stealable(s: Stealable) -> void:
	_nearby.erase(s)


func register_hiding_spot(s: HidingSpot) -> void:
	if not _spots.has(s):
		_spots.append(s)


func unregister_hiding_spot(s: HidingSpot) -> void:
	_spots.erase(s)


func nearest_hiding_spot() -> HidingSpot:
	var best: HidingSpot = null
	var best_d := INF
	for s in _spots:
		if is_instance_valid(s) and not s.occupied:
			var d := global_position.distance_squared_to(s.global_position)
			if d < best_d:
				best_d = d
				best = s
	return best


func can_hide() -> bool:
	return controls_enabled and not is_hidden and pinned_time <= 0.0 and nearest_hiding_spot() != null


func hide_in(spot: HidingSpot) -> void:
	if spot == null or is_hidden:
		return
	is_hidden = true
	hiding_spot = spot
	spot.occupied = true
	_hide_return = global_position
	global_position = spot.global_position
	velocity = Vector2.ZERO
	noise_radius = 0.0
	collision_layer = 0
	visual.visible = false
	if is_instance_valid(steal_target):
		steal_target.set_progress(0.0)
	steal_target = null
	steal_progress = 0.0
	Sfx.play("hide")
	hid.emit(spot)


func leave_hiding() -> void:
	if not is_hidden:
		return
	var spot := hiding_spot
	is_hidden = false
	hiding_spot = null
	spot.occupied = false
	global_position = _hide_return
	collision_layer = Layers.PLAYER
	visual.visible = true
	Sfx.play("hide")
	unhid.emit(spot)


## Pulled out of a hiding place (an owner found the player).
func force_out_of_hiding() -> void:
	if is_hidden:
		leave_hiding()


## A chasing dog holds the player still for a moment.
func pin(duration: float) -> void:
	if is_hidden or not controls_enabled:
		return
	pinned_time = duration
	velocity = Vector2.ZERO
	visual.play_once(&"scared", duration)
	Sfx.play("pinned")
	pinned.emit()


func read_input() -> Vector2:
	if touch_vector.length() > 0.05:
		return touch_vector.limit_length(1.0)
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if Input.is_action_pressed("sneak"):
		v *= 0.5
	return v


func wants_run() -> bool:
	return touch_run or Input.is_action_pressed("run")


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity = Vector2.ZERO
		noise_radius = 0.0
		return
	if is_hidden:
		noise_radius = 0.0
		mode = Mode.IDLE
		stamina = minf(float(stamina_cfg.get("max", 100)), stamina + float(stamina_cfg.get("hidden_regen", 25)) * delta)
		if exhausted and stamina >= float(stamina_cfg.get("restart_threshold", 15)):
			exhausted = false
		return
	if pinned_time > 0.0:
		pinned_time -= delta
		velocity = Vector2.ZERO
		mode = Mode.IDLE
		noise_radius = 0.0
		_update_stamina(delta)
		return
	var input := read_input()
	_update_mode(input)
	var speeds := {
		Mode.IDLE: 0.0,
		Mode.SNEAK: float(cfg.get("sneak_speed", 90)),
		Mode.WALK: float(cfg.get("walk_speed", 170)),
		Mode.RUN: float(cfg.get("run_speed", 280)),
	}
	velocity = input.normalized() * float(speeds[mode]) * speed_mult
	move_and_slide()
	_update_stamina(delta)
	noise_radius = float(cfg.get("noise", {}).get(MODE_NAMES[mode], 0))
	_update_steps(delta)
	_update_steal(delta)
	_update_visual(input)


func _update_mode(input: Vector2) -> void:
	var mag := input.length()
	if exhausted and stamina >= float(stamina_cfg.get("restart_threshold", 15)):
		exhausted = false
	if mag < 0.1:
		mode = Mode.IDLE
	elif wants_run() and stamina > 0.0 and not exhausted:
		mode = Mode.RUN
	elif mag < float(cfg.get("sneak_threshold", 0.6)):
		mode = Mode.SNEAK
	else:
		mode = Mode.WALK


func _update_steps(delta: float) -> void:
	if mode == Mode.IDLE or mode == Mode.SNEAK:
		_step_time = 0.0
		return
	_step_time -= delta
	if _step_time <= 0.0:
		_step_time = 0.22 if mode == Mode.RUN else 0.36
		Sfx.play("step", -6.0 if mode == Mode.RUN else -12.0)


func _update_stamina(delta: float) -> void:
	var max_s := float(stamina_cfg.get("max", 100))
	match mode:
		Mode.RUN:
			stamina -= float(stamina_cfg.get("run_drain", 20)) * delta
			if stamina <= 0.0:
				stamina = 0.0
				exhausted = true
				visual.play_once(&"tired", 1.0)
		Mode.IDLE:
			stamina += float(stamina_cfg.get("idle_regen", 18)) * delta
		_:
			stamina += float(stamina_cfg.get("walk_regen", 12)) * delta
	stamina = clampf(stamina, 0.0, max_s)


func _update_steal(delta: float) -> void:
	var target := _nearest_stealable()
	if target != steal_target:
		if is_instance_valid(steal_target):
			steal_target.set_progress(0.0)
		steal_target = target
		steal_progress = 0.0
		_blocked_warned = false
	if target == null:
		return
	if not inventory.can_fit(target.slots()):
		target.set_progress(0.0, true)
		if not _blocked_warned:
			_blocked_warned = true
			steal_blocked.emit("¡Mochila llena!")
		return
	steal_progress += delta * steal_mult / maxf(0.1, target.steal_time())
	target.set_progress(steal_progress)
	if steal_progress >= 1.0:
		_complete_steal(target)


func _nearest_stealable() -> Stealable:
	var best: Stealable = null
	var best_d := INF
	for s in _nearby.duplicate():
		if not is_instance_valid(s) or s.collected:
			_nearby.erase(s)
			continue
		var d := global_position.distance_squared_to(s.global_position)
		if d < best_d:
			best_d = d
			best = s
	return best


func _complete_steal(target: Stealable) -> void:
	var entry := target.make_entry()
	inventory.add(entry)
	_nearby.erase(target)
	target.collect()
	steal_target = null
	steal_progress = 0.0
	visual.play_once(&"steal", 0.45)
	Sfx.play("steal")
	item_stolen.emit(entry)
	noise_emitted.emit(global_position, float(cfg.get("noise", {}).get("steal_pop", 90)))


func _update_visual(input: Vector2) -> void:
	visual.set_facing_from_vector(input)
	if exhausted and mode != Mode.IDLE:
		visual.anim = &"tired"
	elif steal_target != null and steal_progress > 0.0 and mode == Mode.IDLE:
		visual.anim = &"steal"
	else:
		visual.anim = StringName(MODE_NAMES[mode])


func set_caught() -> void:
	controls_enabled = false
	visual.anim = &"caught"


func celebrate() -> void:
	controls_enabled = false
	visual.anim = &"celebrate"


func react_scared() -> void:
	visual.play_once(&"scared", 0.8)
