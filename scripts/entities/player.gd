class_name Player
extends CharacterBody3D

signal interacted_with_npc(npc_node: Node)

var iso_camera: IsoCamera
var vfx: VfxManager

var visual: PlayerVisual
var facing_yaw: float = 0.0
var move_target: Vector3 = Vector3.ZERO
var has_move_target: bool = false
var rmb_held: bool = false
var lmb_held: bool = false

# Action / Combat states
var action_state: String = "idle"
var action_timer: float = 0.0
var combo_idx: int = 0
var combo_reset_timer: float = 0.0
var hitstop_timer: float = 0.0
var invuln_timer: float = 0.0
var flash_timer: float = 0.0

# Cooldowns & Skill mechanics
var cd_q: float = 0.0
var cd_w: float = 0.0
var cd_e: float = 0.0
var cd_r: float = 0.0
var cd_dodge: float = 0.0
var cd_atk: float = 0.0

var q_followup_timer: float = 0.0
var w_charging: bool = false
var w_charge_time: float = 0.0
var e_spin_ticks: int = 0
var e_spin_timer: float = 0.0
var r_pending: bool = false
var r_pending_pos: Vector3 = Vector3.ZERO
var r_pending_timer: float = 0.0

var dash_vel: Vector3 = Vector3.ZERO
var ghost_timer: float = 0.0
var regen_accum: float = 0.0
var step_click_cd: float = 0.0
var input_blocked: bool = false

func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.25
	col.shape = cap
	col.position = Vector3(0, 0.65, 0)
	add_child(col)

	visual = PlayerVisual.new()
	add_child(visual)

func handle_world_input(event: InputEvent) -> void:
	if input_blocked:
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			rmb_held = mb.pressed
			if mb.pressed:
				_set_move_to_mouse(true, mb.position)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if not _try_pickup_or_interact_at_mouse(mb.position):
					lmb_held = true
					_try_basic_attack(mb.position)
			else:
				lmb_held = false
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("dodge"):
			_try_dodge()
		elif event.is_action_pressed("skill_q"):
			_try_skill_q()
		elif event.is_action_pressed("skill_w"):
			_start_skill_w()
		elif event.is_action_pressed("skill_e"):
			_try_skill_e()
		elif event.is_action_pressed("skill_r"):
			_try_skill_r()
		elif event.is_action_pressed("potion_hp"):
			if GameState.use_hp_potion() and vfx:
				vfx.spawn_ring_shockwave(global_position, Color(0.35, 1.0, 0.55), 1.3, 0.32)
		elif event.is_action_pressed("potion_mp"):
			if GameState.use_mp_potion() and vfx:
				vfx.spawn_ring_shockwave(global_position, Color(0.35, 0.78, 1.0), 1.3, 0.32)
		elif event.is_action_pressed("interact"):
			_try_interact_nearest()
	elif event is InputEventKey and not event.pressed:
		if event.is_action_released("skill_w") and w_charging:
			_release_skill_w()

func _physics_process(dt: float) -> void:
	_tick_timers(dt)

	if hitstop_timer > 0.0:
		hitstop_timer -= dt
		return

	if rmb_held and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rmb_held = false
	if lmb_held and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		lmb_held = false

	if lmb_held and not input_blocked and not w_charging and cd_atk <= 0.0 and action_state in ["idle", "move"]:
		_try_basic_attack()

	if rmb_held and not input_blocked and not lmb_held and action_state in ["idle", "move", "skill_e"]:
		_set_move_to_mouse(false)

	if w_charging:
		w_charge_time += dt
		visual.set_charge_visible(true, w_charge_time / 0.65)
		_face_direction(_get_mouse_dir())
		if w_charge_time >= 0.72:
			_release_skill_w()

	if r_pending:
		r_pending_timer -= dt
		if r_pending_timer <= 0.0:
			_execute_starfall_impact(r_pending_pos)
			r_pending = false

	_process_spin_e(dt)
	_process_movement(dt)
	_auto_pickup_nearby()

	visual.rotation.y = lerp_angle(visual.rotation.y, facing_yaw, clampf(dt * 18.0, 0.0, 1.0))
	var move_ratio := clampf(Vector2(velocity.x, velocity.z).length() / 4.2, 0.0, 1.0)
	var pose_name := "skill_w_charge" if w_charging else action_state
	visual.update_pose(pose_name, action_timer, move_ratio, combo_idx, dt)

func _tick_timers(dt: float) -> void:
	cd_q = maxf(0.0, cd_q - dt)
	cd_w = maxf(0.0, cd_w - dt)
	cd_e = maxf(0.0, cd_e - dt)
	cd_r = maxf(0.0, cd_r - dt)
	cd_dodge = maxf(0.0, cd_dodge - dt)
	cd_atk = maxf(0.0, cd_atk - dt)
	invuln_timer = maxf(0.0, invuln_timer - dt)
	q_followup_timer = maxf(0.0, q_followup_timer - dt)
	combo_reset_timer = maxf(0.0, combo_reset_timer - dt)
	if combo_reset_timer <= 0.0:
		combo_idx = 0

	if flash_timer > 0.0:
		flash_timer -= dt
		PixelMat.set_tree_hit_flash(visual, clampf(flash_timer / 0.14, 0.0, 1.0))

	# Natural MP regen
	regen_accum += dt
	if regen_accum >= 0.5:
		regen_accum -= 0.5
		var st := GameState.get_total_stats()
		if GameState.mp < st["max_mp"]:
			GameState.mp = mini(st["max_mp"], GameState.mp + 2)
			GameState.stats_changed.emit()

	if action_state != "idle" and action_state != "move":
		action_timer += dt
		var dur := 0.24
		match action_state:
			"attack": dur = 0.24
			"skill_q": dur = 0.24
			"skill_w": dur = 0.28
			"skill_e": dur = 0.56
			"skill_r": dur = 0.42
			"dodge": dur = 0.22
		if action_timer >= dur:
			action_state = "idle"
			action_timer = 0.0
			dash_vel = Vector3.ZERO

func _process_movement(dt: float) -> void:
	var st := GameState.get_total_stats()
	var spd: float = st["spd"]

	if action_state in ["dodge", "skill_q", "skill_r"]:
		velocity.x = dash_vel.x
		velocity.z = dash_vel.z
		if action_state == "dodge":
			ghost_timer -= dt
			if ghost_timer <= 0.0 and vfx:
				vfx.spawn_dash_ghost(global_position, visual.rotation.y)
				ghost_timer = 0.055
	elif w_charging or action_state in ["attack", "skill_w"]:
		velocity.x = move_toward(velocity.x, 0.0, dt * 28.0)
		velocity.z = move_toward(velocity.z, 0.0, dt * 28.0)
	else:
		# Keyboard Arrow fallback + Right-Click LOL movement
		var kb := Vector2.ZERO
		if not input_blocked:
			kb.x = Input.get_axis("move_left", "move_right")
			kb.y = Input.get_axis("move_up", "move_down")
		if kb.length() > 0.1 and iso_camera:
			has_move_target = false
			var dir := _camera_dir_from_2d(kb.normalized())
			var move_spd := spd * (0.72 if action_state == "skill_e" else 1.0)
			velocity.x = dir.x * move_spd
			velocity.z = dir.z * move_spd
			_face_direction(dir)
			if action_state == "idle":
				action_state = "move"
		elif has_move_target and not input_blocked:
			var diff := move_target - global_position
			diff.y = 0.0
			if diff.length() < 0.28:
				has_move_target = false
				velocity.x = 0.0
				velocity.z = 0.0
				if action_state == "move":
					action_state = "idle"
			else:
				var dir := diff.normalized()
				var move_spd := spd * (0.72 if action_state == "skill_e" else 1.0)
				velocity.x = dir.x * move_spd
				velocity.z = dir.z * move_spd
				_face_direction(dir)
				if action_state == "idle":
					action_state = "move"
		else:
			velocity.x = move_toward(velocity.x, 0.0, dt * 26.0)
			velocity.z = move_toward(velocity.z, 0.0, dt * 26.0)
			if action_state == "move":
				action_state = "idle"

	velocity.y = 0.0
	move_and_slide()
	global_position.x = clampf(global_position.x, -30.5, 30.5)
	global_position.z = clampf(global_position.z, -30.5, 30.5)

func _camera_dir_from_2d(v: Vector2) -> Vector3:
	if iso_camera == null:
		return Vector3(v.x, 0, v.y).normalized()
	var fwd := -iso_camera.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := iso_camera.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	return (right * v.x + fwd * (-v.y)).normalized()

func _set_move_to_mouse(spawn_ring: bool, click_pos: Vector2 = Vector2(-1, -1)) -> void:
	if iso_camera == null:
		return
	var hit := iso_camera.screen_to_world_floor(click_pos) if click_pos.x >= 0.0 else iso_camera.get_mouse_world_floor()
	move_target = Vector3(clampf(hit.x, -30.0, 30.0), 0.0, clampf(hit.z, -30.0, 30.0))
	has_move_target = true
	if spawn_ring and vfx:
		vfx.spawn_move_indicator(move_target)

func _get_mouse_dir(snap_enemy: bool = true, click_pos: Vector2 = Vector2(-1, -1)) -> Vector3:
	var dir := Vector3(sin(facing_yaw), 0.0, cos(facing_yaw))
	if iso_camera != null:
		var hit := iso_camera.screen_to_world_floor(click_pos) if click_pos.x >= 0.0 else iso_camera.get_mouse_world_floor()
		var d := hit - global_position
		d.y = 0.0
		if d.length() > 0.12:
			dir = d.normalized()
	if snap_enemy:
		var best := _find_snap_enemy(dir, 4.8, 0.80)
		if best != null:
			var ed := best.global_position - global_position
			ed.y = 0.0
			if ed.length() > 0.05:
				dir = ed.normalized()
	return dir

func _find_snap_enemy(dir: Vector3, max_dist: float, min_dot: float) -> Node3D:
	var best: Node3D = null
	var best_score := 999.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.is_dead:
			continue
		var diff: Vector3 = e.global_position - global_position
		diff.y = 0.0
		var dist := diff.length()
		if dist > max_dist or dist < 0.05:
			continue
		var dot_val := diff.normalized().dot(dir)
		if dot_val >= min_dot:
			var score := dist * (1.4 - dot_val)
			if score < best_score:
				best_score = score
				best = e
	return best

func _face_direction(dir: Vector3) -> void:
	if dir.length_squared() > 0.001:
		facing_yaw = atan2(dir.x, dir.z)

func _try_basic_attack(click_pos: Vector2 = Vector2(-1, -1)) -> void:
	if w_charging or cd_atk > 0.0:
		return
	if action_state in ["dodge", "skill_q", "skill_r", "skill_e"]:
		return
	has_move_target = false
	var dir := _get_mouse_dir(true, click_pos)
	_face_direction(dir)
	action_state = "attack"
	action_timer = 0.0
	cd_atk = 0.25
	combo_reset_timer = 0.95

	var st := GameState.get_total_stats()
	var is_finisher := (combo_idx == 2)
	var dmg := int(round(st["atk"] * (1.45 if is_finisher else 1.0)))
	var reach := 2.9 if is_finisher else 2.55
	var arc_col := Color(1.0, 0.85, 0.42) if is_finisher else Color(0.95, 0.98, 1.0)

	if vfx:
		var flip := (combo_idx == 1)
		vfx.spawn_slash_arc(global_position + Vector3(0, 0.75, 0), facing_yaw, 2.2 if is_finisher else 1.85, arc_col, Color(0.55, 0.85, 1.0), flip)
	SfxManager.play("slash_heavy" if is_finisher else "slash")

	var hits := _hit_enemies_cone(global_position, dir, reach, -0.15, dmg, is_finisher, 3.6 if is_finisher else 1.8, 0.0, 0.0, "")
	if hits > 0:
		hitstop_timer = 0.055 if is_finisher else 0.035
		if iso_camera:
			iso_camera.add_shake(0.16 if is_finisher else 0.08)

	combo_idx = (combo_idx + 1) % 3

func _try_skill_q() -> void:
	if w_charging:
		return
	if q_followup_timer > 0.0:
		# Second stage: Cross finisher!
		q_followup_timer = 0.0
		has_move_target = false
		var dir := _get_mouse_dir(true)
		_face_direction(dir)
		action_state = "attack"
		action_timer = 0.0
		combo_idx = 2
		var st := GameState.get_total_stats()
		var dmg := int(round(st["atk"] * 2.05))
		if vfx:
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.8, 0), facing_yaw, 2.5, Color(1.0, 0.96, 0.65), Color(0.32, 0.85, 1.0), false)
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.8, 0), facing_yaw + 0.35, 2.5, Color(1.0, 0.96, 0.65), Color(0.32, 0.85, 1.0), true)
		SfxManager.play("crit")
		var hits := _hit_enemies_cone(global_position, dir, 3.3, -0.25, dmg, true, 4.2, 0.0, 0.0, "連斬!")
		if hits > 0:
			hitstop_timer = 0.065
			if iso_camera:
				iso_camera.add_shake(0.22)
		return

	if cd_q > 0.0:
		return
	if GameState.mp < 12:
		GameState.add_log("MP 不足（需要 12 MP）", Color(1.0, 0.5, 0.45))
		return

	GameState.mp -= 12
	GameState.stats_changed.emit()
	cd_q = 3.0
	has_move_target = false
	var dir := _get_mouse_dir(true)
	_face_direction(dir)
	action_state = "skill_q"
	action_timer = 0.0
	dash_vel = dir * 15.0
	SfxManager.play("skill_q")

	if vfx:
		vfx.spawn_slash_arc(global_position + Vector3(0, 0.72, 0) + dir * 0.8, facing_yaw, 2.2, Color(0.85, 0.96, 1.0), Color(0.24, 0.68, 1.0), false)
		vfx.spawn_dash_ghost(global_position, facing_yaw)

	var st := GameState.get_total_stats()
	var dmg := int(round(st["atk"] * 1.35))
	var hits := _hit_enemies_cone(global_position + dir * 1.1, dir, 3.3, -0.3, dmg, false, 2.6, 0.0, 0.0, "")
	if hits > 0:
		q_followup_timer = 1.8
		hitstop_timer = 0.045
		if iso_camera:
			iso_camera.add_shake(0.12)

func _start_skill_w() -> void:
	if cd_w > 0.0 or w_charging:
		return
	if action_state in ["dodge", "skill_r"]:
		return
	if GameState.mp < 16:
		GameState.add_log("MP 不足（需要 16 MP）", Color(1.0, 0.5, 0.45))
		return
	w_charging = true
	w_charge_time = 0.0
	has_move_target = false

func _release_skill_w() -> void:
	if not w_charging:
		return
	var held := w_charge_time
	w_charging = false
	visual.set_charge_visible(false)
	if GameState.mp < 16:
		return

	GameState.mp -= 16
	GameState.stats_changed.emit()
	cd_w = 4.5
	var dir := _get_mouse_dir(true)
	_face_direction(dir)
	action_state = "skill_w"
	action_timer = 0.0
	SfxManager.play("skill_w")

	var st := GameState.get_total_stats()
	var is_charged := held >= 0.30
	if is_charged:
		var dmg := int(round(st["atk"] * 2.15))
		if vfx:
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.85, 0), facing_yaw, 3.1, Color(1.0, 0.88, 0.36), Color(1.0, 0.46, 0.16), false)
			vfx.spawn_ring_shockwave(global_position + dir * 1.4, Color(1.0, 0.65, 0.2), 3.0, 0.35)
		var hits := _hit_enemies_cone(global_position, dir, 3.6, -0.3, dmg, true, 5.8, 0.0, 1.3, "重劈!")
		if hits > 0:
			hitstop_timer = 0.070
			if iso_camera:
				iso_camera.add_shake(0.28)
	else:
		# Quick launch into airborne
		var dmg := int(round(st["atk"] * 1.30))
		if vfx:
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.85, 0), facing_yaw, 2.35, Color(1.0, 0.94, 0.55), Color(1.0, 0.58, 0.22), true)
		var hits := _hit_enemies_cone(global_position, dir, 3.0, -0.2, dmg, false, 2.0, 0.85, 0.0, "浮空!")
		if hits > 0:
			hitstop_timer = 0.048
			if iso_camera:
				iso_camera.add_shake(0.14)

func _try_skill_e() -> void:
	if w_charging or cd_e > 0.0:
		return
	if GameState.mp < 22:
		GameState.add_log("MP 不足（需要 22 MP）", Color(1.0, 0.5, 0.45))
		return

	GameState.mp -= 22
	GameState.stats_changed.emit()
	cd_e = 6.5
	action_state = "skill_e"
	action_timer = 0.0
	e_spin_ticks = 4
	e_spin_timer = 0.0
	SfxManager.play("skill_e")

func _process_spin_e(dt: float) -> void:
	if e_spin_ticks <= 0:
		return
	e_spin_timer -= dt
	if e_spin_timer <= 0.0:
		e_spin_timer = 0.13
		e_spin_ticks -= 1
		var st := GameState.get_total_stats()
		var base_dmg := int(round(st["atk"] * 0.72))
		var angle := facing_yaw + (4 - e_spin_ticks) * PI * 0.5
		if vfx:
			vfx.spawn_slash_arc(global_position + Vector3(0, 0.78, 0), angle, 2.65, Color(0.72, 0.98, 1.0), Color(0.18, 0.76, 0.98), (e_spin_ticks % 2) == 0)

		for e in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e) or e.is_dead:
				continue
			var diff: Vector3 = e.global_position - global_position
			diff.y = 0.0
			if diff.length() <= 3.1:
				var broken: bool = e.airborne_timer > 0.0 or e.stun_timer > 0.0
				var dmg := int(round(base_dmg * (1.65 if broken else 1.0)))
				var kb_dir := diff.normalized() if diff.length() > 0.05 else Vector3.FORWARD
				e.take_damage(dmg, broken, kb_dir * 1.4, 0.0, 0.0, "破防!" if broken else "")
				if broken and iso_camera:
					iso_camera.add_shake(0.12)

func _try_skill_r() -> void:
	if w_charging or cd_r > 0.0:
		return
	if GameState.mp < 35:
		GameState.add_log("MP 不足（需要 35 MP）", Color(1.0, 0.5, 0.45))
		return

	GameState.mp -= 35
	GameState.stats_changed.emit()
	cd_r = 11.0
	has_move_target = false

	var target := global_position + Vector3(sin(facing_yaw), 0.0, cos(facing_yaw)) * 3.2
	if iso_camera != null:
		var hit := iso_camera.get_mouse_world_floor()
		var offset := hit - global_position
		offset.y = 0.0
		if offset.length() > 6.2:
			offset = offset.normalized() * 6.2
		target = global_position + offset
	target.x = clampf(target.x, -29.5, 29.5)
	target.z = clampf(target.z, -29.5, 29.5)

	var dir := target - global_position
	dir.y = 0.0
	_face_direction(dir)
	dash_vel = dir / 0.35
	action_state = "skill_r"
	action_timer = 0.0
	invuln_timer = 0.55

	r_pending = true
	r_pending_pos = target
	r_pending_timer = 0.28
	if vfx:
		vfx.spawn_ring_shockwave(target, Color(0.45, 0.86, 1.0), 3.6, 0.32)

func _execute_starfall_impact(pos: Vector3) -> void:
	SfxManager.play("skill_r")
	if vfx:
		vfx.spawn_starfall_pillar(pos)
		vfx.spawn_ring_shockwave(pos, Color(1.0, 0.84, 0.30), 4.0, 0.45)
	if iso_camera:
		iso_camera.add_shake(0.42)

	var st := GameState.get_total_stats()
	var dmg := int(round(st["atk"] * 2.95))
	var hits := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.is_dead:
			continue
		var diff: Vector3 = e.global_position - pos
		diff.y = 0.0
		if diff.length() <= 3.9:
			var kb := diff.normalized() if diff.length() > 0.05 else Vector3(sin(facing_yaw), 0.0, cos(facing_yaw))
			e.take_damage(dmg, true, kb * 5.2, 0.45, 1.1, "星落!")
			hits += 1
	if hits > 0:
		hitstop_timer = 0.075

func _try_dodge() -> void:
	if cd_dodge > 0.0:
		return
	w_charging = false
	visual.set_charge_visible(false)
	cd_dodge = 1.35
	invuln_timer = 0.32
	has_move_target = false

	var dir := _get_mouse_dir(false)
	_face_direction(dir)
	dash_vel = dir * 18.5
	action_state = "dodge"
	action_timer = 0.0
	ghost_timer = 0.0
	SfxManager.play("dodge")

func _hit_enemies_cone(origin: Vector3, dir: Vector3, max_dist: float, min_dot: float, base_dmg: int, force_crit: bool, kb_force: float, launch_time: float, stun_time: float, label: String) -> int:
	var count := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.is_dead:
			continue
		var diff: Vector3 = e.global_position - origin
		diff.y = 0.0
		var dist := diff.length()
		if dist > max_dist:
			continue
		var ndir := diff.normalized() if dist > 0.05 else dir
		if dist > 0.85 and ndir.dot(dir) < min_dot:
			continue
		var is_crit := force_crit or (randf() < 0.24)
		var final_dmg := int(round(base_dmg * (1.55 if is_crit else randf_range(0.94, 1.08))))
		e.take_damage(final_dmg, is_crit, ndir * kb_force, launch_time, stun_time, label)
		count += 1
	return count

func take_damage(amount: int, knock_dir: Vector3 = Vector3.ZERO) -> void:
	if invuln_timer > 0.0:
		return
	var st := GameState.get_total_stats()
	var dmg := maxi(4, amount - int(st["def"] * 0.6))
	GameState.hp = maxi(0, GameState.hp - dmg)
	GameState.stats_changed.emit()
	invuln_timer = 0.45
	flash_timer = 0.14
	SfxManager.play("player_hurt")
	GameState.emit_damage_number(global_position + Vector3(0, 1.4, 0), dmg, false, "受傷")
	if knock_dir.length() > 0.05:
		global_position += knock_dir.normalized() * 0.35

	if GameState.hp <= 0:
		GameState.add_log("體力耗盡！已自動傳送回西南前哨小鎮休整。", Color(1.0, 0.55, 0.45))
		global_position = Vector3(-18.0, 0.0, 18.0)
		has_move_target = false
		w_charging = false
		visual.set_charge_visible(false)
		action_state = "idle"
		GameState.heal_full()

func _try_pickup_or_interact_at_mouse(vp_pos: Vector2) -> bool:
	if iso_camera == null:
		return false
	var click_pos := iso_camera.screen_to_world_floor(vp_pos)
	for npc in get_tree().get_nodes_in_group("npcs"):
		if npc.global_position.distance_to(click_pos) < 1.35 and global_position.distance_to(npc.global_position) < 4.5:
			interacted_with_npc.emit(npc)
			return true
	return false

func _try_interact_nearest() -> void:
	var best_npc: Node = null
	var best_d := 3.6
	for npc in get_tree().get_nodes_in_group("npcs"):
		var d := global_position.distance_to(npc.global_position)
		if d < best_d:
			best_d = d
			best_npc = npc
	if best_npc != null:
		interacted_with_npc.emit(best_npc)

func _auto_pickup_nearby() -> void:
	for item in get_tree().get_nodes_in_group("loot"):
		if not is_instance_valid(item):
			continue
		if global_position.distance_to(item.global_position) <= 1.75:
			item.collect()

func get_skill_state() -> Dictionary:
	return {
		"cd_q": cd_q, "max_q": 3.0, "q_ready": q_followup_timer > 0.0,
		"cd_w": cd_w, "max_w": 4.5, "w_charging": w_charging, "w_charge_ratio": clampf(w_charge_time / 0.30, 0.0, 1.0),
		"cd_e": cd_e, "max_e": 6.5,
		"cd_r": cd_r, "max_r": 11.0,
		"cd_dodge": cd_dodge, "max_dodge": 1.35
	}
