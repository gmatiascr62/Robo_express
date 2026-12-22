class_name TutorialDirector
extends Node
## Guides the tutorial house step by step: a text at the bottom of the screen,
## an arrow over the target, and the owner scripted so nothing goes wrong
## by surprise. The mission itself runs with the normal rules.

signal step_changed(index: int, id: String)

const STEPS := [
	{"id": "move", "text": "¡Bienvenido! Mové el joystick para caminar. Si movés la bolita poco, sin salir del círculo de adentro, vas en sigilo: más lento y sin hacer ruido."},
	{"id": "steal", "text": "Lo que brilla en celeste se puede robar. Acercate al teléfono del dormitorio y quedate cerca hasta que se llene el círculo."},
	{"id": "backpack", "text": "¡Bien! Todo lo que robás va a la mochila (arriba a la derecha). Tocala para ver lo que llevás."},
	{"id": "main", "text": "Lo dorado es el objetivo principal: el reloj del living. Don Roberto duerme ahí: cerca de él andá en sigilo (la bolita dentro del círculo) para no despertarlo."},
	{"id": "hide", "text": "¡Se está despertando! Rápido: andá al ropero y tocá OCULTAR."},
	{"id": "wait", "text": "Escondido nadie te ve. Esperá a que Don Roberto vuelva a dormirse."},
	{"id": "leave", "text": "Ya se durmió. Tocá SALIR para dejar el ropero."},
	{"id": "escape", "text": "Volvé a la puerta: al pisar el felpudo escapás solo. En el pasillo, lejos del dueño, podés CORRER."},
]

## The owner's walk after the player hides: out to the hallway and back to the sofa.
const WAKE_ROUTINE := [
	{"action": "wait", "at": [12.5, 6.6], "facing": "down", "duration": [1.5, 1.5]},
	{"action": "wait", "at": [5.0, 6.6], "facing": "left", "duration": [2.5, 2.5]},
	{"action": "sleep", "at": [11.5, 2.4], "facing": "down", "duration": [9999, 9999]},
]

var mc: MissionController
var index := -1
var arrow: TutorialArrow
var _saw_inventory := false
var _hidden_time := 0.0
var _owner_walking := false


func setup(p_mc: MissionController) -> void:
	mc = p_mc
	arrow = TutorialArrow.new()
	arrow.name = "TutorialArrow"
	arrow.visible = false
	mc.add_child(arrow)


func _ready() -> void:
	# Keeps running while the backpack is open (the game is paused then).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_go(0)


func current_id() -> String:
	return STEPS[index]["id"] if index >= 0 and index < STEPS.size() else ""


## The tutorial only lets the player escape by walking to the door at the end.
func allows_auto_escape() -> bool:
	return current_id() == "escape"


func _go(i: int) -> void:
	index = i
	if i >= STEPS.size():
		arrow.visible = false
		return
	mc.hud.show_hint(STEPS[i]["text"])
	if i > 0:
		Sfx.play("click")
	_on_enter(STEPS[i]["id"])
	_update_arrow()
	step_changed.emit(i, STEPS[i]["id"])


func _owner() -> HouseOwner:
	return mc.owners[0] if not mc.owners.is_empty() else null


func _on_enter(id: String) -> void:
	match id:
		"hide":
			# Wakes up slowly and stays put until the player is in the wardrobe.
			var o := _owner()
			if o:
				o.freeze()
				o.asleep = false
				o.facing = Vector2.UP
				o.visual.set_facing_from_vector(Vector2.UP)
				o.visual.anim = &"look"
				Sfx.play("suspicious")
				mc.hud.show_toast("¡Don Roberto se despierta!", UiTheme.RED)


func _process(delta: float) -> void:
	if mc == null or mc.phase == MissionController.Phase.LOADING or index >= STEPS.size():
		return
	if mc.phase == MissionController.Phase.INVENTORY:
		_saw_inventory = true
	if mc.phase == MissionController.Phase.FINISHED:
		arrow.visible = false
		return
	_update_arrow()
	if mc.phase != MissionController.Phase.PLAYING:
		return
	if current_id() == "backpack" and fmod(Time.get_ticks_msec() / 1000.0, 1.4) < delta:
		mc.hud.bag_button.bump()
	if _is_done(current_id(), delta):
		_go(index + 1)


func _is_done(id: String, delta: float) -> bool:
	var p := mc.player
	match id:
		"move":
			return p.global_position.distance_to(mc.house["exit_rect"].get_center()) > 200.0
		"steal":
			return not p.inventory.entries.is_empty()
		"backpack":
			return _saw_inventory
		"main":
			return mc.tracker.main_done(p.inventory)
		"hide":
			return p.is_hidden
		"wait":
			_hidden_time += delta
			var o := _owner()
			if o == null:
				return true
			if not _owner_walking and _hidden_time > 1.2:
				_owner_walking = true
				o.state = HouseOwner.State.ROUTINE
				o.set_routine(WAKE_ROUTINE)
				o.set_physics_process(true)
			return _owner_walking and o.routine_step() == 2 and o.asleep
		"leave":
			return not p.is_hidden
	return false


func _update_arrow() -> void:
	var target := Vector2.INF
	match current_id():
		"steal":
			target = _nearest_item(false)
		"main":
			target = _nearest_item(true)
		"hide":
			var spot := mc.player.nearest_hiding_spot()
			if spot == null:
				for s: HidingSpot in mc.house["hiding_spots"]:
					spot = s
			if spot:
				target = spot.global_position
		"escape":
			target = (mc.house["exit_rect"] as Rect2).get_center()
	arrow.visible = target != Vector2.INF and not mc.player.is_hidden
	if arrow.visible:
		arrow.global_position = target


func _nearest_item(main: bool) -> Vector2:
	var best := Vector2.INF
	for n in mc.entities.get_children():
		if n is Stealable and n.is_main == main:
			if best == Vector2.INF or n.global_position.distance_to(mc.player.global_position) < best.distance_to(mc.player.global_position):
				best = n.global_position
	return best
