class_name Hud
extends CanvasLayer
## In-mission interface: touch controls, timer, stamina, backpack, objectives,
## plus the inventory, pause, confirm and results overlays.
## The HUD only displays state and emits intents; MissionController decides.

signal action_pressed
signal inventory_requested
signal pause_requested
signal drop_requested(index: int)
signal inventory_closed
signal resume_requested
signal restart_requested
signal menu_requested
signal continue_requested
signal shop_requested

var player: Player
## Tests disable this to drive the player directly.
var drive_player_input := true
var tracker: ObjectiveTracker

var root: Control
var joystick: VirtualJoystick
var run_button: TouchButton
var action_button: TouchButton
var bag_button: BackpackWidget
var pause_button: TouchButton
var timer_label: Label
var bag_label: Label
var stamina_bar: ProgressBar
var objectives_box: VBoxContainer
var toast: Label
var hint: Label
var alarm_overlay: ColorRect
var hidden_label: Label
var _alarm := false
var _t := 0.0

const SIDE_MARGIN := 36.0
const BAG_SIZE := Vector2(104, 128)
const BAG_MARGIN_X := SIDE_MARGIN + 72.0 + 14.0

var _modal: Control = null
var _confirm: Control = null
var _toast_tween: Tween
var _warning := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.get_theme()
	add_child(root)
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	_build_controls()
	_build_status()


func bind(p_player: Player, p_tracker: ObjectiveTracker) -> void:
	player = p_player
	tracker = p_tracker
	player.inventory.changed.connect(refresh_status)
	refresh_status()


# --- Layout -----------------------------------------------------------------

## Keeps the HUD clear of notches and rounded corners on phones.
func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if win.x <= 0.0 or win.y <= 0.0 or safe.size.x <= 0.0:
		return
	var k := get_viewport().get_visible_rect().size / win
	root.offset_left = maxf(0.0, safe.position.x) * k.x
	root.offset_top = maxf(0.0, safe.position.y) * k.y
	root.offset_right = -maxf(0.0, win.x - safe.end.x) * k.x
	root.offset_bottom = -maxf(0.0, win.y - safe.end.y) * k.y


func _corner(c: Control, preset: int, sz: Vector2, margin: Vector2) -> void:
	c.set_anchors_preset(preset)
	var right := preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT]
	var bottom := preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT]
	c.offset_left = -sz.x - margin.x if right else margin.x
	c.offset_right = -margin.x if right else margin.x + sz.x
	c.offset_top = -sz.y - margin.y if bottom else margin.y
	c.offset_bottom = -margin.y if bottom else margin.y + sz.y


func _build_controls() -> void:
	alarm_overlay = ColorRect.new()
	alarm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	alarm_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alarm_overlay.color = Color(1, 0.1, 0.05, 0.0)
	root.add_child(alarm_overlay)

	hidden_label = UiTheme.label("ESCONDIDO", 30, Color("bfe8ff"), true)
	hidden_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hidden_label.set_anchors_preset(Control.PRESET_CENTER)
	hidden_label.offset_left = -200
	hidden_label.offset_right = 200
	hidden_label.offset_top = 40
	hidden_label.offset_bottom = 90
	hidden_label.visible = false
	root.add_child(hidden_label)

	joystick = VirtualJoystick.new()
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.45
	joystick.anchor_top = 0.3
	joystick.anchor_bottom = 1.0
	root.add_child(joystick)

	run_button = TouchButton.new()
	run_button.text = "CORRER"
	run_button.color = Color("ff8a3d")
	_corner(run_button, Control.PRESET_BOTTOM_RIGHT, Vector2(150, 150), Vector2(40, 40))
	root.add_child(run_button)

	action_button = TouchButton.new()
	action_button.text = "ESCAPAR"
	action_button.color = UiTheme.GREEN.lightened(0.2)
	action_button.font_size = 20
	_corner(action_button, Control.PRESET_BOTTOM_RIGHT, Vector2(124, 124), Vector2(210, 120))
	action_button.visible = false
	action_button.pressed.connect(func() -> void: action_pressed.emit())
	root.add_child(action_button)

	pause_button = TouchButton.new()
	pause_button.text = "II"
	pause_button.color = UiTheme.CREAM
	_corner(pause_button, Control.PRESET_TOP_RIGHT, Vector2(72, 72), Vector2(SIDE_MARGIN, 20))
	pause_button.pressed.connect(func() -> void: pause_requested.emit())
	root.add_child(pause_button)

	bag_button = BackpackWidget.new()
	_corner(bag_button, Control.PRESET_TOP_RIGHT, Vector2(BAG_SIZE.x, BAG_SIZE.y), Vector2(BAG_MARGIN_X, 8))
	bag_button.pressed.connect(func() -> void: inventory_requested.emit())
	root.add_child(bag_button)

	# Loot value, under the backpack (never under the pause button).
	bag_label = UiTheme.label("$0", 22, Color("ffcf3f"), true)
	bag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_corner(bag_label, Control.PRESET_TOP_RIGHT, Vector2(BAG_SIZE.x + 20, 30), Vector2(BAG_MARGIN_X - 10, 8 + BAG_SIZE.y + 2))
	root.add_child(bag_label)


func _build_status() -> void:
	var panel := PanelContainer.new()
	var bg := UiTheme.box(Color(0.08, 0.07, 0.1, 0.45), 14, 0)
	bg.shadow_size = 0
	bg.content_margin_top = 4
	bg.content_margin_bottom = 8
	bg.content_margin_left = 14
	bg.content_margin_right = 14
	panel.add_theme_stylebox_override("panel", bg)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(12, 10)
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	timer_label = UiTheme.label("1:00", 44, Color.WHITE, true)
	box.add_child(timer_label)

	stamina_bar = ProgressBar.new()
	stamina_bar.custom_minimum_size = Vector2(220, 18)
	stamina_bar.show_percentage = false
	stamina_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	stamina_bar.add_theme_stylebox_override("background", UiTheme.box(Color(0, 0, 0, 0.5), 8, 3))
	var fill := UiTheme.box(Color("67d17f"), 8, 3)
	fill.content_margin_top = 0
	fill.content_margin_bottom = 0
	stamina_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(stamina_bar)

	objectives_box = VBoxContainer.new()
	objectives_box.add_theme_constant_override("separation", 0)
	box.add_child(objectives_box)

	toast = UiTheme.label("", 34, UiTheme.YELLOW, true)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast.offset_left = -400
	toast.offset_right = 400
	toast.offset_top = 110
	toast.offset_bottom = 160
	toast.modulate.a = 0.0
	root.add_child(toast)

	hint = UiTheme.label("", 24, Color.WHITE, true)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -330
	hint.offset_right = 330
	hint.offset_top = -110
	hint.offset_bottom = -30
	root.add_child(hint)


# --- Per-frame state ---------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	alarm_overlay.color.a = (0.22 + 0.08 * sin(_t * 12.0)) if _alarm else 0.0
	if player == null:
		return
	hidden_label.visible = player.is_hidden
	if drive_player_input:
		player.touch_vector = joystick.output
		player.touch_run = run_button.held
	stamina_bar.value = player.stamina
	var fill: StyleBoxFlat = stamina_bar.get_theme_stylebox("fill")
	fill.bg_color = Color("e84a3c") if player.exhausted else Color("67d17f")


func set_time(seconds: float, warning: bool) -> void:
	timer_label.text = Format.time(seconds)
	if warning != _warning:
		_warning = warning
		timer_label.add_theme_color_override("font_color", UiTheme.RED if warning else Color.WHITE)
	if warning:
		timer_label.scale = Vector2.ONE * (1.0 + 0.08 * absf(sin(seconds * PI)))


const ACTION_COLORS := {
	"ESCAPAR": Color("67d17f"),
	"OCULTAR": Color("8fc1e3"),
	"SALIR": Color("8fc1e3"),
}


func set_action(text: String) -> void:
	action_button.visible = text != ""
	if text != "" and action_button.text != text:
		action_button.color = ACTION_COLORS.get(text, UiTheme.YELLOW)
		action_button.set_text(text)


func set_alarm(active: bool) -> void:
	_alarm = active


func refresh_status() -> void:
	if player == null:
		return
	var inv := player.inventory
	var colors: Array[Color] = []
	for e: Dictionary in inv.entries:
		colors.append(Color(e.get("color", "#ffffff")))
	bag_button.set_contents(inv.used_slots(), inv.capacity, colors)
	bag_label.text = Format.money(inv.total_value())
	for c in objectives_box.get_children():
		c.queue_free()
	for s: Dictionary in tracker.status(inv):
		var mark := "[OK] " if s["done"] and not s["failed"] else ("[X] " if s["failed"] else "[  ] ")
		var col := Color("67d17f") if s["done"] and not s["failed"] else (UiTheme.RED if s["failed"] else Color.WHITE)
		var l := UiTheme.label(mark + Loc.t(s["text"]), 20 if s["main"] else 17, col, true)
		objectives_box.add_child(l)


## Stolen loot flies from the thief (world position) into the backpack.
func fly_loot(world_pos: Vector2, entry: Dictionary) -> void:
	var from := get_viewport().get_canvas_transform() * world_pos - root.global_position
	var to := bag_button.position + bag_button.size * Vector2(0.5, 0.4)
	var f := FlyingLoot.launch(root, from, to, entry)
	f.landed.connect(bag_button.bump)


func show_toast(text: String, color: Color = UiTheme.YELLOW) -> void:
	toast.text = Loc.t(text)
	toast.add_theme_color_override("font_color", color)
	if _toast_tween:
		_toast_tween.kill()
	toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.2)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.5)


func show_hint(text: String) -> void:
	hint.text = Loc.t(text)


func set_gameplay_controls_visible(v: bool) -> void:
	for c: Control in [joystick, run_button, bag_button, pause_button, bag_label]:
		c.visible = v
	if not v:
		action_button.visible = false
		joystick.release()
		_alarm = false


func has_modal() -> bool:
	return _modal != null or _confirm != null


func close_modal() -> void:
	if _modal:
		_modal.queue_free()
		_modal = null


# --- Inventory ---------------------------------------------------------------

func open_inventory() -> void:
	close_modal()
	var m := UiTheme.modal(root, Vector2(640, 0))
	_modal = m[0]
	var box: VBoxContainer = m[1]
	var inv := player.inventory
	var title := UiTheme.label(Loc.t("MOCHILA  %d/%d espacios  ·  Botín %s") % [inv.used_slots(), inv.capacity, Format.money(inv.total_value())], 26)
	box.add_child(title)
	if inv.entries.is_empty():
		box.add_child(UiTheme.label("Todavía no robaste nada.", 22))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, mini(inv.entries.size(), 4) * 64)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for i in inv.entries.size():
		var e: Dictionary = inv.entries[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var icon := _ItemIconRect.new(e)
		row.add_child(icon)
		var name := UiTheme.label(Loc.t("%s%s  (%d esp.)  %s") % ["★ " if e["is_main"] else "", Loc.t(e["name"]), e["slots"], Format.money(e["value"])], 22)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		var idx := i
		var drop := UiTheme.button("TIRAR", func() -> void: _ask_drop(idx), 120)
		drop.custom_minimum_size.y = 56
		drop.add_theme_font_size_override("font_size", 20)
		row.add_child(drop)
		list.add_child(row)
	box.add_child(UiTheme.button("CERRAR", func() -> void:
		close_modal()
		inventory_closed.emit()))


func _ask_drop(index: int) -> void:
	var e: Dictionary = player.inventory.entries[index]
	if e["is_main"]:
		confirm(Loc.t("¿Tirar %s?\nEs el objetivo principal de la misión.") % Loc.t(e["name"]), "TIRAR", "CANCELAR",
				func() -> void: drop_requested.emit(index))
	else:
		drop_requested.emit(index)


# --- Pause / confirm / results -------------------------------------------------

func open_pause() -> void:
	close_modal()
	var m := UiTheme.modal(root)
	_modal = m[0]
	var box: VBoxContainer = m[1]
	var title := UiTheme.label("PAUSA", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UiTheme.button("CONTINUAR", func() -> void: resume_requested.emit()))
	box.add_child(UiTheme.button("REINICIAR", func() -> void:
		confirm("¿Reiniciar la misión?\nPerdés el botín de este intento.", "REINICIAR", "VOLVER",
				func() -> void: restart_requested.emit())))
	box.add_child(UiTheme.button("SALIR AL MENÚ", func() -> void:
		confirm("¿Salir al menú?\nPerdés el botín de este intento.", "SALIR", "VOLVER",
				func() -> void: menu_requested.emit())))


func confirm(text: String, yes: String, no: String, on_yes: Callable) -> void:
	if _confirm:
		_confirm.queue_free()
	var m := UiTheme.modal(root, Vector2(520, 0))
	_confirm = m[0]
	var box: VBoxContainer = m[1]
	var l := UiTheme.label(text, 26)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	row.add_child(UiTheme.button(no, func() -> void: _close_confirm(), 200))
	var yes_btn := UiTheme.button(yes, func() -> void:
		_close_confirm()
		on_yes.call(), 200)
	yes_btn.add_theme_stylebox_override("normal", UiTheme.box(Color("ff8a6b")))
	row.add_child(yes_btn)


func _close_confirm() -> void:
	if _confirm:
		_confirm.queue_free()
		_confirm = null


## outcome from MissionController, report from Progression.apply_result.
func show_results(outcome: Dictionary, report: Dictionary, status: Array, has_next: bool, ad_reward: int = 0) -> void:
	close_modal()
	_close_confirm()
	set_gameplay_controls_visible(false)
	hint.text = ""
	var m := UiTheme.modal(root, Vector2(620, 0))
	_modal = m[0]
	var box: VBoxContainer = m[1]
	var titles := {"escaped": "¡ESCAPASTE!", "caught": "¡TE ATRAPARON!", "time_up": "¡SE ACABÓ EL TIEMPO!"}
	var won: bool = outcome["escaped"]
	var practice: bool = outcome.get("practice", false)
	var title_text: String = titles[outcome["reason"]]
	if outcome.get("tutorial", false) and won and outcome["main_done"]:
		title_text = "¡TUTORIAL COMPLETO!"
	var title := UiTheme.label(title_text, 42, UiTheme.GREEN if won else UiTheme.RED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var stars := StarRow.new(30)
	stars.earned = report["stars"]
	stars.fresh = report["new_stars"]
	stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(stars)

	var lines := []
	if practice:
		if outcome.get("tutorial", false) and won and outcome["main_done"]:
			lines.append("Ya sabés robar, esconderte y escapar.")
			lines.append("Seguí con la Misión 1.")
		elif won:
			lines.append("Escapaste sin el reloj: probá de nuevo.")
		else:
			lines.append("No pasa nada: probá de nuevo.")
		lines.append("Práctica: no suma dinero ni estrellas.")
	elif won:
		lines.append(Loc.t("Botín vendido: %s") % Format.money(report["loot_money"]))
		if outcome["main_done"]:
			lines.append(Loc.t("Premio por estrellas nuevas: %s") % Format.money(report["star_reward"]))
		else:
			lines.append("Sin objetivo principal: no hay estrellas.")
		lines.append(Loc.t("Tiempo restante: %s") % Format.time(outcome["time_left"]))
	else:
		lines.append("Perdiste el botín de este intento.")
		lines.append("Tu dinero y tus mejoras están a salvo.")
	for t: String in lines:
		box.add_child(UiTheme.label(t, 24))
	for s: Dictionary in status:
		var ok: bool = s["done"] and not s["failed"] and won
		box.add_child(UiTheme.label(("[OK] " if ok else "[X] ") + Loc.t(s["text"]), 20, UiTheme.GREEN.darkened(0.2) if ok else Color(0.45, 0.4, 0.4)))
	if report["unlocked"] != "":
		box.add_child(UiTheme.label("¡Nueva misión desbloqueada!", 24, UiTheme.GREEN.darkened(0.2)))
	if ad_reward > 0:
		box.add_child(RewardedOffer.new("results", ad_reward, func(amount: int) -> void:
			show_toast(Loc.t("¡Ganaste %s!") % Format.money(amount), UiTheme.GREEN.lightened(0.3))))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	row.add_child(UiTheme.button("REPETIR", func() -> void: restart_requested.emit(), 190))
	row.add_child(UiTheme.button("TIENDA", func() -> void: shop_requested.emit(), 190))
	var cont := UiTheme.button("SIGUIENTE" if has_next else "MENÚ", func() -> void: continue_requested.emit(), 190)
	if has_next:
		cont.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.GREEN.lightened(0.2)))
	row.add_child(cont)


## Small control that draws an item icon inside the backpack list.
class _ItemIconRect extends Control:
	var entry: Dictionary

	func _init(e: Dictionary) -> void:
		entry = e
		custom_minimum_size = Vector2(56, 56)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.08))
		ItemIcon.draw(self, entry["icon"], Color(entry["color"]), size / 2.0, 1.1)
