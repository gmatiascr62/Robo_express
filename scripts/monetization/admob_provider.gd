class_name AdMobProvider
extends AdProvider
## Google AdMob through the Poing Studios Android plugin (MIT), which exposes
## Godot singletons. Flow: UMP consent -> MobileAds.initialize -> load ads.
## Only active on Android builds that include the plugin (see docs/ANUNCIOS.md).
##
## Consent statuses (UMP): 0 unknown, 1 not required, 2 required, 3 obtained.
## If consent is required and was not given (form failed or not shown), no ads
## are requested at all. If the user declines inside the form, UMP stores that
## choice and the SDK only serves limited (non-personalized) ads.

const S_ADMOB := "PoingGodotAdMob"
const S_REWARDED := "PoingGodotAdMobRewardedAd"
const S_INTERSTITIAL := "PoingGodotAdMobInterstitialAd"
const S_CONSENT := "PoingGodotAdMobConsentInformation"
const S_UMP := "PoingGodotAdMobUserMessagingPlatform"
const STATUS_REQUIRED := 2
const RETRY_SECONDS := [10.0, 30.0, 60.0, 120.0]
## Google's public test units. Used whenever "use_test_ads" is true, whatever
## the configured unit ids say, so a real id can never be hit by mistake.
const TEST_UNITS := {
	"rewarded": "ca-app-pub-3940256099942544/5224354917",
	"interstitial": "ca-app-pub-3940256099942544/1033173712",
}

var _admob: Object
var _rewarded: Object
var _interstitial: Object
var _consent: Object
var _ump: Object
var _rewarded_uid := -1
var _interstitial_uid := -1
var _rewarded_ready := false
var _interstitial_ready := false
var _initialized := false
var _retries := {"rewarded": 0, "interstitial": 0}


static func is_available() -> bool:
	return OS.get_name() == "Android" and Engine.has_singleton(S_ADMOB) \
		and Engine.has_singleton(S_REWARDED) and Engine.has_singleton(S_INTERSTITIAL)


func provider_name() -> String:
	return "admob"


func start(p_config: Dictionary) -> void:
	super.start(p_config)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_admob = Engine.get_singleton(S_ADMOB)
	_rewarded = Engine.get_singleton(S_REWARDED)
	_interstitial = Engine.get_singleton(S_INTERSTITIAL)
	_admob.connect("on_initialization_complete", _on_initialized)
	_rewarded.connect("on_rewarded_ad_loaded", func(_uid: int) -> void:
		_rewarded_ready = true
		_retries["rewarded"] = 0
		log_event.emit("loaded", "rewarded")
		rewarded_loaded.emit())
	_rewarded.connect("on_rewarded_ad_failed_to_load", func(_uid: int, err: Dictionary) -> void:
		_rewarded_ready = false
		log_event.emit("load_error", "rewarded %s" % str(err))
		rewarded_failed.emit(str(err.get("message", "load failed")))
		_retry("rewarded"))
	_rewarded.connect("on_rewarded_ad_impression", func(_uid: int) -> void:
		log_event.emit("impression", "rewarded"))
	_rewarded.connect("on_rewarded_ad_user_earned_reward", func(_uid: int, _reward: Dictionary) -> void:
		log_event.emit("reward", "rewarded")
		rewarded_earned.emit())
	_rewarded.connect("on_rewarded_ad_dismissed_full_screen_content", func(_uid: int) -> void:
		rewarded_closed.emit()
		_load_rewarded())
	_rewarded.connect("on_rewarded_ad_failed_to_show_full_screen_content", func(_uid: int, err: Dictionary) -> void:
		log_event.emit("show_error", "rewarded %s" % str(err))
		rewarded_failed.emit(str(err.get("message", "show failed")))
		_load_rewarded())
	_interstitial.connect("on_interstitial_ad_loaded", func(_uid: int) -> void:
		_interstitial_ready = true
		_retries["interstitial"] = 0
		log_event.emit("loaded", "interstitial")
		interstitial_loaded.emit())
	_interstitial.connect("on_interstitial_ad_failed_to_load", func(_uid: int, err: Dictionary) -> void:
		_interstitial_ready = false
		log_event.emit("load_error", "interstitial %s" % str(err))
		interstitial_failed.emit(str(err.get("message", "load failed")))
		_retry("interstitial"))
	_interstitial.connect("on_interstitial_ad_showed_full_screen_content", func(_uid: int) -> void:
		interstitial_shown.emit())
	_interstitial.connect("on_interstitial_ad_impression", func(_uid: int) -> void:
		log_event.emit("impression", "interstitial"))
	_interstitial.connect("on_interstitial_ad_dismissed_full_screen_content", func(_uid: int) -> void:
		interstitial_closed.emit()
		_load_interstitial())
	_interstitial.connect("on_interstitial_ad_failed_to_show_full_screen_content", func(_uid: int, err: Dictionary) -> void:
		log_event.emit("show_error", "interstitial %s" % str(err))
		interstitial_failed.emit(str(err.get("message", "show failed")))
		_load_interstitial())
	if Engine.has_singleton(S_CONSENT) and Engine.has_singleton(S_UMP):
		_consent = Engine.get_singleton(S_CONSENT)
		_ump = Engine.get_singleton(S_UMP)
		_consent.connect("on_consent_info_updated_success", _on_consent_updated)
		_consent.connect("on_consent_info_updated_failure", func(err: Dictionary) -> void:
			log_event.emit("consent_error", str(err))
			_after_consent())
		_ump.connect("on_consent_form_load_success_listener", func(uid: int) -> void:
			_ump.show(uid))
		_ump.connect("on_consent_form_load_failure_listener", func(err: Dictionary) -> void:
			log_event.emit("consent_form_error", str(err))
			_after_consent())
		_ump.connect("on_consent_form_dismissed", func(_uid: int, _err: Dictionary) -> void:
			log_event.emit("consent_form_closed", "status %d" % _consent.get_consent_status())
			_after_consent())
		log_event.emit("consent_request", "")
		_consent.update({"tag_for_under_age_of_consent": false})
	else:
		log_event.emit("consent_unavailable", "")
		_after_consent()


func _on_consent_updated() -> void:
	var status: int = _consent.get_consent_status()
	log_event.emit("consent_status", str(status))
	if status == STATUS_REQUIRED and _consent.get_is_consent_form_available():
		_ump.load_consent_form()
	else:
		_after_consent()


func _after_consent() -> void:
	if _initialized:
		return
	if _consent and _consent.get_consent_status() == STATUS_REQUIRED:
		# Consent is required and not obtained: do not request ads.
		log_event.emit("no_ads", "consent required but not obtained")
		return
	_initialized = true
	var devices := PackedStringArray(config.get("test_device_ids", []))
	_admob.set_request_configuration({
		"max_ad_content_rating": String(config.get("max_ad_content_rating", "PG")),
		"tag_for_child_directed_treatment": -1,
		"tag_for_under_age_of_consent": -1,
	}, devices)
	log_event.emit("initialize", "")
	_admob.initialize()


func _on_initialized(_status: Dictionary) -> void:
	log_event.emit("initialized", "")
	_rewarded_uid = _rewarded.create()
	_interstitial_uid = _interstitial.create()
	_load_rewarded()
	_load_interstitial()


func _request() -> Dictionary:
	return {"google_request_agent": "", "mediation_extras": {}, "extras": {}}


func _unit(kind: String) -> String:
	return unit_for(config, kind)


static func unit_for(cfg: Dictionary, kind: String) -> String:
	if bool(cfg.get("use_test_ads", true)):
		return String(TEST_UNITS.get(kind, ""))
	return String(cfg.get("android", {}).get(kind + "_unit_id", ""))


func _load_rewarded() -> void:
	_rewarded_ready = false
	if _rewarded_uid < 0 or _unit("rewarded") == "":
		return
	log_event.emit("load_request", "rewarded")
	_rewarded.load(_unit("rewarded"), _request(), PackedStringArray(), _rewarded_uid)


func _load_interstitial() -> void:
	_interstitial_ready = false
	if _interstitial_uid < 0 or _unit("interstitial") == "":
		return
	log_event.emit("load_request", "interstitial")
	_interstitial.load(_unit("interstitial"), _request(), PackedStringArray(), _interstitial_uid)


func _retry(kind: String) -> void:
	var n: int = _retries[kind]
	_retries[kind] = n + 1
	await get_tree().create_timer(RETRY_SECONDS[mini(n, RETRY_SECONDS.size() - 1)], true, false, true).timeout
	if kind == "rewarded":
		_load_rewarded()
	else:
		_load_interstitial()


func is_rewarded_ready() -> bool:
	return _rewarded_ready


func is_interstitial_ready() -> bool:
	return _interstitial_ready


func show_rewarded() -> bool:
	if not _rewarded_ready:
		return false
	_rewarded_ready = false
	log_event.emit("show", "rewarded")
	_rewarded.show(_rewarded_uid)
	return true


func show_interstitial() -> bool:
	if not _interstitial_ready:
		return false
	_interstitial_ready = false
	log_event.emit("show", "interstitial")
	_interstitial.show(_interstitial_uid)
	return true


func can_change_consent() -> bool:
	return _consent != null and _consent.get_is_consent_form_available()


## Re-opens the UMP consent form so the user can change their choice.
func change_consent() -> void:
	if not can_change_consent():
		return
	_ump.load_consent_form()
