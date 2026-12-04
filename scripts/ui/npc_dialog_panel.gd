class_name NpcDialogPanel
extends Control

var _player: Player
var _title_lbl: Label
var _body_lbl: RichTextLabel
var _btn_box: HBoxContainer
var _current_npc: String = ""

func setup(player: Player) -> void:
	_player = player

func _ready() -> void:
	var t := Theme.new()
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Microsoft JhengHei", "Noto Sans TC", "SimHei"])
	t.default_font = sf
	t.default_font_size = 14
	theme = t
	_build_ui()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.40)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var box := PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.offset_left = -350
	box.offset_right = 350
	box.offset_top = -325
	box.offset_bottom = -115
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.13, 0.20, 0.96)
	sb.border_color = Color(0.86, 0.72, 0.38)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(18)
	box.add_theme_stylebox_override("panel", sb)
	add_child(box)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	box.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 18)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	v.add_child(_title_lbl)

	_body_lbl = RichTextLabel.new()
	_body_lbl.bbcode_enabled = true
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_body_lbl)

	_btn_box = HBoxContainer.new()
	_btn_box.alignment = BoxContainer.ALIGNMENT_END
	_btn_box.add_theme_constant_override("separation", 10)
	v.add_child(_btn_box)

func open_for_npc(npc_id: String, npc_name: String) -> void:
	_current_npc = npc_id
	_title_lbl.text = npc_name
	visible = true
	SfxManager.play("click")
	_rebuild_content()

func _rebuild_content() -> void:
	for c in _btn_box.get_children():
		c.queue_free()

	if _current_npc == "mina":
		if GameState.is_quest_ready_to_claim():
			_body_lbl.text = "太厲害了，艾莉絲！你已經成功掃蕩了古遺跡並擊退了蒼嵐魔狼王！\n這是前哨給你的豐厚報酬：【銀翼聖騎士鎧甲】與 500 金幣，快領取吧！"
			_add_btn("領取任務獎勵！", _on_claim_quest)
		elif GameState.quest_claimed:
			_body_lbl.text = "遺跡恢復平靜不少了，但魔狼王還會不時重聚靈氣現身（可按 B 鍵重新挑戰）。\n隨時回來我這裡免費恢復體力與魔力喔！"
		else:
			_body_lbl.text = "歡迎回來前哨小鎮，艾莉絲！\n東北方的古遺跡最近湧出不少藍史萊姆與荒狼，最深處還有「蒼嵐魔狼王」。\n目前進度：藍史萊姆 (%d/5)、遺跡荒狼 (%d/3)、魔狼王 (%d/1)。\n需要補給的話隨時跟說我一聲！" % [
				GameState.quest_slimes, GameState.quest_wolves, GameState.quest_boss
			]
		_add_btn("免費滿血魔 + 補藥水", _on_heal_and_refill)
		_add_btn("離開", _close)
	else:
		_body_lbl.text = "嗨！我是外觀試衣員露娜。\n在正式營運的免費制模式中，這裡將展示商城限定角色與時裝造型（裝備數值仍靠打怪刷寶取得）。\n在這個試玩 MVP 裡，你可以[color=#ffd966]完全免費無限試抽[/color]限定外觀並直接穿在身上看 3D 效果！"
		_add_btn("免費抽一次限定外觀！（即抽即穿）", _on_draw_cosmetic)
		_add_btn("開啟裝備欄 [C]", func():
			_close()
			get_parent().get_node("EquipmentPanel").visible = true
			if _player:
				_player.input_blocked = true
		)
		_add_btn("離開", _close)

func _add_btn(label_txt: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label_txt
	b.custom_minimum_size = Vector2(120, 36)
	b.pressed.connect(cb)
	_btn_box.add_child(b)

func _on_heal_and_refill() -> void:
	GameState.heal_full()
	GameState.potions_hp = maxi(GameState.potions_hp, 5)
	GameState.potions_mp = maxi(GameState.potions_mp, 4)
	GameState.stats_changed.emit()
	SfxManager.play("potion")
	GameState.add_log("米娜為你恢復了全滿 HP/MP 並補足藥水！", Color(0.45, 1.0, 0.65))
	_rebuild_content()

func _on_claim_quest() -> void:
	GameState.claim_quest_reward()
	_rebuild_content()

func _on_draw_cosmetic() -> void:
	var item_id := GameState.draw_cosmetic_preview()
	var item: Dictionary = GameState.ITEM_DB.get(item_id, {})
	var r_name: String = GameState.RARITY_NAMES[int(item.get("rarity", 0))]
	_body_lbl.text = "叮咚！恭喜抽中 [%s] 限定外觀：【%s】！\n已經自動幫你穿戴在角色身上了，關掉對話框轉動走位看看吧～" % [
		r_name, item.get("name", "")
	]

func _close() -> void:
	visible = false
	if _player:
		_player.input_blocked = false
	SfxManager.play("click")
