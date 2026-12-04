class_name EnemyVisuals
extends RefCounted

static func build_slime() -> Dictionary:
	var root := Node3D.new()
	_add_shadow(root, 0.48)

	var body_pivot := Node3D.new()
	root.add_child(body_pivot)

	var sph := SphereMesh.new()
	sph.radius = 0.45
	sph.height = 0.72
	sph.radial_segments = 16
	sph.rings = 10
	var body_mi := PixelMat.make_part(sph, Color(0.26, 0.72, 1.0), 0.030, null, Vector2.ONE, Color(0.18, 0.55, 1.0), 0.15)
	body_mi.position = Vector3(0, 0.34, 0)
	body_pivot.add_child(body_mi)

	# Cute highlight & eyes (+Z)
	var shine := SphereMesh.new()
	shine.radius = 0.12
	shine.height = 0.16
	var shine_mi := PixelMat.make_part(shine, Color(0.84, 0.96, 1.0), 0.0, null, Vector2.ONE, Color.WHITE, 0.35)
	shine_mi.position = Vector3(-0.16, 0.54, 0.22)
	body_pivot.add_child(shine_mi)

	var eye := BoxMesh.new()
	eye.size = Vector3(0.08, 0.11, 0.04)
	var glint := BoxMesh.new()
	glint.size = Vector3(0.03, 0.035, 0.05)
	for side in [-1.0, 1.0]:
		var e_mi := PixelMat.make_part(eye, Color(0.08, 0.10, 0.16), 0.0)
		e_mi.position = Vector3(side * 0.15, 0.34, 0.42)
		body_pivot.add_child(e_mi)
		var g_mi := PixelMat.make_part(glint, Color.WHITE, 0.0, null, Vector2.ONE, Color.WHITE, 0.4)
		g_mi.position = Vector3(side * 0.135, 0.37, 0.425)
		body_pivot.add_child(g_mi)

	return {"root": root, "body": body_pivot}

static func build_wolf(is_boss: bool = false) -> Dictionary:
	var root := Node3D.new()
	var s := 2.05 if is_boss else 1.0
	_add_shadow(root, 0.65 * s)

	var body_pivot := Node3D.new()
	body_pivot.scale = Vector3.ONE * s
	root.add_child(body_pivot)

	var fur_dark := Color(0.18, 0.22, 0.32) if is_boss else Color(0.28, 0.30, 0.34)
	var fur_mane := Color(0.28, 0.36, 0.52) if is_boss else Color(0.40, 0.43, 0.48)
	var eye_col := Color(0.32, 0.92, 1.0) if is_boss else Color(1.0, 0.72, 0.20)

	# Torso
	var torso := BoxMesh.new()
	torso.size = Vector3(0.46, 0.44, 0.92)
	var t_mi := PixelMat.make_part(torso, fur_dark, 0.028)
	t_mi.position = Vector3(0, 0.52, -0.04)
	body_pivot.add_child(t_mi)

	# Thick ruff / mane
	var mane := BoxMesh.new()
	mane.size = Vector3(0.56, 0.50, 0.44)
	var m_mi := PixelMat.make_part(mane, fur_mane, 0.028)
	m_mi.position = Vector3(0, 0.62, 0.28)
	body_pivot.add_child(m_mi)

	# Head & Snout (+Z)
	var head := BoxMesh.new()
	head.size = Vector3(0.40, 0.36, 0.42)
	var h_mi := PixelMat.make_part(head, fur_dark, 0.026)
	h_mi.position = Vector3(0, 0.74, 0.52)
	body_pivot.add_child(h_mi)

	var snout := BoxMesh.new()
	snout.size = Vector3(0.22, 0.18, 0.28)
	var s_mi := PixelMat.make_part(snout, fur_mane, 0.020)
	s_mi.position = Vector3(0, 0.68, 0.78)
	body_pivot.add_child(s_mi)

	# Ears & Glowing Eyes
	var ear := PrismMesh.new()
	ear.size = Vector3(0.12, 0.24, 0.12)
	var eye := BoxMesh.new()
	eye.size = Vector3(0.08, 0.06, 0.04)
	for side in [-1.0, 1.0]:
		var e_mi := PixelMat.make_part(ear, fur_dark, 0.020)
		e_mi.position = Vector3(side * 0.14, 0.98, 0.46)
		e_mi.rotation_degrees = Vector3(0, 0, side * -14.0)
		body_pivot.add_child(e_mi)

		var ey := PixelMat.make_part(eye, eye_col, 0.0, null, Vector2.ONE, eye_col, 1.4)
		ey.position = Vector3(side * 0.11, 0.78, 0.73)
		body_pivot.add_child(ey)

	# 4 Legs
	var leg := BoxMesh.new()
	leg.size = Vector3(0.14, 0.38, 0.16)
	for lx in [-0.18, 0.18]:
		for lz in [-0.36, 0.28]:
			var l_mi := PixelMat.make_part(leg, fur_dark, 0.020)
			l_mi.position = Vector3(lx, 0.20, lz)
			body_pivot.add_child(l_mi)

	# Tail
	var tail := BoxMesh.new()
	tail.size = Vector3(0.14, 0.16, 0.46)
	var tail_mi := PixelMat.make_part(tail, fur_mane, 0.022)
	tail_mi.position = Vector3(0, 0.64, -0.62)
	tail_mi.rotation_degrees = Vector3(28.0, 0.0, 0.0)
	body_pivot.add_child(tail_mi)

	# Boss extra spirit crystals & crown horns
	if is_boss:
		var crystal := PrismMesh.new()
		crystal.size = Vector3(0.18, 0.38, 0.18)
		for idx in range(3):
			var c_mi := PixelMat.make_part(crystal, Color(0.32, 0.88, 1.0), 0.020, null, Vector2.ONE, Color(0.28, 0.82, 1.0), 0.95)
			c_mi.position = Vector3(0, 0.94 - idx * 0.05, 0.18 - idx * 0.28)
			c_mi.rotation_degrees = Vector3(-22.0, 0.0, 0.0)
			body_pivot.add_child(c_mi)

		var horn := PrismMesh.new()
		horn.size = Vector3(0.10, 0.32, 0.10)
		for side in [-1.0, 1.0]:
			var hr := PixelMat.make_part(horn, Color(1.0, 0.82, 0.28), 0.018, null, Vector2.ONE, Color(1.0, 0.78, 0.25), 0.5)
			hr.position = Vector3(side * 0.18, 1.04, 0.62)
			hr.rotation_degrees = Vector3(20.0, 0.0, side * -28.0)
			body_pivot.add_child(hr)

	return {"root": root, "body": body_pivot}

static func _add_shadow(parent: Node3D, radius: float) -> void:
	var sh := CylinderMesh.new()
	sh.top_radius = radius
	sh.bottom_radius = radius
	sh.height = 0.02
	var mi := MeshInstance3D.new()
	mi.mesh = sh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.08, 0.12, 0.08, 0.42)
	mi.material_override = mat
	mi.position = Vector3(0, 0.015, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
