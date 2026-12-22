extends Node
## Registers keyboard actions at startup so the game can be tested on PC.
## Touch controls feed the same gameplay code through the HUD.

const BINDINGS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"run": [KEY_SHIFT],
	"sneak": [KEY_CTRL, KEY_ALT],
	"action": [KEY_E, KEY_SPACE],
	"inventory": [KEY_I, KEY_TAB],
	"pause": [KEY_ESCAPE, KEY_P],
}


func _ready() -> void:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: int in BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
