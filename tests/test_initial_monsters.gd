extends SceneTree

var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func load_world() -> Node2D:
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.get_node("WildernessCombat").set_physics_process(false)
	world.player.set_physics_process(false)
	for monster in world.spawned_monsters.values():
		monster.set_physics_process(false)
	return world

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	var counts := {&"yanren": 0, &"slime": 0}
	check(state.wilderness_monsters.size() == 7, "进入野区前世界已经生成7只初始怪物")
	for record: Dictionary in state.wilderness_monsters.values():
		counts[record.kind] += 1
		check(record.health == state.monster_definition(record.kind).max_health, "初始怪物具有各自正确的满血量")
		check(record.position.x >= 340.0 and record.position.x <= 3720.0, "初始怪物位于野区有效地面")
		for room: Rect2 in state.WILDERNESS_STONE_ROOMS:
			check(not room.grow(50.0).has_point(record.position), "初始怪物避开石屋墙体")
	check(counts[&"yanren"] == 3 and counts[&"slime"] == 4, "开局恰有3个赝人和4个史莱姆")
	state.spawn_initial_wilderness_monsters()
	check(state.wilderness_monsters.size() == 7, "再次初始化不重复添加")
	var world := load_world()
	for frame in 12:
		await physics_frame
	check(world.spawned_monsters.size() == 7, "首次进入野区恢复全部7只实体")
	check(get_nodes_in_group("yanren").size() == 3 and get_nodes_in_group("slime").size() == 4, "野区实际实体种类数量正确")
	var removed_id: int = state.wilderness_monsters.keys()[0]
	var survivor_id: int = state.wilderness_monsters.keys()[1]
	state.wilderness_monsters.erase(removed_id)
	state.wilderness_monsters[survivor_id].health = 2
	state.update_wilderness_monster_position(survivor_id, Vector2(2200, 598))
	world.queue_free()
	await process_frame
	await process_frame
	state.spawn_initial_wilderness_monsters()
	world = load_world()
	for frame in 12:
		await physics_frame
	check(world.spawned_monsters.size() == 6 and not world.spawned_monsters.has(removed_id), "再次进入保留死亡结果，不补怪也不重复生成")
	check(world.spawned_monsters[survivor_id].global_position == Vector2(2200, 598), "再次进入保留怪物位置")
	check(state.wilderness_monsters[survivor_id].health == 2, "再次进入保留受伤血量")
	world.queue_free()
	await process_frame
	await process_frame
	state.day_cycle_time = 180.0
	state.night_monster_clock = 0.0
	state.advance_world_time(360.0)
	check(state.wilderness_monsters.size() == 6, "白天不追加怪物")
	state.advance_world_time(179.0)
	check(state.wilderness_monsters.size() == 6, "夜间未满三分钟不追加")
	state.advance_world_time(1.0)
	check(state.wilderness_monsters.size() == 7, "野区未加载时夜间满三分钟仍追加一只")
	state.spawn_initial_wilderness_monsters()
	check(state.wilderness_monsters.size() == 7 and not state.wilderness_monsters.has(removed_id), "夜间追加后也不重新生成初始怪物")
	print("RESULT: initial wilderness monsters failures=", failures)
	quit(1 if failures > 0 else 0)
