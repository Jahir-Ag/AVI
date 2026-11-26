class_name InputDefaults
extends RefCounted

const JOY_DEADZONE := 0.25

const BINDINGS := {
	&"move_left": {
		"keys": [KEY_A],
		"buttons": [JOY_BUTTON_DPAD_LEFT],
		"axes": [[JOY_AXIS_LEFT_X, -1.0]],
	},
	&"move_right": {
		"keys": [KEY_D],
		"buttons": [JOY_BUTTON_DPAD_RIGHT],
		"axes": [[JOY_AXIS_LEFT_X, 1.0]],
	},
	&"look_up": {
		"keys": [KEY_W],
		"buttons": [JOY_BUTTON_DPAD_UP],
		"axes": [[JOY_AXIS_LEFT_Y, -1.0]],
	},
	&"look_down": {
		"keys": [KEY_S],
		"buttons": [JOY_BUTTON_DPAD_DOWN],
		"axes": [[JOY_AXIS_LEFT_Y, 1.0]],
	},
	&"aim_left": {
		"axes": [[JOY_AXIS_RIGHT_X, -1.0]],
	},
	&"aim_right": {
		"axes": [[JOY_AXIS_RIGHT_X, 1.0]],
	},
	&"aim_up": {
		"axes": [[JOY_AXIS_RIGHT_Y, -1.0]],
	},
	&"aim_down": {
		"axes": [[JOY_AXIS_RIGHT_Y, 1.0]],
	},
	&"aim_lock": {
		"keys": [KEY_J],
		"axes": [[JOY_AXIS_TRIGGER_LEFT, 1.0]],
	},
	&"jump": {
		"keys": [KEY_SPACE],
		"buttons": [JOY_BUTTON_A],
	},
	&"dodge": {
		"keys": [KEY_SHIFT],
		"buttons": [JOY_BUTTON_LEFT_SHOULDER],
	},
	&"dash": {
		"keys": [KEY_N, KEY_F],
		"buttons": [JOY_BUTTON_B],
	},
	&"attack_short": {
		"keys": [KEY_K],
		"mouse": [MOUSE_BUTTON_LEFT],
		"buttons": [JOY_BUTTON_X],
	},
	&"attack_medium": {
		"keys": [KEY_L],
		"mouse": [MOUSE_BUTTON_RIGHT],
		"axes": [[JOY_AXIS_TRIGGER_RIGHT, 1.0]],
	},
	&"attack_long": {
		"keys": [KEY_I, KEY_E],
		"buttons": [JOY_BUTTON_RIGHT_SHOULDER],
	},
	&"pause": {
		"keys": [KEY_ESCAPE],
		"buttons": [JOY_BUTTON_START],
	},
}


static func apply() -> void:
	for action: StringName in BINDINGS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, JOY_DEADZONE)
		var binding: Dictionary = BINDINGS[action]
		for keycode: Key in binding.get("keys", []):
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action, key_event)
		for mouse_button: MouseButton in binding.get("mouse", []):
			var mouse_event := InputEventMouseButton.new()
			mouse_event.button_index = mouse_button
			InputMap.action_add_event(action, mouse_event)
		for button: JoyButton in binding.get("buttons", []):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = button
			InputMap.action_add_event(action, button_event)
		for axis_binding: Array in binding.get("axes", []):
			var motion_event := InputEventJoypadMotion.new()
			motion_event.axis = axis_binding[0]
			motion_event.axis_value = axis_binding[1]
			InputMap.action_add_event(action, motion_event)


static func get_actions() -> Array[StringName]:
	var actions: Array[StringName] = []
	actions.assign(BINDINGS.keys())
	return actions
