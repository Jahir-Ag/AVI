class_name FireBarrier
extends Node2D

const FLAME_COLOR := Color(0.24, 1.0, 0.48, 0.75)
const CORE_COLOR := Color(0.21, 0.84, 1.0, 0.9)
const FLAME_COUNT := 6

var duration: float = 1.5
var size: Vector2 = Vector2(120.0, 80.0)
var damage: int = 4
var tick_interval: float = 0.25

@onready var hitbox: Hitbox = $Hitbox
@onready var _hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var _blocker: Area2D = $ProjectileBlocker
@onready var _blocker_shape: CollisionShape2D = $ProjectileBlocker/CollisionShape2D


func configure(attack: ProjectileAttackData) -> void:
	duration = attack.barrier_duration
	size = attack.barrier_size
	damage = attack.barrier_damage
	tick_interval = attack.barrier_tick_interval


func _ready() -> void:
	add_to_group(&"fire_barriers")
	var rect := RectangleShape2D.new()
	rect.size = size
	_hitbox_shape.shape = rect
	_hitbox_shape.position = Vector2(0.0, -size.y * 0.5)
	_blocker_shape.shape = rect
	_blocker_shape.position = _hitbox_shape.position
	hitbox.damage = damage
	hitbox.rehit_interval = tick_interval
	hitbox.activate()
	_blocker.monitorable = false
	_blocker.collision_layer = 0
	_blocker.collision_mask = CombatLayers.ENEMY_HITBOX
	_blocker.area_entered.connect(_on_blocker_area_entered)


func _physics_process(delta: float) -> void:
	duration -= delta
	if duration <= 0.0:
		queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var flame_width := size.x / FLAME_COUNT
	var flicker := float(Engine.get_process_frames() % 10) / 10.0
	for i in FLAME_COUNT:
		var left := -size.x * 0.5 + i * flame_width
		var height := size.y * (0.7 + 0.3 * sin(flicker * TAU + i))
		var flame := PackedVector2Array([
			Vector2(left, 0.0),
			Vector2(left + flame_width * 0.5, -height),
			Vector2(left + flame_width, 0.0),
		])
		draw_colored_polygon(flame, FLAME_COLOR)
	draw_rect(Rect2(-size.x * 0.5, -8.0, size.x, 8.0), CORE_COLOR)


func _on_blocker_area_entered(area: Area2D) -> void:
	var projectile := area as Projectile
	if projectile != null and projectile.team == CombatLayers.Team.ENEMY and projectile.destructible:
		projectile.queue_free()
