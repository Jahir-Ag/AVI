class_name AttackBehavior
extends Node2D

signal committed

var data: AttackData
var player: Player


func setup(owner_player: Player, attack_data: AttackData) -> void:
	player = owner_player
	data = attack_data
	_on_setup()


func start() -> void:
	pass


func update(_delta: float) -> void:
	pass


func is_active() -> bool:
	return false


func is_cancellable() -> bool:
	return true


func can_retrigger() -> bool:
	return false


func cancel() -> void:
	pass


func _on_setup() -> void:
	pass
