class_name Projectile
extends Hitbox

@export var velocity: Vector2 = Vector2.ZERO
@export_range(0.1, 20.0, 0.1, "suffix:s") var lifetime: float = 4.0
@export var radius: float = 22.0
@export var color: Color = Color("ff2e3f")


func _ready() -> void:
	super()
	hit_landed.connect(_on_hit_landed.unbind(2))


func _physics_process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	super(delta)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)


func _on_hit_landed() -> void:
	queue_free()
