class_name Hitbox
extends Area2D

signal hit_landed(hurtbox: Hurtbox, damage: DamageInfo)

@export var team: CombatLayers.Team = CombatLayers.Team.ENEMY
@export var damage: int = 10
@export var knockback_force: float = 350.0
@export_range(0.0, 0.5, 0.01, "suffix:s") var hitstop: float = 0.05
@export var active: bool = true
@export var hit_once_per_activation: bool = true

var _hit_targets: Array[Hurtbox] = []


func _ready() -> void:
	CombatLayers.configure_hitbox(self, team)


func _physics_process(_delta: float) -> void:
	if not active:
		return
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or hurtbox in _hit_targets:
			continue
		var damage_info := DamageInfo.new(damage, knockback_force, global_position)
		if not hurtbox.receive_hit(damage_info):
			continue
		if hit_once_per_activation:
			_hit_targets.append(hurtbox)
		HitStop.request(hitstop)
		hit_landed.emit(hurtbox, damage_info)


func activate() -> void:
	_hit_targets.clear()
	active = true


func deactivate() -> void:
	active = false
