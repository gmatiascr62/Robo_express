class_name MockAdProvider
extends AdProvider
## Desktop/test simulator. Shows a full-screen placeholder clearly marked as a
## SIMULATED test ad, so the reward and interstitial flows can be played on PC
## without any SDK. Never used in release builds.
##
## `auto` (tests): "" = interactive overlay, "complete" = finish immediately
## with reward, "skip" = close without reward, "fail" = fail to show.

const REWARDED_SECONDS := 5.0
const INTERSTITIAL_SECONDS := 2.0

var auto := ""
var load_delay := 0.5
var _rewarded_ready := false
var _interstitial_ready := false
var _layer: CanvasLayer


func provider_name() -> String:
	return "simulado"


func start(p_config: Dictionary) -> void:
	super.start(p_config)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load("rewarded")
	_load("interstitial")


func _load(kind: String) -> void:
	log_event.emit("load_request", kind)
	if load_delay > 0.0:
		await get_tree().create_timer(load_delay, true, false, true).timeout
	if kind == "rewarded":
		_rewarded_ready = true
		rewarded_loaded.emit()
	else:
		_interstitial_ready = true
		interstitial_loaded.emit()
	log_event.emit("loaded", kind)


func is_rewarded_ready() -> bool:
	return _rewarded_ready


func is_interstitial_ready() -> bool:
	return _interstitial_ready


func show_rewarded() -> bool:
	if not _rewarded_ready:
		return false
	_rewarded_ready = false
	log_event.emit("show", "rewarded")
	match auto:
		"complete":
			_finish_rewarded.call_deferred(true)
		"skip":
			_finish_rewarded.call_deferred(false)
		"fail":
			_fail_rewarded.call_deferred()
		_:
			_overlay("rewarded")
	return true


func show_interstitial() -> bool:
	if not _interstitial_ready:
		return false
	_interstitial_ready = false
	log_event.emit("show", "interstitial")
	if auto == "fail":
		(func() -> void:
			interstitial_failed.emit("simulated failure")
			_load("interstitial")).call_deferred()
		return true
	interstitial_shown.emit()
	if auto != "":
		_close_interstitial.call_deferred()
	else:
		_overlay("interstitial")
	return true


func _finish_rewarded(earned: bool) -> void:
	if earned:
		log_event.emit("reward", "rewarded")
		rewarded_earned.emit()
	_close_overlay()
	rewarded_closed.emit()
	_load("rewarded")


func _fail_rewarded() -> void:
	rewarded_failed.emit("simulated failure")
	_load("rewarded")


func _close_interstitial() -> void:
	_close_overlay()
	interstitial_closed.emit()
	_load("interstitial")


func _close_overlay() -> void:
	if _layer:
		_layer.queue_free()
		_layer = null


func _overlay(kind: String) -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 120
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.get_theme()
	_layer.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("1d2b4a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)
	var title := UiTheme.label("ANUNCIO DE PRUEBA (SIMULADO)", 40, UiTheme.YELLOW, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var what := "Recompensado: miralo completo para ganar la recompensa." if kind == "rewarded" else "Intersticial"
	var info := UiTheme.label(Loc.t(what) + "\n" + Loc.t("Modo de desarrollo sin SDK: no es un anuncio real."), 24, Color.WHITE, true)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	var counter := UiTheme.label("", 30, Color.WHITE, true)
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(counter)
	var close := UiTheme.button("CERRAR", func() -> void: pass, 260)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(close)
	var total := REWARDED_SECONDS if kind == "rewarded" else INTERSTITIAL_SECONDS
	var state := {"left": total, "done": false}
	if kind == "rewarded":
		close.pressed.connect(func() -> void:
			if not state["done"]:
				log_event.emit("closed_early", "rewarded")
				_finish_rewarded(false))
	else:
		close.disabled = true
		close.pressed.connect(_close_interstitial)
	var layer := _layer
	while is_instance_valid(layer) and state["left"] > 0.0:
		counter.text = "%d" % ceili(state["left"])
		await get_tree().create_timer(0.1, true, false, true).timeout
		state["left"] -= 0.1
	if not is_instance_valid(layer):
		return
	counter.text = Loc.t("¡Listo!")
	if kind == "rewarded":
		state["done"] = true
		log_event.emit("reward", "rewarded")
		rewarded_earned.emit()
		close.pressed.connect(func() -> void:
			_close_overlay()
			rewarded_closed.emit()
			_load("rewarded"))
	else:
		close.disabled = false
