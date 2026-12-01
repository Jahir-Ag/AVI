extends PlayerState


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to(AIR)
		return
	if player.try_start_movement_action():
		return
	player.move_horizontal(delta)
	var next_state := player.get_grounded_state()
	if next_state != IDLE:
		state_machine.transition_to(next_state)
