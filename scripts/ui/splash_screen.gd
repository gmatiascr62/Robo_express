extends Control
## Continues the engine boot splash (same image and background) for a
## minimum time, then fades into the main menu. Tap or any key skips it.

const NEXT_SCENE := "res://scenes/ui/main_menu.tscn"
const SPLASH := preload("res://assets/branding/splash.png")
const MIN_TIME := 1.5

var _leaving := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color.BLACK)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var img := TextureRect.new()
	img.texture = SPLASH
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(img)
	await get_tree().create_timer(MIN_TIME).timeout
	_leave()


func _input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventKey) and event.is_pressed():
		_leave()


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color.BLACK, 0.35)
	tw.tween_callback(func() -> void: get_tree().change_scene_to_file(NEXT_SCENE))
