class_name InputPrompts
extends RefCounted

enum Device { KEYBOARD, MOUSE, GAMEPAD }

const JOY_BUTTON_NAMES: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_DPAD_UP: "D-Pad ↑",
	JOY_BUTTON_DPAD_DOWN: "D-Pad ↓",
	JOY_BUTTON_DPAD_LEFT: "D-Pad ←",
	JOY_BUTTON_DPAD_RIGHT: "D-Pad →",
}
const JOY_AXIS_NAMES: Dictionary[JoyAxis, String] = {
	JOY_AXIS_TRIGGER_LEFT: "LT",
	JOY_AXIS_TRIGGER_RIGHT: "RT",
}
const MOUSE_BUTTON_KEYS: Dictionary[MouseButton, String] = {
	MOUSE_BUTTON_LEFT: "INPUT_MOUSE_LEFT",
	MOUSE_BUTTON_RIGHT: "INPUT_MOUSE_RIGHT",
	MOUSE_BUTTON_MIDDLE: "INPUT_MOUSE_MIDDLE",
}


static func get_prompt(action: StringName, device: Device) -> String:
	if not InputMap.has_action(action):
		return ""
	var events := InputMap.action_get_events(action)
	match device:
		Device.GAMEPAD:
			return _get_gamepad_prompt(events)
		Device.MOUSE:
			for event in events:
				if event is InputEventMouseButton:
					return TranslationServer.translate(MOUSE_BUTTON_KEYS.get((event as InputEventMouseButton).button_index, "?"))
			return _get_key_prompt(events, true)
	return _get_key_prompt(events, false)


static func _get_gamepad_prompt(events: Array[InputEvent]) -> String:
	for event in events:
		if event is InputEventJoypadButton:
			return JOY_BUTTON_NAMES.get((event as InputEventJoypadButton).button_index, "?")
		if event is InputEventJoypadMotion and JOY_AXIS_NAMES.has((event as InputEventJoypadMotion).axis):
			return JOY_AXIS_NAMES[(event as InputEventJoypadMotion).axis]
	return ""


static func _get_key_prompt(events: Array[InputEvent], prefer_last: bool) -> String:
	var keys: Array[InputEventKey] = []
	for event in events:
		if event is InputEventKey:
			keys.append(event)
	if keys.is_empty():
		return ""
	var key: InputEventKey = keys.back() if prefer_last else keys.front()
	if DisplayServer.get_name() == "headless":
		return OS.get_keycode_string(key.physical_keycode)
	var keycode := DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode)
	return OS.get_keycode_string(keycode if keycode != KEY_NONE else key.physical_keycode)
