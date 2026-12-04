class_name AttackData
extends Resource

enum Slot { SHORT, MEDIUM, LONG }

@export var id: StringName
@export var slot: Slot = Slot.SHORT
@export var display_name: String
@export var description_key: String
@export var icon: Texture2D
@export_range(0.0, 10.0, 0.05, "suffix:s") var cooldown: float = 0.0
@export var behavior_scene: PackedScene
@export var config: Resource

@export_group("Voice")
@export var voice_clip: AudioStream
@export_range(0.0, 10.0, 0.1, "suffix:s") var voice_cooldown: float = 3.0


func get_cooldown_id() -> StringName:
	return StringName("attack_%s" % id)
