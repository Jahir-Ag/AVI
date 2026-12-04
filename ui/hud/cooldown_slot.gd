class_name CooldownSlot
extends Control

const BACKGROUND_COLOR := Color(0.078, 0.063, 0.161, 0.85)
const BORDER_COLOR := Color("3dff7a")
const EMPTY_BORDER_COLOR := Color(0.4, 0.4, 0.5, 0.6)
const COOLDOWN_COLOR := Color(0.0, 0.0, 0.0, 0.65)
const TEXT_COLOR := Color.WHITE
const PROMPT_COLOR := Color("ffc94d")
const PIE_SEGMENTS := 48

@export var border_color: Color = BORDER_COLOR
@export var title_font_size: int = 22
@export var prompt_font_size: int = 16

var title: String = ""
var icon: Texture2D
var prompt: String = ""
var progress: float = 1.0
var is_empty: bool = true


func set_content(new_title: String, new_icon: Texture2D) -> void:
	title = new_title
	icon = new_icon
	is_empty = new_title.is_empty() and new_icon == null
	queue_redraw()


func clear() -> void:
	set_content("", null)


func set_prompt(new_prompt: String) -> void:
	if prompt == new_prompt:
		return
	prompt = new_prompt
	queue_redraw()


func set_progress(value: float) -> void:
	value = clampf(value, 0.0, 1.0)
	if is_equal_approx(progress, value):
		return
	progress = value
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var center := size * 0.5
	draw_rect(rect, BACKGROUND_COLOR)
	if is_empty:
		draw_rect(rect, EMPTY_BORDER_COLOR, false, 2.0)
		return
	var font := ThemeDB.fallback_font
	if icon != null:
		draw_texture_rect(icon, rect.grow(-8.0), false)
	else:
		var baseline := center.y + title_font_size * 0.35
		draw_string(font, Vector2(0.0, baseline), title, HORIZONTAL_ALIGNMENT_CENTER, size.x, title_font_size, TEXT_COLOR)
	if progress < 1.0:
		_draw_cooldown_pie(center, size.length() * 0.5)
	draw_rect(rect, border_color if progress >= 1.0 else EMPTY_BORDER_COLOR, false, 3.0)
	if not prompt.is_empty():
		draw_string(font, Vector2(0.0, size.y + prompt_font_size + 4.0), prompt, HORIZONTAL_ALIGNMENT_CENTER, size.x, prompt_font_size, PROMPT_COLOR)


func _draw_cooldown_pie(center: Vector2, radius: float) -> void:
	var remaining := 1.0 - progress
	var points := PackedVector2Array([center])
	var segments := maxi(int(PIE_SEGMENTS * remaining), 1)
	for i in segments + 1:
		var angle := -PI * 0.5 + TAU * remaining * float(i) / float(segments)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(_clip_to_rect(points), COOLDOWN_COLOR)


func _clip_to_rect(points: PackedVector2Array) -> PackedVector2Array:
	var bounds := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)])
	var clipped := Geometry2D.intersect_polygons(points, bounds)
	return clipped[0] if not clipped.is_empty() else PackedVector2Array()
