class_name DCGPWinFake
extends State

var count = 0


func enter(type : int = 0):
	# See comment block below for the real change from vanilla here, but also
	# I just wanna say why do this lol, you have the player exported var just
	# use that. Every other state has it set why doesn't this one.
	player = $"../.."
	count = 0
	player.hit_dir.visible = false
	player.velocity = Vector2.ZERO
	player.hitbox.set_deferred(&"disabled", true)

func exit():
	pass

func update():
	# Genuinely don't know what this process frame await was doing in the original game
	# This function is called every physics frame by the player in this state.
	# The horse animation is exactly 7 seconds long, so it's trying to wait 7 seconds, but
	# It assumes 60FPS. There's no need to wait for a process frame here (which could be more or less
	# Than 60 btw), especially cause this is already only called once every physics frame, which
	# is guaranteed exctly 60 fps anyway!
	# Yes this does mean that in vanilla, if you have visual FPS lower than 60, then this transition out
	# of the level will take longer. Higher than 60 it shouldn't really matter, but still that stinks.
	#await get_tree().process_frame
	# Without adding this in, horsegoal on the player is null. That makes me think that was why
	# they added the process frame await. But also.... just move the line that sets player horsegoal
	# in boss_appear_event up by... one line...
	# I guess I feel the need to keep this await here though, to keep the behavior that technically
	# in vanilla, if you were running 60 visual FPS, this transition would take 7 seconds and one
	# frame since entering this state.
	# Which member of the canny crew did this... show yourself...
	await get_tree().physics_frame
	count += 1
	if count > 60*7:
		player.level.progress.emit(PThru.LEVEL_TRANSITION.NORMAL)
	if count > 120:
		return
	player.global_position = lerp(player.global_position, player.horsegoal.global_position, 0.005)
	if player.sprite.scale > Vector2(0.0005, 0.0005):
		player.sprite.scale -= Vector2(0.0005, 0.0005)
