class_name PlayerVisual
extends Node3D

var _root_rig: Node3D
var _body_pivot: Node3D
var _head_pivot: Node3D
var _ponytail_pivot: Node3D
var _arm_l_pivot: Node3D
var _arm_r_pivot: Node3D
var _weapon_pivot: Node3D
var _leg_l_pivot: Node3D
var _leg_r_pivot: Node3D
var _cape_pivot: Node3D

var _head_gear_slot: Node3D
var _face_gear_slot: Node3D
var _body_gear_slot: Node3D
var _pants_gear_slot: Node3D
var _boots_l_slot: Node3D
var _boots_r_slot: Node3D
var _cape_gear_slot: Node3D

var _charge_ring: MeshInstance3D
var _shadow_disc: MeshInstance3D

var _anim_name: String = "idle"
var _anim_t: float = 0.0
var _move_ratio: float = 0.0
var _combo_idx: int = 0
var _quant_accum: float = 0.0

func _ready() -> void:
	_build_base_skeleton()
	rebuild_equipment()
	if GameState and not GameState.equipment_changed.is_connected(rebuild_equipment):
		GameState.equipment_changed.connect(rebuild_equipment)

func _build_base_skeleton() -> void:
	# Contact shadow on ground
	var sh_mesh := CylinderMesh.new()
	sh_mesh.top_radius = 0.44
	sh_mesh.bottom_radius = 0.44
	sh_mesh.height = 0.02
	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.mesh = sh_mesh
	var sh_mat := StandardMaterial3D.new()
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.albedo_color = Color(0.08, 0.12, 0.08, 0.42)
	_shadow_disc.material_override = sh_mat
	_shadow_disc.position = Vector3(0, 0.015, 0)
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow_disc)

	# Charge ring under feet (shown while holding W)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.65
	ring_mesh.outer_radius = 0.80
	_charge_ring = MeshInstance3D.new()
	_charge_ring.mesh = ring_mesh
	var r_mat := StandardMaterial3D.new()
	r_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	r_mat.albedo_color = Color(1.0, 0.78, 0.22, 1.0)
	_charge_ring.material_override = r_mat
	_charge_ring.position = Vector3(0, 0.05, 0)
	_charge_ring.scale = Vector3(1.0, 0.25, 1.0)
	_charge_ring.visible = false
	add_child(_charge_ring)

	_root_rig = Node3D.new()
	add_child(_root_rig)

	_body_pivot = Node3D.new()
	_body_pivot.position = Vector3(0, 0.52, 0)
	_root_rig.add_child(_body_pivot)

	_body_gear_slot = Node3D.new()
	_body_pivot.add_child(_body_gear_slot)

	_pants_gear_slot = Node3D.new()
	_body_pivot.add_child(_pants_gear_slot)

	# Cape pivot behind shoulders
	_cape_pivot = Node3D.new()
	_cape_pivot.position = Vector3(0, 0.28, -0.15)
	_body_pivot.add_child(_cape_pivot)
	_cape_gear_slot = Node3D.new()
	_cape_pivot.add_child(_cape_gear_slot)

	# Head (chibi 3-head-tall anime proportions)
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0, 0.38, 0)
	_body_pivot.add_child(_head_pivot)

	var skin_col := Color(1.0, 0.87, 0.78)
	var hair_col := Color(0.76, 0.48, 0.20)
	var hair_hi := Color(0.88, 0.62, 0.28)

	var head_sph := SphereMesh.new()
	head_sph.radius = 0.27
	head_sph.height = 0.52
	head_sph.radial_segments = 16
	head_sph.rings = 10
	var head_mi := PixelMat.make_part(head_sph, skin_col, 0.025)
	head_mi.position = Vector3(0, 0.24, 0)
	_head_pivot.add_child(head_mi)

	# Anime expressive eyes on front (+Z)
	var eye_mesh := BoxMesh.new()
	eye_mesh.size = Vector3(0.065, 0.095, 0.03)
	var eye_col := Color(0.16, 0.10, 0.08)
	var glint_mesh := BoxMesh.new()
	glint_mesh.size = Vector3(0.026, 0.028, 0.036)
	var cheek_mesh := BoxMesh.new()
	cheek_mesh.size = Vector3(0.06, 0.032, 0.02)

	for side in [-1.0, 1.0]:
		var eye := PixelMat.make_part(eye_mesh, eye_col, 0.0)
		eye.position = Vector3(side * 0.095, 0.22, 0.245)
		_head_pivot.add_child(eye)
		var iris := PixelMat.make_part(glint_mesh, Color(1.0, 0.75, 0.25), 0.0)
		iris.position = Vector3(side * 0.095, 0.195, 0.249)
		_head_pivot.add_child(iris)
		var glint := PixelMat.make_part(glint_mesh, Color(1.0, 1.0, 1.0), 0.0, null, Vector2.ONE, Color.WHITE, 0.4)
		glint.position = Vector3(side * 0.082, 0.245, 0.252)
		_head_pivot.add_child(glint)
		var blush := PixelMat.make_part(cheek_mesh, Color(0.98, 0.58, 0.58), 0.0)
		blush.position = Vector3(side * 0.145, 0.155, 0.225)
		_head_pivot.add_child(blush)

	# Hair crown & bangs
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.288
	hair_cap.height = 0.50
	hair_cap.radial_segments = 16
	hair_cap.rings = 10
	var hair_mi := PixelMat.make_part(hair_cap, hair_col, 0.026)
	hair_mi.position = Vector3(0, 0.29, -0.03)
	_head_pivot.add_child(hair_mi)

	# Front bangs tufts
	var bang_box := BoxMesh.new()
	bang_box.size = Vector3(0.11, 0.14, 0.07)
	for b_idx in [-1, 0, 1]:
		var bang := PixelMat.make_part(bang_box, hair_hi if b_idx == 0 else hair_col, 0.016)
		bang.position = Vector3(b_idx * 0.11, 0.37, 0.225)
		bang.rotation_degrees = Vector3(-16.0, 0.0, b_idx * -10.0)
		_head_pivot.add_child(bang)

	# Side hairlocks
	var lock_box := BoxMesh.new()
	lock_box.size = Vector3(0.08, 0.24, 0.10)
	for side in [-1.0, 1.0]:
		var lock := PixelMat.make_part(lock_box, hair_col, 0.018)
		lock.position = Vector3(side * 0.24, 0.18, 0.10)
		lock.rotation_degrees = Vector3(6.0, 0.0, side * 8.0)
		_head_pivot.add_child(lock)

	# Ponytail
	_ponytail_pivot = Node3D.new()
	_ponytail_pivot.position = Vector3(0, 0.38, -0.24)
	_head_pivot.add_child(_ponytail_pivot)
	var tail_cap := CapsuleMesh.new()
	tail_cap.radius = 0.10
	tail_cap.height = 0.42
	var tail_mi := PixelMat.make_part(tail_cap, hair_hi, 0.022)
	tail_mi.position = Vector3(0, -0.16, -0.10)
	tail_mi.rotation_degrees = Vector3(-28.0, 0.0, 0.0)
	_ponytail_pivot.add_child(tail_mi)

	_head_gear_slot = Node3D.new()
	_head_pivot.add_child(_head_gear_slot)
	_face_gear_slot = Node3D.new()
	_head_pivot.add_child(_face_gear_slot)

	# Arms
	_arm_l_pivot = Node3D.new()
	_arm_l_pivot.position = Vector3(-0.26, 0.30, 0.0)
	_body_pivot.add_child(_arm_l_pivot)
	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.075
	arm_mesh.height = 0.34
	var arm_l_mi := PixelMat.make_part(arm_mesh, Color(0.24, 0.46, 0.85), 0.020)
	arm_l_mi.position = Vector3(0, -0.14, 0)
	_arm_l_pivot.add_child(arm_l_mi)
	var hand_sph := SphereMesh.new()
	hand_sph.radius = 0.075
	hand_sph.height = 0.15
	var hand_l := PixelMat.make_part(hand_sph, skin_col, 0.018)
	hand_l.position = Vector3(0, -0.30, 0)
	_arm_l_pivot.add_child(hand_l)

	_arm_r_pivot = Node3D.new()
	_arm_r_pivot.position = Vector3(0.26, 0.30, 0.0)
	_body_pivot.add_child(_arm_r_pivot)
	var arm_r_mi := PixelMat.make_part(arm_mesh, Color(0.24, 0.46, 0.85), 0.020)
	arm_r_mi.position = Vector3(0, -0.14, 0)
	_arm_r_pivot.add_child(arm_r_mi)
	var hand_r := PixelMat.make_part(hand_sph, skin_col, 0.018)
	hand_r.position = Vector3(0, -0.30, 0)
	_arm_r_pivot.add_child(hand_r)

	# Weapon (Heroine Sword) attached to right hand
	_weapon_pivot = Node3D.new()
	_weapon_pivot.position = Vector3(0.0, -0.30, 0.04)
	_arm_r_pivot.add_child(_weapon_pivot)
	_build_sword(_weapon_pivot)

	# Legs & Boot slots
	_leg_l_pivot = Node3D.new()
	_leg_l_pivot.position = Vector3(-0.11, 0.50, 0.0)
	_root_rig.add_child(_leg_l_pivot)
	_leg_r_pivot = Node3D.new()
	_leg_r_pivot.position = Vector3(0.11, 0.50, 0.0)
	_root_rig.add_child(_leg_r_pivot)

	_boots_l_slot = Node3D.new()
	_leg_l_pivot.add_child(_boots_l_slot)
	_boots_r_slot = Node3D.new()
	_leg_r_pivot.add_child(_boots_r_slot)

func _build_sword(parent: Node3D) -> void:
	var grip := BoxMesh.new()
	grip.size = Vector3(0.055, 0.22, 0.055)
	var grip_mi := PixelMat.make_part(grip, Color(0.22, 0.16, 0.28), 0.015)
	grip_mi.position = Vector3(0, 0.02, 0.06)
	grip_mi.rotation_degrees = Vector3(72.0, 0.0, 0.0)
	parent.add_child(grip_mi)

	var guard := BoxMesh.new()
	guard.size = Vector3(0.24, 0.06, 0.07)
	var guard_mi := PixelMat.make_part(guard, Color(0.95, 0.78, 0.28), 0.016)
	guard_mi.position = Vector3(0, 0.07, 0.16)
	guard_mi.rotation_degrees = Vector3(72.0, 0.0, 0.0)
	parent.add_child(guard_mi)

	var blade := BoxMesh.new()
	blade.size = Vector3(0.11, 0.88, 0.036)
	var blade_mi := PixelMat.make_part(blade, Color(0.84, 0.94, 1.0), 0.020, null, Vector2.ONE, Color(0.55, 0.85, 1.0), 0.22)
	blade_mi.position = Vector3(0, 0.22, 0.58)
	blade_mi.rotation_degrees = Vector3(72.0, 0.0, 0.0)
	parent.add_child(blade_mi)

func _clear_slot(slot_node: Node3D) -> void:
	for c in slot_node.get_children():
		c.queue_free()

func rebuild_equipment() -> void:
	if not is_inside_tree():
		return
	_rebuild_body()
	_rebuild_pants_and_boots()
	_rebuild_cape()
	_rebuild_head()
	_rebuild_face()

func _get_eq_data(slot: String) -> Dictionary:
	var id: String = GameState.equipped.get(slot, "")
	if id != "" and GameState.ITEM_DB.has(id):
		return GameState.ITEM_DB[id]
	return {}

func _rebuild_body() -> void:
	_clear_slot(_body_gear_slot)
	var data := _get_eq_data("body")
	var style: String = data.get("style", "knight_light")
	var c1: Color = data.get("c1", Color(0.26, 0.50, 0.86))
	var c2: Color = data.get("c2", Color(0.86, 0.90, 0.96))

	var torso := BoxMesh.new()
	torso.size = Vector3(0.38, 0.42, 0.24)
	var torso_mi := PixelMat.make_part(torso, c1, 0.024)
	torso_mi.position = Vector3(0, 0.16, 0)
	_body_gear_slot.add_child(torso_mi)

	var chest_plate := BoxMesh.new()
	chest_plate.size = Vector3(0.32, 0.22, 0.265)
	var plate_mi := PixelMat.make_part(chest_plate, c2, 0.018)
	plate_mi.position = Vector3(0, 0.22, 0.01)
	_body_gear_slot.add_child(plate_mi)

	var belt := BoxMesh.new()
	belt.size = Vector3(0.41, 0.075, 0.27)
	var belt_mi := PixelMat.make_part(belt, Color(0.28, 0.20, 0.16) if style != "star_dress" else c2, 0.016)
	belt_mi.position = Vector3(0, 0.01, 0)
	_body_gear_slot.add_child(belt_mi)

	# Shoulder pauldrons (larger for paladin, sleeker for shadow/star dress)
	var pauldron_size := 0.13 if style == "paladin_plate" else 0.105
	var p_sph := SphereMesh.new()
	p_sph.radius = pauldron_size
	p_sph.height = pauldron_size * 1.6
	for side in [-1.0, 1.0]:
		var p_mi := PixelMat.make_part(p_sph, c2 if style != "shadow_coat" else c1, 0.020)
		p_mi.position = Vector3(side * 0.26, 0.32, 0.0)
		_body_gear_slot.add_child(p_mi)

	if style == "star_dress" or style == "paladin_plate":
		var gem := BoxMesh.new()
		gem.size = Vector3(0.08, 0.08, 0.05)
		var gem_mi := PixelMat.make_part(gem, Color(0.35, 0.88, 1.0), 0.014, null, Vector2.ONE, Color(0.35, 0.88, 1.0), 0.55)
		gem_mi.position = Vector3(0, 0.23, 0.145)
		_body_gear_slot.add_child(gem_mi)

func _rebuild_pants_and_boots() -> void:
	_clear_slot(_pants_gear_slot)
	_clear_slot(_boots_l_slot)
	_clear_slot(_boots_r_slot)

	var p_data := _get_eq_data("pants")
	var p_style: String = p_data.get("style", "shorts")
	var pc1: Color = p_data.get("c1", Color(0.18, 0.25, 0.42))
	var pc2: Color = p_data.get("c2", Color(0.45, 0.52, 0.68))

	if p_style == "pleated_skirt" or p_style == "armored_pants":
		var skirt := CylinderMesh.new()
		skirt.top_radius = 0.21
		skirt.bottom_radius = 0.30 if p_style == "pleated_skirt" else 0.25
		skirt.height = 0.20
		var s_mi := PixelMat.make_part(skirt, pc1, 0.020)
		s_mi.position = Vector3(0, -0.06, 0)
		_pants_gear_slot.add_child(s_mi)

		var trim := CylinderMesh.new()
		trim.top_radius = 0.29
		trim.bottom_radius = 0.31
		trim.height = 0.04
		var t_mi := PixelMat.make_part(trim, pc2, 0.014)
		t_mi.position = Vector3(0, -0.14, 0)
		_pants_gear_slot.add_child(t_mi)

	var b_data := _get_eq_data("boots")
	var b_style: String = b_data.get("style", "short_boots")
	var bc1: Color = b_data.get("c1", Color(0.46, 0.29, 0.18))
	var bc2: Color = b_data.get("c2", Color(0.75, 0.62, 0.45))

	var thigh_h := 0.24
	var thigh_mesh := CapsuleMesh.new()
	thigh_mesh.radius = 0.085
	thigh_mesh.height = thigh_h

	var boot_h := 0.28 if (b_style == "tall_boots" or b_style == "wolf_boots") else 0.20
	var boot_mesh := BoxMesh.new()
	boot_mesh.size = Vector3(0.15, boot_h, 0.21)
	var cuff_mesh := BoxMesh.new()
	cuff_mesh.size = Vector3(0.17, 0.06, 0.19)

	for slot_node in [_boots_l_slot, _boots_r_slot]:
		var thigh := PixelMat.make_part(thigh_mesh, Color(1.0, 0.87, 0.78) if p_style == "shorts" else pc1, 0.018)
		thigh.position = Vector3(0, -0.14, 0)
		slot_node.add_child(thigh)

		var boot := PixelMat.make_part(boot_mesh, bc1, 0.020)
		boot.position = Vector3(0, -0.37, 0.03)
		slot_node.add_child(boot)

		var cuff := PixelMat.make_part(cuff_mesh, bc2, 0.014)
		cuff.position = Vector3(0, -0.37 + boot_h * 0.48, 0.01)
		slot_node.add_child(cuff)

func _rebuild_cape() -> void:
	_clear_slot(_cape_gear_slot)
	var data := _get_eq_data("cape")
	if data.is_empty():
		return
	var style: String = data.get("style", "short_cape")
	var c1: Color = data.get("c1", Color(0.26, 0.56, 0.94))
	var c2: Color = data.get("c2", Color(0.92, 0.95, 1.0))

	if style == "wing_cape":
		var wing_mesh := BoxMesh.new()
		wing_mesh.size = Vector3(0.42, 0.24, 0.04)
		for side in [-1.0, 1.0]:
			var w := PixelMat.make_part(wing_mesh, c1, 0.018, null, Vector2.ONE, c1, 0.45)
			w.position = Vector3(side * 0.30, 0.02, -0.08)
			w.rotation_degrees = Vector3(12.0, side * -18.0, side * 22.0)
			_cape_gear_slot.add_child(w)
		return

	var cape_len := 0.58 if (style == "long_cape" or style == "fur_cape") else 0.38
	var cape_w := 0.44 if (style == "long_cape" or style == "fur_cape") else 0.34
	var cape_box := BoxMesh.new()
	cape_box.size = Vector3(cape_w, cape_len, 0.045)
	var cape_mi := PixelMat.make_part(cape_box, c1, 0.022)
	cape_mi.position = Vector3(0, -cape_len * 0.48, -0.05)
	cape_mi.rotation_degrees = Vector3(16.0, 0.0, 0.0)
	_cape_gear_slot.add_child(cape_mi)

	if style == "fur_cape":
		var fur := BoxMesh.new()
		fur.size = Vector3(0.50, 0.14, 0.20)
		var fur_mi := PixelMat.make_part(fur, c2, 0.020)
		fur_mi.position = Vector3(0, 0.02, 0.02)
		_cape_gear_slot.add_child(fur_mi)
	else:
		var clasp := BoxMesh.new()
		clasp.size = Vector3(0.36, 0.06, 0.06)
		var cl_mi := PixelMat.make_part(clasp, c2, 0.014)
		cl_mi.position = Vector3(0, 0.0, 0.0)
		_cape_gear_slot.add_child(cl_mi)

func _rebuild_head() -> void:
	_clear_slot(_head_gear_slot)
	var data := _get_eq_data("head")
	if data.is_empty():
		return
	var style: String = data.get("style", "")
	var c1: Color = data.get("c1", Color.WHITE)
	var c2: Color = data.get("c2", Color.GOLD)

	match style:
		"slime_crown":
			var blob := SphereMesh.new()
			blob.radius = 0.17
			blob.height = 0.24
			var b_mi := PixelMat.make_part(blob, c1, 0.020, null, Vector2.ONE, c1, 0.25)
			b_mi.position = Vector3(0, 0.60, 0.02)
			_head_gear_slot.add_child(b_mi)
			var ring := CylinderMesh.new()
			ring.top_radius = 0.18
			ring.bottom_radius = 0.20
			ring.height = 0.06
			var r_mi := PixelMat.make_part(ring, c2, 0.015)
			r_mi.position = Vector3(0, 0.51, 0.02)
			_head_gear_slot.add_child(r_mi)
		"wolf_helm":
			var band := BoxMesh.new()
			band.size = Vector3(0.56, 0.14, 0.50)
			var b_mi := PixelMat.make_part(band, c1, 0.020)
			b_mi.position = Vector3(0, 0.45, -0.02)
			_head_gear_slot.add_child(b_mi)
			var ear := PrismMesh.new()
			ear.size = Vector3(0.14, 0.24, 0.14)
			for side in [-1.0, 1.0]:
				var e_mi := PixelMat.make_part(ear, c1, 0.018)
				e_mi.position = Vector3(side * 0.22, 0.60, 0.0)
				e_mi.rotation_degrees = Vector3(0, 0, side * -18.0)
				_head_gear_slot.add_child(e_mi)
			var jewel := BoxMesh.new()
			jewel.size = Vector3(0.08, 0.08, 0.06)
			var j_mi := PixelMat.make_part(jewel, c2, 0.012, null, Vector2.ONE, c2, 0.5)
			j_mi.position = Vector3(0, 0.46, 0.24)
			_head_gear_slot.add_child(j_mi)
		"angel_wing":
			var halo := TorusMesh.new()
			halo.inner_radius = 0.16
			halo.outer_radius = 0.20
			var h_mi := PixelMat.make_part(halo, c2, 0.014, null, Vector2.ONE, c2, 0.4)
			h_mi.position = Vector3(0, 0.64, -0.02)
			_head_gear_slot.add_child(h_mi)
			var wing := BoxMesh.new()
			wing.size = Vector3(0.24, 0.14, 0.05)
			for side in [-1.0, 1.0]:
				var w_mi := PixelMat.make_part(wing, c1, 0.018)
				w_mi.position = Vector3(side * 0.34, 0.40, -0.02)
				w_mi.rotation_degrees = Vector3(0, 0, side * 24.0)
				_head_gear_slot.add_child(w_mi)
		"ribbon":
			var loop := BoxMesh.new()
			loop.size = Vector3(0.22, 0.12, 0.08)
			for side in [-1.0, 1.0]:
				var l_mi := PixelMat.make_part(loop, c1, 0.018)
				l_mi.position = Vector3(side * 0.15, 0.50, -0.14)
				l_mi.rotation_degrees = Vector3(-10.0, 0, side * -18.0)
				_head_gear_slot.add_child(l_mi)
			var knot := BoxMesh.new()
			knot.size = Vector3(0.09, 0.09, 0.09)
			var k_mi := PixelMat.make_part(knot, c2, 0.014)
			k_mi.position = Vector3(0, 0.50, -0.15)
			_head_gear_slot.add_child(k_mi)

func _rebuild_face() -> void:
	_clear_slot(_face_gear_slot)
	var data := _get_eq_data("face")
	if data.is_empty():
		return
	var style: String = data.get("style", "")
	var c1: Color = data.get("c1", Color.GOLD)
	var c2: Color = data.get("c2", Color.DARK_GRAY)

	match style:
		"goggles":
			var strap := BoxMesh.new()
			strap.size = Vector3(0.56, 0.07, 0.52)
			var s_mi := PixelMat.make_part(strap, c2, 0.016)
			s_mi.position = Vector3(0, 0.35, 0.0)
			_face_gear_slot.add_child(s_mi)
			var lens := CylinderMesh.new()
			lens.top_radius = 0.085
			lens.bottom_radius = 0.085
			lens.height = 0.06
			for side in [-1.0, 1.0]:
				var l_mi := PixelMat.make_part(lens, c1, 0.016, null, Vector2.ONE, c1, 0.25)
				l_mi.position = Vector3(side * 0.11, 0.36, 0.26)
				l_mi.rotation_degrees = Vector3(90.0, 0, 0)
				_face_gear_slot.add_child(l_mi)
		"eyepatch":
			var patch := BoxMesh.new()
			patch.size = Vector3(0.12, 0.11, 0.05)
			var p_mi := PixelMat.make_part(patch, c1, 0.016)
			p_mi.position = Vector3(0.095, 0.22, 0.265)
			_face_gear_slot.add_child(p_mi)
			var trim := BoxMesh.new()
			trim.size = Vector3(0.28, 0.03, 0.04)
			var t_mi := PixelMat.make_part(trim, c2, 0.010)
			t_mi.position = Vector3(0.08, 0.26, 0.25)
			t_mi.rotation_degrees = Vector3(0, 0, 22.0)
			_face_gear_slot.add_child(t_mi)
		"glasses":
			var bridge := BoxMesh.new()
			bridge.size = Vector3(0.10, 0.025, 0.03)
			var br := PixelMat.make_part(bridge, c1, 0.010)
			br.position = Vector3(0, 0.23, 0.275)
			_face_gear_slot.add_child(br)
			var rim := TorusMesh.new()
			rim.inner_radius = 0.055
			rim.outer_radius = 0.072
			for side in [-1.0, 1.0]:
				var r_mi := PixelMat.make_part(rim, c1, 0.010)
				r_mi.position = Vector3(side * 0.10, 0.22, 0.275)
				r_mi.rotation_degrees = Vector3(90.0, 0, 0)
				_face_gear_slot.add_child(r_mi)

func set_charge_visible(active: bool, ratio: float = 0.0) -> void:
	_charge_ring.visible = active
	if active:
		var s := lerpf(0.75, 1.35, clampf(ratio, 0.0, 1.0))
		_charge_ring.scale = Vector3(s, 0.25, s)

func update_pose(anim: String, anim_t: float, move_ratio: float, combo_idx: int, dt: float) -> void:
	_anim_name = anim
	_anim_t = anim_t
	_move_ratio = move_ratio
	_combo_idx = combo_idx

	# Subtle 18 FPS step feel for authentic 2.5D pixel animation charm
	_quant_accum += dt
	if _quant_accum < 0.025:
		return
	_quant_accum = 0.0

	var qt := floorf(anim_t * 18.0) / 18.0
	var body_y := 0.52
	var body_tilt_x := 0.0
	var body_rot_y := 0.0
	var arm_r_rot := Vector3(-18.0, 0.0, 10.0)
	var arm_l_rot := Vector3(12.0, 0.0, -12.0)
	var leg_l_x := 0.0
	var leg_r_x := 0.0
	var cape_x := 10.0 + move_ratio * 24.0 + sin(qt * 8.0) * (4.0 + move_ratio * 8.0)

	if anim == "idle" or anim == "move":
		if move_ratio > 0.1:
			var run_c := sin(qt * 13.0)
			body_y = 0.52 + absf(run_c) * 0.06
			body_tilt_x = 12.0 * move_ratio
			leg_l_x = run_c * 38.0 * move_ratio
			leg_r_x = -run_c * 38.0 * move_ratio
			arm_l_rot = Vector3(-run_c * 32.0, 0.0, -14.0)
			arm_r_rot = Vector3(-28.0 + run_c * 14.0, -15.0, 18.0)
		else:
			body_y = 0.52 + sin(qt * 3.5) * 0.025
			arm_r_rot = Vector3(-20.0 + sin(qt * 3.5) * 4.0, -10.0, 14.0)
			arm_l_rot = Vector3(8.0 - sin(qt * 3.5) * 4.0, 0.0, -14.0)
	elif anim == "attack":
		var u := clampf(qt / 0.24, 0.0, 1.0)
		if combo_idx == 0:
			# Swing right-to-left
			body_rot_y = lerpf(-35.0, 48.0, u)
			arm_r_rot = Vector3(-55.0, lerpf(-68.0, 72.0, u), 55.0)
		elif combo_idx == 1:
			# Backhand left-to-right
			body_rot_y = lerpf(42.0, -45.0, u)
			arm_r_rot = Vector3(-50.0, lerpf(68.0, -72.0, u), -45.0)
		else:
			# Overhead heavy slam
			body_tilt_x = lerpf(-12.0, 22.0, u)
			arm_r_rot = Vector3(lerpf(-135.0, 22.0, u), 0.0, 12.0)
		cape_x = 32.0
	elif anim == "skill_q":
		body_tilt_x = 26.0
		arm_r_rot = Vector3(-86.0, 0.0, 0.0)
		leg_l_x = -34.0
		leg_r_x = 32.0
		cape_x = 48.0
	elif anim == "skill_w_charge":
		body_y = 0.45
		body_tilt_x = -12.0
		arm_r_rot = Vector3(-125.0, -35.0, 20.0)
		arm_l_rot = Vector3(-60.0, 20.0, -20.0)
	elif anim == "skill_w":
		var u := clampf(qt / 0.28, 0.0, 1.0)
		body_tilt_x = lerpf(18.0, -16.0, u)
		arm_r_rot = Vector3(lerpf(25.0, -135.0, u), 10.0, -20.0)
		cape_x = 38.0
	elif anim == "skill_e":
		body_rot_y = qt * 1350.0
		body_tilt_x = 12.0
		arm_r_rot = Vector3(-75.0, 0.0, 72.0)
		arm_l_rot = Vector3(-75.0, 0.0, -72.0)
		cape_x = 55.0
	elif anim == "skill_r":
		var u := clampf(qt / 0.35, 0.0, 1.0)
		body_y = 0.52 + sin(u * PI) * 1.15
		body_tilt_x = lerpf(-15.0, 28.0, u)
		arm_r_rot = Vector3(lerpf(-150.0, 18.0, u), 0.0, 8.0)
		arm_l_rot = Vector3(lerpf(-130.0, 10.0, u), 0.0, -12.0)
		cape_x = 52.0
	elif anim == "dodge":
		body_y = 0.44
		body_tilt_x = 32.0
		arm_r_rot = Vector3(28.0, 0.0, 20.0)
		arm_l_rot = Vector3(32.0, 0.0, -20.0)
		cape_x = 60.0

	_body_pivot.position.y = body_y
	_body_pivot.rotation_degrees = Vector3(body_tilt_x, body_rot_y, 0.0)
	_arm_r_pivot.rotation_degrees = arm_r_rot
	_arm_l_pivot.rotation_degrees = arm_l_rot
	_leg_l_pivot.rotation_degrees = Vector3(leg_l_x, 0.0, 0.0)
	_leg_r_pivot.rotation_degrees = Vector3(leg_r_x, 0.0, 0.0)
	_cape_pivot.rotation_degrees = Vector3(cape_x, 0.0, 0.0)
	_ponytail_pivot.rotation_degrees = Vector3(10.0 + move_ratio * 24.0 + sin(qt * 10.0) * 6.0, 0.0, 0.0)
