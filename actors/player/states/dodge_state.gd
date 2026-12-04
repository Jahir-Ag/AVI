extends PlayerState

var _time_left: float = 0.0
var _direction: float = 0.0


func enter(_previous: StringName) -> void:
	var tuning := player.tuning
	_direction = player.get_move_axis()
	_time_left = tuning.dodge_duration
	player.set_invulnerable(tuning.dodge_invulnerable_time)
	player.velocity = Vector2(_direction * tuning.dodge_distance / tuning.dodge_duration, 0.0)
	player.facing_locked = true
	player.begin_dodge_window()
	if not player.is_on_floor():
		player.air_dodges_used += 1


func exit() -> void:
	player.facing_locked = false
	player.velocity.x = 0.0
	player.cooldowns.start(Player.COOLDOWN_DODGE, player.tuning.dodge_cooldown)
	player.cooldowns.start(Player.COOLDOWN_DASH, player.tuning.dodge_dash_lockout)


func physics_update(delta: float) -> void:
	player.velocity.y = 0.0
	_time_left -= delta
	if _time_left <= 0.0:
		state_machine.transition_to(player.get_grounded_state() if player.is_on_floor() else AIR)
