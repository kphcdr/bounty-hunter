extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const OWN_COIN := preload("res://assets/currency/s-coin.png")
const ENEMY_COIN := preload("res://assets/ui/battle/turn_banner/s-coin-back-v1.png")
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
	check(combat.begin_encounter(world.spawned_monsters[91]), "真实战斗启动回合展示")
	var own: Array[Dictionary] = [{"id": "player", "health": 10, "max_health": 10, "weapons": [&"gun"]}]
	var opponents: Array[Dictionary] = [{"id": "enemy_91", "kind": &"yanren", "name": "赝人",
		"health": 15, "max_health": 15, "weapons": [&"claw"], "persistent_id": 91}]
	var session := Session.new()
	var selected_seed := -1
	for seed_value in 1000:
		session.rng.seed = seed_value
		session.setup(own, opponents, state.remaining_ammo_shots())
		if session.acting_side != Session.Side.PLAYER:
			continue
		session.attack("player", "enemy_91")
		session.begin_round()
		if session.acting_side != Session.Side.ENEMY:
			continue
		session.attack("enemy_91", "player")
		session.begin_round()
		if session.acting_side == Session.Side.ENEMY:
			selected_seed = seed_value
			break
	check(selected_seed >= 0, "找到连续三回合我方、敌方、敌方的固定随机种子")
	session.rng.seed = selected_seed
	session.setup(own, opponents, state.remaining_ammo_shots())
	combat.session = session
	combat._show_turn_banner()
	var banner = combat.page.turn_banner
	check(session.round_number == 1 and banner.round_number == 1 and banner.own_turn
		and banner.settled_texture() == OWN_COIN, "第一回合显示数字1与我方S币正面")
	check(combat.page.attack_button.disabled and "第 1 回合" in combat.page.turn_label.text,
		"回合提示期间不能点击攻击，底部也写明第一回合")
	await create_timer(2.9, true).timeout
	check(not banner.playing and not combat.page.attack_button.disabled,
		"我方回合展示结束后才允许攻击")
	session.attack("player", "enemy_91")
	check(session.begin_round() and session.round_number == 2 and session.acting_side == Session.Side.ENEMY,
		"第二回合由真实规则抽到敌方")
	combat._show_turn_banner()
	check(banner.round_number == 2 and not banner.own_turn and banner.settled_texture() == ENEMY_COIN,
		"第二回合显示数字2与敌方菱形背面")
	check(combat.page.attack_button.disabled and "第 2 回合" in combat.page.turn_label.text,
		"敌方回合展示时仍锁定玩家攻击")
	await create_timer(0.2, true).timeout
	check(state.health == 10 and not combat.resolving, "敌方回合动画播放期间不会提前攻击")
	session.attack("enemy_91", "player")
	check(session.begin_round() and session.round_number == 3 and session.acting_side == Session.Side.ENEMY,
		"第三回合仍由真实规则抽到敌方")
	combat._show_turn_banner()
	check(banner.round_number == 3 and not banner.own_turn and banner.settled_texture() == ENEMY_COIN,
		"连续敌方回合显示数字3，且不会按奇偶把图片翻成我方")
	combat.session = null
	banner.stop()
	combat.owns_pause = false
	paused = false
	world.queue_free()
	await process_frame
	await process_frame
	await create_timer(0.5).timeout
	print("RESULT: turn banner failures=", failures)
	quit(1 if failures > 0 else 0)
