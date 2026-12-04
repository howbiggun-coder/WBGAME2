class_name VfxManager
extends Node3D

var _slash_shader: Shader
var _arc_mesh_cache: ArrayMesh

func _ready() -> void:
	_slash_shader = load("res://assets/shaders/slash_arc.gdshader")
	_arc_mesh_cache = _create_arc_mesh(1.0, 0.36, -100.0, 100.0, 22)

func _create_arc_mesh(r_outer: float, r_inner: float, deg_start: float, deg_end: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var u0 := float(i) / segs
		var u1 := float(i + 1) / segs
		var a0 := deg_to_rad(lerpf(deg_start, deg_end, u0))
		var a1 := deg_to_rad(lerpf(deg_start, deg_end, u1))

		var in0 := Vector3(sin(a0) * r_inner, 0.0, cos(a0) * r_inner)
		var out0 := Vector3(sin(a0) * r_outer, 0.0, cos(a0) * r_outer)
		var in1 := Vector3(sin(a1) * r_inner, 0.0, cos(a1) * r_inner)
		var out1 := Vector3(sin(a1) * r_outer, 0.0, cos(a1) * r_outer)

		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(in0)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(out0)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(out1)

		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(in0)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(out1)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(in1)
	return st.commit()

func spawn_slash_arc(pos: Vector3, yaw: float, radius: float, core_col: Color, rim_col: Color, flip: bool = false) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _arc_mesh_cache
	var mat := ShaderMaterial.new()
	mat.shader = _slash_shader
	mat.set_shader_parameter("core_color", core_col)
	mat.set_shader_parameter("rim_color", rim_col)
	mat.set_shader_parameter("progress", 0.1)
	mat.set_shader_parameter("alpha_mult", 1.15)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(0.0, yaw, deg_to_rad(-18.0 if flip else 14.0))
	mi.scale = Vector3(radius * (-1.0 if flip else 1.0), 1.0, radius)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_method(func(v: float): mat.set_shader_parameter("progress", v), 0.12, 1.12, 0.22)
	tw.tween_method(func(v: float): mat.set_shader_parameter("alpha_mult", v), 1.2, 0.0, 0.24)
	tw.chain().tween_callback(mi.queue_free)

func spawn_hit_sparks(pos: Vector3, col: Color, count: int = 7) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.14, 0.14, 0.14)
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = box
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = col
		mi.material_override = mat
		mi.position = pos
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

		var ang := randf() * TAU
		var spd := randf_range(1.4, 3.2)
		var dest := pos + Vector3(cos(ang) * spd * 0.26, randf_range(0.15, 0.9), sin(ang) * spd * 0.26)
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "position", dest, 0.22).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3(0.02, 0.02, 0.02), 0.22)
		tw.chain().tween_callback(mi.queue_free)

func spawn_ring_shockwave(pos: Vector3, col: Color, max_radius: float, dur: float = 0.30) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.0
	var mi := MeshInstance3D.new()
	mi.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(col.r, col.g, col.b, 0.90)
	mi.material_override = mat
	mi.position = Vector3(pos.x, 0.05, pos.z)
	mi.scale = Vector3(0.25, 0.18, 0.25)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(max_radius, 0.18, max_radius), dur).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)

func spawn_move_indicator(pos: Vector3) -> void:
	spawn_ring_shockwave(pos, Color(0.35, 1.0, 0.45), 0.65, 0.26)

func spawn_dash_ghost(pos: Vector3, yaw: float) -> void:
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.height = 1.05
	var mi := MeshInstance3D.new()
	mi.mesh = cap
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.40, 0.88, 1.0, 0.55)
	mi.material_override = mat
	mi.position = pos + Vector3(0, 0.62, 0)
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.22)
	tw.tween_property(mi, "scale", Vector3(0.85, 1.08, 0.85), 0.22)
	tw.chain().tween_callback(mi.queue_free)

func spawn_starfall_pillar(pos: Vector3) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.25
	cyl.bottom_radius = 1.45
	cyl.height = 12.0
	var mi := MeshInstance3D.new()
	mi.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.50, 0.88, 1.0, 0.44)
	mi.material_override = mat
	mi.position = Vector3(pos.x, 6.0, pos.z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var core := CylinderMesh.new()
	core.top_radius = 0.48
	core.bottom_radius = 0.62
	core.height = 12.0
	var c_mi := MeshInstance3D.new()
	c_mi.mesh = core
	var c_mat := StandardMaterial3D.new()
	c_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	c_mat.albedo_color = Color(1.0, 0.96, 0.72, 0.64)
	c_mi.material_override = c_mat
	c_mi.position = Vector3(pos.x, 6.0, pos.z)
	c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c_mi)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(1.45, 1.0, 1.45), 0.42)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.44)
	tw.tween_property(c_mat, "albedo_color:a", 0.0, 0.36)
	tw.chain().tween_callback(func():
		mi.queue_free()
		c_mi.queue_free()
	)

func spawn_telegraph_circle(pos: Vector3, radius: float, dur: float) -> void:
	var outer := CylinderMesh.new()
	outer.top_radius = radius
	outer.bottom_radius = radius
	outer.height = 0.02
	var o_mi := MeshInstance3D.new()
	o_mi.mesh = outer
	var o_mat := StandardMaterial3D.new()
	o_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	o_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	o_mat.albedo_color = Color(1.0, 0.18, 0.14, 0.25)
	o_mi.material_override = o_mat
	o_mi.position = Vector3(pos.x, 0.03, pos.z)
	o_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o_mi)

	var fill := CylinderMesh.new()
	fill.top_radius = radius
	fill.bottom_radius = radius
	fill.height = 0.025
	var f_mi := MeshInstance3D.new()
	f_mi.mesh = fill
	var f_mat := StandardMaterial3D.new()
	f_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	f_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	f_mat.albedo_color = Color(1.0, 0.22, 0.14, 0.52)
	f_mi.material_override = f_mat
	f_mi.position = Vector3(pos.x, 0.035, pos.z)
	f_mi.scale = Vector3(0.05, 1.0, 0.05)
	f_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(f_mi)

	var tw := create_tween()
	tw.tween_property(f_mi, "scale", Vector3(1.0, 1.0, 1.0), dur)
	tw.tween_callback(func():
		o_mi.queue_free()
		f_mi.queue_free()
	)

func spawn_telegraph_line(pos: Vector3, yaw: float, length: float, width: float, dur: float) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(width, 0.02, length)
	var o_mi := MeshInstance3D.new()
	o_mi.mesh = box
	var o_mat := StandardMaterial3D.new()
	o_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	o_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	o_mat.albedo_color = Color(1.0, 0.20, 0.16, 0.28)
	o_mi.material_override = o_mat

	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	o_mi.position = Vector3(pos.x, 0.035, pos.z) + dir * (length * 0.5)
	o_mi.rotation.y = yaw
	o_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o_mi)

	var f_mi := MeshInstance3D.new()
	f_mi.mesh = box
	var f_mat := StandardMaterial3D.new()
	f_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	f_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	f_mat.albedo_color = Color(1.0, 0.24, 0.16, 0.55)
	f_mi.material_override = f_mat
	f_mi.position = o_mi.position
	f_mi.rotation.y = yaw
	f_mi.scale = Vector3(1.0, 1.0, 0.05)
	f_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(f_mi)

	var tw := create_tween()
	tw.tween_property(f_mi, "scale:z", 1.0, dur)
	tw.tween_callback(func():
		o_mi.queue_free()
		f_mi.queue_free()
	)
