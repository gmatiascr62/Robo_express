@tool
extends EditorExportPlugin
## Android export glue for Google Play Billing. It does nothing unless the
## plugin AARs were unpacked into res://addons/billing/bin/ (done by CI from
## godot-google-play-billing 3.3.0, checksum-verified, never committed). Then,
## for Gradle builds, it adds the AAR and its Maven dependency (the Play
## Billing Library, which also adds the com.android.vending.BILLING permission).

const BIN := "res://addons/billing/bin"
## Must match the release that CI downloads (the plugin's own export_plugin.gd).
const BILLING_LIBRARY := "com.android.billingclient:billing-ktx:9.1.0"


func _get_name() -> String:
	return "RoboBilling"


## Only when the AARs exist: a plain (non-Gradle) export must not see an
## Android plugin, or Godot refuses to export.
func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid and libraries_present()


static func _aar(debug: bool) -> String:
	var variant := "debug" if debug else "release"
	return "%s/%s/GodotGooglePlayBilling-%s.aar" % [BIN, variant, variant]


static func libraries_present() -> bool:
	return FileAccess.file_exists(_aar(false)) and FileAccess.file_exists(_aar(true))


func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	if not libraries_present():
		return PackedStringArray()
	return PackedStringArray([_aar(debug)])


func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	if not libraries_present():
		return PackedStringArray()
	return PackedStringArray([BILLING_LIBRARY])
