class_name ShakeCamera
extends Camera2D

var _strength: float = 0.0
var _time_left: float = 0.0
var _duration: float = 0.0


func _ready() -> void:
	Events.screen_shake_requested.connect(shake)


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		offset = Vector2.ZERO
		return
	_time_left = maxf(_time_left - delta, 0.0)
	var falloff := _time_left / _duration
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _strength * falloff


func shake(strength: float, duration: float) -> void:
	if duration <= 0.0 or strength < _strength * (_time_left / maxf(_duration, 0.001)):
		return
	_strength = strength
	_duration = duration
	_time_left = duration
