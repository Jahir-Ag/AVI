class_name AttackController
extends Node2D

signal attack_started(attack: AttackData)
signal shout_requested(attack: AttackData)
signal loadout_changed

const SLOT_ACTIONS: Dictionary[AttackData.Slot, StringName] = {
	AttackData.Slot.SHORT: &"attack_short",
	AttackData.Slot.MEDIUM: &"attack_medium",
	AttackData.Slot.LONG: &"attack_long",
}

@export var library: AttackLibrary

var _player: Player
var _behaviors: Dictionary[AttackData.Slot, AttackBehavior] = {}
var _current: AttackBehavior
var _voice_ready_at: Dictionary[StringName, float] = {}
var _clock: float = 0.0


func setup(player: Player) -> void:
	_player = player
	equip(GameState.equipped_attacks)


func equip(attack_ids: Array[StringName]) -> void:
	cancel()
	for behavior in _behaviors.values():
		behavior.queue_free()
	_behaviors.clear()
	for attack_id in attack_ids:
		var attack := library.get_attack(attack_id)
		if attack == null:
			push_warning("Unknown attack: %s" % attack_id)
			continue
		if _behaviors.has(attack.slot):
			push_warning("Slot already taken, skipping: %s" % attack_id)
			continue
		var behavior := attack.behavior_scene.instantiate() as AttackBehavior
		add_child(behavior)
		behavior.setup(_player, attack)
		behavior.committed.connect(_on_committed.bind(attack))
		_behaviors[attack.slot] = behavior
	loadout_changed.emit()


func get_attack(slot: AttackData.Slot) -> AttackData:
	var behavior: AttackBehavior = _behaviors.get(slot)
	return behavior.data if behavior != null else null


func get_cooldown_progress(slot: AttackData.Slot) -> float:
	var attack := get_attack(slot)
	return _player.cooldowns.get_progress(attack.get_cooldown_id()) if attack != null else 1.0


func update(delta: float) -> void:
	_clock += delta
	for behavior in _behaviors.values():
		behavior.update(delta)
	for slot in SLOT_ACTIONS:
		var action := SLOT_ACTIONS[slot]
		if not _player.input_buffer.is_buffered(action):
			continue
		var behavior: AttackBehavior = _behaviors.get(slot)
		if behavior == null:
			_player.input_buffer.consume(action)
			continue
		if _can_start(behavior):
			_player.input_buffer.consume(action)
			_start(behavior)
			return


func is_attacking() -> bool:
	return _current != null and _current.is_active()


func is_cancellable() -> bool:
	return not is_attacking() or _current.is_cancellable()


func cancel() -> void:
	for behavior in _behaviors.values():
		behavior.cancel()
	_current = null


func _can_start(behavior: AttackBehavior) -> bool:
	if not _player.can_attack():
		return false
	if not _player.cooldowns.is_ready(behavior.data.get_cooldown_id()):
		return false
	if not is_attacking():
		return true
	if _current == behavior:
		return behavior.can_retrigger()
	return _current.is_cancellable()


func _start(behavior: AttackBehavior) -> void:
	if _current != null and _current != behavior and _current.is_active():
		_current.cancel()
	_current = behavior
	behavior.start()
	attack_started.emit(behavior.data)
	var attack_id := behavior.data.id
	if _clock >= _voice_ready_at.get(attack_id, 0.0):
		_voice_ready_at[attack_id] = _clock + behavior.data.voice_cooldown
		shout_requested.emit(behavior.data)


func _on_committed(attack: AttackData) -> void:
	_player.cooldowns.start(attack.get_cooldown_id(), attack.cooldown)
