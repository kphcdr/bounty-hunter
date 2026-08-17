extends Node2D

const WORLD_WIDTH := 3840.0
const GROUND_Y := 630.0
const CITY_BACKGROUND := preload("res://assets/environment/mist-city-dense-background-v3.png")
const STONE_PLATFORM := preload("res://assets/environment/mist-city-stone-platform.png")
const WOOD_FLOOR := preload("res://assets/inn/mist-city-inn-wood-floor-rect.png")
const ELEVATOR_GATE := preload("res://assets/inn/mist-city-elevator-gate.png")
const FRONT_DOOR := preload("res://assets/inn/mist-city-front-door-v2.png")
const ROOM_DOOR := preload("res://assets/inn/mist-city-room-access-door.png")
const SIDE_DOOR := preload("res://assets/inn/mist-city-side-section-door-v2.png")
const MANAGER := preload("res://assets/inn/mist-city-lobby-manager-counter.png")
const WINDOW_OPEN := preload("res://assets/inn/mist-city-window-open.png")
const WOOD_DOOR_SOUND := preload("res://Audio/SFX/wood_door_toggle_real_v1.ogg")
const ELEVATOR_UP_SOUND := preload("res://Audio/SFX/metal_elevator_up_real_v1.ogg")
const ELEVATOR_DOWN_SOUND := preload("res://Audio/SFX/metal_elevator_down_real_v1.ogg")

const FLOOR_HEIGHT := 110.0
const FLOOR_LEVELS: Array[float] = [630.0, 520.0, 410.0, 300.0, 190.0, 80.0, -30.0]
const ORIGINAL_PLATFORMS := [
	Rect2(-640, 630, 5120, 90),
	Rect2(450, 500, 320, 54),
	Rect2(920, 410, 430, 54),
	Rect2(1450, 520, 370, 54),
	Rect2(1960, 390, 500, 54),
	Rect2(2550, 500, 350, 54),
	Rect2(3060, 360, 480, 54),
	Rect2(3520, 250, 320, 54),
]
const ORIGINAL_LADDERS := [
	Rect2(560, 470, 54, 160), Rect2(1080, 380, 54, 250),
	Rect2(1580, 490, 54, 140), Rect2(2160, 360, 54, 270),
	Rect2(2690, 470, 54, 160), Rect2(3280, 330, 54, 300),
	Rect2(3650, 220, 54, 410),
]
@onready var player: CharacterBody2D = $Player
@onready var ui: Control = $Interface/GameUI

var elevator_floor := 0
var elevator_target_floor := 0
var elevator_y := FLOOR_LEVELS[0]
var elevator_moving := false
var opened_windows: Dictionary = {}
var opened_room_doors: Dictionary = {}
var room_doors: Array[Dictionary] = []
var hotel_front_open := false
var lobby_double_open := false
var hotel_front_collision: CollisionShape2D
var lobby_double_collision: CollisionShape2D
var front_door_cooldown := 0.0
var assigned_room_inside := 0
var door_audio: AudioStreamPlayer
var elevator_audio: AudioStreamPlayer

func _ready() -> void:
	door_audio = make_audio_player(WOOD_DOOR_SOUND, -2.0)
	elevator_audio = make_audio_player(ELEVATOR_UP_SOUND, -3.0)
	build_world_collisions()
	build_room_doors()
	ui.room_purchase_requested.connect(_on_room_purchase_requested)
	queue_redraw()

func make_audio_player(stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = volume_db
	add_child(audio)
	return audio

func play_door_sound() -> void:
	door_audio.stop()
	door_audio.play()

func play_elevator_sound(stream: AudioStream) -> void:
	elevator_audio.stop()
	elevator_audio.stream = stream
	elevator_audio.play()

func build_world_collisions() -> void:
	# 原网页平台只阻挡从上方下落；Godot 用单向薄碰撞复刻，左右没有空气墙。
	for platform in ORIGINAL_PLATFORMS:
		add_one_way_floor(Rect2(platform.position.x, platform.position.y, platform.size.x, 8.0))
	# 酒店楼板为实体厚楼板，不能从下方跳穿到上一层。
	for floor_y in FLOOR_LEVELS:
		add_solid_wall(Rect2(205, floor_y, 663, 12.0))
	# 二至五层中部隔间墙：从本层木地板一直封到上一层楼板，玩家不能穿过。
	for floor_index in range(1, 5):
		add_solid_wall(Rect2(548, FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT, 14.0, FLOOR_HEIGHT))
	# 酒店正门与经理旁双开门均为可右键开启的实体门。
	add_solid_wall(Rect2(78, -140, 8, 770))
	add_solid_wall(Rect2(860, -140, 8, 680))
	hotel_front_collision = add_gate_collision(Rect2(850, 540, 18, 90))
	lobby_double_collision = add_gate_collision(Rect2(632, 550, 48, 80))
	add_solid_wall(Rect2(78, -140, 790, 8))

func add_gate_collision(rect: Rect2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return collision

func add_one_way_floor(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 10.0
	body.add_child(collision)
	add_child(body)

func add_solid_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _process(_delta: float) -> void:
	front_door_cooldown = maxf(0.0, front_door_cooldown - _delta)
	var inside_elevator := is_player_inside_elevator()
	player.set_physics_process(not ui.inventory_open and not ui.trade_open and not inside_elevator)
	if inside_elevator:
		update_elevator_controls(_delta)
	if Input.is_action_just_pressed("interact") and not ui.inventory_open and not ui.trade_open:
		interact()
	# 房内再次碰到对应门时返回大堂。
	if assigned_room_inside > 0 and front_door_cooldown <= 0.0:
		for door in room_doors:
			var room_tag := StringName("room_%02d" % assigned_room_inside)
			if door.number == assigned_room_inside and opened_room_doors.get(room_tag, false) and door.rect.grow(16.0).has_point(player.global_position):
				assigned_room_inside = 0
				player.global_position = Vector2(710, FLOOR_LEVELS[0] - 2.0)
				player.velocity = Vector2.ZERO
				front_door_cooldown = 0.65
				break
	# 大堂正面双开门读取房卡 access_tag，把玩家送到该卡对应的房间。
	elif lobby_double_open and front_door_cooldown <= 0.0 and Rect2(615, 535, 82, 110).grow(16.0).has_point(player.global_position):
		var owned_number := GameState.owned_room_number()
		if owned_number > 0:
			for door in room_doors:
				if door.number == owned_number:
					var destination_x: float = float(door.rect.end.x) + 42.0
					player.global_position = Vector2(destination_x, FLOOR_LEVELS[door.floor] - 2.0)
					player.velocity = Vector2.ZERO
					assigned_room_inside = owned_number
					front_door_cooldown = 0.65
					break
		else:
			ui.show_notice("需要房卡")
			front_door_cooldown = 0.65
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var world_mouse := get_global_mouse_position()
		if Rect2(680, 535, 165, 100).has_point(world_mouse):
			ui.open_trade()
			get_viewport().set_input_as_handled()
		elif Rect2(810, 530, 80, 115).has_point(world_mouse):
			hotel_front_open = not hotel_front_open
			hotel_front_collision.set_deferred("disabled", hotel_front_open)
			play_door_sound()
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif Rect2(615, 535, 80, 105).has_point(world_mouse):
			lobby_double_open = not lobby_double_open
			lobby_double_collision.set_deferred("disabled", lobby_double_open)
			play_door_sound()
			queue_redraw()
			get_viewport().set_input_as_handled()
		else:
			for door in room_doors:
				var rect: Rect2 = door.rect
				if rect.grow(12.0).has_point(world_mouse):
					var tag := StringName("room_%02d" % door.number)
					if GameState.can_open(tag):
						opened_room_doors[tag] = not opened_room_doors.get(tag, false)
						play_door_sound()
						if door.side and door.has("collision"):
							var side_collision: CollisionShape2D = door.collision
							side_collision.set_deferred("disabled", opened_room_doors[tag])
					else:
						ui.show_notice("需要对应房卡")
					queue_redraw()
					get_viewport().set_input_as_handled()
					break

func is_player_inside_elevator() -> bool:
	return player.global_position.x >= 92.0 and player.global_position.x <= 225.0 and absf(player.global_position.y - elevator_y) < 28.0

func update_elevator_controls(delta: float) -> void:
	if not elevator_moving:
		var horizontal := Input.get_axis("move_left", "move_right")
		player.global_position.x += horizontal * 270.0 * delta
		# 电梯内原先直接改坐标会绕过剖面门碰撞，造成只能进不能出。
		# 当前楼层门没被房卡解锁并右键打开时，把玩家严格限制在门外侧。
		var exit_open := is_elevator_side_door_open()
		var elevator_right_limit := 245.0 if exit_open else 187.0
		player.global_position.x = clampf(player.global_position.x, 92.0, elevator_right_limit)
		if player.global_position.x < 92.0 or (exit_open and player.global_position.x > 225.0):
			return
		if Input.is_action_just_pressed("move_up") and elevator_floor < FLOOR_LEVELS.size() - 1:
			elevator_target_floor = elevator_floor + 1
			elevator_moving = true
			play_elevator_sound(ELEVATOR_UP_SOUND)
			ui.show_notice("电梯上行")
		elif Input.is_action_just_pressed("move_down") and elevator_floor > 0:
			elevator_target_floor = elevator_floor - 1
			elevator_moving = true
			play_elevator_sound(ELEVATOR_DOWN_SOUND)
			ui.show_notice("电梯下行")
	if elevator_moving:
		var target_y: float = FLOOR_LEVELS[elevator_target_floor]
		elevator_y = move_toward(elevator_y, target_y, 230.0 * delta)
		player.global_position = Vector2(clampf(player.global_position.x, 105.0, 183.0), elevator_y - 2.0)
		if is_equal_approx(elevator_y, target_y):
			elevator_floor = elevator_target_floor
			elevator_moving = false
			player.set_floor_height(elevator_y)
			ui.show_notice("电梯到达 %d 层" % (elevator_floor + 1))

func is_elevator_side_door_open() -> bool:
	# 一层大堂没有客房门；二至五层剖面门为奇数号，顶部两层为09、10号。
	if elevator_floor <= 0:
		return true
	var room_number := elevator_floor * 2 - 1 if elevator_floor <= 4 else elevator_floor + 4
	var tag := StringName("room_%02d" % room_number)
	return GameState.can_open(tag) and opened_room_doors.get(tag, false)

func build_room_doors() -> void:
	room_doors.clear()
	# 二至五层：奇数号靠电梯（剖面门），偶数号在走廊内（正面门）。
	for floor_index in range(1, 5):
		var side_number := floor_index * 2 - 1
		room_doors.append({"number": side_number, "floor": floor_index, "rect": Rect2(202, FLOOR_LEVELS[floor_index] - 64.0, 34, 64), "side": true})
		room_doors.append({"number": side_number + 1, "floor": floor_index, "rect": Rect2(650, FLOOR_LEVELS[floor_index] - 58.0, 38, 58), "side": false})
	room_doors.append({"number": 9, "floor": 5, "rect": Rect2(202, FLOOR_LEVELS[5] - 64.0, 34, 64), "side": true})
	room_doors.append({"number": 10, "floor": 6, "rect": Rect2(202, FLOOR_LEVELS[6] - 64.0, 34, 64), "side": true})
	# 只有紧贴电梯的剖面门有实体碰撞；走廊正面门是贴墙交互物，不加碰撞。
	for door in room_doors:
		if not door.side:
			continue
		var rect: Rect2 = door.rect
		var barrier_rect := Rect2(rect.position.x, FLOOR_LEVELS[door.floor] - FLOOR_HEIGHT, rect.size.x, FLOOR_HEIGHT)
		var body := StaticBody2D.new()
		body.position = barrier_rect.get_center()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = barrier_rect.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		door["collision"] = collision

func interact() -> void:
	var position: Vector2 = player.global_position
	# 房间窗户可独立开关。
	for door in room_doors:
		var window_position := Vector2(door.rect.position.x + 90, door.rect.position.y + 16)
		if position.distance_to(window_position) < 70.0:
			var key := "window_%02d" % door.number
			opened_windows[key] = not opened_windows.get(key, false)
			ui.show_notice("窗户已%s" % ("打开" if opened_windows[key] else "关闭"))
			return
	# 附近没有交互对象时不弹提示、不打开其他界面。

func _on_room_purchase_requested(room_number: int, price: int) -> void:
	var purchased := GameState.buy_room(room_number, price)
	ui.on_room_purchase_result(room_number, purchased)

func _draw() -> void:
	draw_biomes()
	draw_hotel()

func draw_biomes() -> void:
	# 远处红蓝楼房固定在屏幕坐标；只有平台、梯子和酒店等近景随摄像机移动。
	var visible_origin := get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO
	draw_texture_rect(CITY_BACKGROUND, Rect2(visible_origin, Vector2(1280, 720)), false)
	for platform in ORIGINAL_PLATFORMS:
		var visual_height := 62.0 if platform.position.y == GROUND_Y else 54.0
		draw_tiled_strip(STONE_PLATFORM, Rect2(platform.position.x, platform.position.y, platform.size.x, visual_height), visual_height)
	for ladder_index in range(ORIGINAL_LADDERS.size()):
		# 旧地图第一架室外梯子位于酒店占地内；酒店显示时不能穿进楼层。
		if ladder_index == 0:
			continue
		var ladder: Rect2 = ORIGINAL_LADDERS[ladder_index]
		draw_line(ladder.position + Vector2(10, 0), ladder.position + Vector2(10, ladder.size.y), Color("#a97635"), 5.0)
		draw_line(ladder.position + Vector2(ladder.size.x - 10, 0), ladder.position + Vector2(ladder.size.x - 10, ladder.size.y), Color("#a97635"), 5.0)
		for rung_y in range(int(ladder.position.y + 12), int(ladder.end.y), 22):
			draw_line(Vector2(ladder.position.x + 10, rung_y), Vector2(ladder.end.x - 10, rung_y), Color("#a97635"), 5.0)

func draw_hotel() -> void:
	# 酒店直接嵌在迷雾都市中：左侧电梯井、右侧临街入口。
	draw_rect(Rect2(78, -140, 790, 788), Color(0.10, 0.09, 0.075, 0.96))
	draw_rect(Rect2(78, -140, 790, 788), Color("#91816a"), false, 5.0)
	for floor_y in FLOOR_LEVELS:
		draw_tiled_strip(WOOD_FLOOR, Rect2(205, floor_y - 8, 663, 18), 18.0)
	# 二至五层按旧版分成左右两间，隔墙不是背景装饰。
	for floor_index in range(1, 5):
		var wall_top := FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT
		draw_vertical_tiled_strip(STONE_PLATFORM, Rect2(548, wall_top, 14, FLOOR_HEIGHT))
	# 电梯井保持石质，不铺木板。
	draw_rect(Rect2(92, -110, 104, 740), Color("#252b2b"))
	draw_texture_rect(ELEVATOR_GATE, Rect2(105, elevator_y - 68, 78, 68), false)
	draw_string(ThemeDB.fallback_font, Vector2(95, 104), "电梯", HORIZONTAL_ALIGNMENT_CENTER, 100, 16, Color("#e1d6bf"))
	# 临街剖面门开关时始终可见；开启时门页向墙侧收拢。
	draw_texture_rect(SIDE_DOOR, Rect2(852 if hotel_front_open else 832, 566, 10 if hotel_front_open else 30, 64), false)
	# 大堂经理和柜台保持在一层净高以内。
	draw_texture_rect(MANAGER, Rect2(690, 548, 142, 78), false)
	# 经理柜台旁的双开门通往电梯与客房区。
	if not lobby_double_open:
		draw_texture_rect(FRONT_DOOR, Rect2(632, 550, 24, 80), false)
		draw_set_transform(Vector2(680, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect(FRONT_DOOR, Rect2(0, 550, 24, 80), false)
		draw_set_transform(Vector2.ZERO, 0.0)
	else:
		# 开启后两扇门页分别贴到墙边，仍然保留在画面里。
		draw_texture_rect(FRONT_DOOR, Rect2(624, 550, 10, 80), false)
		draw_texture_rect(FRONT_DOOR, Rect2(678, 550, 10, 80), false)
	for door in room_doors:
		var rect: Rect2 = door.rect
		var tag := StringName("room_%02d" % door.number)
		var texture: Texture2D = SIDE_DOOR if door.side else ROOM_DOOR
		var door_tint := Color.WHITE if GameState.can_open(tag) else Color(0.55, 0.55, 0.55, 1)
		var visible_rect := rect
		if door.side and opened_room_doors.get(tag, false):
			visible_rect = Rect2(rect.position + Vector2(rect.size.x * 0.62, 0), Vector2(rect.size.x * 0.38, rect.size.y))
		if door.side:
			draw_texture_rect(texture, visible_rect, false, door_tint)
		else:
			draw_front_room_door(rect, opened_room_doors.get(tag, false), door_tint)
		var window_position := Vector2(rect.position.x + 90, rect.position.y + 16)
		var window_key := "window_%02d" % door.number
		# 关闭时也保留完整窗框素材，只压暗玻璃；不再用蓝灰色方块冒充窗户。
		var window_rect := Rect2(window_position, Vector2(42, 42))
		draw_texture_rect(WINDOW_OPEN, window_rect, false)
		if not opened_windows.get(window_key, false):
			# 默认关闭：在窗框内绘制两扇闭合玻璃和中央接缝。
			draw_rect(Rect2(window_position + Vector2(6, 7), Vector2(14, 29)), Color("#34464d"))
			draw_rect(Rect2(window_position + Vector2(22, 7), Vector2(14, 29)), Color("#34464d"))
			draw_line(window_position + Vector2(21, 6), window_position + Vector2(21, 37), Color("#151c1f"), 2.0)

func draw_front_room_door(rect: Rect2, is_open: bool, tint: Color) -> void:
	if not is_open:
		draw_texture_rect(ROOM_DOOR, rect, false, tint)
		return
	# 将正面双开门从素材中线切成两半，开启时把左右门页压到门框两侧。
	var source_size := ROOM_DOOR.get_size()
	var half_source_width := source_size.x / 2.0
	var folded_width := maxf(5.0, rect.size.x * 0.2)
	draw_texture_rect_region(
		ROOM_DOOR,
		Rect2(rect.position, Vector2(folded_width, rect.size.y)),
		Rect2(0, 0, half_source_width, source_size.y),
		tint,
	)
	draw_texture_rect_region(
		ROOM_DOOR,
		Rect2(Vector2(rect.end.x - folded_width, rect.position.y), Vector2(folded_width, rect.size.y)),
		Rect2(half_source_width, 0, half_source_width, source_size.y),
		tint,
	)

func draw_tiled_strip(texture: Texture2D, target: Rect2, tile_height: float) -> void:
	# 保持素材原始宽高比重复铺设，最后一块只裁切，不拉伸。
	var texture_size := texture.get_size()
	var tile_width := tile_height * texture_size.x / texture_size.y
	var draw_x := target.position.x
	while draw_x < target.end.x:
		var remaining := target.end.x - draw_x
		var width := minf(tile_width, remaining)
		var source_width := texture_size.x * width / tile_width
		draw_texture_rect_region(
			texture,
			Rect2(draw_x, target.position.y, width, tile_height),
			Rect2(0, 0, source_width, texture_size.y),
		)
		draw_x += tile_width

func draw_vertical_tiled_strip(texture: Texture2D, target: Rect2) -> void:
	# 将小石板路旋转九十度后重复铺设，碰撞范围仍严格对应竖墙。
	draw_set_transform(Vector2(target.end.x, target.position.y), PI / 2.0)
	draw_tiled_strip(texture, Rect2(0, 0, target.size.y, target.size.x), target.size.x)
	draw_set_transform(Vector2.ZERO, 0.0)
