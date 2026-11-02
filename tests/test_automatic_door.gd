extends SceneTree

var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func verify_state(city: Node2D, near: bool) -> void:
	city.update_hotel_front_auto_door()
	await process_frame
	check(city.hotel_front_open == near and city.hotel_front_collision.disabled == near, "自动门状态和实体碰撞同步")
	var door: Sprite2D = city.hotel_front_auto_door
	check(door.texture == (city.AUTO_DOOR_GREEN if near else city.AUTO_DOOR_RED), "靠近亮绿灯，离开恢复红灯")
	check(door.visible and not door.region_enabled and door.get_rect().size == Vector2(192, 768), "开关门都完整保留门框，不裁切、不隐藏")
	check(door.position == Vector2(850, 566), "灯色切换时探测仪位置不跳动")

func walk_through(city: Node2D, direction: float) -> void:
	for step in 56:
		city.update_hotel_front_auto_door()
		await physics_frame
		city.player.velocity = Vector2(direction * 270.0, 100.0)
		city.player.move_and_slide()
	city.player.velocity = Vector2.ZERO
	city.update_hotel_front_auto_door()
	await process_frame

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	var city: Node2D = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	city.set_process(false)
	city.player.set_physics_process(false)
	city.get_node("Music").stop()
	await physics_frame
	await process_frame
	city.player.global_position = city.HOTEL_FRONT_DOOR_CENTER + Vector2(101, 0)
	await verify_state(city, false)
	city.player.global_position = city.HOTEL_FRONT_DOOR_CENTER + Vector2(100, 0)
	await verify_state(city, true)
	city.player.global_position = city.HOTEL_FRONT_DOOR_CENTER - Vector2(100, 0)
	await verify_state(city, true)
	city.player.global_position = city.HOTEL_FRONT_DOOR_CENTER - Vector2(101, 0)
	await verify_state(city, false)
	city.player.global_position = Vector2(980, 630)
	await walk_through(city, -1.0)
	check(city.player.global_position.x < 800, "玩家从门外向左实际穿过自动门，不被门体阻挡")
	await verify_state(city, false)
	await walk_through(city, 1.0)
	check(city.player.global_position.x > 950, "玩家从门内向右实际穿过自动门，不被门体阻挡")
	await verify_state(city, false)
	check(not city.lobby_double_open and city.opened_room_doors.is_empty(), "自动感应不会连带打开大堂双开门或客房门")
	for audio in city.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	city.queue_free()
	for frame in 12:
		await physics_frame
	await process_frame
	print("RESULT: automatic door failures=", failures)
	quit(1 if failures > 0 else 0)
