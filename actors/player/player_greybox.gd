extends Node2D

const BODY_COLOR := Color("0e3b24")
const OUTLINE_COLOR := Color("3dff7a")
const MASK_COLOR := Color("36d6ff")
const AIM_COLOR := Color("ffc94d")
const FREE_AIM_COLOR := Color("ff7ad9")
const AIM_LENGTH := 140.0
const BAR_SIZE := Vector2(90.0, 8.0)

@export var show_debug_info: bool = true

@onready var _player: Player = owner


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var size := _player.get_body_size()
	var body := Rect2(Vector2(-size.x * 0.5, -size.y), size)
	var alpha := 0.35 if _player.is_invulnerable() and Engine.get_process_frames() % 6 < 3 else 1.0
	draw_rect(body, Color(BODY_COLOR, alpha))
	draw_rect(body, Color(OUTLINE_COLOR, alpha), false, 4.0)
	var mask_center := Vector2(_player.facing * size.x * 0.18, -size.y + 44.0)
	draw_rect(Rect2(mask_center - Vector2(22, 16), Vector2(44, 32)), Color(MASK_COLOR, alpha))
	var origin := _player.aim.position
	var aim_color := FREE_AIM_COLOR if _player.aim.is_free_aim() else AIM_COLOR
	draw_line(origin, origin + _player.aim.direction * AIM_LENGTH, aim_color, 4.0)
	draw_circle(origin + _player.aim.direction * AIM_LENGTH, 7.0, aim_color)
	if show_debug_info and OS.is_debug_build():
		_draw_debug_info(size)


func _draw_debug_info(size: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var label := "%s  %s" % [_player.state_machine.get_state_name(), PlayerAim.Source.keys()[_player.aim.source]]
	draw_string(font, Vector2(-size.x, -size.y - 24.0), label, HORIZONTAL_ALIGNMENT_CENTER, size.x * 2.0, 20)
	_draw_cooldown_bar(Vector2(-BAR_SIZE.x * 0.5, 12.0), Player.COOLDOWN_DODGE, MASK_COLOR)
	_draw_cooldown_bar(Vector2(-BAR_SIZE.x * 0.5, 24.0), Player.COOLDOWN_DASH, OUTLINE_COLOR)


func _draw_cooldown_bar(top_left: Vector2, cooldown_id: StringName, color: Color) -> void:
	draw_rect(Rect2(top_left, BAR_SIZE), Color(0, 0, 0, 0.6))
	var progress := _player.cooldowns.get_progress(cooldown_id)
	draw_rect(Rect2(top_left, Vector2(BAR_SIZE.x * progress, BAR_SIZE.y)), color)
