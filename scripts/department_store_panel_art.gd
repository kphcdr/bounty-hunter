class_name DepartmentStorePanelArt
extends Control

const COUNTER := preload("res://assets/department_store/department-store-sales-counter-stick-v1.png")
const DESIGN_SIZE := Vector2(1040, 600)
const FOOTER_RATIO := 2.0 / 5.0
const COUNTER_BAND := Rect2(0, 360, 1040, 240)
const COUNTER_SLOT := Rect2(624, 360, 416, 240)
const DIALOGUE_RECT := Rect2(38, 400, 548, 158)
const DIALOGUE_TAIL_POINTS := [Vector2(581, 442), Vector2(628, 443), Vector2(581, 466)]
const INK := Color("#24202b")
const PAPER := Color("#fff3d4")

func _init() -> void:
	size = DESIGN_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(0, 0, 0, 0.72)
	backing.set_corner_radius_all(18)
	draw_style_box(backing, Rect2(Vector2(7, 7), DESIGN_SIZE - Vector2(14, 14)))
	draw_line(Vector2(34, COUNTER_BAND.position.y), Vector2(1006, COUNTER_BAND.position.y), Color("#b58e5e88"), 1.0, true)
	_draw_counter(Rect2(664, 348, 336, 224))
	var bubble := StyleBoxFlat.new()
	bubble.bg_color = PAPER
	bubble.border_color = INK
	bubble.set_border_width_all(3)
	bubble.set_corner_radius_all(7)
	draw_style_box(bubble, DIALOGUE_RECT)
	# 仅一个朝右的三角凸起，斜向售货员；覆盖接缝且不绘制三角底边。
	var tail := PackedVector2Array(DIALOGUE_TAIL_POINTS)
	draw_colored_polygon(tail, PAPER)
	draw_polyline(tail, INK, 3.0, true)

func _draw_counter(rect: Rect2) -> void:
	# 沿用世界中售货台的现有分层方式，保留帽子、白脸与柜台，
	# 排除原图手臂内侧的白底，原始图片不作修改。
	var source_size := COUNTER.get_size()
	var parts: Array[Rect2] = [
		Rect2(385, 60, 275, 305),
		Rect2(885, 60, 275, 305),
		Rect2(0, 495, source_size.x, source_size.y - 495),
	]
	for source_rect in parts:
		var target := Rect2(rect.position + source_rect.position / source_size * rect.size, source_rect.size / source_size * rect.size)
		draw_texture_rect_region(COUNTER, target, source_rect)
	var factor := rect.size / source_size
	for center_x in [520.0, 1015.0]:
		var neck := rect.position + Vector2(center_x, 350) * factor
		var shoulder := rect.position + Vector2(center_x, 375) * factor
		var counter_edge := rect.position + Vector2(center_x, 505) * factor
		var line_width := maxf(1.4, 17.0 * factor.x)
		draw_line(neck, counter_edge, Color("#090909"), line_width, true)
		draw_polyline(PackedVector2Array([shoulder, rect.position + Vector2(center_x - 52, 420) * factor, rect.position + Vector2(center_x - 72, 505) * factor]), Color("#090909"), line_width, true)
		draw_polyline(PackedVector2Array([shoulder, rect.position + Vector2(center_x + 52, 420) * factor, rect.position + Vector2(center_x + 72, 505) * factor]), Color("#090909"), line_width, true)
