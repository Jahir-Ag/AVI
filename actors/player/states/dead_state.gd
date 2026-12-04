extends PlayerState


func enter(_previous: StringName) -> void:
	player.facing_locked = true
	player.input_buffer.clear()


func exit() -> void:
	player.facing_locked = false


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	if player.is_on_floor():
		player.velocity.x = move_toward(player.velocity.x, 0.0, player.tuning.ground_deceleration * delta)
