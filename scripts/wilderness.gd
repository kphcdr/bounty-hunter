extends Node2D

const WORLD_WIDTH := 3840.0
const VIEW_HEIGHT := 720.0
const FLOOR_Y := 600.0
const WILDERNESS_FLOOR := preload("res://assets/wilderness/pale-soil-red-grass-floor-v3.png")
const WILDERNESS_BACKGROUND := preload("res://assets/wilderness/background/barren-field-backdrop-v1.png")
const STONE_WALL := preload("res://assets/inn/mist-city-inn-stone-wall-section.png")
const STONE_ROOF := preload("res://assets/inn/mist-city-inn-stone-roof-section.png")
const SIDE_DOOR := preload("res://assets/inn/mist-city-side-section-door-v2.png")
const WOOD_RAMP := preload("res://assets/wilderness/old-wood-ramp-v3-overlapped.png")
const THICK_VINE := preload("res://assets/wilderness/vines/thick-white-thorn-vine-v2-transparent.png")
const THIN_VINE := preload("res://assets/wilderness/vines/thin-pale-red-leafy-vine-v1-transparent.png")
const WOOD_DOOR_SOUND := preload("res://Audio/SFX/wood_door_toggle_real_v1.ogg")
const YANREN_SCENE := preload("res://scenes/yanren.tscn")
const SLIME_SCENE := preload("res://scenes/slime.tscn")
const MonsterDropArt := preload("res://scripts/monster_drop_art.gd")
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
const PLATFORM_CLEARANCE := 92.0
const MUSHROOM_CLEARANCE := 88.0
const MOUSE_INTERACTION_RANGE := 80.0
const STONE_ROOM_DOOR_WIDTH := 36.0
const STONE_ROOM_DOOR_HEIGHT := 102.0
const LEVEL_ONE_Y := 505.0
const LEVEL_TWO_Y := 425.0
const LEVEL_THREE_Y := 345.0
const RAMP_VISUAL_THICKNESS := 22.0
const MAX_GROUND_RAMPS := 3
const MAX_PLATFORM_RAMPS := 2
const MAX_LEVEL_THREE_RAMPS := 2
const MAX_TERRAIN_VINES := 7

@onready var player: CharacterBody2D = $Player
@onready var ui: Control = $Interface/GameUI
@onready var wilderness_music: AudioStreamPlayer = $Music
@onready var music_restart_timer: Timer = $MusicRestartTimer

var mushroom_textures: Array[Texture2D] = []
var mushroom_groups: Array[Dictionary] = []
var terrain_platforms: Array[Rect2] = []
var terrain_ramps: Array[Dictionary] = []
var terrain_vines: Array[Dictionary] = []
var stone_rooms: Array[Rect2] = []
var stone_room_doors: Array[Dictionary] = []
var portal_animation_time := 0.0
var portal_transfer_started := false
var world_light: CanvasModulate
var door_audio: AudioStreamPlayer
var yanren_idle_texture: Texture2D
var spawned_monsters: Dictionary = {}
var spawned_drops: Dictionary = {}

func _ready() -> void:
	player.global_position = Vector2(235, FLOOR_Y - 2.0)
	if OS.has_environment("BOUNTY_WILDERNESS_START_X"):
		player.global_position.x = OS.get_environment("BOUNTY_WILDERNESS_START_X").to_float()
	world_light = CanvasModulate.new()
	world_light.name = "DayNightTint"
	add_child(world_light)
	world_light.color = GameState.world_light_color()
	music_restart_timer.wait_time = WILDERNESS_MUSIC_RESTART_DELAY
	wilderness_music.finished.connect(_on_wilderness_music_finished)
	music_restart_timer.timeout.connect(_restart_wilderness_music)
	build_random_terrain_layout()
	build_terrain_ramps()
	build_terrain_vines()
	build_stone_room_doors()
	build_ground_collision()
	door_audio = AudioStreamPlayer.new()
	door_audio.stream = WOOD_DOOR_SOUND
	door_audio.volume_db = -2.0
	add_child(door_audio)
	prepare_mushroom_textures()
	build_mushroom_groups()
	build_yanren()
	build_wilderness_drops()
	var pickup := preload("res://scripts/bounty_loot_pickup.gd").new()
	pickup.name = "BountyLootPickup"
	add_child(pickup)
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
	world_light.color = GameState.world_light_color()
	update_stone_room_modes()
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
	GameState.start_portal_reentry_cooldown()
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
	for ramp in terrain_ramps:
		add_walkable_ramp(ramp.start, ramp.end)
	for room_index in stone_rooms.size():
		build_stone_room_collision(room_index)

func build_stone_room_doors() -> void:
	stone_room_doors.clear()
	for room_index in stone_rooms.size():
		var room := stone_rooms[room_index]
		var door_on_right := room_index % 2 == 1
		var door_x := room.end.x - STONE_ROOM_DOOR_WIDTH + 4.0 if door_on_right else room.position.x - 4.0
		stone_room_doors.append({
			"rect": Rect2(
				door_x,
				room.end.y - STONE_ROOM_DOOR_HEIGHT,
				STONE_ROOM_DOOR_WIDTH,
				STONE_ROOM_DOOR_HEIGHT,
			),
			"right_side": door_on_right,
			"inside": false,
			"open": false,
			"collisions": [],
		})

func build_stone_room_collision(room_index: int) -> void:
	var room := stone_rooms[room_index]
	var body := StaticBody2D.new()
	body.name = "StoneRoomCollision%d" % (room_index + 1)
	add_child(body)
	var door_on_right: bool = stone_room_doors[room_index].right_side
	var left_wall_height := room.size.y if door_on_right else room.size.y - STONE_ROOM_DOOR_HEIGHT
	var right_wall_height := room.size.y - STONE_ROOM_DOOR_HEIGHT if door_on_right else room.size.y
	var barrier_rects: Array[Rect2] = [
		# 屋顶和两侧墙体；有门的一侧只封住门洞上方。
		Rect2(room.position, Vector2(room.size.x, 24.0)),
		Rect2(room.position, Vector2(28.0, left_wall_height)),
		Rect2(Vector2(room.end.x - 28.0, room.position.y), Vector2(28.0, right_wall_height)),
	]
	var collisions: Array[CollisionShape2D] = []
	for barrier_rect in barrier_rects:
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = barrier_rect.size
		collision.position = barrier_rect.get_center()
		collision.shape = shape
		collision.disabled = true
		body.add_child(collision)
		collisions.append(collision)
	stone_room_doors[room_index]["collisions"] = collisions

func sync_stone_room_collision(room_index: int) -> void:
	# 门与房屋是一体的：开门才启用墙体，门洞本身始终没有独立碰撞。
	var is_open: bool = stone_room_doors[room_index].open
	var collisions: Array = stone_room_doors[room_index].collisions
	for collision: CollisionShape2D in collisions:
		collision.set_deferred("disabled", not is_open)

func update_stone_room_modes() -> void:
	for room_index in stone_room_doors.size():
		# 关门时玩家只是从平面房屋旁边经过，永远不进入室内模式。
		var is_inside := bool(stone_room_doors[room_index].open) \
			and is_player_inside_room(stone_rooms[room_index])
		if is_inside == bool(stone_room_doors[room_index].inside):
			continue
		stone_room_doors[room_index]["inside"] = is_inside

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_RIGHT or not event.pressed:
		return
	var world_mouse := get_global_mouse_position()
	for room_index in stone_room_doors.size():
		var door_rect: Rect2 = stone_room_doors[room_index].rect
		if not door_rect.grow(8.0).has_point(world_mouse):
			continue
		if player.global_position.distance_to(door_rect.get_center()) > MOUSE_INTERACTION_RANGE:
			return
		var is_open := not bool(stone_room_doors[room_index].open)
		stone_room_doors[room_index]["open"] = is_open
		if not is_open:
			stone_room_doors[room_index]["inside"] = false
		sync_stone_room_collision(room_index)
		door_audio.stop()
		door_audio.play()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return

func add_one_way_platform(platform: Rect2) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("vine_pass_through_platform")
	body.position = Vector2(platform.get_center().x, platform.position.y + 4.0)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(platform.size.x, 8.0)
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 12.0
	body.add_child(collision)
	add_child(body)

func add_walkable_ramp(start: Vector2, end: Vector2) -> void:
	# 用从左到右的局部朝向建立单向斜面，保证两种坡向都只承接从上方落下的玩家。
	var left_point := start if start.x <= end.x else end
	var right_point := end if start.x <= end.x else start
	var delta := right_point - left_point
	var body := StaticBody2D.new()
	body.name = "WildernessRamp"
	body.add_to_group("drop_through_ramp")
	body.position = (left_point + right_point) * 0.5
	body.rotation = delta.angle()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(delta.length(), 8.0)
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 14.0
	body.add_child(collision)
	add_child(body)

func build_random_terrain_layout() -> void:
	# 石屋位置固定为地图锚点；平台保持多种尺寸，但彼此留出清楚的跳跃空间。
	stone_rooms.assign(GameState.WILDERNESS_STONE_ROOMS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x71A1D5
	var height_levels: Array[float] = [505.0, 425.0, 345.0, 265.0]
	var widths: Array[float] = [135.0, 180.0, 235.0, 310.0, 390.0]
	var thicknesses: Array[float] = [30.0, 44.0, 62.0]
	var attempts := 0
	while terrain_platforms.size() < 11 and attempts < 320:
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
			# 不论高度都保留横向呼吸空间，避免上下平台挤成一堵连续的墙。
			var horizontal_gap := maxf(
				existing.position.x - platform.end.x,
				platform.position.x - existing.end.x,
			)
			if horizontal_gap < PLATFORM_CLEARANCE and absf(existing.position.y - platform.position.y) < 118.0:
				blocked = true
				break
		if not blocked:
			terrain_platforms.append(platform)

func build_terrain_ramps() -> void:
	terrain_ramps.clear()
	var level_one := platforms_at_height(LEVEL_ONE_Y)
	var level_two := platforms_at_height(LEVEL_TWO_Y)
	var level_three := platforms_at_height(LEVEL_THREE_Y)
	# 地面到一级平台只挑一部分搭桥，左右方向交替，避免每个平台都堆一条斜坡。
	var ground_ramp_count := 0
	for platform_index in level_one.size():
		if ground_ramp_count >= MAX_GROUND_RAMPS:
			break
		var platform: Rect2 = level_one[platform_index]
		var use_left := platform_index % 2 == 0
		var top := Vector2(platform.position.x + 18.0, platform.position.y) if use_left else Vector2(platform.end.x - 18.0, platform.position.y)
		var bottom := Vector2(top.x - 150.0, FLOOR_Y) if use_left else Vector2(top.x + 150.0, FLOOR_Y)
		if ramp_path_is_clear(bottom, top, platform):
			terrain_ramps.append({"start": bottom, "end": top, "from_level": 0, "to_level": 1})
			ground_ramp_count += 1
	# 更高一级的定义是“附近且比当前平台高”的平台；每一档只连接少量最近邻。
	connect_nearby_platform_levels(level_one, level_two, 1, 2, MAX_PLATFORM_RAMPS)
	connect_nearby_platform_levels(level_two, level_three, 2, 3, MAX_LEVEL_THREE_RAMPS)

func connect_nearby_platform_levels(
	lower_platforms: Array[Rect2],
	upper_platforms: Array[Rect2],
	from_level: int,
	to_level: int,
	maximum_count: int,
) -> void:
	var connection_count := 0
	for upper in upper_platforms:
		if connection_count >= maximum_count:
			break
		var best_lower := Rect2()
		var best_gap := INF
		for lower in lower_platforms:
			var gap := horizontal_rect_gap(lower, upper)
			if gap >= 80.0 and gap <= 260.0 and gap < best_gap:
				best_lower = lower
				best_gap = gap
		if best_lower.size == Vector2.ZERO:
			continue
		var lower_point: Vector2
		var upper_point: Vector2
		if best_lower.end.x <= upper.position.x:
			lower_point = Vector2(best_lower.end.x - 12.0, best_lower.position.y)
			upper_point = Vector2(upper.position.x + 12.0, upper.position.y)
		else:
			lower_point = Vector2(best_lower.position.x + 12.0, best_lower.position.y)
			upper_point = Vector2(upper.end.x - 12.0, upper.position.y)
		if ramp_path_is_clear(lower_point, upper_point, best_lower, upper):
			terrain_ramps.append({
				"start": lower_point,
				"end": upper_point,
				"from_level": from_level,
				"to_level": to_level,
			})
			connection_count += 1

func platforms_at_height(height: float) -> Array[Rect2]:
	var matches: Array[Rect2] = []
	for platform in terrain_platforms:
		if is_equal_approx(platform.position.y, height):
			matches.append(platform)
	return matches

func horizontal_rect_gap(first: Rect2, second: Rect2) -> float:
	if first.end.x <= second.position.x:
		return second.position.x - first.end.x
	if second.end.x <= first.position.x:
		return first.position.x - second.end.x
	return 0.0

func ramp_path_is_clear(start: Vector2, end: Vector2, allowed_a: Rect2, allowed_b := Rect2()) -> bool:
	if start.x < 24.0 or start.x > WORLD_WIDTH - 24.0:
		return false
	var bounds := Rect2(start.min(end), (end - start).abs()).grow(12.0)
	for room in stone_rooms:
		if bounds.intersects(room):
			return false
	for platform in terrain_platforms:
		if platform == allowed_a or platform == allowed_b:
			continue
		if bounds.intersects(platform):
			return false
	return true

func build_terrain_vines() -> void:
	terrain_vines.clear()
	var elevated_platforms: Array[Rect2] = []
	elevated_platforms.append_array(platforms_at_height(LEVEL_TWO_Y))
	elevated_platforms.append_array(platforms_at_height(LEVEL_THREE_Y))
	var vine_index := 0
	for platform in elevated_platforms:
		if terrain_vines.size() >= MAX_TERRAIN_VINES:
			break
		if platform.size.x < 135.0:
			continue
		# 每个平台只放一种形态，依次保证细藤下垂、粗藤下垂、粗藤上爬都会出现。
		var pattern := vine_index % 3
		var kind := &"thin" if pattern == 0 else &"thick"
		var grows_up := pattern == 2
		var vine_width := 66.0 if kind == &"thin" else 76.0
		var desired_height := 190.0 if kind == &"thin" else 198.0
		var anchors: Array = [0.02, 0.98] if kind == &"thin" else [0.98, 0.02]
		var vine_rect := find_vine_rect(platform, vine_width, desired_height, grows_up, anchors)
		if vine_rect.size != Vector2.ZERO:
			terrain_vines.append({
				"kind": kind,
				"direction": &"up" if grows_up else &"down",
				"rect": vine_rect,
				"host_platform": platform,
			})
		vine_index += 1
	register_climbable_vines()

func register_climbable_vines() -> void:
	var climbables: Array[Dictionary] = []
	for vine in terrain_vines:
		var rect: Rect2 = vine.rect
		var platform: Rect2 = vine.host_platform
		var grows_up: bool = vine.direction == &"up"
		var trunk_width := 18.0 if vine.kind == &"thin" else 26.0
		climbables.append({
			"grab_rect": Rect2(rect.get_center().x - trunk_width * 0.5, rect.position.y, trunk_width, rect.size.y),
			"direction": vine.direction,
			"speed": BountyHunterPlayer.THIN_VINE_CLIMB_SPEED if vine.kind == &"thin" else BountyHunterPlayer.THICK_VINE_CLIMB_SPEED,
			# 角色原点在脚底，向自由端攀爬时以身体中心握住藤梢。
			"top_y": rect.position.y + 27.0 if grows_up else platform.position.y,
			"bottom_y": platform.position.y if grows_up else rect.end.y + 27.0,
		})
	player.set_climbable_vines(climbables)

func find_vine_rect(platform: Rect2, width: float, height: float, grows_up: bool, anchor_ratios: Array) -> Rect2:
	for ratio_value in anchor_ratios:
		var anchor_x := lerpf(platform.position.x, platform.end.x, float(ratio_value))
		# 根部固定在平台底面。上爬粗藤沿平台外侧向上，其余藤蔓从底面完整垂下。
		var top_y := platform.end.y - height if grows_up else platform.end.y - 3.0
		var candidate := Rect2(Vector2(anchor_x - width * 0.5, top_y), Vector2(width, height))
		if vine_rect_is_clear(candidate, platform, grows_up):
			return candidate
	return Rect2()

func vine_rect_is_clear(vine_rect: Rect2, host_platform: Rect2, grows_up: bool) -> bool:
	for room in stone_rooms:
		if vine_rect.intersects(room.grow(12.0)):
			return false
	for platform in terrain_platforms:
		if platform == host_platform:
			continue
		# 下垂藤蔓绘制在平台之后，因此更低的平台不会遮挡它，也无需取消种植。
		if not grows_up and platform.position.y > host_platform.position.y:
			continue
		if vine_rect.intersects(platform.grow(8.0)):
			return false
	for ramp in terrain_ramps:
		var start: Vector2 = ramp.start
		var end: Vector2 = ramp.end
		var ramp_bounds := Rect2(start.min(end), (end - start).abs()).grow(RAMP_VISUAL_THICKNESS + 8.0)
		if vine_rect.intersects(ramp_bounds):
			return false
	for existing_vine in terrain_vines:
		var existing_rect: Rect2 = existing_vine.rect
		if vine_rect.grow(12.0).intersects(existing_rect):
			return false
	return true

func prepare_mushroom_textures() -> void:
	for source in MUSHROOM_SOURCES:
		mushroom_textures.append(remove_connected_light_background(source))

func build_yanren() -> void:
	GameState.wilderness_monster_spawned.connect(spawn_monster)
	for record: Dictionary in GameState.wilderness_monsters.values():
		spawn_monster(record)

func spawn_yanren(record: Dictionary) -> void:
	spawn_monster(record)

func spawn_monster(record: Dictionary) -> void:
	var monster_id: int = record.id
	var definition := GameState.monster_definition(StringName(record.kind))
	if definition.is_empty() or int(record.get("health", definition.max_health)) <= 0 or spawned_monsters.has(monster_id):
		return
	var scene: PackedScene = SLIME_SCENE if record.kind == &"slime" else YANREN_SCENE
	var monster := scene.instantiate() as Yanren
	monster.position = record.position
	monster.persistent_id = monster_id
	monster.target_path = NodePath("../Player")
	monster.max_health = int(definition.max_health)
	monster.attack_kind = definition.attack_kind
	if record.kind == &"yanren":
		# 使用已有的边缘洪泛处理，只去掉赝人素材外的浅色底。
		if yanren_idle_texture == null:
			yanren_idle_texture = remove_connected_light_background(Yanren.IDLE_TEXTURE, Vector2i(128, 192))
		var sprite := monster.get_node("Sprite") as AnimatedSprite2D
		var frames := sprite.sprite_frames.duplicate() as SpriteFrames
		frames.set_frame(&"idle", 0, yanren_idle_texture)
		sprite.sprite_frames = frames
	spawned_monsters[monster_id] = monster
	add_child(monster)

func build_wilderness_drops() -> void:
	for record: Dictionary in GameState.wilderness_drops.values():
		spawn_wilderness_drop(record)

func spawn_wilderness_drop(record: Dictionary) -> void:
	var monster_id := int(record.id)
	if spawned_drops.has(monster_id):
		return
	var drop := MonsterDropArt.make_sprite(StringName(record.kind))
	if drop == null:
		return
	drop.name = "MonsterDrop_%d" % monster_id
	drop.position += Vector2(record.position)
	drop.z_index = 1
	spawned_drops[monster_id] = drop
	add_child(drop)

func remove_connected_light_background(source: Texture2D, image_size := Vector2i(256, 256)) -> ImageTexture:
	# 建模图的浅色棋盘底只与画布边缘相连；从边缘洪泛清除，
	# 黑色闭合轮廓内部的白色菌盖会完整保留。
	var image := source.get_image()
	image.resize(image_size.x, image_size.y, Image.INTERPOLATE_LANCZOS)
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
	var placements: Array[Dictionary] = []
	var candidate_surfaces: Array[Dictionary] = []
	for platform in terrain_platforms:
		if platform.size.x >= 180.0:
			candidate_surfaces.append({"rect": platform, "surface_y": platform.position.y})
	# 地面上的组数降低，并通过拒绝采样保证相邻菌丛不会贴在一起。
	var attempts := 0
	while placements.size() < 12 and attempts < 360:
		attempts += 1
		var candidate_x := rng.randf_range(340.0, WORLD_WIDTH - 120.0)
		var blocked := candidate_x < PORTAL_RECT.end.x + 130.0
		for room in stone_rooms:
			if candidate_x > room.position.x - 80.0 and candidate_x < room.end.x + 80.0:
				blocked = true
				break
		for placement in placements:
			if absf(float(placement.x) - candidate_x) < 176.0 + MUSHROOM_CLEARANCE:
				blocked = true
				break
		if not blocked:
			placements.append({
				"x": candidate_x,
				"surface_y": FLOOR_Y,
				"on_platform": false,
				"host_platform": Rect2(),
			})
	# 只在足够宽的平台上补少量菌丛，且每个平台最多一组。
	candidate_surfaces.shuffle()
	var platform_group_count := 0
	for surface in candidate_surfaces:
		if platform_group_count >= 4:
			break
		var platform: Rect2 = surface.rect
		var candidate_x := platform.get_center().x
		var too_close := false
		for placement in placements:
			if absf(float(placement.x) - candidate_x) < 176.0 + MUSHROOM_CLEARANCE:
				too_close = true
				break
		if too_close:
			continue
		placements.append({
			"x": candidate_x,
			"surface_y": float(surface.surface_y),
			"on_platform": true,
			"host_platform": platform,
		})
		platform_group_count += 1
	# 先打散类型再循环，保证四种都会出现；每张图始终是两只同尺寸蘑菇。
	var type_order: Array[int] = [0, 1, 2, 3]
	for cycle_start in range(0, placements.size(), 4):
		type_order.shuffle()
		for offset in 4:
			var group_index := cycle_start + offset
			if group_index >= placements.size():
				break
			var type_index := type_order[offset]
			# 双蘑菇素材横向收紧，让同组两只靠近；高度保持不变，避免菌盖变矮。
			var size := Vector2(108, 122) if type_index == 0 else Vector2(148, 176)
			var placement: Dictionary = placements[group_index]
			var surface_y: float = placement.surface_y
			# 幼小蘑菇埋得更深；稍后绘制的平台/地表会裁掉埋入部分。
			# 原图菌柄偏长，整体进一步压进地面；幼体比成体埋得更深。
			var embed_depth := 52.0 if type_index == 0 else 48.0
			var mushroom_rect := Rect2(
				Vector2(float(placement.x) - size.x * 0.5, surface_y - size.y + embed_depth),
				size,
			)
			# 宿主平台只允许遮住埋土部分；任何其他草坪台挡到菌盖或菌柄就取消种植。
			if not mushroom_rect_is_clear(mushroom_rect, placement.host_platform):
				continue
			mushroom_groups.append({
				"type": type_index,
				"rect": mushroom_rect,
				"surface_y": surface_y,
			})

func mushroom_rect_is_clear(mushroom_rect: Rect2, host_platform: Rect2) -> bool:
	# 不把埋进宿主表面的底部算作遮挡；其他平台和斜坡则必须完全避开可见菌体。
	var visible_rect := mushroom_rect
	if host_platform.size != Vector2.ZERO:
		visible_rect.size.y = maxf(0.0, host_platform.position.y - mushroom_rect.position.y)
	for platform in terrain_platforms:
		if platform == host_platform:
			continue
		if visible_rect.intersects(platform.grow(6.0)):
			return false
	for ramp in terrain_ramps:
		var start: Vector2 = ramp.start
		var end: Vector2 = ramp.end
		var ramp_bounds := Rect2(start.min(end), (end - start).abs()).grow(RAMP_VISUAL_THICKNESS)
		if visible_rect.intersects(ramp_bounds):
			return false
	for vine in terrain_vines:
		var vine_rect: Rect2 = vine.rect
		if visible_rect.intersects(vine_rect.grow(10.0)):
			return false
	return true

func _draw() -> void:
	draw_wilderness_background()
	draw_wilderness_shadows()
	# 石屋在远景，菌丛在石屋前；地面和平台最后覆盖菌柄，形成自然埋土裁切。
	draw_stone_rooms()
	for group in mushroom_groups:
		var type_index: int = group.type
		draw_texture_rect(mushroom_textures[type_index], group.rect, false)
	draw_wilderness_floor()
	for platform in terrain_platforms:
		draw_terrain_platform(platform)
	for vine in terrain_vines:
		draw_terrain_vine(vine)
	for ramp in terrain_ramps:
		draw_terrain_ramp(ramp.start, ramp.end)
	draw_portal()

func draw_terrain_platform(platform: Rect2) -> void:
	# 同一地表素材按平台矩形缩放，长度与厚度由随机布局分别控制。
	var source_size := WILDERNESS_FLOOR.get_size()
	draw_texture_rect_region(
		WILDERNESS_FLOOR,
		platform,
		Rect2(10, 0, source_size.x - 20, source_size.y),
	)

func draw_terrain_ramp(start: Vector2, end: Vector2) -> void:
	var delta := end - start
	var center := (start + end) * 0.5
	draw_set_transform(center, delta.angle(), Vector2.ONE)
	draw_texture_rect(
		WOOD_RAMP,
		Rect2(-delta.length() * 0.5, -RAMP_VISUAL_THICKNESS * 0.62, delta.length(), RAMP_VISUAL_THICKNESS),
		false,
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_terrain_vine(vine: Dictionary) -> void:
	var texture: Texture2D = THIN_VINE if vine.kind == &"thin" else THICK_VINE
	var rect: Rect2 = vine.rect
	draw_texture_rect(texture, rect, false)

func draw_stone_rooms() -> void:
	for room_index in stone_rooms.size():
		var room := stone_rooms[room_index]
		var door: Dictionary = stone_room_doors[room_index]
		if door.inside:
			draw_room_cutaway(room, door.rect, door.right_side, door.open)
		else:
			draw_room_exterior(room, door.rect, door.right_side, door.open)

func is_player_inside_room(room: Rect2) -> bool:
	return player.global_position.x > room.position.x + 18.0 \
		and player.global_position.x < room.end.x - 18.0 \
		and player.global_position.y >= room.position.y - 8.0

func draw_room_exterior(room: Rect2, door_rect: Rect2, door_on_right: bool, door_is_open: bool) -> void:
	# 玩家在屋外时显示平面正面，并关闭碰撞，允许从房屋旁边绕行。
	draw_rect(room, Color("#202326"))
	draw_tiled_stone_wall(room, Color(0.76, 0.78, 0.80, 1.0))
	draw_rect(door_rect, Color("#17191c"))
	draw_stone_door_lintel(room, door_rect)
	draw_side_door(door_rect, door_on_right, door_is_open)
	draw_texture_rect(STONE_ROOF, Rect2(room.position.x - 8.0, room.position.y - 18.0, room.size.x + 16.0, 34.0), false)

func draw_room_cutaway(room: Rect2, door_rect: Rect2, door_on_right: bool, door_is_open: bool) -> void:
	# 玩家进入后切到二维剖面并启用碰撞；只有门所在的一侧可以进出。
	draw_rect(room, Color("#2b292b"))
	draw_rect(Rect2(room.position + Vector2(18, 22), room.size - Vector2(36, 22)), Color("#66534b"))
	draw_rect(Rect2(room.position + Vector2(22, room.size.y - 22), Vector2(room.size.x - 44, 22)), Color("#352f2d"))
	var side_width := 28.0
	draw_tiled_stone_wall(Rect2(room.position, Vector2(side_width, room.size.y)), Color(0.80, 0.81, 0.82, 1.0))
	draw_tiled_stone_wall(Rect2(Vector2(room.end.x - side_width, room.position.y), Vector2(side_width, room.size.y)), Color(0.80, 0.81, 0.82, 1.0))
	draw_rect(door_rect, Color("#17191c"))
	draw_stone_door_lintel(room, door_rect)
	draw_side_door(door_rect, door_on_right, door_is_open)
	draw_texture_rect(STONE_ROOF, Rect2(room.position.x - 8.0, room.position.y - 18.0, room.size.x + 16.0, 34.0), false)

func draw_stone_door_lintel(room: Rect2, door_rect: Rect2) -> void:
	var lintel_height := maxf(0.0, door_rect.position.y - room.position.y)
	if lintel_height <= 0.0:
		return
	draw_texture_rect(
		STONE_WALL,
		Rect2(door_rect.position.x, room.position.y, door_rect.size.x, lintel_height),
		false,
		Color(0.80, 0.81, 0.82, 1.0),
	)

func draw_side_door(door_rect: Rect2, door_on_right: bool, door_is_open: bool) -> void:
	# 左侧门水平镜像；右侧门使用相反朝向。
	var visible_rect := door_rect
	if door_is_open:
		visible_rect.size.x = 8.0
		if door_on_right:
			visible_rect.position.x = door_rect.end.x - visible_rect.size.x
	if door_on_right:
		draw_texture_rect(SIDE_DOOR, visible_rect, false)
		return
	draw_set_transform(Vector2(visible_rect.end.x, visible_rect.position.y), 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(SIDE_DOOR, Rect2(Vector2.ZERO, visible_rect.size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_tiled_stone_wall(rect: Rect2, tint: Color) -> void:
	var wall_width := 72.0
	var x := rect.position.x
	while x < rect.end.x:
		var width := minf(wall_width, rect.end.x - x)
		draw_texture_rect(STONE_WALL, Rect2(x, rect.position.y, width, rect.size.y), false, tint)
		x += wall_width

func draw_wilderness_background() -> void:
	var visible_origin := get_viewport().get_canvas_transform().affine_inverse() * Vector2.ZERO
	var view_rect := Rect2(visible_origin, Vector2(1280, VIEW_HEIGHT))
	# 整张手绘远景固定在屏幕，现有天体与前景仍由游戏独立绘制。
	draw_texture_rect(WILDERNESS_BACKGROUND, view_rect, false)
	draw_celestial_cycle(visible_origin)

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

func draw_wilderness_shadows() -> void:
	for room in stone_rooms:
		draw_projected_shadow(Vector2(room.get_center().x, room.end.y), room.size.x, room.size.y)
	for platform in terrain_platforms:
		draw_projected_shadow(Vector2(platform.get_center().x, platform.position.y), platform.size.x, platform.size.y)
	for group in mushroom_groups:
		var rect: Rect2 = group.rect
		draw_projected_shadow(Vector2(rect.get_center().x, rect.end.y), rect.size.x * 0.72, rect.size.y)
	draw_projected_shadow(Vector2(PORTAL_RECT.get_center().x, PORTAL_RECT.end.y), 86.0, PORTAL_RECT.size.y)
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
