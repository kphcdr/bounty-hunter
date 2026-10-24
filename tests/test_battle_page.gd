extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func _run() -> void:
	var page := load("res://scenes/battle_page.tscn").instantiate() as BountyHunterBattlePage
	root.add_child(page)
	await process_frame
	check(page.allies.size() == 10 and page.enemies.size() == 10, "默认双方各 10 人")
	check(page.allies[0]["name"] == "清蒸黄鳝", "本人置顶，输入数组中最后一名也会先于小红显示")
	check(page.enemies[0]["name"].begins_with("赝人"), "预览中的怪物名称为赝人")
	check(page.enemies.all(func(member: Dictionary) -> bool: return member.get("weapon", null) == null), "赝人的爪子不占武器图标槽")
	check(page.allies.any(func(member: Dictionary) -> bool: return member.get("weapon", null) == BountyHunterBattlePage.GUN), "枪展示现有枪素材")
	check(page.ally_panel.pinned_row != null, "本人独立固定在滚动队列之外")
	check(page.ally_panel.rows.filter(func(row: BattleStatusRow) -> bool: return row.visible).size() == 2, "收起时本人加两位队友共三人")
	check(page.enemy_panel.rows.filter(func(row: BattleStatusRow) -> bool: return row.visible).size() == 3, "敌方收起时只显示三人")
	for maximum in [10, 18, 37, 100, 997]:
		var full := BattleStatusRow.ratio_for(maximum, maximum)
		var one_lost := BattleStatusRow.ratio_for(maximum - 1, maximum)
		var two_lost := BattleStatusRow.ratio_for(maximum - 2, maximum)
		check(is_equal_approx(full - one_lost, 1.0 / maximum), "每掉一点精确减少全条 1/%d" % maximum)
		check(is_equal_approx(full - two_lost, 2.0 / maximum), "每掉两点精确减少全条 2/%d" % maximum)
		check(is_zero_approx(BattleStatusRow.ratio_for(0, maximum)), "零血为空")
	check(BattleStatusRow.ratio_for(-1, 10) == 0.0 and BattleStatusRow.ratio_for(12, 10) == 1.0, "异常输入不会越界")
	check(BattleStatusRow.ratio_for(10, 0) == 0.0, "无有效血量上限不会除零")
	page.set_member_health("player", 9)
	check(is_equal_approx(page.ally_panel.pinned_row.health_ratio(), 0.9), "玩家扣一点后显示九成")
	page.set_member_health("player", 8)
	check(is_equal_approx(page.ally_panel.pinned_row.health_ratio(), 0.8), "玩家扣两点后显示八成")
	page.set_member_health("player", 10)
	page.set_member_health("player", 5)
	check(page.ally_panel.pinned_row.health_text() == "5/10", "显示当前血量/最大血量，格式为 5/10")
	page.set_member_health("player", 10)
	page.set_member_health("enemy_00", 36)
	check(is_equal_approx(page.enemy_panel.rows[0].health_ratio(), 36.0 / 37.0), "实际敌人 37 点上限、36 点剩余精确映射")
	page.set_member_health("enemy_00", 37)
	page.ally_panel.set_expanded(true)
	page.enemy_panel.set_expanded(true)
	check(page.ally_panel.rows.all(func(row: BattleStatusRow) -> bool: return row.visible), "展开后所有剩余成员都在列表中")
	check(page.enemy_panel.rows.size() == 10, "展开无分页、无成员丢失")
	var pinned_position := page.ally_panel.pinned_row.position
	page.ally_panel.scroll_to(200.125)
	check(is_equal_approx(page.ally_panel.content.position.y, -200.125), "浮点滚动位置立即提交、无补间延迟")
	check(page.ally_panel.pinned_row.position == pinned_position, "滚动不移动本人")
	page.ally_panel.scroll_to(0)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = page.ally_panel.global_position + page.ally_panel.viewport_control.position + Vector2(30, 100)
	page.ally_panel._input(press)
	var motion := InputEventMouseMotion.new()
	motion.position = press.position - Vector2(0, 30.5)
	page.ally_panel._input(motion)
	check(is_equal_approx(page.ally_panel.scroll_offset, 30.5), "鼠标拖动 30.5 像素立即滚动 30.5 像素")
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.position = Vector2(-100, 900)
	page.ally_panel._input(release)
	check(not page.ally_panel.dragging, "指针移出列表后松开仍然结束拖动")
	page.ally_panel.scroll_to(0)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.factor = 0.1
	wheel.position = press.position
	page.ally_panel._input(wheel)
	check(is_equal_approx(page.ally_panel.scroll_offset, 3.2), "高精度滚轮小数不被截断")
	page.ally_panel.scroll_to(0)
	var pan := InputEventPanGesture.new()
	pan.position = press.position
	pan.delta = Vector2(0, 0.25)
	page.ally_panel._input(pan)
	check(is_equal_approx(page.ally_panel.scroll_offset, 4.0), "双指 PanGesture 直接响应")
	page.ally_panel.scroll_to(0)
	for index in range(2):
		var touch := InputEventScreenTouch.new()
		touch.index = index
		touch.pressed = true
		touch.position = press.position + Vector2(index * 20, 0)
		page.ally_panel._input(touch)
	for index in range(2):
		var drag := InputEventScreenDrag.new()
		drag.index = index
		drag.position = press.position + Vector2(index * 20, -20)
		page.ally_panel._input(drag)
	check(is_equal_approx(page.ally_panel.scroll_offset, 20.0), "触屏两指共同移动 20 像素、内容跟随 20 像素")
	page.ally_panel.set_expanded(false)
	check(page.ally_panel.scroll_offset == 0.0, "收起清除滚动偏移")
	for count in range(11):
		for side in [false, true]:
			var formation := BountyHunterBattlePage.formation_for(count, side)
			check(formation.size() == count, "%d 人全部获得站位" % count)
			var counts := [0, 0, 0]
			for placement in formation:
				counts[int(placement["row"])] += 1
				var feet: Vector2 = placement["feet"]
				check(BountyHunterBattlePage.STAGE_RECT.has_point(feet), "脚部落在战斗场地内")
				check(feet.y - float(placement["height"]) > BountyHunterBattlePage.STAGE_RECT.position.y, "人物顶部不遮挡状态队列")
			check(counts[0] <= 4 and counts[1] <= 3 and counts[2] <= 4, "每列遵守 4/3/4 容量")
	var maximum_formation := BountyHunterBattlePage.formation_for(10, false)
	check(maximum_formation.filter(func(p: Dictionary) -> bool: return p["row"] == 0).size() == 4, "十人前排四人")
	check(maximum_formation.filter(func(p: Dictionary) -> bool: return p["row"] == 1).size() == 3, "十人中排三人")
	check(maximum_formation.filter(func(p: Dictionary) -> bool: return p["row"] == 2).size() == 3, "十人后排三人")
	check(page.fighters.size() == 20, "实际复制双方 20 个 Sprite 节点，人物没有烘焙在背景中")
	for actor_value in page.fighters.values():
		var actor := actor_value as Node2D
		var body := actor.get_node("Body") as Sprite2D
		var bounds: Rect2 = actor.get_meta("visible_bounds")
		check(absf(body.position.y + bounds.end.y * body.scale.y) < 0.001, "可见脚底贴合站位，允许 Vector2 浮点精度误差但不超过千分之一像素")
	var original_position: Vector2 = page.fighters["player"].position
	page.play_attack("player", "enemy_00", 2)
	await create_timer(0.30).timeout
	check(page.enemies[0]["health"] == 35, "攻击命中同步扣除两点血量")
	check(page.fighters["enemy_00"].modulate != Color.WHITE, "受击反馈在命中时可见")
	await create_timer(0.55).timeout
	check(page.fighters["player"].position.is_equal_approx(original_position), "攻击动画结束后回到原站位")
	check(not page.attack_in_progress, "攻击动画结束恢复按钮")
	page.enemy_panel.set_expanded(true)
	page.enemy_panel.scroll_to(120.0)
	page.set_member_health("enemy_00", 0)
	check(page.enemy_panel.members.size() == 9, "阵亡赝人的血条从敌方队列移除")
	check(page.enemy_panel.members[0]["id"] == "enemy_01", "阵亡成员移除后其余血条向前排列")
	check(not page.fighters["enemy_00"].visible, "阵亡赝人的场上形象消失")
	check(page.enemy_panel.expanded and is_equal_approx(page.enemy_panel.scroll_offset, 120.0), "阵亡后展开和滚动位置保留")
	page.free()
	if failures.is_empty():
		print("PASS: 血量 1/max 比例、置顶、前三人/展开、滚轮/鼠标/双指跟随、0–10 人阵型、攻击受击同步。")
	quit(0 if failures.is_empty() else 1)
