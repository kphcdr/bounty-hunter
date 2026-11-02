extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func check_presentation(flow: Node, state: Node) -> void:
	var page: Control = flow.page
	# 图形模式先等截图完成；无窗口模式当帧就开始播放，不能额外跳过帧。
	for frame in 3:
		if page.phase != &"waiting":
			break
		await process_frame
	check(page.phase == &"fall" and page.corpse.is_playing(), "归零后直接播放已有倒地动画")
	check(page.text_panel.modulate.a == 0.0 and page.restart_button.disabled, "倒地期间死亡文字和按钮尚未显示")
	check(paused and state.health == 0 and state.is_dead, "死亡演出期间保持暂停和零血量")
	flow.respawn_player()
	check(state.health == 0, "动画未完成时不能提前重生")
	var completed := false
	for attempt in 150:
		if page.phase == &"ready":
			completed = true
			break
		if page.phase in [&"fall", &"pool", &"focus"]:
			check(page.text_panel.modulate.a == 0.0, "死亡动画与聚焦结束前不显示页面文字")
		check(page.restart_button.disabled, "页面演出完成前按钮始终不可用")
		check(paused and state.health == 0, "等待页面时不能恢复探索或回血")
		await create_timer(0.01, true).timeout
	check(completed, "倒地动画结束后能够进入完整死亡页面")
	check(not page.corpse.is_playing() and page.corpse.frame == 7, "死亡页面保留最后一帧倒地姿态")
	check(page.title_label.text == "你死了" and is_equal_approx(page.text_panel.modulate.a, 1.0), "动画结束后显示现有死亡页面")
	check(not page.restart_button.disabled and paused, "死亡页面显示完成后开放按钮并等待玩家操作")
	if OS.has_environment("BOUNTY_DEATH_CHECK_SCREENSHOT") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BOUNTY_DEATH_CHECK_SCREENSHOT"))

func run_checks() -> void:
	var state := root.get_node("GameState")
	var flow := root.get_node("DeathFlow")
	state.set_process(false)
	flow.duration_scale = 0.25
	state.health = 1
	state.wilderness_monsters.clear()
	state.wilderness_monsters[81] = {"id": 81, "kind": &"slime", "health": 5, "position": Vector2(800, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	world.player.set_physics_process(false)
	world.spawned_monsters[81].set_physics_process(false)
	await physics_frame
	await process_frame
	check(combat.begin_encounter(world.spawned_monsters[81]), "真实史莱姆进入战斗")
	var fatal_session := Session.new()
	var own: Array[Dictionary] = [{"id": "player", "health": 1, "max_health": 10, "weapons": [&"dagger"]}]
	var opponents: Array[Dictionary] = [{"id": "enemy_81", "name": "史莱姆", "kind": &"slime", "health": 5, "max_health": 5, "weapons": [&"slime_bump"], "persistent_id": 81}]
	for seed_value in 100:
		fatal_session.rng.seed = seed_value
		fatal_session.setup(own, opponents)
		if fatal_session.acting_side == Session.Side.ENEMY:
			break
	combat.session = fatal_session
	combat.resolving = false
	combat._resolve_attack("enemy_81", "player")
	# 不等待下一帧，验证致命伤害同步交接，不经过攻击收尾或败战停留。
	check(state.health == 0 and state.is_dead and flow.active, "真实致命撞击当帧启动死亡流程")
	check(combat.session == null and not combat.page.visible and not combat.owns_pause, "归零当帧关闭战斗页面并交接暂停")
	check(paused and not world.player.visible, "归零后探索保持暂停，玩家原立绘隐藏")
	check(not combat.page.turn_label.text.contains("失去战斗能力"), "不显示失去战斗能力过渡文字")
	check(state.wilderness_monsters[81].health == 5, "死亡交接保留存活怪物血量")
	await check_presentation(flow, state)
	check(flow.page.cause_label.text.contains("史莱姆"), "死亡页面保留正确的致命怪物名称")
	flow.page.restart_button.pressed.emit()
	for frame in 12:
		await process_frame
	check(not flow.active and not paused and state.health == 10, "页面按钮仍能在演出完成后正常重生")
	var city := current_scene
	city.get_node("Music").stop()
	state.hunger = 0
	state.health = 1
	state.damage_clock = 3.9
	state._process(0.2)
	check(state.health == 0 and flow.active and state.death_cause == "忘记背包里有吃的", "探索中饥饿归零同样直接触发死亡")
	await check_presentation(flow, state)
	check(flow.page.cause_label.text == "死因：忘记背包里有吃的", "饥饿死亡页面显示用户指定死因")
	flow.overlay.queue_free()
	flow.page = null
	flow.active = false
	paused = false
	for audio in city.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	city.queue_free()
	# 等音频线程释放开门等探索音效，再退出独立验证进程。
	for frame in 12:
		await physics_frame
	await process_frame
	print("RESULT: direct death transition failures=", failures)
	quit(1 if failures > 0 else 0)
