class_name TorchWall
extends Node3D

@export var light: OmniLight3D
@export var particles: CPUParticles3D


func _ready() -> void:
	hide_light()


func show_light() -> void:
	light.visible = true
	particles.visible = true
	

func hide_light() -> void:
	light.visible = false
	particles.visible = false
