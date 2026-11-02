extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func encounter(state: Node, lethal := false) -> Node2D:
	state.wilderness_monsters.clear()
	state.wilderness_monsters[91] = {"id": 91, "kind": &"slime", "health": 5, "position": Vector2(800, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.player.set_physics_process(false)
	world.spawned_monsters[91].set_physics_process(false)
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	combat.resolving = true
	check(combat.begin_encounter(world.spawned_monsters[91]), "购买的真实武器进入史莱姆战斗")
	# 新回合先播放落币提示，提示结束后才检查攻击按钮和弹药文案。
	if combat.page.turn_banner.playing:
		await combat.page.turn_banner.finished
	var own: Array[Dictionary] = combat.session.allies.duplicate(true)
	var enemies: Array[Dictionary] = combat.session.enemies.duplicate(true)
	var chosen := 0
	for seed_value in 200:
		var probe := Session.new()
		probe.rng.seed = seed_value
		probe.setup(own, enemies, state.remaining_ammo_shots())
		if probe.acting_side != Session.Side.PLAYER:
			continue
		if lethal:
			var report := probe.attack("player", "enemy_91")
			if report.is_empty() or int(report.damage) < 5:
				continue
		chosen = seed_value
		break
	var session := Session.new()
	session.rng.seed = chosen
	session.setup(own, enemies, state.remaining_ammo_shots())
	combat.session = session
	combat.resolving = false
	combat.page.set_participants(combat._display_team(session.allies), combat._display_team(session.enemies))
	combat._arrange_page()
	combat._refresh_turn()
	return world

func close_world(world: Node2D) -> void:
	var combat := world.get_node("WildernessCombat")
	combat.session = null
	combat.owns_pause = false
	paused = false
	for audio in world.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	# 让已排队的下一回合计时器在场景释放前结束，避免留下悬挂协程。
	await create_timer(0.45, true).timeout
	world.queue_free()
	await process_frame
	await process_frame

func fire_and_win(world: Node2D) -> void:
	var combat := world.get_node("WildernessCombat")
	check(not combat.page.attack_button.disabled, "弹药足够时真实攻击按钮可用")
	combat.page.attack_button.pressed.emit()
	check(combat.resolving, "点击按钮开始连射")
	for attempt in 150:
		if combat.session == null:
			break
		await create_timer(0.02, true).timeout
	check(combat.session == null and not combat.page.visible and not paused, "打死史莱姆后正常退出战斗并解除暂停")

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	for kind: StringName in [&"machine_gun", &"gatling"]:
		state.items.clear()
		state.currency = 100
		state.health = 10
		check(state.buy_item(kind), "从商店真实购买连射武器")
		var weapon_id: StringName = state.items[0].id
		var cost := 6 if kind == &"machine_gun" else 12
		var required_text := "%s需%d发" % [state.SHOP_PRODUCTS[kind].name, cost]
		state.ammo = 3
		state.ammo_shots_used = 0
		# 复现：机关枪打死一只史莱姆后只剩三发；加特林初始九发不够。
		if kind == &"machine_gun":
			var first_world := await encounter(state, true)
			await fire_and_win(first_world)
			check(state.remaining_ammo_shots() == 3 and state.items[0].id == weapon_id, "第一次击杀后保留机关枪，仅消耗六发子弹")
			await close_world(first_world)
		var world := await encounter(state)
		var combat := world.get_node("WildernessCombat")
		check(combat.page.attack_button.disabled and combat.page.attack_button.text == "弹药不足", "不足整轮弹药时明确禁用攻击按钮")
		check(combat.page.turn_label.text.contains("弹药不足"), "回合状态说明无法开枪的原因")
		check(combat.ammo_status_label.visible and combat.ammo_status_label.text.contains(required_text), "状态区显示该武器需要六发或十二发")
		check(combat.ammo_status_label.text.contains("剩余：%d发" % state.remaining_ammo_shots()), "状态区显示真实剩余子弹")
		var before: int = state.remaining_ammo_shots()
		combat.page.attack_button.pressed.emit()
		check(state.remaining_ammo_shots() == before and state.wilderness_monsters[91].health == 5, "不足弹药不扣弹、不造成免费伤害")
		await close_world(world)
		check(state.buy_item(&"ammo"), "可在战斗外购买一盒补充三发")
		world = await encounter(state, true)
		combat = world.get_node("WildernessCombat")
		check(not combat.ammo_status_label.text.contains("弹药不足"), "凑够弹药后不再显示不足状态")
		await fire_and_win(world)
		check(state.items.size() == 1 and state.items[0].id == weapon_id, "补弹后原来的同一把武器可以继续击杀，不需要重新购买武器")
		check(state.remaining_ammo_shots() == 0, "补足整轮后按六发或十二发真实消耗")
		await close_world(world)
	for frame in 12:
		await physics_frame
	print("RESULT: burst ammunition feedback failures=", failures)
	quit(1 if failures > 0 else 0)
