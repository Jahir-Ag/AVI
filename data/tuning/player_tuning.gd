class_name PlayerTuning
extends Resource

@export_group("Run")
@export_range(0.0, 2000.0, 1.0, "suffix:px/s") var run_speed: float = 520.0
@export_range(0.0, 20000.0, 10.0, "suffix:px/s²") var ground_acceleration: float = 6000.0
@export_range(0.0, 20000.0, 10.0, "suffix:px/s²") var ground_deceleration: float = 8000.0
@export_range(0.0, 20000.0, 10.0, "suffix:px/s²") var air_acceleration: float = 4000.0
@export_range(0.0, 1.0, 0.01) var backpedal_speed_multiplier: float = 0.85

@export_group("Jump")
@export_range(10.0, 1000.0, 1.0, "suffix:px") var jump_height: float = 260.0
@export_range(0.1, 2.0, 0.01, "suffix:s") var time_to_apex: float = 0.38
@export_range(1.0, 5.0, 0.05) var fall_gravity_multiplier: float = 1.6
@export_range(0.0, 1.0, 0.05) var jump_cut_multiplier: float = 0.45
@export_range(100.0, 4000.0, 10.0, "suffix:px/s") var max_fall_speed: float = 1400.0
@export_range(0.0, 0.5, 0.01, "suffix:s") var coyote_time: float = 0.1
@export_range(0, 3) var max_air_jumps: int = 0

@export_group("Crouch")
@export_range(0.2, 1.0, 0.05) var crouch_height_ratio: float = 0.6

@export_group("Dodge")
@export_range(0.0, 1000.0, 1.0, "suffix:px") var dodge_distance: float = 180.0
@export_range(0.05, 1.0, 0.01, "suffix:s") var dodge_duration: float = 0.22
@export_range(0.0, 1.0, 0.01, "suffix:s") var dodge_invulnerable_time: float = 0.22
@export_range(0.0, 3.0, 0.05, "suffix:s") var dodge_cooldown: float = 0.6
@export_range(0, 3) var dodge_air_limit: int = 1

@export_group("Dash")
@export_range(0.0, 1500.0, 1.0, "suffix:px") var dash_distance: float = 420.0
@export_range(0.05, 1.0, 0.01, "suffix:s") var dash_duration: float = 0.18
@export_range(0.0, 1.0, 0.01, "suffix:s") var dash_invulnerable_time: float = 0.08
@export_range(0.0, 3.0, 0.05, "suffix:s") var dash_cooldown: float = 0.5
@export_range(0, 3) var dash_air_limit: int = 1

@export_group("Health")
@export_range(1, 1000) var max_health: int = 100
@export_range(0.0, 1.0, 0.01, "suffix:s") var hurt_stun_time: float = 0.25
@export_range(0.0, 3.0, 0.05, "suffix:s") var hurt_invulnerable_time: float = 1.0
@export var hurt_knockback: Vector2 = Vector2(380.0, -320.0)
@export_range(0.0, 3.0, 0.05, "suffix:s") var respawn_invulnerable_time: float = 1.0
@export_range(0.0, 40.0, 0.5, "suffix:px") var hurt_shake_strength: float = 14.0
@export_range(0.0, 1.0, 0.01, "suffix:s") var hurt_shake_duration: float = 0.25

@export_group("Input")
@export_range(0.0, 0.5, 0.01, "suffix:s") var input_buffer_time: float = 0.1
@export_range(0.0, 0.5, 0.01, "suffix:s") var dodge_dash_lockout: float = 0.12
@export_range(0.0, 1.0, 0.01, "suffix:s") var stick_aim_grace: float = 0.25


func get_jump_velocity() -> float:
	return -2.0 * jump_height / time_to_apex


func get_rise_gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


func get_fall_gravity() -> float:
	return get_rise_gravity() * fall_gravity_multiplier
