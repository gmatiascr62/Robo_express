extends RefCounted
## "Quitar anuncios": pure rules that read Google Play Billing responses.
## These are plain dictionaries shaped like the plugin's output (Utils.kt); no
## purchase is made or simulated and nothing touches the save.

var r


func _purchase(state: int, acknowledged: bool, ids: Array = ["remove_ads"], token: String = "tok") -> Dictionary:
	return {"product_ids": ids, "purchase_state": state, "is_acknowledged": acknowledged, "purchase_token": token}


func _response(purchases: Array, code: int = 0) -> Dictionary:
	return {"response_code": code, "debug_message": "", "purchases": purchases}


func test_only_purchased_and_acknowledged_counts() -> void:
	var P := PurchaseRules.STATE_PURCHASED
	r.check(PurchaseRules.owns_remove_ads(_response([_purchase(P, true)])), "purchased + acknowledged = owned")
	r.check(not PurchaseRules.owns_remove_ads(_response([_purchase(P, false)])), "not acknowledged yet = not owned")
	r.check(not PurchaseRules.owns_remove_ads(_response([_purchase(PurchaseRules.STATE_PENDING, false)])), "pending payment = not owned")
	r.check(not PurchaseRules.owns_remove_ads(_response([_purchase(0, true)])), "unknown state = not owned")
	r.check(not PurchaseRules.owns_remove_ads(_response([_purchase(P, true, ["otro_producto"])])), "another product = not owned")
	r.check(not PurchaseRules.owns_remove_ads(_response([_purchase(P, true)], 6)), "error response = not owned")
	r.check(not PurchaseRules.owns_remove_ads({}), "empty response = not owned")
	r.check(PurchaseRules.owns_remove_ads(_response([_purchase(P, true, PackedStringArray(["remove_ads"]))])), "product ids as PackedStringArray")


func test_query_result_restores_revokes_or_keeps() -> void:
	var P := PurchaseRules.STATE_PURCHASED
	r.eq(PurchaseRules.ownership_after_query(_response([_purchase(P, true)])), true, "owned purchase is restored")
	r.eq(PurchaseRules.ownership_after_query(_response([])), false, "successful query without it revokes (refund)")
	r.eq(PurchaseRules.ownership_after_query(_response([], 2)), null, "service unavailable changes nothing")
	r.eq(PurchaseRules.ownership_after_query(_response([], 12)), null, "network error changes nothing")


func test_acknowledge_only_new_purchases() -> void:
	var P := PurchaseRules.STATE_PURCHASED
	var res := _response([_purchase(P, false, ["remove_ads"], "a"), _purchase(P, true, ["remove_ads"], "b"),
		_purchase(PurchaseRules.STATE_PENDING, false, ["remove_ads"], "c"), _purchase(P, false, ["otro"], "d")])
	r.eq(PurchaseRules.tokens_to_acknowledge(res), PackedStringArray(["a"]), "only purchased, unacknowledged remove_ads")
	r.eq(PurchaseRules.tokens_to_acknowledge(_response([_purchase(P, false)], 6)), PackedStringArray(), "nothing on error")
	r.check(PurchaseRules.has_pending(res), "pending payment detected")
	r.check(not PurchaseRules.has_pending(_response([_purchase(P, true)])), "no pending payment")


func test_price_from_product_details() -> void:
	var details := {"response_code": 0, "product_details": [
		{"product_id": "remove_ads", "one_time_purchase_offer_details_list": [{"formatted_price": "US$ 1,99"}]}]}
	r.eq(PurchaseRules.price_text(details), "US$ 1,99", "Google Play's formatted price")
	r.eq(PurchaseRules.price_text({"response_code": 0, "product_details": []}), "", "product not found: no price")
	r.eq(PurchaseRules.price_text({"response_code": 3}), "", "billing unavailable: no price")
	var no_offer := {"response_code": 0, "product_details": [{"product_id": "remove_ads", "one_time_purchase_offer_details_list": null}]}
	r.eq(PurchaseRules.price_text(no_offer), "", "inactive product: no price")
