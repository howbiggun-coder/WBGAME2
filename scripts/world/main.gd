extends Node

@onready var pixel_container: SubViewportContainer = $PixelViewContainer
@onready var pixel_vp: SubViewport = $PixelViewContainer/PixelViewport
@onready var iso_camera: IsoCamera = $PixelViewContainer/PixelViewport/IsoCamera
@onready var world_builder: WorldBuilder = $PixelViewContainer/PixelViewport/WorldBuilder
@onready var vfx_manager: VfxManager = $PixelViewContainer/PixelViewport/VfxManager
@onready var loot_root: Node3D = $PixelViewContainer/PixelViewport/LootRoot
@onready var enemies_root: Node3D = $PixelViewContainer/PixelViewport/EnemiesRoot
@onready var player: Player = $PixelViewContainer/PixelViewport/Player

@onready var hud: Hud = $HudLayer/Hud
@onready var equip_panel: EquipmentPanel = $HudLayer/EquipmentPanel
@onready var npc_dialog: NpcDialogPanel = $HudLayer/NpcDialogPanel

func _ready() -> void:
	iso_camera.subviewport = pixel_vp
	iso_camera.viewport_container = pixel_container
	iso_camera.follow_target = player
	player.iso_camera = iso_camera
	player.vfx = vfx_manager
	player.position = Vector3(-17.5, 0.0, 17.5)
	player.facing_yaw = deg_to_rad(135.0)
	iso_camera.snap_to_target()

	world_builder.player_ref = player
	world_builder.camera_ref = iso_camera
	world_builder.build_world(enemies_root, loot_root, vfx_manager)

	hud.setup(player, iso_camera, enemies_root, loot_root)
	equip_panel.setup(player)
	npc_dialog.setup(player)

	player.interacted_with_npc.connect(_on_player_interact_npc)
	hud.request_toggle_equip.connect(_toggle_equip_panel)
	hud.request_open_gacha.connect(_open_gacha_dialog)
	hud.request_respawn_boss.connect(_respawn_boss)

	GameState.add_log("歡迎來到《艾莉絲的遺跡冒險》MVP！按住右鍵持續移動、按住左鍵持續連擊、QWER 技能、Space 閃避、C 開裝備。", Color(0.65, 0.92, 1.0))

	if OS.get_cmdline_user_args().has("--verify-shots"):
		_run_verify_shots()
	elif OS.get_cmdline_user_args().has("--verify-input"):
		_run_verify_input()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hud.release_chat_focus()

	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("toggle_equip"):
			_toggle_equip_panel()
			return
		elif event.is_action_pressed("toggle_gacha"):
			_open_gacha_dialog()
			return
		elif event.is_action_pressed("toggle_help"):
			hud.toggle_help_overlay()
			return
		elif event.is_action_pressed("respawn_boss"):
			_respawn_boss()
			return

	player.handle_world_input(event)

func _toggle_equip_panel() -> void:
	equip_panel.visible = not equip_panel.visible
	player.input_blocked = equip_panel.visible or npc_dialog.visible
	SfxManager.play("click")

func _open_gacha_dialog() -> void:
	equip_panel.visible = false
	npc_dialog.open_for_npc("luna", "露娜（外觀預覽試抽）")
	player.input_blocked = true

func _on_player_interact_npc(npc_node: Node) -> void:
	var npc_id: String = npc_node.get_meta("npc_id", "mina")
	var npc_name: String = npc_node.get_meta("npc_name", "NPC")
	equip_panel.visible = false
	npc_dialog.open_for_npc(npc_id, npc_name)
	player.input_blocked = true

func _respawn_boss() -> void:
	for e in enemies_root.get_children():
		if e is EnemyBase and e.kind == "boss":
			e.respawn()
			GameState.add_log("蒼嵐魔狼王 已重新降臨東北遺跡祭壇！", Color(0.55, 0.88, 1.0))
			SfxManager.play("skill_r")

func _run_verify_shots() -> void:
	var out_dir := "C:/Users/吾本/.gemini/antigravity/brain/1fef88d6-79a2-4afc-a3f2-e618c4334cac/scratch/verify_shots"
	DirAccess.make_dir_recursive_absolute(out_dir)

	# Shot 1: Town start
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "/shot_01_town_start.png")

	# Shot 2: Combat at central ruins with slime & slash arc + damage numbers
	player.global_position = Vector3(-4.2, 0.0, 3.8)
	player.facing_yaw = deg_to_rad(55.0)
	iso_camera.snap_to_target()
	await get_tree().create_timer(0.20).timeout
	var target_e: EnemyBase = null
	for e in enemies_root.get_children():
		if e is EnemyBase and e.kind == "slime" and not e.is_dead:
			e.global_position = Vector3(-2.6, 0.0, 2.5)
			target_e = e
			break
	if target_e:
		player.facing_yaw = atan2(target_e.global_position.x - player.global_position.x, target_e.global_position.z - player.global_position.z)
		vfx_manager.spawn_slash_arc(player.global_position + Vector3(0, 0.8, 0), player.facing_yaw, 2.45, Color(1.0, 0.96, 0.72), Color(0.35, 0.85, 1.0), false)
		target_e.take_damage(145, true, Vector3(0.7, 0, -0.5) * 2.5, 0.4, 0.0, "暴擊!")
	await get_tree().create_timer(0.08).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "/shot_02_combat_ruins.png")

	# Shot 3: 6-slot equipment panel open with upgraded gear on character
	GameState.add_item_to_inventory("head_valkyrie", true)
	GameState.add_item_to_inventory("body_paladin", true)
	GameState.add_item_to_inventory("pants_crimson", true)
	GameState.add_item_to_inventory("boots_wind", true)
	GameState.add_item_to_inventory("cape_crimson", true)
	GameState.equip_item("head_valkyrie")
	GameState.equip_item("face_goggles")
	GameState.equip_item("body_paladin")
	GameState.equip_item("pants_crimson")
	GameState.equip_item("boots_wind")
	GameState.equip_item("cape_crimson")
	equip_panel.visible = true
	await get_tree().create_timer(0.22).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "/shot_03_equipment_panel.png")

	# Shot 4: Boss arena fight with Starfall R + Boss HP bar + telegraph
	equip_panel.visible = false
	player.global_position = Vector3(14.5, 0.0, -14.5)
	player.facing_yaw = deg_to_rad(135.0)
	iso_camera.snap_to_target()
	var boss_e: EnemyBase = null
	for e in enemies_root.get_children():
		if e is EnemyBase and e.kind == "boss":
			boss_e = e
			break
	if boss_e:
		boss_e.global_position = Vector3(17.8, 0.0, -17.8)
		vfx_manager.spawn_telegraph_circle(boss_e.global_position, 4.4, 0.9)
		vfx_manager.spawn_starfall_pillar(boss_e.global_position)
		vfx_manager.spawn_ring_shockwave(boss_e.global_position, Color(1.0, 0.85, 0.30), 3.8, 0.45)
		boss_e.take_damage(320, true, Vector3.ZERO, 0.0, 0.0, "星落!")
	await get_tree().create_timer(0.12).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "/shot_04_boss_fight.png")

	print("VERIFY_SHOTS_DONE")
	get_tree().quit(0)

func _run_verify_input() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

	# Move player near central ruins slime to test both RMB movement & LMB melee attack
	var start_pos := Vector3(-6.0, 0.0, 4.0)
	player.global_position = start_pos
	iso_camera.snap_to_target()
	await get_tree().create_timer(0.1).timeout

	# 1. Inject Right Mouse Button click at right-upper screen area to move
	var rmb_down := InputEventMouseButton.new()
	rmb_down.button_index = MOUSE_BUTTON_RIGHT
	rmb_down.pressed = true
	rmb_down.position = Vector2(900, 260)
	get_viewport().push_input(rmb_down)

	var rmb_up := InputEventMouseButton.new()
	rmb_up.button_index = MOUSE_BUTTON_RIGHT
	rmb_up.pressed = false
	rmb_up.position = Vector2(900, 260)
	get_viewport().push_input(rmb_up)

	await get_tree().create_timer(0.55).timeout
	var moved_dist := player.global_position.distance_to(start_pos)
	print("INPUT_TEST_MOVED_DIST=", moved_dist)

	# 2. Place a slime right next to player and inject Left Mouse Button attack toward it
	var slime: EnemyBase = null
	for e in enemies_root.get_children():
		if e is EnemyBase and e.kind == "slime" and not e.is_dead:
			slime = e
			break
	var slime_hp_before := 0
	var slime_hp_after := 0
	if slime != null:
		slime.global_position = player.global_position + Vector3(1.5, 0.0, 0.0)
		slime_hp_before = slime.hp
		var click_pos := iso_camera.world_to_hud(slime.global_position, Vector2(get_window().size))
		var lmb_down := InputEventMouseButton.new()
		lmb_down.button_index = MOUSE_BUTTON_LEFT
		lmb_down.pressed = true
		lmb_down.position = click_pos
		get_viewport().push_input(lmb_down)
		await get_tree().create_timer(0.12).timeout
		slime_hp_after = slime.hp
		print("INPUT_TEST_SLIME_HP=", slime_hp_before, "->", slime_hp_after, " ACTION=", player.action_state)

	if moved_dist > 1.5 and slime != null and slime_hp_after < slime_hp_before:
		print("VERIFY_INPUT_OK")
		get_tree().quit(0)
	else:
		print("VERIFY_INPUT_FAIL")
		get_tree().quit(1)
