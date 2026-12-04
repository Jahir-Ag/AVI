extends Node2D

const BODY_COLOR := Color("0e3b24")
const OUTLINE_COLOR := Color("3dff7a")
const MASK_COLOR := Color("36d6ff")
const DEFEAT_COLOR := Color("ff2e3f")
const AIM_COLOR := Color("ffc94d")
const FREE_AIM_COLOR := Color("ff7ad9")
const SLASH_COLOR := Color(0.21, 0.84, 1.0, 0.55)
const AIM_LENGTH := 140.0
const BAR_SIZE := Vector2(90.0, 8.0)
const HIT_FLASH_TIME := 0.12
const PERFECT_DODGE_FLASH_TIME := 0.3

@export var show_debug_info: bool = true

var _hit_flash_left: float = 0.0
var _perfect_dodge_flash_left: float = 0.0

@onready var _player: Player = owner


func _ready() -> void:
	if not _player.is_node_ready():
		await _player.ready
	_player.hurtbox.hit_taken.connect(_on_hit_taken.unbind(1))
	_player.perfect_dodged.connect(_on_perfect_dodged)


func _process(delta: float) -> void:
	_hit_flash_left = maxf(_hit_flash_left - delta, 0.0)
	_perfect_dodge_flash_left = maxf(_perfect_dodge_flash_left - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	var size := _player.get_body_size()
	var body := Rect2(Vector2(-size.x * 0.5, -size.y), size)
	var blinking := _player.is_invulnerable() and Engine.get_process_frames() % 6 < 3
	var alpha := 0.35 if blinking else 1.0
	var fill := Color.WHITE if _hit_flash_left > 0.0 else BODY_COLOR
	draw_rect(body, Color(fill, alpha))
	draw_rect(body, Color(OUTLINE_COLOR, alpha), false, 4.0)
	_draw_mask(size, alpha)
	if _player.attacks.phase == AttackController.Phase.ACTIVE:
		draw_rect(_player.attacks.get_hitbox_rect(), SLASH_COLOR)
	if _perfect_dodge_flash_left > 0.0:
		var progress := 1.0 - _perfect_dodge_flash_left / PERFECT_DODGE_FLASH_TIME
		draw_arc(Vector2(0, -size.y * 0.5), 60.0 + progress * 90.0, 0.0, TAU, 48, Color(MASK_COLOR, 1.0 - progress), 6.0)
	if not _player.is_dead():
		_draw_aim()
	if show_debug_info and OS.is_debug_build():
		_draw_debug_info(size)


func _draw_mask(size: Vector2, alpha: float) -> void:
	var center := Vector2(_player.facing * size.x * 0.18, -size.y + 44.0)
	if _player.is_dead():
		draw_line(center + Vector2(-16, -16), center + Vector2(16, 16), DEFEAT_COLOR, 6.0)
		draw_line(center + Vector2(-16, 16), center + Vector2(16, -16), DEFEAT_COLOR, 6.0)
		return
	draw_rect(Rect2(center - Vector2(22, 16), Vector2(44, 32)), Color(MASK_COLOR, alpha))


func _draw_aim() -> void:
	var origin := _player.aim.position
	var color := FREE_AIM_COLOR if _player.aim.is_free_aim() else AIM_COLOR
	draw_line(origin, origin + _player.aim.direction * AIM_LENGTH, color, 4.0)
	draw_circle(origin + _player.aim.direction * AIM_LENGTH, 7.0, color)


func _draw_debug_info(size: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var label := "%s  %s  %d HP" % [
		_player.state_machine.get_state_name(),
		PlayerAim.Source.keys()[_player.aim.source],
		_player.health.current_health,
	]
	draw_string(font, Vector2(-size.x, -size.y - 40.0), label, HORIZONTAL_ALIGNMENT_CENTER, size.x * 2.0, 20)
	_draw_bar(Vector2(-BAR_SIZE.x * 0.5, -size.y - 24.0), _player.health.get_ratio(), OUTLINE_COLOR)
	_draw_bar(Vector2(-BAR_SIZE.x * 0.5, 12.0), _player.cooldowns.get_progress(Player.COOLDOWN_DODGE), MASK_COLOR)
	_draw_bar(Vector2(-BAR_SIZE.x * 0.5, 24.0), _player.cooldowns.get_progress(Player.COOLDOWN_DASH), OUTLINE_COLOR)


func _draw_bar(top_left: Vector2, progress: float, color: Color) -> void:
	draw_rect(Rect2(top_left, BAR_SIZE), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(top_left, Vector2(BAR_SIZE.x * progress, BAR_SIZE.y)), color)


func _on_hit_taken() -> void:
	_hit_flash_left = HIT_FLASH_TIME


func _on_perfect_dodged() -> void:
	_perfect_dodge_flash_left = PERFECT_DODGE_FLASH_TIME
