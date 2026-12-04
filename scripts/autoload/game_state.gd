extends Node

signal stats_changed
signal equipment_changed
signal inventory_changed
signal quest_updated
signal log_message(text: String, color: Color)
signal damage_number_requested(world_pos: Vector3, amount: int, is_crit: bool, label: String)
signal gacha_drawn(item_id: String)

const LOCAL_DB_PATH := "user://local_save_db.json"

const SLOTS := ["head", "face", "body", "pants", "boots", "cape"]
const SLOT_NAMES := {
	"head": "頭飾",
	"face": "臉部",
	"body": "衣服",
	"pants": "褲子",
	"boots": "鞋子",
	"cape": "披風"
}

const RARITY_NAMES := ["普通", "精良", "史詩", "傳說"]
const RARITY_COLORS := [
	Color(0.92, 0.94, 0.96),
	Color(0.35, 0.72, 1.0),
	Color(0.76, 0.45, 1.0),
	Color(1.0, 0.78, 0.22)
]

var level: int = 1
var exp: int = 0
var exp_to_next: int = 100
var base_hp: int = 220
var base_mp: int = 120
var base_atk: int = 24
var base_def: int = 8
var base_spd: float = 3.9

var hp: int = 245
var mp: int = 130
var gold: int = 150
var premium_gems: int = 0
var auto_battle_tickets: int = 0
var potions_hp: int = 5
var potions_mp: int = 4

var equipped: Dictionary = {
	"head": "",
	"face": "",
	"body": "body_novice",
	"pants": "pants_novice",
	"boots": "boots_novice",
	"cape": "cape_novice"
}

var inventory: Array[String] = [
	"body_novice", "pants_novice", "boots_novice", "cape_novice",
	"head_ribbon", "face_goggles"
]

# Aligned with PostgreSQL character_items schema: each owned item gets a unique instance_uid
var item_instances: Dictionary = {}
var _uid_seq: int = 0

var quest_accepted: bool = true
var quest_slimes: int = 0
var quest_wolves: int = 0
var quest_boss: int = 0
var quest_claimed: bool = false

var gacha_draws_count: int = 0
var _is_test_mode: bool = false

func _enter_tree() -> void:
	_setup_input_map()
	var uargs := OS.get_cmdline_user_args()
	_is_test_mode = uargs.has("--verify-shots") or uargs.has("--verify-input")

func _ready() -> void:
	if not _is_test_mode:
		load_local_db()
	_sync_initial_instances()
	recalc_hp_mp(true)

func has_item(item_id: String) -> bool:
	return DataLoader.items.has(item_id)

func get_item(item_id: String) -> Dictionary:
	return DataLoader.get_item(item_id)

func _generate_instance_uid() -> String:
	_uid_seq += 1
	return "inst-%d-%d-%04d" % [Time.get_unix_time_from_system(), _uid_seq, randi() % 10000]

func _sync_initial_instances() -> void:
	for item_id in inventory:
		var found := false
		for uid in item_instances.keys():
			if item_instances[uid].get("item_id", "") == item_id:
				found = true
				break
		if not found:
			var uid := _generate_instance_uid()
			item_instances[uid] = {
				"instance_uid": uid,
				"item_id": item_id,
				"refine_level": 0,
				"extra_attrs": {}
			}

func save_local_db() -> void:
	if _is_test_mode:
		return
	var payload := {
		"schema_version": 1,
		"character": {
			"class_id": "swordswoman_iris",
			"level": level,
			"exp": exp,
			"exp_to_next": exp_to_next,
			"hp": hp,
			"mp": mp
		},
		"currencies": {
			"gold": gold,
			"premium_gems": premium_gems,
			"auto_battle_tickets": auto_battle_tickets,
			"potions_hp": potions_hp,
			"potions_mp": potions_mp
		},
		"equipped": equipped,
		"inventory": inventory,
		"item_instances": item_instances,
		"quests": {
			"ruins_sweep": {
				"accepted": quest_accepted,
				"slimes": quest_slimes,
				"wolves": quest_wolves,
				"boss": quest_boss,
				"claimed": quest_claimed
			}
		},
		"gacha_pity": {
			"cosmetic_preview": {
				"total_draws": gacha_draws_count
			}
		}
	}
	var f := FileAccess.open(LOCAL_DB_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.close()

func load_local_db() -> void:
	if not FileAccess.file_exists(LOCAL_DB_PATH):
		return
	var txt := FileAccess.get_file_as_string(LOCAL_DB_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed

	var ch: Dictionary = data.get("character", {})
	level = maxi(1, int(ch.get("level", level)))
	exp = maxi(0, int(ch.get("exp", exp)))
	exp_to_next = maxi(100, int(ch.get("exp_to_next", exp_to_next)))

	var cur: Dictionary = data.get("currencies", {})
	gold = maxi(0, int(cur.get("gold", gold)))
	premium_gems = maxi(0, int(cur.get("premium_gems", premium_gems)))
	auto_battle_tickets = maxi(0, int(cur.get("auto_battle_tickets", auto_battle_tickets)))
	potions_hp = maxi(0, int(cur.get("potions_hp", potions_hp)))
	potions_mp = maxi(0, int(cur.get("potions_mp", potions_mp)))

	var eq: Dictionary = data.get("equipped", {})
	for slot in SLOTS:
		var item_id: String = str(eq.get(slot, equipped.get(slot, "")))
		if item_id == "" or has_item(item_id):
			equipped[slot] = item_id

	var inv_raw: Variant = data.get("inventory", [])
	if inv_raw is Array and inv_raw.size() > 0:
		var restored: Array[String] = []
		for item_id in inv_raw:
			var s := str(item_id)
			if has_item(s) and not restored.has(s):
				restored.append(s)
		if restored.size() > 0:
			inventory = restored

	var inst_raw: Variant = data.get("item_instances", {})
	if inst_raw is Dictionary:
		item_instances = inst_raw

	var qs: Dictionary = data.get("quests", {}).get("ruins_sweep", {})
	if not qs.is_empty():
		quest_accepted = bool(qs.get("accepted", true))
		quest_slimes = int(qs.get("slimes", 0))
		quest_wolves = int(qs.get("wolves", 0))
		quest_boss = int(qs.get("boss", 0))
		quest_claimed = bool(qs.get("claimed", false))

	var gp: Dictionary = data.get("gacha_pity", {}).get("cosmetic_preview", {})
	gacha_draws_count = int(gp.get("total_draws", 0))

func _setup_input_map() -> void:
	var bindings := {
		"move_up": [KEY_UP],
		"move_down": [KEY_DOWN],
		"move_left": [KEY_LEFT],
		"move_right": [KEY_RIGHT],
		"skill_q": [KEY_Q],
		"skill_w": [KEY_W],
		"skill_e": [KEY_E],
		"skill_r": [KEY_R],
		"dodge": [KEY_SPACE],
		"potion_hp": [KEY_1],
		"potion_mp": [KEY_2],
		"toggle_equip": [KEY_C, KEY_I],
		"toggle_gacha": [KEY_G],
		"toggle_help": [KEY_H],
		"interact": [KEY_F],
		"respawn_boss": [KEY_B]
	}
	for action_name in bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var keys: Array = bindings[action_name]
		for k in keys:
			var has_ev := false
			for existing in InputMap.action_get_events(action_name):
				if existing is InputEventKey and existing.keycode == k:
					has_ev = true
					break
			if not has_ev:
				var ev := InputEventKey.new()
				ev.keycode = k
				ev.physical_keycode = k
				InputMap.action_add_event(action_name, ev)

func get_total_stats() -> Dictionary:
	var total_hp := base_hp + (level - 1) * 35
	var total_mp := base_mp + (level - 1) * 15
	var total_atk := base_atk + (level - 1) * 5
	var total_def := base_def + (level - 1) * 2
	var total_spd := base_spd
	for slot in SLOTS:
		var item_id: String = equipped.get(slot, "")
		if item_id != "" and has_item(item_id):
			var data := get_item(item_id)
			total_hp += int(data.get("hp", 0))
			total_mp += int(data.get("mp", 0))
			total_atk += int(data.get("atk", 0))
			total_def += int(data.get("def", 0))
			total_spd += float(data.get("spd", 0.0))
	return {
		"max_hp": total_hp,
		"max_mp": total_mp,
		"atk": total_atk,
		"def": total_def,
		"spd": total_spd
	}

func recalc_hp_mp(fill: bool = false) -> void:
	var st := get_total_stats()
	if fill:
		hp = st["max_hp"]
		mp = st["max_mp"]
	else:
		hp = clampi(hp, 0, st["max_hp"])
		mp = clampi(mp, 0, st["max_mp"])
	stats_changed.emit()

func add_item_to_inventory(item_id: String, silent: bool = false) -> void:
	if not has_item(item_id):
		return
	var item := get_item(item_id)
	if not inventory.has(item_id):
		inventory.append(item_id)
		var uid := _generate_instance_uid()
		item_instances[uid] = {
			"instance_uid": uid,
			"item_id": item_id,
			"refine_level": 0,
			"extra_attrs": {}
		}
		inventory_changed.emit()
		if not silent:
			var r_col: Color = RARITY_COLORS[int(item["rarity"])]
			add_log("獲得裝備：【%s】(%s)" % [item["name"], SLOT_NAMES[item["slot"]]], r_col)
	else:
		gold += 45
		stats_changed.emit()
		if not silent:
			add_log("重複裝備【%s】已轉化為 45 金幣！" % item["name"], Color(1.0, 0.85, 0.4))
	save_local_db()

func equip_item(item_id: String) -> void:
	if not has_item(item_id):
		return
	var item := get_item(item_id)
	var slot: String = item["slot"]
	equipped[slot] = item_id
	recalc_hp_mp(false)
	equipment_changed.emit()
	SfxManager.play("equip")
	add_log("穿戴了【%s】" % item["name"], RARITY_COLORS[int(item["rarity"])])
	save_local_db()

func unequip_slot(slot: String) -> void:
	if not equipped.has(slot) or equipped[slot] == "":
		return
	equipped[slot] = ""
	recalc_hp_mp(false)
	equipment_changed.emit()
	SfxManager.play("click")
	save_local_db()

func add_exp(amount: int) -> void:
	exp += amount
	while exp >= exp_to_next:
		exp -= exp_to_next
		level += 1
		exp_to_next = int(round(exp_to_next * 1.35))
		recalc_hp_mp(true)
		SfxManager.play("levelup")
		add_log("等級提升！目前 Lv.%d（HP/MP 已全滿）" % level, Color(1.0, 0.92, 0.32))
	stats_changed.emit()
	save_local_db()

func heal_full() -> void:
	var st := get_total_stats()
	hp = st["max_hp"]
	mp = st["max_mp"]
	stats_changed.emit()

func use_hp_potion() -> bool:
	var st := get_total_stats()
	if potions_hp <= 0 or hp >= st["max_hp"]:
		return false
	potions_hp -= 1
	hp = mini(st["max_hp"], hp + int(round(st["max_hp"] * 0.45)))
	SfxManager.play("potion")
	add_log("飲用恢復藥水，回復大量 HP！(剩餘 %d)" % potions_hp, Color(0.45, 1.0, 0.62))
	stats_changed.emit()
	save_local_db()
	return true

func use_mp_potion() -> bool:
	var st := get_total_stats()
	if potions_mp <= 0 or mp >= st["max_mp"]:
		return false
	potions_mp -= 1
	mp = mini(st["max_mp"], mp + int(round(st["max_mp"] * 0.55)))
	SfxManager.play("potion")
	add_log("飲用魔力藥水，回復大量 MP！(剩餘 %d)" % potions_mp, Color(0.45, 0.82, 1.0))
	stats_changed.emit()
	save_local_db()
	return true

func record_kill(enemy_kind: String) -> void:
	if not quest_accepted or quest_claimed:
		return
	var targets: Dictionary = DataLoader.get_quest("ruins_sweep").get("targets", {})
	var max_slimes := int(targets.get("slime", 5))
	var max_wolves := int(targets.get("wolf", 3))
	var max_boss := int(targets.get("boss", 1))
	match enemy_kind:
		"slime":
			quest_slimes = mini(max_slimes, quest_slimes + 1)
		"wolf":
			quest_wolves = mini(max_wolves, quest_wolves + 1)
		"boss":
			quest_boss = mini(max_boss, quest_boss + 1)
	quest_updated.emit()
	save_local_db()
	if is_quest_ready_to_claim():
		add_log("任務目標已達成！回西南小鎮找「米娜」領取獎勵！", Color(1.0, 0.90, 0.35))

func is_quest_ready_to_claim() -> bool:
	var targets: Dictionary = DataLoader.get_quest("ruins_sweep").get("targets", {})
	var max_slimes := int(targets.get("slime", 5))
	var max_wolves := int(targets.get("wolf", 3))
	var max_boss := int(targets.get("boss", 1))
	return quest_accepted and not quest_claimed and quest_slimes >= max_slimes and quest_wolves >= max_wolves and quest_boss >= max_boss

func claim_quest_reward() -> bool:
	if not is_quest_ready_to_claim():
		return false
	quest_claimed = true
	var rewards: Dictionary = DataLoader.get_quest("ruins_sweep").get("rewards", {})
	var r_gold := int(rewards.get("gold", 500))
	var r_exp := int(rewards.get("exp", 180))
	var r_item := str(rewards.get("item_id", "body_paladin"))
	gold += r_gold
	potions_hp += int(rewards.get("potions_hp", 3))
	potions_mp += int(rewards.get("potions_mp", 3))
	add_item_to_inventory(r_item)
	add_exp(r_exp)
	quest_updated.emit()
	save_local_db()
	add_log("完成任務【遺跡掃蕩】！獲得 %d 金幣與【%s】！" % [r_gold, get_item(r_item).get("name", "")], Color(1.0, 0.88, 0.25))
	return true

func draw_cosmetic_preview() -> String:
	gacha_draws_count += 1
	var pool := DataLoader.get_gacha_items("cosmetic_preview")
	if pool.is_empty():
		return ""
	var unowned: Array[String] = []
	for id in pool:
		var sid := str(id)
		if not inventory.has(sid):
			unowned.append(sid)
	var picked: String = ""
	if unowned.size() > 0:
		picked = unowned[randi() % unowned.size()]
	else:
		picked = str(pool[randi() % pool.size()])
	add_item_to_inventory(picked, false)
	equip_item(picked)
	SfxManager.play("loot")
	gacha_drawn.emit(picked)
	return picked

func add_log(text: String, color: Color = Color(0.92, 0.94, 0.98)) -> void:
	log_message.emit(text, color)

func emit_damage_number(world_pos: Vector3, amount: int, is_crit: bool = false, label: String = "") -> void:
	damage_number_requested.emit(world_pos, amount, is_crit, label)
