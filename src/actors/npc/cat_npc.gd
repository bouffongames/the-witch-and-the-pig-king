@tool
class_name CatNPC
extends Node3D

@export var fade_shader: Shader

@export var fur_material: StandardMaterial3D:
	set(value):
		fur_material = value
		_update()
@export var fur2_material: StandardMaterial3D:
	set(value):
		fur2_material = value
		_update()
@export var whiskers_material: StandardMaterial3D:
	set(value):
		whiskers_material = value
		_update()

@export var _head: MeshInstance3D
@export var _left_arm: MeshInstance3D
@export var _right_arm: MeshInstance3D

var _materials: Array[ShaderMaterial]


func _ready() -> void:
	_update()


func fade() -> void:
	_recursive(self)
	var tween: Tween = get_tree().create_tween()
	tween.tween_method(
		_set_shader_value,
		0.0,
		1.0,
		0.433
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_shader_value(value: float) -> void:
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter("effect_strength", value)


func _recursive(current_node: Node, current_depth: int = 0) -> void:
	for node: Node in current_node.get_children():
		var mesh: MeshInstance3D = node as MeshInstance3D
		if is_instance_valid(mesh):

			for i: int in range(mesh.get_surface_override_material_count()):
				var original_material: StandardMaterial3D = mesh.get_active_material(i) as StandardMaterial3D

				var fade_material: ShaderMaterial = ShaderMaterial.new()
				_materials.append(fade_material)
				fade_material.shader = fade_shader
				fade_material.set_shader_parameter("albedo_texture", original_material.albedo_texture)
				fade_material.set_shader_parameter("albedo_color", original_material.albedo_color)
				fade_material.set_shader_parameter("cutoff_local_y", -100.0)

				mesh.set_surface_override_material(i, fade_material)

		_recursive(node, current_depth + 1)


func _update() -> void:
	if not is_instance_valid(fur_material) \
		or not is_instance_valid(fur2_material) \
		or not is_instance_valid(whiskers_material):
		return

	if is_instance_valid(_head):
		_head.set_surface_override_material(1, fur_material)
		_head.set_surface_override_material(2, fur2_material)
		_head.set_surface_override_material(3, whiskers_material)
	if is_instance_valid(_left_arm):
		_left_arm.set_surface_override_material(1, fur_material)
	if is_instance_valid(_right_arm):
		_right_arm.set_surface_override_material(1, fur_material)
