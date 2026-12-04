class_name MeleeComboData
extends Resource

@export var step_damage: Array[int] = [10, 10, 16]
@export var step_knockback: Array[float] = [150.0, 150.0, 320.0]

@export_group("Timing")
@export_range(0.0, 0.5, 0.01, "suffix:s") var startup_time: float = 0.05
@export_range(0.01, 0.5, 0.01, "suffix:s") var active_time: float = 0.08
@export_range(0.0, 1.0, 0.01, "suffix:s") var recovery_time: float = 0.12
@export_range(0.0, 1.0, 0.01, "suffix:s") var final_recovery_time: float = 0.28
@export_range(0.0, 1.0, 0.01, "suffix:s") var combo_window: float = 0.25

@export_group("Hitbox")
@export var hitbox_size: Vector2 = Vector2(120.0, 100.0)
@export_range(0.0, 300.0, 1.0, "suffix:px") var reach: float = 95.0
@export_range(0.0, 0.5, 0.01, "suffix:s") var hitstop: float = 0.05

@export_group("Pogo")
@export_range(0.0, 2000.0, 10.0, "suffix:px/s") var pogo_velocity: float = 750.0


func get_step_count() -> int:
	return step_damage.size()


func is_final_step(step: int) -> bool:
	return step >= get_step_count() - 1
