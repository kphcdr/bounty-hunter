class_name BountyHunterDeathPage
extends Control

signal presentation_finished
signal restart_requested

const FRAMES := preload("res://assets/player/death/player-death-frames-v1.tres")
const BLOOD := preload("res://assets/player/death/small-blood-pool-v1.png")
const OVERHEAD := preload("res://assets/player/death/player-dead-overhead-v1.tres")
const SOIL := preload("res://assets/wilderness/pale-soil-red-grass-floor-v3.png")
const STONE := preload("res://assets/environment/mist-city-stone-platform.png")

class GroundSurface extends Control:
	var texture: Texture2D
	var source := Rect2()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9c8778"))
		if texture == null:
			return
		for row in ceili(size.y / 224.0):
			for column in ceili(size.x / 224.0):
				# 取同一地面不同位置的纹理，避免同一颗石头整屏排成方阵。
				var patch := source
				var available := maxi(1, texture.get_width() - int(source.size.x) - 40)
				patch.position.x = 20 + (column * 337 + row * 521) % available
				draw_texture_rect_region(texture, Rect2(column * 224, row * 224, 224, 224), patch)
		# 降低地面杂线对比度，让人物、死因与按钮清楚可读。
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.83, 0.75, 0.68, 0.22))

var duration_scale := 1.0
var phase: StringName = &"waiting"
var snapshot: TextureRect
var ground: GroundSurface
var corpse_group: Node2D
var facing_root: Node2D
var corpse: AnimatedSprite2D
var overhead_corpse: Sprite2D
var blood: Sprite2D
var red_filter: ColorRect
var text_panel: Control
var title_label: Label
var cause_label: Label
var restart_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ui_theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	ui_theme.default_font = font
	theme = ui_theme
	snapshot = TextureRect.new()
	snapshot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	snapshot.stretch_mode = TextureRect.STRETCH_SCALE
	snapshot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(snapshot)
	ground = GroundSurface.new()
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.modulate.a = 0.0
	add_child(ground)
	corpse_group = Node2D.new()
	corpse_group.name = "BodyAndBlood"
	add_child(corpse_group)
	facing_root = Node2D.new()
	corpse_group.add_child(facing_root)
	blood = Sprite2D.new()
	blood.name = "SmallBloodPool"
	blood.texture = BLOOD
	blood.modulate.a = 0.0
	facing_root.add_child(blood)
	corpse = AnimatedSprite2D.new()
	corpse.name = "FallenPlayer"
	corpse.sprite_frames = FRAMES
	corpse.centered = false
	corpse.position = -Vector2(FRAMES.get_meta("corpse_center"))
	facing_root.add_child(corpse)
	overhead_corpse = Sprite2D.new()
	overhead_corpse.name = "OverheadPlayer"
	overhead_corpse.texture = OVERHEAD
	overhead_corpse.centered = false
	var normalized_scale := float(FRAMES.get_meta("corpse_width")) / OVERHEAD.get_width()
	overhead_corpse.scale = Vector2.ONE * normalized_scale
	overhead_corpse.position = -OVERHEAD.get_size() * normalized_scale * 0.5
	overhead_corpse.modulate.a = 0.0
	facing_root.add_child(overhead_corpse)
	red_filter = ColorRect.new()
	red_filter.color = Color(0.43, 0.015, 0.035, 0.0)
	red_filter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(red_filter)
	text_panel = Control.new()
	text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_panel.modulate.a = 0.0
	add_child(text_panel)
	title_label = _make_label("你死了", 64)
	cause_label = _make_label("", 26)
	restart_button = Button.new()
	restart_button.text = "重新玩过"
	restart_button.disabled = true
	restart_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	restart_button.add_theme_font_size_override("font_size", 24)
	restart_button.add_theme_color_override("font_color", Color("#f7e8d5"))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#6c3030") if state != "hover" else Color("#87403a")
		if state == "pressed":
			box.bg_color = Color("#4c2529")
		if state == "focus":
			box.bg_color = Color(0, 0, 0, 0)
		box.border_color = Color("#dfb28a") if state in ["hover", "focus"] else Color("#a97e69")
		box.set_border_width_all(2)
		box.set_corner_radius_all(7)
		restart_button.add_theme_stylebox_override(state, box)
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	text_panel.add_child(restart_button)
	resized.connect(_layout)
	_layout()

func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f9e6d2"))
	label.add_theme_color_override("font_shadow_color", Color("#3b2026"))
	label.add_theme_constant_override("shadow_offset_y", 3)
	label.add_theme_constant_override("shadow_offset_x", 0)
	text_panel.add_child(label)
	return label

func _layout() -> void:
	for full_rect in [snapshot, ground, red_filter, text_panel]:
		full_rect.position = Vector2.ZERO
		full_rect.size = size
	ground.queue_redraw()
	title_label.position = Vector2(0, size.y * 0.10)
	title_label.size = Vector2(size.x, 96)
	cause_label.position = Vector2(24, size.y * 0.25)
	cause_label.size = Vector2(maxf(0, size.x - 48), 58)
	cause_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	restart_button.size = Vector2(236, 62)
	restart_button.position = Vector2((size.x - restart_button.size.x) * 0.5, size.y * 0.76)
	if phase == &"ready":
		corpse_group.position = size * 0.5

func play_death(screen_feet: Vector2, facing: float, scene_snapshot: Texture2D, cause: String, wilderness: bool) -> void:
	phase = &"fall"
	snapshot.texture = scene_snapshot
	ground.texture = SOIL if wilderness else STONE
	ground.source = Rect2(640, 115, 140, 140) if wilderness else Rect2(620, 28, 120, 120)
	ground.queue_redraw()
	if scene_snapshot == null:
		ground.modulate.a = 1.0
	cause_label.text = "死因：%s" % cause
	var direction := -1.0 if facing < 0 else 1.0
	facing_root.scale.x = direction
	var center: Vector2 = FRAMES.get_meta("corpse_center")
	var anchor: Vector2 = FRAMES.get_meta("anchor")
	var initial_scale := 62.0 / float(FRAMES.get_meta("reference_height"))
	corpse_group.scale = Vector2.ONE * initial_scale
	corpse_group.position = screen_feet + (center - anchor) * Vector2(direction, 1.0) * initial_scale
	var head: Vector2 = FRAMES.get_meta("head_center")
	var head_width := float(FRAMES.get_meta("head_width"))
	blood.position = head - center + Vector2(head_width * 0.28, head_width * 0.40)
	# 倒地后流出正常大小的血泊，随遗体一起移动和放大。
	var pool_scale := Vector2(head_width * 1.4 / BLOOD.get_width(), head_width * 0.48 / BLOOD.get_height())
	blood.scale = pool_scale * 0.08
	corpse.speed_scale = 1.0 / maxf(0.01, duration_scale)
	show()
	corpse.play(&"fall")
	await corpse.animation_finished
	if not is_inside_tree():
		return
	phase = &"pool"
	var pool_tween := create_tween().set_parallel(true)
	pool_tween.tween_property(blood, "modulate:a", 1.0, 0.38 * duration_scale)
	pool_tween.tween_property(blood, "scale", pool_scale, 0.38 * duration_scale).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await pool_tween.finished
	phase = &"focus"
	var final_scale := minf(size.x * 0.30, 400.0) / float(FRAMES.get_meta("corpse_width"))
	var focus_tween := create_tween().set_parallel(true)
	focus_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	focus_tween.tween_property(corpse_group, "position", size * 0.5, 1.0 * duration_scale)
	focus_tween.tween_property(corpse_group, "scale", Vector2.ONE * final_scale, 1.0 * duration_scale)
	focus_tween.tween_property(ground, "modulate:a", 1.0, 1.0 * duration_scale)
	focus_tween.tween_property(red_filter, "color:a", 0.30, 1.0 * duration_scale)
	# 聚焦时转为用户确认的俯视构图，人物与血泊仍在同一个容器中。
	focus_tween.tween_property(corpse, "modulate:a", 0.0, 0.65 * duration_scale)
	focus_tween.tween_property(overhead_corpse, "modulate:a", 1.0, 0.65 * duration_scale)
	var overhead_scale := overhead_corpse.scale.x
	var overhead_head: Vector2 = OVERHEAD.get_meta("head_center")
	var overhead_head_width := float(OVERHEAD.get_meta("head_width"))
	var pool_position := (overhead_head - OVERHEAD.get_size() * 0.5 + Vector2(overhead_head_width * 0.4, overhead_head_width * 0.55)) * overhead_scale
	var overhead_pool_scale := Vector2(overhead_head_width * 1.25 / BLOOD.get_width(), overhead_head_width * 0.50 / BLOOD.get_height()) * overhead_scale
	focus_tween.tween_property(blood, "position", pool_position, 0.65 * duration_scale)
	focus_tween.tween_property(blood, "scale", overhead_pool_scale, 0.65 * duration_scale)
	await focus_tween.finished
	phase = &"reveal"
	var reveal_tween := create_tween()
	reveal_tween.tween_property(text_panel, "modulate:a", 1.0, 0.28 * duration_scale)
	await reveal_tween.finished
	phase = &"ready"
	restart_button.disabled = false
	restart_button.grab_focus()
	presentation_finished.emit()
