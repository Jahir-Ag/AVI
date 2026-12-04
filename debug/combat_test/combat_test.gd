extends Node2D

@export_range(0.0, 5.0, 0.1, "suffix:s") var respawn_delay: float = 1.0

@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint


func _ready() -> void:
	Events.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	await get_tree().create_timer(respawn_delay, false).timeout
	_player.respawn(_spawn_point.global_position)
