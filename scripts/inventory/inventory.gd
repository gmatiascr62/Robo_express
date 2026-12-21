class_name Inventory
extends RefCounted
## Backpack contents. Each entry: {item_id, name, slots, value, color, icon, is_main}.

signal changed

var capacity: int
var entries: Array[Dictionary] = []


func _init(p_capacity: int = 10) -> void:
	capacity = p_capacity



func used_slots() -> int:
	var total := 0
	for e in entries:
		total += int(e["slots"])
	return total


func free_slots() -> int:
	return capacity - used_slots()


func can_fit(slots: int) -> bool:
	return slots <= free_slots()


func add(entry: Dictionary) -> bool:
	if not can_fit(int(entry["slots"])):
		return false
	entries.append(entry)
	changed.emit()
	return true


func remove_at(index: int) -> Dictionary:
	if index < 0 or index >= entries.size():
		return {}
	var e: Dictionary = entries[index]
	entries.remove_at(index)
	changed.emit()
	return e


func total_value() -> int:
	var total := 0
	for e in entries:
		total += int(e["value"])
	return total


func has_item(item_id: String) -> bool:
	for e in entries:
		if e["item_id"] == item_id:
			return true
	return false


static func make_entry(item_id: String, data: Dictionary, is_main: bool) -> Dictionary:
	return {
		"item_id": item_id,
		"name": data.get("name", item_id),
		"slots": int(data.get("slots", 1)),
		"value": int(data.get("value", 0)),
		"color": data.get("color", "#ffffff"),
		"icon": data.get("icon", "box"),
		"is_main": is_main,
	}
