extends Node3D

@export var player: Player
@export var journal: Journal
@export var door: Door
@export var door_gate: DoorGate
@export var key: Interactable

@export var pressure_tile: PressureTile
@export var trap: TrapFloor

@export var guard: Guard

@export var checkpoint_player_marker: Marker3D


func _ready() -> void:
	AudioManager.play_music("level4", -6.0)
	player.hud.enable_spells("anger")  # exclude anger spell in case we loaded a checkpoint

	for g: Guard in get_tree().get_nodes_in_group("Guard"):
		g.player = player
		g.player_caught.connect(_reset_level)  # reset the level if the player is caught

	key.visible = false
	if Global.game.anger_spell_learned:
		player.global_position = checkpoint_player_marker.global_position
		player.global_rotation = checkpoint_player_marker.global_rotation
		door_gate.open_door()
		key.visible = false
		trap.disable()


	if Global.game.get_state() == Game.GameState.NONE:
		# testing purposes only
		Global.game.merge_spell_learned = true
		Global.game.mind_control_spell_learned = true
		player.hud.enable_spells("anger")
		Global.game.set_state(Game.GameState.PLAYING)
		Global.scene._scene_path = Const.SCENE_LEVEL_04
		_on_scene_changed()

	Global.scene.changed.connect(_on_scene_changed)
	Global.scene.restarting.connect(_on_scene_restarting)
	journal.interacted.connect(_on_journal_interacted)
	key.interacted.connect(_on_key_interacted)
	door.interacted.connect(_on_door_interacted)
	pressure_tile.state_changed.connect(_on_pressure_tile_state_changed)


func _on_scene_changed() -> void:
	if Global.scene.changed.is_connected(_on_scene_changed):
		Global.scene.changed.disconnect(_on_scene_changed)

	if Global.game.anger_spell_learned:
		return

	Dialogue.play_from_string("""
	The Mind Read spell can reveal secrets.
	""")

	await guard.thought_read
	key.visible = true


func _on_scene_restarting() -> void:
	if Global.scene.restarting.is_connected(_on_scene_restarting):
		Global.scene.restarting.disconnect(_on_scene_restarting)

	# reset level state if the player has requested to restart the level
	Global.game.anger_spell_learned = false


func _on_journal_interacted() -> void:
	AudioManager.play_sfx("journal discovered", 0.0, 0.0, -7.0)
	Global.game.anger_spell_learned = true

	journal.hide()
	Dialogue.play_from_string("""
	You have learned the Paranoia spell!
	You can now distract (two) guards when they are standing close to one another.
	Press 'R' to anger the guards!
	""")

	door.disabled = false


func _on_door_interacted() -> void:
	Global.game.set_progression(5)
	AudioManager.play_sfx("wood door next level")
	Global.scene.change(Const.SCENE_LEVEL_05)


func _on_pressure_tile_state_changed(pressed: bool) -> void:
	if pressed:
		AudioManager.play_sfx("plate pressed", 0.0, 0.0, 2.0)
		trap.disable()  # the trap is permanently disabled
		key.disabled = false


func _on_key_interacted() -> void:
	key.visible = false
	door_gate.open_door()  # animates the door opening and rebakes the navigation


func _reset_level() -> void:
	get_tree().paused = false  # HACK player can get stuck in a minigame if caught
	Dialogue.forcibly_end_dialogue()
	Global.scene.change(Const.SCENE_LEVEL_04)
