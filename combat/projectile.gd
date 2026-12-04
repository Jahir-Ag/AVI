class_name Projectile
extends Hitbox

signal ended(at: Vector2)

@export var velocity: Vector2 = Vector2.ZERO
@export_range(0.05, 20.0, 0.05, "suffix:s") var lifetime: float = 4.0
@export var radius: float = 20.0
@export var color: Color = Color("ff2e3f")
@export var stops_on_world: bool = false
@export var destructible: bool = true

var _has_ended: bool = false

@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	super()
	monitorable = destructible
	_shape.shape = _shape.shape.duplicate()
	(_shape.shape as CircleShape2D).radius = radius
	if stops_on_world:
		collision_mask |= CombatLayers.WORLD
		body_entered.connect(_end.unbind(1))
	hit_landed.connect(_end.unbind(2))


func _physics_process(delta: float) -> void:
	if _has_ended:
		return
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		_end()
		return
	super(delta)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)


func _end() -> void:
	if _has_ended:
		return
	_has_ended = true
	active = false
	ended.emit(global_position)
	queue_free()
