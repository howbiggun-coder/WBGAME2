extends Node

signal stats_changed
signal equipment_changed
signal inventory_changed
signal quest_updated
signal log_message(text: String, color: Color)
signal damage_number_requested(world_pos: Vector3, amount: int, is_crit: bool, label: String)
signal gacha_drawn(item_id: String)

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

const ITEM_DB := {
	"body_novice": {
		"name": "旅人藍銀輕甲", "slot": "body", "rarity": 0,
		"atk": 4, "def": 3, "hp": 25, "mp": 0, "spd": 0.0,
		"style": "knight_light",
		"c1": Color(0.24, 0.48, 0.85), "c2": Color(0.84, 0.88, 0.95),
		"desc": "輕便俐落的初階女劍士胸甲。"
	},
	"pants_novice": {
		"name": "冒險者深藍短褲", "slot": "pants", "rarity": 0,
		"atk": 0, "def": 2, "hp": 15, "mp": 0, "spd": 0.0,
		"style": "shorts",
		"c1": Color(0.18, 0.25, 0.42), "c2": Color(0.45, 0.52, 0.68),
		"desc": "便於靈活走位與閃避的短褲。"
	},
	"boots_novice": {
		"name": "旅人暖棕短靴", "slot": "boots", "rarity": 0,
		"atk": 0, "def": 1, "hp": 0, "mp": 0, "spd": 0.2,
		"style": "short_boots",
		"c1": Color(0.46, 0.29, 0.18), "c2": Color(0.75, 0.62, 0.45),
		"desc": "耐走的基礎皮革冒險靴。"
	},
	"cape_novice": {
		"name": "天藍短披風", "slot": "cape", "rarity": 0,
		"atk": 1, "def": 1, "hp": 0, "mp": 10, "spd": 0.1,
		"style": "short_cape",
		"c1": Color(0.26, 0.56, 0.94), "c2": Color(0.92, 0.95, 1.0),
		"desc": "隨風飄揚的天藍色輕披風。"
	},
	"head_slime_crown": {
		"name": "史萊姆凝膠頭冠", "slot": "head", "rarity": 1,
		"atk": 3, "def": 4, "hp": 45, "mp": 20, "spd": 0.0,
		"style": "slime_crown",
		"c1": Color(0.25, 0.72, 1.0), "c2": Color(1.0, 0.84, 0.28),
		"desc": "Q 彈透亮的水藍史萊姆紀念頭冠。"
	},
	"head_wolf_helm": {
		"name": "蒼狼牙戰盔", "slot": "head", "rarity": 2,
		"atk": 10, "def": 6, "hp": 60, "mp": 15, "spd": 0.2,
		"style": "wolf_helm",
		"c1": Color(0.32, 0.36, 0.46), "c2": Color(0.42, 0.85, 1.0),
		"desc": "以遺跡荒狼魔核鍛造的雙角戰盔。"
	},
	"head_valkyrie": {
		"name": "蒼穹羽翼頭飾", "slot": "head", "rarity": 3,
		"atk": 14, "def": 8, "hp": 90, "mp": 40, "spd": 0.35,
		"style": "angel_wing",
		"c1": Color(0.96, 0.98, 1.0), "c2": Color(1.0, 0.80, 0.25),
		"desc": "[商城外觀] 雙翼展翅的聖潔頭飾。"
	},
	"head_ribbon": {
		"name": "緋紅蝴蝶結髮飾", "slot": "head", "rarity": 2,
		"atk": 8, "def": 4, "hp": 50, "mp": 35, "spd": 0.3,
		"style": "ribbon",
		"c1": Color(0.92, 0.22, 0.34), "c2": Color(1.0, 0.86, 0.42),
		"desc": "[商城外觀] 俏麗鮮明的緋紅絲帶蝴蝶結。"
	},
	"face_goggles": {
		"name": "疾風護目鏡", "slot": "face", "rarity": 1,
		"atk": 5, "def": 2, "hp": 20, "mp": 15, "spd": 0.25,
		"style": "goggles",
		"c1": Color(1.0, 0.68, 0.18), "c2": Color(0.36, 0.24, 0.16),
		"desc": "在高速突刺時保護雙眼的冒險護目鏡。"
	},
	"face_eyepatch": {
		"name": "緋紅蒼狼眼罩", "slot": "face", "rarity": 2,
		"atk": 11, "def": 3, "hp": 30, "mp": 25, "spd": 0.2,
		"style": "eyepatch",
		"c1": Color(0.68, 0.14, 0.22), "c2": Color(0.95, 0.78, 0.25),
		"desc": "散發劍士殺氣的單側眼罩。"
	},
	"face_glasses": {
		"name": "學者金絲眼鏡", "slot": "face", "rarity": 2,
		"atk": 6, "def": 4, "hp": 35, "mp": 45, "spd": 0.15,
		"style": "glasses",
		"c1": Color(0.95, 0.80, 0.30), "c2": Color(0.68, 0.90, 1.0),
		"desc": "[商城外觀] 斯文俐落的細框金絲眼鏡。"
	},
	"body_paladin": {
		"name": "銀翼聖騎士鎧甲", "slot": "body", "rarity": 2,
		"atk": 12, "def": 10, "hp": 95, "mp": 25, "spd": 0.1,
		"style": "paladin_plate",
		"c1": Color(0.90, 0.93, 0.98), "c2": Color(0.20, 0.46, 0.92),
		"desc": "閃耀銀白光澤與皇家藍金邊的精銳戰甲。"
	},
	"body_shadow": {
		"name": "暗影獵手戰袍", "slot": "body", "rarity": 2,
		"atk": 16, "def": 6, "hp": 65, "mp": 35, "spd": 0.35,
		"style": "shadow_coat",
		"c1": Color(0.18, 0.16, 0.26), "c2": Color(0.88, 0.24, 0.36),
		"desc": "強化暴擊與機動性的夜行修身戰袍。"
	},
	"body_star_dress": {
		"name": "星耀舞姬禮裝", "slot": "body", "rarity": 3,
		"atk": 18, "def": 9, "hp": 110, "mp": 60, "spd": 0.4,
		"style": "star_dress",
		"c1": Color(0.42, 0.30, 0.86), "c2": Color(1.0, 0.84, 0.34),
		"desc": "[商城外觀] 華麗閃耀的星辰織錦限定戰裙。"
	},
	"pants_mithril": {
		"name": "秘銀輕甲護腿", "slot": "pants", "rarity": 1,
		"atk": 4, "def": 6, "hp": 45, "mp": 10, "spd": 0.1,
		"style": "armored_pants",
		"c1": Color(0.62, 0.70, 0.84), "c2": Color(0.24, 0.42, 0.76),
		"desc": "兼顧靈活與防護的秘銀膝甲長褲。"
	},
	"pants_crimson": {
		"name": "緋紅戰鬥百褶裙褲", "slot": "pants", "rarity": 2,
		"atk": 9, "def": 5, "hp": 55, "mp": 25, "spd": 0.25,
		"style": "pleated_skirt",
		"c1": Color(0.82, 0.20, 0.32), "c2": Color(0.16, 0.16, 0.22),
		"desc": "俐落好活動的學院戰鬥百褶裙與護腿。"
	},
	"boots_wind": {
		"name": "疾風銀翼長靴", "slot": "boots", "rarity": 2,
		"atk": 6, "def": 4, "hp": 35, "mp": 15, "spd": 0.65,
		"style": "tall_boots",
		"c1": Color(0.88, 0.92, 0.98), "c2": Color(0.28, 0.68, 0.96),
		"desc": "大幅提升跑速與走位手感的銀翼長靴。"
	},
	"boots_wolf": {
		"name": "魔狼踏風戰靴", "slot": "boots", "rarity": 3,
		"atk": 12, "def": 7, "hp": 65, "mp": 25, "spd": 0.85,
		"style": "wolf_boots",
		"c1": Color(0.16, 0.22, 0.36), "c2": Color(0.36, 0.88, 1.0),
		"desc": "蒼嵐魔狼王掉落的銘文踏風重靴。"
	},
	"cape_crimson": {
		"name": "赤紅英雄大披風", "slot": "cape", "rarity": 2,
		"atk": 10, "def": 5, "hp": 55, "mp": 20, "spd": 0.25,
		"style": "long_cape",
		"c1": Color(0.86, 0.18, 0.24), "c2": Color(1.0, 0.82, 0.26),
		"desc": "獵獵作響的鮮紅長披風，士氣倍增。"
	},
	"cape_wolf_king": {
		"name": "蒼嵐狼王毛皮披風", "slot": "cape", "rarity": 3,
		"atk": 18, "def": 9, "hp": 110, "mp": 40, "spd": 0.4,
		"style": "fur_cape",
		"c1": Color(0.24, 0.48, 0.86), "c2": Color(0.76, 0.92, 1.0),
		"desc": "擊倒野外 Boss 蒼嵐魔狼王的榮耀披風。"
	},
	"cape_wings": {
		"name": "琉璃光翼背飾", "slot": "cape", "rarity": 3,
		"atk": 15, "def": 6, "hp": 80, "mp": 65, "spd": 0.55,
		"style": "wing_cape",
		"c1": Color(0.38, 0.88, 1.0), "c2": Color(0.92, 0.98, 1.0),
		"desc": "[商城外觀] 晶瑩透亮的星靈雙翼背飾。"
	}
}

const COSMETIC_GACHA_POOL := [
	"head_valkyrie", "head_ribbon", "face_glasses",
	"body_star_dress", "cape_wings", "cape_crimson",
	"boots_wind", "pants_crimson"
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

var quest_accepted: bool = true
var quest_slimes: int = 0
var quest_wolves: int = 0
var quest_boss: int = 0
var quest_claimed: bool = false

var gacha_draws_count: int = 0

func _enter_tree() -> void:
	_setup_input_map()

func _ready() -> void:
	recalc_hp_mp(true)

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
		if item_id != "" and ITEM_DB.has(item_id):
			var data: Dictionary = ITEM_DB[item_id]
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
	if not ITEM_DB.has(item_id):
		return
	if not inventory.has(item_id):
		inventory.append(item_id)
		inventory_changed.emit()
		if not silent:
			var item: Dictionary = ITEM_DB[item_id]
			var r_col: Color = RARITY_COLORS[int(item["rarity"])]
			add_log("獲得裝備：【%s】(%s)" % [item["name"], SLOT_NAMES[item["slot"]]], r_col)
	else:
		gold += 45
		stats_changed.emit()
		if not silent:
			var item: Dictionary = ITEM_DB[item_id]
			add_log("重複裝備【%s】已轉化為 45 金幣！" % item["name"], Color(1.0, 0.85, 0.4))

func equip_item(item_id: String) -> void:
	if not ITEM_DB.has(item_id):
		return
	var slot: String = ITEM_DB[item_id]["slot"]
	equipped[slot] = item_id
	recalc_hp_mp(false)
	equipment_changed.emit()
	SfxManager.play("equip")
	var item: Dictionary = ITEM_DB[item_id]
	add_log("穿戴了【%s】" % item["name"], RARITY_COLORS[int(item["rarity"])])

func unequip_slot(slot: String) -> void:
	if not equipped.has(slot) or equipped[slot] == "":
		return
	equipped[slot] = ""
	recalc_hp_mp(false)
	equipment_changed.emit()
	SfxManager.play("click")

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
	return true

func record_kill(enemy_kind: String) -> void:
	if not quest_accepted or quest_claimed:
		return
	match enemy_kind:
		"slime":
			quest_slimes = mini(5, quest_slimes + 1)
		"wolf":
			quest_wolves = mini(3, quest_wolves + 1)
		"boss":
			quest_boss = mini(1, quest_boss + 1)
	quest_updated.emit()
	if is_quest_ready_to_claim():
		add_log("任務目標已達成！回西南小鎮找「米娜」領取獎勵！", Color(1.0, 0.90, 0.35))

func is_quest_ready_to_claim() -> bool:
	return quest_accepted and not quest_claimed and quest_slimes >= 5 and quest_wolves >= 3 and quest_boss >= 1

func claim_quest_reward() -> bool:
	if not is_quest_ready_to_claim():
		return false
	quest_claimed = true
	gold += 500
	potions_hp += 3
	potions_mp += 3
	add_item_to_inventory("body_paladin")
	add_exp(180)
	quest_updated.emit()
	add_log("完成任務【遺跡掃蕩】！獲得 500 金幣與【銀翼聖騎士鎧甲】！", Color(1.0, 0.88, 0.25))
	return true

func draw_cosmetic_preview() -> String:
	gacha_draws_count += 1
	var unowned: Array[String] = []
	for id in COSMETIC_GACHA_POOL:
		if not inventory.has(id):
			unowned.append(id)
	var picked: String = ""
	if unowned.size() > 0:
		picked = unowned[randi() % unowned.size()]
	else:
		picked = COSMETIC_GACHA_POOL[randi() % COSMETIC_GACHA_POOL.size()]
	add_item_to_inventory(picked, false)
	equip_item(picked)
	SfxManager.play("loot")
	gacha_drawn.emit(picked)
	return picked

func add_log(text: String, color: Color = Color(0.92, 0.94, 0.98)) -> void:
	log_message.emit(text, color)

func emit_damage_number(world_pos: Vector3, amount: int, is_crit: bool = false, label: String = "") -> void:
	damage_number_requested.emit(world_pos, amount, is_crit, label)
