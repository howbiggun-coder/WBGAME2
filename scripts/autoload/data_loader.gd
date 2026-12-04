extends Node

var items: Dictionary = {}
var monsters: Dictionary = {}
var skills: Dictionary = {}
var gacha_pools: Dictionary = {}
var quests: Dictionary = {}

func _ready() -> void:
	load_all()

func load_all() -> void:
	var raw_items := _read_json_dict("res://database/gamedata/items.json")
	items = raw_items.get("items", {})
	for id in items.keys():
		var d: Dictionary = items[id]
		if d.has("c1") and d["c1"] is String:
			d["c1"] = Color.html(d["c1"])
		if d.has("c2") and d["c2"] is String:
			d["c2"] = Color.html(d["c2"])

	var raw_monsters := _read_json_dict("res://database/gamedata/monsters.json")
	monsters = raw_monsters.get("monsters", {})

	var raw_skills := _read_json_dict("res://database/gamedata/skills.json")
	skills = raw_skills.get("skills", {})

	var raw_gacha := _read_json_dict("res://database/gamedata/gacha_pools.json")
	gacha_pools = raw_gacha.get("pools", {})

	var raw_quests := _read_json_dict("res://database/gamedata/quests.json")
	quests = raw_quests.get("quests", {})

func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("DataLoader: Missing gamedata file: " + path)
		return {}
	var txt := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed
	push_error("DataLoader: Invalid JSON format in " + path)
	return {}

func get_item(item_id: String) -> Dictionary:
	return items.get(item_id, {})

func get_monster(kind: String) -> Dictionary:
	return monsters.get(kind, {})

func get_gacha_items(pool_id: String = "cosmetic_preview") -> Array:
	var pool: Dictionary = gacha_pools.get(pool_id, {})
	return pool.get("items", [])

func get_quest(quest_id: String = "ruins_sweep") -> Dictionary:
	return quests.get(quest_id, {})
