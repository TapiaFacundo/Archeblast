extends Node

var selected_character: CharacterData = null
var selected_archetype: CharacterArchetype = null

var enemies_killed: int = 0

func reset_kill_count() -> void:
	enemies_killed = 0

func add_kill() -> void:
	enemies_killed += 1
