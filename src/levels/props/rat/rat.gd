class_name Rat
extends Node3D

@export var path: Path3D
@export var autostart: bool = false
## Meters per second along the path.
@export var speed: float = 5.0

var _distance: float = 0.0
var _running: bool = false
var _base_scale: Vector3

@onready var _animation_player: AnimationPlayer = $rat/AnimationPlayer


func _ready() -> void:
	set_process(false)
	_base_scale = scale
	_animation_player.play("Idle")

	if _has_valid_path():
		_snap_to_path()

	if autostart:
		run()


func run() -> void:
	if _running:
		return

	if not _has_valid_path():
		push_warning("%s has no Path3D with a curve assigned" % name)
		return

	_running = true
	_distance = 0.0
	_snap_to_path()
	_animation_player.play("Run")
	set_process(true)


func _process(delta: float) -> void:
	if not _has_valid_path():
		queue_free()
		return

	_distance += speed * delta
	if _distance >= path.curve.get_baked_length():
		queue_free()
		return

	_snap_to_path()


func _snap_to_path() -> void:
	var sample := path.curve.sample_baked_with_rotation(_distance)
	var forward := path.global_basis * -sample.basis.z
	global_position = path.global_transform * sample.origin
	if not forward.cross(Vector3.UP).is_zero_approx():
		global_basis = Basis.looking_at(forward, Vector3.UP) * Basis.from_scale(_base_scale)


func _has_valid_path() -> bool:
	return is_instance_valid(path) and path.curve != null and path.curve.point_count >= 2
