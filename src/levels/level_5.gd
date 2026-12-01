extends Node3D

@export var player: Player
@export var door: Door

@export var pressure_tile_1: PressureTile
@export var pressure_tile_3: PressureTile
@export var pressure_tile_2: PressureTile

@export var trap_floor_1: TrapFloor
@export var trap_floor_2: TrapFloor
@export var trap_floor_3: TrapFloor


func _ready() -> void:
	AudioManager.play_music("level5")
	player.hud.enable_spells()

	for g: Guard in get_tree().get_nodes_in_group("Guard"):
		g.player = player
		g.player_caught.connect(_reset_level)  # reset the level if the player is caught

	if Global.game.get_state() == Game.GameState.NONE:
		Global.game.merge_spell_learned = true
		Global.game.mind_control_spell_learned = true
		Global.game.anger_spell_learned = true
		player.hud.enable_spells()
		Global.game.set_state(Game.GameState.PLAYING)
		Global.scene._scene_path = Const.SCENE_LEVEL_05
		_on_scene_changed()

	Global.scene.changed.connect(_on_scene_changed)
	door.interacted.connect(_on_door_interacted)
	pressure_tile_1.state_changed.connect(_on_pressure_tile_state_changed.bind(trap_floor_1))
	pressure_tile_2.state_changed.connect(_on_pressure_tile_state_changed.bind(trap_floor_2))
	pressure_tile_3.state_changed.connect(_on_pressure_tile_state_changed.bind(trap_floor_3))


func _on_scene_changed() -> void:
	if Global.scene.changed.is_connected(_on_scene_changed):
		Global.scene.changed.disconnect(_on_scene_changed)


func _on_door_interacted() -> void:
	Global.game.set_progression(6)
	AudioManager.play_sfx("wood door next level")
	AudioManager.stop_music(1.0)
	Global.scene.change(Const.SCENE_LEVEL_06)


func _on_pressure_tile_state_changed(pressed: bool, trap: TrapFloor) -> void:
	if pressed:
		AudioManager.play_sfx("plate pressed", 0.0, 0.0, 2.0)
		trap.disable()  # the trap is permanently disabled


func _reset_level() -> void:
	get_tree().paused = false  # HACK player can get stuck in a minigame if caught
	Dialogue.forcibly_end_dialogue()
	Global.scene.change(Const.SCENE_LEVEL_05)
