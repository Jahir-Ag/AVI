class_name MeleeComboBehavior
extends AttackBehavior

enum Phase { IDLE, STARTUP, ACTIVE, RECOVERY }

const SLASH_COLOR := Color(0.21, 0.84, 1.0, 0.55)

var phase: Phase = Phase.IDLE
var combo_step: int = 0
var direction: Vector2 = Vector2.RIGHT

var _combo: MeleeComboData
var _phase_time_left: float = 0.0
var _combo_window_left: float = 0.0

@onready var hitbox: Hitbox = $Hitbox
@onready var _shape: CollisionShape2D = $Hitbox/CollisionShape2D


func _on_setup() -> void:
	_combo = data.config as MeleeComboData
	_shape.shape = _shape.shape.duplicate()
	hitbox.deactivate()
	hitbox.hit_landed.connect(_on_hit_landed)


func start() -> void:
	var continues_combo := phase == Phase.RECOVERY or _combo_window_left > 0.0
	combo_step = (combo_step + 1) % _combo.get_step_count() if continues_combo else 0
	direction = player.aim.get_melee_direction()
	hitbox.damage = _combo.step_damage[combo_step]
	hitbox.knockback_force = _combo.step_knockback[combo_step]
	hitbox.hitstop = _combo.hitstop
	_enter_phase(Phase.STARTUP, _combo.startup_time)
	_place_hitbox()
	if _combo.startup_time <= 0.0:
		_advance_phase()


func update(delta: float) -> void:
	if phase == Phase.IDLE:
		_combo_window_left = maxf(_combo_window_left - delta, 0.0)
	else:
		_phase_time_left -= delta
		if _phase_time_left <= 0.0:
			_advance_phase()
		_place_hitbox()
	queue_redraw()


func is_active() -> bool:
	return phase != Phase.IDLE


func is_cancellable() -> bool:
	return phase != Phase.ACTIVE


func can_retrigger() -> bool:
	return phase == Phase.RECOVERY and not _combo.is_final_step(combo_step)


func cancel() -> void:
	hitbox.deactivate()
	phase = Phase.IDLE
	combo_step = 0
	_combo_window_left = 0.0


func _draw() -> void:
	if phase != Phase.ACTIVE:
		return
	var size := (_shape.shape as RectangleShape2D).size
	draw_rect(Rect2(hitbox.position - size * 0.5, size), SLASH_COLOR)


func _advance_phase() -> void:
	match phase:
		Phase.STARTUP:
			_enter_phase(Phase.ACTIVE, _combo.active_time)
			hitbox.activate()
			committed.emit()
		Phase.ACTIVE:
			hitbox.deactivate()
			var final := _combo.is_final_step(combo_step)
			_enter_phase(Phase.RECOVERY, _combo.final_recovery_time if final else _combo.recovery_time)
		Phase.RECOVERY:
			phase = Phase.IDLE
			if _combo.is_final_step(combo_step):
				combo_step = 0
				_combo_window_left = 0.0
			else:
				_combo_window_left = _combo.combo_window


func _enter_phase(new_phase: Phase, duration: float) -> void:
	phase = new_phase
	_phase_time_left = duration


func _place_hitbox() -> void:
	var shape := _shape.shape as RectangleShape2D
	var vertical := direction.y != 0.0
	shape.size = Vector2(_combo.hitbox_size.y, _combo.hitbox_size.x) if vertical else _combo.hitbox_size
	hitbox.position = player.get_body_center() + direction * _combo.reach


func _on_hit_landed(_hurtbox: Hurtbox, _damage: DamageInfo) -> void:
	if direction == Vector2.DOWN and not player.is_on_floor():
		player.pogo(_combo.pogo_velocity)
