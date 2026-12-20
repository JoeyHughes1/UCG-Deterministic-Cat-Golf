class_name DeterministicLevelStarter
extends Node

## Whether or not this started is currently going through the process of resetting a level.
var _resetting_level := false
## Whether or not we were in a level last physics frame
var _was_in_level: bool = false

signal level_started_and_ready()

## For when the level we added deterministically was added
signal _our_level_was_added

func is_resetting_level() -> bool:
	return _resetting_level

## Called by node_watcher whenever a level node is added to the tree
func on_level_added_to_tree(level: Level) -> void:
	if PThru.current == null:
		# If there is no PThru, then this could be the demo, or something else.
		# Don't try and restart as an actual level
		return
	var was_added_by_us = is_resetting_level()
	if was_added_by_us:
		_our_level_was_added.emit()
	else:
		_restart_level_deterministically(level)
	

## Restarts the level in a way that preserves determinism.
## We run this whenever ANY level is added to the tree in ANY way that wasn't
## through this function.
## This takes a few frames. DeterministicTimeSetter does not count this time
## toward the playthrough total time. But yes, this does mean level transitions
## are a bit longer in real time.
func _restart_level_deterministically(old_level: Level) -> void:
	_resetting_level = true
	
	var level_int_id = _level_id_to_int_id(old_level.ID)
	# Pause rendering, so there isn't a flash when we change scenes and such
	RenderingServer.render_loop_enabled = false
	
	old_level.queue_free()
	# This is REQUIRED to be process frame and not physics frame.
	# If this is anything else, then it will not be deterministic, and sometimes
	# objects will move a few .001 units every now and then. This happens within
	# the engine (in move_and_collide). Probably due to some physics state
	# caching or ordering nonsense.
	await get_tree().process_frame
	
	# Return to the main menu
	var master = Master.current
	if master == null:
		push_error("DCG: Something went wrong. Could not get Master.")
		return
	master.switch_scene(Master.GameScenes.MAIN_MENU)
	(master.base_scene as Menu).music = Master.Music.IGNORE # Do this so that music does not stop
	
	# Waiting on the menu for a few frames ensures the level's state is fully
	# cleared
	await get_tree().process_frame
	await get_tree().process_frame # This, like above, has to be process frame
	master.switch_scene(Master.GameScenes.PTHRU_MANAGER, level_int_id)
	
	# Start rendering again, since we're back in the level now
	RenderingServer.render_loop_enabled = true
	
	await _our_level_was_added # Wait for the deferred call to add child in Master.switch_scene
	level_started_and_ready.emit()
	_resetting_level = false


## Converts the current level's string ID into the int id that PThru expects
func _level_id_to_int_id(level_id: String) -> int:
	# See PThru._ready for how these IDs work and are mapped back to levels
	
	var split_ID := level_id.split("-")
	
	# World P is world ID 6
	var world_int := split_ID[0].to_int() if split_ID[0] != "P" else 6
	
	# Minus 1 cause string ID numbering starts at level 1, and we want the index
	# which starts at 0
	var level_int := split_ID[1].to_int() - 1
	return world_int * 1000 + level_int
