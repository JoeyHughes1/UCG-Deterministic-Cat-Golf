class_name DCGSpawnSequenceObject
extends SpawnSequenceObject


func spawn(oncoming: Oncoming, ghost_warning: AudioStreamPlayer, coin_warning: AudioStreamPlayer, rng: RandomNumberGenerator) -> void:
	if delay > 0.0:
		await create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_interval(delay).finished # This is the change, making this physics process mode
	if not is_inside_tree():
		return
	if object:
		var instance = object.instantiate() as Node2D
		if instance:
			if instance is Ghost:
				if not Master.game_data.current_pthru.modifiers.mods["easy_mode"]:
					ghost_warning.play()
			else:
				coin_warning.play()
			oncoming.spawn(instance, rng.randi_range(0, oncoming.slot_count - 1) if slot < 0 else slot)
	for child in get_children():
		if child is SpawnSequenceObject:
			await child.spawn(oncoming,ghost_warning,coin_warning, rng)
