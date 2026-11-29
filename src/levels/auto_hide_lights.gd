extends Node
## Auto hide all torches based on how far the torch is from the player.

const GROUP_NAME: String = "light"

@export var player: Player
@export var distance: float = 20.0

var _torches: Array[TorchWall] = []


func _ready() -> void:
	for node: Node in get_tree().get_nodes_in_group(GROUP_NAME):
		var torch: TorchWall = node as TorchWall
		if is_instance_valid(torch):
			_torches.append(torch)


func _physics_process(_delta: float) -> void:
	for torch: TorchWall in _torches:
		if torch.global_position.distance_to(player.global_position) <= distance:
			torch.show_light()
		else:
			torch.hide_light()
