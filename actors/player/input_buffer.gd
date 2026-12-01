class_name InputBuffer
extends Node

const BUFFERED_ACTIONS: Array[StringName] = [
	&"jump", &"dodge", &"dash", &"attack_short", &"attack_medium", &"attack_long",
]

var buffer_time: float = 0.1

var _pressed_at: Dictionary[StringName, float] = {}
var _clock: float = 0.0


func update(delta: float) -> void:
	_clock += delta
	for action in BUFFERED_ACTIONS:
		if Input.is_action_just_pressed(action):
			_pressed_at[action] = _clock


func is_buffered(action: StringName) -> bool:
	return _pressed_at.has(action) and _clock - _pressed_at[action] <= buffer_time


func consume(action: StringName) -> bool:
	if not is_buffered(action):
		return false
	_pressed_at.erase(action)
	return true


func clear() -> void:
	_pressed_at.clear()
