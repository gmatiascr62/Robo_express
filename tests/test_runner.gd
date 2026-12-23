extends Node
## Minimal headless test runner (no external addons).
## Run: godot --headless --path . --fixed-fps 60 res://tests/run_tests.tscn
## Exit code 0 = all passed, 1 = failures.

const SUITES := [
	"res://tests/unit/test_inventory.gd",
	"res://tests/unit/test_progression.gd",
	"res://tests/unit/test_save.gd",
	"res://tests/unit/test_objectives.gd",
	"res://tests/unit/test_data_validation.gd",
	"res://tests/unit/test_phase2_rules.gd",
	"res://tests/unit/test_phase3_rules.gd",
	"res://tests/unit/test_ad_policy.gd",
	"res://tests/unit/test_purchase_rules.gd",
	"res://tests/integration/test_mission.gd",
	"res://tests/integration/test_phase2.gd",
	"res://tests/integration/test_phase3.gd",
	"res://tests/integration/test_ads.gd",
	"res://tests/integration/test_billing.gd",
	"res://tests/integration/test_tutorial.gd",
	"res://tests/unit/test_i18n.gd",
]

var passed := 0
var failed := 0
var current := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	SaveManager.save_path = "user://test_save.json"
	SaveManager.delete_all()
	GameState.data = SaveSchema.default_data()
	# Tests check Spanish texts whatever the machine language is.
	TranslationServer.set_locale("es")
	var only := OS.get_environment("TEST_FILTER")
	for path: String in SUITES:
		var suite: Object = load(path).new()
		suite.set("r", self)
		for m in suite.get_method_list():
			var name: String = m["name"]
			if not name.begins_with("test_"):
				continue
			if only != "" and not name.contains(only):
				continue
			current = "%s::%s" % [path.get_file(), name]
			var before := failed
			await suite.call(name)
			print("%s %s" % ["  ok  " if failed == before else "  FAIL", current])
			get_tree().paused = false
	SaveManager.delete_all()
	print("\n%d checks passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("    FAIL [%s] %s" % [current, msg])


func eq(a: Variant, b: Variant, msg: String) -> void:
	check(a == b, "%s (got %s, expected %s)" % [msg, str(a), str(b)])
