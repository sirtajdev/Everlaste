extends Node
## Autoload. Tracks which level and character are active and how many bounces this run has taken.

signal player_died
signal level_completed
signal bounced

const LEVELS := [
	"res://level_1.tscn",
	"res://level_2.tscn",
	"res://level_3.tscn",
	"res://level_4.tscn",
	"res://level_5.tscn",
	"res://level_6.tscn",
]

var current_character_index := 0
var current_level := 0
var total_bounces := 0


func level_path() -> String:
	return LEVELS[current_level]


func is_last_level() -> bool:
	return current_level >= LEVELS.size() - 1


## Lets a level opened directly from the editor (F6) still know which level it is.
func sync_level_from_scene(scene_path: String) -> void:
	var index := LEVELS.find(scene_path)
	if index >= 0:
		current_level = index


## Moves to the next level, wrapping back to level 1 and resetting the run after the last.
func advance_level() -> void:
	if is_last_level():
		current_level = 0
		total_bounces = 0
	else:
		current_level += 1


func register_bounce() -> void:
	total_bounces += 1
	bounced.emit()
