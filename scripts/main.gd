extends Node2D

const WORLD_WIDTH := 3840.0
const GROUND_Y := 630.0
const CITY_BACKGROUND := preload("res://assets/environment/mist-city-dense-background-v3.png")
const STONE_PLATFORM := preload("res://assets/environment/mist-city-stone-platform.png")
const WOOD_FLOOR := preload("res://assets/inn/mist-city-inn-wood-floor-rect.png")
const STONE_WALL_SECTION := preload("res://assets/inn/mist-city-inn-stone-wall-section.png")
const STONE_ROOF_SECTION := preload("res://assets/inn/mist-city-inn-stone-roof-section.png")
const WOOD_WALL_SECTION := preload("res://assets/inn/mist-city-inn-wood-wall-section.png")
const WOOD_BACK_WALL := preload("res://assets/inn/mist-city-inn-wood-back-wall.png")
const ELEVATOR_GATE := preload("res://assets/inn/mist-city-elevator-gate.png")
const FRONT_DOOR := preload("res://assets/inn/mist-city-front-door-v2.png")
const ROOM_DOOR := preload("res://assets/inn/mist-city-room-access-door.png")
const SIDE_DOOR := preload("res://assets/inn/mist-city-side-section-door-v2.png")
const AUTO_DOOR_RED := preload("res://assets/inn/automatic_door/white-edge-door-closed-red-v1.png")
const AUTO_DOOR_GREEN := preload("res://assets/inn/automatic_door/white-edge-door-open-green-v1.png")
const MANAGER := preload("res://assets/inn/mist-city-lobby-manager-counter.png")
const WINDOW_OPEN := preload("res://assets/inn/mist-city-window-open.png")
const HOTEL_WINDOW_OFFSET := Vector2(90, 6)
const DEPARTMENT_STORE_SHELF := preload("res://assets/department_store/steel-shelf-3tier-divider-v3.png")
const DEPARTMENT_STORE_COUNTER := preload("res://assets/department_store/department-store-sales-counter-stick-v1.png")
const SHOP_CONTROLLER := preload("res://scripts/department_store_shop.gd")
const STORE_DAGGER := preload("res://assets/weapons/dagger-diagonal-2slot.png")
const STORE_AMMO := preload("res://assets/items/ammo-box-three-bullets.png")
const STORE_GUN := preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png")
const STORE_BREAD := preload("res://assets/items/bread-2x1.png")
const STORE_GIANT_BURGER := preload("res://assets/items/super-invincible-giant-burger-v2.png")
const BOUNTY_YANREN := preload("res://assets/monsters/yanren-idle-front-variant-a.png")
const BOUNTY_SLIME := preload("res://assets/monsters/red_slime/red-slime-idle-v3.png")
const BOUNTY_EXCHANGE_COUNTER := preload("res://assets/bounty_building/four-station-white-exchange-counter-v1.png")
const LIGHT_RAIL_TICKET_OFFICE := preload("res://assets/light_rail/ticket-office-standalone-v2.png")
const LIGHT_RAIL_TUNNEL_TRAIN := preload("res://assets/light_rail/tunnel-train-walled-left-passage-v5.png")
const ACTIVE_PORTAL_FRAMES: Array[Texture2D] = [
	preload("res://assets/portal/animation_frames/portal-active-00.png"),
	preload("res://assets/portal/animation_frames/portal-active-01.png"),
	preload("res://assets/portal/animation_frames/portal-active-02.png"),
	preload("res://assets/portal/animation_frames/portal-active-03.png"),
	preload("res://assets/portal/animation_frames/portal-active-04.png"),
	preload("res://assets/portal/animation_frames/portal-active-05.png"),
	preload("res://assets/portal/animation_frames/portal-active-06.png"),
	preload("res://assets/portal/animation_frames/portal-active-07.png"),
	preload("res://assets/portal/animation_frames/portal-active-08.png"),
	preload("res://assets/portal/animation_frames/portal-active-09.png"),
	preload("res://assets/portal/animation_frames/portal-active-10.png"),
	preload("res://assets/portal/animation_frames/portal-active-11.png"),
]
const WOOD_DOOR_SOUND := preload("res://Audio/SFX/wood_door_toggle_real_v1.ogg")
const ELEVATOR_UP_SOUND := preload("res://Audio/SFX/metal_elevator_up_real_v1.ogg")
const ELEVATOR_DOWN_SOUND := preload("res://Audio/SFX/metal_elevator_down_real_v1.ogg")

const FLOOR_HEIGHT := 110.0
const SIDE_DOOR_THICKNESS := 18.0
const MOUSE_INTERACTION_RANGE := 80.0
const HOTEL_AUTO_DOOR_RANGE := 100.0
const HOTEL_TRANSFER_COOLDOWN := 2.0
const HOTEL_FRONT_DOOR_CENTER := Vector2(859, 598)
const HOTEL_OUTSIDE_SPAWN := Vector2(980, 630)
const BOUNTY_AUTO_DOOR_CENTER := Vector2(2260, 582.5)
const BOUNTY_AUTO_DOOR_RANGE := 120.0
const BOUNTY_AUTO_DOOR_RECT := Rect2(2251, 535, 18, 95)
const DEPARTMENT_STORE_LEFT := 1100.0
const DEPARTMENT_STORE_RIGHT := 1860.0
const DEPARTMENT_STORE_INNER_LEFT := 1118.0
const DEPARTMENT_STORE_INNER_RIGHT := 1838.0
const DEPARTMENT_STORE_ELEVATOR_LEFT := 1425.0
const DEPARTMENT_STORE_ELEVATOR_RIGHT := 1535.0
const FLOOR_LEVELS: Array[float] = [630.0, 520.0, 410.0, 300.0, 190.0, 80.0, -30.0]
const HOTEL_LIGHT_RAIL_FLOOR_Y := -140.0
const HOTEL_LIGHT_RAIL_TOP_Y := -580.0
const HOTEL_ELEVATOR_LEVELS: Array[float] = [630.0, 520.0, 410.0, 300.0, 190.0, 80.0, -30.0, HOTEL_LIGHT_RAIL_FLOOR_Y]
# 售票员帽顶与玩家头顶齐平；隧道实际可见高度为玩家站立高度的两倍。
# 两张素材均贴地，隧道贴近酒店右内墙，可见边缘之间保持 50 像素。
const LIGHT_RAIL_TICKET_OFFICE_RECT := Rect2(486.99, -257.27, 108.63, 117.27)
const LIGHT_RAIL_TUNNEL_TRAIN_RECT := Rect2(633.83, -307.01, 215.51, 169.75)
const HOTEL_VERTICAL_SIGN_RECT := Rect2(868, -92, 86, 124)
const DEPARTMENT_STORE_FLOOR_LEVELS: Array[float] = [410.0, 300.0, 190.0, 80.0, -30.0, -140.0, -250.0]
const STORE_COUNTER_RECT := Rect2(1630, 330, 120, 80)
const DEPARTMENT_STORE_ELEVATOR_LEVELS: Array[float] = [520.0, 410.0, 300.0, 190.0, 80.0, -30.0, -140.0, -250.0]
const WORLD_GROUND := Rect2(-640, 630, 5120, 90)
const DEPARTMENT_STORE_ELEVATOR_BASE := Rect2(1425, 520, 110, 110)
const BOUNTY_BUILDING_LEFT := 2260.0
const BOUNTY_BUILDING_RIGHT := 3580.0
const BOUNTY_ELEVATOR_LEFT := 3580.0
const BOUNTY_ELEVATOR_RIGHT := 3680.0
# 左侧通向大楼，右侧整面石墙与碰撞共用同一范围。
const BOUNTY_ELEVATOR_RIGHT_WALL := Rect2(BOUNTY_ELEVATOR_RIGHT, -330.0, 34.0, 960.0)
const BOUNTY_FLOOR_LEVELS: Array[float] = [630.0, 410.0, -30.0, -250.0]
const BOUNTY_BUILDING_TOP := -1570.0
# 保持底座贴地；按兑换员头顶与玩家头顶齐平的尺度等比显示。
const BOUNTY_EXCHANGE_COUNTER_RECT := Rect2(3198.8, 543.14, 272, 86.86)
const CITY_PORTAL_RECT := Rect2(2400, -30, 431, 440)
const CITY_PORTAL_TRIGGER := Rect2(2448, 20, 335, 390)
const CITY_PORTAL_RETURN_SPAWN := Vector2(2900, 410)
const BOUNTY_MONSTER_TEXTURES := {
	&"yanren": BOUNTY_YANREN,
	&"slime": BOUNTY_SLIME,
}
const PORTAL_FRAME_COUNT := 12
const PORTAL_FRAME_DURATION := 0.11
const CITY_MUSIC_RESTART_DELAY := 3.0
const DEPARTMENT_STORE_STEPS: Array[Rect2] = [
	Rect2(1100, 608, 65, 22), Rect2(1165, 586, 65, 44),
	Rect2(1230, 564, 65, 66), Rect2(1295, 542, 65, 88),
	Rect2(1360, 520, 65, 110),
	Rect2(1535, 520, 65, 110), Rect2(1600, 542, 65, 88),
	Rect2(1665, 564, 65, 66), Rect2(1730, 586, 65, 44),
	Rect2(1795, 608, 65, 22),
]
@onready var player: CharacterBody2D = $Player
@onready var ui: Control = $Interface/GameUI
@onready var city_music: AudioStreamPlayer = $Music
@onready var music_restart_timer: Timer = $MusicRestartTimer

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
var hotel_front_auto_door: Sprite2D
var bounty_front_open := false
var bounty_front_collision: CollisionShape2D
var bounty_front_auto_door: Sprite2D
var department_store_elevator_floor := 0
var department_store_elevator_target_floor := 0
var department_store_elevator_y := DEPARTMENT_STORE_ELEVATOR_LEVELS[0]
var department_store_elevator_moving := false
var bounty_elevator_floor := 0
var bounty_elevator_target_floor := 0
var bounty_elevator_y := BOUNTY_FLOOR_LEVELS[0]
var bounty_elevator_moving := false
var front_door_cooldown := 0.0
var assigned_room_inside := 0
var door_audio: AudioStreamPlayer
var elevator_audio: AudioStreamPlayer
var portal_animation_time := 0.0
var portal_transfer_started := false
var world_light: CanvasModulate
var shop: CanvasLayer
var bounty_exchange_prompt: Label
var indoor_lights: Array[PointLight2D] = []
var indoor_light_positions: Array[Vector2] = []

func _ready() -> void:
	# 每次启动都从酒店右侧的室外地面开始，禁止沿用屋顶验收镜头的位置。
	player.global_position = HOTEL_OUTSIDE_SPAWN
	if GameState.consume_hotel_respawn():
		player.global_position = GameState.HOTEL_RESPAWN_POSITION
	world_light = CanvasModulate.new()
	world_light.name = "DayNightTint"
	add_child(world_light)
	world_light.color = GameState.world_light_color()
	build_indoor_roof_lights()
	music_restart_timer.wait_time = CITY_MUSIC_RESTART_DELAY
	city_music.finished.connect(_on_city_music_finished)
	music_restart_timer.timeout.connect(_restart_city_music)
	door_audio = make_audio_player(WOOD_DOOR_SOUND, -2.0)
	elevator_audio = make_audio_player(ELEVATOR_UP_SOUND, -3.0)
	build_world_collisions()
	build_hotel_front_auto_door()
	build_bounty_front_auto_door()
	build_room_doors()
	player.set_walkable_steps(DEPARTMENT_STORE_STEPS)
	ui.room_purchase_requested.connect(_on_room_purchase_requested)
	shop = SHOP_CONTROLLER.new()
	shop.name = "DepartmentStoreShop"
	shop.player = player
	shop.game_ui = ui
	shop.counter_rect = STORE_COUNTER_RECT
	add_child(shop)
	build_bounty_exchange_prompt()
	queue_redraw()
	if GameState.consume_portal_arrival():
		play_portal_arrival.call_deferred()
	if OS.has_environment("BOUNTY_CITY_SCREENSHOT"):
		capture_city_validation_frame.call_deferred()

func capture_city_validation_frame() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if OS.has_environment("BOUNTY_CITY_SCREENSHOT_X"):
		player.global_position.x = OS.get_environment("BOUNTY_CITY_SCREENSHOT_X").to_float()
	if OS.has_environment("BOUNTY_CITY_SCREENSHOT_Y"):
		player.global_position.y = OS.get_environment("BOUNTY_CITY_SCREENSHOT_Y").to_float()
	if OS.has_environment("BOUNTY_CITY_SCREENSHOT_X") or OS.has_environment("BOUNTY_CITY_SCREENSHOT_Y"):
		update_bounty_camera(1.0)
		$Player/Camera2D.reset_smoothing()
		await get_tree().process_frame
		await get_tree().process_frame
	var output_path := OS.get_environment("BOUNTY_CITY_SCREENSHOT")
	get_viewport().get_texture().get_image().save_png(output_path)
	get_tree().quit()

func build_indoor_roof_lights() -> void:
	indoor_light_positions.clear()
	# 酒店和百货的每层左右空间都在天花板下安装一盏灯。
	for floor_y in FLOOR_LEVELS:
		var ceiling_y := floor_y - FLOOR_HEIGHT + 16.0
		indoor_light_positions.append(Vector2(382.0, ceiling_y))
		indoor_light_positions.append(Vector2(714.0, ceiling_y))
	# 酒店顶部轻轨层净高 440 像素，左右各一盏无碰撞室内光源。
	indoor_light_positions.append(Vector2(350.0, HOTEL_LIGHT_RAIL_TOP_Y + 28.0))
	indoor_light_positions.append(Vector2(700.0, HOTEL_LIGHT_RAIL_TOP_Y + 28.0))
	for floor_y in DEPARTMENT_STORE_FLOOR_LEVELS:
		var ceiling_y := floor_y - FLOOR_HEIGHT + 16.0
		indoor_light_positions.append(Vector2(1272.0, ceiling_y))
		indoor_light_positions.append(Vector2(1690.0, ceiling_y))
	for ceiling_y in [410.0, -30.0, -250.0, BOUNTY_BUILDING_TOP]:
		indoor_light_positions.append(Vector2(2670.0, ceiling_y + 16.0))
		indoor_light_positions.append(Vector2(3250.0, ceiling_y + 16.0))
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.76, 0.38, 0.82))
	gradient.set_color(1, Color(1.0, 0.52, 0.16, 0.0))
	var light_texture := GradientTexture2D.new()
	light_texture.width = 192
	light_texture.height = 192
	light_texture.fill = GradientTexture2D.FILL_RADIAL
	light_texture.fill_from = Vector2(0.5, 0.5)
	light_texture.fill_to = Vector2(1.0, 0.5)
	light_texture.gradient = gradient
	for light_position in indoor_light_positions:
		var light := PointLight2D.new()
		light.name = "RoofLight"
		light.position = light_position
		light.texture = light_texture
		light.texture_scale = 1.35
		light.color = Color("#ffd58a")
		light.energy = 0.0
		light.shadow_enabled = false
		add_child(light)
		indoor_lights.append(light)
	update_indoor_roof_lights()

func update_indoor_roof_lights() -> void:
	# 根据环境光亮度平滑补光，黄昏开始点亮，深夜达到最大强度。
	var darkness := 1.0 - clampf(world_light.color.get_luminance(), 0.0, 1.0)
	var energy := smoothstep(0.16, 0.68, darkness) * 1.28
	for light in indoor_lights:
		light.energy = energy

func _on_city_music_finished() -> void:
	music_restart_timer.start()

func _restart_city_music() -> void:
	city_music.play(0.0)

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
	# 城市旧有的高低平台与室外梯子已经移除，世界只保留连续平地。
	add_one_way_floor(Rect2(WORLD_GROUND.position.x, WORLD_GROUND.position.y, WORLD_GROUND.size.x, 8.0))
	# 酒店楼板为实体厚楼板，不能从下方跳穿到上一层。
	for floor_y in FLOOR_LEVELS:
		add_solid_wall(Rect2(205, floor_y, 663, 12.0))
	# 原屋顶改为轻轨层地板；电梯开口保持在左侧，新增层向上净高 440 像素。
	add_solid_wall(Rect2(205, HOTEL_LIGHT_RAIL_FLOOR_Y, 663, 12.0))
	# 二至五层中部隔间墙：从本层木地板一直封到上一层楼板，玩家不能穿过。
	for floor_index in range(1, 5):
		add_solid_wall(Rect2(548, FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT, 14.0, FLOOR_HEIGHT))
	# 临街剖面门是实体门；贴墙的正面双开门按最终规则不创建碰撞箱。
	add_solid_wall(Rect2(78, HOTEL_LIGHT_RAIL_TOP_Y, 8, 1210))
	# 右侧石墙在一楼自动门上方截止，门洞只由自动门碰撞控制。
	add_solid_wall(Rect2(860, HOTEL_LIGHT_RAIL_TOP_Y, 8, 540.0 - HOTEL_LIGHT_RAIL_TOP_Y))
	hotel_front_collision = add_gate_collision(Rect2(850, 540, 18, 90))
	add_solid_wall(Rect2(78, HOTEL_LIGHT_RAIL_TOP_Y, 790, 8))
	# 百货大楼最低点比石阶最高点高 110 像素；中央电梯井贯穿楼板。
	for floor_y in DEPARTMENT_STORE_FLOOR_LEVELS:
		add_solid_wall(Rect2(DEPARTMENT_STORE_INNER_LEFT, floor_y, DEPARTMENT_STORE_ELEVATOR_LEFT - DEPARTMENT_STORE_INNER_LEFT, 12.0))
		add_solid_wall(Rect2(DEPARTMENT_STORE_ELEVATOR_RIGHT, floor_y, DEPARTMENT_STORE_INNER_RIGHT - DEPARTMENT_STORE_ELEVATOR_RIGHT, 12.0))
	# 一楼不再保留门洞，左右外墙都以完整石墙封到楼底。
	add_solid_wall(Rect2(DEPARTMENT_STORE_LEFT, -360, 8, 770))
	add_solid_wall(Rect2(DEPARTMENT_STORE_RIGHT - 8, -360, 8, 770))
	add_solid_wall(Rect2(DEPARTMENT_STORE_LEFT, -360, DEPARTMENT_STORE_RIGHT - DEPARTMENT_STORE_LEFT, 8))
	# 两侧实体石阶从地面逐级升向正中央的敞开电梯入口。
	for step in DEPARTMENT_STORE_STEPS:
		add_solid_wall(step)
	# 电梯下方补成实体石砖基座；碰撞顶部与最高台阶齐平，不侵占行走空间。
	add_solid_wall(DEPARTMENT_STORE_ELEVATOR_BASE)
	# 国际赏金大楼四层实际高度为 220 / 440 / 220 / 1320；电梯在最右侧外墙运行。
	for floor_y in BOUNTY_FLOOR_LEVELS:
		add_solid_wall(Rect2(BOUNTY_BUILDING_LEFT, floor_y, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 12.0))
	add_solid_wall(Rect2(BOUNTY_BUILDING_LEFT, BOUNTY_BUILDING_TOP, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 12.0))
	# 大楼左侧保留临街入口；外置电梯各层从左侧进出。
	add_solid_wall(Rect2(BOUNTY_BUILDING_LEFT, BOUNTY_BUILDING_TOP, 10.0, 2100.0))
	bounty_front_collision = add_gate_collision(BOUNTY_AUTO_DOOR_RECT)
	add_solid_wall(BOUNTY_ELEVATOR_RIGHT_WALL)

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
	portal_animation_time = fmod(portal_animation_time + _delta, PORTAL_FRAME_COUNT * PORTAL_FRAME_DURATION)
	world_light.color = GameState.world_light_color()
	update_indoor_roof_lights()
	front_door_cooldown = maxf(0.0, front_door_cooldown - _delta)
	update_hotel_front_auto_door()
	update_bounty_front_auto_door()
	var inside_hotel_elevator := is_player_inside_elevator()
	var inside_department_store_elevator := is_player_inside_department_store_elevator()
	var inside_bounty_elevator := is_player_inside_bounty_elevator()
	player.set_physics_process(not ui.inventory_open and not ui.trade_open and not shop.is_open and not inside_hotel_elevator and not inside_department_store_elevator and not inside_bounty_elevator and not portal_transfer_started)
	if inside_hotel_elevator and not shop.is_open:
		update_elevator_controls(_delta)
	elif inside_department_store_elevator and not shop.is_open:
		update_department_store_elevator_controls(_delta)
	elif inside_bounty_elevator and not shop.is_open:
		update_bounty_elevator_controls(_delta)
	update_bounty_camera(_delta)
	update_bounty_exchange_prompt()
	if Input.is_action_just_pressed("interact") and not ui.inventory_open and not ui.trade_open and not shop.is_open:
		interact()
	# 传送门无需按键；脚下进入门洞后直接前往野区。用单次锁避免换场景前重复触发。
	if not portal_transfer_started and GameState.can_enter_portal() and CITY_PORTAL_TRIGGER.has_point(player.global_position):
		play_portal_departure()
	# 房内再次碰到对应门时返回大堂。
	if assigned_room_inside > 0 and front_door_cooldown <= 0.0:
		for door in room_doors:
			var room_tag := StringName("room_%02d" % assigned_room_inside)
			if door.number == assigned_room_inside and opened_room_doors.get(room_tag, false) and door.rect.grow(16.0).has_point(player.global_position):
				assigned_room_inside = 0
				player.global_position = Vector2(710, FLOOR_LEVELS[0] - 2.0)
				player.velocity = Vector2.ZERO
				front_door_cooldown = HOTEL_TRANSFER_COOLDOWN
				break
	# 大堂木门只通往电梯无法直达的右侧客房，并逐间核对房卡权限。
	elif lobby_double_open and front_door_cooldown <= 0.0 and Rect2(615, 535, 82, 110).grow(16.0).has_point(player.global_position):
		var destination := lobby_room_for_owned_card()
		if not destination.is_empty():
			var destination_x: float = float(destination.rect.end.x) + 42.0
			player.global_position = Vector2(destination_x, FLOOR_LEVELS[destination.floor] - 2.0)
			player.velocity = Vector2.ZERO
			assigned_room_inside = destination.number
			opened_room_doors[StringName("room_%02d" % destination.number)] = true
		front_door_cooldown = HOTEL_TRANSFER_COOLDOWN
	queue_redraw()

func lobby_room_for_owned_card() -> Dictionary:
	var owned_number := GameState.owned_room_number()
	if owned_number <= 0:
		return {}
	var tag := StringName("room_%02d" % owned_number)
	if not GameState.access_tags.has(tag):
		return {}
	for door in room_doors:
		if door.number == owned_number and not door.side:
			return door
	return {}

func play_portal_departure() -> void:
	portal_transfer_started = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	# 先把角色视觉中心拉到门洞中心，再开始解体，避免动画仍停在门框下沿。
	var centered_feet := CITY_PORTAL_RECT.get_center() + Vector2(0, 31)
	var center_tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	center_tween.tween_property(player, "global_position", centered_feet, 0.35)
	await center_tween.finished
	await player.play_portal_disassembly()
	GameState.prepare_portal_arrival()
	get_tree().change_scene_to_file("res://scenes/wilderness.tscn")

func play_portal_arrival() -> void:
	portal_transfer_started = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(CITY_PORTAL_RECT.get_center().x, GROUND_Y)
	await player.play_portal_reassembly()
	# 重组完成后由角色自己走出门洞，不在门中央恢复控制或瞬移到落点。
	await player.walk_out_of_portal(CITY_PORTAL_RETURN_SPAWN)
	player.velocity = Vector2.ZERO
	GameState.start_portal_reentry_cooldown()
	portal_transfer_started = false

func _unhandled_input(event: InputEvent) -> void:
	if shop.is_open:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var world_mouse := get_global_mouse_position()
		var manager_rect := Rect2(700, 548, 132, 78)
		var lobby_door_rect := Rect2(615, 535, 80, 105)
		if STORE_COUNTER_RECT.has_point(world_mouse):
			shop.open_shop()
			get_viewport().set_input_as_handled()
		elif manager_rect.has_point(world_mouse):
			if is_player_in_interaction_range(manager_rect.get_center()):
				ui.open_trade()
			get_viewport().set_input_as_handled()
		elif lobby_door_rect.has_point(world_mouse):
			if is_player_in_interaction_range(lobby_door_rect.get_center()):
				lobby_double_open = not lobby_double_open
				play_door_sound()
			queue_redraw()
			get_viewport().set_input_as_handled()
		else:
			for door in room_doors:
				var rect: Rect2 = door.rect
				if rect.grow(12.0).has_point(world_mouse):
					if not is_player_in_interaction_range(rect.get_center()):
						get_viewport().set_input_as_handled()
						break
					var tag := StringName("room_%02d" % door.number)
					if GameState.can_open(tag):
						opened_room_doors[tag] = not opened_room_doors.get(tag, false)
						play_door_sound()
						if door.side:
							sync_side_door_collisions()
					queue_redraw()
					get_viewport().set_input_as_handled()
					break

func build_hotel_front_auto_door() -> void:
	hotel_front_auto_door = Sprite2D.new()
	hotel_front_auto_door.name = "HotelFrontAutomaticDoor"
	hotel_front_auto_door.centered = false
	hotel_front_auto_door.position = Vector2(850, 566)
	# 红绿素材共用画布、中心轴与缩放，切换时顶部探测仪保持原位。
	hotel_front_auto_door.scale = Vector2(SIDE_DOOR_THICKNESS / 192.0, 64.0 / 768.0)
	add_child(hotel_front_auto_door)
	sync_hotel_front_auto_door_visual()

func sync_hotel_front_auto_door_visual() -> void:
	hotel_front_auto_door.texture = AUTO_DOOR_GREEN if hotel_front_open else AUTO_DOOR_RED
	# 白色侧剖图表示固定门框；玻璃开门后门框仍完整可见，只切换灯色和碰撞。
	hotel_front_auto_door.region_enabled = false

func update_hotel_front_auto_door() -> void:
	var should_open := is_player_in_interaction_range(HOTEL_FRONT_DOOR_CENTER, HOTEL_AUTO_DOOR_RANGE)
	if should_open == hotel_front_open:
		return
	hotel_front_open = should_open
	hotel_front_collision.set_deferred("disabled", hotel_front_open)
	sync_hotel_front_auto_door_visual()
	play_door_sound()
	queue_redraw()

func build_bounty_front_auto_door() -> void:
	bounty_front_auto_door = Sprite2D.new()
	bounty_front_auto_door.name = "BountyHallFrontAutomaticDoor"
	bounty_front_auto_door.centered = false
	bounty_front_auto_door.position = BOUNTY_AUTO_DOOR_RECT.position
	bounty_front_auto_door.scale = Vector2(
		BOUNTY_AUTO_DOOR_RECT.size.x / 192.0,
		BOUNTY_AUTO_DOOR_RECT.size.y / 768.0,
	)
	add_child(bounty_front_auto_door)
	sync_bounty_front_auto_door_visual()

func sync_bounty_front_auto_door_visual() -> void:
	bounty_front_auto_door.texture = AUTO_DOOR_GREEN if bounty_front_open else AUTO_DOOR_RED
	bounty_front_auto_door.region_enabled = false

func update_bounty_front_auto_door() -> void:
	var should_open := is_player_in_interaction_range(BOUNTY_AUTO_DOOR_CENTER, BOUNTY_AUTO_DOOR_RANGE)
	if should_open == bounty_front_open:
		return
	bounty_front_open = should_open
	bounty_front_collision.set_deferred("disabled", bounty_front_open)
	sync_bounty_front_auto_door_visual()
	play_door_sound()
	queue_redraw()

func is_player_in_interaction_range(target: Vector2, interaction_range: float = MOUSE_INTERACTION_RANGE) -> bool:
	return player.global_position.distance_to(target) <= interaction_range

func is_player_inside_elevator() -> bool:
	return player.global_position.x >= 92.0 and player.global_position.x <= 225.0 and absf(player.global_position.y - elevator_y) < 28.0

func is_player_inside_department_store_elevator() -> bool:
	return (
		player.global_position.x >= DEPARTMENT_STORE_ELEVATOR_LEFT
		and player.global_position.x <= DEPARTMENT_STORE_ELEVATOR_RIGHT
		and absf(player.global_position.y - department_store_elevator_y) < 28.0
	)

func is_player_inside_bounty_elevator() -> bool:
	return (
		player.global_position.x >= BOUNTY_ELEVATOR_LEFT
		and player.global_position.x <= BOUNTY_ELEVATOR_RIGHT
		and absf(player.global_position.y - bounty_elevator_y) < 28.0
	)

func update_elevator_controls(delta: float) -> void:
	if not elevator_moving:
		var horizontal := Input.get_axis("move_left", "move_right")
		player.global_position.x += horizontal * 270.0 * delta
		player.show_external_horizontal_movement(horizontal, delta)
		# 电梯内原先直接改坐标会绕过剖面门碰撞，造成只能进不能出。
		# 当前楼层门没被房卡解锁并右键打开时，把玩家严格限制在门外侧。
		var exit_open := is_elevator_side_door_open()
		var elevator_right_limit := 245.0 if exit_open else 187.0
		player.global_position.x = clampf(player.global_position.x, 92.0, elevator_right_limit)
		if player.global_position.x < 92.0 or (exit_open and player.global_position.x > 225.0):
			return
		if Input.is_action_just_pressed("move_up") and elevator_floor < HOTEL_ELEVATOR_LEVELS.size() - 1:
			elevator_target_floor = elevator_floor + 1
			elevator_moving = true
			play_elevator_sound(ELEVATOR_UP_SOUND)
		elif Input.is_action_just_pressed("move_down") and elevator_floor > 0:
			elevator_target_floor = elevator_floor - 1
			elevator_moving = true
			play_elevator_sound(ELEVATOR_DOWN_SOUND)
	if elevator_moving:
		player.show_external_horizontal_movement(0.0, delta)
		var target_y: float = HOTEL_ELEVATOR_LEVELS[elevator_target_floor]
		elevator_y = move_toward(elevator_y, target_y, 230.0 * delta)
		player.global_position = Vector2(clampf(player.global_position.x, 105.0, 183.0), elevator_y - 2.0)
		if is_equal_approx(elevator_y, target_y):
			elevator_floor = elevator_target_floor
			elevator_moving = false
			# 到站时只读取目标楼层自己的门；其他楼层开门不能放行当前出口。
			if not side_door_is_open_for_floor(elevator_floor):
				player.global_position.x = minf(player.global_position.x, 175.0)
			player.set_floor_height(elevator_y)

func update_department_store_elevator_controls(delta: float) -> void:
	if not department_store_elevator_moving:
		# 电梯前后完全敞开；到站后玩家可直接从左右任意一侧走出。
		var horizontal := Input.get_axis("move_left", "move_right")
		player.global_position.x += horizontal * 270.0 * delta
		player.show_external_horizontal_movement(horizontal, delta)
		if (
			player.global_position.x < DEPARTMENT_STORE_ELEVATOR_LEFT
			or player.global_position.x > DEPARTMENT_STORE_ELEVATOR_RIGHT
		):
			return
		if Input.is_action_just_pressed("move_up") and department_store_elevator_floor < DEPARTMENT_STORE_ELEVATOR_LEVELS.size() - 1:
			department_store_elevator_target_floor = department_store_elevator_floor + 1
			department_store_elevator_moving = true
			play_elevator_sound(ELEVATOR_UP_SOUND)
		elif Input.is_action_just_pressed("move_down") and department_store_elevator_floor > 0:
			department_store_elevator_target_floor = department_store_elevator_floor - 1
			department_store_elevator_moving = true
			play_elevator_sound(ELEVATOR_DOWN_SOUND)
	if department_store_elevator_moving:
		player.show_external_horizontal_movement(0.0, delta)
		var target_y: float = DEPARTMENT_STORE_ELEVATOR_LEVELS[department_store_elevator_target_floor]
		department_store_elevator_y = move_toward(department_store_elevator_y, target_y, 230.0 * delta)
		player.global_position = Vector2(
			clampf(player.global_position.x, DEPARTMENT_STORE_ELEVATOR_LEFT + 18.0, DEPARTMENT_STORE_ELEVATOR_RIGHT - 18.0),
			department_store_elevator_y - 2.0,
		)
		if is_equal_approx(department_store_elevator_y, target_y):
			department_store_elevator_floor = department_store_elevator_target_floor
			department_store_elevator_moving = false
			player.set_floor_height(department_store_elevator_y)

func update_bounty_elevator_controls(delta: float) -> void:
	if not bounty_elevator_moving:
		var horizontal := Input.get_axis("move_left", "move_right")
		var previous_x := player.global_position.x
		# 乘梯时停用了玩家物理循环，横移仍须检测碰撞，遵守每层各自的墙和出口。
		player.move_and_collide(Vector2(horizontal * 270.0 * delta, 0.0))
		player.show_external_horizontal_movement(signf(player.global_position.x - previous_x), delta)
		if player.global_position.x < BOUNTY_ELEVATOR_LEFT or player.global_position.x > BOUNTY_ELEVATOR_RIGHT:
			return
		if Input.is_action_just_pressed("move_up") and bounty_elevator_floor < BOUNTY_FLOOR_LEVELS.size() - 1:
			bounty_elevator_target_floor = bounty_elevator_floor + 1
			bounty_elevator_moving = true
			play_elevator_sound(ELEVATOR_UP_SOUND)
		elif Input.is_action_just_pressed("move_down") and bounty_elevator_floor > 0:
			bounty_elevator_target_floor = bounty_elevator_floor - 1
			bounty_elevator_moving = true
			play_elevator_sound(ELEVATOR_DOWN_SOUND)
	if bounty_elevator_moving:
		player.show_external_horizontal_movement(0.0, delta)
		var target_y: float = BOUNTY_FLOOR_LEVELS[bounty_elevator_target_floor]
		bounty_elevator_y = move_toward(bounty_elevator_y, target_y, 280.0 * delta)
		player.global_position = Vector2(
			clampf(player.global_position.x, BOUNTY_ELEVATOR_LEFT + 16.0, BOUNTY_ELEVATOR_RIGHT - 16.0),
			bounty_elevator_y - 2.0,
		)
		if is_equal_approx(bounty_elevator_y, target_y):
			bounty_elevator_floor = bounty_elevator_target_floor
			bounty_elevator_moving = false
			player.set_floor_height(bounty_elevator_y)

func update_bounty_camera(delta: float) -> void:
	var camera: Camera2D = $Player/Camera2D
	var on_fourth_floor := player.global_position.x >= BOUNTY_BUILDING_LEFT \
		and player.global_position.x <= BOUNTY_ELEVATOR_RIGHT \
		and player.global_position.y <= BOUNTY_FLOOR_LEVELS[3] + 24.0
	var on_hotel_light_rail_floor := player.global_position.x >= 78.0 \
		and player.global_position.x <= 868.0 \
		and player.global_position.y <= HOTEL_LIGHT_RAIL_FLOOR_Y + 24.0
	var target_zoom := Vector2(0.5, 0.5) if on_fourth_floor else Vector2.ONE
	var target_offset_y := -660.0 if on_fourth_floor else (-100.0 if on_hotel_light_rail_floor else 0.0)
	camera.zoom = camera.zoom.lerp(target_zoom, clampf(delta * 3.2, 0.0, 1.0))
	camera.position.y = move_toward(camera.position.y, target_offset_y, 900.0 * delta)

func is_elevator_side_door_open() -> bool:
	return side_door_is_open_for_floor(elevator_floor)

func side_door_is_open_for_floor(floor_index: int) -> bool:
	# 一层大堂没有客房剖面门；其余楼层必须匹配该层自己的门和房卡。
	if floor_index <= 0:
		return true
	# 顶部轻轨层是公共区域，电梯到站后直接向右开放，不需要房卡。
	if floor_index == HOTEL_ELEVATOR_LEVELS.size() - 1:
		return true
	for door in room_doors:
		if door.side and int(door.floor) == floor_index:
			var tag := StringName("room_%02d" % door.number)
			return GameState.can_open(tag) and opened_room_doors.get(tag, false)
	return false

func build_room_doors() -> void:
	room_doors.clear()
	# 二至五层：奇数号靠电梯（剖面门），偶数号在走廊内（正面门）。
	for floor_index in range(1, 5):
		var side_number := floor_index * 2 - 1
		room_doors.append({"number": side_number, "floor": floor_index, "rect": Rect2(202, FLOOR_LEVELS[floor_index] - 64.0, SIDE_DOOR_THICKNESS, 64), "side": true})
		room_doors.append({"number": side_number + 1, "floor": floor_index, "rect": Rect2(650, FLOOR_LEVELS[floor_index] - 58.0, 38, 58), "side": false})
	room_doors.append({"number": 9, "floor": 5, "rect": Rect2(202, FLOOR_LEVELS[5] - 64.0, SIDE_DOOR_THICKNESS, 64), "side": true})
	room_doors.append({"number": 10, "floor": 6, "rect": Rect2(202, FLOOR_LEVELS[6] - 64.0, SIDE_DOOR_THICKNESS, 64), "side": true})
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
	sync_side_door_collisions()

func sync_side_door_collisions() -> void:
	# 每次切换都重算所有楼层，避免一个楼层的开门状态误用到另一层碰撞箱。
	for door in room_doors:
		if not door.side or not door.has("collision"):
			continue
		var tag := StringName("room_%02d" % door.number)
		var collision: CollisionShape2D = door.collision
		var should_open: bool = GameState.can_open(tag) and bool(opened_room_doors.get(tag, false))
		collision.set_deferred("disabled", should_open)

func build_bounty_exchange_prompt() -> void:
	bounty_exchange_prompt = Label.new()
	bounty_exchange_prompt.name = "BountyExchangePrompt"
	bounty_exchange_prompt.text = "按F键可以兑换"
	bounty_exchange_prompt.size = Vector2(260, 30)
	bounty_exchange_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bounty_exchange_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bounty_exchange_prompt.add_theme_font_size_override("font_size", 18)
	bounty_exchange_prompt.add_theme_color_override("font_color", Color("#fff1c9"))
	bounty_exchange_prompt.add_theme_color_override("font_outline_color", Color("#18202a"))
	bounty_exchange_prompt.add_theme_constant_override("outline_size", 4)
	ui.add_child(bounty_exchange_prompt)
	bounty_exchange_prompt.hide()

func can_exchange_at_bounty_counter() -> bool:
	if GameState.is_dead or get_tree().paused or portal_transfer_started:
		return false
	if ui.inventory_open or ui.trade_open or shop.is_open:
		return false
	# 脚下向上取一点，地板与柜台底边同高时也属于图片覆盖范围。
	return BOUNTY_EXCHANGE_COUNTER_RECT.has_point(player.global_position - Vector2(0, 1))

func update_bounty_exchange_prompt() -> void:
	bounty_exchange_prompt.visible = can_exchange_at_bounty_counter()
	if not bounty_exchange_prompt.visible:
		return
	# 提示放在 HUD 层保持清晰，同时跟随玩家头顶与摄像机位置。
	var head_in_viewport := player.get_global_transform_with_canvas() * Vector2(0, -62)
	var head_in_ui := ui.get_global_transform_with_canvas().affine_inverse() * head_in_viewport
	bounty_exchange_prompt.position = head_in_ui - Vector2(bounty_exchange_prompt.size.x * 0.5, bounty_exchange_prompt.size.y + 8.0)

func interact() -> void:
	if can_exchange_at_bounty_counter():
		GameState.redeem_bounty_items()
		return
	# 房间窗户可独立开关。
	for door in room_doors:
		var window_position: Vector2 = door.rect.position + HOTEL_WINDOW_OFFSET
		if is_player_in_interaction_range(window_position):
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
	draw_city_shadows()
	draw_hotel()
	draw_department_store()
	draw_international_bounty_building()
	draw_active_portal(CITY_PORTAL_RECT)

func draw_active_portal(target_rect: Rect2) -> void:
	var frame_index := int(portal_animation_time / PORTAL_FRAME_DURATION) % PORTAL_FRAME_COUNT
	draw_texture_rect(ACTIVE_PORTAL_FRAMES[frame_index], target_rect, false)

func draw_biomes() -> void:
	# 远处红蓝楼房固定在屏幕坐标；近景地面和建筑随摄像机移动。
	var inverse_canvas := get_viewport().get_canvas_transform().affine_inverse()
	var visible_origin := inverse_canvas * Vector2.ZERO
	var visible_end := inverse_canvas * get_viewport_rect().size
	draw_texture_rect(CITY_BACKGROUND, Rect2(visible_origin, visible_end - visible_origin), false)
	draw_celestial_cycle(visible_origin)
	draw_tiled_strip(STONE_PLATFORM, Rect2(WORLD_GROUND.position.x, WORLD_GROUND.position.y, WORLD_GROUND.size.x, 62), 62.0)

func draw_celestial_cycle(visible_origin: Vector2) -> void:
	var fraction := GameState.day_fraction()
	if fraction >= 0.22 and fraction <= 0.78:
		var progress := clampf((fraction - 0.22) / 0.56, 0.0, 1.0)
		var center := visible_origin + Vector2(
			lerpf(70.0, 1210.0, progress),
			390.0 - sin(progress * PI) * 320.0,
		)
		var warmth := 1.0 - GameState.sun_elevation()
		var sun_color := Color("#fff1a8").lerp(Color("#f29a57"), warmth * 0.72)
		draw_circle(center, 34.0, Color(sun_color, 0.10))
		draw_circle(center, 24.0, Color(sun_color, 0.22))
		draw_circle(center, 14.0, sun_color)
	else:
		var night_progress := (fraction - 0.75) / 0.5 if fraction >= 0.75 else (fraction + 0.25) / 0.5
		night_progress = clampf(night_progress, 0.0, 1.0)
		var moon_center := visible_origin + Vector2(
			lerpf(70.0, 1210.0, night_progress),
			385.0 - sin(night_progress * PI) * 295.0,
		)
		draw_circle(moon_center, 18.0, Color(0.72, 0.80, 0.96, 0.16))
		draw_circle(moon_center, 10.0, Color("#dbe3ef"))

func draw_city_shadows() -> void:
	# 影子直接画进世界背景层：柔边外影、实体核心和收窄远端形成伪 3D 透视。
	draw_projected_shadow(Vector2(473, GROUND_Y), 790.0, 740.0)
	draw_projected_shadow(Vector2((DEPARTMENT_STORE_LEFT + DEPARTMENT_STORE_RIGHT) * 0.5, GROUND_Y), DEPARTMENT_STORE_RIGHT - DEPARTMENT_STORE_LEFT, 900.0)
	draw_projected_shadow(Vector2((BOUNTY_BUILDING_LEFT + BOUNTY_BUILDING_RIGHT) * 0.5, GROUND_Y), BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 2200.0)
	draw_projected_shadow(Vector2(CITY_PORTAL_RECT.get_center().x, CITY_PORTAL_RECT.end.y), 92.0, 153.0)
	draw_projected_shadow(player.global_position, 28.0, 62.0)

func draw_projected_shadow(anchor: Vector2, object_width: float, object_height: float) -> void:
	var height_factor := clampf(object_height / 90.0, 0.45, 2.2)
	var length := GameState.shadow_length() * height_factor
	var direction := GameState.sun_horizontal_direction()
	var offset := Vector2(direction * length, minf(66.0, 7.0 + length * 0.18))
	var far_width := maxf(8.0, object_width * 0.22)
	var opacity := GameState.shadow_opacity()
	var outer := PackedVector2Array([
		anchor + Vector2(-object_width * 0.5 - 5.0, 0),
		anchor + Vector2(object_width * 0.5 + 5.0, 0),
		anchor + offset + Vector2(far_width * 0.5 + 9.0, 5.0),
		anchor + offset + Vector2(-far_width * 0.5 - 9.0, 5.0),
	])
	var core := PackedVector2Array([
		anchor + Vector2(-object_width * 0.5, 0),
		anchor + Vector2(object_width * 0.5, 0),
		anchor + offset + Vector2(far_width * 0.5, 0),
		anchor + offset + Vector2(-far_width * 0.5, 0),
	])
	draw_colored_polygon(outer, Color(0.08, 0.09, 0.13, opacity * 0.24))
	draw_colored_polygon(core, Color(0.055, 0.065, 0.09, opacity))

func draw_hotel() -> void:
	# 酒店直接嵌在迷雾都市中：左侧电梯井、右侧临街入口。
	draw_rect(Rect2(78, HOTEL_LIGHT_RAIL_TOP_Y, 790, 1228), Color(0.10, 0.09, 0.075, 0.96))
	# 客房正面使用木墙；低层左右分房，顶部两层各是一间通房。
	for floor_index in range(1, FLOOR_LEVELS.size()):
		var room_top := FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT
		var room_height := FLOOR_HEIGHT - 8.0
		if floor_index <= 4:
			draw_texture_rect(WOOD_BACK_WALL, Rect2(236, room_top, 312, room_height), false)
			draw_texture_rect(WOOD_BACK_WALL, Rect2(562, room_top, 306, room_height), false)
		else:
			draw_texture_rect(WOOD_BACK_WALL, Rect2(236, room_top, 632, room_height), false)
	# 新增轻轨层：左侧售票柜台，右侧使用带左侧墙内通道的列车隧道 v5。
	draw_texture_rect(LIGHT_RAIL_TICKET_OFFICE, LIGHT_RAIL_TICKET_OFFICE_RECT, false)
	draw_texture_rect(LIGHT_RAIL_TUNNEL_TRAIN, LIGHT_RAIL_TUNNEL_TRAIN_RECT, false)
	for floor_y in FLOOR_LEVELS:
		draw_tiled_strip(WOOD_FLOOR, Rect2(205, floor_y - 8, 663, 18), 18.0)
	draw_tiled_strip(STONE_PLATFORM, Rect2(205, HOTEL_LIGHT_RAIL_FLOOR_Y - 8, 663, 18), 18.0)
	# 二至五层的房内隔墙改用木墙剖面，实体碰撞保持原尺寸。
	for floor_index in range(1, 5):
		var wall_top := FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT
		draw_texture_rect(WOOD_WALL_SECTION, Rect2(548, wall_top, 14, FLOOR_HEIGHT), false)
	# 电梯井保持石质，不铺木板。
	draw_rect(Rect2(92, HOTEL_LIGHT_RAIL_TOP_Y, 104, 1210), Color("#252b2b"))
	# 酒店最外圈改用石墙剖面，顶部使用同系列石质屋顶。
	draw_vertical_texture_strip(STONE_WALL_SECTION, Rect2(78, HOTEL_LIGHT_RAIL_TOP_Y, 22, 1210))
	draw_vertical_texture_strip(STONE_WALL_SECTION, Rect2(846, HOTEL_LIGHT_RAIL_TOP_Y, 22, 540.0 - HOTEL_LIGHT_RAIL_TOP_Y))
	draw_texture_rect(STONE_ROOF_SECTION, Rect2(78, HOTEL_LIGHT_RAIL_TOP_Y, 790, 28), false)
	# 临街剖面门上方补齐石质门楣；正面门本来就贴在墙上，不额外覆盖。
	draw_texture_rect(STONE_WALL_SECTION, Rect2(846, 540, 22, 26), false)
	draw_texture_rect(ELEVATOR_GATE, Rect2(105, elevator_y - 68, 78, 68), false)
	# 临街自动门由独立精灵绘制白色门板及红绿探测灯。
	# 大堂经理和柜台保持在一层净高以内。
	draw_texture_rect(MANAGER, Rect2(707, 565, 108, 61), false)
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
	draw_hotel_vertical_sign()
	for door in room_doors:
		var rect: Rect2 = door.rect
		var door_ceiling_y: float = FLOOR_LEVELS[door.floor] - FLOOR_HEIGHT
		var lintel_height := maxf(0.0, rect.position.y - door_ceiling_y)
		if door.side and lintel_height > 0.0:
			draw_texture_rect(WOOD_WALL_SECTION, Rect2(rect.position.x, door_ceiling_y, rect.size.x, lintel_height), false)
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
		var window_position: Vector2 = rect.position + HOTEL_WINDOW_OFFSET
		var window_key := "window_%02d" % door.number
		# 关闭时也保留完整窗框素材，只压暗玻璃；不再用蓝灰色方块冒充窗户。
		var window_rect := Rect2(window_position, Vector2(42, 42))
		draw_texture_rect(WINDOW_OPEN, window_rect, false)
		if not opened_windows.get(window_key, false):
			# 默认关闭：在窗框内绘制两扇闭合玻璃和中央接缝。
			draw_rect(Rect2(window_position + Vector2(6, 7), Vector2(14, 29)), Color("#34464d"))
			draw_rect(Rect2(window_position + Vector2(22, 7), Vector2(14, 29)), Color("#34464d"))
			draw_line(window_position + Vector2(21, 6), window_position + Vector2(21, 37), Color("#151c1f"), 2.0)

func draw_hotel_vertical_sign() -> void:
	# 竖牌挂在酒店外部，左边缘紧贴右侧石墙，并对齐 09、10 号房的高度交界。
	var rect := HOTEL_VERTICAL_SIGN_RECT
	draw_rect(Rect2(rect.position + Vector2(3, 4), rect.size), Color(0.02, 0.025, 0.03, 0.62))
	# 从现有横向木墙正中央裁一块，旋转 90 度作为竖牌本体。
	var source_size := WOOD_BACK_WALL.get_size()
	var source_rect := Rect2(
		Vector2(source_size.x * 0.5 - 350.0, source_size.y * 0.5 - 243.0),
		Vector2(700.0, 486.0),
	)
	draw_set_transform(rect.get_center(), PI * 0.5)
	draw_texture_rect_region(WOOD_BACK_WALL, Rect2(-62, -43, 124, 86), source_rect)
	draw_set_transform(Vector2.ZERO, 0.0)
	draw_rect(rect, Color("#252127"), false, 4.0)
	draw_rect(rect.grow(-7.0), Color("#4b2d21"), false, 2.0)
	var font := ThemeDB.fallback_font
	# 左列英文、右列中文；两列均沿竖牌高度排开并尽量占满牌面。
	var english_letters := ["H", "O", "T", "E", "L"]
	for letter_index in english_letters.size():
		draw_string(
			font,
			Vector2(rect.position.x + 8.0, rect.position.y + 25.0 + letter_index * 20.0),
			english_letters[letter_index],
			HORIZONTAL_ALIGNMENT_CENTER,
			31.0,
			18,
			Color("#f3ddb0"),
		)
	var chinese_letters := ["酒", "店"]
	for letter_index in chinese_letters.size():
		draw_string(
			font,
			Vector2(rect.position.x + 44.0, rect.position.y + 49.0 + letter_index * 47.0),
			chinese_letters[letter_index],
			HORIZONTAL_ALIGNMENT_CENTER,
			34.0,
			31,
			Color("#f3ddb0"),
		)

func draw_department_store() -> void:
	# 石阶最高点与百货大楼最低点相隔 110 像素，中央电梯连接这段高度。
	draw_rect(
		Rect2(DEPARTMENT_STORE_LEFT, -360, DEPARTMENT_STORE_RIGHT - DEPARTMENT_STORE_LEFT, 770),
		Color(0.10, 0.09, 0.075, 0.96),
	)
	for step in DEPARTMENT_STORE_STEPS:
		draw_stone_step(step)
	for floor_index in range(DEPARTMENT_STORE_FLOOR_LEVELS.size()):
		var floor_top := DEPARTMENT_STORE_FLOOR_LEVELS[floor_index] - FLOOR_HEIGHT
		draw_texture_rect(
			WOOD_BACK_WALL,
			Rect2(DEPARTMENT_STORE_INNER_LEFT, floor_top, DEPARTMENT_STORE_ELEVATOR_LEFT - DEPARTMENT_STORE_INNER_LEFT, FLOOR_HEIGHT - 8.0),
			false,
		)
		draw_texture_rect(
			WOOD_BACK_WALL,
			Rect2(DEPARTMENT_STORE_ELEVATOR_RIGHT, floor_top, DEPARTMENT_STORE_INNER_RIGHT - DEPARTMENT_STORE_ELEVATOR_RIGHT, FLOOR_HEIGHT - 8.0),
			false,
		)
	# 中央井道从地面入口一直贯穿到七层，不绘制任何门页。
	draw_rect(
		Rect2(DEPARTMENT_STORE_ELEVATOR_LEFT, -332, DEPARTMENT_STORE_ELEVATOR_RIGHT - DEPARTMENT_STORE_ELEVATOR_LEFT, 852),
		Color("#202728"),
	)
	# 井道入口下方填满石砖，顶部正好与最高台阶和电梯入口齐平。
	draw_stone_step(DEPARTMENT_STORE_ELEVATOR_BASE)
	for floor_y in DEPARTMENT_STORE_FLOOR_LEVELS:
		draw_tiled_strip(
			WOOD_FLOOR,
			Rect2(DEPARTMENT_STORE_INNER_LEFT, floor_y - 8, DEPARTMENT_STORE_ELEVATOR_LEFT - DEPARTMENT_STORE_INNER_LEFT, 18),
			18.0,
		)
		draw_tiled_strip(
			WOOD_FLOOR,
			Rect2(DEPARTMENT_STORE_ELEVATOR_RIGHT, floor_y - 8, DEPARTMENT_STORE_INNER_RIGHT - DEPARTMENT_STORE_ELEVATOR_RIGHT, 18),
			18.0,
		)
	# 一层左侧为武器/弹药货架、右侧为售货员柜台；二层起使用白色贴纸货架。
	draw_department_store_shelves()
	# 外圈使用石墙与平顶，不绘制酒店式三角尖顶。
	draw_vertical_texture_strip(STONE_WALL_SECTION, Rect2(DEPARTMENT_STORE_LEFT, -332, 22, 742))
	draw_vertical_texture_strip(STONE_WALL_SECTION, Rect2(DEPARTMENT_STORE_RIGHT - 22, -332, 22, 742))
	draw_texture_rect(
		STONE_ROOF_SECTION,
		Rect2(DEPARTMENT_STORE_LEFT, -360, DEPARTMENT_STORE_RIGHT - DEPARTMENT_STORE_LEFT, 28),
		false,
	)
	# 电梯轿厢只画开放框架和承重平台，不在左右两侧安装门。
	draw_rect(
		Rect2(DEPARTMENT_STORE_ELEVATOR_LEFT + 10, department_store_elevator_y - 72, DEPARTMENT_STORE_ELEVATOR_RIGHT - DEPARTMENT_STORE_ELEVATOR_LEFT - 20, 72),
		Color("#7d8988"),
		false,
		3.0,
	)
	draw_tiled_strip(
		STONE_PLATFORM,
		Rect2(DEPARTMENT_STORE_ELEVATOR_LEFT + 8, department_store_elevator_y - 8, DEPARTMENT_STORE_ELEVATOR_RIGHT - DEPARTMENT_STORE_ELEVATOR_LEFT - 16, 16),
		16.0,
	)
	draw_department_store_name()

func draw_department_store_name() -> void:
	# 在最底层左右楼梯的内边缘之间自动选字号，不拉伸字体本身。
	var text := "百货大楼"
	var font := ThemeDB.fallback_font
	var available_width := DEPARTMENT_STORE_ELEVATOR_BASE.size.x
	var font_size := 8
	for candidate_size in range(8, 42):
		if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, candidate_size).x > available_width:
			break
		font_size = candidate_size
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var position := Vector2(
		DEPARTMENT_STORE_ELEVATOR_BASE.get_center().x - text_size.x * 0.5,
		DEPARTMENT_STORE_ELEVATOR_BASE.get_center().y + text_size.y * 0.35,
	)
	draw_string(font, position + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.05, 0.06, 0.07, 0.72))
	draw_string(font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#f1d59b"))

func draw_international_bounty_building() -> void:
	# 四层实际层高依次为 220、440、220、1320 像素。
	var first_rect := Rect2(BOUNTY_BUILDING_LEFT, 410, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 220)
	var second_rect := Rect2(BOUNTY_BUILDING_LEFT, -30, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 440)
	var third_rect := Rect2(BOUNTY_BUILDING_LEFT, -250, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 220)
	var board_rect := Rect2(BOUNTY_BUILDING_LEFT, BOUNTY_BUILDING_TOP, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 1320)
	draw_texture_rect(WOOD_BACK_WALL, first_rect, false, Color(0.74, 0.68, 0.58, 1.0))
	draw_texture_rect(WOOD_BACK_WALL, second_rect, false, Color(0.70, 0.65, 0.57, 1.0))
	draw_texture_rect(WOOD_BACK_WALL, third_rect, false, Color(0.46, 0.45, 0.45, 1.0))
	draw_bounty_mosaic(third_rect)
	draw_rect(board_rect, Color("#202226"))
	draw_rect(board_rect.grow(-18.0), Color("#34302c"), false, 6.0)
	for floor_y in BOUNTY_FLOOR_LEVELS:
		draw_tiled_strip(WOOD_FLOOR, Rect2(BOUNTY_BUILDING_LEFT, floor_y - 8.0, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 18.0), 18.0)
	draw_texture_rect(STONE_ROOF_SECTION, Rect2(BOUNTY_BUILDING_LEFT, BOUNTY_BUILDING_TOP, BOUNTY_BUILDING_RIGHT - BOUNTY_BUILDING_LEFT, 28), false)
	draw_vertical_texture_strip(STONE_WALL_SECTION, Rect2(BOUNTY_BUILDING_LEFT, BOUNTY_BUILDING_TOP, 22, 2200))
	# 电梯左侧是各层通往大厅的入口，不绘制外墙。
	# 一层留出临街入口；名称直接绘制在入口上方。
	draw_rect(Rect2(BOUNTY_BUILDING_LEFT, 535, 22, 95), Color("#121416"))
	draw_string(ThemeDB.fallback_font, Vector2(BOUNTY_BUILDING_LEFT + 58, 462), "国际赏金大楼", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#f0d49a"))
	draw_string(ThemeDB.fallback_font, Vector2(BOUNTY_BUILDING_LEFT + 58, 494), "INTERNATIONAL BOUNTY HALL", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#b9a47e"))
	# 四联兑换柜台没有碰撞体，玩家可从正面穿过。右边缘距电梯左侧恰好 110 像素。
	draw_texture_rect(BOUNTY_EXCHANGE_COUNTER, BOUNTY_EXCHANGE_COUNTER_RECT, false)
	draw_bounty_board(board_rect)
	draw_bounty_elevator()

func draw_bounty_mosaic(rect: Rect2) -> void:
	# 第三层使用不规则方块覆盖，明确呈现马赛克而不是模糊拉伸。
	var colors: Array[Color] = [Color("#514c4b"), Color("#625957"), Color("#403f42"), Color("#736461")]
	var block_size := Vector2(34, 28)
	var row := 0
	var y := rect.position.y
	while y < rect.end.y:
		var column := 0
		var x := rect.position.x
		while x < rect.end.x:
			var block_rect := Rect2(x, y, minf(block_size.x, rect.end.x - x), minf(block_size.y, rect.end.y - y))
			draw_rect(block_rect, colors[(row * 3 + column * 5) % colors.size()])
			draw_rect(block_rect, Color(0.08, 0.08, 0.09, 0.45), false, 1.0)
			x += block_size.x
			column += 1
		y += block_size.y
		row += 1
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x + 40, rect.get_center().y), "保密区域", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.92, 0.89, 0.84, 0.72))

func draw_bounty_board(board_rect: Rect2) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(board_rect.position.x + 48, board_rect.position.y + 210), "赏金公示栏", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color("#f3d48d"))
	draw_string(ThemeDB.fallback_font, Vector2(board_rect.position.x + 50, board_rect.position.y + 244), "已发现怪物档案", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#aa9b83"))
	var monster_kinds: Array = GameState.MONSTER_TYPES.keys()
	var card_width := 260.0
	var card_height := 390.0
	var card_gap := 28.0
	for monster_index in monster_kinds.size():
		var kind: StringName = monster_kinds[monster_index]
		var card_rect := Rect2(
			board_rect.position + Vector2(50.0 + monster_index * (card_width + card_gap), 286.0),
			Vector2(card_width, card_height),
		)
		draw_bounty_monster_card(kind, card_rect)

func draw_bounty_monster_card(kind: StringName, rect: Rect2) -> void:
	var definition: Dictionary = GameState.monster_definition(kind)
	var attack_kind := StringName(definition.get("attack_kind", &""))
	var attack_definition: Dictionary = CombatWeaponRules.DEFINITIONS.get(attack_kind, {})
	draw_rect(rect, Color("#17191c"))
	draw_rect(rect, Color("#a9936d"), false, 4.0)
	var texture: Texture2D = BOUNTY_MONSTER_TEXTURES.get(kind)
	if texture != null:
		draw_texture_contained(texture, Rect2(rect.position + Vector2(38, 24), Vector2(rect.size.x - 76, 170)))
	else:
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(78, 118), "暂无图像", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#81796d"))
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(0, 226), str(definition.get("name", kind)), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 28, Color("#f1dfb7"))
	draw_string(
		ThemeDB.fallback_font,
		rect.position + Vector2(0, 272),
		"血量 %d　攻击力 %d" % [int(definition.get("max_health", 0)), int(attack_definition.get("damage", 0))],
		HORIZONTAL_ALIGNMENT_CENTER,
		rect.size.x,
		19,
		Color("#d4c7ad"),
	)
	draw_line(rect.position + Vector2(24, 306), rect.position + Vector2(rect.size.x - 24, 306), Color("#665b49"), 2.0)
	var reward := GameState.bounty_reward(kind)
	var bounty_text := "赏金：%d S币" % reward if reward > 0 else "赏金：　　S币"
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(0, 350), bounty_text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 20, Color("#f0c96f"))

func draw_texture_contained(texture: Texture2D, target: Rect2) -> void:
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var scale_factor := minf(target.size.x / texture_size.x, target.size.y / texture_size.y)
	var draw_size := texture_size * scale_factor
	var draw_rect := Rect2(target.get_center() - draw_size * 0.5, draw_size)
	draw_texture_rect(texture, draw_rect, false)

func draw_bounty_elevator() -> void:
	# 电梯贴建筑最右侧外墙；第四层只在地板边缘停靠，不让井道贯穿公示区。
	draw_rect(Rect2(BOUNTY_ELEVATOR_LEFT, -330, BOUNTY_ELEVATOR_RIGHT - BOUNTY_ELEVATOR_LEFT, 960), Color("#202728"))
	# 轿厢只画顶框，左侧留作出入口；右侧由固定石墙封闭。
	draw_polyline(
		PackedVector2Array([
			Vector2(BOUNTY_ELEVATOR_LEFT + 8, bounty_elevator_y - 78),
			Vector2(BOUNTY_ELEVATOR_RIGHT - 8, bounty_elevator_y - 78),
		]),
		Color("#8c9693"),
		3.0,
	)
	draw_tiled_strip(
		STONE_PLATFORM,
		Rect2(BOUNTY_ELEVATOR_LEFT + 6, bounty_elevator_y - 8, BOUNTY_ELEVATOR_RIGHT - BOUNTY_ELEVATOR_LEFT - 12, 16),
		16.0,
	)
	# 整个井道右侧显示连续石墙；石砖、实色底和碰撞共用同一范围。
	draw_rect(BOUNTY_ELEVATOR_RIGHT_WALL, Color("#616b74"))
	draw_vertical_texture_strip(STONE_WALL_SECTION, BOUNTY_ELEVATOR_RIGHT_WALL)

func draw_stone_step(step: Rect2) -> void:
	# 先铺不透明石质底层，再叠石砖纹理，封住透明边缘及上下左右接缝。
	draw_rect(step, Color("#46545a"))
	var band_y := step.position.y
	while band_y < step.end.y:
		var band_height := minf(22.0, step.end.y - band_y)
		draw_tiled_strip(STONE_PLATFORM, Rect2(step.position.x, band_y, step.size.x, band_height), band_height)
		band_y += 22.0

func draw_department_store_shelves() -> void:
	var shelf_x_positions: Array[float] = [1130.0, 1272.0, 1568.0, 1710.0]
	# 一层左侧陈列匕首、子弹和手枪，每种商品各占一列。
	var first_floor_y := DEPARTMENT_STORE_FLOOR_LEVELS[0] - 80.0
	draw_stocked_department_store_shelf(Rect2(1130, first_floor_y, 120, 80), STORE_DAGGER, STORE_AMMO)
	draw_department_store_shelf(Rect2(1272, first_floor_y, 120, 80))
	for bottom_offset: float in [36.0, 60.0, 80.0]:
		draw_store_shelf_item(STORE_GUN, Vector2(1302, first_floor_y + bottom_offset), true)
	# 电梯右手边放新版柜台和柜台内售货员。
	draw_department_store_counter(STORE_COUNTER_RECT)

	for floor_index in range(1, DEPARTMENT_STORE_FLOOR_LEVELS.size()):
		var shelf_y := DEPARTMENT_STORE_FLOOR_LEVELS[floor_index] - 80.0
		for shelf_position_index in shelf_x_positions.size():
			var shelf_x := shelf_x_positions[shelf_position_index]
			var shelf_rect := Rect2(shelf_x, shelf_y, 120, 80)
			if floor_index == 1 and shelf_position_index == 0:
				# 二层也只用一个货架：面包与汉堡各占唯一一列，三个层板摆满。
				draw_stocked_department_store_shelf(shelf_rect, STORE_BREAD, STORE_GIANT_BURGER)
			else:
				draw_department_store_shelf(shelf_rect)

func draw_stocked_department_store_shelf(rect: Rect2, left_item: Texture2D, right_item: Texture2D) -> void:
	draw_department_store_shelf(rect)
	# 三个数值是三块实际承重板的顶面，不是三个空白格的中心。
	var shelf_bottom_offsets: Array[float] = [36.0, 60.0, 80.0]
	for bottom_offset in shelf_bottom_offsets:
		draw_store_shelf_item(left_item, Vector2(rect.position.x + 30.0, rect.position.y + bottom_offset), true)
		draw_store_shelf_item(right_item, Vector2(rect.position.x + 90.0, rect.position.y + bottom_offset), false)

func draw_store_shelf_item(texture: Texture2D, bottom_center: Vector2, wide: bool) -> void:
	# 不再裁切图标；完整 PNG 整体向上抬一条长横线的视觉高度，保留所有边缘与透明留白。
	var item_size := Vector2(36, 18) if wide else Vector2(22, 22)
	var lifted_bottom := bottom_center - Vector2(0, 20)
	draw_texture_rect(
		texture,
		Rect2(lifted_bottom - Vector2(item_size.x * 0.5, item_size.y), item_size),
		false,
	)

func draw_department_store_shelf(rect: Rect2) -> void:
	# v3 原图的孔洞里带有不透明白底。按原图分片只绘制金属构件，孔洞直接透出后方木墙。
	var source_size := DEPARTMENT_STORE_SHELF.get_size()
	var source_parts: Array[Rect2] = [
		Rect2(78, 42, 1384, 138),   # 顶梁、角帽和上方贴纸
		Rect2(74, 42, 126, 930),    # 左立柱和底脚
		Rect2(690, 140, 152, 832),  # 中央分隔柱
		Rect2(1340, 42, 126, 930),  # 右立柱和底脚
		Rect2(88, 410, 1370, 82),   # 中层横梁与贴纸
		Rect2(88, 724, 1370, 84),   # 下层横梁与贴纸
	]
	for source_rect in source_parts:
		var normalized_position := source_rect.position / source_size
		var normalized_size := source_rect.size / source_size
		var target_rect := Rect2(
			rect.position + normalized_position * rect.size,
			normalized_size * rect.size,
		)
		draw_texture_rect_region(DEPARTMENT_STORE_SHELF, target_rect, source_rect)

func draw_department_store_counter(rect: Rect2) -> void:
	# 原图两名售货员的手臂内侧带有不透明白块：保留帽子、脸和完整柜台，身体线条按原比例重绘。
	var source_size := DEPARTMENT_STORE_COUNTER.get_size()
	var preserved_parts: Array[Rect2] = [
		Rect2(385, 60, 275, 305),
		Rect2(885, 60, 275, 305),
		Rect2(0, 495, source_size.x, source_size.y - 495),
	]
	for source_rect in preserved_parts:
		var target_rect := Rect2(
			rect.position + source_rect.position / source_size * rect.size,
			source_rect.size / source_size * rect.size,
		)
		draw_texture_rect_region(DEPARTMENT_STORE_COUNTER, target_rect, source_rect)
	var scale_to_rect := rect.size / source_size
	for body_center_x in [520.0, 1015.0]:
		var neck := rect.position + Vector2(body_center_x, 350) * scale_to_rect
		var shoulder := rect.position + Vector2(body_center_x, 375) * scale_to_rect
		var counter_edge := rect.position + Vector2(body_center_x, 505) * scale_to_rect
		var left_hand := rect.position + Vector2(body_center_x - 72, 505) * scale_to_rect
		var right_hand := rect.position + Vector2(body_center_x + 72, 505) * scale_to_rect
		var line_width := maxf(1.4, 17.0 * scale_to_rect.x)
		draw_line(neck, counter_edge, Color("#090909"), line_width, true)
		draw_polyline(PackedVector2Array([shoulder, rect.position + Vector2(body_center_x - 52, 420) * scale_to_rect, left_hand]), Color("#090909"), line_width, true)
		draw_polyline(PackedVector2Array([shoulder, rect.position + Vector2(body_center_x + 52, 420) * scale_to_rect, right_hand]), Color("#090909"), line_width, true)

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

func draw_vertical_texture_strip(texture: Texture2D, target: Rect2) -> void:
	# 竖向墙体素材按原始宽高比重复，最后一段只裁切，避免把石块拉成长条。
	var texture_size := texture.get_size()
	var tile_height := target.size.x * texture_size.y / texture_size.x
	var draw_y := target.position.y
	while draw_y < target.end.y:
		var remaining := target.end.y - draw_y
		var height := minf(tile_height, remaining)
		var source_height := texture_size.y * height / tile_height
		draw_texture_rect_region(
			texture,
			Rect2(target.position.x, draw_y, target.size.x, height),
			Rect2(0, 0, texture_size.x, source_height),
		)
		draw_y += tile_height
