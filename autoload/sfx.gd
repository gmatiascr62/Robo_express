extends Node
## Sound effects: original sounds synthesized offline by tools/generate_sfx.py
## (no samples, no third-party audio). Sounds heard often have variants that
## are picked at random with a slight pitch change so they never repeat exactly.

const DIR := "res://assets/audio/sfx/"
const VOICES := 12
## name -> number of variants (0 = a single file named <name>.ogg).
const SOUNDS := {
	"step": 3, "steal": 3, "bark": 3, "bark_big": 3, "bark_low": 3,
	"full": 0, "alert": 0, "suspicious": 0, "caught": 0, "win": 0, "lose": 0, "warn": 0,
	"click": 0, "drop": 0, "door": 0, "hide": 0, "pinned": 0, "siren": 0, "phone": 0,
	"doorbell": 0, "alarm_clock": 0, "power_down": 0, "camera": 0,
}
## Sounds that get a small random pitch change on every play.
const JITTER := {"step": 0.08, "steal": 0.04, "bark": 0.06, "bark_big": 0.05, "bark_low": 0.05,
	"door": 0.06, "hide": 0.06, "drop": 0.05, "click": 0.03}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	for name: String in SOUNDS:
		var variants: Array[AudioStream] = []
		var n: int = SOUNDS[name]
		for i in maxi(1, n):
			var path := DIR + (name if n == 0 else "%s_%d" % [name, i + 1]) + ".ogg"
			var stream: AudioStream = load(path)
			if stream:
				variants.append(stream)
		_streams[name] = variants
	apply_volume()


func has_sound(sound: String) -> bool:
	return not (_streams.get(sound, []) as Array).is_empty()


func variant_count(sound: String) -> int:
	return (_streams.get(sound, []) as Array).size()


func apply_volume() -> void:
	var idx := AudioServer.get_bus_index("SFX")
	var vol := GameState.sfx_volume()
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(vol, 0.0001)))
	AudioServer.set_bus_mute(idx, vol <= 0.0)


func play(sound: String, volume_db: float = 0.0) -> void:
	var variants: Array = _streams.get(sound, [])
	if variants.is_empty():
		push_warning("Sonido desconocido: %s" % sound)
		return
	for p in _players:
		if not p.playing:
			p.stream = variants[_rng.randi() % variants.size()]
			p.volume_db = volume_db
			var j: float = JITTER.get(sound, 0.0)
			p.pitch_scale = 1.0 + _rng.randf_range(-j, j)
			p.play()
			return
