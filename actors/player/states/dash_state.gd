extends PlayerState

var _time_left: float = 0.0
var _direction: float = 1.0


func enter(_previous: StringName) -> void:
	var tuning := player.tuning
	var axis := player.get_move_axis()
	_direction = axis if axis != 0.0 else float(player.facing)
	_time_left = tuning.dash_duration
	player.set_invulnerable(tuning.dash_invulnerable_time)
	player.velocity = Vector2(_direction * tuning.dash_distance / tuning.dash_duration, 0.0)
	player.facing_locked = true
	if not player.is_on_floor():
		player.air_dashes_used += 1


func exit() -> void:
	player.facing_locked = false
	player.velocity.x = _direction * player.tuning.run_speed
	player.cooldowns.start(Player.COOLDOWN_DASH, player.tuning.dash_cooldown)
	player.cooldowns.start(Player.COOLDOWN_DODGE, player.tuning.dodge_dash_lockout)


func physics_update(delta: float) -> void:
	player.velocity.y = 0.0
	_time_left -= delta
	if _time_left <= 0.0:
		state_machine.transition_to(player.get_grounded_state() if player.is_on_floor() else AIR)
