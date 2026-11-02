extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const Art := preload("res://scripts/combat_weapon_art.gd")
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
	for kind: StringName in [&"machine_gun", &"gatling"]:
		await check_burst(state, kind)
	await create_timer(0.5).timeout
	print("RESULT: burst weapon failures=", failures)
	quit(1 if failures > 0 else 0)

func check_burst(state: Node, kind: StringName) -> void:
	state.health = 10
	state.ammo = 4
	state.ammo_shots_used = 0
	state.items.clear()
	state.items.append({"id": &"test_burst", "kind": kind})
	state.wilderness_monsters.clear()
	state.wilderness_monsters[91] = {"id": 91, "kind": &"yanren", "health": 15, "position": Vector2(800, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.player.set_physics_process(false)
	world.spawned_monsters[91].set_physics_process(false)
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	await process_frame
	combat.resolving = true
	check(combat.begin_encounter(world.spawned_monsters[91]), "%s 从真实背包进入战斗" % kind)
	check(combat.session.allies[0].weapons == [kind] and combat.page.allies[0].weapon == Art.texture_for(kind),
		"%s 真实战斗读取武器并展示专属图标" % kind)
	var own: Array[Dictionary] = [{"id": "player", "health": 10, "max_health": 10, "weapons": [kind]}]
	var opponents: Array[Dictionary] = [{"id": "enemy_91", "kind": &"yanren", "name": "赝人",
		"health": 15, "max_health": 15, "weapons": [&"claw"], "persistent_id": 91}]
	var session := Session.new()
	for seed_value in 100:
		session.rng.seed = seed_value
		session.setup(own, opponents, state.remaining_ammo_shots())
		if session.acting_side == Session.Side.PLAYER:
			break
	combat.session = session
	combat.resolving = false
	combat._refresh_turn()
	var cost := 6 if kind == &"machine_gun" else 12
	combat._on_attack_requested("player", "enemy_91")
	var final_health := int(session.find_member("enemy_91").health)
	check(combat.resolving and combat.page.attack_button.disabled, "%s 连发时锁定攻击按钮" % kind)
	check(state.remaining_ammo_shots() == 12 - cost, "%s 按发射数扣弹" % kind)
	check(int(combat.page.enemies[0].health) == 15, "%s 开枪前血条不提前跳到最终值" % kind)
	# 本测试只验证这一轮连射，避免随后随机行动方启动新的异步回合。
	session.ready = false
	await create_timer(0.16, true).timeout
	check(combat.page.attack_in_progress and "第" in combat.page.turn_label.text,
		"%s 逐发显示开火进度" % kind)
	await create_timer(float(cost) * 0.09 + 0.08, true).timeout
	check(not combat.page.attack_in_progress and int(combat.page.enemies[0].health) == final_health,
		"%s 连射结束后血条与真实结算一致" % kind)
	check(combat.page.animation_root.get_children().all(func(node: Node) -> bool: return not node is Line2D),
		"%s 弹道效果已清理" % kind)
	await create_timer(0.5, true).timeout
	combat.session = null
	combat.owns_pause = false
	paused = false
	for audio in world.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	world.queue_free()
	await process_frame
	await process_frame
