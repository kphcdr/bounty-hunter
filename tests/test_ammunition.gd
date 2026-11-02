extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const Weapons := preload("res://scripts/combat_weapon_rules.gd")
var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func player_session(weapons: Array, rounds: int, enemy_health := 15) -> RefCounted:
	var own: Array[Dictionary] = [{"id": "player", "health": 10, "max_health": 10, "weapons": weapons}]
	var opponents: Array[Dictionary] = [{"id": "enemy_91", "health": enemy_health, "max_health": 15, "weapons": [&"claw"], "persistent_id": 91}]
	var session := Session.new()
	for seed_value in 100:
		session.rng.seed = seed_value
		session.setup(own, opponents, rounds)
		if session.acting_side == Session.Side.PLAYER:
			break
	return session

func load_battle(state: Node) -> Node2D:
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.player.set_physics_process(false)
	world.spawned_monsters[91].set_physics_process(false)
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	# 下面使用确定的行动方，避免入战时另行排队的敌方回调干扰验证。
	combat.resolving = true
	check(combat.begin_encounter(world.spawned_monsters[91]), "真实怪物可以进入弹药验证战斗")
	combat.session = player_session([&"gun", &"gun"], state.remaining_ammo_shots(), state.wilderness_monsters[91].health)
	combat.resolving = false
	return world

func close_battle(world: Node2D) -> void:
	var combat := world.get_node("WildernessCombat")
	combat.session = null
	combat.owns_pause = false
	paused = false
	for audio in world.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	world.queue_free()
	await process_frame
	await process_frame

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	state.ammo = 1
	state.ammo_shots_used = 0
	check(state.consume_ammo_shots(1) and state.ammo == 1 and state.remaining_ammo_shots() == 2, "第一枪保留盒子，剩两发")
	check(state.consume_ammo_shots(1) and state.ammo == 1 and state.remaining_ammo_shots() == 1, "第二枪仍保留盒子，剩一发")
	check(state.consume_ammo_shots(1) and state.ammo == 0 and state.ammo_shots_used == 0, "第三枪恰好消耗一盒")
	check(not state.consume_ammo_shots(1) and state.ammo == 0, "没有子弹时不能继续消耗或出现负数")
	check(not state.consume_ammo_shots(-1), "负数请求不能增加弹药")
	state.ammo = 1
	state.ammo_shots_used = 2
	state.currency = 1
	var items_before: Array = state.items.duplicate(true)
	check(state.buy_item(&"ammo") and state.ammo == 2 and state.ammo_shots_used == 2 and state.remaining_ammo_shots() == 4, "买一盒加三发且不刷新已打出的子弹")
	check(state.currency == 0 and state.items == items_before, "一盒只扣1币且不进入背包")
	check(not state.buy_item(&"ammo") and state.ammo == 2, "余额不足不发放子弹")
	check(Weapons.ammo_cost(&"gun") == 1 and Weapons.ammo_cost(&"claw") == 0 and Weapons.ammo_cost(&"dagger") == 0, "仅枪械扣除实际射出的子弹")
	var session := player_session([&"gun", &"gun"], 1)
	check(session.attack("player", "invalid").is_empty() and session.ammo_remaining == 1, "无效目标不消耗子弹或武器次数")
	check(session.attack("player", "enemy_91").damage == 2 and session.ammo_remaining == 0, "最后一发仍能造成真实枪击伤害")
	check(session.round_complete() and session.attack("player", "enemy_91").is_empty(), "共用弹药耗尽时自动跳过其余手枪，不会免费开枪")
	var melee := player_session([&"gun", &"dagger"], 0)
	check(melee.selected_weapons.get("player") == &"dagger", "没子弹仍能抽到背包中的匕首，避免卡在手枪上")
	check(not melee.attack("player", "enemy_91").is_empty() and melee.ammo_remaining == 0, "匕首正常使用且不扣子弹")
	for kind: StringName in [&"machine_gun", &"gatling", &"earthquake_staff"]:
		state.ammo = 4
		state.ammo_shots_used = 0
		var weapon_session := player_session([kind], state.remaining_ammo_shots())
		var report: Dictionary = weapon_session.attack("player", "enemy_91")
		var expected := 6 if kind == &"machine_gun" else (12 if kind == &"gatling" else 0)
		check(not report.is_empty() and report.ammo_cost == expected, "新武器按实际发射数结算，不按命中数扣弹: %s" % kind)
		check(state.consume_ammo_shots(report.ammo_cost) and state.remaining_ammo_shots() == 12 - expected, "新武器结算后真实盒数与余弹正确: %s" % kind)
		if expected > 0:
			var short_session := player_session([kind, &"dagger"], expected - 1)
			check(short_session.selected_weapons.get("player") == &"dagger", "弹药不足以完成连射时跳过该枪械，保留匕首: %s" % kind)
	state.ammo = 1
	state.ammo_shots_used = 0
	state.currency = 100
	state.items.clear()
	state.buy_item(&"gun")
	state.buy_item(&"gun")
	state.wilderness_monsters.clear()
	state.wilderness_monsters[91] = {"id": 91, "kind": &"yanren", "health": 15, "position": Vector2(800, 598)}
	var world := load_battle(state)
	var combat := world.get_node("WildernessCombat")
	combat._resolve_attack("player", "invalid")
	check(state.remaining_ammo_shots() == 3 and state.wilderness_monsters[91].health == 15, "实际战斗无效点击不扣弹也不伤害敌人")
	for shot in 2:
		combat._resolve_attack("player", "enemy_91")
		combat._resolve_attack("player", "enemy_91")
		check(state.remaining_ammo_shots() == 2 - shot, "每次实际枪击只扣一发，连续点击不会重复扣除")
		await create_timer(0.65, true).timeout
	check(state.ammo == 1 and state.ammo_shots_used == 2 and state.wilderness_monsters[91].health == 11, "两把手枪共享一盒，实际造成两次伤害")
	await close_battle(world)
	world = load_battle(state)
	combat = world.get_node("WildernessCombat")
	check(state.remaining_ammo_shots() == 1, "切换场景与再次开战保留未打完的一发")
	combat._resolve_attack("player", "enemy_91")
	check(state.ammo == 0 and state.ammo_shots_used == 0 and state.wilderness_monsters[91].health == 9, "跨战斗第三枪才扣掉整盒，且真实造成两点伤害")
	check(combat.session.round_complete(), "最后一发后其余无弹手枪自动跳过")
	await create_timer(0.65, true).timeout
	await close_battle(world)
	for frame in 12:
		await physics_frame
	print("RESULT: ammunition failures=", failures)
	quit(1 if failures > 0 else 0)
