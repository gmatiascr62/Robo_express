class_name EventDirector
extends Node
## Random mission events (0-2 per mission depending on difficulty).
## Rules: at most one active at a time, at least MIN_GAP seconds between
## event starts, nothing in the first FIRST_SAFE seconds, nothing in the last
## END_MARGIN seconds. Effects are applied by MissionController.

signal event_started(type: String)
signal event_ended(type: String)

const FIRST_SAFE := 10.0
const MIN_GAP := 20.0
const END_MARGIN := 15.0
const DURATIONS := {
	"phone": 6.0,
	"power_cut": 8.0,
	"visitor": 8.0,
	"alarm_clock": 5.0,
	"owner_relocate": 1.0,
}

var schedule: Array = []  # [{time, type}]
var active := ""
var active_left := 0.0
var elapsed := 0.0
var history: Array = []   # [{time, type}] started events
var running := false


## Plans `count` start times inside the mission (pure, unit-tested).
static func plan(count: int, time_limit: float, rng: RandomNumberGenerator) -> Array:
	var times: Array = []
	var first := FIRST_SAFE
	var last := time_limit - END_MARGIN
	var max_fit := int(floor((last - first) / MIN_GAP)) + 1 if last >= first else 0
	count = mini(count, max_fit)
	if count <= 0:
		return times
	# Spread the slack randomly between the gaps.
	var slack := (last - first) - MIN_GAP * (count - 1)
	var cuts: Array = []
	for i in count:
		cuts.append(rng.randf() * slack)
	cuts.sort()
	for i in count:
		times.append(first + cuts[i] + MIN_GAP * i)
	return times


func setup(config: Dictionary, time_limit: float, rng: RandomNumberGenerator) -> void:
	var range: Array = config.get("count", [0, 0])
	var pool: Array = config.get("pool", [])
	var count := rng.randi_range(int(range[0]), int(range[-1])) if not pool.is_empty() else 0
	schedule.clear()
	for t: float in plan(count, time_limit, rng):
		schedule.append({"time": t, "type": pool[rng.randi() % pool.size()]})
	running = true


func _physics_process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if active != "":
		active_left -= delta
		if active_left <= 0.0:
			var t := active
			active = ""
			event_ended.emit(t)
		return
	if not schedule.is_empty() and elapsed >= float(schedule[0]["time"]):
		var last_start: float = history[-1]["time"] if not history.is_empty() else -INF
		if elapsed - last_start < MIN_GAP:
			return
		var ev: Dictionary = schedule.pop_front()
		active = ev["type"]
		active_left = DURATIONS.get(active, 5.0)
		history.append({"time": elapsed, "type": active})
		event_started.emit(active)


func stop() -> void:
	running = false
