class_name CooldownTracker
extends Node

var _remaining: Dictionary[StringName, float] = {}
var _durations: Dictionary[StringName, float] = {}


func update(delta: float) -> void:
	for id in _remaining.keys():
		_remaining[id] = maxf(_remaining[id] - delta, 0.0)


func start(id: StringName, duration: float) -> void:
	if duration <= 0.0:
		return
	if get_remaining(id) > duration:
		return
	_remaining[id] = duration
	_durations[id] = duration


func is_ready(id: StringName) -> bool:
	return get_remaining(id) <= 0.0


func get_remaining(id: StringName) -> float:
	return _remaining.get(id, 0.0)


func get_progress(id: StringName) -> float:
	var duration: float = _durations.get(id, 0.0)
	if duration <= 0.0:
		return 1.0
	return 1.0 - get_remaining(id) / duration
