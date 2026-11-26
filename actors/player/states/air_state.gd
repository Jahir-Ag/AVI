extends PlayerState


func physics_update(delta: float) -> void:
	if Input.is_action_just_released(&"jump") and player.velocity.y < 0.0:
		player.velocity.y *= player.tuning.jump_cut_multiplier
	if player.try_start_movement_action():
		return
	player.apply_gravity(delta)
	player.move_horizontal(delta)
	if player.is_on_floor() and player.velocity.y >= 0.0:
		state_machine.transition_to(player.get_grounded_state())
