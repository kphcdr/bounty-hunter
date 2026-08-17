class_name BountyHunterPlayer
extends CharacterBody2D

enum State { GROUND, CLIMB }

const WALK_SPEED := 270.0
const CLIMB_SPEED := 185.0
const JUMP_SPEED := 560.0
const GRAVITY := 1500.0
const FLOOR_Y := 630.0
const WORLD_LEFT := 20.0
const WORLD_RIGHT := 3820.0
const LADDERS := [
	Rect2(1080, 380, 54, 250),
	Rect2(1580, 490, 54, 140), Rect2(2160, 360, 54, 270),
	Rect2(2690, 470, 54, 160), Rect2(3280, 330, 54, 300),
	Rect2(3650, 220, 54, 410),
]
const WALK_FRAMES := 8
const CLIMB_FRAMES := 8
const WALK_TEXTURE := preload("res://assets/player/player-walk.png")
const CLIMB_TEXTURE := preload("res://assets/player/player-climb.png")
const IDLE_TEXTURE := preload("res://assets/player/player-idle-front.png")
const FOOTSTEP_SOUND := preload("res://Audio/SFX/footsteps_stone_loop_v1.ogg")

@onready var sprite: Sprite2D = $Sprite2D

var state := State.GROUND
var climb_animation_time := 0.0
var walk_animation_time := 0.0
var facing := 1.0
var footstep_audio: AudioStreamPlayer2D
var current_ladder := Rect2()

func _ready() -> void:
	footstep_audio = AudioStreamPlayer2D.new()
	footstep_audio.stream = FOOTSTEP_SOUND
	footstep_audio.volume_db = -9.0
	add_child(footstep_audio)
	show_idle()

func _physics_process(delta: float) -> void:
	var horizontal := Input.get_axis("move_left", "move_right")
	var vertical := Input.get_axis("move_up", "move_down")
	var nearby_ladder := find_active_ladder()
	var inside_ladder := nearby_ladder.size != Vector2.ZERO
	match state:
		State.GROUND:
			velocity.x = horizontal * WALK_SPEED
			if inside_ladder and not is_zero_approx(vertical):
				enter_ladder(nearby_ladder)
				# 从楼板顶部按 S 时先把脚移到单向楼板下方，才能真正向下爬。
				if vertical > 0.0 and is_on_floor():
					global_position.y += 14.0
			elif Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y = -JUMP_SPEED
			else:
				velocity.y += GRAVITY * delta
			if not is_zero_approx(horizontal):
				if not footstep_audio.playing:
					footstep_audio.play()
				facing = signf(horizontal)
				walk_animation_time += delta
				show_walk_frame()
			else:
				footstep_audio.stop()
				show_idle()
		State.CLIMB:
			footstep_audio.stop()
			velocity = Vector2(0.0, vertical * CLIMB_SPEED)
			global_position.x = current_ladder.get_center().x
			# 进入攀爬状态后持续更新逐帧动画；移动时按正常速度播放。
			if not is_zero_approx(vertical):
				climb_animation_time += delta
			update_climb_frame()
			var upper_landing := current_ladder.position.y + 30.0
			var lower_landing := current_ladder.end.y
			if vertical < 0.0 and global_position.y <= upper_landing:
				exit_ladder_at(upper_landing - 2.0)
			elif vertical > 0.0 and global_position.y >= lower_landing:
				exit_ladder_at(lower_landing - 2.0)
			elif not is_zero_approx(horizontal) and (absf(global_position.y - upper_landing) < 25.0 or absf(global_position.y - lower_landing) < 25.0):
				exit_ladder_at(upper_landing - 2.0 if absf(global_position.y - upper_landing) < absf(global_position.y - lower_landing) else lower_landing - 2.0)
				velocity.x = horizontal * WALK_SPEED

	move_and_slide()
	global_position.x = clampf(global_position.x, WORLD_LEFT, WORLD_RIGHT)
	if state == State.CLIMB:
		global_position.y = clampf(global_position.y, current_ladder.position.y + 20.0, current_ladder.end.y)
	if global_position.y > 820.0:
		global_position = Vector2(640, 570)
		velocity = Vector2.ZERO

func set_floor_height(floor_y: float) -> void:
	state = State.GROUND
	velocity = Vector2.ZERO
	global_position.y = floor_y - 2.0
	show_idle()

func enter_ladder(ladder: Rect2) -> void:
	state = State.CLIMB
	current_ladder = ladder
	velocity = Vector2.ZERO
	global_position.x = ladder.get_center().x
	sprite.texture = preload("res://assets/player/player-climb.png")
	sprite.region_enabled = true
	var frame_size := Vector2(CLIMB_TEXTURE.get_width() / float(CLIMB_FRAMES), CLIMB_TEXTURE.get_height())
	sprite.region_rect = Rect2(Vector2.ZERO, frame_size)
	sprite.position = Vector2(0, -35)
	sprite.scale = Vector2(43.0 / frame_size.x, 70.0 / frame_size.y)
	sprite.flip_h = false

func exit_ladder() -> void:
	state = State.GROUND
	global_position.y = minf(global_position.y, FLOOR_Y)
	show_idle()

func exit_ladder_at(landing_y: float) -> void:
	state = State.GROUND
	global_position.y = landing_y
	velocity = Vector2.ZERO
	show_idle()

func find_active_ladder() -> Rect2:
	for ladder in LADDERS:
		# 同时检测脚下和下方探针，让站在梯子顶端按 S 也能抓住梯子。
		if ladder.grow(24.0).has_point(global_position) or ladder.grow(24.0).has_point(global_position + Vector2(0, 36)):
			return ladder
	return Rect2()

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
