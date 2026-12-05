extends Node
## Autoload. Tracks which level is active and how many bounces this run has taken.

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
	"res://level_7.tscn",
	"res://level_8.tscn",
]

## One short line shown under the HUD for each level (same order as LEVELS).
const HINTS := [
	"Reach the glowing gate.",
	"Mind the gaps. Hold jump for a full jump, tap it for a short hop.",
	"Thin pillars and a wall: plan your jumps.",
	"Too wide to jump! Press E to flip gravity, then walk on the ceiling.",
	"Flip up, walk the ceiling platforms, flip down. Watch for slimes and spikes.",
	"A long run of gaps: flip, cross, flip back. Slimes and spikes everywhere.",
	"A tunnel with holes in the floor AND the ceiling. Flip to whichever side is solid.",
	"Everything you have learned. Good luck.",
]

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


func hint() -> String:
	return HINTS[current_level] if current_level < HINTS.size() else ""


func register_bounce() -> void:
	total_bounces += 1
	bounced.emit()
