extends Node
## AdManager: the only entry point the game uses for advertising.
## Picks a provider (AdMob on Android with the plugin, a simulator on desktop
## debug builds, or none), enforces AdPolicy limits and grants rewards only
## when the provider confirms the reward was earned.
## Disable ads for development with data/ads.json "enabled": false, the
## command-line argument --no-ads, or the environment variable ROBO_NO_ADS=1.

signal rewarded_availability_changed
signal event_logged(kind: String, info: String)

const CONFIG_PATH := "res://data/ads.json"
const MAX_LOG := 60

var config: Dictionary = {}
var provider: AdProvider
var session_interstitials := 0
var last_rewarded_unix := 0
var events: Array[String] = []

var _request: Dictionary = {}       # active rewarded request
var _interstitial_done := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	config = GameData.load_json(CONFIG_PATH)
	set_provider(_pick_provider())


func _pick_provider() -> AdProvider:
	if not ads_enabled():
		return AdProvider.new()
	if AdMobProvider.is_available():
		return AdMobProvider.new()
	if OS.is_debug_build() and bool(config.get("simulate_on_desktop", true)):
		return MockAdProvider.new()
	return AdProvider.new()


func ads_enabled() -> bool:
	if not bool(config.get("enabled", true)):
		return false
	if OS.get_cmdline_user_args().has("--no-ads") or OS.get_cmdline_args().has("--no-ads"):
		return false
	return OS.get_environment("ROBO_NO_ADS") == ""


## Replaces the backend (also used by tests).
func set_provider(p: AdProvider) -> void:
	if provider:
		provider.queue_free()
	provider = p
	provider.name = "Provider"
	add_child(provider)
	provider.log_event.connect(log_event)
	provider.rewarded_loaded.connect(func() -> void: rewarded_availability_changed.emit())
	provider.rewarded_earned.connect(_on_rewarded_earned)
	provider.rewarded_closed.connect(_on_rewarded_closed)
	provider.rewarded_failed.connect(_on_rewarded_failed)
	provider.interstitial_shown.connect(_on_interstitial_shown)
	provider.interstitial_closed.connect(_on_interstitial_finished)
	provider.interstitial_failed.connect(func(_r: String) -> void: _on_interstitial_finished())
	provider.start(config)
	log_event("provider", provider.provider_name())


func log_event(kind: String, info: String = "") -> void:
	var line := "[%s] %s %s" % [Time.get_time_string_from_system(), kind, info]
	events.append(line)
	if events.size() > MAX_LOG:
		events.pop_front()
	if OS.is_debug_build():
		print("AdManager ", line)
	event_logged.emit(kind, info)


# --- Rewarded ------------------------------------------------------------------

func today() -> String:
	return Time.get_date_string_from_system()


func rewarded_per_day() -> int:
	return int(config.get("rewarded", {}).get("per_day", 3))


func rewarded_remaining_today() -> int:
	return AdPolicy.rewarded_remaining(GameState.data["ads"], today(), rewarded_per_day())


## Money a rewarded ad gives, by neighborhood.
func reward_for(neighborhood_id: String) -> int:
	return int(GameData.get_neighborhood(neighborhood_id).get("ad_reward", 0))


## Rewarded ads are never offered while a mission is being played.
func _in_gameplay() -> bool:
	var scene := get_tree().current_scene
	return scene is MissionController and (scene as MissionController).phase != MissionController.Phase.FINISHED


func can_offer_rewarded() -> bool:
	return provider.is_rewarded_ready() and rewarded_remaining_today() > 0 \
		and _request.is_empty() and not _in_gameplay()


## Shows a rewarded ad. `on_done(granted: bool, amount: int)` is always called
## once. Money is added only if the provider confirms the reward.
func show_rewarded(placement: String, amount: int, on_done: Callable) -> void:
	if not can_offer_rewarded():
		on_done.call(false, 0)
		return
	_request = {"placement": placement, "amount": amount, "granted": false, "done": on_done}
	log_event("rewarded_show", placement)
	if not provider.show_rewarded():
		_finish_rewarded()


func _on_rewarded_earned() -> void:
	if _request.is_empty() or _request["granted"]:
		log_event("reward_ignored", "no active request or already granted")
		return
	if not AdPolicy.register_reward(GameState.data["ads"], today(), rewarded_per_day()):
		log_event("reward_ignored", "daily limit")
		return
	_request["granted"] = true
	GameState.data["money"] = int(GameState.data["money"]) + int(_request["amount"])
	last_rewarded_unix = int(Time.get_unix_time_from_system())
	GameState.save()
	log_event("reward_granted", "%s +%d" % [_request["placement"], _request["amount"]])


func _on_rewarded_closed() -> void:
	# Some SDKs report the reward right after closing: give it a moment.
	if _request.is_empty():
		return
	var req := _request
	await get_tree().create_timer(0.4, true, false, true).timeout
	if _request == req:
		_finish_rewarded()


func _on_rewarded_failed(reason: String) -> void:
	log_event("rewarded_failed", reason)
	if not _request.is_empty() and not _request["granted"]:
		_finish_rewarded()


func _finish_rewarded() -> void:
	var req := _request
	_request = {}
	rewarded_availability_changed.emit()
	if not req.is_empty():
		(req["done"] as Callable).call(bool(req["granted"]), int(req["amount"]) if req["granted"] else 0)


# --- Interstitial ------------------------------------------------------------------

## Call once per finished mission (escape, capture or time out).
func on_mission_finished() -> void:
	AdPolicy.record_mission_finished(GameState.data["ads"])


func interstitial_block_reason() -> String:
	var ctx := {
		"tutorial_done": bool(GameState.data["tutorial"]["completed"]),
		"missions_finished": int(GameState.data["stats"]["missions_finished"]),
		"session_count": session_interstitials,
		"session_seconds": Time.get_ticks_msec() / 1000.0,
		"now": int(Time.get_unix_time_from_system()),
		"last_rewarded_unix": last_rewarded_unix,
	}
	var reason := AdPolicy.interstitial_block_reason(GameState.data["ads"], ctx, config.get("interstitial", {}))
	if reason == "" and _in_gameplay():
		reason = "gameplay"
	if reason == "" and not provider.is_interstitial_ready():
		reason = "not_loaded"
	return reason


## Called at natural breaks (leaving the results screen). Shows an
## interstitial only if every rule allows it and one is already loaded;
## otherwise `then` runs right away. Navigation never waits for a load.
func maybe_show_interstitial(then: Callable) -> void:
	var reason := interstitial_block_reason()
	if reason != "" or _interstitial_done.is_valid():
		if reason != "":
			log_event("interstitial_skipped", reason)
		then.call()
		return
	_interstitial_done = then
	if not provider.show_interstitial():
		_on_interstitial_finished()


func _on_interstitial_shown() -> void:
	session_interstitials += 1
	AdPolicy.record_interstitial_shown(GameState.data["ads"], int(Time.get_unix_time_from_system()))
	GameState.save()
	log_event("interstitial_shown", "session %d" % session_interstitials)


func _on_interstitial_finished() -> void:
	var then := _interstitial_done
	_interstitial_done = Callable()
	if then.is_valid():
		then.call()


# --- Consent -----------------------------------------------------------------------

func can_change_consent() -> bool:
	return provider.can_change_consent()


func change_consent() -> void:
	provider.change_consent()
