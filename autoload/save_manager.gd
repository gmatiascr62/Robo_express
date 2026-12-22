extends Node
## Local save with safe writes: the new file is written to a temp path,
## verified, and only then swapped in. The previous save is kept as backup.

var save_path := "user://save.json"


func _tmp_path() -> String:
	return save_path + ".tmp"


func _backup_path() -> String:
	return save_path + ".bak"


func load_data() -> Dictionary:
	for path in [save_path, _backup_path()]:
		var raw: Variant = _read(path)
		if raw is Dictionary:
			return SaveSchema.migrate(raw)
	return SaveSchema.default_data()


func save_data(data: Dictionary) -> bool:
	var file := FileAccess.open(_tmp_path(), FileAccess.WRITE)
	if file == null:
		push_error("No se pudo escribir el guardado: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not (_read(_tmp_path()) is Dictionary):
		push_error("El guardado temporal quedó corrupto; se conserva el anterior.")
		return false
	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(_backup_path()):
			DirAccess.remove_absolute(_backup_path())
		DirAccess.rename_absolute(save_path, _backup_path())
	var err := DirAccess.rename_absolute(_tmp_path(), save_path)
	if err != OK:
		push_error("No se pudo reemplazar el guardado: %s" % error_string(err))
		return false
	return true


func delete_all() -> void:
	for path in [save_path, _tmp_path(), _backup_path()]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
