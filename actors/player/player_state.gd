class_name PlayerState
extends Node

const IDLE := &"Idle"
const RUN := &"Run"
const CROUCH := &"Crouch"
const AIR := &"Air"
const DODGE := &"Dodge"
const DASH := &"Dash"
const HURT := &"Hurt"
const DEAD := &"Dead"

var player: Player
var state_machine: PlayerStateMachine


func enter(_previous: StringName) -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
