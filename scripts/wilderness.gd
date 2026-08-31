extends Node2D

const WORLD_WIDTH := 3840.0
const VIEW_HEIGHT := 720.0
const FLOOR_Y := 600.0
const WILDERNESS_FLOOR := preload("res://assets/wilderness/pale-soil-red-grass-floor-v3.png")
const STONE_WALL := preload("res://assets/inn/mist-city-inn-stone-wall-section.png")
const STONE_ROOF := preload("res://assets/inn/mist-city-inn-stone-roof-section.png")
const MUSHROOM_SOURCES: Array[Texture2D] = [
	preload("res://assets/wilderness/blood-eye-mushroom-juvenile-pair-v2.png"),
	preload("res://assets/wilderness/blood-eye-mushroom-adult-eye-pair-v4.png"),
	preload("res://assets/wilderness/blood-eye-mushroom-adult-spots-pair-v3.png"),
	preload("res://assets/wilderness/blood-eye-mushroom-adult-rays-pair-v3.png"),
]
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
const PORTAL_RECT := Rect2(50, 461, 136, 139)
const PORTAL_TRIGGER := Rect2(66, 479, 104, 126)
const PORTAL_RETURN_SPAWN := Vector2(235, FLOOR_Y - 2.0)
const PORTAL_FRAME_COUNT := 12
const PORTAL_FRAME_DURATION := 0.11
const WILDERNESS_MUSIC_RESTART_DELAY := 3.0

@onready var player: CharacterBody2D = $Player
@onready var ui: Control = $Interface/GameUI
@onready var wilderness_music: AudioStreamPlayer = $Music
@onready var music_restart_timer: Timer = $MusicRestartTimer

var mushroom_textures: Array[Texture2D] = []
var mushroom_groups: Array[Dictionary] = []
var terrain_platforms: Array[Rect2] = []
var stone_rooms: Array[Rect2] = []
var portal_animation_time := 0.0
var portal_transfer_started := false

func _ready() -> void:
	player.global_position = Vector2(235, FLOOR_Y - 2.0)
	music_restart_timer.wait_time = WILDERNESS_MUSIC_RESTART_DELAY
	wilderness_music.finished.connect(_on_wilderness_music_finished)
	music_restart_timer.timeout.connect(_restart_wilderness_music)
	build_random_terrain_layout()
	build_ground_collision()
	prepare_mushroom_textures()
	build_mushroom_groups()
	queue_redraw()
	if GameState.consume_portal_arrival():
		play_portal_arrival.call_deferred()
	if OS.has_environment("BOUNTY_WILDERNESS_SCREENSHOT"):
		capture_validation_frame.call_deferred()

func _on_wilderness_music_finished() -> void:
	music_restart_timer.start()

func _restart_wilderness_music() -> void:
	wilderness_music.play(0.0)

func capture_validation_frame() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if OS.has_environment("BOUNTY_WILDERNESS_SCREENSHOT_X"):
		player.global_position.x = OS.get_environment("BOUNTY_WILDERNESS_SCREENSHOT_X").to_float()
		$Player/Camera2D.reset_smoothing()
		await get_tree().process_frame
		await get_tree().process_frame
	var output_path := OS.get_environment("BOUNTY_WILDERNESS_SCREENSHOT")
	get_viewport().get_texture().get_image().save_png(output_path)
	get_tree().quit()

func _process(delta: float) -> void:
	portal_animation_time = fmod(portal_animation_time + delta, PORTAL_FRAME_COUNT * PORTAL_FRAME_DURATION)
	if not portal_transfer_started and GameState.can_enter_portal() and PORTAL_TRIGGER.has_point(player.global_position):
		play_portal_departure()
	queue_redraw()

func play_portal_departure() -> void:
	portal_transfer_started = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	var centered_feet := PORTAL_RECT.get_center() + Vector2(0, 31)
	var center_tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	center_tween.tween_property(player, "global_position", centered_feet, 0.35)
	await center_tween.finished
	await player.play_portal_disassembly()
	GameState.prepare_portal_arrival()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func play_portal_arrival() -> void:
	portal_transfer_started = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(PORTAL_RECT.get_center().x, FLOOR_Y)
	await player.play_portal_reassembly()
	await player.walk_out_of_portal(PORTAL_RETURN_SPAWN)
	player.velocity = Vector2.ZERO
	player.set_physics_process(true)
	portal_transfer_started = false

func build_ground_collision() -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(WORLD_WIDTH * 0.5, FLOOR_Y + 4.0)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(WORLD_WIDTH, 8.0)
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 10.0
	body.add_child(collision)
	add_child(body)
	for platform in terrain_platforms:
		add_one_way_platform(platform)

func add_one_way_platform(platform: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(platform.get_center().x, platform.position.y + 4.0)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(platform.size.x, 8.0)
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 12.0
	body.add_child(collision)
	add_child(body)

func build_random_terrain_layout() -> void:
	# 石室位置固定为地图锚点；平台每次进入野区重新组合。
	stone_rooms = [
		Rect2(1370, 390, 330, 210),
		Rect2(2820, 430, 390, 170),
	]
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var height_levels: Array[float] = [505.0, 425.0, 345.0, 265.0]
	var widths: Array[float] = [135.0, 180.0, 235.0, 310.0, 390.0]
	var thicknesses: Array[float] = [30.0, 44.0, 62.0]
	var attempts := 0
	while terrain_platforms.size() < 15 and attempts < 240:
		attempts += 1
		var width := widths[rng.randi_range(0, widths.size() - 1)]
		var platform := Rect2(
			rng.randf_range(390.0, WORLD_WIDTH - width - 70.0),
			height_levels[rng.randi_range(0, height_levels.size() - 1)],
			width,
			thicknesses[rng.randi_range(0, thicknesses.size() - 1)],
		)
		var blocked := false
		for room in stone_rooms:
			if platform.grow(34.0).intersects(room):
				blocked = true
				break
		if blocked:
			continue
		for existing in terrain_platforms:
			# 不同高度允许视觉交叠；同一高度保持清楚的落脚间隔。
			if absf(existing.position.y - platform.position.y) < 8.0 and existing.grow(38.0).intersects(platform):
				blocked = true
				break
		if not blocked:
			terrain_platforms.append(platform)

func prepare_mushroom_textures() -> void:
	for source in MUSHROOM_SOURCES:
		mushroom_textures.append(remove_connected_light_background(source))

func remove_connected_light_background(source: Texture2D) -> ImageTexture:
	# 建模图的浅色棋盘底只与画布边缘相连；从边缘洪泛清除，
	# 黑色闭合轮廓内部的白色菌盖会完整保留。
	var image := source.get_image()
	image.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	image.convert(Image.FORMAT_RGBA8)
	var width := image.get_width()
	var height := image.get_height()
	var visited := PackedByteArray()
	visited.resize(width * height)
	var queue: Array[Vector2i] = []
	for x in width:
		queue.append(Vector2i(x, 0))
		queue.append(Vector2i(x, height - 1))
	for y in range(1, height - 1):
		queue.append(Vector2i(0, y))
		queue.append(Vector2i(width - 1, y))
	var head := 0
	while head < queue.size():
		var point := queue[head]
		head += 1
		var index := point.y * width + point.x
		if visited[index] == 1:
			continue
		visited[index] = 1
		var color := image.get_pixelv(point)
		var maximum := maxf(color.r, maxf(color.g, color.b))
		var minimum := minf(color.r, minf(color.g, color.b))
		if minimum < 0.80 or maximum - minimum > 0.13:
			continue
		image.set_pixelv(point, Color(color.r, color.g, color.b, 0.0))
		if point.x > 0:
			queue.append(point + Vector2i.LEFT)
		if point.x + 1 < width:
			queue.append(point + Vector2i.RIGHT)
		if point.y > 0:
			queue.append(point + Vector2i.UP)
		if point.y + 1 < height:
			queue.append(point + Vector2i.DOWN)
	var used_rect := image.get_used_rect()
	if used_rect.size.x > 0 and used_rect.size.y > 0:
		image = image.get_region(used_rect)
	return ImageTexture.create_from_image(image)

func build_mushroom_groups() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xB0A17E
	var positions: Array[float] = []
	for group_index in 18:
		positions.append(390.0 + group_index * 185.0 + rng.randf_range(-42.0, 42.0))
	# 先打散类型再循环，保证四种都会出现；每张图始终是两只同尺寸蘑菇。
	var type_order: Array[int] = [0, 1, 2, 3]
	for cycle_start in range(0, positions.size(), 4):
		type_order.shuffle()
		for offset in 4:
			var group_index := cycle_start + offset
			if group_index >= positions.size():
				break
			var type_index := type_order[offset]
			var size := Vector2(122, 122) if type_index == 0 else Vector2(176, 176)
			var surface_y := FLOOR_Y
			# 一部分完整双蘑菇组长在平台上；整组一起移动，不拆散、不混大小。
			if group_index % 3 == 1 and not terrain_platforms.is_empty():
				var platform := terrain_platforms[group_index % terrain_platforms.size()]
				positions[group_index] = platform.get_center().x
				surface_y = platform.position.y
			mushroom_groups.append({
				"type": type_index,
				"rect": Rect2(Vector2(positions[group_index] - size.x * 0.5, surface_y - size.y), size),
			})

func _draw() -> void:
	draw_wilderness_background()
	draw_wilderness_floor()
	draw_stone_rooms()
	for platform in terrain_platforms:
		draw_terrain_platform(platform)
	for group in mushroom_groups:
		var type_index: int = group.type
		draw_texture_rect(mushroom_textures[type_index], group.rect, false)
	draw_portal()

func draw_terrain_platform(platform: Rect2) -> void:
	# 同一地表素材按平台矩形缩放，长度与厚度由随机布局分别控制。
	var source_size := WILDERNESS_FLOOR.get_size()
	draw_texture_rect_region(
		WILDERNESS_FLOOR,
		platform,
		Rect2(10, 0, source_size.x - 20, source_size.y),
	)

func draw_stone_rooms() -> void:
	for room in stone_rooms:
		# 重复竖墙段形成石质背墙，中央留出深色门洞；顶面可作为以后藤条的挂点。
		draw_rect(room, Color("#202326"))
		var wall_width := 72.0
		var x := room.position.x
		while x < room.end.x:
			var width := minf(wall_width, room.end.x - x)
			draw_texture_rect(STONE_WALL, Rect2(x, room.position.y, width, room.size.y), false, Color(0.78, 0.80, 0.82, 1.0))
			x += wall_width
		var doorway_width := 72.0
		var doorway := Rect2(room.get_center().x - doorway_width * 0.5, room.end.y - 104.0, doorway_width, 104.0)
		draw_rect(doorway, Color("#17191c"))
		draw_texture_rect(STONE_ROOF, Rect2(room.position.x - 8.0, room.position.y - 18.0, room.size.x + 16.0, 34.0), false)

func draw_wilderness_background() -> void:
	var visible_origin := get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO
	var view_rect := Rect2(visible_origin, Vector2(1280, VIEW_HEIGHT))
	draw_rect(view_rect, Color("#7b6160"))
	# 远处低矮荒丘只作为野区轮廓，不复用迷雾都市楼房。
	var ridge := PackedVector2Array([
		Vector2(visible_origin.x, 455), Vector2(visible_origin.x + 170, 390),
		Vector2(visible_origin.x + 360, 440), Vector2(visible_origin.x + 560, 345),
		Vector2(visible_origin.x + 790, 430), Vector2(visible_origin.x + 1010, 365),
		Vector2(visible_origin.x + 1280, 430), Vector2(visible_origin.x + 1280, FLOOR_Y),
		Vector2(visible_origin.x, FLOOR_Y),
	])
	draw_colored_polygon(ridge, Color("#493f45"))
	draw_rect(Rect2(visible_origin.x, 500, 1280, 100), Color("#5c494a"))

func draw_wilderness_floor() -> void:
	var texture_size := WILDERNESS_FLOOR.get_size()
	var draw_height := 150.0
	# 原图左右各带一条收口线；平铺时裁掉收口并重叠 2px，避免地图中出现竖缝。
	var source_margin := 10.0
	var usable_source_width := texture_size.x - source_margin * 2.0
	var tile_width := draw_height * usable_source_width / texture_size.y
	var x := 0.0
	while x < WORLD_WIDTH:
		var width := minf(tile_width, WORLD_WIDTH - x)
		draw_texture_rect_region(
			WILDERNESS_FLOOR,
			Rect2(x, FLOOR_Y - 13.0, width + 2.0, draw_height),
			Rect2(source_margin, 0, usable_source_width * width / tile_width, texture_size.y),
		)
		x += tile_width - 2.0

func draw_portal() -> void:
	var frame_index := int(portal_animation_time / PORTAL_FRAME_DURATION) % PORTAL_FRAME_COUNT
	draw_texture_rect(ACTIVE_PORTAL_FRAMES[frame_index], PORTAL_RECT, false)
