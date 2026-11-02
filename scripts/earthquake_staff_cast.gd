extends Node2D
## 已确认的双手握杖、抬杖、下砸动作；坐标原点为角色脚底。
signal struck(tip: Vector2)
signal finished
const STAFF := preload("res://assets/weapons/earthquake-staff-v2-black-cracks.png")
const PLAYER := preload("res://assets/player/player-idle-front.png")
const IMPACT_TIME := 0.85
var staff: Sprite2D
var head: Sprite2D
var arms: Node2D
var elapsed := 0.0
var lean := 0.0
var impacted := false
var recovering := false
var recovery_time := 0.0

func _ready() -> void:
	var face := AtlasTexture.new()
	face.atlas = PLAYER
	face.region = Rect2(24, 24, 278, 280)
	head = Sprite2D.new()
	head.texture = face
	head.centered = false
	head.scale = Vector2.ONE * 150.0 / 887.0
	add_child(head)
	staff = Sprite2D.new()
	staff.texture = STAFF
	staff.centered = false
	staff.offset = Vector2(-512, -750)
	staff.scale = Vector2.ONE * 135.0 / 1500.0
	add_child(staff)
	arms = Node2D.new()
	arms.draw.connect(_draw_arms)
	add_child(arms)
	_update_pose()

func _draw() -> void:
	var ink := Color("#252526")
	draw_line(Vector2(lean, -104 + lean * 0.5), Vector2(0, -46), ink, 4.3, true)
	draw_polyline(PackedVector2Array([Vector2(0,-46),Vector2(-12,-25),Vector2(-16,0)]), ink, 4.3, true)
	draw_polyline(PackedVector2Array([Vector2(0,-46),Vector2(16,-25),Vector2(20,0)]), ink, 4.3, true)

func _draw_arms() -> void:
	var shoulder := Vector2(lean, -91 + lean * 0.5)
	var upper_hand := staff.position
	var lower_hand := staff.position + Vector2(0,230).rotated(staff.rotation) * staff.scale
	var left_elbow := shoulder.lerp(lower_hand,0.54) + Vector2(-12,5)
	var right_elbow := shoulder.lerp(upper_hand,0.5) + Vector2(12,-3)
	var ink := Color("#252526")
	arms.draw_polyline(PackedVector2Array([shoulder,left_elbow,lower_hand]), ink, 4.3, true)
	arms.draw_polyline(PackedVector2Array([shoulder,right_elbow,upper_hand]), ink, 4.3, true)
	arms.draw_circle(upper_hand, 2.15, ink)
	arms.draw_circle(lower_hand, 2.15, ink)

func _update_pose() -> void:
	if recovering:
		var recover := smoothstep(0.0, 0.6, recovery_time)
		staff.rotation = lerpf(2.44, 0.2, recover)
		staff.position = Vector2(32,-50).lerp(Vector2(28,-80), recover)
		lean = lerpf(9.0, 0.0, recover)
	elif elapsed < 0.35:
		var lift := smoothstep(0.0, 0.35, elapsed)
		staff.position = Vector2(28,-80).lerp(Vector2(19,-114), lift)
		staff.rotation = lerpf(0.2, -0.55, lift)
		lean = -3.0 * lift
	elif elapsed < 0.58:
		staff.position = Vector2(19,-114)
		staff.rotation = -0.55
		lean = -3.0
	elif elapsed < IMPACT_TIME:
		var strike := pow(clampf((elapsed-0.58)/(IMPACT_TIME-0.58), 0.0, 1.0), 2.0)
		staff.position = Vector2(19,-114).lerp(Vector2(32,-50), strike)
		staff.rotation = lerpf(-0.55, 2.44, strike)
		lean = lerpf(-3.0, 9.0, strike)
	else:
		staff.position = Vector2(32,-50)
		staff.rotation = 2.44
		lean = 9.0
	head.position = Vector2(-23.5 + lean, -150 + lean * 0.5)
	queue_redraw()
	arms.queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if recovering:
		recovery_time += delta
	_update_pose()
	if not impacted and elapsed >= IMPACT_TIME:
		impacted = true
		struck.emit(staff.to_global(Vector2(0,-722)))
	if recovering and recovery_time >= 0.6:
		set_process(false)
		finished.emit()

func recover() -> void:
	recovering = true
	recovery_time = 0.0
