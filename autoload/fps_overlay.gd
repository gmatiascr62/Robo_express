extends CanvasLayer
## Optional FPS counter (Ajustes → CONTADOR DE FPS) to measure performance on a
## phone. Shows the average FPS, the worst frame of the last 2 seconds and the
## frame time; green from 55 FPS, yellow from 40, red below.

const WINDOW := 2.0

var label: Label
var _frames: Array[float] = []
var _since_update := 0.0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var panel := PanelContainer.new()
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.07, 0.1, 0.7)
	bg.set_corner_radius_all(8)
	bg.content_margin_left = 10
	bg.content_margin_right = 10
	bg.content_margin_top = 2
	bg.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", bg)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_top = 4
	add_child(panel)
	label = Label.new()
	label.add_theme_font_size_override("font_size", 18)
	label.text = "-- FPS"
	panel.add_child(label)
	apply()


func apply() -> void:
	visible = GameState.show_fps()
	_frames.clear()


func _process(delta: float) -> void:
	if not visible:
		return
	_frames.append(delta)
	var total := 0.0
	for d in _frames:
		total += d
	while total > WINDOW and _frames.size() > 1:
		total -= _frames.pop_front()
	_since_update += delta
	if _since_update < 0.5:
		return
	_since_update = 0.0
	var stats := summarize(_frames)
	label.text = Loc.t("%d FPS  ·  mín %d  ·  %.1f ms") % [stats["fps"], stats["min_fps"], stats["ms"]]
	label.add_theme_color_override("font_color", color_for(stats["min_fps"]))


## Average FPS, worst-frame FPS and average frame time of a list of deltas.
static func summarize(frames: Array[float]) -> Dictionary:
	if frames.is_empty():
		return {"fps": 0, "min_fps": 0, "ms": 0.0}
	var total := 0.0
	var worst := 0.0
	for d in frames:
		total += d
		worst = maxf(worst, d)
	var avg := total / frames.size()
	return {"fps": roundi(1.0 / avg), "min_fps": roundi(1.0 / worst), "ms": avg * 1000.0}


static func color_for(fps: int) -> Color:
	if fps >= 55:
		return Color("67d17f")
	if fps >= 40:
		return Color("ffcf3f")
	return Color("ff6b5e")
