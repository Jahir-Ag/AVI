extends SceneTree

const SCENE_PATH := "res://debug/combat_test/combat_test.tscn"
const PROJECTILE_PATH := "res://combat/projectile.tscn"

var scene: Node2D
var player: CharacterBody2D
var dummy: Node2D
var results: PackedStringArray = []
var perfect_dodges: int = 0
var deaths: int = 0


func _initialize() -> void:
	scene = load(SCENE_PATH).instantiate()
	root.add_child(scene)
	player = scene.get_node("Player")
	dummy = scene.get_node("TrainingDummy")
	dummy.attacks_enabled = false
	player.tuning.respawn_invulnerable_time = 0.0
	var events := root.get_node("Events")
	events.perfect_dodge_performed.connect(func() -> void: perfect_dodges += 1)
	events.player_died.connect(func() -> void: deaths += 1)
	await wait_frames(20)

	await test_scan_single_hit()
	await test_scan_combo()
	await test_contact_damage()
	await test_perfect_dodge()
	await test_crouch_avoids_high_projectile()
	await test_pogo()
	await test_death_and_respawn()

	print("\n".join(results))
	var failed := 0
	for result in results:
		if result.begins_with("FAIL"):
			failed += 1
	print("SUMMARY: %d checks, %d failed" % [results.size(), failed])
	quit(1 if failed > 0 else 0)


func test_scan_single_hit() -> void:
	await place_player(Vector2(dummy.position.x - 120.0, 900.0))
	dummy.health.reset()
	await hold(&"attack_short", 2)
	await wait_frames(10)
	check("SCAN hit deals 10 damage (HP %d)" % dummy.health.current_health, dummy.health.current_health == 290)
	await wait_frames(30)


func test_scan_combo() -> void:
	dummy.health.reset()
	for i in 3:
		await hold(&"attack_short", 2)
		await wait_frames(12)
	await wait_frames(30)
	var dealt: int = dummy.health.max_health - dummy.health.current_health
	check("3-hit combo deals 10+10+16 (dealt %d)" % dealt, dealt == 36)


func test_contact_damage() -> void:
	await reset_player(Vector2(dummy.position.x - 60.0, 900.0))
	await wait_frames(3)
	check("contact hurts AVI by 8 (HP %d)" % player.health.current_health, player.health.current_health == 92)
	check("AVI enters Hurt state", player.state_machine.get_state_name() == &"Hurt")
	check("AVI is invulnerable after the hit", player.is_invulnerable())
	player.global_position = Vector2(dummy.position.x - 60.0, 900.0)
	await wait_frames(10)
	check("no extra damage during i-frames", player.health.current_health == 92)
	await wait_frames(90)


func test_perfect_dodge() -> void:
	await reset_player(Vector2(dummy.position.x - 400.0, 900.0))
	var dodges_before := perfect_dodges
	Input.action_press(&"dodge")
	await wait_frames(2)
	Input.action_release(&"dodge")
	player.global_position = Vector2(dummy.position.x - 60.0, 900.0)
	await wait_frames(3)
	check("dodging through a hit counts as perfect dodge", perfect_dodges == dodges_before + 1)
	check("perfect dodge takes no damage", player.health.current_health == 100)
	await wait_frames(5)
	check("perfect dodge triggers once per dodge", perfect_dodges == dodges_before + 1)
	player.global_position = Vector2(dummy.position.x - 400.0, 900.0)
	await wait_frames(60)


func test_crouch_avoids_high_projectile() -> void:
	await reset_player(Vector2(600.0, 900.0))
	Input.action_press(&"look_down")
	await wait_frames(3)
	await fire_projectile(Vector2(900.0, 740.0))
	check("crouching dodges a high shot", player.health.current_health == 100)
	Input.action_release(&"look_down")
	await wait_frames(3)
	await fire_projectile(Vector2(900.0, 740.0))
	check("standing gets hit by a high shot", player.health.current_health == 90)
	await wait_frames(90)


func test_pogo() -> void:
	await reset_player(Vector2(dummy.position.x - 400.0, 900.0))
	dummy.health.reset()
	player.global_position = Vector2(dummy.position.x, 640.0)
	player.velocity = Vector2.ZERO
	Input.action_press(&"look_down")
	await hold(&"attack_short", 2)
	var bounced := false
	for i in 12:
		await physics_frame
		if player.velocity.y < -500.0:
			bounced = true
			break
	Input.action_release(&"look_down")
	check("down-air hit damages the dummy", dummy.health.current_health < dummy.health.max_health)
	check("down-air hit makes AVI bounce", bounced)
	await wait_frames(90)


func test_death_and_respawn() -> void:
	await reset_player(Vector2(dummy.position.x - 400.0, 900.0))
	var deaths_before := deaths
	player.tuning.respawn_invulnerable_time = 1.0
	player.health.take_damage(95)
	player.global_position = Vector2(dummy.position.x - 60.0, 900.0)
	await wait_frames(3)
	check("lethal hit kills AVI", player.is_dead() and player.state_machine.get_state_name() == &"Dead")
	check("player_died is emitted once", deaths == deaths_before + 1)
	await wait_frames(90)
	check("AVI respawns with full HP", not player.is_dead() and player.health.current_health == 100)
	check("AVI respawns at the spawn point", player.global_position.distance_to(Vector2(400.0, 900.0)) < 5.0)


func fire_projectile(from: Vector2) -> void:
	var projectile: Area2D = load(PROJECTILE_PATH).instantiate()
	projectile.team = 1
	projectile.damage = 10
	projectile.velocity = Vector2(-900.0, 0.0)
	projectile.position = from
	scene.add_child(projectile)
	await wait_frames(40)
	if is_instance_valid(projectile):
		projectile.queue_free()


func reset_player(at: Vector2) -> void:
	player.respawn(at)
	await wait_frames(2)


func place_player(at: Vector2) -> void:
	player.global_position = at
	player.velocity = Vector2.ZERO
	await wait_frames(5)


func hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await wait_frames(frames)
	Input.action_release(action)


func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func check(description: String, passed: bool) -> void:
	results.append(("PASS " if passed else "FAIL ") + description)
