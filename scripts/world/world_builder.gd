class_name WorldBuilder
extends Node3D

var _tex_grass: Texture2D
var _tex_dirt: Texture2D
var _tex_stone: Texture2D
var _occluders: Array[Dictionary] = []
var player_ref: Node3D
var camera_ref: IsoCamera

func build_world(enemies_root: Node3D, loot_root: Node3D, vfx: VfxManager) -> void:
	_tex_grass = load("res://assets/textures/terrain_grass_pixel.png")
	_tex_dirt = load("res://assets/textures/terrain_dirt_pixel.png")
	_tex_stone = load("res://assets/textures/ruin_stone_pixel.png")

	_build_lighting_and_sky()
	_build_terrain()
	_build_boundaries()
	_build_town()
	_build_ruins_and_forest()
	_build_boss_arena()
	_spawn_npcs()
	_spawn_enemies(enemies_root, loot_root, vfx)

func _process(dt: float) -> void:
	if player_ref == null or camera_ref == null:
		return
	var p_pos := player_ref.global_position
	var cam_fwd := -camera_ref.global_transform.basis.z
	var p_screen := camera_ref.unproject_position(p_pos + Vector3(0, 0.8, 0))
	for occ in _occluders:
		var node: Node3D = occ["node"]
		if not is_instance_valid(node):
			continue
		var diff := node.global_position - p_pos
		# Only occlude if closer to camera than player
		var in_front := diff.dot(cam_fwd) < -0.5
		var o_screen := camera_ref.unproject_position(node.global_position + Vector3(0, occ["height"] * 0.5, 0))
		var dist_px := o_screen.distance_to(p_screen)
		var target_alpha := 0.34 if (in_front and dist_px < occ["screen_radius"]) else 1.0
		occ["alpha"] = move_toward(float(occ["alpha"]), target_alpha, dt * 4.5)
		PixelMat.set_tree_fade(node, float(occ["alpha"]))

func _build_lighting_and_sky() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.36, 0.72, 0.98)
	sky_mat.sky_horizon_color = Color(0.76, 0.92, 0.96)
	sky_mat.ground_bottom_color = Color(0.45, 0.65, 0.38)
	sky.sky_material = sky_mat
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.78, 0.88, 0.92)
	e.ambient_light_energy = 0.72
	env.environment = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.96, 0.86)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 75.0
	sun.rotation_degrees = Vector3(-48.0, 26.0, 0.0)
	add_child(sun)

func _build_terrain() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(72.0, 72.0)
	plane.subdivide_width = 16
	plane.subdivide_depth = 16
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/terrain_splat.gdshader")
	mat.set_shader_parameter("grass_tex", _tex_grass)
	mat.set_shader_parameter("dirt_tex", _tex_dirt)
	mat.set_shader_parameter("stone_tex", _tex_stone)
	mat.set_shader_parameter("tile_scale", 0.16)
	mi.material_override = mat
	add_child(mi)

	# Ground collider
	var sb := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(72.0, 1.0, 72.0)
	col.shape = box
	col.position = Vector3(0, -0.5, 0)
	sb.add_child(col)
	add_child(sb)

func _build_boundaries() -> void:
	var limit := 32.0
	var walls := [
		[Vector3(0, 1, -limit), Vector3(66, 2.5, 1)],
		[Vector3(0, 1, limit), Vector3(66, 2.5, 1)],
		[Vector3(-limit, 1, 0), Vector3(1, 2.5, 66)],
		[Vector3(limit, 1, 0), Vector3(1, 2.5, 66)]
	]
	for w in walls:
		var sb := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[1]
		col.shape = box
		sb.position = w[0]
		sb.add_child(col)
		add_child(sb)

func _build_town() -> void:
	# Cozy southwest outpost houses
	_spawn_house(Vector3(-23.0, 0.0, 17.5), Color(0.24, 0.50, 0.86), 12.0)
	_spawn_house(Vector3(-17.5, 0.0, 23.2), Color(0.84, 0.30, 0.28), -8.0)

	# Wooden fences marking safe town perimeter
	for pos in [
		Vector3(-12.5, 0, 20.0), Vector3(-12.5, 0, 17.2),
		Vector3(-21.5, 0, 11.5), Vector3(-18.5, 0, 11.5)
	]:
		_spawn_fence(pos, 0.0 if pos.x > -14.0 else 90.0)

	# Town lanterns with warm glow
	for lpos in [Vector3(-14.2, 0, 14.2), Vector3(-20.2, 0, 14.0), Vector3(-14.2, 0, 20.5)]:
		_spawn_lantern(lpos)

	# Signpost pointing toward ruins
	_spawn_signpost(Vector3(-12.8, 0.0, 13.0))

func _spawn_house(pos: Vector3, roof_col: Color, yaw_deg: float) -> void:
	var house := StaticBody3D.new()
	house.position = pos
	house.rotation_degrees.y = yaw_deg

	var col := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(4.4, 3.0, 3.6)
	col.shape = b
	col.position = Vector3(0, 1.5, 0)
	house.add_child(col)

	# Stone base & plaster walls
	var base := PixelMat.make_part(BoxMesh.new(), Color(0.75, 0.72, 0.66), 0.025, _tex_stone, Vector2(2, 1))
	(base.mesh as BoxMesh).size = Vector3(4.3, 0.65, 3.5)
	base.position = Vector3(0, 0.325, 0)
	house.add_child(base)

	var wall := PixelMat.make_part(BoxMesh.new(), Color(0.95, 0.91, 0.82), 0.026)
	(wall.mesh as BoxMesh).size = Vector3(4.1, 2.0, 3.3)
	wall.position = Vector3(0, 1.65, 0)
	house.add_child(wall)

	# Wood door & warm glowing windows
	var door := PixelMat.make_part(BoxMesh.new(), Color(0.45, 0.27, 0.16), 0.018)
	(door.mesh as BoxMesh).size = Vector3(0.9, 1.45, 0.12)
	door.position = Vector3(0, 1.0, 1.66)
	house.add_child(door)

	for sx in [-1.25, 1.25]:
		var win := PixelMat.make_part(BoxMesh.new(), Color(1.0, 0.88, 0.45), 0.015, null, Vector2.ONE, Color(1.0, 0.82, 0.35), 0.75)
		(win.mesh as BoxMesh).size = Vector3(0.68, 0.68, 0.12)
		win.position = Vector3(sx, 1.75, 1.66)
		house.add_child(win)

	# Pitched prism roof
	var roof := PixelMat.make_part(PrismMesh.new(), roof_col, 0.030)
	(roof.mesh as PrismMesh).size = Vector3(4.9, 1.75, 4.0)
	roof.position = Vector3(0, 3.45, 0)
	house.add_child(roof)

	add_child(house)
	_occluders.append({"node": house, "height": 4.2, "screen_radius": 92.0, "alpha": 1.0})

func _spawn_fence(pos: Vector3, yaw_deg: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees.y = yaw_deg
	var col := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(2.4, 1.0, 0.35)
	col.shape = b
	col.position = Vector3(0, 0.5, 0)
	sb.add_child(col)

	var wood := Color(0.55, 0.36, 0.20)
	for sx in [-0.95, 0.0, 0.95]:
		var post := PixelMat.make_part(BoxMesh.new(), wood, 0.018)
		(post.mesh as BoxMesh).size = Vector3(0.20, 0.95, 0.20)
		post.position = Vector3(sx, 0.47, 0)
		sb.add_child(post)
	for ry in [0.35, 0.70]:
		var rail := PixelMat.make_part(BoxMesh.new(), Color(0.66, 0.45, 0.26), 0.016)
		(rail.mesh as BoxMesh).size = Vector3(2.3, 0.14, 0.10)
		rail.position = Vector3(0, ry, 0)
		sb.add_child(rail)
	add_child(sb)

func _spawn_lantern(pos: Vector3) -> void:
	var n := Node3D.new()
	n.position = pos
	var pole := PixelMat.make_part(CylinderMesh.new(), Color(0.32, 0.24, 0.20), 0.016)
	(pole.mesh as CylinderMesh).top_radius = 0.08
	(pole.mesh as CylinderMesh).bottom_radius = 0.10
	(pole.mesh as CylinderMesh).height = 2.0
	pole.position = Vector3(0, 1.0, 0)
	n.add_child(pole)

	var lamp := PixelMat.make_part(BoxMesh.new(), Color(1.0, 0.45, 0.22), 0.018, null, Vector2.ONE, Color(1.0, 0.62, 0.24), 1.3)
	(lamp.mesh as BoxMesh).size = Vector3(0.32, 0.42, 0.32)
	lamp.position = Vector3(0, 2.15, 0)
	n.add_child(lamp)
	add_child(n)

func _spawn_signpost(pos: Vector3) -> void:
	var n := Node3D.new()
	n.position = pos
	var post := PixelMat.make_part(BoxMesh.new(), Color(0.48, 0.32, 0.18), 0.016)
	(post.mesh as BoxMesh).size = Vector3(0.16, 1.3, 0.16)
	post.position = Vector3(0, 0.65, 0)
	n.add_child(post)

	var board := PixelMat.make_part(BoxMesh.new(), Color(0.74, 0.54, 0.30), 0.016)
	(board.mesh as BoxMesh).size = Vector3(0.95, 0.48, 0.12)
	board.position = Vector3(0, 1.15, 0)
	board.rotation_degrees.y = 35.0
	n.add_child(board)
	add_child(n)

func _build_ruins_and_forest() -> void:
	# Ancient mossy ruined walls matching reference image
	_spawn_ruin_wall(Vector3(-4.5, 0, -4.2), Vector3(5.6, 2.2, 0.9), 25.0)
	_spawn_ruin_wall(Vector3(7.5, 0, 5.5), Vector3(4.8, 1.9, 0.9), -20.0)
	_spawn_ruin_wall(Vector3(-12.0, 0, -14.0), Vector3(5.2, 2.4, 0.9), 15.0)

	# Ancient stone pillars (broken & tall)
	var pillars := [
		[Vector3(-2.0, 0, 4.5), 2.8],
		[Vector3(5.0, 0, -3.8), 3.6],
		[Vector3(-7.5, 0, -1.5), 1.8],
		[Vector3(2.0, 0, 7.2), 2.4],
		[Vector3(-11.5, 0, -6.0), 3.2],
		[Vector3(11.0, 0, 12.0), 2.9]
	]
	for p in pillars:
		_spawn_pillar(p[0], p[1])

	# Lush pixelated foliage trees around borders & groves
	var trees := [
		Vector3(-24.5, 0, 6.0), Vector3(-25.0, 0, -3.5), Vector3(-21.0, 0, -15.0),
		Vector3(-15.5, 0, -23.0), Vector3(-4.0, 0, -24.0), Vector3(6.0, 0, -25.0),
		Vector3(24.5, 0, -4.0), Vector3(23.0, 0, 7.0), Vector3(17.5, 0, 18.0),
		Vector3(4.0, 0, 22.0), Vector3(-6.0, 0, 23.5), Vector3(-8.5, 0, -11.5),
		Vector3(9.5, 0, 1.5), Vector3(-2.5, 0, 13.5)
	]
	for tp in trees:
		_spawn_tree(tp, randf_range(0.92, 1.25))

	# Natural rocks
	for rp in [
		Vector3(-9.0, 0, 3.0), Vector3(6.8, 0, -9.5), Vector3(14.5, 0, 3.5),
		Vector3(-16.0, 0, -10.5), Vector3(0.5, 0, -14.5)
	]:
		_spawn_rock(rp, randf_range(0.8, 1.4))

	# Scattered vibrant flower tufts
	_spawn_flowers()

func _spawn_ruin_wall(pos: Vector3, sz: Vector3, yaw_deg: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees.y = yaw_deg
	var col := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = sz
	col.shape = b
	col.position = Vector3(0, sz.y * 0.5, 0)
	sb.add_child(col)

	var wall := PixelMat.make_part(BoxMesh.new(), Color(0.92, 0.94, 0.90), 0.025, _tex_stone, Vector2(2.2, 1.0))
	(wall.mesh as BoxMesh).size = sz
	wall.position = Vector3(0, sz.y * 0.5, 0)
	sb.add_child(wall)

	# Mossy top accents
	var moss := PixelMat.make_part(BoxMesh.new(), Color(0.32, 0.68, 0.28), 0.018)
	(moss.mesh as BoxMesh).size = Vector3(sz.x * 0.55, 0.16, sz.z * 0.92)
	moss.position = Vector3(sz.x * 0.12, sz.y + 0.05, 0)
	sb.add_child(moss)

	add_child(sb)
	_occluders.append({"node": sb, "height": sz.y, "screen_radius": 72.0, "alpha": 1.0})

func _spawn_pillar(pos: Vector3, height: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var col := CollisionShape3D.new()
	var cyl_col := CylinderShape3D.new()
	cyl_col.radius = 0.55
	cyl_col.height = height
	col.shape = cyl_col
	col.position = Vector3(0, height * 0.5, 0)
	sb.add_child(col)

	var base := PixelMat.make_part(BoxMesh.new(), Color(0.84, 0.86, 0.82), 0.022, _tex_stone, Vector2(1, 1))
	(base.mesh as BoxMesh).size = Vector3(1.25, 0.35, 1.25)
	base.position = Vector3(0, 0.175, 0)
	sb.add_child(base)

	var shaft := PixelMat.make_part(CylinderMesh.new(), Color(0.90, 0.92, 0.88), 0.026, _tex_stone, Vector2(2.0, 1.5))
	(shaft.mesh as CylinderMesh).top_radius = 0.44
	(shaft.mesh as CylinderMesh).bottom_radius = 0.48
	(shaft.mesh as CylinderMesh).height = height
	shaft.position = Vector3(0, height * 0.5, 0)
	sb.add_child(shaft)

	if height > 2.5:
		var cap := PixelMat.make_part(BoxMesh.new(), Color(0.84, 0.86, 0.82), 0.020, _tex_stone)
		(cap.mesh as BoxMesh).size = Vector3(1.15, 0.28, 1.15)
		cap.position = Vector3(0, height + 0.05, 0)
		sb.add_child(cap)

	var vine := PixelMat.make_part(BoxMesh.new(), Color(0.30, 0.66, 0.26), 0.016)
	(vine.mesh as BoxMesh).size = Vector3(0.55, 0.45, 0.55)
	vine.position = Vector3(0.25, height * 0.55, 0.25)
	sb.add_child(vine)

	add_child(sb)
	_occluders.append({"node": sb, "height": height, "screen_radius": 62.0, "alpha": 1.0})

func _spawn_tree(pos: Vector3, scale_val: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.scale = Vector3.ONE * scale_val
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.55
	cyl.height = 2.5
	col.shape = cyl
	col.position = Vector3(0, 1.25, 0)
	sb.add_child(col)

	var trunk := PixelMat.make_part(CylinderMesh.new(), Color(0.46, 0.30, 0.18), 0.025)
	(trunk.mesh as CylinderMesh).top_radius = 0.28
	(trunk.mesh as CylinderMesh).bottom_radius = 0.42
	(trunk.mesh as CylinderMesh).height = 2.0
	trunk.position = Vector3(0, 1.0, 0)
	sb.add_child(trunk)

	var leaf_cols := [Color(0.24, 0.58, 0.24), Color(0.32, 0.70, 0.28), Color(0.42, 0.78, 0.32)]
	var puffs := [
		[Vector3(0, 2.65, 0), 1.35, 0],
		[Vector3(-0.75, 2.35, 0.45), 0.95, 1],
		[Vector3(0.75, 2.40, -0.35), 0.95, 1],
		[Vector3(0.15, 3.25, 0.20), 0.88, 2]
	]
	for pf in puffs:
		var sph := SphereMesh.new()
		sph.radius = pf[1]
		sph.height = pf[1] * 1.65
		sph.radial_segments = 14
		sph.rings = 8
		var mi := PixelMat.make_part(sph, leaf_cols[pf[2]], 0.032)
		mi.position = pf[0]
		sb.add_child(mi)

	add_child(sb)
	_occluders.append({"node": sb, "height": 4.2 * scale_val, "screen_radius": 84.0, "alpha": 1.0})

func _spawn_rock(pos: Vector3, s: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.scale = Vector3.ONE * s
	var col := CollisionShape3D.new()
	var sph_col := SphereShape3D.new()
	sph_col.radius = 0.85
	col.shape = sph_col
	col.position = Vector3(0, 0.5, 0)
	sb.add_child(col)

	var r1 := PixelMat.make_part(BoxMesh.new(), Color(0.68, 0.70, 0.68), 0.024, _tex_stone, Vector2(1.0, 1.0))
	(r1.mesh as BoxMesh).size = Vector3(1.25, 0.85, 1.05)
	r1.position = Vector3(0, 0.42, 0)
	r1.rotation_degrees = Vector3(6.0, 22.0, -8.0)
	sb.add_child(r1)

	var r2 := PixelMat.make_part(BoxMesh.new(), Color(0.58, 0.60, 0.60), 0.022, _tex_stone, Vector2(0.8, 0.8))
	(r2.mesh as BoxMesh).size = Vector3(0.82, 0.65, 0.78)
	r2.position = Vector3(0.35, 0.34, 0.25)
	r2.rotation_degrees = Vector3(-10.0, -18.0, 12.0)
	sb.add_child(r2)

	var moss := PixelMat.make_part(BoxMesh.new(), Color(0.32, 0.66, 0.28), 0.015)
	(moss.mesh as BoxMesh).size = Vector3(0.68, 0.14, 0.58)
	moss.position = Vector3(-0.08, 0.84, -0.05)
	moss.rotation_degrees = Vector3(4.0, 18.0, -6.0)
	sb.add_child(moss)
	add_child(sb)

func _spawn_flowers() -> void:
	var colors := [Color(1.0, 0.92, 0.32), Color(1.0, 1.0, 0.96), Color(0.96, 0.48, 0.56), Color(0.55, 0.80, 1.0)]
	var box := BoxMesh.new()
	box.size = Vector3(0.16, 0.14, 0.16)
	for i in 48:
		var fx := randf_range(-26.0, 26.0)
		var fz := randf_range(-26.0, 26.0)
		if fx < -11.0 and fz > 11.0:
			continue
		var fl := PixelMat.make_part(box, colors[i % colors.size()], 0.010)
		fl.position = Vector3(fx, 0.07, fz)
		fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fl)

func _build_boss_arena() -> void:
	var center := Vector3(18.0, 0.0, -18.0)
	# Glowing magic rune circle on altar floor
	var ring := TorusMesh.new()
	ring.inner_radius = 5.4
	ring.outer_radius = 5.7
	var r_mi := MeshInstance3D.new()
	r_mi.mesh = ring
	var r_mat := StandardMaterial3D.new()
	r_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	r_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	r_mat.albedo_color = Color(0.32, 0.80, 1.0, 0.62)
	r_mi.material_override = r_mat
	r_mi.position = center + Vector3(0, 0.04, 0)
	r_mi.scale = Vector3(1.0, 0.15, 1.0)
	r_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(r_mi)

	# 6 surrounding ruin pillars
	for i in 6:
		var ang := deg_to_rad(i * 60.0 + 15.0)
		var p_pos := center + Vector3(cos(ang) * 7.6, 0.0, sin(ang) * 7.6)
		_spawn_pillar(p_pos, 3.3 if (i % 2 == 0) else 2.2)

func _spawn_npcs() -> void:
	_create_npc("mina", "米娜（補給與任務）", Vector3(-15.6, 0.0, 15.6), Color(0.24, 0.68, 0.94), Color(0.96, 0.82, 0.32), "按 [F] 領賞/補血")
	_create_npc("luna", "露娜（外觀預覽試抽）", Vector3(-20.4, 0.0, 15.4), Color(0.68, 0.34, 0.92), Color(1.0, 0.78, 0.28), "按 [F] 免費抽外觀")

func _create_npc(npc_id: String, npc_name: String, pos: Vector3, dress_col: Color, hat_col: Color, hint: String) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = 35.0
	n.add_to_group("npcs")
	n.set_meta("npc_id", npc_id)
	n.set_meta("npc_name", npc_name)
	n.set_meta("npc_hint", hint)

	var body := PixelMat.make_part(CylinderMesh.new(), dress_col, 0.024)
	(body.mesh as CylinderMesh).top_radius = 0.22
	(body.mesh as CylinderMesh).bottom_radius = 0.34
	(body.mesh as CylinderMesh).height = 0.85
	body.position = Vector3(0, 0.44, 0)
	n.add_child(body)

	var head := PixelMat.make_part(SphereMesh.new(), Color(1.0, 0.88, 0.78), 0.024)
	(head.mesh as SphereMesh).radius = 0.26
	(head.mesh as SphereMesh).height = 0.50
	head.position = Vector3(0, 1.06, 0)
	n.add_child(head)

	var hair := PixelMat.make_part(SphereMesh.new(), Color(0.28, 0.20, 0.34) if npc_id == "luna" else Color(0.95, 0.68, 0.32), 0.024)
	(hair.mesh as SphereMesh).radius = 0.275
	(hair.mesh as SphereMesh).height = 0.46
	hair.position = Vector3(0, 1.12, -0.03)
	n.add_child(hair)

	var hat := PixelMat.make_part(PrismMesh.new(), hat_col, 0.018)
	(hat.mesh as PrismMesh).size = Vector3(0.38, 0.28, 0.38)
	hat.position = Vector3(0, 1.44, 0)
	n.add_child(hat)

	var eye_b := BoxMesh.new()
	eye_b.size = Vector3(0.06, 0.08, 0.03)
	for sx in [-0.09, 0.09]:
		var e := PixelMat.make_part(eye_b, Color(0.14, 0.10, 0.12), 0.0)
		e.position = Vector3(sx, 1.05, 0.24)
		n.add_child(e)

	add_child(n)

func _spawn_enemies(enemies_root: Node3D, loot_root: Node3D, vfx: VfxManager) -> void:
	var slime_spots := [
		Vector3(-6.0, 0, 5.5), Vector3(-2.5, 0, 2.0), Vector3(-9.5, 0, -4.5),
		Vector3(-12.5, 0, -9.5), Vector3(1.5, 0, -4.5), Vector3(4.5, 0, 1.5)
	]
	for sp in slime_spots:
		_add_enemy("slime", sp, enemies_root, loot_root, vfx)

	var wolf_spots := [
		Vector3(5.5, 0, -8.0), Vector3(11.0, 0, -6.5),
		Vector3(9.0, 0, 8.5), Vector3(13.5, 0, 10.5)
	]
	for wp in wolf_spots:
		_add_enemy("wolf", wp, enemies_root, loot_root, vfx)

	_add_enemy("boss", Vector3(18.0, 0.0, -18.0), enemies_root, loot_root, vfx)

func _add_enemy(kind: String, pos: Vector3, enemies_root: Node3D, loot_root: Node3D, vfx: VfxManager) -> EnemyBase:
	var e := EnemyBase.new()
	e.kind = kind
	e.position = pos
	e.vfx = vfx
	e.loot_parent = loot_root
	enemies_root.add_child(e)
	return e
