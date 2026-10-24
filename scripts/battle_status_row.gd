class_name BattleStatusRow
extends Control

const FRAME := preload("res://assets/ui/battle/combatant-status-row-v3.png")
const FILL := preload("res://assets/ui/battle/health-fill-v1.png")
const SOURCE_SIZE := Vector2(872, 150)
const HEALTH_RECT := Rect2(35, 37, 662, 79)
const WEAPON_RECT := Rect2(740, 36, 98, 80)
const DISPLAY_WIDTH := 380.0
const MODULE_WIDTH := 284.0
const ROW_HEIGHT := 60.0

var member: Dictionary = {}
var font: SystemFont

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(DISPLAY_WIDTH, ROW_HEIGHT)
	size = custom_minimum_size
	font = SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])

static func ratio_for(health: float, maximum: float) -> float:
	if maximum <= 0.0:
		return 0.0
	return clampf(health / maximum, 0.0, 1.0)

func set_member(data: Dictionary) -> void:
	member = data.duplicate()
	queue_redraw()

func health_ratio() -> float:
	return ratio_for(float(member.get("health", 0)), float(member.get("max_health", 0)))

func health_text() -> String:
	return "%s/%s" % [member.get("health", 0), member.get("max_health", 0)]

func _draw() -> void:
	if member.is_empty():
		return
	var scale_factor := MODULE_WIDTH / SOURCE_SIZE.x
	var origin := Vector2(96, 3)
	var name_color := Color("#f5df9b") if member.get("is_player", false) else Color("#f0eadc")
	draw_string(font, Vector2(2, 31), str(member.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, 88, 14, name_color)
	var hp_text := health_text()
	draw_texture_rect(FRAME, Rect2(origin, SOURCE_SIZE * scale_factor), false)
	var ratio := health_ratio()
	if ratio > 0.0:
		# 裁切同一张完整纹理；每点生命占全条 1/max_health，不绘制分格。
		var destination := Rect2(origin + HEALTH_RECT.position * scale_factor, Vector2(HEALTH_RECT.size.x * ratio, HEALTH_RECT.size.y) * scale_factor)
		draw_texture_rect_region(FILL, destination, Rect2(Vector2.ZERO, Vector2(FILL.get_width() * ratio, FILL.get_height())))
	var text_center := origin + HEALTH_RECT.get_center() * scale_factor
	var text_origin := text_center + Vector2(-font.get_string_size(hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x * 0.5, 4.5)
	draw_string(font, text_origin + Vector2(0, 1), hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#3b2524"))
	draw_string(font, text_origin, hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fff0d4"))
	var weapon: Texture2D = member.get("weapon", null) as Texture2D
	if weapon != null:
		var slot := Rect2(origin + WEAPON_RECT.position * scale_factor, WEAPON_RECT.size * scale_factor)
		var icon_size := weapon.get_size() * minf(slot.size.x / weapon.get_width(), slot.size.y / weapon.get_height())
		draw_texture_rect(weapon, Rect2(slot.get_center() - icon_size * 0.5, icon_size), false)
