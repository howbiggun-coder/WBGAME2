class_name PixelMat
extends RefCounted

static var _toon_shader: Shader = null
static var _outline_shader: Shader = null

static func _ensure_shaders() -> void:
	if _toon_shader == null:
		_toon_shader = load("res://assets/shaders/toon_pixel.gdshader")
	if _outline_shader == null:
		_outline_shader = load("res://assets/shaders/outline_hull.gdshader")

static func make_toon(
	color: Color,
	outline_w: float = 0.026,
	tex: Texture2D = null,
	uv_scale: Vector2 = Vector2.ONE,
	emission_col: Color = Color.BLACK,
	emission_str: float = 0.0
) -> ShaderMaterial:
	_ensure_shaders()
	var mat := ShaderMaterial.new()
	mat.shader = _toon_shader
	mat.set_shader_parameter("albedo_color", color)
	if tex != null:
		mat.set_shader_parameter("use_texture", true)
		mat.set_shader_parameter("albedo_tex", tex)
		mat.set_shader_parameter("uv_scale", uv_scale)
	else:
		mat.set_shader_parameter("use_texture", false)
	if emission_str > 0.0:
		mat.set_shader_parameter("emission_color", emission_col)
		mat.set_shader_parameter("emission_strength", emission_str)
	if outline_w > 0.0:
		var out_mat := ShaderMaterial.new()
		out_mat.shader = _outline_shader
		out_mat.set_shader_parameter("outline_width", outline_w)
		out_mat.set_shader_parameter("outline_color", Color(0.11, 0.09, 0.14, 1.0))
		mat.next_pass = out_mat
	return mat

static func make_part(
	mesh: Mesh,
	color: Color,
	outline_w: float = 0.024,
	tex: Texture2D = null,
	uv_scale: Vector2 = Vector2.ONE,
	emission_col: Color = Color.BLACK,
	emission_str: float = 0.0
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = make_toon(color, outline_w, tex, uv_scale, emission_col, emission_str)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mi

static func set_tree_hit_flash(root: Node, flash: float) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and child.material_override is ShaderMaterial:
			(child.material_override as ShaderMaterial).set_shader_parameter("hit_flash", flash)
		set_tree_hit_flash(child, flash)

static func set_tree_fade(root: Node, alpha: float) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and child.material_override is ShaderMaterial:
			var sm := child.material_override as ShaderMaterial
			sm.set_shader_parameter("fade_alpha", alpha)
			if sm.next_pass is ShaderMaterial:
				(sm.next_pass as ShaderMaterial).set_shader_parameter("fade_alpha", alpha)
		set_tree_fade(child, alpha)
