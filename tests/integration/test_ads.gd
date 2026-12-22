extends RefCounted
## Phase 4: AdManager with the simulated provider (no SDK).

const MISSION_SCENE := preload("res://scenes/mission/mission.tscn")

var r
var mock: MockAdProvider


func _setup(auto: String) -> void:
	GameState.data = SaveSchema.default_data()
	mock = MockAdProvider.new()
	mock.load_delay = 0.0
	mock.auto = auto
	AdManager.set_provider(mock)
	AdManager.last_rewarded_unix = 0
	AdManager.session_interstitials = 0
	await r.get_tree().process_frame
	await r.get_tree().process_frame


func _show_rewarded(amount: int) -> Array:
	var result := []
	AdManager.show_rewarded("test", amount, func(granted: bool, got: int) -> void:
		result.append([granted, got]))
	for i in 60:
		if not result.is_empty():
			break
		await r.get_tree().process_frame
	return result


func test_reward_only_when_earned() -> void:
	await _setup("complete")
	r.check(AdManager.can_offer_rewarded(), "rewarded ad offered")
	var res := await _show_rewarded(250)
	r.eq(res, [[true, 250]], "completed ad grants the reward once")
	r.eq(GameState.money(), 250, "money added")
	r.eq(SaveManager.load_data()["money"], 250, "and saved right away")
	r.eq(AdManager.rewarded_remaining_today(), 2, "two left today")

	mock.auto = "skip"
	await r.get_tree().process_frame
	res = await _show_rewarded(250)
	r.eq(res, [[false, 0]], "closing early gives nothing")
	r.eq(GameState.money(), 250, "money unchanged")
	r.eq(AdManager.rewarded_remaining_today(), 2, "an unfinished ad does not use the daily quota")

	mock.auto = "fail"
	await r.get_tree().process_frame
	res = await _show_rewarded(250)
	r.eq(res, [[false, 0]], "failure to show gives nothing and the game continues")
	r.eq(GameState.money(), 250, "money unchanged after failure")


func test_repeated_signals_do_not_duplicate_rewards() -> void:
	await _setup("complete")
	# A stray "earned" signal with no ad on screen is ignored.
	mock.rewarded_earned.emit()
	r.eq(GameState.money(), 0, "earned without an active ad is ignored")
	# Duplicate earned signals during one ad pay once.
	mock.auto = "manual"
	await r.get_tree().process_frame
	var done := []
	AdManager.show_rewarded("test", 500, func(g: bool, got: int) -> void: done.append([g, got]))
	mock._close_overlay()
	mock.rewarded_earned.emit()
	mock.rewarded_earned.emit()
	mock.rewarded_earned.emit()
	mock.rewarded_closed.emit()
	for i in 40:
		await r.get_tree().process_frame
	r.eq(GameState.money(), 500, "three earned signals pay once")
	r.eq(done, [[true, 500]], "callback runs once")
	r.eq(AdManager.rewarded_remaining_today(), 2, "one quota used")


func test_daily_limit_and_no_rewarded_during_gameplay() -> void:
	await _setup("complete")
	for i in 3:
		await _show_rewarded(100)
		await r.get_tree().process_frame
	r.eq(GameState.money(), 300, "three rewards")
	r.check(not AdManager.can_offer_rewarded(), "no fourth rewarded ad today")
	var res := await _show_rewarded(100)
	r.eq(res, [[false, 0]], "a forced fourth request is refused")
	r.eq(GameState.money(), 300, "still three rewards")

	await _setup("complete")
	var m: MissionController = MISSION_SCENE.instantiate()
	m.mission_id = "m01"
	m.seed_value = 2
	r.get_tree().root.add_child(m)
	r.get_tree().current_scene = m
	while m.phase != MissionController.Phase.PLAYING:
		await r.get_tree().physics_frame
	r.check(not AdManager.can_offer_rewarded(), "no rewarded ads while playing a mission")
	m.phase = MissionController.Phase.FINISHED
	r.check(AdManager.can_offer_rewarded(), "offered again on the results screen")
	r.get_tree().current_scene = null
	r.get_tree().paused = false
	m.queue_free()
	await r.get_tree().process_frame


func test_interstitial_rules_in_manager() -> void:
	await _setup("complete")
	AdManager.config["interstitial"]["min_session_seconds"] = 0
	var calls := [0]
	var then := func() -> void: calls[0] += 1
	# Fresh install: tutorial not done, first missions -> skipped, continues at once.
	AdManager.maybe_show_interstitial(then)
	r.eq(calls[0], 1, "navigation continues immediately when blocked")
	r.eq(AdManager.session_interstitials, 0, "nothing shown on a fresh install")
	GameState.data["tutorial"]["completed"] = true
	GameState.data["stats"]["missions_finished"] = 4
	for i in 3:
		AdManager.on_mission_finished()
	r.eq(AdManager.interstitial_block_reason(), "", "allowed after the fourth mission")
	AdManager.maybe_show_interstitial(then)
	for i in 10:
		await r.get_tree().process_frame
	r.eq(calls[0], 2, "continues after the ad closes")
	r.eq(AdManager.session_interstitials, 1, "one shown")
	r.eq(GameState.data["ads"]["missions_since_interstitial"], 0, "counter reset")
	AdManager.maybe_show_interstitial(then)
	r.eq(calls[0], 3, "next transition continues without an ad")
	r.eq(AdManager.session_interstitials, 1, "still one: frequency limit")
	# After a rewarded ad, no interstitial even if everything else allows it.
	for i in 3:
		AdManager.on_mission_finished()
	GameState.data["ads"]["last_interstitial_unix"] = 0
	await _show_rewarded(100)
	r.eq(AdManager.interstitial_block_reason(), "after_rewarded", "never right after a rewarded ad")
	# Not loaded -> continue immediately.
	AdManager.last_rewarded_unix = 0
	mock._interstitial_ready = false
	r.eq(AdManager.interstitial_block_reason(), "not_loaded", "no ad loaded")
	AdManager.config["interstitial"]["min_session_seconds"] = 60


func test_ads_can_be_disabled() -> void:
	await _setup("complete")
	AdManager.set_provider(AdProvider.new())
	await r.get_tree().process_frame
	r.check(not AdManager.can_offer_rewarded(), "disabled provider offers nothing")
	var res := await _show_rewarded(100)
	r.eq(res, [[false, 0]], "and never rewards")
	# Restore the simulator for other suites.
	await _setup("complete")


func test_test_ads_flag_forces_google_test_units() -> void:
	var cfg := {"use_test_ads": true, "android": {"rewarded_unit_id": "ca-app-pub-0000000000000000/1111111111"}}
	r.check(AdMobProvider.unit_for(cfg, "rewarded") == "ca-app-pub-3940256099942544/5224354917",
		"use_test_ads ignora el id configurado (bonificado)")
	r.check(AdMobProvider.unit_for(cfg, "interstitial") == "ca-app-pub-3940256099942544/1033173712",
		"use_test_ads ignora el id configurado (intersticial)")
	cfg["use_test_ads"] = false
	r.check(AdMobProvider.unit_for(cfg, "rewarded") == "ca-app-pub-0000000000000000/1111111111",
		"sin use_test_ads usa el id configurado")
	var shipped: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ads.json"))
	r.check(bool(shipped.get("use_test_ads", false)), "ads.json del repositorio usa anuncios de prueba")
	r.check(String(shipped["android"]["app_id"]).begins_with("ca-app-pub-3940256099942544"),
		"ads.json del repositorio solo tiene el App ID de prueba de Google")
