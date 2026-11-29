@tool
extends Control

enum MenuState { NONE, PLAY, LEVELS, OPTIONS, CREDITS, EXIT }

@export var state: MenuState:
	set(value):
		state = value
		if Engine.is_editor_hint() or _is_ready:
			_refresh()
	get():
		return state

@export var version_label: Label
@export var background_color: ColorRect

@export_group("Root menu")
@export var main_menu_container: VBoxContainer
@export var play_menu_button: Button
@export var options_menu_button: Button
@export var credits_menu_button: Button
@export var exit_menu_button: Button
@export var back_button: Button

@export_group("Submenu")
@export var options_menu: Options
@export var credits: Credits

var _is_ready: bool = false
var _levels: Levels


func _ready() -> void:
	_is_ready = true

	if not OS.has_feature("debug"):
		state = MenuState.NONE
		options_menu.state = Options.MenuState.NONE

	if not Engine.is_editor_hint():
		AudioManager.play_music("theme", -2.0)

		version_label.text = "v." + ProjectSettings.get_setting("application/config/version")

		credits.back_button_pressed.connect(func() -> void: state = MenuState.NONE)
		options_menu.state_changed.connect(_on_options_menu_state_changed)

		play_menu_button.pressed.connect(func() -> void: state = MenuState.PLAY)
		options_menu_button.pressed.connect(func() -> void: state = MenuState.OPTIONS)
		credits_menu_button.pressed.connect(func() -> void: state = MenuState.CREDITS)
		exit_menu_button.pressed.connect(func() -> void: state = MenuState.EXIT)
		back_button.pressed.connect(func() -> void: state = MenuState.NONE)

		_fade_in_background_async()
		_load_levels_scene_async()

	state = state


func _on_options_menu_state_changed() -> void:
	_refresh()


func _refresh() -> void:
	var is_root_menu: bool = (
		state == MenuState.NONE
		or state == MenuState.PLAY
		or state == MenuState.CREDITS
		or state == MenuState.LEVELS
	)
	if is_instance_valid(main_menu_container):
		main_menu_container.visible = is_root_menu
	if is_instance_valid(exit_menu_button):
		exit_menu_button.visible = is_root_menu and not OS.has_feature("web")
	if is_instance_valid(back_button):
		back_button.visible = not is_root_menu and options_menu.state == MenuState.NONE

	if is_instance_valid(options_menu):
		options_menu.visible = state == MenuState.OPTIONS

	if Engine.is_editor_hint():
		return

	if state == MenuState.PLAY:
		_start_game()
	elif state == MenuState.CREDITS:
		_show_credits()
	elif state == MenuState.LEVELS:
		_show_levels()
	elif state == MenuState.EXIT:
		_exit()


func _start_game() -> void:
	if Global.game.progression > 0:
		state = MenuState.LEVELS
	else:
		AudioManager.stop_music(1.0)
		AudioManager.play_ui("start_stinger")
		Global.game.set_state(Game.GameState.PLAYING)
		Global.scene.change(Const.SCENE_LEVEL_01)


func _show_credits() -> void:
	credits_menu_button.release_focus()
	credits.enter()


func _show_levels() -> void:
	_levels.show()


func _exit() -> void:
	get_tree().quit.call_deferred()


func _fade_in_background_async() -> void:
	AssetLoader.load_asset_request(Const.SCENE_LIGHT_LEVEL_01, func(_scene_name: String, scene: PackedScene) -> void:
		add_child(scene.instantiate())
		var tween: Tween = create_tween()
		tween.tween_property(
				background_color,
				"modulate",
				Color(Color.BLACK, 0.0),
				0.743
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(
			func() -> void:
				background_color.visible = false
		)
	)


func _load_levels_scene_async() -> void:
	AssetLoader.load_asset_request(Const.SCENE_LEVELS, func(_scene_name: String, scene: PackedScene) -> void:
		_levels = scene.instantiate()
		_levels.visible = false
		_levels.back_button_pressed.connect(func() -> void: state = MenuState.NONE)
		add_child(_levels)
	)
