extends RefCounted
## Phase 4: advertising limits (pure rules).

var r
var cfg := {"first_free_missions": 3, "every_n_missions": 3, "min_gap_seconds": 300,
	"max_per_session": 4, "min_session_seconds": 60, "after_rewarded_seconds": 300}


func _ctx(overrides: Dictionary = {}) -> Dictionary:
	var c := {"tutorial_done": true, "missions_finished": 10, "session_count": 0,
		"session_seconds": 600.0, "now": 1_000_000, "last_rewarded_unix": 0}
	c.merge(overrides, true)
	return c


func _ads(overrides: Dictionary = {}) -> Dictionary:
	var a: Dictionary = SaveSchema.default_data()["ads"]
	a["missions_since_interstitial"] = 3
	a.merge(overrides, true)
	return a


func test_rewarded_daily_limit() -> void:
	var ads: Dictionary = SaveSchema.default_data()["ads"]
	r.eq(AdPolicy.rewarded_remaining(ads, "2026-12-21", 3), 3, "three per day")
	for i in 3:
		r.check(AdPolicy.register_reward(ads, "2026-12-21", 3), "reward %d accepted" % (i + 1))
	r.eq(AdPolicy.rewarded_remaining(ads, "2026-12-21", 3), 0, "none left today")
	r.check(not AdPolicy.register_reward(ads, "2026-12-21", 3), "fourth reward refused")
	r.eq(ads["rewarded_count"], 3, "count not increased past the limit")
	r.eq(AdPolicy.rewarded_remaining(ads, "2026-12-22", 3), 3, "resets the next day")
	r.check(AdPolicy.register_reward(ads, "2026-12-22", 3), "new day accepted")
	r.eq(ads["rewarded_count"], 1, "counter restarted")


func test_interstitial_rules() -> void:
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx(), cfg), "", "allowed when every rule passes")
	r.eq(AdPolicy.interstitial_block_reason(_ads({"remove_ads_owned": true}), _ctx(), cfg), "remove_ads", "never after buying remove-ads")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"tutorial_done": false}), cfg), "tutorial", "never during the tutorial")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"missions_finished": 3}), cfg), "first_missions", "not in the first three missions")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"missions_finished": 4}), cfg), "", "allowed from the fourth")
	r.eq(AdPolicy.interstitial_block_reason(_ads({"missions_since_interstitial": 2}), _ctx(), cfg), "frequency", "at most one every three missions")
	r.eq(AdPolicy.interstitial_block_reason(_ads({"last_interstitial_unix": 1_000_000 - 299}), _ctx(), cfg), "gap", "five minutes apart")
	r.eq(AdPolicy.interstitial_block_reason(_ads({"last_interstitial_unix": 1_000_000 - 300}), _ctx(), cfg), "", "ok after five minutes")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"session_count": 4}), cfg), "session_cap", "max four per session")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"session_seconds": 20.0}), cfg), "app_just_opened", "not right after opening the game")
	r.eq(AdPolicy.interstitial_block_reason(_ads(), _ctx({"last_rewarded_unix": 1_000_000 - 30}), cfg), "after_rewarded", "never right after a rewarded ad")


func test_interstitial_counters() -> void:
	var ads: Dictionary = SaveSchema.default_data()["ads"]
	for i in 3:
		AdPolicy.record_mission_finished(ads)
	r.eq(ads["missions_since_interstitial"], 3, "missions counted")
	AdPolicy.record_interstitial_shown(ads, 5000)
	r.eq(ads["missions_since_interstitial"], 0, "reset after showing")
	r.eq(ads["last_interstitial_unix"], 5000, "time stored")
	r.eq(AdPolicy.interstitial_block_reason(ads, _ctx({"now": 5100}), cfg), "frequency", "next one needs three more missions")


func test_save_v1_migrates_ads_fields() -> void:
	var v1 := {"version": 1, "money": 300, "ads": {"rewarded_day": "2026-12-20", "rewarded_count": 2, "last_interstitial_unix": 0, "remove_ads_owned": false}}
	var m := SaveSchema.migrate(v1)
	r.eq(m["version"], 2, "migrated to v2")
	r.eq(m["ads"]["missions_since_interstitial"], 0, "new counter added")
	r.eq(m["ads"]["rewarded_count"], 2, "existing ad data kept")
	r.eq(m["money"], 300, "money kept")
