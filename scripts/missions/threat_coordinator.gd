class_name ThreatCoordinator
extends Node
## Spawns and coordinates everything that can detect the thief in a mission:
## owners, dogs, cameras, the alarm and random events. Relays noises, barks,
## hiding and alarms between them and picks the dynamic-music layer.
## MissionController only listens to the high-level signals below.

signal player_discovered
signal player_caught
signal toast(text: String, color: Color)
signal alarm_changed(active: bool)
signal lights_changed(dark: bool)

const OWNER_SCENE := preload("res://scenes/characters/house_owner.tscn")
const DOG_SCENE := preload("res://scenes/characters/dog.tscn")
const POWER_CUT_VISION := 0.55
const DOOR_NOISE := 70.0
const RINGING_EVENTS := {"phone": "phone", "alarm_clock": "alarm_clock"}

var mission: Dictionary
var player: Player
var tracker: ObjectiveTracker
var rng: RandomNumberGenerator

var owners: Array[HouseOwner] = []
var dogs: Array[Dog] = []
var cameras: Array[SecurityCamera] = []
var lights: Array[AlarmLight] = []
var alarm: AlarmSystem
var events: EventDirector
var power_cut := false
var active := false

var _ring_timer := 0.0


func setup(p_mission: Dictionary, house: Dictionary, entities: Node2D, world: Node2D,
		p_player: Player, p_tracker: ObjectiveTracker, p_rng: RandomNumberGenerator) -> void:
	mission = p_mission
	player = p_player
	tracker = p_tracker
	rng = p_rng
	var spots: Array[HidingSpot] = house.get("hiding_spots", [] as Array[HidingSpot])

	for def: Dictionary in mission.get("owners", []):
		var o: HouseOwner = OWNER_SCENE.instantiate()
		o.setup(GameData.get_owner_profile(def["id"]), def.get("routine", []), rng.randi())
		o.player = player
		o.hiding_spots = spots
		entities.add_child(o)
		o.discovered_player.connect(func(_w: HouseOwner) -> void: player_discovered.emit())
		o.caught_player.connect(_on_owner_caught)
		owners.append(o)

	for def: Dictionary in mission.get("dogs", []):
		var d: Dog = DOG_SCENE.instantiate()
		d.setup(GameData.get_dog_profile(def["type"]), def.get("routine", []), rng.randi())
		d.player = player
		entities.add_child(d)
		d.barked.connect(_on_bark)
		dogs.append(d)

	for def: Dictionary in mission.get("cameras", []):
		var c := SecurityCamera.new()
		c.setup(def)
		c.player = player
		c.z_index = -4
		world.add_child(c)
		c.alarm_requested.connect(_on_camera_alarm)
		cameras.append(c)

	for at: Array in mission.get("alarm_lights", []):
		var l := AlarmLight.new()
		l.position = HouseBuilder.tile_to_world(at)
		l.z_index = 6
		world.add_child(l)
		lights.append(l)

	alarm = AlarmSystem.new()
	add_child(alarm)
	alarm.started.connect(_on_alarm_started)
	alarm.ended.connect(_on_alarm_ended)

	events = EventDirector.new()
	add_child(events)
	events.setup(mission.get("events", {}), float(mission.get("time_limit", 60)), rng)
	events.event_started.connect(_on_event_started)
	events.event_ended.connect(_on_event_ended)

	for door: Door in house.get("doors", []):
		door.opened.connect(_on_door_opened.bind(door))
	player.noise_emitted.connect(relay_noise)
	player.hid.connect(_on_player_hid)
	set_active(false)


## Enables/disables every agent (used while loading and when the mission ends).
func set_active(value: bool) -> void:
	active = value
	for n: Node in owners + dogs + cameras:
		n.set_physics_process(value)
	alarm.set_physics_process(value)
	events.set_physics_process(value)
	set_physics_process(value)


func freeze_all() -> void:
	for o in owners:
		o.freeze()
	for d in dogs:
		d.freeze()
	set_active(false)
	events.stop()


func any_chase() -> bool:
	for o in owners:
		if o.state == HouseOwner.State.CHASE:
			return true
	for d in dogs:
		if d.state == Dog.State.CHASE:
			return true
	return false


func any_suspicion() -> bool:
	for o in owners:
		if o.state in [HouseOwner.State.SUSPICIOUS, HouseOwner.State.INVESTIGATE,
				HouseOwner.State.SEARCH, HouseOwner.State.INSPECT] or o.suspicion > 0.4:
			return true
	for d in dogs:
		if d.state in [Dog.State.ALERT, Dog.State.BARK, Dog.State.COOLDOWN]:
			return true
	for c in cameras:
		if c.detection > 0.0:
			return true
	return false


func _physics_process(delta: float) -> void:
	Music.set_state(Music.pick_state(any_chase() or alarm.active, any_suspicion()))
	if RINGING_EVENTS.has(events.active):
		_ring_timer -= delta
		if _ring_timer <= 0.0:
			_ring_timer = 0.8
			Sfx.play(RINGING_EVENTS[events.active], -3.0)


# --- Relays -----------------------------------------------------------------------

func relay_noise(at: Vector2, radius: float) -> void:
	for o in owners:
		o.on_noise(at, radius)
	for d in dogs:
		d.on_noise(at, radius)


func _on_door_opened(by_player: bool, door: Door) -> void:
	if by_player:
		Sfx.play("door", -8.0)
		relay_noise(door.global_position, DOOR_NOISE)


func _on_player_hid(spot: HidingSpot) -> void:
	var seen := false
	for o in owners:
		if o.sees_player or (o.state == HouseOwner.State.CHASE and o.lost_sight_time < 0.6):
			o.investigate_hiding_spot(spot)
			seen = true
	for d in dogs:
		if d.sees_player:
			d.sniff_spot(spot)
			seen = true
	for c in cameras:
		seen = seen or c.sees_player
	if not seen:
		tracker.hid_undetected = true


func _on_owner_caught(_who: HouseOwner) -> void:
	player.force_out_of_hiding()
	player_caught.emit()


func _on_bark(dog: Dog, at: Vector2, spot: HidingSpot) -> void:
	if not tracker.dog_barked:
		tracker.dog_barked = true
		toast.emit("¡El perro ladra!", Color("ffcf3f"))
	var reach := dog.p("bark_radius", 900)
	var nearest: HouseOwner = null
	for o in owners:
		var d := o.global_position.distance_to(dog.global_position)
		if d > reach:
			continue
		if spot != null:
			if nearest == null or d < nearest.global_position.distance_to(dog.global_position):
				nearest = o
		else:
			o.on_alert(at, false)
	if nearest != null and nearest.state != HouseOwner.State.INSPECT:
		nearest.investigate_hiding_spot(spot)


func _on_camera_alarm(at: Vector2) -> void:
	alarm.trigger(at)


func _on_alarm_started(at: Vector2) -> void:
	tracker.alarm_triggered = true
	for o in owners:
		o.on_alert(at, true)
	for d in dogs:
		d.on_noise(at, 5000.0)
	for l in lights:
		l.set_active(true)
	alarm_changed.emit(true)
	toast.emit("¡ALARMA!", Color("e84a3c"))


func _on_alarm_ended() -> void:
	for l in lights:
		l.set_active(false)
	alarm_changed.emit(false)


# --- Random events --------------------------------------------------------------

func event_point(type: String) -> Vector2:
	var pts: Dictionary = mission.get("events", {}).get("points", {})
	if pts.has(type):
		return HouseBuilder.tile_to_world(pts[type])
	return Vector2.INF


func _on_event_started(type: String) -> void:
	_ring_timer = 0.0
	match type:
		"phone":
			toast.emit("¡Suena el teléfono!", Color.WHITE)
			_distract_nearest(event_point("phone"), 5.0)
		"visitor":
			Sfx.play("doorbell")
			toast.emit("¡Llegó una visita!", Color.WHITE)
			_distract_nearest(event_point("visitor"), 7.0)
		"alarm_clock":
			toast.emit("¡Suena un despertador!", Color("ffcf3f"))
			var at := event_point("alarm_clock")
			for o in owners:
				if o.global_position.distance_to(at) < 700.0:
					o.on_alert(at, false)
		"power_cut":
			Sfx.play("power_down")
			toast.emit("¡Se cortó la luz!", Color("bfe8ff"))
			_set_power_cut(true)
		"owner_relocate":
			var awake := owners.filter(func(o: HouseOwner) -> bool: return o.state == HouseOwner.State.ROUTINE)
			if not awake.is_empty():
				(awake[rng.randi() % awake.size()] as HouseOwner).skip_routine_step()


func _on_event_ended(type: String) -> void:
	if type == "power_cut":
		_set_power_cut(false)


func _distract_nearest(at: Vector2, duration: float) -> void:
	if at == Vector2.INF:
		return
	var sorted := owners.duplicate()
	sorted.sort_custom(func(a: HouseOwner, b: HouseOwner) -> bool:
		return a.global_position.distance_to(at) < b.global_position.distance_to(at))
	for o: HouseOwner in sorted:
		if o.on_distraction(at, duration):
			return


func _set_power_cut(dark: bool) -> void:
	power_cut = dark
	var scale := POWER_CUT_VISION if dark else 1.0
	for o in owners:
		o.vision_scale = scale
	for d in dogs:
		d.vision_scale = scale
	for c in cameras:
		c.set_enabled(not dark)
	lights_changed.emit(dark)
