class_name DCGNodeWatcher

# No-class-name script
const MovingThingPath := "res://assetsNEW/scenes/objects/gimmicks/moving_thing.gd"

static func on_node_added(node: Node) -> void:
	# Informing
	if node is Level:
		DeterministicCatGolf.current.deterministic_level_starter.on_level_added_to_tree(node)
	
	# Editing/cancelling out
	if node is AnimationPlayer:
		# This forces all animation players to use physics process timing, which is
		# needed for determinism. (e.g. jump pad movement uses an AnimationPlayer)
		var anim_player := node as AnimationPlayer
		var affects_gameplay := str(anim_player.get_path()).to_lower().contains("pthru")
		if affects_gameplay and anim_player.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE:
			anim_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
			#print("Adjusted animation player at: ", node.get_path())
	elif node is PThru:
		_make_run_right_after(node, DeterministicTimeSetter.new(false, null))
	elif node is Level:
		_make_run_right_after(node, DeterministicTimeSetter.new(true, node))
	
	# Replacements (class_name available)
	if node is SpawnSequenceObject:
		_replace_spawn_sequence_object(node)
	elif node is ChuckleHillsZone:
		_replace_coaster_bg(node)
	elif node is State and node.name == "PWinFake":
		_replace_fake_win_state(node)
	
	# Replacements (no class_name)
	var script_or_null = node.get_script()
	if script_or_null != null:
		var script: Script = script_or_null as Script
		var path := script.resource_path
		if path == MovingThingPath:
			_replace_moving_thing(node)
	

## Makes the second node run right after the first node in the process and
## physics process execution order. Second node should not be in the tree yet.
## "_ready" should not have been called on the first node yet
static func _make_run_right_after(node: Node, after_node: Node) -> void:
	await node.ready
	node.add_child(after_node)
	node.move_child(after_node, 0)

static func _replace_moving_thing(node: Node) -> void:
	var old_autoscroll = node.autoscroll
	node.set_script(DCGMovingThing)
	node.autoscroll = old_autoscroll

static func _replace_fake_win_state(node: Node) -> void:
	await node.ready
	var old_player = node.player
	node.set_script(DCGPWinFake)
	node.player = old_player

static func _replace_spawn_sequence_object(node: Node) -> void:
	# There are @onready variables so we need to wait for that
	await node.ready
	var old_slot = node.slot
	var old_delay = node.delay
	var old_object = node.object
	var old_coin_warning = node.coin_warning
	var old_ghost_warning = node.ghost_warning
	node.set_script(DCGSpawnSequenceObject)
	node.slot = old_slot
	node.delay = old_delay
	node.object = old_object
	node.coin_warning = old_coin_warning
	node.ghost_warning = old_ghost_warning

static func _replace_coaster_bg(node: Node) -> void:
	await node.ready
	var old_leaving_chuckle_park = node.leaving_chuckle_park
	var old_travel_speed = node.travel_speed
	var old_frontier_show_threshold = node.frontier_show_threshold
	var old_exit_threshold = node.exit_threshold
	var old_end_threshold = node.end_threshold
	var old__path_follow = node._path_follow
	var old__camera_parent = node._camera_parent
	var old__exit_path = node._exit_path
	var old__frontier_decor = node._frontier_decor
	node.set_script(DCGChuckleHillsZone)
	node.leaving_chuckle_park = old_leaving_chuckle_park
	node.travel_speed = old_travel_speed
	node.frontier_show_threshold = old_frontier_show_threshold
	node.exit_threshold = old_exit_threshold
	node.end_threshold = old_end_threshold
	node._path_follow = old__path_follow
	node._camera_parent = old__camera_parent
	node._exit_path = old__exit_path
	node._frontier_decor = old__frontier_decor
	DeterministicCatGolf.current.get_tree().physics_frame.connect(node.on_physics_process.bind(1/60.0))
