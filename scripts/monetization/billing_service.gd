class_name BillingService
extends RefCounted
## Future one-time purchase "Quitar anuncios" (Google Play Billing).
##
## NOT IMPLEMENTED on purpose: the spec forbids simulating a purchase. Until a
## real Play Billing plugin is integrated and tested on a device:
## - is_available() returns false and the shop does not offer the purchase;
## - nothing ever sets save["ads"]["remove_ads_owned"].
##
## When implemented, the purchase must:
## - only remove interstitials (rewarded ads stay optional and available);
## - give no gameplay advantage;
## - be verified (purchase token acknowledged; ideally server-side check);
## - support "restore purchases" by querying owned products at startup.

const PRODUCT_ID := "remove_ads"


static func is_available() -> bool:
	return false
