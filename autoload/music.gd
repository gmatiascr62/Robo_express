extends Node
## Dynamic music: three synchronized layers (stealth, suspicion, chase) that
## always play together and are crossfaded, so switching never restarts the
## track. Priority when several apply: chase > suspicion > stealth.

const LAYERS := {
	"stealth": preload("res://assets/audio/music_stealth.ogg"),
	"suspicion": preload("res://assets/audio/music_suspicion.ogg"),
	"chase": preload("res://assets/audio/music_chase.ogg"),
}
const FADE_TIME := 0.8
const SILENT_DB := -60.0

var state := ""
var _players: Dictionary = {}
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	for name: String in LAYERS:
		var stream: AudioStreamOggVorbis = LAYERS[name]
		stream.loop = true
		var p := AudioStreamPlayer.new()
		p.stream = stream
		p.bus = "Music"
		p.volume_db = SILENT_DB
		add_child(p)
		_players[name] = p
	apply_volume()


func apply_volume() -> void:
	var idx := AudioServer.get_bus_index("Music")
	var vol := float(GameState.data["settings"]["music_volume"])
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(vol, 0.0001)))
	AudioServer.set_bus_mute(idx, vol <= 0.0)


## Picks the layer for the current threat level (pure, unit-tested).
static func pick_state(chase: bool, suspicion: bool) -> String:
	if chase:
		return "chase"
	if suspicion:
		return "suspicion"
	return "stealth"


func set_state(new_state: String) -> void:
	if new_state == state:
		return
	var starting := state == ""
	state = new_state
	if starting:
		for p: AudioStreamPlayer in _players.values():
			p.play()
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	for name: String in _players:
		var target := 0.0 if name == new_state else SILENT_DB
		_tween.tween_property(_players[name], "volume_db", target, FADE_TIME if not starting else 0.3)


func stop(fade: float = 0.6) -> void:
	if state == "":
		return
	state = ""
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	for p: AudioStreamPlayer in _players.values():
		_tween.tween_property(p, "volume_db", SILENT_DB, fade)
	_tween.chain().tween_callback(func() -> void:
		if state == "":
			for p: AudioStreamPlayer in _players.values():
				p.stop())
