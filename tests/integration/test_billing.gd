extends RefCounted
## "Quitar anuncios" outside Android: Google Play Billing does not exist here,
## so the purchase must stay hidden and nothing may ever mark it as bought.

var r


func _offer_in(screen: Control) -> RemoveAdsOffer:
	for n in screen.find_children("*", "VBoxContainer", true, false):
		if n is RemoveAdsOffer:
			return n
	return null


func test_billing_unavailable_without_google_play() -> void:
	GameState.data = SaveSchema.default_data()
	r.check(not Billing.is_available(), "no Play Billing on desktop or in tests")
	r.eq(Billing.price_text(), "", "no price without Google Play")
	Billing.buy()
	r.check(not Billing.owns_remove_ads(), "buy() does nothing without Google Play")
	var results := []
	var cb := func(kind: String) -> void: results.append(kind)
	Billing.purchase_result.connect(cb)
	Billing.restore()
	Billing.purchase_result.disconnect(cb)
	r.eq(results, ["error"], "restore reports an error instead of guessing")
	r.check(not Billing.owns_remove_ads(), "restore never marks anything as bought")
	r.check(not bool(SaveManager.load_data()["ads"]["remove_ads_owned"]), "nothing saved as bought")


func test_offer_hidden_in_shop_and_settings() -> void:
	GameState.data = SaveSchema.default_data()
	for path: String in ["res://scenes/ui/shop.tscn", "res://scenes/ui/settings.tscn"]:
		var screen: Control = load(path).instantiate()
		r.add_child(screen)
		await r.get_tree().process_frame
		var offer := _offer_in(screen)
		r.check(offer != null, "%s has the remove-ads offer" % path.get_file())
		if offer:
			r.check(not offer.visible, "%s hides it while Billing is unavailable" % path.get_file())
		screen.queue_free()
		await r.get_tree().process_frame


func test_owned_purchase_survives_reset_and_blocks_interstitials() -> void:
	# Fixture: the flag as Billing would leave it after Google Play confirmed a
	# purchase (no purchase flow is run or simulated here).
	GameState.data = SaveSchema.default_data()
	GameState.data["ads"]["remove_ads_owned"] = true
	GameState.data["tutorial"]["completed"] = true
	GameState.data["stats"]["missions_finished"] = 20
	GameState.data["ads"]["missions_since_interstitial"] = 10
	r.eq(AdManager.interstitial_block_reason(), "remove_ads", "no interstitials once owned")
	GameState.reset_progress()
	r.check(Billing.owns_remove_ads(), "erasing progress keeps the Google Play purchase")
	r.eq(GameState.money(), 0, "but progress is erased")
	GameState.data = SaveSchema.default_data()
	GameState.save()
