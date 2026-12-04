class_name IsoCamera
extends Camera3D

var follow_target: Node3D
var smooth_pos: Vector3 = Vector3(-18.0, 0.0, 18.0)
var shake_amount: float = 0.0
var subviewport: SubViewport
var viewport_container: SubViewportContainer

func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	size = 13.5
	near = 0.5
	far = 140.0
	rotation_degrees = Vector3(-36.0, 45.0, 0.0)
	_apply_transform(smooth_pos, Vector3.ZERO)

func _process(dt: float) -> void:
	if follow_target != null and is_instance_valid(follow_target):
		smooth_pos = smooth_pos.lerp(follow_target.global_position, clampf(dt * 8.5, 0.0, 1.0))
	var shake_off := Vector3.ZERO
	if shake_amount > 0.001:
		shake_amount = maxf(0.0, shake_amount - dt * 2.2)
		var mag := shake_amount * 0.45
		shake_off = Vector3(randf_range(-mag, mag), randf_range(-mag, mag), randf_range(-mag, mag))
	_apply_transform(smooth_pos, shake_off)

func snap_to_target() -> void:
	if follow_target != null and is_instance_valid(follow_target):
		smooth_pos = follow_target.global_position
		_apply_transform(smooth_pos, Vector3.ZERO)

func add_shake(amount: float) -> void:
	shake_amount = minf(1.0, shake_amount + amount)

func _apply_transform(focus: Vector3, offset: Vector3) -> void:
	var back := global_transform.basis.z
	global_position = focus + Vector3(0, 0.85, 0) + back * 28.0 + offset

func _container_pos_to_subviewport(local_pos: Vector2) -> Vector2:
	if subviewport == null:
		return local_pos
	var base_size := Vector2(get_window().size)
	if viewport_container != null and viewport_container.size.x > 0.0 and viewport_container.size.y > 0.0:
		base_size = viewport_container.size
	if base_size.x <= 0.0 or base_size.y <= 0.0:
		return local_pos
	return local_pos * (Vector2(subviewport.size) / base_size)

func screen_to_world_floor(container_pos: Vector2) -> Vector3:
	var vp_pos := _container_pos_to_subviewport(container_pos)
	var ray_orig := project_ray_origin(vp_pos)
	var ray_dir := project_ray_normal(vp_pos)
	if absf(ray_dir.y) < 0.001:
		return smooth_pos
	var t := -ray_orig.y / ray_dir.y
	return ray_orig + ray_dir * t

func get_mouse_world_floor() -> Vector3:
	if viewport_container != null:
		return screen_to_world_floor(viewport_container.get_local_mouse_position())
	return screen_to_world_floor(get_viewport().get_mouse_position())

func world_to_hud(world_pos: Vector3, hud_size: Vector2) -> Vector2:
	var vp_pos := unproject_position(world_pos)
	if subviewport == null or subviewport.size.x <= 0 or subviewport.size.y <= 0:
		return vp_pos
	return vp_pos * (hud_size / Vector2(subviewport.size))
