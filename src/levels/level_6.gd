extends Node3D

@export var player: Player
@export var door: Door
@export var door_gates: Array[DoorGate]
@export var key: Interactable

@export var guard: Guard


func _ready() -> void:
	AudioManager.play_music("level6", -5.0)
	player.hud.enable_spells()

	key.visible = false  # key should be hidden at the start of the level
	door.disabled = true

	for g: Guard in get_tree().get_nodes_in_group("Guard"):
		g.player = player
		g.player_caught.connect(_reset_level)  # reset the level if the player is caught
	
	if Global.game.get_state() == Game.GameState.NONE:
		Global.game.merge_spell_learned = true
		Global.game.mind_control_spell_learned = true
		Global.game.anger_spell_learned = true
		player.hud.enable_spells()
		Global.game.set_state(Game.GameState.PLAYING)
		Global.scene._scene_path = Const.SCENE_LEVEL_06
		_on_scene_changed()

	Global.scene.changed.connect(_on_scene_changed)
	key.interacted.connect(_on_key_interacted)
	door.interacted.connect(_on_door_interacted)


func _on_scene_changed() -> void:
	if Global.scene.changed.is_connected(_on_scene_changed):
		Global.scene.changed.disconnect(_on_scene_changed)

	Dialogue.play_from_string("""
	Witch: Before I leave, I should unlock all these prison cells and free my friends!
	Witch: One of these guards should know where the key is.
	""")

	await guard.thought_read
	key.visible = true


func _on_door_interacted() -> void:
	AudioManager.play_sfx("wood door next level")
	AudioManager.stop_music(1.0)
	Global.scene.change(Const.SCENE_END)


func _on_key_interacted() -> void:
	key.visible = false
	AudioManager.play_sfx("open metal door", 1.0, 1.0,-3.0)
	for door_gate: DoorGate in door_gates:
		door_gate.open_door(false)
	door.disabled = false
	
	# make prisoners disappear
	for npc: CatNPC in get_tree().get_nodes_in_group("npc"):
		npc.fade()


func _reset_level() -> void:
	get_tree().paused = false  # HACK player can get stuck in a minigame if caught
	Dialogue.forcibly_end_dialogue()
	Global.scene.change(Const.SCENE_LEVEL_06)
