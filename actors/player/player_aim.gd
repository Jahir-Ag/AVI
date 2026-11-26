class_name PlayerAim
extends Marker2D

signal source_changed(source: Source)

enum Source { DIGITAL, MOUSE, STICK }

const MOUSE_MOTION_THRESHOLD := 4.0
const STICK_AXES: Array[JoyAxis] = [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]
const DIGITAL_ONLY_ACTIONS: Array[StringName] = [&"aim_lock", &"attack_short", &"attack_medium"]

var source: Source = Source.DIGITAL
var direction: Vector2 = Vector2.RIGHT

var _player: Player
var _last_stick_direction: Vector2 = Vector2.ZERO
var _stick_idle_time: float = INF


func setup(player: Player) -> void:
	_player = player
	_apply_cursor_mode()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if (event as InputEventMouseMotion).relative.length() >= MOUSE_MOTION_THRESHOLD:
			_set_source(Source.MOUSE)
	elif event is InputEventMouseButton:
		_set_source(Source.MOUSE)
	elif event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if motion.axis in STICK_AXES and absf(motion.axis_value) > InputDefaults.JOY_DEADZONE:
			_set_source(Source.STICK)
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		for action in DIGITAL_ONLY_ACTIONS:
			if event.is_action(action):
				_set_source(Source.DIGITAL)
				return


func update(delta: float) -> void:
	match source:
		Source.MOUSE:
			direction = _get_mouse_direction()
		Source.STICK:
			direction = _get_stick_direction(delta)
		Source.DIGITAL:
			direction = _get_digital_direction()


func is_free_aim() -> bool:
	return source == Source.MOUSE or (source == Source.STICK and _stick_idle_time <= _player.tuning.stick_aim_grace)


func get_melee_direction() -> Vector2:
	if Input.is_action_pressed(&"look_up"):
		return Vector2.UP
	if Input.is_action_pressed(&"look_down") and not _player.is_on_floor():
		return Vector2.DOWN
	return Vector2(_player.facing, 0.0)


func _get_mouse_direction() -> Vector2:
	var offset := get_global_mouse_position() - global_position
	return offset.normalized() if offset.length() > 1.0 else direction


func _get_stick_direction(delta: float) -> Vector2:
	var stick := Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if stick != Vector2.ZERO:
		_last_stick_direction = stick.normalized()
		_stick_idle_time = 0.0
		return _last_stick_direction
	_stick_idle_time += delta
	if _stick_idle_time <= _player.tuning.stick_aim_grace:
		return _last_stick_direction
	return _get_digital_direction()


func _get_digital_direction() -> Vector2:
	var horizontal := _player.get_move_axis()
	if Input.is_action_pressed(&"look_up"):
		return Vector2(horizontal, -1.0).normalized()
	if Input.is_action_pressed(&"look_down"):
		if not _player.is_on_floor():
			return Vector2(horizontal, 1.0).normalized()
		if _player.is_aim_locked():
			var forward := horizontal if horizontal != 0.0 else float(_player.facing)
			return Vector2(forward, 1.0).normalized()
	return Vector2(_player.facing, 0.0)


func _set_source(new_source: Source) -> void:
	if source == new_source:
		return
	source = new_source
	_apply_cursor_mode()
	source_changed.emit(source)


func _apply_cursor_mode() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if source == Source.MOUSE else Input.MOUSE_MODE_HIDDEN
