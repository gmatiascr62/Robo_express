class_name AlarmSystem
extends Node
## House alarm: lasts DURATION seconds and cannot be re-triggered until
## COOLDOWN seconds after it ends (avoids alarm spam).

signal started(at: Vector2)
signal ended

const DURATION := 10.0
const COOLDOWN := 12.0
const SIREN_INTERVAL := 0.45

var active := false
var time_left := 0.0
var cooldown_left := 0.0
var times_triggered := 0
var _siren := 0.0


## Returns true if the alarm actually started.
func trigger(at: Vector2) -> bool:
	if active or cooldown_left > 0.0:
		return false
	active = true
	time_left = DURATION
	times_triggered += 1
	_siren = 0.0
	started.emit(at)
	return true


func _physics_process(delta: float) -> void:
	if active:
		time_left -= delta
		_siren -= delta
		if _siren <= 0.0:
			_siren = SIREN_INTERVAL
			Sfx.play("siren", -4.0)
		if time_left <= 0.0:
			active = false
			cooldown_left = COOLDOWN
			ended.emit()
	elif cooldown_left > 0.0:
		cooldown_left -= delta
