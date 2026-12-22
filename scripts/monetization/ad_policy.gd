class_name AdPolicy
extends RefCounted
## Pure advertising rules (no nodes, unit-tested). They work on the "ads"
## section of the save plus a few session values, and only ever *limit* ads:
## passing every rule allows an ad, it never forces one.


## Rewarded ads still available today (local calendar day, persisted).
static func rewarded_remaining(ads: Dictionary, today: String, per_day: int) -> int:
	if String(ads.get("rewarded_day", "")) != today:
		return per_day
	return maxi(0, per_day - int(ads.get("rewarded_count", 0)))


## Records one granted reward for `today`. Returns false (and changes nothing)
## when the daily limit is already reached.
static func register_reward(ads: Dictionary, today: String, per_day: int) -> bool:
	if rewarded_remaining(ads, today, per_day) <= 0:
		return false
	if String(ads.get("rewarded_day", "")) != today:
		ads["rewarded_day"] = today
		ads["rewarded_count"] = 0
	ads["rewarded_count"] = int(ads["rewarded_count"]) + 1
	return true


## Why an interstitial cannot be shown now ("" = allowed).
## ctx keys: tutorial_done, missions_finished, session_count, session_seconds,
## now, last_rewarded_unix.
static func interstitial_block_reason(ads: Dictionary, ctx: Dictionary, cfg: Dictionary) -> String:
	if bool(ads.get("remove_ads_owned", false)):
		return "remove_ads"
	if not bool(ctx.get("tutorial_done", false)):
		return "tutorial"
	if int(ctx.get("missions_finished", 0)) <= int(cfg.get("first_free_missions", 3)):
		return "first_missions"
	if int(ads.get("missions_since_interstitial", 0)) < int(cfg.get("every_n_missions", 3)):
		return "frequency"
	var now := int(ctx.get("now", 0))
	var last := int(ads.get("last_interstitial_unix", 0))
	if last > 0 and now - last < int(cfg.get("min_gap_seconds", 300)):
		return "gap"
	if int(ctx.get("session_count", 0)) >= int(cfg.get("max_per_session", 4)):
		return "session_cap"
	if float(ctx.get("session_seconds", 0.0)) < float(cfg.get("min_session_seconds", 60)):
		return "app_just_opened"
	var last_rewarded := int(ctx.get("last_rewarded_unix", 0))
	if last_rewarded > 0 and now - last_rewarded < int(cfg.get("after_rewarded_seconds", 300)):
		return "after_rewarded"
	return ""


static func record_mission_finished(ads: Dictionary) -> void:
	ads["missions_since_interstitial"] = int(ads.get("missions_since_interstitial", 0)) + 1


static func record_interstitial_shown(ads: Dictionary, now: int) -> void:
	ads["missions_since_interstitial"] = 0
	ads["last_interstitial_unix"] = now
