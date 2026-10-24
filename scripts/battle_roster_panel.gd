class_name BattleRosterPanel
extends Control

const ROW_SCRIPT := preload("res://scripts/battle_status_row.gd")
const ROW_HEIGHT := 60.0
const PANEL_SIZE := Vector2(416, 244)
const VIEW_ORIGIN := Vector2(16, 34)
const VIEW_SIZE := Vector2(384, 180)

var members: Array[Dictionary] = []
var rows: Array[BattleStatusRow] = []
var pinned_row: BattleStatusRow
var viewport_control: Control
var content: Control
var toggle_button: Button
var title_label: Label
var expanded := false
var scroll_offset := 0.0
var dragging := false
var last_drag_position := Vector2.ZERO
var touch_points: Dictionary = {}
var touch_center := Vector2.ZERO
var player_id := ""
var team_title := ""
var tint := Color.WHITE

func _ready() -> void:
	size = PANEL_SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS
	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#34323be8")
	box.border_color = Color("#20222d")
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	background.add_theme_stylebox_override("panel", box)
	add_child(background)
	title_label = Label.new()
	title_label.position = Vector2(18, 6)
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", tint)
	add_child(title_label)
	viewport_control = Control.new()
	viewport_control.clip_contents = true
	viewport_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_control)
	content = Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewport_control.add_child(content)
	toggle_button = Button.new()
	toggle_button.position = Vector2(16, 214)
	toggle_button.size = Vector2(384, 24)
	toggle_button.add_theme_font_size_override("font_size", 12)
	toggle_button.pressed.connect(func() -> void: set_expanded(not expanded))
	add_child(toggle_button)
	_rebuild()

func set_team(data: Array[Dictionary], local_player_id: String = "") -> void:
	player_id = local_player_id
	members = data.duplicate(true)
	# 本人用稳定 id 置顶，不按姓名、血量、加入顺序排序。
	if not player_id.is_empty():
		for index in range(members.size()):
			if str(members[index].get("id", "")) == player_id:
				var own_member: Dictionary = members.pop_at(index)
				members.push_front(own_member)
				break
	expanded = false
	scroll_offset = 0.0
	if is_node_ready():
		_rebuild()

func _rebuild() -> void:
	for row in rows:
		row.get_parent().remove_child(row)
		row.queue_free()
	rows.clear()
	if is_instance_valid(pinned_row):
		remove_child(pinned_row)
		pinned_row.queue_free()
	pinned_row = null
	var has_pinned := not members.is_empty() and not player_id.is_empty() and str(members[0].get("id", "")) == player_id
	if has_pinned:
		pinned_row = ROW_SCRIPT.new()
		pinned_row.position = VIEW_ORIGIN
		pinned_row.set_member(members[0])
		add_child(pinned_row)
	var start_index := 1 if has_pinned else 0
	var pinned_height := ROW_HEIGHT if has_pinned else 0.0
	viewport_control.position = VIEW_ORIGIN + Vector2(0, pinned_height)
	viewport_control.size = VIEW_SIZE - Vector2(0, pinned_height)
	for index in range(start_index, members.size()):
		var row := ROW_SCRIPT.new() as BattleStatusRow
		row.position = Vector2(0, (index - start_index) * ROW_HEIGHT)
		row.set_member(members[index])
		content.add_child(row)
		rows.append(row)
	title_label.text = "%s  ·  %d 人" % [team_title, members.size()]
	set_expanded(expanded)

func update_member(id: String, health: int) -> void:
	for member in members:
		if str(member.get("id", "")) == id:
			member["health"] = clampi(health, 0, int(member.get("max_health", 0)))
	for row in rows:
		if str(row.member.get("id", "")) == id:
			row.set_member(_member_for(id))
	if is_instance_valid(pinned_row) and str(pinned_row.member.get("id", "")) == id:
		pinned_row.set_member(_member_for(id))

func remove_member(id: String) -> void:
	for index in range(members.size()):
		if str(members[index].get("id", "")) == id:
			members.remove_at(index)
			_rebuild()
			return

func _member_for(id: String) -> Dictionary:
	for member in members:
		if str(member.get("id", "")) == id:
			return member
	return {}

func set_expanded(value: bool) -> void:
	expanded = value and members.size() > 3
	dragging = false
	touch_points.clear()
	var shown_scrolling_rows := 2 if is_instance_valid(pinned_row) else 3
	for index in range(rows.size()):
		rows[index].visible = expanded or index < shown_scrolling_rows
	content.size = Vector2(VIEW_SIZE.x, rows.size() * ROW_HEIGHT if expanded else minf(rows.size(), shown_scrolling_rows) * ROW_HEIGHT)
	toggle_button.visible = members.size() > 3
	toggle_button.text = "收起成员  ▲" if expanded else "展开其余 %d 名成员  ▼" % maxi(0, members.size() - 3)
	scroll_to(scroll_offset if expanded else 0.0)
	queue_redraw()

func maximum_scroll() -> float:
	if not expanded:
		return 0.0
	return maxf(0.0, content.size.y - viewport_control.size.y)

func scroll_to(value: float) -> void:
	scroll_offset = clampf(value, 0.0, maximum_scroll())
	# 同一事件直接提交浮点位置，拖动期间没有 Tween 或插值追赶。
	content.position.y = -scroll_offset
	queue_redraw()

func _inside_scroll(local_position: Vector2) -> bool:
	return Rect2(viewport_control.position, viewport_control.size).has_point(local_position)

func _touch_centroid() -> Vector2:
	var center := Vector2.ZERO
	for position_value in touch_points.values():
		center += position_value as Vector2
	return center / float(touch_points.size())

func _input(event: InputEvent) -> void:
	if not expanded or not is_visible_in_tree():
		return
	var local_event := make_input_local(event)
	var handled := false
	if local_event is InputEventMouseButton:
		var mouse_event := local_event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed and _inside_scroll(mouse_event.position):
				dragging = true
				last_drag_position = mouse_event.position
				handled = true
			elif not mouse_event.pressed and dragging:
				dragging = false
				handled = true
		elif mouse_event.pressed and _inside_scroll(mouse_event.position):
			var direction := 0.0
			if mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				direction = 1.0
			elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
				direction = -1.0
			if direction != 0.0:
				# 保留高精度触控板 factor 的小数，不截成固定一行。
				scroll_to(scroll_offset + direction * (mouse_event.factor if mouse_event.factor > 0.0 else 1.0) * 32.0)
				handled = true
	elif local_event is InputEventMouseMotion and dragging:
		var motion := local_event as InputEventMouseMotion
		scroll_to(scroll_offset - (motion.position.y - last_drag_position.y))
		last_drag_position = motion.position
		handled = true
	elif local_event is InputEventPanGesture:
		var pan := local_event as InputEventPanGesture
		if _inside_scroll(pan.position):
			scroll_to(scroll_offset + pan.delta.y * 16.0)
			handled = true
	elif local_event is InputEventScreenTouch:
		var touch := local_event as InputEventScreenTouch
		if touch.pressed and touch_points.size() < 2 and _inside_scroll(touch.position):
			touch_points[touch.index] = touch.position
		elif not touch.pressed:
			touch_points.erase(touch.index)
		if not touch_points.is_empty():
			touch_center = _touch_centroid()
		handled = touch_points.size() == 2
	elif local_event is InputEventScreenDrag:
		var touch_drag := local_event as InputEventScreenDrag
		if touch_points.has(touch_drag.index):
			touch_points[touch_drag.index] = touch_drag.position
			if touch_points.size() == 2:
				var new_center := _touch_centroid()
				scroll_to(scroll_offset - (new_center.y - touch_center.y))
				touch_center = new_center
				handled = true
	if handled:
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		dragging = false
		touch_points.clear()

func _draw() -> void:
	if not expanded or maximum_scroll() <= 0.0:
		return
	var track := Rect2(402, viewport_control.position.y, 3, viewport_control.size.y)
	draw_style_box(_scroll_box(Color("#767074")), track)
	var thumb_height := maxf(24.0, track.size.y * viewport_control.size.y / content.size.y)
	var thumb_y := track.position.y + (track.size.y - thumb_height) * scroll_offset / maximum_scroll()
	draw_style_box(_scroll_box(Color("#d9bd8b")), Rect2(track.position.x, thumb_y, 3, thumb_height))

func _scroll_box(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(2)
	return box
