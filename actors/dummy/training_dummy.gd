class_name TrainingDummy
extends Node2D

const BODY_COLOR := Color("5a0a14")
const OUTLINE_COLOR := Color("ff2e3f")
const TELEGRAPH_COLOR := Color("ffc94d")
const DEAD_COLOR := Color("3a3f4a")
const HEALTH_BAR_SIZE := Vector2(160.0, 12.0)
const HIT_FLASH_TIME := 0.1

@export var attacks_enabled: bool = true
@export var projectile_scene: PackedScene
@export_range(0.5, 10.0, 0.1, "suffix:s") var attack_interval: float = 2.5
@export_range(0.1, 2.0, 0.05, "suffix:s") var telegraph_time: float = 0.6
@export_range(50.0, 2000.0, 10.0, "suffix:px/s") var projectile_speed: float = 650.0
@export var projectile_damage: int = 10
@export_range(0.1, 10.0, 0.1, "suffix:s") var respawn_delay: float = 1.5

var _attack_time_left: float = 0.0
var _telegraph_left: float = 0.0
var _fire_high: bool = false
var _hit_flash_left: float = 0.0

@onready var health: HealthComponent = $Health
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var contact_hitbox: Hitbox = $ContactHitbox
@onready var _body_shape: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var _muzzle_low: Marker2D = $MuzzleLow
@onready var _muzzle_high: Marker2D = $MuzzleHigh


func _ready() -> void:
	_attack_time_left = attack_interval
	hurtbox.hit_taken.connect(_on_hit_taken.unbind(1))
	health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	_hit_flash_left = maxf(_hit_flash_left - delta, 0.0)
	if health.is_dead() or not attacks_enabled:
		return
	if _telegraph_left > 0.0:
		_telegraph_left -= delta
		if _telegraph_left <= 0.0:
			_fire()
		return
	_attack_time_left -= delta
	if _attack_time_left <= 0.0:
		_telegraph_left = telegraph_time
		_attack_time_left = attack_interval


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var size := (_body_shape.shape as RectangleShape2D).size
	var body := Rect2(_body_shape.position - size * 0.5, size)
	var fill := BODY_COLOR
	if health.is_dead():
		fill = DEAD_COLOR
	elif _hit_flash_left > 0.0:
		fill = Color.WHITE
	elif _telegraph_left > 0.0 and Engine.get_process_frames() % 8 < 4:
		fill = TELEGRAPH_COLOR
	draw_rect(body, fill)
	draw_rect(body, OUTLINE_COLOR, false, 4.0)
	if _telegraph_left > 0.0:
		var muzzle := _muzzle_high if _fire_high else _muzzle_low
		draw_circle(muzzle.position, 14.0, TELEGRAPH_COLOR)
	var bar_origin := Vector2(-HEALTH_BAR_SIZE.x * 0.5, body.position.y - 28.0)
	draw_rect(Rect2(bar_origin, HEALTH_BAR_SIZE), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(bar_origin, Vector2(HEALTH_BAR_SIZE.x * health.get_ratio(), HEALTH_BAR_SIZE.y)), OUTLINE_COLOR)


func _fire() -> void:
	var target := get_tree().get_first_node_in_group(&"player") as Node2D
	if projectile_scene == null or target == null:
		return
	var muzzle := _muzzle_high if _fire_high else _muzzle_low
	var direction := signf(target.global_position.x - global_position.x)
	if direction == 0.0:
		direction = -1.0
	var projectile := projectile_scene.instantiate() as Projectile
	projectile.team = CombatLayers.Team.ENEMY
	projectile.damage = projectile_damage
	projectile.velocity = Vector2(direction * projectile_speed, 0.0)
	projectile.global_position = global_position + Vector2(absf(muzzle.position.x) * direction, muzzle.position.y)
	get_parent().add_child(projectile)
	_fire_high = not _fire_high


func _on_hit_taken() -> void:
	_hit_flash_left = HIT_FLASH_TIME


func _on_died() -> void:
	contact_hitbox.deactivate()
	_telegraph_left = 0.0
	await get_tree().create_timer(respawn_delay, false).timeout
	health.reset()
	contact_hitbox.activate()
	_attack_time_left = attack_interval
