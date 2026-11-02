extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const CLAW := preload("res://assets/items/monster_parts/yanren-claw-v1.png")
const SOFT_ORB := preload("res://assets/items/monster_parts/slime-crystal-orb-v2-soft.png")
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
	state.wilderness_drops.clear()
	state.health = 10
	state.ammo = 2
	state.ammo_shots_used = 0
	state.wilderness_monsters[1] = {"id": 1, "kind": &"slime", "health": 2, "position": Vector2(800, 598)}
	state.wilderness_monsters[2] = {"id": 2, "kind": &"yanren", "health": 2, "position": Vector2(920, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.player.set_physics_process(false)
	for monster in world.spawned_monsters.values():
		monster.set_physics_process(false)
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	await process_frame
	combat.resolving = true
	check(combat.begin_encounter(world.spawned_monsters[1]), "两只混合怪物进入同一场战斗")
	var own: Array[Dictionary] = [{"id": "player", "health": 10, "max_health": 10,
		"weapons": [&"gun", &"gun"]}]
	var opponents: Array[Dictionary] = [
		{"id": "enemy_1", "kind": &"slime", "name": "史莱姆", "health": 2,
			"max_health": 5, "weapons": [&"slime_bump"], "persistent_id": 1},
		{"id": "enemy_2", "kind": &"yanren", "name": "赝人", "health": 2,
			"max_health": 15, "weapons": [&"claw"], "persistent_id": 2},
	]
	var session := Session.new()
	for seed_value in 100:
		session.rng.seed = seed_value
		session.setup(own, opponents, state.remaining_ammo_shots())
		if session.acting_side == Session.Side.PLAYER:
			break
	combat.session = session
	combat.resolving = false
	combat.page.set_participants(combat._display_team(session.allies), combat._display_team(session.enemies))
	combat._arrange_page()
	combat._refresh_turn()
	combat._on_attack_requested("player", "enemy_1")
	await create_timer(0.42, true).timeout
	check(combat.page.visible and combat.session.outcome == Session.Outcome.ACTIVE,
		"击败第一只后仍留在双怪战斗中")
	check(combat.battle_drop_nodes.has("enemy_1") and combat.battle_drop_nodes["enemy_1"].texture == SOFT_ORB,
		"史莱姆原位置显示第二版软塌塌晶球")
	check(state.wilderness_drops.has(1) and state.wilderness_drops[1].position == Vector2(800, 598)
		and world.spawned_drops[1].texture == SOFT_ORB and not world.spawned_monsters.has(1),
		"史莱姆在野区原位置换成晶球")
	await create_timer(0.3, true).timeout
	combat._on_attack_requested("player", "enemy_2")
	await create_timer(0.42, true).timeout
	check(combat.battle_drop_nodes.has("enemy_2") and combat.battle_drop_nodes["enemy_2"].texture == CLAW,
		"赝人原位置显示爪子")
	check(state.wilderness_drops[2].position == Vector2(920, 598)
		and world.spawned_drops[2].texture == CLAW and state.wilderness_monsters.is_empty(),
		"赝人的野区原位置换成爪子，怪物记录清除")
	var elapsed: float = (Time.get_ticks_msec() - combat.last_drop_visible_msec) / 1000.0
	await create_timer(maxf(0.01, 1.25 - elapsed), true).timeout
	check(combat.page.visible and paused, "最后一只倒下约1.25秒后仍可看到掉落物")
	elapsed = (Time.get_ticks_msec() - combat.last_drop_visible_msec) / 1000.0
	await create_timer(maxf(0.01, 1.75 - elapsed), true).timeout
	check(not combat.page.visible and not paused, "最后一只掉落物展示至少1.5秒后才结束战斗")
	world.queue_free()
	await process_frame
	await process_frame
	var revisited: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(revisited)
	current_scene = revisited
	revisited.get_node("Music").stop()
	revisited.get_node("WildernessCombat").set_physics_process(false)
	check(revisited.spawned_monsters.is_empty() and revisited.spawned_drops.size() == 2,
		"重新进入野区后怪物不复活，两件掉落物仍留在原地")
	revisited.queue_free()
	await process_frame
	await process_frame
	await create_timer(0.5).timeout
	print("RESULT: monster drops failures=", failures)
	quit(1 if failures > 0 else 0)
