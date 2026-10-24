class_name Yanren
extends CharacterBody2D

enum State { WANDER, APPROACH }

const IDLE_TEXTURE := preload("res://assets/monsters/yanren-idle-front-variant-a.png")
const GRAVITY := 1500.0
const WORLD_LEFT := 20.0
const WORLD_RIGHT := 3820.0
const CHARACTER_HEIGHT := 70.0
const JUMP_SPEED := 560.0
const JUMP_COOLDOWN := 0.8
const RAMP_STEP_HEIGHT := 16.0
const OBSTACLE_PROBE_DISTANCE := 24.0
const MAX_JUMP_OBSTACLE_HEIGHT := 92.0

@export var detection_radius := 300.0
@export var wander_speed := 90.0
@export var approach_speed := 180.0
@export var stopping_distance := 48.0
@export var wander_radius := 240.0
@export var target_path: NodePath
@export var persistent_id := 0
@export var monster_kind: StringName = &"yanren"
@export var max_health := 15
@export var attack_kind: StringName = &"claw"
@export var display_height := CHARACTER_HEIGHT

@onready var sprite: AnimatedSprite2D = $Sprite

var state := State.WANDER
var target: Node2D
var wander_center_x := 0.0
var wander_direction := 0.0
var wander_time_left := 0.0
var rng := RandomNumberGenerator.new()
var jump_cooldown_remaining := 0.0

func _ready() -> void:
	add_to_group("wilderness_monsters")
	add_to_group(String(monster_kind))
	target = get_node_or_null(target_path) as Node2D
	if target is PhysicsBody2D:
		# 当前只做靠近行为，避免把玩家挤走或堵住玩家的通路。
		add_collision_exception_with(target)
	rng.randomize()
	wander_center_x = global_position.x
	choose_wander_action()
	var texture := sprite.sprite_frames.get_frame_texture(&"idle", 0)
	if texture != null:
		sprite.scale = Vector2.ONE * display_height / texture.get_height()
	sprite.position = Vector2(0.0, -display_height * 0.5)
	floor_snap_length = 14.0
	floor_max_angle = deg_to_rad(55.0)
	update_visual(0.0)

func _physics_process(delta: float) -> void:
	jump_cooldown_remaining = maxf(0.0, jump_cooldown_remaining - delta)
	var player_is_near := is_instance_valid(target) \
		and global_position.distance_squared_to(target.global_position) <= detection_radius * detection_radius
	var previous_state := state
	state = State.APPROACH if player_is_near else State.WANDER
	if state == State.WANDER and previous_state == State.APPROACH:
		# 丢失目标后从当前位置游荡，不瞬移或强行折返出生点。
		wander_center_x = global_position.x
		choose_wander_action()
	var direction := 0.0
	var speed := wander_speed
	if state == State.APPROACH:
		var offset_x := target.global_position.x - global_position.x
		if absf(offset_x) > stopping_distance:
			direction = signf(offset_x)
			# 最后一帧精确停在玩家旁边，避免来回越过目标抖动。
			speed = minf(approach_speed, (absf(offset_x) - stopping_distance) / delta)
	else:
		wander_time_left -= delta
		if wander_time_left <= 0.0:
			choose_wander_action()
		if global_position.x <= maxf(WORLD_LEFT, wander_center_x - wander_radius):
			wander_direction = 1.0
		elif global_position.x >= minf(WORLD_RIGHT, wander_center_x + wander_radius):
			wander_direction = -1.0
		direction = wander_direction
	velocity.x = direction * speed
	velocity.y += GRAVITY * delta
	if is_on_floor() and not is_zero_approx(direction):
		var obstacle := find_forward_obstacle(direction)
		if obstacle != null:
			if is_walkable_ramp_join(obstacle):
				step_onto_ramp(direction)
			elif can_jump_over_obstacle(direction):
				velocity.y = -JUMP_SPEED
				jump_cooldown_remaining = JUMP_COOLDOWN
			elif state == State.WANDER and is_on_wall():
				wander_direction = -direction
				velocity.x = wander_direction * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, WORLD_LEFT, WORLD_RIGHT)
	if persistent_id > 0:
		GameState.update_wilderness_monster_position(persistent_id, global_position)
	update_visual(velocity.x)

func find_forward_obstacle(direction: float) -> KinematicCollision2D:
	var motion := Vector2(direction * OBSTACLE_PROBE_DISTANCE, 0.0)
	var normal := get_floor_normal()
	if normal.y < -0.1:
		# 沿当前坡面探测，不能把上坡时前方升高的地面当成障碍。
		motion.y = -normal.x / normal.y * motion.x
	var collision := KinematicCollision2D.new()
	if test_move(global_transform, motion, collision) and is_blocking_contact(collision, direction):
		return collision
	# 斜面与小障碍同时接触时，还要检查上一帧真正挡住前进的碰撞。
	for index in get_slide_collision_count():
		collision = get_slide_collision(index)
		if is_blocking_contact(collision, direction):
			return collision
	return null

func is_blocking_contact(collision: KinematicCollision2D, direction: float) -> bool:
	var normal := collision.get_normal()
	return normal.x * direction < -0.25 and normal.y > -cos(floor_max_angle)

func is_ramp_contact(collision: KinematicCollision2D) -> bool:
	var collider := collision.get_collider()
	return collider is Node and collider.is_in_group("drop_through_ramp")

func is_walkable_ramp_join(collision: KinematicCollision2D) -> bool:
	if is_ramp_contact(collision):
		return true
	var collider := collision.get_collider()
	if not (collider is Node and collider.is_in_group("vine_pass_through_platform")):
		return false
	for index in get_slide_collision_count():
		var floor_collision := get_slide_collision(index)
		if is_ramp_contact(floor_collision) and floor_collision.get_normal().y <= -cos(floor_max_angle):
			return true
	# 自动贴坡时未必留下 slide collision，但仍保留可靠的坡面法线。
	return absf(get_floor_normal().x) > 0.05

func step_onto_ramp(direction: float) -> void:
	# 接头处的薄碰撞边缘也按小台阶跨上去，不触发跳跃。
	var ahead := global_position + Vector2(direction * OBSTACLE_PROBE_DISTANCE, 0.0)
	var query := PhysicsRayQueryParameters2D.create(
		ahead + Vector2(0.0, -RAMP_STEP_HEIGHT), ahead + Vector2(0.0, floor_snap_length), collision_mask)
	var excluded: Array[RID] = [get_rid()]
	if is_instance_valid(target) and target is CollisionObject2D:
		excluded.append(target.get_rid())
	query.exclude = excluded
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.normal.y >= -cos(floor_max_angle):
		return
	var rise := global_position.y - float(hit.position.y)
	if rise <= 0.0 or rise > RAMP_STEP_HEIGHT:
		return
	var lifted := global_transform
	lifted.origin.y -= rise + safe_margin
	var collision := KinematicCollision2D.new()
	if not test_move(global_transform, Vector2(0.0, -rise - safe_margin)) \
			and (not test_move(lifted, Vector2(direction * OBSTACLE_PROBE_DISTANCE, 0.0), collision) \
				or not is_blocking_contact(collision, direction)):
		global_position.y -= rise + safe_margin
		velocity.y = 0.0

func can_jump_over_obstacle(direction: float) -> bool:
	if jump_cooldown_remaining > 0.0:
		return false
	# 跳高范围内仍是实墙，或头顶有实体阻挡时，不能原地反复撞墙跳。
	if test_move(global_transform, Vector2(0.0, -MAX_JUMP_OBSTACLE_HEIGHT)):
		return false
	var lifted := global_transform
	lifted.origin.y -= MAX_JUMP_OBSTACLE_HEIGHT
	var collision := KinematicCollision2D.new()
	return not test_move(lifted, Vector2(direction * OBSTACLE_PROBE_DISTANCE, 0.0), collision) \
		or not is_blocking_contact(collision, direction)

func choose_wander_action() -> void:
	# 随机向左、向右或停留，避免始终单向滑行。
	wander_direction = float(rng.randi_range(-1, 1))
	wander_time_left = rng.randf_range(1.2, 3.0)

func update_visual(horizontal_speed: float) -> void:
	if not is_zero_approx(horizontal_speed):
		sprite.flip_h = horizontal_speed < 0.0
	# 向右原件，向左整体镜像；不均匀的低帧率表现拖腿与承重停顿。
	if not is_zero_approx(horizontal_speed) and sprite.sprite_frames.has_animation(&"walk") \
			and sprite.sprite_frames.get_frame_count(&"walk") > 1:
		sprite.play(&"walk")
	else:
		sprite.animation = &"idle"
		sprite.frame = 0
		sprite.stop()
	# 待机可能被野区处理成小图；行走帧使用高分辨率图集，统一游戏高度。
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture != null:
		sprite.scale = Vector2.ONE * display_height / texture.get_height()
		sprite.position = Vector2(0.0, -display_height * 0.5)
