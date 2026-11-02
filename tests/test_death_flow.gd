extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const Weapons := preload("res://scripts/combat_weapon_rules.gd")
var failures := 0
var state: Node
var flow: Node
var inventory_before: Array
var seen_phases: Array[StringName] = []

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func wait_for_page() -> BountyHunterDeathPage:
	for attempt in range(180):
		if is_instance_valid(flow.page):
			var phase: StringName = flow.page.phase
			if not seen_phases.has(phase):
				seen_phases.append(phase)
			if phase == &"ready":
				return flow.page as BountyHunterDeathPage
		await create_timer(0.02, true).timeout
	check(false, "死亡演出应在限定时间内进入页面")
	return null

func capture(name: String) -> void:
	if not OS.has_environment("BOUNTY_CAPTURE_DEATH") or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tmp/death-page-%s-preview.png" % name)

func verify_restart(page: BountyHunterDeathPage) -> void:
	var point := page.restart_button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
	check(flow.restarting, "实际鼠标点击重新玩过按钮会触发重生")
	page.restart_button.pressed.emit()
	for attempt in range(60):
		if not flow.active and not flow.restarting:
			break
		await create_timer(0.02, true).timeout
	check(not paused and not flow.active and not flow.restarting, "重复点击只重生一次，并释放死亡暂停")
	check(state.health == state.MAX_HEALTH and not state.is_dead, "重生恢复满血并清除死亡状态")
	check(current_scene != null and current_scene.scene_file_path == "res://scenes/main.tscn", "重生进入酒店所在城市")
	if current_scene != null:
		for audio in current_scene.find_children("*", "AudioStreamPlayer", true, false):
			audio.stop()
		var player := current_scene.get_node("Player") as CharacterBody2D
		check(player.global_position.distance_to(state.HOTEL_RESPAWN_POSITION) < 2.0, "玩家在酒店临街门外落地，而不是进入房间或传送门")
	check(state.items == inventory_before, "保留全部物品、占格、旋转、半个汉堡及自定义字段")
	check(state.currency == 267 and state.ammo == 7 and state.access_tags.has(&"room_03"), "保留金币、弹药和已购房权限")
	check(not state.portal_arrival_pending and not state.hotel_respawn_pending, "重生不误播传送动画，门口落点只消费一次")

func run_checks() -> void:
	state = root.get_node("GameState")
	flow = root.get_node("DeathFlow")
	state.set_process(false)
	flow.duration_scale = 0.15
	state.hunger = 1
	check(state.consume_giant_burger(&"giant_burger_1"), "测试先真实吃掉半个汉堡")
	state.items[0]["origin"] = Vector2i(2, 2)
	state.items[0]["rotation"] = 1
	state.items[0]["note"] = "keep-on-revive"
	state.currency = 267
	state.ammo = 7
	state.access_tags[&"room_03"] = true
	inventory_before = state.items.duplicate(true)
	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	current_scene.get_node("Music").stop()
	state.health = 1
	state.hunger = 0
	state.damage_clock = 3.99
	state._process(0.02)
	check(state.is_dead and state.health == 0 and paused, "饥饿扣到零血时立即冻结世界并触发死亡")
	check(flow.active and flow.page.restart_button.disabled and flow.page.text_panel.modulate.a == 0.0, "倒地阶段不能提前点击重生或看到结算文字")
	var first_page: BountyHunterDeathPage = flow.page
	state.request_death("重复事件")
	check(flow.page == first_page, "重复致死通知不叠加页面")
	var page := await wait_for_page()
	if page == null:
		quit(1)
		return
	check(page.cause_label.text == "死因：忘记背包里有吃的" and page.title_label.text == "你死了", "饥饿死因使用用户指定原文")
	check(seen_phases.has(&"fall") and seen_phases.has(&"pool") and seen_phases.has(&"focus"), "先倒地、再小血泊、最后放大居中")
	check(page.blood.get_parent() == page.corpse.get_parent(), "血泊和人物共用镜像及缩放平移容器")
	check(page.corpse_group.position.distance_to(page.size * 0.5) < 0.1, "人物和血泊聚焦到屏幕中央")
	await capture("starvation")
	await verify_restart(page)
	for monster_on_left in [true, false]:
		await verify_combat_death(monster_on_left)
	if current_scene != null:
		current_scene.queue_free()
		current_scene = null
	await process_frame
	await process_frame
	await create_timer(0.5, true).timeout
	print("RESULT: death-flow failures=", failures)
	quit(1 if failures > 0 else 0)

func verify_combat_death(monster_on_left: bool) -> void:
	state.health = 1
	state.hunger = state.MAX_HUNGER
	state.wilderness_monsters.clear()
	var kind := &"slime" if monster_on_left else &"yanren"
	var definition: Dictionary = state.monster_definition(kind)
	var monster_x := 760.0 if monster_on_left else 840.0
	state.wilderness_monsters[890] = {"id": 890, "kind": kind, "health": int(definition.max_health), "position": Vector2(monster_x, 598)}
	change_scene_to_file("res://scenes/wilderness.tscn")
	await process_frame
	await process_frame
	var world := current_scene as Node2D
	world.get_node("Music").stop()
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	world.player.set_physics_process(false)
	world.player.global_position = Vector2(800, 600)
	# 故意朝向相反的一侧，确保倒地由怪物位置决定。
	world.player.facing = 1.0 if monster_on_left else -1.0
	var monster: CharacterBody2D = world.spawned_monsters[890]
	monster.set_physics_process(false)
	monster.global_position = Vector2(monster_x, 600)
	check(combat.begin_encounter(monster), "实际怪物进入真实战斗入口")
	var session := Session.new()
	var own: Array[Dictionary] = [{"id": "player", "health": 1, "max_health": 10, "weapons": [&"dagger"]}]
	var enemies: Array[Dictionary] = [{"id": "enemy_890", "kind": kind, "name": definition.name,
		"health": int(definition.max_health), "max_health": int(definition.max_health), "weapons": [definition.attack_kind], "persistent_id": 890}]
	for seed_value in range(200):
		session.rng.seed = seed_value
		session.setup(own, enemies)
		if session.acting_side != Session.Side.ENEMY:
			continue
		var saved_state := session.rng.state
		var preview := Weapons.roll(definition.attack_kind, session.rng)
		session.rng.state = saved_state
		if int(preview.damage) > 0:
			break
	combat.session = session
	combat.resolving = false
	combat._resolve_attack("enemy_890", "player")
	check(state.health == 0 and flow.active, "致命攻击立即衔接倒地演出，不停留在战斗失败提示")
	var page := await wait_for_page()
	if page == null:
		return
	check(not combat.page.visible and combat.session == null and paused, "死亡页接管已结束的战斗暂停")
	check(page.cause_label.text == "死因：挑逗%s" % definition.name, "死因使用造成致命伤害的具体怪物名")
	var expected_direction := 1.0 if monster_on_left else -1.0
	check(state.death_fall_direction == expected_direction and page.facing_root.scale.x == -expected_direction, "怪物在左向右倒，怪物在右向左倒")
	check(page.blood.modulate.a > 0.99 and page.red_filter.color.a > 0.25, "血泊与红色屏幕滤镜在结算页显示")
	check(page.overhead_corpse.modulate.a > 0.99 and page.corpse.modulate.a < 0.01, "最终使用从上往下看的仰躺立绘")
	await capture("monster-left" if monster_on_left else "monster-right")
	await verify_restart(page)
