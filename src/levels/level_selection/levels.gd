class_name Levels
extends Control

const NORMAL_COLOR: Color = Color.WHITE
const HOVER_COLOR: Color = Color(0.8, 0.8, 0.8)
const PRESSED_COLOR: Color = Color(0.6, 0.6, 0.6)
const DISABLED_COLOR: Color = Color(0.45, 0.45, 0.45)

signal back_button_pressed

@export var level_1_button: TextureButton
@export var level_2_button: TextureButton
@export var level_3_button: TextureButton
@export var level_4_button: TextureButton
@export var level_5_button: TextureButton
@export var level_6_button: TextureButton

@export var level_1_sub_viewport: SubViewport
@export var level_2_sub_viewport: SubViewport
@export var level_3_sub_viewport: SubViewport
@export var level_4_sub_viewport: SubViewport
@export var level_5_sub_viewport: SubViewport
@export var level_6_sub_viewport: SubViewport

@export var back_button: Button

# TODO add state to determine when to show levels
# TODO add keybinding (or add it to the gameplay options0 to reset state to not show levels
# TODO add level 4 subviewport
# TODO add level state progression to only unlock levels that the player has completed

var _buttons: Array[BaseButton]

func _ready() -> void:
	_buttons = [
		level_1_button,
		level_2_button,
		level_3_button,
		level_4_button,
		level_5_button,
		level_6_button,
	]
	for button: BaseButton in _buttons:
		button.mouse_entered.connect(_update.bind(button))
		button.mouse_exited.connect(_update.bind(button))
		button.button_down.connect(_update.bind(button))
		button.button_up.connect(_update.bind(button))
		_update(button)

	level_1_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_01))
	level_2_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_02))
	level_3_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_03))
	level_4_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_04))
	level_5_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_05))
	level_6_button.pressed.connect(_change_level.bind(Const.SCENE_LEVEL_06))

	visibility_changed.connect(_on_visibility_changed)
	back_button.pressed.connect(_on_back_button_pressed)


	_create_textures()


func _on_visibility_changed() -> void:
	# disable buttons based on progression
	for button: BaseButton in _buttons:
		button.disabled = true
		if _buttons.find(button) < Global.game.progression:
			button.disabled = false
		_update(button)


func _on_back_button_pressed() -> void:
	visible = false
	back_button_pressed.emit()


func _change_level(scene_path: String) -> void:
	match scene_path:
		Const.SCENE_LEVEL_03:
			Global.game.merge_spell_learned = true
		Const.SCENE_LEVEL_04:
			Global.game.merge_spell_learned = true
			Global.game.mind_control_spell_learned = true
		Const.SCENE_LEVEL_05, Const.SCENE_LEVEL_06:
			Global.game.merge_spell_learned = true
			Global.game.mind_control_spell_learned = true
			Global.game.anger_spell_learned = true

	AudioManager.stop_music(1.0)
	AudioManager.play_ui("start_stinger")
	Global.game.set_state(Game.GameState.PLAYING)
	Global.scene.change(scene_path)


func _update(button: BaseButton) -> void:
	if button.disabled:
		button.modulate = DISABLED_COLOR
	elif button.is_pressed():
		button.modulate = PRESSED_COLOR
	elif button.is_hovered():
		button.modulate = HOVER_COLOR
	else:
		button.modulate = NORMAL_COLOR


func _create_textures() -> void:
	# wait for the initial frame draw before accessing the textures
	await RenderingServer.frame_post_draw

	var level_1_image: Image = level_1_sub_viewport.get_texture().get_image()
	level_1_button.texture_normal = ImageTexture.create_from_image(level_1_image)
	level_1_sub_viewport.queue_free()

	var level_2_image: Image = level_2_sub_viewport.get_texture().get_image()
	level_2_button.texture_normal = ImageTexture.create_from_image(level_2_image)
	level_2_sub_viewport.queue_free()

	var level_3_image: Image = level_3_sub_viewport.get_texture().get_image()
	level_3_button.texture_normal = ImageTexture.create_from_image(level_3_image)
	level_3_sub_viewport.queue_free()

	var level_4_image: Image = level_4_sub_viewport.get_texture().get_image()
	level_4_button.texture_normal = ImageTexture.create_from_image(level_4_image)
	level_4_sub_viewport.queue_free()

	var level_5_image: Image = level_5_sub_viewport.get_texture().get_image()
	level_5_button.texture_normal = ImageTexture.create_from_image(level_5_image)
	level_5_sub_viewport.queue_free()

	var level_6_image: Image = level_6_sub_viewport.get_texture().get_image()
	level_6_button.texture_normal = ImageTexture.create_from_image(level_6_image)
	level_6_sub_viewport.queue_free()
