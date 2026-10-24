extends SceneTree

var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	state.wilderness_monsters.clear()
	state.health = 8
	for id in range(1, 15):
		var kind: StringName = &"slime" if id % 2 == 1 else &"yanren"
		var position := Vector2(800, 598) if id == 1 else Vector2(920, 598)
		if id == 13:
			position.x = 1170
		elif id == 14:
			position.x = 2200
		state.wilderness_monsters[id] = {"id": id, "kind": kind,
			"health": 5 if kind == &"slime" else 15, "position": position}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	world.player.set_physics_process(false)
	for monster in world.spawned_monsters.values():
		monster.set_physics_process(false)
	await physics_frame
	await process_frame
	world.player.global_position = Vector2(752, 598)
	combat._physics_process(1.0 / 60.0)
	check(combat.session != null and paused and combat.page.visible, "碰到怪物堆只开启一场战斗")
	if combat.session != null:
		check(combat.session.enemies.size() == 13, "同一堆的13只怪物全部参战，包括距离触发者超过260像素的末端")
		check(combat.session.find_member("enemy_13").get("kind") == &"slime", "相邻怪物串起的史莱姆保留原种类")
		check(combat.session.find_member("enemy_14").is_empty(), "远处不相连的怪物不被卷入")
		check(combat.page.enemy_panel.members.size() == 13 and combat.page.fighters.size() == 14,
			"超过十只时每只怪物都有血条和场上形象")
		check(int(combat.session.find_member("player").health) == 8, "群战沿用玩家入战前血量")
		check(combat._encounter_group(world.spawned_monsters[1]).size() == 13, "场上怪物保持为同一连通队伍")
	combat.session = null
	combat.owns_pause = false
	combat.page.hide()
	paused = false
	await create_timer(0.5).timeout
	world.queue_free()
	await process_frame
	await process_frame
	print("RESULT: pile encounter failures=", failures)
	quit(1 if failures > 0 else 0)
