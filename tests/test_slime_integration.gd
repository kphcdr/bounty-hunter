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
	# 独立测试只保留下面指定的两只怪物。
	state.wilderness_monsters.clear()
	state.next_monster_id = 1
	state.spawn_wilderness_monster(&"slime")
	state.spawn_wilderness_monster(&"yanren")
	check(state.wilderness_monsters[1].kind == &"slime" and state.wilderness_monsters[1].health == 5, "史莱姆初始血量是5")
	check(state.wilderness_monsters[2].health == 15, "赝人仍保留15点血")
	state.wilderness_monsters[1].position = Vector2(800, 598)
	state.wilderness_monsters[2].position = Vector2(920, 598)
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	var slime: CharacterBody2D = world.spawned_monsters[1]
	var yanren: CharacterBody2D = world.spawned_monsters[2]
	world.player.set_physics_process(false)
	slime.set_physics_process(false)
	yanren.set_physics_process(false)
	await physics_frame
	await process_frame
	check(slime.max_health == 5 and slime.attack_kind == &"slime_bump", "实体史莱姆属性正确")
	check(slime.detection_radius == 300.0 and slime.detection_radius == yanren.detection_radius, "两种怪物发现距离都是300")
	check(slime.is_in_group("slime") and not slime.is_in_group("yanren"), "史莱姆独立种类且不冒充赝人")
	check(get_nodes_in_group("wilderness_monsters").size() == 2, "通用怪物入口包含两种怪物")
	slime.global_position = Vector2(2200, 598)
	world.player.global_position = Vector2(2500, 598)
	slime._physics_process(1.0 / 60.0)
	check(slime.state == slime.State.APPROACH and slime.velocity.x > 0.0, "史莱姆300像素内主动靠近")
	check(slime.sprite.animation == &"move" and slime.sprite.is_playing(), "靠近时播放现有蠕动动画")
	slime.global_position = Vector2(2200, 598)
	world.player.global_position = Vector2(2501, 598)
	slime._physics_process(1.0 / 60.0)
	check(slime.state == slime.State.WANDER, "史莱姆301像素外不追逐")
	slime.update_visual(-90.0)
	check(slime.sprite.flip_h, "向左移动时整套镜像")
	slime.update_visual(0.0)
	check(slime.sprite.animation == &"idle" and not slime.sprite.is_playing(), "停下恢复史莱姆待机")
	slime.global_position = Vector2(800, 598)
	world.player.global_position = Vector2(752, 598)
	check(combat.begin_encounter(slime), "接触史莱姆进入真实战斗页面")
	check(paused and combat.page.visible, "史莱姆战斗暂停探索并显示页面")
	check(combat.session.enemies.size() == 2, "同场可以有赝人和史莱姆")
	var member: Dictionary = combat.session.find_member("enemy_1")
	check(member.max_health == 5 and member.health == 5 and member.weapons == [&"slime_bump"], "战斗读取5点上限及独立1伤害攻击")
	check(combat.session.find_member("enemy_2").max_health == 15, "混合队伍中赝人上限仍是15")
	var body := combat.page.fighters["enemy_1"].get_node("Body") as Sprite2D
	check(body.texture == slime.sprite.sprite_frames.get_frame_texture(&"idle", 0) and body.material == null, "战斗人物显示红色史莱姆而非赝人立绘")
	check(combat.page.enemies[0].weapon == null, "史莱姆撞击不占装备图标槽")
	if OS.has_environment("BOUNTY_SLIME_SCREENSHOT"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BOUNTY_SLIME_SCREENSHOT"))
	var own: Array[Dictionary] = [{"id": "player", "health": 10, "max_health": 10, "weapons": [&"gun"]}]
	var enemies: Array[Dictionary] = [{"id": "slime", "health": 5, "max_health": 5, "weapons": [&"slime_bump"]}]
	var session := Session.new()
	for seed_value in 100:
		session.rng.seed = seed_value
		session.setup(own, enemies)
		if session.acting_side == Session.Side.ENEMY:
			break
	var report := session.attack("slime", "player")
	check(not report.is_empty() and report.damage == 1 and session.find_member("player").health == 9, "真实规则结算一次撞击只扣1点血")
	check(Weapons.inventory_weapons([{"kind": &"slime_bump"}]).is_empty(), "史莱姆天然攻击不变成玩家背包武器")
	# 清理可能正在等待的敌方行动回调，避免测试退出时还有战斗动画。
	combat.session = null
	combat.owns_pause = false
	combat.page.hide()
	paused = false
	await create_timer(0.5).timeout
	world.queue_free()
	await process_frame
	await process_frame
	print("RESULT: slime failures=", failures)
	quit(1 if failures > 0 else 0)
