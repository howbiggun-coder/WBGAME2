class_name Hud
extends Control

signal request_toggle_equip
signal request_open_gacha
signal request_respawn_boss

var _player: Player
var _camera: IsoCamera
var _enemies_root: Node3D
var _loot_root: Node3D

var _world_overlay: _WorldOverlay
var _minimap: _MinimapDraw

var _lbl_lvl: Label
var _lbl_gold: Label
var _hp_bar: ProgressBar
var _hp_text: Label
var _mp_bar: ProgressBar
var _mp_text: Label
var _exp_bar: ProgressBar
var _exp_text: Label
var _coord_lbl: Label
var _quest_lbl: RichTextLabel

var _boss_panel: PanelContainer
var _boss_name_lbl: Label
var _boss_hp_bar: ProgressBar
var _boss_hp_lbl: Label

var _chat_log: RichTextLabel
var _chat_input: LineEdit
var _help_panel: PanelContainer

var _skill_slots: Array[Dictionary] = []
var _hp_pot_lbl: Label
var _mp_pot_lbl: Label

func setup(player: Player, cam: IsoCamera, enemies_root: Node3D, loot_root: Node3D) -> void:
	_player = player
	_camera = cam
	_enemies_root = enemies_root
	_loot_root = loot_root
	if _world_overlay:
		_world_overlay.setup(player, cam, enemies_root, loot_root)
	if _minimap:
		_minimap.setup(player, enemies_root)
	_refresh_stats()
	_refresh_quest()

func _ready() -> void:
	theme = _create_zh_theme()
	_build_ui()
	GameState.stats_changed.connect(_refresh_stats)
	GameState.quest_updated.connect(_refresh_quest)
	GameState.log_message.connect(_on_log_message)
	GameState.damage_number_requested.connect(_on_damage_number)

func _create_zh_theme() -> Theme:
	var t := Theme.new()
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Microsoft JhengHei", "Noto Sans TC", "PingFang TC", "SimHei"])
	t.default_font = sf
	t.default_font_size = 14
	return t

func _panel_style(bg: Color, border: Color, radius: int = 8, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

func _build_ui() -> void:
	# 0. World Overlay (bars, labels, floating damage numbers)
	_world_overlay = _WorldOverlay.new()
	_world_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world_overlay)

	# 1. Top-Left Character Portrait + HP/MP
	var tl_panel := PanelContainer.new()
	tl_panel.position = Vector2(14, 14)
	tl_panel.custom_minimum_size = Vector2(300, 92)
	tl_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.13, 0.19, 0.88), Color(0.58, 0.50, 0.34), 10, 2))
	add_child(tl_panel)

	var tl_hbox := HBoxContainer.new()
	tl_hbox.add_theme_constant_override("separation", 10)
	tl_panel.add_child(tl_hbox)

	var port_frame := PanelContainer.new()
	port_frame.custom_minimum_size = Vector2(72, 72)
	port_frame.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.10, 0.14), Color(0.86, 0.72, 0.42), 6, 2))
	var pf_style := port_frame.get_theme_stylebox("panel") as StyleBoxFlat
	pf_style.set_content_margin_all(2)
	tl_hbox.add_child(port_frame)

	var port_tex := TextureRect.new()
	port_tex.texture = load("res://assets/ui/portrait_heroine.png")
	port_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port_tex.custom_minimum_size = Vector2(66, 66)
	port_frame.add_child(port_tex)

	var stat_vbox := VBoxContainer.new()
	stat_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_vbox.add_theme_constant_override("separation", 4)
	tl_hbox.add_child(stat_vbox)

	var name_row := HBoxContainer.new()
	stat_vbox.add_child(name_row)
	var name_lbl := Label.new()
	name_lbl.text = "艾莉絲"
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86))
	name_row.add_child(name_lbl)

	_lbl_lvl = Label.new()
	_lbl_lvl.text = "  Lv.1"
	_lbl_lvl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.32))
	name_row.add_child(_lbl_lvl)

	_lbl_gold = Label.new()
	_lbl_gold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_gold.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	name_row.add_child(_lbl_gold)

	var hp_res := _make_bar(Color(0.86, 0.22, 0.24), Color(0.18, 0.08, 0.10))
	_hp_bar = hp_res["bar"]
	_hp_text = hp_res["label"]
	stat_vbox.add_child(hp_res["wrap"])

	var mp_res := _make_bar(Color(0.22, 0.56, 0.96), Color(0.08, 0.14, 0.24))
	_mp_bar = mp_res["bar"]
	_mp_text = mp_res["label"]
	stat_vbox.add_child(mp_res["wrap"])

	# 2. Top-Center Boss HP Bar
	_boss_panel = PanelContainer.new()
	_boss_panel.anchor_left = 0.5
	_boss_panel.anchor_right = 0.5
	_boss_panel.offset_left = -220
	_boss_panel.offset_right = 220
	_boss_panel.offset_top = 14
	_boss_panel.visible = false
	_boss_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.14, 0.08, 0.16, 0.90), Color(0.86, 0.32, 0.42), 8, 2))
	add_child(_boss_panel)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	_boss_panel.add_child(bv)
	_boss_name_lbl = Label.new()
	_boss_name_lbl.text = "【野外首領】蒼嵐魔狼王 Lv.20"
	_boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	bv.add_child(_boss_name_lbl)

	var boss_res := _make_bar(Color(0.82, 0.18, 0.36), Color(0.16, 0.06, 0.12), 18)
	_boss_hp_bar = boss_res["bar"]
	_boss_hp_lbl = boss_res["label"]
	bv.add_child(boss_res["wrap"])

	# 3. Top-Right Circular Minimap + Quest Card
	var tr_vbox := VBoxContainer.new()
	tr_vbox.anchor_left = 1.0
	tr_vbox.anchor_right = 1.0
	tr_vbox.offset_left = -220
	tr_vbox.offset_right = -14
	tr_vbox.offset_top = 14
	tr_vbox.add_theme_constant_override("separation", 8)
	add_child(tr_vbox)

	var map_panel := PanelContainer.new()
	map_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.13, 0.18, 0.88), Color(0.58, 0.50, 0.34), 10, 2))
	tr_vbox.add_child(map_panel)

	var mv := VBoxContainer.new()
	mv.alignment = BoxContainer.ALIGNMENT_CENTER
	mv.add_theme_constant_override("separation", 4)
	map_panel.add_child(mv)

	_minimap = _MinimapDraw.new()
	_minimap.custom_minimum_size = Vector2(142, 142)
	_minimap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mv.add_child(_minimap)

	_coord_lbl = Label.new()
	_coord_lbl.text = "前哨小鎮 (0, 0)"
	_coord_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_coord_lbl.add_theme_font_size_override("font_size", 12)
	_coord_lbl.add_theme_color_override("font_color", Color(0.82, 0.90, 0.98))
	mv.add_child(_coord_lbl)

	var q_panel := PanelContainer.new()
	q_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.13, 0.18, 0.84), Color(0.45, 0.42, 0.36), 8, 1))
	tr_vbox.add_child(q_panel)

	_quest_lbl = RichTextLabel.new()
	_quest_lbl.bbcode_enabled = true
	_quest_lbl.fit_content = true
	_quest_lbl.scroll_active = false
	_quest_lbl.add_theme_font_size_override("normal_font_size", 13)
	q_panel.add_child(_quest_lbl)

	# 4. Bottom-Left Chat / System Log
	var bl_panel := PanelContainer.new()
	bl_panel.anchor_top = 1.0
	bl_panel.anchor_bottom = 1.0
	bl_panel.offset_left = 14
	bl_panel.offset_right = 345
	bl_panel.offset_top = -176
	bl_panel.offset_bottom = -14
	bl_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.10, 0.15, 0.78), Color(0.38, 0.42, 0.50), 8, 1))
	add_child(bl_panel)

	var bl_v := VBoxContainer.new()
	bl_v.add_theme_constant_override("separation", 4)
	bl_panel.add_child(bl_v)

	_chat_log = RichTextLabel.new()
	_chat_log.bbcode_enabled = true
	_chat_log.scroll_following = true
	_chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chat_log.add_theme_font_size_override("normal_font_size", 12)
	bl_v.add_child(_chat_log)

	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "輸入聊天訊息並按 Enter..."
	_chat_input.add_theme_font_size_override("font_size", 12)
	_chat_input.text_submitted.connect(func(txt: String):
		if txt.strip_edges() != "":
			GameState.add_log("[艾莉絲]: " + txt.strip_edges(), Color(0.98, 0.96, 0.82))
		_chat_input.text = ""
		_chat_input.release_focus()
	)
	bl_v.add_child(_chat_input)

	# 5. Bottom-Center LOL x RO Skill Bar + EXP Bar
	var bc_panel := PanelContainer.new()
	bc_panel.anchor_left = 0.5
	bc_panel.anchor_right = 0.5
	bc_panel.anchor_top = 1.0
	bc_panel.anchor_bottom = 1.0
	bc_panel.offset_left = -245
	bc_panel.offset_right = 245
	bc_panel.offset_top = -98
	bc_panel.offset_bottom = -12
	bc_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.12, 0.18, 0.90), Color(0.62, 0.54, 0.36), 10, 2))
	add_child(bc_panel)

	var bc_v := VBoxContainer.new()
	bc_v.add_theme_constant_override("separation", 6)
	bc_panel.add_child(bc_v)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	bc_v.add_child(row)

	var grid_tex: Texture2D = load("res://assets/ui/skill_icons_grid.png")
	var regions := [
		Rect2(0, 0, 256, 256),
		Rect2(256, 0, 256, 256),
		Rect2(0, 256, 256, 256),
		Rect2(256, 256, 256, 256)
	]
	var keys := ["Q", "W", "E", "R"]
	var titles := ["突刺", "挑斬", "旋風", "星落"]
	for i in 4:
		var atlas := AtlasTexture.new()
		atlas.atlas = grid_tex
		atlas.region = regions[i]
		var slot_d := _make_skill_slot(keys[i], titles[i], atlas, Color(0.22, 0.32, 0.48))
		_skill_slots.append(slot_d)
		row.add_child(slot_d["root"])

	# Space Dodge slot
	var dodge_d := _make_skill_slot("空白", "閃避", null, Color(0.20, 0.52, 0.62))
	_skill_slots.append(dodge_d)
	row.add_child(dodge_d["root"])

	# Potions 1 & 2
	var hp_pot := _make_utility_slot("1", "紅水", Color(0.84, 0.24, 0.28))
	_hp_pot_lbl = hp_pot["count"]
	row.add_child(hp_pot["root"])
	var mp_pot := _make_utility_slot("2", "藍水", Color(0.22, 0.54, 0.92))
	_mp_pot_lbl = mp_pot["count"]
	row.add_child(mp_pot["root"])

	var exp_res := _make_bar(Color(0.72, 0.38, 0.96), Color(0.12, 0.10, 0.18), 14)
	_exp_bar = exp_res["bar"]
	_exp_text = exp_res["label"]
	bc_v.add_child(exp_res["wrap"])

	# 6. Bottom-Right Quick Menu Buttons
	var br_hbox := HBoxContainer.new()
	br_hbox.anchor_left = 1.0
	br_hbox.anchor_right = 1.0
	br_hbox.anchor_top = 1.0
	br_hbox.anchor_bottom = 1.0
	br_hbox.offset_left = -332
	br_hbox.offset_right = -14
	br_hbox.offset_top = -54
	br_hbox.offset_bottom = -14
	br_hbox.add_theme_constant_override("separation", 6)
	add_child(br_hbox)

	for btn_cfg in [
		["裝備[C]", func(): request_toggle_equip.emit()],
		["抽外觀[G]", func(): request_open_gacha.emit()],
		["招王[B]", func(): request_respawn_boss.emit()],
		["說明[H]", func(): toggle_help_overlay()]
	]:
		var b := Button.new()
		b.text = btn_cfg[0]
		b.custom_minimum_size = Vector2(76, 36)
		b.pressed.connect(btn_cfg[1])
		br_hbox.add_child(b)

	# 7. Help Overlay (toggle with H)
	_help_panel = PanelContainer.new()
	_help_panel.anchor_left = 0.5
	_help_panel.anchor_right = 0.5
	_help_panel.anchor_top = 0.5
	_help_panel.anchor_bottom = 0.5
	_help_panel.offset_left = -250
	_help_panel.offset_right = 250
	_help_panel.offset_top = -170
	_help_panel.offset_bottom = 170
	_help_panel.visible = false
	_help_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.10, 0.16, 0.95), Color(0.86, 0.72, 0.40), 12, 2))
	add_child(_help_panel)

	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 8)
	_help_panel.add_child(hv)
	var htitle := Label.new()
	htitle.text = "操作與戰鬥連招說明"
	htitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	htitle.add_theme_font_size_override("font_size", 18)
	htitle.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	hv.add_child(htitle)

	var hbody := RichTextLabel.new()
	hbody.bbcode_enabled = true
	hbody.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbody.text = "[color=#e8f0ff]• [b]滑鼠右鍵點擊／按住[/b]：朝游標方向持續走位移動（亦支援方向鍵）\n• [b]滑鼠左鍵點擊／按住[/b]：朝游標方向持續三段劍技連擊（第3段擊退）\n• [b]Q 疾風突刺[/b]：命中後 1.8 秒內再按 Q 觸發「十字追擊斬」\n• [b]W 破空挑斬[/b]：短按將敵人「擊飛浮空」，長按蓄力施放「裂地重劈」\n• [b]E 劍刃風暴[/b]：360° 旋風連斬，對浮空/暈眩目標觸發「破防暴擊」\n• [b]R 蒼穹星落[/b]：朝游標方向召喚巨大星落光柱範圍重傷\n• [b]Space 空白鍵[/b]：閃避並取消攻擊硬直（無敵幀）\n• [b]C / I[/b]：開啟 6 部位裝備換裝面板（頭/臉/衣/褲/鞋/披風）\n• [b]F[/b]：與城鎮 NPC（米娜／露娜）互動｜[b]B[/b]：重新召喚野外 Boss[/color]"
	hv.add_child(hbody)

	var hclose := Button.new()
	hclose.text = "關閉 [H]"
	hclose.pressed.connect(func(): _help_panel.visible = false)
	hv.add_child(hclose)

func toggle_help_overlay() -> void:
	_help_panel.visible = not _help_panel.visible
	SfxManager.play("click")

func release_chat_focus() -> void:
	if _chat_input and _chat_input.has_focus():
		_chat_input.release_focus()

func _make_bar(fill_col: Color, bg_col: Color, h: int = 16) -> Dictionary:
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(180, h)
	var bar := ProgressBar.new()
	bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar.show_percentage = false
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = bg_col
	sb_bg.set_corner_radius_all(3)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = fill_col
	sb_fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", sb_bg)
	bar.add_theme_stylebox_override("fill", sb_fill)
	wrap.add_child(bar)

	var lbl := Label.new()
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 3)
	wrap.add_child(lbl)
	return {"wrap": wrap, "bar": bar, "label": lbl}

func _make_skill_slot(key_txt: String, title_txt: String, tex: Texture2D, fallback_col: Color) -> Dictionary:
	var root := PanelContainer.new()
	root.custom_minimum_size = Vector2(56, 56)
	var sb := _panel_style(Color(0.12, 0.14, 0.20), Color(0.55, 0.58, 0.68), 6, 2)
	sb.set_content_margin_all(2)
	root.add_theme_stylebox_override("panel", sb)

	var box := Control.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(box)

	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		box.add_child(tr)
	else:
		var cr := ColorRect.new()
		cr.color = fallback_col
		cr.set_anchors_preset(Control.PRESET_FULL_RECT)
		box.add_child(cr)

	var cd_mask := ColorRect.new()
	cd_mask.color = Color(0.04, 0.05, 0.08, 0.72)
	cd_mask.set_anchors_preset(Control.PRESET_FULL_RECT)
	cd_mask.visible = false
	box.add_child(cd_mask)

	var cd_lbl := Label.new()
	cd_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cd_lbl.add_theme_font_size_override("font_size", 16)
	cd_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	cd_lbl.add_theme_constant_override("outline_size", 4)
	cd_lbl.visible = false
	box.add_child(cd_lbl)

	var key_lbl := Label.new()
	key_lbl.text = key_txt
	key_lbl.position = Vector2(3, 1)
	key_lbl.add_theme_font_size_override("font_size", 11)
	key_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
	key_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	key_lbl.add_theme_constant_override("outline_size", 3)
	box.add_child(key_lbl)

	var name_lbl := Label.new()
	name_lbl.text = title_txt
	name_lbl.anchor_top = 1.0
	name_lbl.anchor_bottom = 1.0
	name_lbl.anchor_right = 1.0
	name_lbl.offset_top = -15
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	name_lbl.add_theme_constant_override("outline_size", 3)
	box.add_child(name_lbl)

	return {"root": root, "style": sb, "mask": cd_mask, "cd_lbl": cd_lbl}

func _make_utility_slot(key_txt: String, title_txt: String, tint: Color) -> Dictionary:
	var root := PanelContainer.new()
	root.custom_minimum_size = Vector2(46, 56)
	var sb := _panel_style(Color(0.12, 0.14, 0.20), Color(0.50, 0.52, 0.60), 6, 2)
	sb.set_content_margin_all(2)
	root.add_theme_stylebox_override("panel", sb)

	var box := Control.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(box)

	var cr := ColorRect.new()
	cr.color = tint.darkened(0.35)
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_child(cr)

	var key_lbl := Label.new()
	key_lbl.text = key_txt
	key_lbl.position = Vector2(3, 1)
	key_lbl.add_theme_font_size_override("font_size", 11)
	key_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
	key_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	key_lbl.add_theme_constant_override("outline_size", 3)
	box.add_child(key_lbl)

	var title_lbl := Label.new()
	title_lbl.text = title_txt
	title_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 12)
	title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	title_lbl.add_theme_constant_override("outline_size", 3)
	box.add_child(title_lbl)

	var cnt_lbl := Label.new()
	cnt_lbl.anchor_top = 1.0
	cnt_lbl.anchor_bottom = 1.0
	cnt_lbl.anchor_right = 1.0
	cnt_lbl.offset_top = -15
	cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cnt_lbl.add_theme_font_size_override("font_size", 11)
	cnt_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	cnt_lbl.add_theme_constant_override("outline_size", 3)
	box.add_child(cnt_lbl)

	return {"root": root, "count": cnt_lbl}

func _process(_dt: float) -> void:
	if _player == null:
		return
	# Update coordinates & zone name
	var p := _player.global_position
	var zone := "古遺跡草原"
	if p.x < -11.5 and p.z > 11.5:
		zone = "前哨小鎮"
	elif p.x > 10.5 and p.z < -10.5:
		zone = "蒼嵐祭壇"
	_coord_lbl.text = "%s (%d, %d)" % [zone, int(round(p.x)), int(round(p.z))]

	# Update skill cooldowns
	var sk := _player.get_skill_state()
	_update_slot(_skill_slots[0], sk["cd_q"], sk["q_ready"])
	_update_slot(_skill_slots[1], sk["cd_w"], sk["w_charging"])
	_update_slot(_skill_slots[2], sk["cd_e"], false)
	_update_slot(_skill_slots[3], sk["cd_r"], false)
	_update_slot(_skill_slots[4], sk["cd_dodge"], false)

	# Update Boss bar visibility
	var boss: EnemyBase = null
	if _enemies_root:
		for e in _enemies_root.get_children():
			if e is EnemyBase and e.kind == "boss" and not e.is_dead:
				boss = e
				break
	if boss != null and (boss.global_position.distance_to(p) < 20.0 or boss.hp < boss.max_hp):
		_boss_panel.visible = true
		_boss_hp_bar.max_value = boss.max_hp
		_boss_hp_bar.value = boss.hp
		_boss_hp_lbl.text = "%d / %d" % [boss.hp, boss.max_hp]
	else:
		_boss_panel.visible = false

func _update_slot(slot_d: Dictionary, cd: float, highlight: bool) -> void:
	var mask: ColorRect = slot_d["mask"]
	var lbl: Label = slot_d["cd_lbl"]
	var sb: StyleBoxFlat = slot_d["style"]
	if cd > 0.05 and not highlight:
		mask.visible = true
		lbl.visible = true
		lbl.text = "%.1f" % cd
	else:
		mask.visible = false
		lbl.visible = false
	sb.border_color = Color(1.0, 0.85, 0.22) if highlight else Color(0.55, 0.58, 0.68)

func _refresh_stats() -> void:
	var st := GameState.get_total_stats()
	_lbl_lvl.text = "  Lv.%d" % GameState.level
	_lbl_gold.text = "%d G" % GameState.gold
	_hp_bar.max_value = st["max_hp"]
	_hp_bar.value = GameState.hp
	_hp_text.text = "%d / %d" % [GameState.hp, st["max_hp"]]
	_mp_bar.max_value = st["max_mp"]
	_mp_bar.value = GameState.mp
	_mp_text.text = "%d / %d" % [GameState.mp, st["max_mp"]]
	_exp_bar.max_value = GameState.exp_to_next
	_exp_bar.value = GameState.exp
	_exp_text.text = "EXP %d / %d" % [GameState.exp, GameState.exp_to_next]
	_hp_pot_lbl.text = "x%d" % GameState.potions_hp
	_mp_pot_lbl.text = "x%d" % GameState.potions_mp

func _refresh_quest() -> void:
	if GameState.quest_claimed:
		_quest_lbl.text = "[color=#ffd966][b]★ 遺跡掃蕩（已完成）[/b][/color]\n[color=#a8e6a3]可按 [B] 重新召喚魔狼王刷裝備！[/color]"
	elif GameState.is_quest_ready_to_claim():
		_quest_lbl.text = "[color=#ffd966][b]★ 遺跡掃蕩（目標達成！）[/b][/color]\n[color=#7dff88]回西南小鎮找「米娜」[F] 領賞！[/color]"
	else:
		_quest_lbl.text = "[color=#ffd966][b]★ 任務：遺跡掃蕩[/b][/color]\n• 藍史萊姆 %d / 5\n• 遺跡荒狼 %d / 3\n• 蒼嵐魔狼王 %d / 1" % [
			GameState.quest_slimes, GameState.quest_wolves, GameState.quest_boss
		]

func _on_log_message(txt: String, col: Color) -> void:
	_chat_log.append_text("[color=#%s]%s[/color]\n" % [col.to_html(false), txt])

func _on_damage_number(world_pos: Vector3, amount: int, is_crit: bool, label: String) -> void:
	if _world_overlay:
		_world_overlay.add_damage_number(world_pos, amount, is_crit, label)


class _WorldOverlay extends Control:
	var _player: Player
	var _cam: IsoCamera
	var _enemies_root: Node3D
	var _loot_root: Node3D
	var _dmg_pops: Array[Dictionary] = []
	var _font: Font

	func _ready() -> void:
		_font = ThemeDB.fallback_font
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["Microsoft JhengHei", "Noto Sans TC", "SimHei"])
		_font = sf

	func setup(p: Player, cam: IsoCamera, er: Node3D, lr: Node3D) -> void:
		_player = p
		_cam = cam
		_enemies_root = er
		_loot_root = lr

	func add_damage_number(world_pos: Vector3, amount: int, is_crit: bool, label: String) -> void:
		_dmg_pops.append({
			"pos": world_pos + Vector3(randf_range(-0.25, 0.25), 0.0, randf_range(-0.25, 0.25)),
			"amount": amount,
			"crit": is_crit,
			"label": label,
			"age": 0.0,
			"dur": 0.92
		})

	func _process(dt: float) -> void:
		for i in range(_dmg_pops.size() - 1, -1, -1):
			_dmg_pops[i]["age"] += dt
			_dmg_pops[i]["pos"] += Vector3(0.0, dt * 1.15, 0.0)
			if _dmg_pops[i]["age"] >= _dmg_pops[i]["dur"]:
				_dmg_pops.remove_at(i)
		queue_redraw()

	func _draw() -> void:
		if _cam == null:
			return
		var sz := size

		# Player overhead tag
		if _player and is_instance_valid(_player):
			var p2 := _cam.world_to_hud(_player.global_position + Vector3(0, 1.65, 0), sz)
			var st := GameState.get_total_stats()
			_draw_overhead_bar(p2, "艾莉絲 Lv.%d" % GameState.level, GameState.hp, st["max_hp"], Color(0.32, 0.88, 0.36), 54.0)

		# NPC tags
		for npc in get_tree().get_nodes_in_group("npcs"):
			if not is_instance_valid(npc):
				continue
			var n2 := _cam.world_to_hud(npc.global_position + Vector3(0, 1.88, 0), sz)
			var n_short := "米娜" if npc.get_meta("npc_id", "") == "mina" else "露娜"
			_draw_outlined_text(n2 + Vector2(0, -18), n_short, 14, Color(0.55, 0.92, 1.0))
			if _player and _player.global_position.distance_to(npc.global_position) < 4.2:
				var hint: String = npc.get_meta("npc_hint", "[F] 互動")
				_draw_outlined_text(n2 + Vector2(0, -2), hint, 12, Color(1.0, 0.92, 0.42))

		# Loot labels
		if _loot_root:
			for item in _loot_root.get_children():
				if item is LootDrop:
					var l2 := _cam.world_to_hud(item.global_position + Vector3(0, 1.0, 0), sz)
					_draw_outlined_text(l2, item.get_label_text(), 12, item.get_rarity_color())

		# Enemy overhead HP bars
		if _enemies_root:
			for e in _enemies_root.get_children():
				if e is EnemyBase and not e.is_dead:
					var h_off := 2.35 if e.kind == "boss" else (1.35 if e.kind == "wolf" else 1.05)
					var e2 := _cam.world_to_hud(e.global_position + Vector3(0, h_off, 0), sz)
					var bar_w := 86.0 if e.kind == "boss" else 48.0
					var lbl := "" if e.kind != "boss" else "蒼嵐魔狼王"
					_draw_overhead_bar(e2, lbl, e.hp, e.max_hp, Color(0.92, 0.22, 0.24), bar_w)
					if e.airborne_timer > 0.0:
						_draw_outlined_text(e2 + Vector2(0, -14), "浮空!", 11, Color(1.0, 0.86, 0.32))
					elif e.stun_timer > 0.0:
						_draw_outlined_text(e2 + Vector2(0, -14), "暈眩!", 11, Color(0.65, 0.85, 1.0))

		# Floating damage numbers
		for pop in _dmg_pops:
			var u: float = pop["age"] / pop["dur"]
			var alpha := 1.0 if u < 0.65 else clampf(1.0 - (u - 0.65) / 0.35, 0.0, 1.0)
			var p2 := _cam.world_to_hud(pop["pos"], sz)
			var is_crit: bool = pop["crit"]
			var fsize := 28 if is_crit else 20
			var col := Color(1.0, 0.82, 0.22, alpha) if is_crit else Color(1.0, 0.36, 0.22, alpha)
			if pop["label"] == "受傷":
				col = Color(0.96, 0.24, 0.28, alpha)
			if pop["label"] != "":
				_draw_outlined_text(p2 + Vector2(0, -fsize + 2), pop["label"], 13, Color(1.0, 0.96, 0.72, alpha))
			var num_str := "-%d" % pop["amount"] if pop["label"] == "受傷" else "%d" % pop["amount"]
			_draw_outlined_text(p2, num_str, fsize, col)

	func _draw_overhead_bar(center: Vector2, title: String, cur: int, mx: int, fill_col: Color, w: float) -> void:
		if title != "":
			_draw_outlined_text(center + Vector2(0, -10), title, 12, Color(0.96, 0.98, 1.0))
		var r := Rect2(center.x - w * 0.5, center.y - 3.0, w, 6.0)
		draw_rect(r.grow(1.5), Color(0.05, 0.05, 0.08, 0.90))
		draw_rect(r, Color(0.18, 0.14, 0.16, 0.90))
		var ratio := clampf(float(cur) / maxf(1.0, float(mx)), 0.0, 1.0)
		draw_rect(Rect2(r.position.x, r.position.y, w * ratio, 6.0), fill_col)

	func _draw_outlined_text(pos: Vector2, txt: String, fsize: int, col: Color) -> void:
		var ts := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var draw_p := Vector2(pos.x - ts.x * 0.5, pos.y)
		var black := Color(0.05, 0.04, 0.08, col.a)
		var out_px := 5 if fsize >= 20 else 3
		draw_string_outline(_font, draw_p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, out_px, black)
		draw_string(_font, draw_p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)


class _MinimapDraw extends Control:
	var _player: Player
	var _enemies_root: Node3D

	func setup(p: Player, er: Node3D) -> void:
		_player = p
		_enemies_root = er

	func _process(_dt: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var r := size.x * 0.5
		var c := size * 0.5
		# Base circle
		draw_circle(c, r, Color(0.24, 0.44, 0.24, 1.0))
		# Town SW circle
		draw_circle(c + Vector2(-r * 0.56, r * 0.56), r * 0.24, Color(0.56, 0.58, 0.54, 0.95))
		# Boss NE altar
		draw_circle(c + Vector2(r * 0.56, -r * 0.56), r * 0.22, Color(0.32, 0.52, 0.72, 0.95))
		# Path line
		draw_line(c + Vector2(-r * 0.56, r * 0.56), c + Vector2(r * 0.56, -r * 0.56), Color(0.76, 0.62, 0.38, 0.85), 4.0)

		var map_scale := (r - 8.0) / 32.0
		# NPCs (blue dots)
		for npc in get_tree().get_nodes_in_group("npcs"):
			if is_instance_valid(npc):
				var np := c + Vector2(npc.global_position.x, npc.global_position.z) * map_scale
				draw_circle(np, 3.5, Color(0.35, 0.82, 1.0))

		# Enemies (red / boss gold-purple)
		if _enemies_root:
			for e in _enemies_root.get_children():
				if e is EnemyBase and not e.is_dead:
					var ep := c + Vector2(e.global_position.x, e.global_position.z) * map_scale
					if e.kind == "boss":
						draw_circle(ep, 5.5, Color(1.0, 0.35, 0.72))
					else:
						draw_circle(ep, 2.8, Color(1.0, 0.28, 0.26))

		# Player (bright green dot)
		if _player and is_instance_valid(_player):
			var pp := c + Vector2(_player.global_position.x, _player.global_position.z) * map_scale
			draw_circle(pp, 4.5, Color(0.35, 1.0, 0.42))
			draw_circle(pp, 5.5, Color(1.0, 1.0, 1.0, 0.85), false, 1.5)

		# Outer gold border ring
		draw_circle(c, r - 1.5, Color(0.78, 0.66, 0.38), false, 3.0)
