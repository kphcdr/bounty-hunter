extends SceneTree

const Weapons := preload("res://scripts/combat_weapon_rules.gd")
const Session := preload("res://scripts/combat_session.gd")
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
	# 在这个独立测试进程提供两种武器和重复匕首，不改变正式初始背包。
	state.items.append({"id": &"test_gun", "kind": &"gun"})
	state.items.append({"id": &"test_dagger", "kind": &"dagger"})
	state.wilderness_monsters[41] = {"id": 41, "kind": &"yanren", "position": Vector2(600, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	# 自动验证不需要播放探索 BGM；避免退出时音频线程尚在释放流资源。
	world.get_node("Music").stop()
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	await process_frame
	await process_frame
	var monster: Node2D = world.spawned_monsters[41]
	check(combat.begin_encounter(monster), "Existing monster must enter combat")
	var page := combat.page as Control
	check(paused and page.visible, "Battle must cover and pause exploration")
	check(page.size == root.get_visible_rect().size, "Battle page must fill the viewport")
	check(combat.page.enemy_panel.position.x < combat.page.ally_panel.position.x, "Enemy roster left, ally roster right")
	check(combat.page.ally_panel.pinned_row.health_ratio() == 0.8, "Player row must show 8/10, not full health")
	check(int(combat.page.enemies[0].max_health) == 15, "Yanren must have 15 maximum health")
	check(combat.page.enemies[0].weapon == null, "Claws must not draw an equipped weapon icon")
	check(combat.session.allies[0].weapons.size() == 3, "Two daggers and one gun must give three attacks")
	# 独立验证页面更新不能篡改真实生命值或把展开列表收起。
	combat.page.set_member_health("enemy_41", 13)
	check(is_equal_approx(combat.page.enemy_panel.rows[0].health_ratio(), 13.0 / 15.0), "Enemy row must follow actual health ratio")
	check(int(state.health) == 8, "Rendering updates must not heal or damage the player")
	combat.page.set_member_health("enemy_41", 15)
	if OS.has_environment("BOUNTY_COMBAT_SCREENSHOT"):
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BOUNTY_COMBAT_SCREENSHOT"))
	# 构造确定的致命枪击，通过真正的攻击入口验证动画、同步和重复点击锁。
	var final_session := Session.new()
	for seed_value in 100:
		final_session.rng.seed = seed_value
		var own: Array[Dictionary] = [{"id": "player", "health": 8, "max_health": 10, "weapons": [&"gun", &"gun"]}]
		var opponents: Array[Dictionary] = [{"id": "enemy_41", "health": 2, "max_health": 15, "weapons": [&"claw"], "persistent_id": 41}]
		final_session.setup(own, opponents)
		if final_session.acting_side == Session.Side.PLAYER:
			break
	combat.session = final_session
	combat.resolving = false
	combat.page.set_member_health("enemy_41", 2)
	combat._refresh_turn()
	combat._on_attack_requested("player", "enemy_41")
	combat._on_attack_requested("player", "enemy_41")
	check(combat.resolving and final_session.remaining_weapons["player"].size() == 1, "Rapid double click must consume only one physical gun")
	check(int(final_session.enemies[0].health) == 0, "Real attack must perform lethal damage once")
	await create_timer(0.4, true).timeout
	check(page.visible and page.enemy_panel.members.is_empty(), "Dead enemy bar must disappear before the battle page closes")
	check(not page.fighters["enemy_41"].visible, "Dead enemy figure must disappear with its bar")
	await create_timer(1.5, true).timeout
	check(not paused and not page.visible and combat.session == null, "Victory must hide battle and restore exploration")
	check(not state.wilderness_monsters.has(41) and not world.spawned_monsters.has(41), "Killed monster must disappear from persistent and live records")
	check(int(state.health) == 8, "Victory must not restore health")
	check(int(state.currency) == 100 and int(state.ammo) == 3 and state.ammo_shots_used == 1 and state.remaining_ammo_shots() == 8, "One real gunshot uses one round and retains the partly used box, without inventing rewards")
	world.queue_free()
	await process_frame
	await process_frame
	if failures == 0:
		print("PASS: actual battle page, 8/10 HP, 15 HP enemy, equipment, victory and world cleanup")
	quit(1 if failures > 0 else 0)
