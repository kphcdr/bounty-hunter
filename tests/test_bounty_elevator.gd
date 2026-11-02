extends SceneTree

const STEP := 1.0 / 60.0
var failures := 0
var city: Node2D

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func tick(delta: float = STEP) -> void:
	await physics_frame
	city._process(delta)
	# 使用实际场景的乘梯判断；走出电梯后恢复玩家正常物理移动。
	if city.player.is_physics_processing():
		city.player._physics_process(delta)
	city.player.set_physics_process(false)

func walk(action: StringName, frames: int) -> void:
	Input.action_press(action)
	for frame in frames:
		await tick()
	Input.action_release(action)

func park_at(floor_index: int, x: float) -> void:
	city.bounty_elevator_floor = floor_index
	city.bounty_elevator_target_floor = floor_index
	city.bounty_elevator_y = city.BOUNTY_FLOOR_LEVELS[floor_index]
	city.bounty_elevator_moving = false
	city.player.global_position = Vector2(x, city.bounty_elevator_y - 2.0)
	city.player.velocity = Vector2.ZERO
	await physics_frame

func travel(action: StringName, target_floor: int, horizontal: StringName) -> void:
	# W/S 通过真实输入入口起步，行程中持续按住横向键。
	await physics_frame
	Input.action_press(action)
	await tick()
	Input.action_release(action)
	check(city.bounty_elevator_moving, "按W/S应启动赏金电梯")
	Input.action_press(horizontal)
	var remained_inside := true
	for frame in 180:
		await tick()
		remained_inside = remained_inside and city.is_player_inside_bounty_elevator()
		remained_inside = remained_inside and city.player.global_position.x + 14.0 <= city.BOUNTY_ELEVATOR_RIGHT
		if not city.bounty_elevator_moving:
			break
	Input.action_release(horizontal)
	check(remained_inside, "右侧开放时，升降途中按住横向键仍不能脱离轿厢")
	check(not city.bounty_elevator_moving and city.bounty_elevator_floor == target_floor, "电梯应到达目标楼层")
	check(absf(city.player.global_position.y - city.BOUNTY_FLOOR_LEVELS[target_floor]) <= 2.1, "到站时角色应站在本层地板高度")

func run_checks() -> void:
	root.get_node("GameState").set_process(false)
	root.gui_disable_input = true
	city = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	city.set_process(false)
	city.player.set_physics_process(false)
	city.get_node("Music").stop()
	await physics_frame
	await process_frame

	# 最底层的入口与楼上相反：右侧通向室外，左侧不能穿进大楼。
	await park_at(0, 3630.0)
	await walk(&"move_left", 60)
	check(city.player.global_position.x - 14.0 >= city.BOUNTY_ELEVATOR_LEFT - 0.1,
		"最底层持续左移应被左墙挡住")
	check(city.is_player_inside_bounty_elevator(), "最底层撞左墙后仍留在轿厢")
	await park_at(0, 3630.0)
	Input.action_press("move_left")
	await tick(0.5)
	Input.action_release("move_left")
	check(city.player.global_position.x - 14.0 >= city.BOUNTY_ELEVATOR_LEFT - 0.1,
		"最底层大帧间隔也不能穿过左墙")
	await park_at(0, 3500.0)
	await walk(&"move_right", 40)
	check(city.player.global_position.x + 14.0 <= city.BOUNTY_ELEVATOR_GROUND_LEFT_WALL.position.x + 0.1,
		"最底层从大厅也不能向右穿过左墙")
	await park_at(0, 3630.0)
	await walk(&"move_right", 32)
	check(city.player.global_position.x > city.BOUNTY_ELEVATOR_RIGHT + 40.0,
		"最底层可从右侧走出电梯到室外")
	check(absf(city.player.global_position.y - city.bounty_elevator_y) < 3.0,
		"最底层出梯后由室外地面承接")
	await walk(&"move_left", 32)
	check(city.is_player_inside_bounty_elevator(), "最底层可从右侧重新走入电梯")

	for floor_index in range(1, city.BOUNTY_FLOOR_LEVELS.size()):
		await park_at(floor_index, 3630.0)
		# 单独检查水平通道，楼外没有楼板，不把正常下落误判为右侧阻挡。
		city.player.move_and_collide(Vector2(140.0, 0.0))
		check(city.player.global_position.x > city.BOUNTY_ELEVATOR_RIGHT + 40.0,
			"第%d层右侧没有遗留墙体碰撞" % (floor_index + 1))
		city.player.move_and_collide(Vector2(-140.0, 0.0))
		check(city.is_player_inside_bounty_elevator(),
			"第%d层右侧通道可反向通过" % (floor_index + 1))
		await park_at(floor_index, 3630.0)
		await walk(&"move_left", 32)
		check(city.player.global_position.x < city.BOUNTY_ELEVATOR_LEFT - 40.0,
			"第%d层可向左走出电梯" % (floor_index + 1))
		check(absf(city.player.global_position.y - city.bounty_elevator_y) < 3.0,
			"第%d层出梯后由本层楼板承接" % (floor_index + 1))
		await walk(&"move_right", 32)
		check(city.is_player_inside_bounty_elevator(), "第%d层可从大厅重新走入电梯" % (floor_index + 1))

	await park_at(0, 3730.0)
	await walk(&"move_left", 20)
	for floor_index in range(1, city.BOUNTY_FLOOR_LEVELS.size()):
		await travel(&"move_up", floor_index, &"move_right")
	for floor_index in range(city.BOUNTY_FLOOR_LEVELS.size() - 2, -1, -1):
		await travel(&"move_down", floor_index, &"move_left")
	await walk(&"move_right", 40)
	check(city.player.global_position.x > city.BOUNTY_ELEVATOR_RIGHT + 40.0,
		"从楼上乘梯返回最底层后，仍可向右走出")
	check(absf(city.player.global_position.y - city.bounty_elevator_y) < 3.0,
		"返回最底层后向右出梯不会坠落")

	for audio in city.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	city.player.footstep_audio.stop()
	city.queue_free()
	for frame in 12:
		await physics_frame
	await process_frame
	await process_frame
	print("RESULT: bounty elevator failures=", failures)
	quit(1 if failures > 0 else 0)
