extends Node
## Placeholder sound effects synthesized at startup (no external assets,
## so there are no licensing concerns). Replace with final audio in Phase 5.

const RATE := 22050
const VOICES := 10

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	# Each sound: list of [start_hz, end_hz, seconds, volume].
	_streams["steal"] = _synth([[660, 990, 0.06, 0.5], [990, 1320, 0.08, 0.5]], "square")
	_streams["full"] = _synth([[220, 180, 0.15, 0.5]], "square")
	_streams["alert"] = _synth([[880, 880, 0.08, 0.6], [0, 0, 0.03, 0], [1175, 1175, 0.14, 0.6]], "square")
	_streams["suspicious"] = _synth([[440, 620, 0.18, 0.35]], "triangle")
	_streams["caught"] = _synth([[520, 120, 0.7, 0.6]], "saw")
	_streams["win"] = _synth([[523, 523, 0.1, 0.5], [659, 659, 0.1, 0.5], [784, 784, 0.1, 0.5], [1047, 1047, 0.3, 0.5]], "square")
	_streams["lose"] = _synth([[392, 392, 0.18, 0.5], [330, 330, 0.18, 0.5], [262, 200, 0.45, 0.5]], "triangle")
	_streams["warn"] = _synth([[1000, 1000, 0.07, 0.4]], "square")
	_streams["click"] = _synth([[1200, 900, 0.03, 0.3]], "triangle")
	_streams["drop"] = _synth([[300, 150, 0.12, 0.5]], "triangle")
	_streams["step"] = _synth([[140, 90, 0.04, 0.35]], "triangle")
	_streams["door"] = _synth([[180, 260, 0.09, 0.3], [260, 220, 0.06, 0.2]], "saw")
	_streams["hide"] = _synth([[500, 300, 0.08, 0.35], [300, 200, 0.08, 0.25]], "triangle")
	_streams["bark"] = _synth([[420, 700, 0.05, 0.6], [700, 380, 0.09, 0.6], [0, 0, 0.05, 0], [450, 720, 0.05, 0.6], [720, 400, 0.08, 0.6]], "saw")
	_streams["pinned"] = _synth([[300, 600, 0.1, 0.5], [600, 250, 0.25, 0.5]], "square")
	_streams["siren"] = _synth([[700, 1000, 0.22, 0.45], [1000, 700, 0.22, 0.45]], "square")
	_streams["phone"] = _synth([[1300, 1300, 0.05, 0.35], [1600, 1600, 0.05, 0.35], [1300, 1300, 0.05, 0.35], [1600, 1600, 0.05, 0.35], [1300, 1300, 0.05, 0.35]], "square")
	_streams["doorbell"] = _synth([[784, 784, 0.35, 0.45], [622, 622, 0.5, 0.45]], "triangle")
	_streams["alarm_clock"] = _synth([[1900, 1900, 0.06, 0.4], [0, 0, 0.04, 0], [1900, 1900, 0.06, 0.4], [0, 0, 0.04, 0], [1900, 1900, 0.06, 0.4]], "square")
	_streams["power_down"] = _synth([[600, 60, 0.6, 0.5]], "saw")
	_streams["camera"] = _synth([[1500, 1500, 0.04, 0.25]], "square")
	apply_volume()


func apply_volume() -> void:
	var idx := AudioServer.get_bus_index("SFX")
	var vol := GameState.sfx_volume()
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(vol, 0.0001)))
	AudioServer.set_bus_mute(idx, vol <= 0.0)


func play(sound: String, volume_db: float = 0.0) -> void:
	if not _streams.has(sound):
		push_warning("Sonido desconocido: %s" % sound)
		return
	for p in _players:
		if not p.playing:
			p.stream = _streams[sound]
			p.volume_db = volume_db
			p.play()
			return


func _synth(segments: Array, wave: String) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var phase := 0.0
	for seg: Array in segments:
		var n := int(seg[2] * RATE)
		for i in n:
			var t := float(i) / maxf(1.0, n - 1)
			var hz: float = lerpf(seg[0], seg[1], t)
			phase = fmod(phase + hz / RATE, 1.0)
			var v := 0.0
			match wave:
				"square":
					v = 1.0 if phase < 0.5 else -1.0
				"triangle":
					v = 4.0 * absf(phase - 0.5) - 1.0
				_:
					v = 2.0 * phase - 1.0
			var env := minf(1.0, i / (0.005 * RATE)) * (1.0 - 0.6 * t)
			samples.append(v * env * float(seg[3]) * 0.6)
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	return wav
