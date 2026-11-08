extends SceneTree

var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func set_card(state: Node, number: int) -> void:
	state.items.clear()
	state.access_tags.clear()
	if number > 0:
		var tag := StringName("room_%02d" % number)
		state.items.append({"kind": &"card", "access_tag": tag})
		state.access_tags[tag] = true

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
	set_card(state, 0)
	check(city.lobby_room_for_owned_card().is_empty(), "没有房卡不能从大堂木门进入客房")
	set_card(state, 1)
	check(city.lobby_room_for_owned_card().is_empty(), "电梯可达的左侧客房不经大堂木门传送")
	set_card(state, 2)
	check(city.lobby_room_for_owned_card().get("number", 0) == 2, "02号房卡只指向右侧02号客房")
	state.access_tags.clear()
	check(city.lobby_room_for_owned_card().is_empty(), "仅有房卡物品但没有对应权限也不能进入")
	state.access_tags[&"master_key"] = true
	check(city.lobby_room_for_owned_card().is_empty(), "通用权限不能代替对应房卡授权")
	set_card(state, 8)
	check(city.lobby_room_for_owned_card().get("number", 0) == 8, "右侧08号客房可由对应房卡进入")
	set_card(state, 2)
	city.lobby_double_open = true
	city.player.global_position = Vector2(650, 630)
	city._process(1.0 / 60.0)
	check(city.assigned_room_inside == 2 and city.player.global_position.x > 700 and city.player.global_position.y == city.FLOOR_LEVELS[1] - 2.0,
		"走进开着的大堂木门后进入房卡对应的右侧客房")
	check(city.opened_room_doors.get(&"room_02", false), "目标客房门保持打开，可供返回大堂")
	city.player.global_position = Vector2(685, city.FLOOR_LEVELS[1] - 2.0)
	city._process(city.HOTEL_TRANSFER_COOLDOWN + 0.01)
	check(city.assigned_room_inside == 0 and city.player.global_position == Vector2(710, city.FLOOR_LEVELS[0] - 2.0),
		"从对应客房门返回一层大堂")
	city.ui.show_notice("房卡提示")
	check(city.ui.notice_layer.layer == 100 and city.ui.notice_panel.visible and city.ui.notice_label.text == "房卡提示", "黑底白字提示显示在最高界面层")
	for audio in city.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	city.queue_free()
	for frame in 12:
		await physics_frame
	print("RESULT: hotel lobby room access failures=", failures)
	quit(1 if failures > 0 else 0)
