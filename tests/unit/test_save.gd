extends RefCounted

var r


func test_roundtrip() -> void:
	SaveManager.delete_all()
	var data := SaveSchema.default_data()
	data["money"] = 1234
	data["mission_stars"]["m01"] = [true, true, false]
	r.check(SaveManager.save_data(data), "save succeeded")
	var loaded := SaveManager.load_data()
	r.eq(loaded["money"], 1234, "money restored")
	r.eq(loaded["mission_stars"]["m01"], [true, true, false], "stars restored")


func test_corrupt_file_falls_back_to_backup() -> void:
	SaveManager.delete_all()
	var data := SaveSchema.default_data()
	data["money"] = 100
	SaveManager.save_data(data)
	data["money"] = 200
	SaveManager.save_data(data)  # previous one becomes the backup
	var f := FileAccess.open(SaveManager.save_path, FileAccess.WRITE)
	f.store_string("{ corrupted")
	f.close()
	r.eq(SaveManager.load_data()["money"], 100, "backup used when main save is corrupt")


func test_migration_fills_missing_keys() -> void:
	var old := {"version": 0, "money": -50, "mission_stars": {"m01": [true]}}
	var migrated := SaveSchema.migrate(old)
	r.eq(migrated["version"], SaveSchema.CURRENT_VERSION, "version bumped")
	r.eq(migrated["money"], 0, "negative money sanitized")
	r.eq(migrated["mission_stars"]["m01"], [true, false, false], "star array normalized")
	r.check(migrated.has("ads") and migrated.has("upgrades"), "new sections added")


func test_missing_save_gives_defaults() -> void:
	SaveManager.delete_all()
	r.eq(SaveManager.load_data()["money"], 0, "defaults")
