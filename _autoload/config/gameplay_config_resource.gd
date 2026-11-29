class_name GameplayConfigResource
extends ConfigResource

@export var progression: int
@export var is_hud_hidden: bool
@export var is_fps_counter_visible: bool


func apply() -> void:
	Global.game.progression = progression
