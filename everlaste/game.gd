extends Node2D

const CHARACTER_SCENES = [
	preload("res://player.tscn"),
	preload("res://antigravity.tscn"),
	preload("res://teleport.tscn"),
]

var restarting := false


func _ready() -> void:
	GameState.player_died.connect(_on_player_died)

	var player := CHARACTER_SCENES[GameState.current_character_index].instantiate() as CharacterBody2D
	player.position = $SpawnPoint.position
	add_child(player)


func _on_player_died() -> void:
	if restarting:
		return

	restarting = true
	GameState.current_character_index = (GameState.current_character_index + 1) % CHARACTER_SCENES.size()
	get_tree().reload_current_scene()
