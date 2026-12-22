class_name ObjectiveTracker
extends RefCounted
## Evaluates a mission's main and secondary objectives.
## Supported types: steal_item, loot_value, not_discovered, not_caught.
## Phase 2 adds: no_alarm, hide_undetected, dog_silent; Phase 3: not_pinned.

var main: Dictionary
var secondary: Array

var discovered := false
var caught := false
var alarm_triggered := false
var dog_barked := false
var hid_undetected := false
var pinned := false


func _init(objectives: Dictionary) -> void:
	main = objectives.get("main", {})
	secondary = objectives.get("secondary", [])


func describe(obj: Dictionary) -> String:
	match obj.get("type", ""):
		"steal_item":
			return Loc.t("Robar: %s") % Loc.t(GameData.get_item(obj["item"]).get("name", obj["item"]))
		"loot_value":
			return Loc.t("Escapar con %s de botín") % Format.money(int(obj["value"]))
		"not_discovered":
			return "Que no te descubran"
		"not_caught":
			return "Que no te atrapen"
		"no_alarm":
			return "No activar la alarma"
		"hide_undetected":
			return "Usar un escondite sin ser visto"
		"dog_silent":
			return "Que el perro no ladre"
		"not_pinned":
			return "Que el perro no te alcance"
	return str(obj)


func is_done(obj: Dictionary, inventory: Inventory) -> bool:
	match obj.get("type", ""):
		"steal_item":
			return inventory.has_item(obj["item"])
		"loot_value":
			return inventory.total_value() >= int(obj["value"])
		"not_discovered":
			return not discovered
		"not_caught":
			return not caught
		"no_alarm":
			return not alarm_triggered
		"hide_undetected":
			return hid_undetected
		"dog_silent":
			return not dog_barked
		"not_pinned":
			return not pinned
	return false


## True when the objective can no longer be completed in this attempt.
func is_failed(obj: Dictionary) -> bool:
	match obj.get("type", ""):
		"not_discovered":
			return discovered
		"not_caught":
			return caught
		"no_alarm":
			return alarm_triggered
		"dog_silent":
			return dog_barked
		"not_pinned":
			return pinned
	return false


func main_done(inventory: Inventory) -> bool:
	return is_done(main, inventory)


func secondary_results(inventory: Inventory) -> Array:
	var out := []
	for o: Dictionary in secondary:
		out.append(is_done(o, inventory))
	while out.size() < 2:
		out.append(false)
	return out


## [{text, done, failed, main}] for the HUD and results screen.
func status(inventory: Inventory) -> Array:
	var out := [{"text": describe(main), "done": is_done(main, inventory), "failed": false, "main": true}]
	for o: Dictionary in secondary:
		out.append({"text": describe(o), "done": is_done(o, inventory), "failed": is_failed(o), "main": false})
	return out
