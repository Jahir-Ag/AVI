class_name PlayerStateMachine
extends Node

signal state_changed(previous: StringName, current: StringName)

@export var initial_state: PlayerState

var current_state: PlayerState

var _states: Dictionary[StringName, PlayerState] = {}


func setup(player: Player) -> void:
	for child in get_children():
		var state := child as PlayerState
		if state == null:
			continue
		state.player = player
		state.state_machine = self
		_states[StringName(state.name)] = state
	current_state = initial_state
	current_state.enter(&"")


func physics_update(delta: float) -> void:
	current_state.physics_update(delta)


func transition_to(state_name: StringName) -> void:
	var next_state: PlayerState = _states.get(state_name)
	if next_state == null:
		push_error("Unknown player state: %s" % state_name)
		return
	var previous_state := current_state
	previous_state.exit()
	current_state = next_state
	current_state.enter(StringName(previous_state.name))
	state_changed.emit(StringName(previous_state.name), state_name)


func get_state_name() -> StringName:
	return StringName(current_state.name)
