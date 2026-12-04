extends SceneTree

const SCENE_PATH := "res://debug/combat_test/combat_test.tscn"
const PROJECTILE_PATH := "res://combat/projectile.tscn"
const PROMPTS_PATH := "res://ui/input_prompts.gd"
const FLOOR_Y := 900.0

var scene: Node2D
var player: CharacterBody2D
var dummy: Node2D
var hud: CanvasLayer
var results: PackedStringArray = []
var shouts: int = 0


func _initialize() -> void:
	scene = load(SCENE_PATH).instantiate()
	root.add_child(scene)
	player = scene.get_node("Player")
	dummy = scene.get_node("TrainingDummy")
	hud = scene.get_node("PlayerHud")
	dummy.attacks_enabled = false
	player.tuning.respawn_invulnerable_time = 0.0
	await wait_frames(20)
	player.attacks.shout_requested.connect(func(_attack: Resource) -> void: shouts += 1)

	test_hud_and_prompts()
	await test_firewall_out_of_range()
	await test_firewall_hit_and_barrier()
	await test_barrier_blocks_enemy_projectile()
	await test_ping_and_cooldown()
	await test_attack_cancels_recovery()
	await test_empty_slot()
	await test_shout_cooldown()

	print("\n".join(results))
	var failed := 0
	for result in results:
		if result.begins_with("FAIL"):
			failed += 1
	print("SUMMARY: %d checks, %d failed" % [results.size(), failed])
	quit(1 if failed > 0 else 0)


func test_hud_and_prompts() -> void:
	var titles := [hud.get_slot_title(0), hud.get_slot_title(1), hud.get_slot_title(2)]
	check("HUD shows SCAN / FIREWALL / PING (%s)" % ", ".join(titles), titles == ["SCAN", "FIREWALL", "PING"])
	var prompts: GDScript = load(PROMPTS_PATH)
	check("keyboard prompt for short attack is K", prompts.get_prompt(&"attack_short", 0) == "K")
	check("keyboard+mouse prompt for long attack is E", prompts.get_prompt(&"attack_long", 1) == "E")
	check("mouse prompt for medium attack is right click", prompts.get_prompt(&"attack_medium", 1) == TranslationServer.translate("INPUT_MOUSE_RIGHT"))
	check("gamepad prompt for medium attack is RT", prompts.get_prompt(&"attack_medium", 2) == "RT")


func test_firewall_out_of_range() -> void:
	await reset_player(Vector2(300.0, FLOOR_Y))
	dummy.health.reset()
	await hold(&"attack_medium", 2)
	check("FIREWALL cooldown waits for the shot to leave", player.cooldowns.is_ready(&"attack_firewall"))
	await wait_frames(5)
	check("FIREWALL starts its cooldown when it fires", not player.cooldowns.is_ready(&"attack_firewall"))
	await wait_frames(45)
	var barriers := root.get_tree().get_nodes_in_group(&"fire_barriers")
	check("FIREWALL leaves one barrier at max range", barriers.size() == 1)
	if barriers.size() == 1:
		var barrier: Node2D = barriers[0]
		check("barrier sits on the floor ~650 px ahead (x=%.0f)" % barrier.global_position.x, absf(barrier.global_position.x - 990.0) < 40.0 and absf(barrier.global_position.y - FLOOR_Y) < 2.0)
	await hold(&"attack_medium", 2)
	await wait_frames(5)
	check("FIREWALL cannot fire during cooldown", root.get_tree().get_nodes_in_group(&"fire_barriers").size() <= 1)
	check("missed FIREWALL does not hurt the dummy", dummy.health.current_health == dummy.health.max_health)
	await wait_frames(100)


func test_firewall_hit_and_barrier() -> void:
	await reset_player(Vector2(dummy.position.x - 450.0, FLOOR_Y))
	dummy.health.reset()
	await hold(&"attack_medium", 2)
	await wait_frames(30)
	var after_hit: int = dummy.health.max_health - dummy.health.current_health
	check("FIREWALL projectile deals 18+ on hit (dealt %d)" % after_hit, after_hit >= 18)
	await wait_frames(100)
	var total: int = dummy.health.max_health - dummy.health.current_health
	check("barrier keeps burning the dummy (total %d)" % total, total >= 18 + 16 and total <= 18 + 28)
	check("barrier expires after its duration", root.get_tree().get_nodes_in_group(&"fire_barriers").is_empty())
	await wait_frames(20)


func test_barrier_blocks_enemy_projectile() -> void:
	await reset_player(Vector2(300.0, FLOOR_Y))
	await hold(&"attack_medium", 2)
	await wait_frames(45)
	var projectile: Area2D = load(PROJECTILE_PATH).instantiate()
	projectile.team = 1
	projectile.damage = 10
	projectile.velocity = Vector2(-900.0, 0.0)
	projectile.position = Vector2(1300.0, FLOOR_Y - 30.0)
	scene.add_child(projectile)
	await wait_frames(70)
	check("barrier destroys a small enemy projectile", not is_instance_valid(projectile))
	check("AVI is not hit behind the barrier", player.health.current_health == player.health.max_health)
	await wait_frames(60)


func test_ping_and_cooldown() -> void:
	await reset_player(Vector2(400.0, FLOOR_Y))
	dummy.health.reset()
	await hold(&"attack_long", 2)
	await wait_frames(30)
	check("PING hits across the screen for 14", dummy.health.current_health == dummy.health.max_health - 14)
	await hold(&"attack_long", 2)
	await wait_frames(30)
	check("PING is blocked by its 1 s cooldown", dummy.health.current_health == dummy.health.max_health - 14)
	await wait_frames(20)
	await hold(&"attack_long", 2)
	await wait_frames(30)
	check("PING fires again after cooldown", dummy.health.current_health == dummy.health.max_health - 28)
	await wait_frames(70)


func test_attack_cancels_recovery() -> void:
	await reset_player(Vector2(400.0, FLOOR_Y))
	await hold(&"attack_short", 2)
	await wait_frames(7)
	await hold(&"attack_long", 2)
	await wait_frames(4)
	check("PING cancels SCAN recovery", not player.cooldowns.is_ready(&"attack_ping"))
	await wait_frames(70)


func test_empty_slot() -> void:
	var loadout: Array[StringName] = [&"scan"]
	player.attacks.equip(loadout)
	await wait_frames(2)
	check("HUD clears unequipped slots", hud.get_slot_title(1) == "" and hud.get_slot_title(2) == "")
	await hold(&"attack_long", 2)
	await wait_frames(5)
	check("empty slot button does nothing", player.cooldowns.is_ready(&"attack_ping") and not player.attacks.is_attacking())
	var full: Array[StringName] = [&"scan", &"firewall", &"ping"]
	player.attacks.equip(full)
	await wait_frames(2)


func test_shout_cooldown() -> void:
	await wait_frames(200)
	var before := shouts
	await hold(&"attack_long", 2)
	await wait_frames(70)
	await hold(&"attack_long", 2)
	await wait_frames(5)
	check("voice shout respects its 3 s cooldown (%d shouts)" % (shouts - before), shouts - before == 1)


func reset_player(at: Vector2) -> void:
	player.respawn(at)
	await wait_frames(3)


func hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await wait_frames(frames)
	Input.action_release(action)


func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func check(description: String, passed: bool) -> void:
	results.append(("PASS " if passed else "FAIL ") + description)
