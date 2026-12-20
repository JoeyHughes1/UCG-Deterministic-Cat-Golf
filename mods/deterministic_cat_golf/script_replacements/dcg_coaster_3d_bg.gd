class_name DCGChuckleHillsZone
extends ChuckleHillsZone


func _process(delta: float) -> void:
	pass

# For some reason doing _physics_process doesn't work, so we make this and the node_watcher connects it up.
func on_physics_process(delta: float) -> void: # This being physics process is the change
	_path_follow.progress += travel_speed * delta
	
	_frontier_decor.visible = _path_follow.progress >= frontier_show_threshold
	
	if leaving_chuckle_park:
		if _path_follow.progress >= exit_threshold:
			leaving_chuckle_park = false
			chuckle_park_left.emit()
	
	if not end_of_the_line and _path_follow.progress >= end_threshold:
		end_of_the_line = true
		frontier_reached.emit()
