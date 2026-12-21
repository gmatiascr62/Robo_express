extends RefCounted

var r


func test_event_plan_rules() -> void:
	var rng := RandomNumberGenerator.new()
	for seed_value in 200:
		rng.seed = seed_value
		var limit := rng.randf_range(60.0, 180.0)
		var count := rng.randi_range(0, 2)
		var times := EventDirector.plan(count, limit, rng)
		r.check(times.size() <= count, "never more events than requested")
		for i in times.size():
			r.check(times[i] >= EventDirector.FIRST_SAFE, "no event in the first 10 s")
			r.check(times[i] <= limit - EventDirector.END_MARGIN, "no event right at the end")
			if i > 0:
				r.check(times[i] - times[i - 1] >= EventDirector.MIN_GAP - 0.001, "at least 20 s apart")
	r.eq(EventDirector.plan(2, 60.0, rng).size(), 2, "two events fit in 60 s")
	r.eq(EventDirector.plan(2, 20.0, rng).size(), 0, "none fit in a tiny mission")


func test_music_priority() -> void:
	r.eq(Music.pick_state(true, true), "chase", "chase wins")
	r.eq(Music.pick_state(false, true), "suspicion", "then suspicion")
	r.eq(Music.pick_state(false, false), "stealth", "default stealth")


func test_new_objective_types() -> void:
	var t := ObjectiveTracker.new({"main": {"type": "steal_item", "item": "x"},
		"secondary": [{"type": "no_alarm"}, {"type": "hide_undetected"}]})
	var inv := Inventory.new(10)
	r.eq(t.secondary_results(inv), [true, false], "no alarm yet, not hidden yet")
	t.hid_undetected = true
	t.alarm_triggered = true
	r.eq(t.secondary_results(inv), [false, true], "alarm fails, hiding succeeds")
	r.check(t.is_failed(t.secondary[0]), "alarm objective reported failed")
	var d := ObjectiveTracker.new({"main": {}, "secondary": [{"type": "dog_silent"}, {"type": "not_caught"}]})
	d.dog_barked = true
	r.check(not d.secondary_results(inv)[0], "barking fails dog_silent")
