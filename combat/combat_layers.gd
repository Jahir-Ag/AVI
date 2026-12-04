class_name CombatLayers
extends RefCounted

enum Team { PLAYER, ENEMY }

const WORLD := 1
const PLAYER_BODY := 1 << 1
const PLAYER_HURTBOX := 1 << 2
const PLAYER_HITBOX := 1 << 3
const ENEMY_HURTBOX := 1 << 4
const ENEMY_HITBOX := 1 << 5


static func configure_hitbox(area: Area2D, team: Team) -> void:
	area.monitoring = true
	area.monitorable = false
	area.collision_layer = PLAYER_HITBOX if team == Team.PLAYER else ENEMY_HITBOX
	area.collision_mask = ENEMY_HURTBOX if team == Team.PLAYER else PLAYER_HURTBOX


static func configure_hurtbox(area: Area2D, team: Team) -> void:
	area.monitoring = false
	area.monitorable = true
	area.collision_layer = PLAYER_HURTBOX if team == Team.PLAYER else ENEMY_HURTBOX
	area.collision_mask = 0
