@tool
extends EditorExportPlugin
## Android export glue for AdMob. It does nothing unless the plugin binaries
## were unpacked into res://addons/admob/android/bin/ (done by CI, never
## committed). Then, for Gradle builds, it adds:
## - the plugin AARs (ads + core) and its Maven dependency (play-services-ads);
## - the AdMob App ID meta-data required by the SDK.
## App ID: env ROBO_ADMOB_APP_ID (release builds, from a CI secret) or the
## Google *test* App ID in data/ads.json.

const BIN := "res://addons/admob/android/bin"
const ADS_CONFIG := "res://addons/admob/android/bin/ads/poing_godot_admob_ads.gd"


func _get_name() -> String:
	return "RoboAdMob"


## Only when the AdMob binaries exist: a plain (non-Gradle) export must not
## see an Android plugin, or Godot refuses to export.
func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid and libraries_present()


static func libraries_present() -> bool:
	return FileAccess.file_exists(ADS_CONFIG)


func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	if not libraries_present():
		return PackedStringArray()
	var variant := "debug" if debug else "release"
	return PackedStringArray([
		"%s/ads/libs/poing-godot-admob-ads-%s.aar" % [BIN, variant],
		"%s/ads/libs/poing-godot-admob-core-%s.aar" % [BIN, variant],
	])


## Reads `_dependency_library := [...]` from the plugin's own config script
## (same approach as the plugin's Gradle build) instead of running it.
func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	if not libraries_present():
		return PackedStringArray()
	var text := FileAccess.get_file_as_string(ADS_CONFIG)
	var re := RegEx.create_from_string("_dependency_library\\s*:?=\\s*\\[([^\\]]*)\\]")
	var m := re.search(text)
	var deps := PackedStringArray()
	if m:
		for part in m.get_string(1).split(","):
			var dep := part.strip_edges().trim_prefix("\"").trim_suffix("\"")
			if dep != "":
				deps.append(dep)
	return deps


func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
	if not libraries_present():
		return ""
	var app_id := OS.get_environment("ROBO_ADMOB_APP_ID")
	if app_id == "":
		var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/ads.json"))
		app_id = String((cfg as Dictionary).get("android", {}).get("app_id", "")) if cfg is Dictionary else ""
	if app_id == "":
		push_error("RoboAdMob: falta el App ID de AdMob")
		return ""
	return '<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="%s"/>' % app_id
