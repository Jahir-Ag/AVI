class_name PlayerHud
extends CanvasLayer

const SLOT_ORDER: Array[AttackData.Slot] = [
	AttackData.Slot.SHORT, AttackData.Slot.MEDIUM, AttackData.Slot.LONG,
]

var _player: Player
var _gamepad_active: bool = false
var _prompt_device: InputPrompts.Device = InputPrompts.Device.KEYBOARD

@onready var _health_bar: ProgressBar = %HealthBar
@onready var _attack_slots: Array[CooldownSlot] = [%ShortSlot, %MediumSlot, %LongSlot]
@onready var _dodge_slot: CooldownSlot = %DodgeSlot
@onready var _dash_slot: CooldownSlot = %DashSlot


func _ready() -> void:
	_bind_first_player.call_deferred()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		_gamepad_active = true
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > InputDefaults.JOY_DEADZONE:
			_gamepad_active = true
	elif event is InputEventKey or event is InputEventMouseButton:
		_gamepad_active = false


func _process(_delta: float) -> void:
	if _player == null:
		return
	var device := _get_prompt_device()
	if device != _prompt_device:
		_prompt_device = device
		_refresh_prompts()
	for i in SLOT_ORDER.size():
		_attack_slots[i].set_progress(_player.attacks.get_cooldown_progress(SLOT_ORDER[i]))
	_dodge_slot.set_progress(_player.cooldowns.get_progress(Player.COOLDOWN_DODGE))
	_dash_slot.set_progress(_player.cooldowns.get_progress(Player.COOLDOWN_DASH))


func bind_player(player: Player) -> void:
	_player = player
	player.health.health_changed.connect(_on_health_changed)
	player.attacks.loadout_changed.connect(_refresh_slots)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_refresh_slots()
	_refresh_movement_slots()
	_prompt_device = _get_prompt_device()
	_refresh_prompts()


func get_slot_title(index: int) -> String:
	return _attack_slots[index].title


func _bind_first_player() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		bind_player(player)


func _refresh_slots() -> void:
	for i in SLOT_ORDER.size():
		var attack := _player.attacks.get_attack(SLOT_ORDER[i])
		if attack == null:
			_attack_slots[i].clear()
		else:
			_attack_slots[i].set_content(attack.display_name, attack.icon)


func _refresh_movement_slots() -> void:
	_dodge_slot.set_content(tr("HUD_DODGE"), null)
	_dash_slot.set_content(tr("HUD_DASH"), null)


func _refresh_prompts() -> void:
	for i in SLOT_ORDER.size():
		var action := AttackController.SLOT_ACTIONS[SLOT_ORDER[i]]
		_attack_slots[i].set_prompt(InputPrompts.get_prompt(action, _prompt_device))
	_dodge_slot.set_prompt(InputPrompts.get_prompt(&"dodge", _prompt_device))
	_dash_slot.set_prompt(InputPrompts.get_prompt(&"dash", _prompt_device))


func _on_health_changed(current: int, maximum: int) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current


func _get_prompt_device() -> InputPrompts.Device:
	if _gamepad_active:
		return InputPrompts.Device.GAMEPAD
	if _player.aim.source == PlayerAim.Source.MOUSE:
		return InputPrompts.Device.MOUSE
	return InputPrompts.Device.KEYBOARD


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and _player != null:
		_refresh_movement_slots()
		_refresh_prompts()
