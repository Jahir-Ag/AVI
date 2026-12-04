class_name Hurtbox
extends Area2D

signal hit_taken(damage: DamageInfo)
signal hit_evaded(damage: DamageInfo)

@export var team: CombatLayers.Team = CombatLayers.Team.ENEMY
@export var health: HealthComponent

var invulnerable: bool = false


func _ready() -> void:
	CombatLayers.configure_hurtbox(self, team)


func receive_hit(damage: DamageInfo) -> bool:
	if health != null and health.is_dead():
		return false
	if invulnerable:
		hit_evaded.emit(damage)
		return false
	if health != null:
		health.take_damage(damage.amount)
	hit_taken.emit(damage)
	return true
