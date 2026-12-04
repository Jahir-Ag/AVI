extends PlayerState

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = player.tuning.hurt_stun_time
	player.facing_locked = true


func exit() -> void:
	player.facing_locked = false


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	_time_left -= delta
	if _time_left > 0.0:
		return
	state_machine.transition_to(player.get_grounded_state() if player.is_on_floor() else AIR)
