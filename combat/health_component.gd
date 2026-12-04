class_name HealthComponent
extends Node

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 100

var current_health: int


func _ready() -> void:
	current_health = max_health


func is_dead() -> bool:
	return current_health <= 0


func take_damage(amount: int) -> void:
	if is_dead() or amount <= 0:
		return
	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if is_dead():
		died.emit()


func heal(amount: int) -> void:
	if is_dead() or amount <= 0:
		return
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


func reset(new_max_health: int = max_health) -> void:
	max_health = new_max_health
	current_health = max_health
	health_changed.emit(current_health, max_health)


func get_ratio() -> float:
	return float(current_health) / float(max_health) if max_health > 0 else 0.0
