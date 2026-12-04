class_name EquipmentPanel
extends Control

var _player: Player
var _slot_list: VBoxContainer
var _inv_list: VBoxContainer
var _stats_lbl: RichTextLabel

func setup(player: Player) -> void:
	_player = player
	_refresh()

func _ready() -> void:
	theme = _make_theme()
	_build_ui()
	GameState.equipment_changed.connect(_refresh)
	GameState.inventory_changed.connect(_refresh)
	GameState.stats_changed.connect(_refresh)

func _make_theme() -> Theme:
	var t := Theme.new()
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Microsoft JhengHei", "Noto Sans TC", "SimHei"])
	t.default_font = sf
	t.default_font_size = 14
	return t

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.08, 0.56)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var win := PanelContainer.new()
	win.anchor_left = 0.5
	win.anchor_right = 0.5
	win.anchor_top = 0.5
	win.anchor_bottom = 0.5
	win.offset_left = -450
	win.offset_right = 450
	win.offset_top = -265
	win.offset_bottom = 265
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.13, 0.19, 0.96)
	sb.border_color = Color(0.82, 0.68, 0.36)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(16)
	win.add_theme_stylebox_override("panel", sb)
	add_child(win)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	win.add_child(root_v)

	# Title bar
	var header := HBoxContainer.new()
	root_v.add_child(header)
	var title := Label.new()
	title.text = "角色裝備與 6 部位即時外觀（頭 / 臉 / 衣 / 褲 / 鞋 / 披風）"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "關閉 [C]"
	close_btn.pressed.connect(func():
		visible = false
		if _player:
			_player.input_blocked = false
		SfxManager.play("click")
	)
	header.add_child(close_btn)

	# Body 2 columns
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 16)
	root_v.add_child(cols)

	# Left column: 6 equipment slots + total stats
	var left_v := VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(390, 0)
	left_v.add_theme_constant_override("separation", 8)
	cols.add_child(left_v)

	var l_hdr := Label.new()
	l_hdr.text = "已穿戴裝備（點擊可卸下）"
	l_hdr.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	left_v.add_child(l_hdr)

	_slot_list = VBoxContainer.new()
	_slot_list.add_theme_constant_override("separation", 6)
	left_v.add_child(_slot_list)

	var stats_box := PanelContainer.new()
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.08, 0.09, 0.14, 0.90)
	s_sb.border_color = Color(0.36, 0.42, 0.56)
	s_sb.set_border_width_all(1)
	s_sb.set_corner_radius_all(8)
	s_sb.set_content_margin_all(10)
	stats_box.add_theme_stylebox_override("panel", s_sb)
	left_v.add_child(stats_box)

	_stats_lbl = RichTextLabel.new()
	_stats_lbl.bbcode_enabled = true
	_stats_lbl.fit_content = true
	_stats_lbl.scroll_active = false
	stats_box.add_child(_stats_lbl)

	# Right column: Inventory list
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 8)
	cols.add_child(right_v)

	var r_hdr := Label.new()
	r_hdr.text = "戰利品背包（點擊立即穿戴並改變 3D 外觀）"
	r_hdr.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	right_v.add_child(r_hdr)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(scroll)

	_inv_list = VBoxContainer.new()
	_inv_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_inv_list)

func _refresh() -> void:
	if not is_node_ready():
		return
	for c in _slot_list.get_children():
		c.queue_free()
	for c in _inv_list.get_children():
		c.queue_free()

	for slot in GameState.SLOTS:
		var slot_title: String = GameState.SLOT_NAMES[slot]
		var item_id: String = GameState.equipped.get(slot, "")
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 38)
		if item_id != "" and GameState.ITEM_DB.has(item_id):
			var d: Dictionary = GameState.ITEM_DB[item_id]
			var r_col: Color = GameState.RARITY_COLORS[int(d["rarity"])]
			btn.text = "【%s】%s  (%s)" % [slot_title, d["name"], _format_bonus(d)]
			btn.add_theme_color_override("font_color", r_col)
			btn.pressed.connect(func(): GameState.unequip_slot(slot))
		else:
			btn.text = "【%s】尚未穿戴裝備" % slot_title
			btn.add_theme_color_override("font_color", Color(0.55, 0.58, 0.65))
		_slot_list.add_child(btn)

	var st := GameState.get_total_stats()
	_stats_lbl.text = "[color=#ffe082][b]角色總能力[/b][/color]\n[color=#e4ecff]等級：Lv.%d    攻擊 ATK：%d    防禦 DEF：%d\n最大 HP：%d    最大 MP：%d    跑速：%.1f[/color]" % [
		GameState.level, st["atk"], st["def"], st["max_hp"], st["max_mp"], st["spd"]
	]

	for item_id in GameState.inventory:
		if not GameState.ITEM_DB.has(item_id):
			continue
		var d: Dictionary = GameState.ITEM_DB[item_id]
		var slot: String = d["slot"]
		var is_eq: bool = (GameState.equipped.get(slot, "") == item_id)
		var r_col: Color = GameState.RARITY_COLORS[int(d["rarity"])]
		var tag := " [已穿戴]" if is_eq else ""
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 48)
		btn.text = "[%s] %s%s\n%s" % [
			GameState.SLOT_NAMES[slot], d["name"], tag, _format_bonus(d)
		]
		btn.tooltip_text = d["desc"]
		btn.add_theme_color_override("font_color", r_col)
		btn.pressed.connect(func(): GameState.equip_item(item_id))
		_inv_list.add_child(btn)

func _format_bonus(d: Dictionary) -> String:
	var parts: Array[String] = []
	if int(d.get("atk", 0)) > 0: parts.append("ATK+%d" % int(d["atk"]))
	if int(d.get("def", 0)) > 0: parts.append("DEF+%d" % int(d["def"]))
	if int(d.get("hp", 0)) > 0: parts.append("HP+%d" % int(d["hp"]))
	if int(d.get("mp", 0)) > 0: parts.append("MP+%d" % int(d["mp"]))
	if float(d.get("spd", 0.0)) > 0.0: parts.append("SPD+%.1f" % float(d["spd"]))
	return " ".join(parts)
