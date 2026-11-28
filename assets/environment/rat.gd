extends Node3D

@export var speed := 3.0
@export var pause_min := 2.0
@export var pause_max := 8.0

@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var agent: NavigationAgent3D = $NavigationAgent3D

var waiting := true

func _ready() -> void:
	if debug_visible:
		_make_marker()
	
	agent.path_desired_distance = 0.3
	agent.target_desired_distance = 0.5
	var map := get_world_3d().navigation_map
	while NavigationServer3D.map_get_iteration_id(map) == 0 \
			or NavigationServer3D.map_get_regions(map).is_empty():
		await get_tree().physics_frame
	global_position = get_tree().get_nodes_in_group("spawn_rat").pick_random().global_position
	_pick_new_target()

@export var debug_visible := true

func _make_marker() -> void:
	var mesh_instance := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.15
	esfera.height = 0.3
	mesh_instance.mesh = esfera

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.RED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # fica visível mesmo no escuro
	mat.no_depth_test = true  # aparece mesmo atrás de paredes
	mesh_instance.material_override = mat

	add_child(mesh_instance)

func _physics_process(delta: float) -> void:
	if waiting:
		return

	if agent.is_navigation_finished():
		_start_pause()
		return

	var next_pos := agent.get_next_path_position()
	var dir := (next_pos - global_position).normalized()
	global_position += dir * speed * delta

func _pick_new_target() -> void:
	var map := get_world_3d().navigation_map
	agent.target_position = NavigationServer3D.map_get_random_point(map, 1, true)
	audio.pitch_scale = randf_range(0.9, 1.15)  
	audio.play()
	waiting = false

func _start_pause() -> void:
	waiting = true
	audio.stop()
	await get_tree().create_timer(randf_range(pause_min, pause_max)).timeout
	_pick_new_target()
