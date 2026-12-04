class_name AttackController
extends Node2D

signal attack_started(step: int, direction: Vector2)
signal attack_hit(hurtbox: Hurtbox)

enum Phase { IDLE, STARTUP, ACTIVE, RECOVERY }

@export var melee: MeleeComboData

var phase: Phase = Phase.IDLE
var combo_step: int = 0
var direction: Vector2 = Vector2.RIGHT

var _phase_time_left: float = 0.0
var _combo_window_left: float = 0.0
var _player: Player

@onready var melee_hitbox: Hitbox = $MeleeHitbox
@onready var _melee_shape: CollisionShape2D = $MeleeHitbox/CollisionShape2D


func setup(player: Player) -> void:
	_player = player
	if melee == null:
		melee = MeleeComboData.new()
	_melee_shape.shape = _melee_shape.shape.duplicate()
	melee_hitbox.deactivate()
	melee_hitbox.hit_landed.connect(_on_melee_hit_landed)


func update(delta: float) -> void:
	if phase == Phase.IDLE:
		_combo_window_left = maxf(_combo_window_left - delta, 0.0)
	else:
		_phase_time_left -= delta
		if _phase_time_left <= 0.0:
			_advance_phase()
	if phase != Phase.IDLE:
		_place_hitbox()
	if _player.input_buffer.is_buffered(&"attack_short") and _can_start_melee():
		_player.input_buffer.consume(&"attack_short")
		_start_melee()


func is_attacking() -> bool:
	return phase != Phase.IDLE


func is_cancellable() -> bool:
	return phase != Phase.ACTIVE


func cancel() -> void:
	melee_hitbox.deactivate()
	phase = Phase.IDLE
	combo_step = 0
	_combo_window_left = 0.0


func get_hitbox_rect() -> Rect2:
	var size := (_melee_shape.shape as RectangleShape2D).size
	return Rect2(melee_hitbox.position - size * 0.5, size)


func _can_start_melee() -> bool:
	if not _player.can_attack():
		return false
	if phase == Phase.IDLE:
		return true
	return phase == Phase.RECOVERY and not melee.is_final_step(combo_step)


func _start_melee() -> void:
	var continues_combo := phase == Phase.RECOVERY or _combo_window_left > 0.0
	combo_step = (combo_step + 1) % melee.get_step_count() if continues_combo else 0
	direction = _player.aim.get_melee_direction()
	melee_hitbox.damage = melee.step_damage[combo_step]
	melee_hitbox.knockback_force = melee.step_knockback[combo_step]
	melee_hitbox.hitstop = melee.hitstop
	_enter_phase(Phase.STARTUP, melee.startup_time)
	_place_hitbox()
	attack_started.emit(combo_step, direction)
	if melee.startup_time <= 0.0:
		_advance_phase()


func _advance_phase() -> void:
	match phase:
		Phase.STARTUP:
			_enter_phase(Phase.ACTIVE, melee.active_time)
			melee_hitbox.activate()
		Phase.ACTIVE:
			melee_hitbox.deactivate()
			var recovery := melee.final_recovery_time if melee.is_final_step(combo_step) else melee.recovery_time
			_enter_phase(Phase.RECOVERY, recovery)
		Phase.RECOVERY:
			phase = Phase.IDLE
			_combo_window_left = 0.0 if melee.is_final_step(combo_step) else melee.combo_window
			if melee.is_final_step(combo_step):
				combo_step = 0


func _enter_phase(new_phase: Phase, duration: float) -> void:
	phase = new_phase
	_phase_time_left = duration


func _place_hitbox() -> void:
	var shape := _melee_shape.shape as RectangleShape2D
	var vertical := direction.y != 0.0
	shape.size = Vector2(melee.hitbox_size.y, melee.hitbox_size.x) if vertical else melee.hitbox_size
	melee_hitbox.position = _player.get_body_center() + direction * melee.reach


func _on_melee_hit_landed(hurtbox: Hurtbox, _damage: DamageInfo) -> void:
	attack_hit.emit(hurtbox)
	if direction == Vector2.DOWN and not _player.is_on_floor():
		_player.pogo(melee.pogo_velocity)
