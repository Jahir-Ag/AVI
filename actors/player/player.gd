class_name Player
extends CharacterBody2D

const COOLDOWN_DODGE := &"dodge"
const COOLDOWN_DASH := &"dash"

@export var tuning: PlayerTuning

var facing: int = 1
var facing_locked: bool = false
var is_crouching: bool = false
var air_jumps_used: int = 0
var air_dodges_used: int = 0
var air_dashes_used: int = 0

var _time_since_grounded: float = 0.0
var _invulnerable_time: float = 0.0
var _stand_shape_size: Vector2

@onready var state_machine: PlayerStateMachine = $StateMachine
@onready var input_buffer: InputBuffer = $InputBuffer
@onready var cooldowns: CooldownTracker = $CooldownTracker
@onready var aim: PlayerAim = $Aim
@onready var _body_shape: CollisionShape2D = $BodyShape


func _ready() -> void:
	if tuning == null:
		tuning = PlayerTuning.new()
	_body_shape.shape = _body_shape.shape.duplicate()
	_stand_shape_size = (_body_shape.shape as RectangleShape2D).size
	aim.setup(self)
	state_machine.setup(self)


func _physics_process(delta: float) -> void:
	input_buffer.buffer_time = tuning.input_buffer_time
	input_buffer.update(delta)
	cooldowns.update(delta)
	_invulnerable_time = maxf(_invulnerable_time - delta, 0.0)
	_update_grounded(delta)
	aim.update(delta)
	state_machine.physics_update(delta)
	_update_facing()
	move_and_slide()


func get_move_axis() -> float:
	return signf(Input.get_axis(&"move_left", &"move_right"))


func get_body_size() -> Vector2:
	return (_body_shape.shape as RectangleShape2D).size


func is_aim_locked() -> bool:
	return is_on_floor() and Input.is_action_pressed(&"aim_lock")


func is_invulnerable() -> bool:
	return _invulnerable_time > 0.0


func set_invulnerable(duration: float) -> void:
	_invulnerable_time = maxf(_invulnerable_time, duration)


func wants_crouch() -> bool:
	return is_on_floor() and Input.is_action_pressed(&"look_down") and not is_aim_locked()


func set_crouching(value: bool) -> void:
	is_crouching = value
	var shape := _body_shape.shape as RectangleShape2D
	var height := _stand_shape_size.y * (tuning.crouch_height_ratio if value else 1.0)
	shape.size = Vector2(_stand_shape_size.x, height)
	_body_shape.position.y = -height * 0.5


func move_horizontal(delta: float) -> void:
	var axis := 0.0 if is_aim_locked() else get_move_axis()
	var speed := tuning.run_speed
	if axis != 0.0 and aim.is_free_aim() and int(axis) != facing:
		speed *= tuning.backpedal_speed_multiplier
	var target := axis * speed
	var rate: float
	if not is_on_floor():
		rate = tuning.air_acceleration
	elif target != 0.0:
		rate = tuning.ground_acceleration
	else:
		rate = tuning.ground_deceleration
	velocity.x = move_toward(velocity.x, target, rate * delta)


func apply_gravity(delta: float) -> void:
	var gravity := tuning.get_rise_gravity() if velocity.y < 0.0 else tuning.get_fall_gravity()
	velocity.y = minf(velocity.y + gravity * delta, tuning.max_fall_speed)


func can_ground_jump() -> bool:
	return _time_since_grounded <= tuning.coyote_time


func can_air_jump() -> bool:
	return air_jumps_used < tuning.max_air_jumps


func can_dodge() -> bool:
	return cooldowns.is_ready(COOLDOWN_DODGE) and (is_on_floor() or air_dodges_used < tuning.dodge_air_limit)


func can_dash() -> bool:
	return cooldowns.is_ready(COOLDOWN_DASH) and (is_on_floor() or air_dashes_used < tuning.dash_air_limit)


func try_start_movement_action() -> bool:
	if input_buffer.is_buffered(&"dodge") and can_dodge():
		input_buffer.consume(&"dodge")
		state_machine.transition_to(PlayerState.DODGE)
		return true
	if input_buffer.is_buffered(&"dash") and can_dash():
		input_buffer.consume(&"dash")
		state_machine.transition_to(PlayerState.DASH)
		return true
	if input_buffer.is_buffered(&"jump") and (can_ground_jump() or can_air_jump()):
		input_buffer.consume(&"jump")
		if not can_ground_jump():
			air_jumps_used += 1
		_jump()
		return true
	return false


func get_grounded_state() -> StringName:
	if wants_crouch():
		return PlayerState.CROUCH
	if get_move_axis() != 0.0 and not is_aim_locked():
		return PlayerState.RUN
	return PlayerState.IDLE


func _jump() -> void:
	velocity.y = tuning.get_jump_velocity()
	_time_since_grounded = INF
	state_machine.transition_to(PlayerState.AIR)


func _update_grounded(delta: float) -> void:
	if is_on_floor():
		_time_since_grounded = 0.0
		air_jumps_used = 0
		air_dodges_used = 0
		air_dashes_used = 0
	else:
		_time_since_grounded += delta


func _update_facing() -> void:
	if facing_locked:
		return
	if aim.is_free_aim():
		if absf(aim.direction.x) > 0.1:
			facing = int(signf(aim.direction.x))
		return
	var axis := get_move_axis()
	if axis != 0.0:
		facing = int(axis)
