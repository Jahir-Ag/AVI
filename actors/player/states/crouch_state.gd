extends PlayerState


func enter(_previous: StringName) -> void:
	player.set_crouching(true)


func exit() -> void:
	player.set_crouching(false)


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to(AIR)
		return
	if player.try_start_movement_action():
		return
	player.velocity.x = move_toward(player.velocity.x, 0.0, player.tuning.ground_deceleration * delta)
	var next_state := player.get_grounded_state()
	if next_state != CROUCH:
		state_machine.transition_to(next_state)
