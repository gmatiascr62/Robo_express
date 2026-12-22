extends Node
## Loads static, designer-editable game data from res://data.
## Nothing in here changes at runtime; player progress lives in GameState.

const ITEMS_PATH := "res://data/items.json"
const BALANCE_PATH := "res://data/balance.json"
const CHARACTERS_PATH := "res://data/characters.json"
const NEIGHBORHOODS_PATH := "res://data/neighborhoods.json"
const MISSIONS_INDEX_PATH := "res://data/missions/index.json"

var items: Dictionary = {}
var balance: Dictionary = {}
var owners: Dictionary = {}
var dogs: Dictionary = {}
var neighborhoods: Array = []
var missions: Array = []


func _ready() -> void:
	load_all()


func load_all() -> void:
	items = load_json(ITEMS_PATH).get("items", {})
	balance = load_json(BALANCE_PATH)
	var characters := load_json(CHARACTERS_PATH)
	owners = characters.get("owners", {})
	dogs = characters.get("dogs", {})
	neighborhoods = load_json(NEIGHBORHOODS_PATH).get("neighborhoods", [])
	missions.clear()
	for path: String in load_json(MISSIONS_INDEX_PATH).get("missions", []):
		var mission := load_json(path)
		if mission.is_empty():
			push_error("Misión inválida: %s" % path)
			continue
		missions.append(mission)


func get_item(id: String) -> Dictionary:
	return items.get(id, {})


func get_owner_profile(id: String) -> Dictionary:
	return owners.get(id, {})


func get_dog_profile(id: String) -> Dictionary:
	return dogs.get(id, {})


## Practice houses (tutorial, development) are not part of the campaign and
## never change the real progress.
static func is_practice(id: String) -> bool:
	return id.begins_with("dev_") or id == "tutorial"


func get_mission(id: String) -> Dictionary:
	if is_practice(id):
		return load_json("res://data/missions/%s.json" % id)
	for m: Dictionary in missions:
		if m.get("id") == id:
			return m
	return {}


func get_neighborhood(id: String) -> Dictionary:
	for n: Dictionary in neighborhoods:
		if n.get("id") == id:
			return n
	return {}


## Returns the id of the mission that follows `id`, or "" if it is the last.
func next_mission_id(id: String) -> String:
	for i in missions.size():
		if missions[i].get("id") == id and i + 1 < missions.size():
			return missions[i + 1].get("id")
	return ""


static func load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("No existe el archivo de datos: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_error("JSON inválido: %s" % path)
	return {}
