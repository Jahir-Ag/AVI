extends Node

var _resume_at_msec: int = 0
var _request_id: int = 0


func request(duration: float) -> void:
	if duration <= 0.0:
		return
	var resume_at := Time.get_ticks_msec() + int(duration * 1000.0)
	if resume_at <= _resume_at_msec:
		return
	_resume_at_msec = resume_at
	_request_id += 1
	var request_id := _request_id
	Engine.time_scale = 0.0
	await get_tree().create_timer(duration, true, false, true).timeout
	if request_id == _request_id:
		_resume_at_msec = 0
		Engine.time_scale = 1.0


func is_active() -> bool:
	return Engine.time_scale == 0.0
