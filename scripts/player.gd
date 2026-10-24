class_name BountyHunterPlayer
extends CharacterBody2D

enum State { GROUND, CLIMB }

const WALK_SPEED := 270.0
const THIN_VINE_CLIMB_SPEED := WALK_SPEED
const THICK_VINE_CLIMB_SPEED := WALK_SPEED * 0.75
const VINE_DOUBLE_TAP_WINDOW := 0.30
const JUMP_SPEED := 560.0
const GRAVITY := 1500.0
const FLOOR_Y := 630.0
const WORLD_LEFT := 20.0
const WORLD_RIGHT := 3820.0
const WALK_FRAMES := 8
const CLIMB_FRAMES := 8
const WALK_TEXTURE := preload("res://assets/player/player-walk.png")
const CLIMB_TEXTURE := preload("res://assets/player/player-climb.png")
const IDLE_TEXTURE := preload("res://assets/player/player-idle-front.png")
const PORTAL_DISASSEMBLY_TEXTURE := preload("res://assets/player/portal_animation/player-portal-disassembly-sheet-v2.png")
const PORTAL_REASSEMBLY_TEXTURE := preload("res://assets/player/portal_animation/player-portal-reassembly-drop-sheet-v2.png")
const FOOTSTEP_SOUND := preload("res://Audio/SFX/footsteps_stone_loop_v1.ogg")
const PORTAL_ANIMATION_FRAMES := 8
const PORTAL_ANIMATION_COLUMNS := 4
const PORTAL_FRAME_DURATION := 0.10
const PORTAL_REFERENCE_CHARACTER_HEIGHT := 396.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var state := State.GROUND
var climb_animation_time := 0.0
var walk_animation_time := 0.0
var facing := 1.0
var footstep_audio: AudioStreamPlayer2D
var climbable_vines: Array[Dictionary] = []
var current_vine: Dictionary = {}
var vine_platform_exceptions: Array[PhysicsBody2D] = []
var vine_detached_until_release := false
var vine_tap_direction := 0.0
var vine_tap_time_left := 0.0
var vine_jump_direction := 0.0
var walkable_steps: Array[Rect2] = []

func _ready() -> void:
	# 让角色向斜坡低端行走时贴住坡面，不会因为逐帧水平移动而短暂腾空。
	floor_snap_length = 14.0
	footstep_audio = AudioStreamPlayer2D.new()
	footstep_audio.stream = FOOTSTEP_SOUND
	footstep_audio.volume_db = -9.0
	add_child(footstep_audio)
	show_idle()

func _physics_process(delta: float) -> void:
	var horizontal := Input.get_axis("move_left", "move_right")
	var vertical := Input.get_axis("move_up", "move_down")
	vine_tap_time_left = maxf(0.0, vine_tap_time_left - delta)
	if is_zero_approx(vertical):
		vine_detached_until_release = false
	match state:
		State.GROUND:
			var nearby_vine := find_touching_vine()
			if not nearby_vine.is_empty() and not vine_detached_until_release \
					and not is_zero_approx(vertical) and is_zero_approx(horizontal):
				enter_vine(nearby_vine)
				update_vine_climb(vertical, delta)
			else:
				update_ground_movement(horizontal, delta)
		State.CLIMB:
			if not is_on_current_vine():
				exit_vine()
				update_ground_movement(horizontal, delta)
			elif wants_to_jump_from_vine():
				var jump_direction := vine_tap_direction
				exit_vine()
				vine_jump_direction = jump_direction
				velocity = Vector2(jump_direction * WALK_SPEED, -JUMP_SPEED)
				facing = jump_direction
				show_walk_frame()
			else:
				update_vine_climb(vertical, delta)

	move_and_slide()
	global_position.x = clampf(global_position.x, WORLD_LEFT, WORLD_RIGHT)
	if state == State.CLIMB:
		finish_vine_movement(vertical)
	if global_position.y > 820.0:
		exit_vine()
		global_position = Vector2(640, 570)
		velocity = Vector2.ZERO

func update_ground_movement(horizontal: float, delta: float) -> void:
	if is_on_floor():
		vine_jump_direction = 0.0
	elif is_zero_approx(horizontal):
		# 双击后即使松开方向键，也完成朝该方向跳离藤蔓的空中动作。
		horizontal = vine_jump_direction
	if Input.is_action_just_pressed("move_down") and is_on_floor() and is_standing_on_drop_through_ramp():
		# S 与攀爬的下行键一致；把脚送过单向斜面后即可主动落下。
		global_position.y += 22.0
		velocity.y = 90.0
	assist_walkable_step(horizontal, delta)
	velocity.x = horizontal * WALK_SPEED
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -JUMP_SPEED
	else:
		velocity.y += GRAVITY * delta
	show_external_horizontal_movement(horizontal, delta)

func is_standing_on_drop_through_ramp() -> bool:
	# move_and_slide 会保留上一物理帧的接触信息，足以在按下 S 的这一帧识别脚下斜坡。
	for collision_index in get_slide_collision_count():
		var collision := get_slide_collision(collision_index)
		var collider := collision.get_collider()
		if collider is Node and collider.is_in_group("drop_through_ramp") and collision.get_normal().y < -0.45:
			return true
	return false

func set_floor_height(floor_y: float) -> void:
	exit_vine()
	velocity = Vector2.ZERO
	global_position.y = floor_y - 2.0
	show_idle()

func show_external_horizontal_movement(horizontal: float, delta: float) -> void:
	# 电梯内由主场景直接移动坐标，仍复用普通路面的朝向、逐帧行走和脚步声。
	if not is_zero_approx(horizontal):
		if not footstep_audio.playing:
			footstep_audio.play()
		facing = signf(horizontal)
		walk_animation_time += delta
		show_walk_frame()
	else:
		footstep_audio.stop()
		show_idle()

func set_walkable_steps(steps: Array[Rect2]) -> void:
	walkable_steps = steps.duplicate()

func assist_walkable_step(horizontal: float, delta: float) -> void:
	# Godot 角色不会自动跨过竖直台阶；在石阶边缘把脚精确放到相邻砖面，
	# 让玩家只需横向行走即可上下楼梯，同时仍由实体砖块承担站立碰撞。
	if is_zero_approx(horizontal) or not is_on_floor():
		return
	var direction := signf(horizontal)
	var probe_x := global_position.x + direction * (16.0 + WALK_SPEED * delta)
	var current_surface := stair_surface_at(global_position.x)
	var target_surface := stair_surface_at(probe_x)
	if is_inf(current_surface) and is_inf(target_surface):
		return
	if is_inf(target_surface):
		target_surface = FLOOR_Y
	if absf(global_position.y - target_surface) <= 24.0:
		global_position.y = target_surface
		velocity.y = 0.0

func stair_surface_at(world_x: float) -> float:
	for step in walkable_steps:
		if world_x >= step.position.x and world_x <= step.end.x:
			return step.position.y
	return INF

func set_climbable_vines(vines: Array[Dictionary]) -> void:
	if state == State.CLIMB:
		exit_vine()
	climbable_vines.clear()
	for vine in vines:
		var climb_rect: Rect2 = vine.grab_rect
		var shape := RectangleShape2D.new()
		shape.size = climb_rect.size
		var climbable := vine.duplicate()
		climbable["shape"] = shape
		climbable_vines.append(climbable)

func find_touching_vine() -> Dictionary:
	for vine in climbable_vines:
		var climb_rect: Rect2 = vine.grab_rect
		# 用玩家真实碰撞体接触主干；不把素材两侧透明留白当成攀爬区。
		if body_collision.shape.collide(body_collision.global_transform, vine.shape,
				Transform2D(0.0, climb_rect.get_center())):
			return vine
	return {}

func enter_vine(vine: Dictionary) -> void:
	state = State.CLIMB
	current_vine = vine
	velocity = Vector2.ZERO
	vine_jump_direction = 0.0
	var climb_rect: Rect2 = vine.grab_rect
	global_position.x = climb_rect.get_center().x
	# 藤蔓从平台底面生长，爬到根部时需要穿过单向楼板到达平台表面。
	# 只忽略野区平台，地面、房屋墙体及斜坡仍保留碰撞。
	for platform in get_tree().get_nodes_in_group("vine_pass_through_platform"):
		if platform is PhysicsBody2D:
			add_collision_exception_with(platform)
			vine_platform_exceptions.append(platform)
	footstep_audio.stop()
	climb_animation_time = 0.0
	vine_tap_direction = 0.0
	vine_tap_time_left = 0.0
	sprite.texture = CLIMB_TEXTURE
	sprite.region_enabled = true
	var frame_size := Vector2(CLIMB_TEXTURE.get_width() / float(CLIMB_FRAMES), CLIMB_TEXTURE.get_height())
	sprite.region_rect = Rect2(Vector2.ZERO, frame_size)
	sprite.position = Vector2(0, -35)
	sprite.scale = Vector2(43.0 / frame_size.x, 70.0 / frame_size.y)
	sprite.flip_h = false

func exit_vine() -> void:
	for platform in vine_platform_exceptions:
		if is_instance_valid(platform):
			remove_collision_exception_with(platform)
	vine_platform_exceptions.clear()
	state = State.GROUND
	current_vine = {}
	vine_detached_until_release = true
	vine_tap_direction = 0.0
	vine_tap_time_left = 0.0
	show_idle()
	vine_jump_direction = 0.0

func wants_to_jump_from_vine() -> bool:
	var pressed_direction := 0.0
	if Input.is_action_just_pressed("move_left"):
		pressed_direction = -1.0
	elif Input.is_action_just_pressed("move_right"):
		pressed_direction = 1.0
	if is_zero_approx(pressed_direction):
		return false
	if pressed_direction == vine_tap_direction and vine_tap_time_left > 0.0:
		return true
	vine_tap_direction = pressed_direction
	vine_tap_time_left = VINE_DOUBLE_TAP_WINDOW
	return false

func is_on_current_vine() -> bool:
	if current_vine.is_empty():
		return false
	var climb_rect: Rect2 = current_vine.grab_rect
	return absf(global_position.x - climb_rect.get_center().x) <= climb_rect.size.x * 0.5 \
		and global_position.y >= float(current_vine.top_y) - 1.0 \
		and global_position.y <= float(current_vine.bottom_y) + 1.0

func update_vine_climb(vertical: float, delta: float) -> void:
	var speed: float = current_vine.speed
	velocity = Vector2(0.0, vertical * speed)
	if not is_zero_approx(vertical):
		climb_animation_time += delta * speed / THIN_VINE_CLIMB_SPEED
	update_climb_frame()

func finish_vine_movement(vertical: float) -> void:
	var top_y: float = current_vine.top_y
	var bottom_y: float = current_vine.bottom_y
	global_position.y = clampf(global_position.y, top_y, bottom_y)
	if vertical < 0.0 and global_position.y <= top_y:
		velocity.y = 0.0
		if current_vine.direction == &"down":
			# 下垂藤蔓的顶端接回宿主平台，按真实平台高度落脚。
			exit_vine()
	elif vertical > 0.0 and (global_position.y >= bottom_y or is_on_floor()):
		velocity.y = 0.0
		exit_vine()

func update_climb_frame() -> void:
	var frame_size := Vector2(CLIMB_TEXTURE.get_width() / float(CLIMB_FRAMES), CLIMB_TEXTURE.get_height())
	var frame := int(climb_animation_time * 9.0) % CLIMB_FRAMES
	sprite.region_rect = Rect2(Vector2(frame * frame_size.x, 0), frame_size)

func show_walk_frame() -> void:
	var frame_size := Vector2(WALK_TEXTURE.get_width() / float(WALK_FRAMES), WALK_TEXTURE.get_height())
	var frame := int(walk_animation_time * 10.0) % WALK_FRAMES
	sprite.texture = WALK_TEXTURE
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2(frame * frame_size.x, 0), frame_size)
	sprite.position = Vector2(0, -31)
	sprite.scale = Vector2(38.0 / frame_size.x, 62.0 / frame_size.y)
	sprite.flip_h = facing < 0.0

func show_idle() -> void:
	sprite.texture = IDLE_TEXTURE
	sprite.region_enabled = false
	sprite.position = Vector2(0, -31)
	sprite.scale = Vector2(27.0 / 326.0, 62.0 / 935.0)
	sprite.flip_h = facing < 0.0

func play_portal_disassembly() -> void:
	await play_portal_sheet(PORTAL_DISASSEMBLY_TEXTURE)

func play_portal_reassembly() -> void:
	await play_portal_sheet(PORTAL_REASSEMBLY_TEXTURE)

func walk_out_of_portal(target_position: Vector2, duration: float = 0.45) -> void:
	var direction := signf(target_position.x - global_position.x)
	var walk_tween := create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	walk_tween.tween_property(self, "global_position", target_position, duration)
	while walk_tween.is_running():
		show_external_horizontal_movement(direction, maxf(get_process_delta_time(), 1.0 / 60.0))
		await get_tree().process_frame
	global_position = target_position
	show_external_horizontal_movement(0.0, 0.0)

func play_portal_sheet(texture: Texture2D) -> void:
	footstep_audio.stop()
	for frame_index in PORTAL_ANIMATION_FRAMES:
		show_portal_frame(texture, frame_index)
		await get_tree().create_timer(PORTAL_FRAME_DURATION).timeout

func show_portal_frame(texture: Texture2D, frame_index: int) -> void:
	var frame_size := Vector2(
		texture.get_width() / float(PORTAL_ANIMATION_COLUMNS),
		texture.get_height() / 2.0,
	)
	var row := frame_index / PORTAL_ANIMATION_COLUMNS
	sprite.texture = texture
	sprite.region_enabled = true
	sprite.region_rect = Rect2(
		Vector2((frame_index % PORTAL_ANIMATION_COLUMNS) * frame_size.x, row * frame_size.y),
		frame_size,
	)
	sprite.position = Vector2(0, -31)
	# 帧格本身高 512px，但完整站立角色只占约 396px。按真实角色轮廓缩放，
	# 让进入传送门前后的身高都保持 62px，不再在切换动画时突然缩小。
	var portal_scale := 62.0 / PORTAL_REFERENCE_CHARACTER_HEIGHT
	sprite.scale = Vector2(portal_scale, portal_scale)
	sprite.flip_h = false
