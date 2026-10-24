extends CanvasLayer

const Session := preload("res://scripts/combat_session.gd")
const Weapons := preload("res://scripts/combat_weapon_rules.gd")
const PAGE_SCENE := preload("res://scenes/battle_page.tscn")
const DAGGER := preload("res://assets/weapons/dagger-diagonal-2slot.png")
const GUN := preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png")
const PISTOL_SHOT_SOUND := preload("res://Audio/SFX/pistol_shot_v1.ogg")
const MONSTER_CLAW_SOUND := preload("res://Audio/SFX/monster_claw_slash_v1.ogg")
const PLAYER_HURT_SOUND := preload("res://Audio/SFX/player_hurt_grunt_v1.ogg")
const DAGGER_STAB_SOUND := preload("res://Audio/SFX/dagger_stab_in_v1.ogg")
const DODGE_SOUND := preload("res://Audio/SFX/dodge_cloth_whoosh_v1.ogg")
const CONTACT_RANGE := 50.0
const ENCOUNTER_RANGE := 260.0

var session: CombatSession
var page: BountyHunterBattlePage
var world: Node2D
var player: CharacterBody2D
var game_ui: Control
var battle_nodes: Dictionary = {}
var shown_weapons: Dictionary = {}
var resolving := false
var owns_pause := false
var fatal_monster_name := ""
var fatal_fall_direction := 0.0
var pistol_audio: AudioStreamPlayer
var claw_audio: AudioStreamPlayer
var hurt_audio: AudioStreamPlayer
var dagger_stab_audio: AudioStreamPlayer
var dodge_audio: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	world = get_parent()
	player = world.get_node("Player")
	game_ui = world.get_node("Interface/GameUI")
	page = PAGE_SCENE.instantiate()
	page.preview_mode = false
	page.process_mode = Node.PROCESS_MODE_ALWAYS
	page.hide()
	add_child(page)
	# 美术预览页面的左右位置在运行时按当前战斗要求排列。
	page.enemy_panel.position = Vector2(36, 54)
	page.ally_panel.position = Vector2(828, 54)
	page.attack_requested.connect(_on_attack_requested)
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	pistol_audio = make_audio_player(PISTOL_SHOT_SOUND, -1.5)
	claw_audio = make_audio_player(MONSTER_CLAW_SOUND, -2.0)
	hurt_audio = make_audio_player(PLAYER_HURT_SOUND, -3.0)
	dagger_stab_audio = make_audio_player(DAGGER_STAB_SOUND, -2.0)
	dodge_audio = make_audio_player(DODGE_SOUND, -2.0)

func make_audio_player(stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	return player

func restart_audio(player: AudioStreamPlayer) -> void:
	player.stop()
	player.play()

func play_report_audio(report: Dictionary) -> void:
	var landed := false
	var player_was_hurt := false
	for result in report.targets:
		var dealt_damage := int(result.damage)
		landed = landed or dealt_damage > 0
		player_was_hurt = player_was_hurt or (str(result.id) == "player" and dealt_damage > 0)

	var kind := StringName(report.kind)
	if kind == &"gun":
		restart_audio(pistol_audio)
	if landed:
		match kind:
			&"dagger": restart_audio(dagger_stab_audio)
			&"claw": restart_audio(claw_audio)
	else:
		restart_audio(dodge_audio)
	if player_was_hurt:
		restart_audio(hurt_audio)

func _physics_process(_delta: float) -> void:
	if session != null or get_tree().paused or GameState.health <= 0 or world.portal_transfer_started:
		return
	if game_ui.inventory_open or game_ui.trade_open:
		return
	for monster in world.get_children():
		# 怪物近身后进入战斗，两种怪物共用接触入口。
		if monster.is_in_group("wilderness_monsters") and player.global_position.distance_to(monster.global_position) <= CONTACT_RANGE:
			begin_encounter(monster)
			return

func begin_encounter(contact: Node2D) -> bool:
	if session != null or get_tree().paused or GameState.health <= 0 or world.portal_transfer_started:
		return false
	var opponents: Array[Dictionary] = []
	battle_nodes.clear()
	for monster in _encounter_group(contact):
		var persistent_id := int(monster.persistent_id)
		var id := "enemy_%d" % (persistent_id if persistent_id > 0 else monster.get_instance_id())
		var record: Dictionary = GameState.wilderness_monsters.get(persistent_id, {})
		var kind := StringName(record.get("kind", monster.monster_kind))
		var definition := GameState.monster_definition(kind)
		if definition.is_empty():
			continue
		var maximum := int(definition.max_health)
		var health := clampi(int(record.get("health", maximum)), 0, maximum)
		if health <= 0:
			continue
		opponents.append({"id": id, "kind": kind, "name": definition.name, "health": health,
			"max_health": maximum, "weapons": [definition.attack_kind], "persistent_id": persistent_id})
		battle_nodes[id] = monster
	var own: Array[Dictionary] = [{"id": "player", "name": "清蒸黄鳝", "health": GameState.health, "max_health": GameState.MAX_HEALTH, "weapons": Weapons.inventory_weapons(GameState.items)}]
	var next_session := Session.new()
	if not next_session.setup(own, opponents, GameState.remaining_ammo_shots()):
		return false
	session = next_session
	fatal_monster_name = ""
	fatal_fall_direction = 0.0
	shown_weapons.clear()
	for member in session.allies + session.enemies:
		var available: Array = member.weapons
		if not available.is_empty():
			shown_weapons[str(member.id)] = available[session.rng.randi_range(0, available.size() - 1)]
	game_ui.close_panels()
	player.velocity = Vector2.ZERO
	player.footstep_audio.stop()
	get_tree().paused = true
	owns_pause = true
	page.set_participants(_display_team(session.allies), _display_team(session.enemies))
	_arrange_page()
	page.show()
	_refresh_turn()
	return true

func _encounter_group(contact: Node2D) -> Array[Node2D]:
	# 从碰到的怪物向外逐层找同一堆；只按首只怪物量距离会漏掉长队末端。
	var group: Array[Node2D] = []
	if not is_instance_valid(contact) or contact.get_parent() != world or not contact.is_in_group("wilderness_monsters"):
		return group
	var candidates: Array[Node2D] = []
	for child in world.get_children():
		if child is Node2D and child.is_in_group("wilderness_monsters"):
			candidates.append(child)
	group.append(contact)
	var index := 0
	while index < group.size():
		var current := group[index]
		for other in candidates:
			if other in group:
				continue
			if current.global_position.distance_squared_to(other.global_position) <= ENCOUNTER_RANGE * ENCOUNTER_RANGE:
				group.append(other)
		index += 1
	return group

func _arrange_page() -> void:
	# 人物与各自的状态列同侧；小队人数少时不保留大块空列表底板。
	for id in page.fighters:
		var fighter: Node2D = page.fighters[id]
		fighter.position.x = 1280.0 - fighter.position.x
	for panel in [page.enemy_panel, page.ally_panel]:
		if panel.members.size() <= 3:
			panel.size.y = 34.0 + 88.0 * panel.members.size() + 8.0
			var pinned_count := 1 if is_instance_valid(panel.pinned_row) else 0
			panel.viewport_control.size.y = maxf(0.0, (panel.members.size() - pinned_count) * 88.0)

func _display_team(team: Array[Dictionary]) -> Array[Dictionary]:
	var display: Array[Dictionary] = []
	for member in team:
		var data := member.duplicate()
		var kind := StringName(session.selected_weapons.get(str(member.id), shown_weapons.get(str(member.id), &"")))
		data["weapon"] = _weapon_texture(kind)
		if member.get("kind", &"") == &"slime":
			var monster: Node2D = battle_nodes.get(str(member.id))
			var sprite := monster.get_node("Sprite") as AnimatedSprite2D
			var body_texture := sprite.sprite_frames.get_frame_texture(&"idle", 0)
			data["body_texture"] = body_texture
			data["body_bounds"] = Rect2(body_texture.get_image().get_used_rect())
			data["body_width_limit"] = 84.0
		display.append(data)
	return display

func _weapon_texture(kind: StringName) -> Texture2D:
	match kind:
		&"dagger": return DAGGER
		&"gun": return GUN
		_: return null

func _refresh_equipment() -> void:
	# 只更新武器与血量，不重建队列，保留展开状态和触控板滚动位置。
	for id in session.selected_weapons:
		shown_weapons[id] = session.selected_weapons[id]
	for team in [page.allies, page.enemies]:
		for member in team:
			var id := str(member.id)
			member["weapon"] = _weapon_texture(StringName(shown_weapons.get(id, &"")))
	for panel in [page.ally_panel, page.enemy_panel]:
		for member in panel.members:
			var id := str(member.id)
			member["weapon"] = _weapon_texture(StringName(shown_weapons.get(id, &"")))
		for row in panel.rows:
			row.set_member(panel._member_for(str(row.member.id)))
		if is_instance_valid(panel.pinned_row):
			panel.pinned_row.set_member(panel._member_for("player"))
	for id in page.fighters:
		var fighter: Node2D = page.fighters[id]
		var equipped := fighter.get_node_or_null("Weapon") as Sprite2D
		var texture := _weapon_texture(StringName(shown_weapons.get(id, &"")))
		if texture == null:
			if equipped != null:
				equipped.hide()
		else:
			if equipped == null:
				equipped = Sprite2D.new()
				equipped.name = "Weapon"
				fighter.add_child(equipped)
			equipped.texture = texture
			equipped.scale = Vector2.ONE * 45.0 / texture.get_width()
			equipped.position = Vector2(-20 if id == "player" else 20, -float(fighter.get_meta("formation").height) * 0.4)
			equipped.flip_h = id == "player"
			equipped.show()

func _refresh_turn() -> void:
	if session == null:
		return
	_refresh_equipment()
	page.attack_button.disabled = true
	if session.outcome != Session.Outcome.ACTIVE:
		return
	if session.round_complete():
		page.turn_label.text = "第 %d 回合 · 无可用武器" % session.round_number
		if session.acting_side == Session.Side.PLAYER and GameState.remaining_ammo_shots() == 0:
			page.turn_label.text = "第 %d 回合 · 子弹用完，无可用武器" % session.round_number
		_schedule_next_round()
	elif session.acting_side == Session.Side.PLAYER:
		var kind := StringName(session.selected_weapons.get("player", &""))
		var name := str(Weapons.DEFINITIONS[kind].name)
		var remaining: Array = session.remaining_weapons.get("player", [])
		page.turn_label.text = "第 %d 回合 · 我方行动 · 剩余 %d 把武器" % [session.round_number, remaining.size()]
		page.attack_button.text = "使用" + name
		page.attack_button.disabled = resolving
	else:
		page.turn_label.text = "第 %d 回合 · 敌方行动" % session.round_number
		page.attack_button.text = "敌方行动中"
		_enemy_action()

func _on_attack_requested(actor_id: String, target_id: String) -> void:
	if session == null or resolving or session.acting_side != Session.Side.PLAYER:
		return
	_resolve_attack(actor_id, target_id)

func _resolve_attack(actor_id: String, target_id: String) -> void:
	if session == null or resolving:
		return
	resolving = true
	page.attack_button.disabled = true
	if actor_id == "player":
		session.ammo_remaining = GameState.remaining_ammo_shots()
	var report := session.attack(actor_id, target_id)
	if report.is_empty():
		resolving = false
		_refresh_turn()
		return
	if actor_id == "player":
		GameState.consume_ammo_shots(int(report.ammo_cost))
	# 真实状态只由规则层写回；动画页面不会再额外扣一遍血。
	GameState.health = int(session.find_member("player").health)
	if GameState.health == 0:
		var killer := session.find_member(actor_id)
		var definition := GameState.monster_definition(StringName(killer.get("kind", &"")))
		fatal_monster_name = str(killer.get("name", definition.get("name", "怪物")))
		var killer_node := battle_nodes.get(actor_id) as Node2D
		if is_instance_valid(killer_node):
			fatal_fall_direction = signf(player.global_position.x - killer_node.global_position.x)
		else:
			var attacker := page.fighters.get(actor_id) as Node2D
			var victim := page.fighters.get("player") as Node2D
			if attacker != null and victim != null:
				fatal_fall_direction = signf(victim.global_position.x - attacker.global_position.x)
	for member in session.enemies:
		var persistent_id := int(member.persistent_id)
		if GameState.wilderness_monsters.has(persistent_id):
			GameState.wilderness_monsters[persistent_id]["health"] = int(member.health)
	GameState.changed.emit()
	if GameState.health <= 0:
		# 致命攻击直接衔接死亡演出，不再等待受击闪烁和攻击者归位。
		play_report_audio(report)
		_finish_battle()
		return
	await _animate_report(report)
	if not is_inside_tree():
		return
	resolving = false
	if session.outcome != Session.Outcome.ACTIVE:
		_finish_battle()
	elif session.round_complete():
		_schedule_next_round()
	else:
		_refresh_turn()

func _animate_report(report: Dictionary) -> void:
	var actor := page.fighters.get(str(report.actor_id)) as Node2D
	var origin := actor.position if actor != null else Vector2.ZERO
	var tween := create_tween()
	var melee := StringName(report.kind) in [&"dagger", &"claw", &"slime_bump"]
	if melee and actor != null and not report.targets.is_empty():
		var target := page.fighters.get(str(report.targets[0].id)) as Node2D
		var direction := signf(target.position.x - actor.position.x)
		tween.tween_property(actor, "position", Vector2(target.position.x - direction * 62.0, origin.y), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tween.tween_interval(0.16)
	tween.tween_callback(func() -> void:
		page.turn_label.text = "%s · %d / %d 命中 · %d 点伤害" % [Weapons.DEFINITIONS[report.kind].name, report.hits, report.shots, report.damage]
		play_report_audio(report)
		for result in report.targets:
			page.set_member_health(str(result.id), int(result.health))
			var target := page.fighters.get(str(result.id)) as Node2D
			if target != null and int(result.damage) > 0:
				target.modulate = Color("#ee8b82")
	)
	tween.tween_interval(0.15)
	tween.tween_callback(func() -> void:
		for result in report.targets:
			var target := page.fighters.get(str(result.id)) as Node2D
			if target != null:
				target.modulate = Color.WHITE
				target.visible = int(result.health) > 0
	)
	if melee and actor != null:
		tween.tween_property(actor, "position", origin, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	else:
		tween.tween_interval(0.22)
	await tween.finished

func _enemy_action() -> void:
	if resolving:
		return
	# 保留一个可见的行动预告，避免敌方连抽时所有伤害在同一帧结算。
	resolving = true
	await get_tree().create_timer(0.4, true).timeout
	resolving = false
	if session == null or session.outcome != Session.Outcome.ACTIVE:
		return
	for actor in session.enemies:
		if session.selected_weapons.has(str(actor.id)):
			_resolve_attack(str(actor.id), "player")
			return
	_schedule_next_round()

func _schedule_next_round() -> void:
	if resolving:
		return
	resolving = true
	page.attack_button.disabled = true
	await get_tree().create_timer(0.4, true).timeout
	resolving = false
	if session != null and session.begin_round():
		_refresh_turn()

func _finish_battle() -> void:
	if session == null:
		return
	page.attack_button.disabled = true
	for member in session.enemies:
		if int(member.health) > 0:
			continue
		var id := str(member.id)
		var persistent_id := int(member.persistent_id)
		GameState.wilderness_monsters.erase(persistent_id)
		world.spawned_monsters.erase(persistent_id)
		if is_instance_valid(battle_nodes.get(id)):
			battle_nodes[id].queue_free()
	if GameState.health > 0:
		page.turn_label.text = "敌人已全部消灭"
		await get_tree().create_timer(0.6, true).timeout
	page.hide()
	session = null
	battle_nodes.clear()
	owns_pause = false
	resolving = false
	if GameState.health <= 0:
		# 保持暂停，直接交给死亡演出；动画结束后才显示死亡页面。
		GameState.request_death("挑逗%s" % (fatal_monster_name if not fatal_monster_name.is_empty() else "怪物"), fatal_fall_direction)
	else:
		get_tree().paused = false
		GameState.notice_requested.emit("战斗结束")

func _exit_tree() -> void:
	if owns_pause:
		get_tree().paused = false
