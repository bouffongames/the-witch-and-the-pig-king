extends Node3D

@export var player: Player


func _ready() -> void:
	player.hud.enable_spells("paranoia")  # exclude anger spell in case we loaded a checkpoint


func _on_door_interacted() -> void:
	Global.game.set_progression(5)
	AudioManager.play_sfx("wood door next level")
	Global.scene.change(Const.SCENE_LEVEL_05)
