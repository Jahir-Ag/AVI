class_name ProjectileAttackData
extends Resource

@export_group("Timing")
@export_range(0.0, 1.0, 0.01, "suffix:s") var startup_time: float = 0.05
@export_range(0.0, 1.0, 0.01, "suffix:s") var recovery_time: float = 0.15

@export_group("Projectile")
@export var damage: int = 14
@export_range(0.0, 1000.0, 10.0) var knockback: float = 120.0
@export_range(50.0, 5000.0, 10.0, "suffix:px/s") var speed: float = 2400.0
@export_range(50.0, 4000.0, 10.0, "suffix:px") var max_range: float = 2200.0
@export_range(2.0, 80.0, 1.0, "suffix:px") var radius: float = 12.0
@export_range(0.0, 200.0, 1.0, "suffix:px") var spawn_offset: float = 40.0
@export_range(0.0, 0.5, 0.01, "suffix:s") var hitstop: float = 0.03
@export var color: Color = Color("36d6ff")

@export_group("Barrier")
@export_range(0.0, 10.0, 0.1, "suffix:s") var barrier_duration: float = 0.0
@export var barrier_damage: int = 4
@export_range(0.05, 2.0, 0.05, "suffix:s") var barrier_tick_interval: float = 0.25
@export var barrier_size: Vector2 = Vector2(120.0, 80.0)
@export_range(0.0, 2000.0, 10.0, "suffix:px") var barrier_drop_distance: float = 400.0


func has_barrier() -> bool:
	return barrier_duration > 0.0
