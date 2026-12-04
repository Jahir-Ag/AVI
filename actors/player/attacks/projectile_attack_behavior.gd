class_name ProjectileAttackBehavior
extends AttackBehavior

enum Phase { IDLE, STARTUP, RECOVERY }

const PROJECTILE_SCENE := preload("res://combat/projectile.tscn")
const BARRIER_SCENE := preload("res://combat/fire_barrier.tscn")
const FLOOR_PROBE_LIFT := 12.0

var phase: Phase = Phase.IDLE

var _projectile: ProjectileAttackData
var _time_left: float = 0.0
var _pending_barriers: PackedVector2Array = []


func _on_setup() -> void:
	_projectile = data.config as ProjectileAttackData


func start() -> void:
	phase = Phase.STARTUP
	_time_left = _projectile.startup_time
	if _time_left <= 0.0:
		_fire()


func update(delta: float) -> void:
	for at in _pending_barriers:
		_spawn_barrier(at)
	_pending_barriers.clear()
	if phase == Phase.IDLE:
		return
	_time_left -= delta
	if _time_left > 0.0:
		return
	if phase == Phase.STARTUP:
		_fire()
	else:
		phase = Phase.IDLE


func is_active() -> bool:
	return phase != Phase.IDLE


func cancel() -> void:
	phase = Phase.IDLE


func _fire() -> void:
	var direction := player.aim.direction
	var projectile := PROJECTILE_SCENE.instantiate() as Projectile
	projectile.team = CombatLayers.Team.PLAYER
	projectile.damage = _projectile.damage
	projectile.knockback_force = _projectile.knockback
	projectile.hitstop = _projectile.hitstop
	projectile.velocity = direction * _projectile.speed
	projectile.lifetime = _projectile.max_range / _projectile.speed
	projectile.radius = _projectile.radius
	projectile.color = _projectile.color
	projectile.stops_on_world = true
	projectile.destructible = false
	projectile.position = player.aim.global_position + direction * _projectile.spawn_offset
	if _projectile.has_barrier():
		projectile.ended.connect(_queue_barrier)
	player.get_parent().add_child(projectile)
	committed.emit()
	phase = Phase.RECOVERY
	_time_left = _projectile.recovery_time


func _spawn_barrier(at: Vector2) -> void:
	var space := player.get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(
		at + Vector2.UP * FLOOR_PROBE_LIFT,
		at + Vector2.DOWN * _projectile.barrier_drop_distance,
		CombatLayers.WORLD,
	)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var barrier := BARRIER_SCENE.instantiate() as FireBarrier
	barrier.configure(_projectile)
	barrier.position = hit["position"]
	player.get_parent().add_child(barrier)


func _queue_barrier(at: Vector2) -> void:
	_pending_barriers.append(at)
