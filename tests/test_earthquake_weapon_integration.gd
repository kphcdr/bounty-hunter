extends SceneTree

const Session := preload("res://scripts/combat_session.gd")
const Art := preload("res://scripts/combat_weapon_art.gd")
const SOFT_ORB := preload("res://assets/items/monster_parts/slime-crystal-orb-v2-soft.png")
var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func run_checks() -> void:
	# 图形验收只通过下方显式调用发起攻击，避免桌面按键/鼠标干扰录制。
	root.gui_disable_input = true
	var state := root.get_node("GameState")
	state.set_process(false)
	state.wilderness_monsters.clear()
	state.next_monster_id = 1
	for index in range(12):
		state.spawn_wilderness_monster(&"slime" if index == 0 else &"yanren")
		state.wilderness_monsters[index + 1].position = Vector2(600 + index * 15,598)
	state.wilderness_monsters[1].health = 2
	state.health = 8
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.player.set_physics_process(false)
	var combat := world.get_node("WildernessCombat")
	combat.set_physics_process(false)
	await process_frame
	var session := Session.new()
	var own: Array[Dictionary] = [{"id":"player","health":8,"max_health":10,"weapons":[&"earthquake_staff",&"earthquake_staff"]}]
	var opponents: Array[Dictionary] = []
	for index in range(12):
		var id := "enemy_%d" % (index+1)
		combat.battle_nodes[id] = world.spawned_monsters[index+1]
		var monster_kind: StringName = &"slime" if index == 0 else &"yanren"
		opponents.append({"id":id,"kind":monster_kind,"name":"史莱姆" if index == 0 else "赝人",
			"health":2 if index == 0 else 15,"max_health":5 if index == 0 else 15,
			"weapons":[&"slime_bump" if index == 0 else &"claw"],"persistent_id":index+1})
	for value in range(100):
		session.rng.seed = value
		session.setup(own,opponents,state.remaining_ammo_shots())
		if session.acting_side == Session.Side.PLAYER:
			break
	combat.session = session
	combat.owns_pause = true
	paused = true
	combat.page.set_participants(combat._display_team(session.allies),combat._display_team(session.enemies))
	combat._arrange_page()
	combat.page.show()
	combat._refresh_turn()
	for kind in [&"machine_gun",&"gatling",&"earthquake_staff"]:
		check(combat._weapon_texture(kind) == Art.texture_for(kind) and Art.texture_for(kind) != null,"三种新武器均有正式素材")
	var actor: Node2D = combat.page.fighters["player"]
	var equipped := actor.get_node("Weapon") as Sprite2D
	check(is_equal_approx(equipped.scale.y * 1500.0,float(actor.get_meta("formation").height)*0.9),"法杖按角色身高九成显示")
	var ammo_before: int = state.remaining_ammo_shots()
	combat._on_attack_requested("player","enemy_1")
	combat._on_attack_requested("player","enemy_1")
	check(session.remaining_weapons["player"].size() == 1,"连点只消耗一把法杖的一次行动")
	check(session.find_member("enemy_1").health == 0 and session.find_member("enemy_12").health == 12,"群攻覆盖十二只，伤害每只三点")
	check(state.remaining_ammo_shots() == ammo_before,"法杖不消耗弹药")
	var ui_position: Vector2 = combat.page.attack_button.global_position
	await create_timer(0.4,true).timeout
	var cast: Node2D = combat.page.animation_root.get_node_or_null("EarthquakeCast")
	check(cast != null and cast.scale.x < 0.0,"双手砸击朝向左侧敌人")
	check(not actor.get_node("Body").visible and not equipped.visible,"施法时隐藏原单手静态图")
	check(int(combat.page.enemies[0].health) == 2,"波峰到达前不提前更新敌方血条")
	check(combat.page.battle_visual_root.position == Vector2.ZERO,"举杖时不提前震屏")
	await create_timer(0.65,true).timeout
	var waves: Array[Node] = combat.page.animation_root.get_children().filter(func(node: Node) -> bool: return node.name.begins_with("EarthquakeWave"))
	check(waves.size() >= 3,"各排及超出十只的目标都有地震波")
	var observed_motion := 0.0
	for frame in range(5):
		await process_frame
		observed_motion = maxf(observed_motion,combat.page.battle_visual_root.position.length())
	check(observed_motion > 0.1 and observed_motion < 12.0,"暂停探索时仍在岩峰阶段震屏，幅度保持克制")
	check(combat.page.attack_button.global_position == ui_position,"震屏不移动操作按钮")
	var farthest_x := 1280.0
	for member in opponents:
		farthest_x = minf(farthest_x,combat.page.fighters[member.id].position.x)
	var covers_end := false
	for wave in waves:
		var last: Node2D = wave._segments[-1].sprite
		covers_end = covers_end or last.position.x < farthest_x
	check(covers_end,"波浪终点超过最后方怪物")
	if OS.has_environment("BOUNTY_QUAKE_CAPTURE"):
		await create_timer(0.4,true).timeout
		await RenderingServer.frame_post_draw
		var capture_path := OS.get_environment("BOUNTY_QUAKE_CAPTURE")
		root.get_texture().get_image().save_png("res://output/earthquake/in-game-earthquake-v1.png" if capture_path == "1" else capture_path)
	await create_timer(2.6,true).timeout
	# 录制时计时器与渲染帧节奏可能不同；以动作完成状态作为恢复断言的边界。
	for frame in range(480):
		if not combat.resolving:
			break
		await process_frame
	check(not combat.resolving and not combat.page.attack_in_progress,"动画结束解除攻击锁")
	check(combat.page.battle_visual_root.position == Vector2.ZERO,"震屏结束精确归位")
	check(actor.get_node("Body").visible and equipped.visible,"动画结束恢复玩家和装备")
	check(not combat.page.fighters["enemy_1"].visible and combat.page.enemy_panel.members.size() == 11,"波峰到达后清理致死目标血条")
	check(combat.battle_drop_nodes.has("enemy_1") and combat.battle_drop_nodes["enemy_1"].texture == SOFT_ORB
		and world.spawned_drops.has(1) and world.spawned_drops[1].texture == SOFT_ORB,
		"地震波击败史莱姆时也在战斗场和野区留下软晶球")
	check(combat.page.animation_root.get_node_or_null("EarthquakeCast") == null,"动作节点清理")
	check(combat.page.animation_root.get_children().all(func(node: Node) -> bool: return not node.name.begins_with("EarthquakeWave")),"特效节点全部清理")
	check(state.health == 8 and session.find_member("enemy_12").health == 12,"动画未重复扣血：玩家=%d，末敌=%d" % [state.health,session.find_member("enemy_12").health])
	# 同一组件镜像后仍支持向右砸击和准确触地。
	var right_cast: Node2D = load("res://scripts/earthquake_staff_cast.gd").new()
	right_cast.position = Vector2(200,616)
	combat.page.animation_root.add_child(right_cast)
	var tip: Vector2 = await right_cast.struck
	check(tip.x > right_cast.global_position.x and absf(tip.y-616.0)<3.0,"向右砸击的杖头准确触地")
	right_cast.recover()
	await right_cast.finished
	right_cast.queue_free()
	combat.page.start_earthquake_shake(1.0)
	await process_frame
	combat.page.hide()
	check(combat.page.battle_visual_root.position == Vector2.ZERO,"关闭战斗页面立即清除震动偏移")
	combat.session = null
	combat.owns_pause = false
	paused = false
	world.queue_free()
	await process_frame
	await process_frame
	if failures == 0:
		print("PASS: paused real battle, both cast directions, twelve targets, wave timing, lethal cleanup, ammo, quota and restoration")
	quit(1 if failures > 0 else 0)
