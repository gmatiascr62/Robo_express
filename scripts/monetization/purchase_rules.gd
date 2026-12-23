class_name PurchaseRules
extends RefCounted
## Pure rules for the one-time purchase "Quitar anuncios" (unit-tested, no
## nodes, no SDK). They read the dictionaries the Google Play Billing plugin
## returns (godot-google-play-billing 3.x, Utils.kt): each purchase has
## "product_ids", "purchase_state", "is_acknowledged" and "purchase_token".
##
## The purchase only counts when Google Play reports it as PURCHASED *and*
## acknowledged. A pending payment never counts.

const PRODUCT_ID := "remove_ads"
const RESPONSE_OK := 0
const RESPONSE_USER_CANCELED := 1
const RESPONSE_ITEM_ALREADY_OWNED := 7
const STATE_PURCHASED := 1
const STATE_PENDING := 2


static func is_ok(response: Dictionary) -> bool:
	return int(response.get("response_code", -999)) == RESPONSE_OK


static func _purchases(response: Dictionary) -> Array:
	var list: Variant = response.get("purchases", [])
	return list if list is Array else []


static func _is_product(purchase: Variant) -> bool:
	if not purchase is Dictionary:
		return false
	var ids: Variant = (purchase as Dictionary).get("product_ids", [])
	if ids is Array or ids is PackedStringArray:
		for id: Variant in ids:
			if String(id) == PRODUCT_ID:
				return true
	return false


static func _state(purchase: Dictionary) -> int:
	return int(purchase.get("purchase_state", 0))


## True when the response proves the player owns "remove_ads".
static func owns_remove_ads(response: Dictionary) -> bool:
	if not is_ok(response):
		return false
	for p: Variant in _purchases(response):
		if _is_product(p) and _state(p) == STATE_PURCHASED and bool((p as Dictionary).get("is_acknowledged", false)):
			return true
	return false


## New ownership value after querying the player's purchases, or null when the
## query failed (then nothing changes: a network error must not take away a
## purchase). A successful query without the product revokes it (refund).
static func ownership_after_query(response: Dictionary) -> Variant:
	if not is_ok(response):
		return null
	return owns_remove_ads(response)


## Purchase tokens Google Play still needs us to acknowledge (it refunds
## purchases that are not acknowledged within three days).
static func tokens_to_acknowledge(response: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if not is_ok(response):
		return out
	for p: Variant in _purchases(response):
		if _is_product(p) and _state(p) == STATE_PURCHASED and not bool((p as Dictionary).get("is_acknowledged", false)):
			var token := String((p as Dictionary).get("purchase_token", ""))
			if token != "":
				out.append(token)
	return out


## True when the payment was started but is not complete (e.g. cash payment).
static func has_pending(response: Dictionary) -> bool:
	if not is_ok(response):
		return false
	for p: Variant in _purchases(response):
		if _is_product(p) and _state(p) == STATE_PENDING:
			return true
	return false


## Localized price from a product-details response ("" if unknown).
static func price_text(response: Dictionary) -> String:
	if not is_ok(response):
		return ""
	var details: Variant = response.get("product_details", [])
	if not details is Array:
		return ""
	for d: Variant in details:
		if d is Dictionary and String((d as Dictionary).get("product_id", "")) == PRODUCT_ID:
			var offers: Variant = (d as Dictionary).get("one_time_purchase_offer_details_list", [])
			if offers is Array and not (offers as Array).is_empty() and offers[0] is Dictionary:
				return String((offers[0] as Dictionary).get("formatted_price", ""))
	return ""
