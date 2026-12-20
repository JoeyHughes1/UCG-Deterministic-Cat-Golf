class_name DeterministicCatGolf
extends Node

## Singleton static reference to the DeterministicCatGolf node in the scene tree
static var current: DeterministicCatGolf = null

# Services
var deterministic_level_starter: DeterministicLevelStarter

## Signal for when a level is started and ready to go. This should be the way
## that any other mods or whatever find out when a level is ready to go, since
## this will restart levels after they start in order to get a deterministic start
var level_started_and_ready: Signal:
	get:
		return deterministic_level_starter.level_started_and_ready

func _enter_tree() -> void:
	# Set up singleton reference
	current = self
	
	# Set up the deterministic level starter
	deterministic_level_starter = DeterministicLevelStarter.new()
	add_child(deterministic_level_starter)
	
	# Set up the node watcher
	get_tree().node_added.connect(DCGNodeWatcher.on_node_added)
	
	# Set up game settings (Should be default, but make sure)
	Engine.physics_ticks_per_second = 60
	print("[Deterministic Cat Golf] Successfully initialized.")


func _exit_tree() -> void:
	if current == self:
		current = null
