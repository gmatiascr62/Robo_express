extends Node
## Billing: the one-time purchase "Quitar anuncios" through Google Play Billing
## (plugin godot-google-play-billing, MIT; see docs/ANUNCIOS.md).
##
## - Only works on Android builds that include the plugin. Everywhere else
##   (desktop, tests, a build without the plugin) is_available() is false and
##   the game shows no purchase button. Nothing is ever simulated.
## - The purchase removes only interstitials; rewarded ads stay optional.
## - save["ads"]["remove_ads_owned"] is set only from what Google Play reports
##   (PurchaseRules): a purchase that is PURCHASED and acknowledged. Purchases
##   are queried at every start, which also restores them on a new device or
##   after reinstalling, and revokes a refunded one.

signal state_changed
## "purchased", "pending", "canceled", "error", "restored", "not_found"
signal purchase_result(kind: String)

const SINGLETON := "GodotGooglePlayBilling"
const PRODUCT_TYPE := "inapp"

var _plugin: Object
var _connected := false
var _price := ""
var _restoring := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_name() != "Android" or not Engine.has_singleton(SINGLETON):
		return
	_plugin = Engine.get_singleton(SINGLETON)
	_plugin.initPlugin()
	_plugin.connect("connected", _on_connected)
	_plugin.connect("disconnected", _on_disconnected)
	_plugin.connect("connect_error", _on_connect_error)
	_plugin.connect("query_product_details_response", _on_product_details)
	_plugin.connect("query_purchases_response", _on_purchases)
	_plugin.connect("on_purchase_updated", _on_purchase_updated)
	_plugin.connect("acknowledge_purchase_response", _on_acknowledged)
	_plugin.startConnection()


## The purchase can be offered: Play Billing connected and the product exists
## (its price came back from Google Play).
func is_available() -> bool:
	return _plugin != null and _connected and _price != ""


func owns_remove_ads() -> bool:
	return bool(GameState.data["ads"].get("remove_ads_owned", false))


## Price in the player's currency, formatted by Google Play (e.g. "US$ 1,99").
func price_text() -> String:
	return _price


func buy() -> void:
	if not is_available() or owns_remove_ads():
		return
	var res: Variant = _plugin.purchase(PurchaseRules.PRODUCT_ID, "", "", false)
	if res is Dictionary and not PurchaseRules.is_ok(res):
		_log("purchase_launch_failed", str(res))
		purchase_result.emit("error")


## "Restaurar compras": asks Google Play again which purchases the account owns.
func restore() -> void:
	if _plugin == null or not _connected:
		purchase_result.emit("error")
		return
	_restoring = true
	_query_purchases()


func _query_purchases() -> void:
	_plugin.queryPurchases(PRODUCT_TYPE, false)


func _on_connected() -> void:
	_connected = true
	_log("connected")
	_plugin.queryProductDetails(PackedStringArray([PurchaseRules.PRODUCT_ID]), PRODUCT_TYPE)
	_query_purchases()


func _on_disconnected() -> void:
	_connected = false
	_log("disconnected")
	state_changed.emit()


func _on_connect_error(code: int, message: String) -> void:
	_connected = false
	_log("connect_error", "%d %s" % [code, message])
	state_changed.emit()


func _on_product_details(response: Dictionary) -> void:
	_price = PurchaseRules.price_text(response)
	_log("product_details", "price=%s code=%s" % [_price, str(response.get("response_code"))])
	state_changed.emit()


func _on_purchases(response: Dictionary) -> void:
	var was_restoring := _restoring
	_restoring = false
	_acknowledge_pending(response)
	var owned: Variant = PurchaseRules.ownership_after_query(response)
	if owned == null:
		_log("query_purchases_failed", str(response.get("response_code")))
		if was_restoring:
			purchase_result.emit("error")
		return
	_set_owned(bool(owned))
	if was_restoring:
		purchase_result.emit("restored" if owned else ("pending" if PurchaseRules.has_pending(response) else "not_found"))


func _on_purchase_updated(response: Dictionary) -> void:
	var code := int(response.get("response_code", -999))
	if code == PurchaseRules.RESPONSE_USER_CANCELED:
		purchase_result.emit("canceled")
		return
	if code == PurchaseRules.RESPONSE_ITEM_ALREADY_OWNED:
		_restoring = true
		_query_purchases()
		return
	if not PurchaseRules.is_ok(response):
		_log("purchase_failed", "%d %s" % [code, str(response.get("debug_message", ""))])
		purchase_result.emit("error")
		return
	if PurchaseRules.has_pending(response):
		purchase_result.emit("pending")
	# A new purchase is not acknowledged yet: it counts only after Google Play
	# confirms the acknowledgement (see _on_acknowledged).
	_acknowledge_pending(response)
	if PurchaseRules.owns_remove_ads(response):
		_set_owned(true)
		purchase_result.emit("purchased")


func _acknowledge_pending(response: Dictionary) -> void:
	for token in PurchaseRules.tokens_to_acknowledge(response):
		_plugin.acknowledgePurchase(token)


func _on_acknowledged(response: Dictionary) -> void:
	if not PurchaseRules.is_ok(response):
		_log("acknowledge_failed", str(response.get("response_code")))
		purchase_result.emit("error")
		return
	# Ask Google Play again: the purchase now comes back acknowledged.
	var was_owned := owns_remove_ads()
	_query_purchases()
	if not was_owned:
		await state_changed
		if owns_remove_ads():
			purchase_result.emit("purchased")


func _set_owned(owned: bool) -> void:
	if owned != owns_remove_ads():
		GameState.data["ads"]["remove_ads_owned"] = owned
		GameState.save()
		_log("remove_ads_owned", str(owned))
	state_changed.emit()


func _log(kind: String, info: String = "") -> void:
	if OS.is_debug_build():
		print("Billing [%s] %s %s" % [Time.get_time_string_from_system(), kind, info])
