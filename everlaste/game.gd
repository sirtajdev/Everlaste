extends Node2D
## Attached to the root of every level. Spawns the current character, adds the camera and HUD,
## and handles restarting, switching character and finishing the level.

const CHARACTER_SCENES := [
	preload("res://player.tscn"),
	preload("res://antigravity.tscn"),
	preload("res://teleport.tscn"),
]
const CHARACTER_NAMES := ["Nick", "Antigravity", "Teleport"]
const CAMERA_ZOOM := Vector2(2, 2)

var restarting := false

var _player: CharacterBody2D
var _hud: Label
var _banner: Label


func _ready() -> void:
	GameState.sync_level_from_scene(scene_file_path)
	GameState.player_died.connect(_on_player_died)
	GameState.level_completed.connect(_on_level_completed)
	GameState.bounced.connect(_refresh_hud)

	var index: int = GameState.current_character_index % CHARACTER_SCENES.size()
	_player = CHARACTER_SCENES[index].instantiate() as CharacterBody2D
	_player.position = $SpawnPoint.position
	add_child(_player)

	var camera := Camera2D.new()
	camera.zoom = CAMERA_ZOOM
	camera.position = Vector2(0, -16)  # characters have their origin at their feet
	camera.position_smoothing_enabled = true
	_player.add_child(camera)

	_build_hud()
	_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if restarting or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_R:
			_reload()
		KEY_TAB:
			_next_character()
			_reload()


func _on_player_died() -> void:
	if restarting:
		return
	_next_character()
	_reload()


func _on_level_completed() -> void:
	if restarting:
		return
	restarting = true
	_player.set_physics_process(false)
	if GameState.is_last_level():
		_banner.text = "Everlaste complete!\n%d bounces" % GameState.total_bounces
		_banner.visible = true
		await get_tree().create_timer(3.0).timeout
	GameState.advance_level()
	get_tree().change_scene_to_file(GameState.level_path())


func _next_character() -> void:
	GameState.current_character_index = (GameState.current_character_index + 1) % CHARACTER_SCENES.size()


func _reload() -> void:
	restarting = true
	get_tree().reload_current_scene()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_hud = _make_label(18)
	_hud.position = Vector2(12, 8)
	layer.add_child(_hud)

	_banner = _make_label(40)
	_banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner.visible = false
	layer.add_child(_banner)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	return label


func _refresh_hud() -> void:
	var index: int = GameState.current_character_index % CHARACTER_SCENES.size()
	_hud.text = "Level %d/%d   Bounces: %d   %s\n[R] restart   [Tab] switch character" % [
		GameState.current_level + 1, GameState.LEVELS.size(),
		GameState.total_bounces, CHARACTER_NAMES[index],
	]
