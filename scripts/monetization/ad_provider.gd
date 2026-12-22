class_name AdProvider
extends Node
## Interface between AdManager and an ad backend (AdMob on Android, a
## simulator on desktop, or nothing). The game never talks to a backend
## directly. Implementations emit these signals; AdManager decides what they
## mean for the player.

signal rewarded_loaded
signal rewarded_failed(reason: String)
## The SDK confirmed the user earned the reward. The ONLY trigger for rewards.
signal rewarded_earned
signal rewarded_closed
signal interstitial_loaded
signal interstitial_failed(reason: String)
signal interstitial_shown
signal interstitial_closed
signal log_event(kind: String, info: String)

var config: Dictionary = {}


func provider_name() -> String:
	return "none"


func start(p_config: Dictionary) -> void:
	config = p_config


func is_rewarded_ready() -> bool:
	return false


func show_rewarded() -> bool:
	return false


func is_interstitial_ready() -> bool:
	return false


func show_interstitial() -> bool:
	return false


## True when the user can (re)open the ad consent form (UMP).
func can_change_consent() -> bool:
	return false


func change_consent() -> void:
	pass
