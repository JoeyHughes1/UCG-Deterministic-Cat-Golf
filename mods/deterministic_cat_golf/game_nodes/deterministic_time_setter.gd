class_name DeterministicTimeSetter
extends Node


# This either sets the level timer or the playthrough total time
var _set_level_time := false
var _level: Level = null
var _current_time: float = 0.0


func _init(set_level_time: bool, level: Level) -> void:
	_set_level_time = set_level_time
	if _set_level_time:
		_level = level
		_current_time = 0.0
	else:
		if Master.game_data.current_pthru == null:
			# This happens when the demo plays.
			queue_free()
		else:
			_current_time = Master.game_data.current_pthru.total_time

func _physics_process(delta: float) -> void:
	var is_resetting := DeterministicCatGolf.current.deterministic_level_starter.is_resetting_level()
	var skip_increment_time := (_set_level_time and not _level.level_active) or is_resetting
	if not skip_increment_time:
		_current_time += delta
		_set_target()

func _process(delta: float) -> void:
	_set_target()

func _set_target() -> void:
	if _set_level_time:
		_level.time_elapsed = _current_time
		if _level.level_active:
			# Copy of level.gd's _process code
			_level.HUD.time.text = Utils.format_seconds(_current_time)
			_level.HUD.timeMil.text = Utils.format_seconds_mil(_current_time)
			if _current_time > _level.on_time + 25:
				_level.HUD.time.modulate = Color(1, 0, 0, 1)
			elif _current_time >= _level.on_time:
				_level.HUD.time.modulate = Color(1, 1, 0, 1)
			else:
				_level.HUD.time.modulate = Color(0, 1, 0, 1)
			_level.HUD.timeMil.modulate = _level.HUD.time.modulate
	else:
		Master.game_data.current_pthru.total_time = _current_time
		if PThru.current != null and PThru.current.pthru_HUD != null:
			PThru.current.pthru_HUD.ttime_text.text = Utils.format_seconds_speedrun(_current_time)
