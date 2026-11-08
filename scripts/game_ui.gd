extends Control

signal room_purchase_requested(room_number: int, price: int)

const DAGGER := preload("res://assets/weapons/dagger-diagonal-2slot.png")
const BREAD := preload("res://assets/items/bread-2x1.png")
const GUN := preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png")
const WeaponArt := preload("res://scripts/combat_weapon_art.gd")
const CARD := preload("res://assets/items/room-card.png")
const GIANT_BURGER := preload("res://assets/items/super-invincible-giant-burger-v2.png")
const HALF_GIANT_BURGER := preload("res://assets/items/super-invincible-giant-burger-half-eaten.png")
const AMMO_BOX := preload("res://assets/items/ammo-box-three-bullets.png")
const COIN := preload("res://assets/currency/s-coin.png")
const MANAGER := preload("res://assets/inn/mist-city-lobby-manager-counter.png")
const STATUS_HUD := preload("res://assets/ui/player-status-hud.png")
const INVENTORY_OPEN_SOUND := preload("res://Audio/SFX/inventory_rummaging_many_items_CC0_mix.ogg")
const ITEM_SELECT_SOUND := preload("res://Audio/SFX/inventory_item_select_CC0.mp3")
const EAT_SOUND := preload("res://Audio/SFX/eat_food_universal_v1.ogg")
const PURCHASE_SUCCESS_SOUND := preload("res://Audio/SFX/purchase_success_coins_v1.ogg")
const INVENTORY_ORIGIN := Vector2(200, 190)
const INVENTORY_CELL_SIZE := 75.0
const INVENTORY_CELL_DRAW_SIZE := 70.0

var inventory_open := false
var trade_open := false
var trade_dialogue := ""
var hovered_room := -1
var notice := ""
var notice_time := 0.0
var notice_layer: CanvasLayer
var notice_panel: Panel
var notice_label: Label
var dragged_item: StringName = &""
var dragged_grab_cell := Vector2i.ZERO
var drag_mouse_position := Vector2.ZERO
var selected_item: StringName = &""
var inventory_audio: AudioStreamPlayer
var select_audio: AudioStreamPlayer
var eat_audio: AudioStreamPlayer
var purchase_audio: AudioStreamPlayer
var visual_rotations: Dictionary = {}
var inventory_pose_texture: Texture2D
var inventory_pose_region := Rect2()
var inventory_pose_flip_h := false
var staff_inventory_texture: AtlasTexture

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	build_notice_overlay()
	# 素材两侧有很宽的近透明留白，按杖身范围显示才不会被压成一格高。
	staff_inventory_texture = AtlasTexture.new()
	staff_inventory_texture.atlas = WeaponArt.texture_for(&"earthquake_staff")
	staff_inventory_texture.region = Rect2(384, 16, 264, 1512)
	GameState.changed.connect(queue_redraw)
	GameState.notice_requested.connect(show_notice)
	GameState.purchase_succeeded.connect(play_purchase_success_sound)
	inventory_audio = make_audio_player(INVENTORY_OPEN_SOUND, -10.0)
	select_audio = make_audio_player(ITEM_SELECT_SOUND, -7.0)
	eat_audio = make_audio_player(EAT_SOUND, -5.0)
	purchase_audio = make_audio_player(PURCHASE_SUCCESS_SOUND, -1.5)

func make_audio_player(stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = volume
	add_child(audio)
	return audio

func play_purchase_success_sound(_item_name: String = "") -> void:
	purchase_audio.stop()
	purchase_audio.play()

func _process(delta: float) -> void:
	if notice_time > 0.0:
		notice_time -= delta
		if notice_time <= 0.0:
			notice = ""
			notice_panel.hide()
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
		var cell := inventory_cell_at(event.position)
		if event.pressed:
			dragged_item = item_at_cell(cell)
			selected_item = dragged_item
			if not dragged_item.is_empty():
				var item: Dictionary = GameState.items.filter(func(entry): return entry.id == dragged_item).front()
				if event.double_click and item.kind in [&"bread", &"giant_burger"]:
					# 食用与拖拽分开；满饱时不会假装吃掉、开始拖动或播放食用音效。
					dragged_item = &""
					inventory_audio.stop()
					if GameState.consume_food(item.id):
						eat_audio.play()
					queue_redraw()
					get_viewport().set_input_as_handled()
					return
				dragged_grab_cell = cell - item.origin
				drag_mouse_position = event.position
				select_audio.play()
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
		if not inventory_audio.playing:
			inventory_audio.play()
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
	notice_label.text = text
	notice_panel.visible = not text.is_empty()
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
		capture_inventory_player_pose()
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
	if inventory_open:
		draw_inventory()
	if trade_open:
		draw_trade()

func build_notice_overlay() -> void:
	notice_layer = CanvasLayer.new()
	notice_layer.layer = 100
	notice_layer.name = "NoticeOverlay"
	add_child(notice_layer)
	notice_panel = Panel.new()
	notice_panel.position = Vector2(430, 76)
	notice_panel.size = Vector2(420, 48)
	notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.04, 0.035, 0.03, 0.92)
	notice_panel.add_theme_stylebox_override("panel", background)
	notice_layer.add_child(notice_panel)
	notice_label = Label.new()
	notice_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice_label.add_theme_font_size_override("font_size", 20)
	notice_label.add_theme_color_override("font_color", Color.WHITE)
	notice_panel.add_child(notice_label)
	notice_panel.hide()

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

	# 子弹和货币一样只记录数量，不占用背包格子。
	draw_string(ThemeDB.fallback_font, hud_rect.position + Vector2(1600.0 * scale_x, 265.0 * scale_y), str(GameState.ammo), HORIZONTAL_ALIGNMENT_CENTER, 38, 18, Color("#f0cf85"))
	var currency_rect := Rect2(866, hud_y + 19, 142, 42)
	draw_rect(currency_rect, Color(0.05, 0.04, 0.03, 0.9))
	draw_rect(currency_rect, Color("#8d7044"), false, 2.0)
	draw_texture_rect(COIN, Rect2(currency_rect.position + Vector2(12, 7), Vector2(28, 28)), false)
	draw_string(ThemeDB.fallback_font, currency_rect.position + Vector2(48, 30), str(GameState.currency), HORIZONTAL_ALIGNMENT_LEFT, 78, 19, Color("#f0d88c"))

func draw_inventory() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.025, 0.022, 0.018, 0.64))
	var panel := Rect2(130, 45, 1020, 620)
	# 背包只保留一层完整的功能面板，避免旧皮包原画和前景界面叠成两个背包。
	draw_rect(panel, Color("#3b2819"))
	draw_rect(panel, Color("#b08452"), false, 3.0)
	draw_rect(Rect2(panel.position + Vector2(9, 9), panel.size - Vector2(18, 18)), Color("#755235"), false, 2.0)
	draw_rect(Rect2(151, 65, 978, 70), Color("#69472b"))
	draw_rect(Rect2(151, 65, 978, 70), Color("#92704a"), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(180, 112), "背包", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#f0ddba"))
	draw_string(ThemeDB.fallback_font, Vector2(276, 108), "物品与状态", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#c8ad82"))
	draw_rect(Rect2(185, 158, 480, 342), Color("#5b3b22"))
	draw_rect(Rect2(185, 158, 480, 342), Color("#2c1b10"), false, 3.0)
	draw_rect(Rect2(682, 150, 418, 350), Color(0.10, 0.065, 0.038, 0.94))
	draw_rect(Rect2(682, 150, 418, 350), Color("#8e6a42"), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(200, 181), "储物区", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#d8c6a4"))

	var origin := inventory_origin()
	for y in GameState.INVENTORY_ROWS:
		for x in GameState.INVENTORY_COLUMNS:
			var rect := Rect2(origin + Vector2(x, y) * INVENTORY_CELL_SIZE, Vector2.ONE * INVENTORY_CELL_DRAW_SIZE)
			draw_rect(rect, Color("#2f251b"))
			draw_rect(rect, Color("#9a7650"), false, 2.0)
	for item in GameState.items:
		for offset in item.cells:
			var cell_rect := Rect2(origin + Vector2(item.origin + offset) * INVENTORY_CELL_SIZE, Vector2.ONE * INVENTORY_CELL_DRAW_SIZE)
			draw_rect(cell_rect, Color("#d0a267"), false, 3.0)
		var item_pos: Vector2 = origin + Vector2(item.origin) * INVENTORY_CELL_SIZE
		if item.id == dragged_item:
			item_pos = drag_mouse_position - Vector2(dragged_grab_cell) * INVENTORY_CELL_SIZE - Vector2.ONE * (INVENTORY_CELL_SIZE * 0.5)
		var bounds := item_cell_bounds(item.cells)
		var angle := float(visual_rotations.get(item.id, 0.0))
		match item.kind:
			&"dagger": draw_rotating_item(DAGGER, item_pos, Vector2(140, 70), bounds, angle)
			&"bread": draw_rotating_item(BREAD, item_pos, Vector2(140, 68), bounds, angle)
			&"card": draw_rotating_item(CARD, item_pos, Vector2(62, 34), bounds, angle)
			&"gun", &"machine_gun", &"gatling", &"earthquake_staff":
				var texture: Texture2D = staff_inventory_texture if item.kind == &"earthquake_staff" else WeaponArt.texture_for(StringName(item.kind))
				# 按默认占格计算图标尺寸，旋转后仍随真实占格保持同样比例。
				var base_cells: Array = GameState.SHOP_PRODUCTS[item.kind].cells
				var limit := Vector2(item_cell_bounds(base_cells)) * INVENTORY_CELL_SIZE - Vector2(12, 12)
				var icon_size := texture.get_size() * minf(limit.x / texture.get_width(), limit.y / texture.get_height())
				draw_rotating_item(texture, item_pos, icon_size, bounds, angle, item.kind in [&"gun", &"machine_gun"])
			&"giant_burger":
				var burger_texture: Texture2D = HALF_GIANT_BURGER if int(item.get("servings", 2)) == 1 else GIANT_BURGER
				draw_rotating_item(burger_texture, item_pos, Vector2(140, 140), bounds, angle)
			&"yanren_claw", &"slime_crystal_orb":
				var texture: Texture2D = GameState.MONSTER_PARTS[item.kind].icon
				var icon_size := texture.get_size() * minf(62.0 / texture.get_width(), 62.0 / texture.get_height())
				draw_rotating_item(texture, item_pos, icon_size, bounds, angle)

	# 顶部只显示玩家图标；右侧三个空格预留给之后的盔甲系统。
	var pose_panel := Rect2(697, 162, 388, 116)
	draw_rect(pose_panel, Color("#21180f"))
	draw_rect(pose_panel, Color("#796546"), false, 2.0)
	var player_icon_rect := Rect2(708, 173, 94, 94)
	draw_rect(player_icon_rect, Color("#15110d"))
	draw_rect(player_icon_rect, Color("#8f7652"), false, 2.0)
	draw_inventory_player_pose(player_icon_rect.grow(-6.0))
	for slot_index in 3:
		var armor_slot := Rect2(819 + slot_index * 84, 181, 76, 76)
		draw_rect(armor_slot, Color("#2f251b"))
		draw_rect(armor_slot, Color("#9a7650"), false, 2.0)

	draw_string(ThemeDB.fallback_font, Vector2(702, 307), "玩家状态", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f1e5cc"))
	draw_string(ThemeDB.fallback_font, Vector2(702, 338), "血量  %d / %d" % [GameState.health, GameState.MAX_HEALTH], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#d8c6a4"))
	draw_rect(Rect2(702, 347, 362, 12), Color("#271817"))
	draw_rect(Rect2(702, 347, 362.0 * GameState.health / GameState.MAX_HEALTH, 12), Color("#9b302d"))
	draw_string(ThemeDB.fallback_font, Vector2(702, 388), "饥饿  %d / %d" % [GameState.hunger, GameState.MAX_HUNGER], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#d8c6a4"))
	draw_rect(Rect2(702, 397, 362, 12), Color("#271f13"))
	draw_rect(Rect2(702, 397, 362.0 * GameState.hunger / GameState.MAX_HUNGER, 12), Color("#d49035"))
	draw_texture_rect(COIN, Rect2(702, 429, 28, 28), false)
	draw_string(ThemeDB.fallback_font, Vector2(739, 451), "%d S币" % GameState.currency, HORIZONTAL_ALIGNMENT_LEFT, 90, 17, Color("#efd188"))
	draw_texture_rect(AMMO_BOX, Rect2(921, 424, 38, 38), false)
	draw_string(ThemeDB.fallback_font, Vector2(966, 451), "×%d" % GameState.ammo, HORIZONTAL_ALIGNMENT_LEFT, 55, 17, Color("#efd188"))
	draw_string(ThemeDB.fallback_font, Vector2(921, 483), "剩余 %d 发" % GameState.remaining_ammo_shots(), HORIZONTAL_ALIGNMENT_LEFT, 140, 14, Color("#d8c6a4"))

	# 独立详情卡位于储物区和状态区下方，选择物品后同时显示图像与简短说明。
	var detail_panel := Rect2(185, 515, 915, 108)
	draw_rect(detail_panel, Color("#21180f"))
	draw_rect(detail_panel, Color("#806b49"), false, 2.0)
	var preview_rect := Rect2(200, 526, 86, 86)
	draw_rect(preview_rect, Color("#15110d"))
	draw_rect(preview_rect, Color("#5f513c"), false, 2.0)
	var selected := selected_inventory_entry()
	if selected.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(306, 550), "物品详情", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f1e5cc"))
		draw_string(ThemeDB.fallback_font, Vector2(306, 582), "选择储物格里的物品后，这里会显示物品图像和简单介绍。", HORIZONTAL_ALIGNMENT_LEFT, 700, 14, Color("#9f9077"))
		draw_string(ThemeDB.fallback_font, Vector2(200, 582), "?", HORIZONTAL_ALIGNMENT_CENTER, 86, 34, Color("#756a55"))
	else:
		draw_inventory_item_preview(selected, preview_rect)
		draw_string(ThemeDB.fallback_font, Vector2(306, 548), String(selected.name), HORIZONTAL_ALIGNMENT_LEFT, 720, 21, Color("#f1e5cc"))
		var description_lines := inventory_item_description(selected).split("\n")
		for line_index in mini(2, description_lines.size()):
			draw_string(ThemeDB.fallback_font, Vector2(306, 578 + line_index * 21), description_lines[line_index], HORIZONTAL_ALIGNMENT_LEFT, 740, 14, Color("#b9aa91"))

	draw_string(ThemeDB.fallback_font, Vector2(200, 648), "拖动物品 · 双击食用 · 方向键旋转", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#70543a"))
	draw_string(ThemeDB.fallback_font, Vector2(938, 648), "E / ESC 关闭", HORIZONTAL_ALIGNMENT_RIGHT, 145, 13, Color("#9f9077"))

func capture_inventory_player_pose() -> void:
	var player_node := get_node_or_null("../../Player")
	if player_node == null:
		return
	var player_sprite := player_node.get_node_or_null("Sprite2D") as Sprite2D
	if player_sprite == null or player_sprite.texture == null:
		return
	inventory_pose_texture = player_sprite.texture
	inventory_pose_region = player_sprite.region_rect if player_sprite.region_enabled else Rect2(Vector2.ZERO, player_sprite.texture.get_size())
	inventory_pose_flip_h = player_sprite.flip_h

func draw_inventory_player_pose(target: Rect2) -> void:
	if inventory_pose_texture == null or inventory_pose_region.size == Vector2.ZERO:
		return
	var scale := minf(target.size.x / inventory_pose_region.size.x, target.size.y / inventory_pose_region.size.y)
	var draw_size := inventory_pose_region.size * scale
	var draw_rect := Rect2(target.get_center() - draw_size / 2.0, draw_size)
	if inventory_pose_flip_h:
		draw_set_transform(draw_rect.get_center(), 0.0, Vector2(-1.0, 1.0))
		draw_texture_rect_region(inventory_pose_texture, Rect2(-draw_size / 2.0, draw_size), inventory_pose_region)
		draw_set_transform(Vector2.ZERO, 0.0)
	else:
		draw_texture_rect_region(inventory_pose_texture, draw_rect, inventory_pose_region)

func selected_inventory_entry() -> Dictionary:
	for item in GameState.items:
		if item.id == selected_item:
			return item
	return {}

func inventory_item_description(item: Dictionary) -> String:
	# 背包与后续售货页面统一读取同一份物品简介。
	return GameState.item_description(item)

func draw_inventory_item_preview(item: Dictionary, target: Rect2) -> void:
	match item.kind:
		&"dagger": draw_texture_rect(DAGGER, Rect2(target.position + Vector2(4, 23), Vector2(78, 39)), false)
		&"bread": draw_texture_rect(BREAD, Rect2(target.position + Vector2(4, 23), Vector2(78, 39)), false)
		&"gun":
			var gun_size := GUN.get_size() * minf((target.size.x - 8.0) / GUN.get_width(), (target.size.y - 8.0) / GUN.get_height())
			draw_texture_rect(GUN, Rect2(target.get_center() - gun_size * 0.5, gun_size), false)
		&"card": draw_texture_rect(CARD, Rect2(target.position + Vector2(7, 25), Vector2(72, 36)), false)
		&"machine_gun", &"gatling", &"earthquake_staff":
			var texture := WeaponArt.texture_for(StringName(item.kind))
			var icon_size := texture.get_size() * minf((target.size.x-8.0) / texture.get_width(), (target.size.y-8.0) / texture.get_height())
			draw_texture_rect(texture, Rect2(target.get_center()-icon_size*0.5, icon_size), false)
		&"giant_burger":
			var burger_texture: Texture2D = HALF_GIANT_BURGER if int(item.get("servings", 2)) == 1 else GIANT_BURGER
			draw_texture_rect(burger_texture, Rect2(target.position + Vector2(6, 6), Vector2(74, 74)), false)
		&"yanren_claw", &"slime_crystal_orb":
			var texture: Texture2D = GameState.MONSTER_PARTS[item.kind].icon
			var icon_size := texture.get_size() * minf((target.size.x - 8.0) / texture.get_width(), (target.size.y - 8.0) / texture.get_height())
			draw_texture_rect(texture, Rect2(target.get_center() - icon_size * 0.5, icon_size), false)
		_:
			draw_string(ThemeDB.fallback_font, target.position + Vector2(0, 56), "?", HORIZONTAL_ALIGNMENT_CENTER, target.size.x, 32, Color("#756a55"))

func draw_rotating_item(texture: Texture2D, item_pos: Vector2, item_size: Vector2, cell_bounds: Vector2i, angle: float, flip_h := false) -> void:
	var center := item_pos + Vector2(cell_bounds) * INVENTORY_CELL_SIZE * 0.5
	draw_set_transform(center, angle, Vector2(-1, 1) if flip_h else Vector2.ONE)
	draw_texture_rect(texture, Rect2(-item_size / 2.0, item_size), false)
	draw_set_transform(Vector2.ZERO, 0.0)

func item_cell_bounds(cells: Array) -> Vector2i:
	var maximum := Vector2i.ZERO
	for offset in cells:
		maximum.x = maxi(maximum.x, offset.x)
		maximum.y = maxi(maximum.y, offset.y)
	return maximum + Vector2i.ONE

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
	var cell := Vector2i(floori(local.x / INVENTORY_CELL_SIZE), floori(local.y / INVENTORY_CELL_SIZE))
	if cell.x < 0 or cell.y < 0 or cell.x >= GameState.INVENTORY_COLUMNS or cell.y >= GameState.INVENTORY_ROWS:
		return Vector2i(-1, -1)
	return cell

func inventory_origin() -> Vector2:
	return INVENTORY_ORIGIN

func item_at_cell(cell: Vector2i) -> StringName:
	for item in GameState.items:
		for offset in item.cells:
			if item.origin + offset == cell:
				return item.id
	return &""
