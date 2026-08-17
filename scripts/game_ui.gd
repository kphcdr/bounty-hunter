extends Control

signal room_purchase_requested(room_number: int, price: int)

const DAGGER := preload("res://assets/weapons/dagger-diagonal-2slot.png")
const BREAD := preload("res://assets/items/bread-2x1.png")
const CARD := preload("res://assets/items/room-card.png")
const COIN := preload("res://assets/currency/s-coin.png")
const MANAGER := preload("res://assets/inn/mist-city-lobby-manager-counter.png")
const STATUS_HUD := preload("res://assets/ui/player-status-hud.png")
const BACKPACK_ART := preload("res://assets/ui/backpack-with-dagger-mockup.png")
const INVENTORY_OPEN_SOUND := preload("res://Audio/SFX/inventory_rummaging_many_items_CC0_mix.ogg")
const ITEM_SELECT_SOUND := preload("res://Audio/SFX/inventory_item_select_CC0.mp3")
const EAT_SOUND := preload("res://Audio/SFX/eat_food_universal_v1.ogg")

var inventory_open := false
var trade_open := false
var trade_dialogue := ""
var hovered_room := -1
var notice := ""
var notice_time := 0.0
var dragged_item: StringName = &""
var dragged_grab_cell := Vector2i.ZERO
var drag_mouse_position := Vector2.ZERO
var selected_item: StringName = &""
var inventory_audio: AudioStreamPlayer
var select_audio: AudioStreamPlayer
var eat_audio: AudioStreamPlayer
var visual_rotations: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	GameState.changed.connect(queue_redraw)
	GameState.notice_requested.connect(show_notice)
	inventory_audio = make_audio_player(INVENTORY_OPEN_SOUND, -10.0)
	select_audio = make_audio_player(ITEM_SELECT_SOUND, -7.0)
	eat_audio = make_audio_player(EAT_SOUND, -5.0)

func make_audio_player(stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = volume
	add_child(audio)
	return audio

func _process(delta: float) -> void:
	if notice_time > 0.0:
		notice_time -= delta
		if notice_time <= 0.0:
			notice = ""
			queue_redraw()
	for item in GameState.items:
		var target := deg_to_rad(float(item.get("rotation", 0)))
		var current := float(visual_rotations.get(item.id, target))
		var next := lerp_angle(current, target, minf(1.0, delta * 12.0))
		visual_rotations[item.id] = next
		if absf(angle_difference(next, target)) > 0.01:
			queue_redraw()

func _input(event: InputEvent) -> void:
	# 方向键可能先被 Control 的 UI 导航吃掉，因此旋转必须在优先输入阶段处理。
	if not inventory_open or selected_item.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var direction := 0
		if event.keycode == KEY_LEFT or event.physical_keycode == KEY_LEFT:
			direction = -1
		elif event.keycode == KEY_RIGHT or event.physical_keycode == KEY_RIGHT:
			direction = 1
		if direction != 0:
			if GameState.rotate_item(selected_item, direction):
				select_audio.play()
			else:
				show_notice("旁边有物品，无法旋转")
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		close_panels()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("inventory"):
		toggle_inventory()
		get_viewport().set_input_as_handled()
	if inventory_open and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and (inventory_rotate_left_rect().has_point(event.position) or inventory_rotate_right_rect().has_point(event.position)) and not selected_item.is_empty():
			var button_direction := -1 if inventory_rotate_left_rect().has_point(event.position) else 1
			GameState.rotate_item(selected_item, button_direction)
			select_audio.play()
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		var cell := inventory_cell_at(event.position)
		if event.pressed:
			dragged_item = item_at_cell(cell)
			selected_item = dragged_item
			if not dragged_item.is_empty():
				var item: Dictionary = GameState.items.filter(func(entry): return entry.id == dragged_item).front()
				dragged_grab_cell = cell - item.origin
				drag_mouse_position = event.position
				select_audio.play()
				inventory_audio.play()
			if event.double_click and not dragged_item.is_empty():
				if GameState.consume_bread(dragged_item):
					eat_audio.play()
		else:
			if not dragged_item.is_empty() and cell.x >= 0:
				if not GameState.move_item(dragged_item, cell - dragged_grab_cell):
					show_notice("这里放不下")
				else:
					select_audio.play()
			dragged_item = &""
			inventory_audio.stop()
		queue_redraw()
	if inventory_open and event is InputEventMouseMotion and not dragged_item.is_empty():
		drag_mouse_position = event.position
		queue_redraw()
	if trade_open and event is InputEventMouseMotion:
		var next_hovered := trade_room_at(event.position)
		if next_hovered != hovered_room:
			hovered_room = next_hovered
			queue_redraw()
	if trade_open and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if trade_close_rect().has_point(event.position):
			close_trade()
			get_viewport().set_input_as_handled()
			return
		var room_number := trade_room_at(event.position)
		if room_number > 0:
			var price := 50 if room_number >= 9 else 25
			room_purchase_requested.emit(room_number, price)
			get_viewport().set_input_as_handled()

func show_notice(text: String) -> void:
	notice = text
	notice_time = 2.4
	queue_redraw()

func open_trade() -> void:
	trade_open = true
	inventory_open = false
	hovered_room = -1
	trade_dialogue = "欢迎光临迷雾酒店。\n请挑一间喜欢的房间吧。"
	# 购买房卡界面不播放背包翻找声。
	inventory_audio.stop()
	queue_redraw()

func close_trade(say_farewell := true) -> void:
	if not trade_open:
		return
	trade_open = false
	hovered_room = -1
	if say_farewell:
		show_notice("经理：下次再来买房。")
	queue_redraw()

func on_room_purchase_result(room_number: int, purchased: bool) -> void:
	if purchased:
		trade_dialogue = "谢谢你购买我们家的\n%02d 号房间。" % room_number
	elif GameState.can_open(StringName("room_%02d" % room_number)):
		trade_dialogue = "这间房已经登记在您名下了。\n房卡就在背包里。"
	elif GameState.currency < (50 if room_number >= 9 else 25):
		trade_dialogue = "您的S币暂时不够。\n攒够以后再来看看吧。"
	else:
		trade_dialogue = "背包里没有空位了。\n整理出一格再来办理吧。"
	queue_redraw()

func toggle_inventory() -> void:
	var was_trading := trade_open
	inventory_open = not inventory_open
	trade_open = false
	hovered_room = -1
	if was_trading:
		show_notice("经理：下次再来买房。")
	if inventory_open:
		inventory_audio.stop()
	else:
		inventory_audio.stop()
	queue_redraw()

func close_panels() -> void:
	if trade_open:
		close_trade()
	inventory_open = false
	inventory_audio.stop()
	queue_redraw()

func _draw() -> void:
	draw_hud()
	if not notice.is_empty():
		draw_rect(Rect2(430, 76, 420, 48), Color(0.04, 0.035, 0.03, 0.92))
		draw_string(ThemeDB.fallback_font, Vector2(430, 107), notice, HORIZONTAL_ALIGNMENT_CENTER, 420, 20, Color.WHITE)
	if inventory_open:
		draw_inventory()
	if trade_open:
		draw_trade()

func draw_hud() -> void:
	var player_node: Node2D = get_node("../../Player")
	var player_screen_y := (get_viewport().get_canvas_transform() * player_node.global_position).y
	var hud_y := 8.0 if player_screen_y > 360.0 else 638.0
	var hud_rect := Rect2(430, hud_y, 420, 77)
	draw_texture_rect(STATUS_HUD, hud_rect, false)
	var scale_x := hud_rect.size.x / float(STATUS_HUD.get_width())
	var scale_y := hud_rect.size.y / float(STATUS_HUD.get_height())

	# 原画中的彩色区域保留纹理，只遮住右侧损失的部分，因此数值变化时仍是手绘条。
	var health_track := Rect2(
		hud_rect.position + Vector2(72.0 * scale_x, 65.0 * scale_y),
		Vector2(932.0 * scale_x, 82.0 * scale_y)
	)
	var health_ratio := clampf(float(GameState.health) / GameState.MAX_HEALTH, 0.0, 1.0)
	if health_ratio < 1.0:
		draw_rect(Rect2(
			health_track.position + Vector2(health_track.size.x * health_ratio, 0),
			Vector2(health_track.size.x * (1.0 - health_ratio), health_track.size.y)
		), Color(0.045, 0.032, 0.025, 0.96))

	var hunger_track := Rect2(
		hud_rect.position + Vector2(72.0 * scale_x, 196.0 * scale_y),
		Vector2(817.0 * scale_x, 78.0 * scale_y)
	)
	var hunger_ratio := clampf(float(GameState.hunger) / GameState.MAX_HUNGER, 0.0, 1.0)
	if hunger_ratio < 1.0:
		draw_rect(Rect2(
			hunger_track.position + Vector2(hunger_track.size.x * hunger_ratio, 0),
			Vector2(hunger_track.size.x * (1.0 - hunger_ratio), hunger_track.size.y)
		), Color(0.045, 0.032, 0.025, 0.96))

	# 三颗子弹是弹药图标，右侧数字才是实际持有数量；当前尚未接入枪械所以显示 0。
	draw_string(ThemeDB.fallback_font, hud_rect.position + Vector2(1600.0 * scale_x, 265.0 * scale_y), "0", HORIZONTAL_ALIGNMENT_CENTER, 38, 18, Color("#f0cf85"))
	var currency_rect := Rect2(866, hud_y + 19, 142, 42)
	draw_rect(currency_rect, Color(0.05, 0.04, 0.03, 0.9))
	draw_rect(currency_rect, Color("#8d7044"), false, 2.0)
	draw_texture_rect(COIN, Rect2(currency_rect.position + Vector2(12, 7), Vector2(28, 28)), false)
	draw_string(ThemeDB.fallback_font, currency_rect.position + Vector2(48, 30), str(GameState.currency), HORIZONTAL_ALIGNMENT_LEFT, 78, 19, Color("#f0d88c"))

func draw_inventory() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.025, 0.022, 0.018, 0.64))
	var panel := Rect2(205, 115, 870, 470)
	# 接入“美丽的建模2”的皮革背包原画，并保持现有横向背包比例。
	draw_texture_rect(BACKPACK_ART, panel, false)
	# 遮住原画里仅供示意的烘焙物品和格线，避免与真实交互层重叠；皮革外框保留。
	draw_rect(Rect2(240, 194, 405, 276), Color(0.12, 0.085, 0.052, 0.96))
	draw_rect(Rect2(672, 194, 325, 276), Color(0.105, 0.07, 0.043, 0.94))
	draw_string(ThemeDB.fallback_font, Vector2(865, 163), "6 × 4 · 24 格", HORIZONTAL_ALIGNMENT_RIGHT, 160, 16, Color("#3a2919"))

	var origin := inventory_origin()
	var size := 62.0
	for y in GameState.INVENTORY_ROWS:
		for x in GameState.INVENTORY_COLUMNS:
			var rect := Rect2(origin + Vector2(x, y) * size, Vector2(57, 57))
			draw_rect(rect, Color("#27231d"))
			draw_rect(rect, Color("#756a55"), false, 2.0)
	for item in GameState.items:
		for offset in item.cells:
			var cell_rect := Rect2(origin + Vector2(item.origin + offset) * size, Vector2(57, 57))
			draw_rect(cell_rect, Color("#5b4b36"), false, 3.0)
		var item_pos: Vector2 = origin + Vector2(item.origin) * size
		if item.id == dragged_item:
			item_pos = drag_mouse_position - Vector2(dragged_grab_cell) * size - Vector2(28.5, 28.5)
		match item.kind:
			&"dagger": draw_rotating_item(DAGGER, item_pos, Vector2(119, 119), float(visual_rotations.get(item.id, 0.0)))
			&"bread": draw_rotating_item(BREAD, item_pos, Vector2(119, 57), float(visual_rotations.get(item.id, 0.0)))
			&"card": draw_texture_rect(CARD, Rect2(item_pos + Vector2(5, 5), Vector2(47, 47)), false)

	draw_rect(Rect2(652, 204, 1, 270), Color(0.62, 0.51, 0.34, 0.34))
	draw_string(ThemeDB.fallback_font, Vector2(700, 228), "玩家状态", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f1e5cc"))
	draw_string(ThemeDB.fallback_font, Vector2(700, 268), "血量  %d / %d" % [GameState.health, GameState.MAX_HEALTH], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#d8c6a4"))
	draw_rect(Rect2(700, 281, 285, 14), Color("#271817"))
	draw_rect(Rect2(700, 281, 285.0 * GameState.health / GameState.MAX_HEALTH, 14), Color("#9b302d"))
	draw_string(ThemeDB.fallback_font, Vector2(700, 331), "饥饿  %d / %d" % [GameState.hunger, GameState.MAX_HUNGER], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#d8c6a4"))
	draw_rect(Rect2(700, 344, 285, 14), Color("#271f13"))
	draw_rect(Rect2(700, 344, 285.0 * GameState.hunger / GameState.MAX_HUNGER, 14), Color("#d49035"))
	draw_texture_rect(COIN, Rect2(700, 378, 30, 30), false)
	draw_string(ThemeDB.fallback_font, Vector2(740, 402), "%d S币" % GameState.currency, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#efd188"))

	var selected_name := "尚未选择物品"
	for item in GameState.items:
		if item.id == selected_item:
			selected_name = String(item.name)
			break
	draw_string(ThemeDB.fallback_font, Vector2(700, 442), selected_name, HORIZONTAL_ALIGNMENT_LEFT, 285, 16, Color("#d8c6a4"))
	var left_rect := inventory_rotate_left_rect()
	var right_rect := inventory_rotate_right_rect()
	var control_fill := Color("#3c3428") if not selected_item.is_empty() else Color("#27231d")
	var control_text := Color("#f1e5cc") if not selected_item.is_empty() else Color("#6f675a")
	draw_rect(left_rect, control_fill)
	draw_rect(left_rect, Color("#a58f65"), false, 2.0)
	draw_string(ThemeDB.fallback_font, left_rect.position + Vector2(0, 30), "←", HORIZONTAL_ALIGNMENT_CENTER, left_rect.size.x, 24, control_text)
	draw_rect(right_rect, control_fill)
	draw_rect(right_rect, Color("#a58f65"), false, 2.0)
	draw_string(ThemeDB.fallback_font, right_rect.position + Vector2(0, 30), "→", HORIZONTAL_ALIGNMENT_CENTER, right_rect.size.x, 24, control_text)
	draw_string(ThemeDB.fallback_font, Vector2(824, 476), "旋转物品", HORIZONTAL_ALIGNMENT_LEFT, 145, 13, Color("#90826d"))

	draw_rect(Rect2(250, 497, 775, 1), Color(0.62, 0.51, 0.34, 0.34))
	draw_string(ThemeDB.fallback_font, Vector2(250, 538), "拖动物品 · 双击食用 · 方向键旋转", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#9f9077"))
	draw_string(ThemeDB.fallback_font, Vector2(880, 538), "E / ESC 关闭", HORIZONTAL_ALIGNMENT_RIGHT, 145, 14, Color("#9f9077"))

func draw_rotating_item(texture: Texture2D, item_pos: Vector2, item_size: Vector2, angle: float) -> void:
	var center := item_pos + Vector2(59.5, 59.5)
	draw_set_transform(center, angle)
	draw_texture_rect(texture, Rect2(-item_size / 2.0, item_size), false)
	draw_set_transform(Vector2.ZERO, 0.0)

func draw_trade() -> void:
	# 深色遮罩把注意力收拢到前台，暖木色与酒店资产保持同一套手绘质感。
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.025, 0.022, 0.018, 0.76))
	var panel := Rect2(145, 32, 990, 656)
	draw_rect(panel, Color("#15130f"))
	draw_rect(Rect2(panel.position + Vector2(7, 7), panel.size - Vector2(14, 14)), Color("#201b14"), false, 2.0)
	draw_rect(panel, Color("#c39a52"), false, 3.0)
	draw_rect(Rect2(164, 50, 952, 284), Color("#0f110f"))
	draw_rect(Rect2(164, 50, 952, 284), Color(0.55, 0.43, 0.25, 0.46), false, 2.0)

	draw_string(ThemeDB.fallback_font, Vector2(190, 82), "迷雾酒店前台", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#f3dfb5"))
	draw_string(ThemeDB.fallback_font, Vector2(191, 106), "房间登记 · 永久房卡", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#a88750"))
	draw_texture_rect(MANAGER, Rect2(395, 64, 455, 254), false)

	var bubble := Rect2(765, 91, 315, 112)
	draw_rect(bubble, Color("#efe0bd"))
	draw_rect(bubble, Color("#332719"), false, 3.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(765, 161), Vector2(741, 178), Vector2(765, 181)
	]), Color("#efe0bd"))
	draw_polyline(PackedVector2Array([
		Vector2(765, 161), Vector2(741, 178), Vector2(765, 181)
	]), Color("#332719"), 3.0)
	var dialogue_lines := trade_dialogue.split("\n")
	for line_index in dialogue_lines.size():
		draw_string(ThemeDB.fallback_font, Vector2(bubble.position.x + 14, bubble.position.y + 39 + line_index * 30), dialogue_lines[line_index], HORIZONTAL_ALIGNMENT_CENTER, bubble.size.x - 28, 18, Color("#342719"))

	draw_string(ThemeDB.fallback_font, Vector2(190, 363), "可购买的房间", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#e7d4aa"))
	draw_string(ThemeDB.fallback_font, Vector2(890, 361), "单击房卡即可购买", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#8f816b"))
	for room_index in 10:
		var number := 10 - room_index
		draw_trade_room_button(room_index, number)

	draw_rect(Rect2(182, 605, 916, 1), Color(0.66, 0.51, 0.29, 0.35))
	draw_string(ThemeDB.fallback_font, Vector2(198, 648), "持有", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#9e9078"))
	draw_texture_rect(COIN, Rect2(246, 620, 32, 32), false)
	draw_string(ThemeDB.fallback_font, Vector2(285, 648), str(GameState.currency), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f1cf78"))
	draw_string(ThemeDB.fallback_font, Vector2(812, 648), "ESC 离开前台", HORIZONTAL_ALIGNMENT_RIGHT, 270, 14, Color("#9e9078"))

	var close_rect := trade_close_rect()
	draw_rect(close_rect, Color("#2c261e"))
	draw_rect(close_rect, Color("#796649"), false, 1.0)
	draw_string(ThemeDB.fallback_font, close_rect.position + Vector2(0, 25), "×", HORIZONTAL_ALIGNMENT_CENTER, close_rect.size.x, 23, Color("#d8c39a"))

func draw_trade_room_button(room_index: int, room_number: int) -> void:
	var rect := trade_room_rect(room_index)
	var owned := GameState.can_open(StringName("room_%02d" % room_number))
	var hovered := hovered_room == room_number and not owned
	var fill := Color("#263127") if owned else (Color("#423827") if hovered else Color("#30291f"))
	var border := Color("#71846b") if owned else (Color("#d3a554") if hovered else Color("#705d40"))
	draw_rect(rect, fill)
	draw_rect(rect, border, false, 2.0 if not hovered else 3.0)
	draw_texture_rect(CARD, Rect2(rect.position + Vector2(9, 12), Vector2(72, 36)), false)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(83, 31), "%02d号房" % room_number, HORIZONTAL_ALIGNMENT_LEFT, 67, 16, Color("#f0dfbd"))
	if owned:
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(84, 66), "已拥有", HORIZONTAL_ALIGNMENT_LEFT, 67, 13, Color("#a8c19e"))
	else:
		var price := 50 if room_number >= 9 else 25
		draw_texture_rect(COIN, Rect2(rect.position + Vector2(84, 51), Vector2(19, 19)), false)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(107, 67), str(price), HORIZONTAL_ALIGNMENT_LEFT, 40, 14, Color("#e8bd63"))

func trade_room_rect(room_index: int) -> Rect2:
	var column := room_index % 5
	var row := floori(float(room_index) / 5.0)
	return Rect2(200 + column * 172, 382 + row * 105, 160, 92)

func trade_room_at(point: Vector2) -> int:
	for room_index in 10:
		if trade_room_rect(room_index).has_point(point):
			return 10 - room_index
	return -1

func trade_close_rect() -> Rect2:
	return Rect2(1081, 50, 34, 34)

func inventory_cell_at(point: Vector2) -> Vector2i:
	var local := point - inventory_origin()
	var cell := Vector2i(floori(local.x / 62.0), floori(local.y / 62.0))
	if cell.x < 0 or cell.y < 0 or cell.x >= GameState.INVENTORY_COLUMNS or cell.y >= GameState.INVENTORY_ROWS:
		return Vector2i(-1, -1)
	return cell

func inventory_origin() -> Vector2:
	return Vector2(250, 210)

func inventory_rotate_left_rect() -> Rect2:
	return Rect2(700, 453, 52, 42)

func inventory_rotate_right_rect() -> Rect2:
	return Rect2(764, 453, 52, 42)

func item_at_cell(cell: Vector2i) -> StringName:
	for item in GameState.items:
		for offset in item.cells:
			if item.origin + offset == cell:
				return item.id
	return &""
