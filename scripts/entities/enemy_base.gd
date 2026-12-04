class_name EnemyBase
extends CharacterBody3D

signal enemy_died(enemy: EnemyBase)

@export var kind: String = "slime" # "slime", "wolf", "boss"
var display_name: String = "藍史萊姆"
var level: int = 5
var max_hp: int = 110
var hp: int = 110
var atk: int = 14
var move_spd: float = 2.6
var aggro_range: float = 9.0
var atk_range: float = 1.9
var exp_reward: int = 35
var gold_reward: int = 24

var spawn_pos: Vector3 = Vector3.ZERO
var vfx: VfxManager
var loot_parent: Node3D

var _visual_root: Node3D
var _body_pivot: Node3D
var _col_shape: CollisionShape3D

var is_dead: bool = false
var ai_state: String = "idle" # idle, chase, windup, recover, dead
var state_timer: float = 0.0
var atk_cooldown: float = 0.0
var boss_pattern: int = 0
var windup_dir: Vector3 = Vector3.FORWARD
var windup_target: Vector3 = Vector3.ZERO

var hit_flash_timer: float = 0.0
var airborne_timer: float = 0.0
var airborne_dur: float = 0.7
var stun_timer: float = 0.0
var kb_vel: Vector3 = Vector3.ZERO
var anim_t: float = 0.0
var patrol_dir: Vector3 = Vector3.ZERO
var patrol_timer: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1
	spawn_pos = global_position
	_configure_stats()
	_build_visual_and_col()

func _configure_stats() -> void:
	match kind:
		"slime":
			display_name = "藍史萊姆"
			level = 5
			max_hp = 115
			atk = 13
			move_spd = 2.4
			aggro_range = 8.5
			atk_range = 1.85
			exp_reward = 32
			gold_reward = 22
		"wolf":
			display_name = "遺跡荒狼"
			level = 10
			max_hp = 230
			atk = 22
			move_spd = 4.2
			aggro_range = 10.5
			atk_range = 2.4
			exp_reward = 62
			gold_reward = 45
		"boss":
			display_name = "蒼嵐魔狼王"
			level = 20
			max_hp = 1250
			atk = 36
			move_spd = 4.6
			aggro_range = 13.5
			atk_range = 3.4
			exp_reward = 260
			gold_reward = 220
	hp = max_hp

func _build_visual_and_col() -> void:
	_col_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	if kind == "boss":
		cap.radius = 0.95
		cap.height = 2.0
		_col_shape.position = Vector3(0, 1.0, 0)
	elif kind == "wolf":
		cap.radius = 0.50
		cap.height = 1.15
		_col_shape.position = Vector3(0, 0.58, 0)
	else:
		cap.radius = 0.44
		cap.height = 0.90
		_col_shape.position = Vector3(0, 0.45, 0)
	_col_shape.shape = cap
	add_child(_col_shape)

	var res := EnemyVisuals.build_slime() if kind == "slime" else EnemyVisuals.build_wolf(kind == "boss")
	_visual_root = res["root"]
	_body_pivot = res["body"]
	add_child(_visual_root)

func _physics_process(dt: float) -> void:
	if is_dead:
		state_timer -= dt
		if state_timer <= 0.0 and kind != "boss":
			respawn()
		return

	anim_t += dt
	atk_cooldown = maxf(0.0, atk_cooldown - dt)

	if hit_flash_timer > 0.0:
		hit_flash_timer -= dt
		PixelMat.set_tree_hit_flash(_body_pivot, clampf(hit_flash_timer / 0.14, 0.0, 1.0))

	# Airborne & stun handling
	if airborne_timer > 0.0:
		airborne_timer = maxf(0.0, airborne_timer - dt)
		var u := 1.0 - (airborne_timer / maxf(0.1, airborne_dur))
		_body_pivot.position.y = sin(u * PI) * 1.45
	else:
		_body_pivot.position.y = move_toward(_body_pivot.position.y, 0.0, dt * 8.0)

	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - dt)

	# Knockback decay
	if kb_vel.length() > 0.1:
		velocity = kb_vel
		kb_vel = kb_vel.move_toward(Vector3.ZERO, dt * 18.0)
		move_and_slide()
		_animate_enemy(0.0)
		return

	if airborne_timer > 0.0 or stun_timer > 0.0:
		velocity = Vector3.ZERO
		_animate_enemy(0.0)
		return

	var player := _get_player()
	var dist_to_player := 999.0
	var to_player := Vector3.ZERO
	if player != null:
		to_player = player.global_position - global_position
		to_player.y = 0.0
		dist_to_player = to_player.length()

	# Keep safe town area protected (SW corner x < -11 and z > 11)
	if player != null and player.global_position.x < -11.5 and player.global_position.z > 11.5:
		dist_to_player = 999.0

	match ai_state:
		"idle":
			if dist_to_player <= aggro_range:
				ai_state = "chase"
			else:
				_process_patrol(dt)
		"chase":
			if dist_to_player > aggro_range * 1.65 or global_position.distance_to(spawn_pos) > 16.0:
				ai_state = "idle"
			elif dist_to_player <= atk_range and atk_cooldown <= 0.0:
				_begin_windup(player, to_player)
			elif dist_to_player > 0.2:
				var dir := to_player.normalized()
				velocity = dir * move_spd
				_face_dir(dir, dt)
				move_and_slide()
				_animate_enemy(1.0)
		"windup":
			velocity = Vector3.ZERO
			state_timer -= dt
			_animate_enemy(0.0)
			if state_timer <= 0.0:
				_execute_attack(player)
		"recover":
			velocity = Vector3.ZERO
			state_timer -= dt
			_animate_enemy(0.0)
			if state_timer <= 0.0:
				ai_state = "chase"

func _process_patrol(dt: float) -> void:
	patrol_timer -= dt
	if patrol_timer <= 0.0:
		patrol_timer = randf_range(1.6, 3.2)
		var back := spawn_pos - global_position
		back.y = 0.0
		if back.length() > 3.5:
			patrol_dir = back.normalized()
		elif randf() < 0.55:
			var ang := randf() * TAU
			patrol_dir = Vector3(cos(ang), 0.0, sin(ang))
		else:
			patrol_dir = Vector3.ZERO
	if patrol_dir.length() > 0.1:
		velocity = patrol_dir * (move_spd * 0.45)
		_face_dir(patrol_dir, dt)
		move_and_slide()
		_animate_enemy(0.45)
	else:
		velocity = Vector3.ZERO
		_animate_enemy(0.0)

func _begin_windup(player: Node3D, to_player: Vector3) -> void:
	ai_state = "windup"
	windup_dir = to_player.normalized() if to_player.length() > 0.05 else Vector3.FORWARD
	windup_target = player.global_position if player else global_position + windup_dir * 2.0
	_visual_root.rotation.y = atan2(windup_dir.x, windup_dir.z)

	if kind == "slime":
		state_timer = 0.55
		if vfx:
			vfx.spawn_telegraph_circle(global_position, 1.9, 0.55)
	elif kind == "wolf":
		state_timer = 0.62
		if vfx:
			vfx.spawn_telegraph_line(global_position, _visual_root.rotation.y, 4.2, 1.3, 0.62)
	else:
		# Boss 3-skill cycle
		boss_pattern = (boss_pattern + 1) % 3
		if boss_pattern == 0:
			state_timer = 0.72
			if vfx:
				vfx.spawn_telegraph_circle(global_position + windup_dir * 1.8, 2.8, 0.72)
		elif boss_pattern == 1:
			state_timer = 0.85
			if vfx:
				vfx.spawn_telegraph_line(global_position, _visual_root.rotation.y, 7.5, 2.1, 0.85)
		else:
			state_timer = 1.05
			if vfx:
				vfx.spawn_telegraph_circle(global_position, 4.5, 1.05)

func _execute_attack(player: Node3D) -> void:
	ai_state = "recover"
	state_timer = 0.55 if kind != "boss" else 0.75
	atk_cooldown = 1.4 if kind != "boss" else 1.55

	if kind == "slime":
		if vfx:
			vfx.spawn_ring_shockwave(global_position, Color(0.35, 0.82, 1.0), 1.9, 0.25)
		if player and player.global_position.distance_to(global_position) <= 2.05:
			player.take_damage(atk, player.global_position - global_position)
	elif kind == "wolf":
		var dash_end := global_position + windup_dir * 3.4
		global_position = Vector3(clampf(dash_end.x, -29.5, 29.5), 0.0, clampf(dash_end.z, -29.5, 29.5))
		if vfx:
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.6, 0), _visual_root.rotation.y, 1.7, Color(1.0, 0.55, 0.35), Color(0.95, 0.22, 0.20), false)
		if player and _dist_to_segment(player.global_position, global_position - windup_dir * 3.4, global_position) <= 1.2:
			player.take_damage(atk, windup_dir)
	else:
		if boss_pattern == 0:
			var center := global_position + windup_dir * 1.8
			if vfx:
				vfx.spawn_slash_arc(global_position + Vector3(0, 0.9, 0), _visual_root.rotation.y, 3.0, Color(0.55, 0.92, 1.0), Color(0.22, 0.48, 1.0), false)
			if player and player.global_position.distance_to(center) <= 2.85:
				player.take_damage(atk, windup_dir)
		elif boss_pattern == 1:
			var start := global_position
			var end_p := global_position + windup_dir * 6.8
			global_position = Vector3(clampf(end_p.x, -29.5, 29.5), 0.0, clampf(end_p.z, -29.5, 29.5))
			if vfx:
				vfx.spawn_ring_shockwave(global_position, Color(0.35, 0.85, 1.0), 2.4, 0.3)
			if player and _dist_to_segment(player.global_position, start, global_position) <= 1.45:
				player.take_damage(int(atk * 1.25), windup_dir)
		else:
			if vfx:
				vfx.spawn_ring_shockwave(global_position, Color(0.35, 0.85, 1.0), 4.6, 0.4)
			if player and player.global_position.distance_to(global_position) <= 4.6:
				player.take_damage(int(atk * 1.35), player.global_position - global_position)

func _dist_to_segment(p: Vector3, a: Vector3, b: Vector3) -> float:
	var pa := Vector2(p.x - a.x, p.z - a.z)
	var ba := Vector2(b.x - a.x, b.z - a.z)
	var len_sq := ba.length_squared()
	if len_sq < 0.001:
		return pa.length()
	var h := clampf(pa.dot(ba) / len_sq, 0.0, 1.0)
	return (pa - ba * h).length()

func _animate_enemy(move_ratio: float) -> void:
	if kind == "slime":
		if ai_state == "windup":
			_body_pivot.scale = Vector3(1.25, 0.65, 1.25)
		else:
			var bounce := absf(sin(anim_t * (8.5 if move_ratio > 0.1 else 3.2)))
			_body_pivot.scale = Vector3(1.0 + (1.0 - bounce) * 0.10, 0.88 + bounce * 0.22, 1.0 + (1.0 - bounce) * 0.10)
			if airborne_timer <= 0.0:
				_body_pivot.position.y = bounce * (0.24 if move_ratio > 0.1 else 0.06)
	else:
		var base_s := 2.05 if kind == "boss" else 1.0
		var bob := absf(sin(anim_t * 11.0)) * 0.09 * move_ratio
		if airborne_timer <= 0.0:
			_body_pivot.position.y = bob
		_body_pivot.scale = Vector3.ONE * base_s

func _face_dir(dir: Vector3, dt: float) -> void:
	if dir.length_squared() > 0.001:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, atan2(dir.x, dir.z), clampf(dt * 10.0, 0.0, 1.0))

func take_damage(amount: int, is_crit: bool, kb: Vector3, launch_time: float, stun_time: float, label: String = "") -> void:
	if is_dead:
		return
	hp = maxi(0, hp - amount)
	hit_flash_timer = 0.14
	if kb.length() > 0.05:
		kb_vel = kb * (0.45 if kind == "boss" else 1.0)
	if launch_time > 0.0:
		var dur := launch_time * (0.55 if kind == "boss" else 1.0)
		airborne_timer = maxf(airborne_timer, dur)
		airborne_dur = maxf(0.25, airborne_timer)
	if stun_time > 0.0:
		stun_timer = maxf(stun_timer, stun_time * (0.65 if kind == "boss" else 1.0))

	if ai_state == "idle":
		ai_state = "chase"

	SfxManager.play("crit" if is_crit else "hit")
	if vfx:
		var spark_col := Color(1.0, 0.84, 0.30) if is_crit else Color(1.0, 0.96, 0.88)
		vfx.spawn_hit_sparks(global_position + Vector3(0, 0.8 if kind != "boss" else 1.4, 0), spark_col, 9 if is_crit else 6)

	var num_pos := global_position + Vector3(0, 2.85 if kind == "boss" else 1.35, 0)
	GameState.emit_damage_number(num_pos, amount, is_crit, label)

	if hp <= 0:
		_die()

func _die() -> void:
	is_dead = true
	ai_state = "dead"
	state_timer = 9.0
	visible = false
	_col_shape.disabled = true

	GameState.gold += gold_reward
	GameState.add_exp(exp_reward)
	GameState.record_kill(kind)
	if vfx:
		vfx.spawn_ring_shockwave(global_position, Color(0.45, 0.88, 1.0), 1.8 if kind != "boss" else 3.6, 0.38)
	_drop_loot()
	enemy_died.emit(self)

func _drop_loot() -> void:
	if loot_parent == null:
		return
	var pool: Array[String] = []
	var drop_chance := 0.72
	match kind:
		"slime":
			pool = ["head_slime_crown", "face_goggles", "pants_mithril"]
			drop_chance = 0.70
		"wolf":
			pool = ["head_wolf_helm", "face_eyepatch", "body_shadow", "pants_crimson", "boots_wind", "cape_crimson"]
			drop_chance = 0.88
		"boss":
			pool = ["cape_wolf_king", "boots_wolf", "body_paladin"]
			drop_chance = 1.0

	if kind == "boss":
		# Boss always drops 2 guaranteed epic/legendary pieces!
		_spawn_drop(pool[0], global_position + Vector3(-0.7, 0, 0.3))
		_spawn_drop(pool[1 + (randi() % 2)], global_position + Vector3(0.7, 0, -0.3))
	elif randf() <= drop_chance:
		var chosen := pool[randi() % pool.size()]
		_spawn_drop(chosen, global_position)

func _spawn_drop(item_id: String, pos: Vector3) -> void:
	var drop := LootDrop.new()
	drop.item_id = item_id
	drop.position = Vector3(pos.x, 0.0, pos.z)
	loot_parent.add_child(drop)

func respawn() -> void:
	is_dead = false
	hp = max_hp
	ai_state = "idle"
	airborne_timer = 0.0
	stun_timer = 0.0
	kb_vel = Vector3.ZERO
	global_position = spawn_pos
	visible = true
	_col_shape.disabled = false
	PixelMat.set_tree_hit_flash(_body_pivot, 0.0)

func _get_player() -> Node3D:
	var list := get_tree().get_nodes_in_group("player")
	if list.size() > 0:
		return list[0]
	return null
