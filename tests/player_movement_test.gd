extends SceneTree

const SCENE_PATH := "res://debug/movement_test/movement_test.tscn"
const PHYSICS_FPS := 60

var player: CharacterBody2D
var results: PackedStringArray = []


func _initialize() -> void:
	var scene: Node = load(SCENE_PATH).instantiate()
	root.add_child(scene)
	player = scene.get_node("Player")
	await wait_frames(20)

	check("starts grounded and idle", player.is_on_floor() and player.state_machine.get_state_name() == &"Idle")
	await test_jump()
	await test_dash()
	await test_dodge()
	await test_crouch()
	await test_aim_lock()
	await test_air_jump()
	await test_melee_direction()

	print("\n".join(results))
	var failed := 0
	for result in results:
		if result.begins_with("FAIL"):
			failed += 1
	print("SUMMARY: %d checks, %d failed" % [results.size(), failed])
	quit(1 if failed > 0 else 0)


func test_jump() -> void:
	var start_y := player.global_position.y
	Input.action_press(&"jump")
	var height := await measure_height(start_y, 90)
	Input.action_release(&"jump")
	check("full jump reaches ~260 px (got %.0f)" % height, absf(height - 260.0) < 20.0)
	await wait_frames(30)
	check("lands after jump", player.is_on_floor())

	await hold(&"jump", 4)
	height = await measure_height(start_y, 60)
	check("short hop is lower (got %.0f)" % height, height < 200.0)
	await wait_frames(40)


func test_dash() -> void:
	var start_x := player.global_position.x
	Input.action_press(&"move_right")
	await wait_frames(1)
	await hold(&"dash", 2)
	Input.action_release(&"move_right")
	await wait_frames(int(player.tuning.dash_duration * PHYSICS_FPS))
	var distance := player.global_position.x - start_x
	check("dash covers ~420 px (got %.0f)" % distance, absf(distance - 420.0) < 40.0)
	await wait_frames(60)


func test_dodge() -> void:
	var start_x := player.global_position.x
	Input.action_press(&"move_left")
	await wait_frames(1)
	Input.action_press(&"dodge")
	await wait_frames(2)
	check("dodge grants invulnerability", player.is_invulnerable())
	Input.action_release(&"dodge")
	Input.action_release(&"move_left")
	await wait_frames(int(player.tuning.dodge_duration * PHYSICS_FPS) + 1)
	var distance := start_x - player.global_position.x
	check("dodge covers ~180 px (got %.0f)" % distance, absf(distance - 180.0) < 30.0)
	check("dash is locked right after dodge", not player.can_dash())
	await wait_frames(60)


func test_crouch() -> void:
	Input.action_press(&"look_down")
	await wait_frames(3)
	check("S crouches on the ground", player.state_machine.get_state_name() == &"Crouch" and player.get_body_size().y < 190.0)
	Input.action_press(&"aim_lock")
	await wait_frames(2)
	check("aim lock cancels crouch", player.state_machine.get_state_name() == &"Idle")
	Input.action_release(&"aim_lock")
	Input.action_release(&"look_down")
	await wait_frames(2)
	check("standing size is restored", player.get_body_size().y == 190.0)


func test_aim_lock() -> void:
	Input.action_press(&"aim_lock")
	Input.action_press(&"move_right")
	await wait_frames(10)
	check("aim lock roots AVI", absf(player.velocity.x) < 1.0)
	Input.action_press(&"look_up")
	await wait_frames(2)
	check("digital aim goes diagonal up-right", player.aim.direction.is_equal_approx(Vector2(1, -1).normalized()))
	Input.action_release(&"look_up")
	Input.action_release(&"aim_lock")
	Input.action_release(&"move_right")
	await wait_frames(30)


func test_air_jump() -> void:
	await hold(&"jump", 2)
	await wait_frames(8)
	await hold(&"jump", 2)
	check("no air jump without DEBUG", player.air_jumps_used == 0)
	await wait_frames(60)


func test_melee_direction() -> void:
	Input.action_press(&"look_up")
	await wait_frames(2)
	check("melee aims up with W", player.aim.get_melee_direction() == Vector2.UP)
	Input.action_release(&"look_up")


func measure_height(start_y: float, frames: int) -> float:
	var min_y := start_y
	for i in frames:
		await physics_frame
		min_y = minf(min_y, player.global_position.y)
	return start_y - min_y


func hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await wait_frames(frames)
	Input.action_release(action)


func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func check(description: String, passed: bool) -> void:
	results.append(("PASS " if passed else "FAIL ") + description)
