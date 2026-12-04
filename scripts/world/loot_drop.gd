class_name LootDrop
extends Node3D

var item_id: String = ""
var _gem: MeshInstance3D
var _t: float = 0.0
var _collected: bool = false

func _ready() -> void:
	add_to_group("loot")
	var item: Dictionary = GameState.ITEM_DB.get(item_id, {})
	var rarity: int = int(item.get("rarity", 1))
	var col: Color = GameState.RARITY_COLORS[clampi(rarity, 0, 3)]

	# Light beam pillar
	var beam := CylinderMesh.new()
	beam.top_radius = 0.04
	beam.bottom_radius = 0.24
	beam.height = 1.85
	var b_mi := MeshInstance3D.new()
	b_mi.mesh = beam
	var b_mat := StandardMaterial3D.new()
	b_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b_mat.albedo_color = Color(col.r, col.g, col.b, 0.42)
	b_mi.material_override = b_mat
	b_mi.position = Vector3(0, 0.92, 0)
	b_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(b_mi)

	# Floating chest / gem
	var box := BoxMesh.new()
	box.size = Vector3(0.36, 0.30, 0.36)
	_gem = PixelMat.make_part(box, col, 0.020, null, Vector2.ONE, col, 0.55)
	_gem.position = Vector3(0, 0.42, 0)
	add_child(_gem)

func _process(dt: float) -> void:
	_t += dt
	if _gem:
		_gem.position.y = 0.42 + sin(_t * 4.2) * 0.10
		_gem.rotation.y += dt * 2.2

func get_label_text() -> String:
	var item: Dictionary = GameState.ITEM_DB.get(item_id, {})
	return item.get("name", "戰利品")

func get_rarity_color() -> Color:
	var item: Dictionary = GameState.ITEM_DB.get(item_id, {})
	return GameState.RARITY_COLORS[clampi(int(item.get("rarity", 1)), 0, 3)]

func collect() -> void:
	if _collected:
		return
	_collected = true
	GameState.add_item_to_inventory(item_id)
	SfxManager.play("loot")
	queue_free()
