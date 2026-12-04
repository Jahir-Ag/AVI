class_name DamageInfo
extends RefCounted

var amount: int
var knockback_force: float
var source_position: Vector2
var is_critical: bool = false


func _init(damage_amount: int, knockback: float, origin: Vector2) -> void:
	amount = damage_amount
	knockback_force = knockback
	source_position = origin
