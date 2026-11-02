class_name BountyHunterBattlePage
extends Control

signal attack_requested(attacker_id: String, target_id: String)
signal preview_hit(target_id: String, damage: int)

const ROSTER_SCRIPT := preload("res://scripts/battle_roster_panel.gd")
const BACKGROUND := preload("res://assets/ui/battle/wilderness-battle-background-v1.png")
const PLAYER_TEXTURE := preload("res://assets/player/player-idle-front.png")
const ENEMY_TEXTURE := preload("res://assets/monsters/yanren-idle-front-v2.png")
const ENEMY_CLEAR := preload("res://assets/ui/battle/yanren-background-clear.gdshader")
const DAGGER := preload("res://assets/weapons/dagger-diagonal-2slot.png")
const GUN := preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png")
const WeaponArt := preload("res://scripts/combat_weapon_art.gd")
const TURN_BANNER_SCENE := preload("res://scenes/battle_turn_banner.tscn")
const MAX_TEAM_SIZE := 10
const ROW_CAPACITIES := [4, 3, 4]
const STAGE_RECT := Rect2(36, 318, 1208, 316)

@export var preview_mode := false
@export_range(1, 10) var preview_team_size := 10
@export var local_player_id := "player"

var allies: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var ally_panel: BattleRosterPanel
var enemy_panel: BattleRosterPanel
var animation_root: Node2D
var video_player: VideoStreamPlayer
var fighters: Dictionary = {}
var attack_button: Button
var turn_label: Label
var turn_banner
var active_animation: Tween
var attack_in_progress := false
var battle_visual_root: Node2D
var battle_background: TextureRect
var _shake_elapsed := 0.0
var _shake_duration := 0.0
const SHAKE_MARGIN := 16.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ui_theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	ui_theme.default_font = font
	theme = ui_theme
	battle_visual_root = Node2D.new()
	battle_visual_root.name = "BattleVisualRoot"
	add_child(battle_visual_root)
	var background := TextureRect.new()
	battle_background = background
	background.texture = BACKGROUND
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battle_visual_root.add_child(background)
	_resize_battle_background()
	resized.connect(_resize_battle_background)
	visibility_changed.connect(func() -> void:
		if not visible:
			stop_earthquake_shake()
	)
	_add_label("蛮荒田野  /  战斗", Vector2(36, 15), 20, Color("#34303b"))
	animation_root = Node2D.new()
	animation_root.name = "CombatAnimationRoot"
	battle_visual_root.add_child(animation_root)
	video_player = VideoStreamPlayer.new()
	video_player.name = "CombatVideo"
	video_player.position = STAGE_RECT.position
	video_player.size = STAGE_RECT.size
	video_player.expand = true
	video_player.visible = false
	video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(video_player)
	ally_panel = ROSTER_SCRIPT.new()
	ally_panel.position = Vector2(36, 46)
	ally_panel.team_title = "我方"
	ally_panel.tint = Color("#c5dbe4")
	add_child(ally_panel)
	enemy_panel = ROSTER_SCRIPT.new()
	enemy_panel.position = Vector2(828, 46)
	enemy_panel.team_title = "敌方"
	enemy_panel.tint = Color("#e5b8ab")
	add_child(enemy_panel)
	var action_backdrop := Panel.new()
	action_backdrop.position = Vector2(20, 642)
	action_backdrop.size = Vector2(1240, 60)
	action_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var action_box := StyleBoxFlat.new()
	action_box.bg_color = Color("#d9cdbad9")
	action_box.border_color = Color("#83736d")
	action_box.set_border_width_all(1)
	action_box.set_corner_radius_all(5)
	action_backdrop.add_theme_stylebox_override("panel", action_box)
	add_child(action_backdrop)
	turn_label = _add_label("清蒸黄鳝的回合", Vector2(36, 658), 17, Color("#33303b"))
	attack_button = Button.new()
	attack_button.text = "攻击"
	attack_button.position = Vector2(548, 649)
	attack_button.size = Vector2(184, 44)
	attack_button.add_theme_font_size_override("font_size", 17)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#bc945d") if state == "pressed" else Color("#d9ba87")
		box.border_color = Color("#34303b")
		box.set_border_width_all(2)
		box.set_corner_radius_all(5)
		attack_button.add_theme_stylebox_override(state, box)
	attack_button.add_theme_color_override("font_color", Color("#34303b"))
	attack_button.pressed.connect(_on_attack)
	add_child(attack_button)
	_add_label("双指滑动或按住列表上下拖动", Vector2(939, 664), 12, Color("#514750"))
	turn_banner = TURN_BANNER_SCENE.instantiate()
	turn_banner.name = "TurnBanner"
	add_child(turn_banner)
	if preview_mode:
		_make_preview_teams(preview_team_size)
	elif not allies.is_empty() or not enemies.is_empty():
		_apply_teams()

func _resize_battle_background() -> void:
	# 预留震动边缘，避免平移时露出画布底色。
	battle_background.position = -Vector2.ONE * SHAKE_MARGIN
	battle_background.size = size + Vector2.ONE * SHAKE_MARGIN * 2.0

func start_earthquake_shake(duration: float) -> void:
	_shake_elapsed = 0.0
	_shake_duration = maxf(0.0, duration)
	battle_visual_root.position = Vector2.ZERO

func stop_earthquake_shake() -> void:
	_shake_duration = 0.0
	_shake_elapsed = 0.0
	if is_instance_valid(battle_visual_root):
		battle_visual_root.position = Vector2.ZERO

func _process(delta: float) -> void:
	if _shake_duration <= 0.0:
		return
	_shake_elapsed += delta
	if _shake_elapsed >= _shake_duration:
		stop_earthquake_shake()
		return
	# 触地冲击迅速衰减，岩峰推进期间持续轻震，尾部平滑归位。
	# 确定性的多频振动不占用战斗随机数；HUD 保持稳定。
	var fade := clampf((_shake_duration - _shake_elapsed) / 0.22, 0.0, 1.0)
	var strength := (3.5 + 5.0 * exp(-_shake_elapsed * 11.0)) * fade
	var phase := _shake_elapsed * TAU
	battle_visual_root.position = Vector2(
		(sin(phase * 23.0) * 0.7 + sin(phase * 37.0) * 0.3) * strength * 0.8,
		(sin(phase * 19.0) * 0.75 + sin(phase * 31.0) * 0.25) * strength
	)

func _add_label(text: String, origin: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = origin
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label

func _normalise_team(data: Array[Dictionary], own_team: bool) -> Array[Dictionary]:
	var normalised: Array[Dictionary] = []
	for source in data:
		var member := source.duplicate()
		var is_player := own_team and str(member.get("id", "")) == local_player_id
		member["is_player"] = is_player
		if is_player:
			member["name"] = "清蒸黄鳝"
			member["max_health"] = 10
		else:
			member["max_health"] = maxi(1, int(member.get("max_health", 10)))
		member["health"] = clampi(int(member.get("health", member["max_health"])), 0, int(member["max_health"]))
		if is_player:
			normalised.push_front(member)
		else:
			normalised.append(member)
	return normalised

func set_participants(own_team: Array[Dictionary], opposing_team: Array[Dictionary]) -> void:
	if is_instance_valid(active_animation):
		active_animation.kill()
	attack_in_progress = false
	allies = _normalise_team(own_team, true)
	enemies = _normalise_team(opposing_team, false)
	if is_node_ready():
		_apply_teams()

func _apply_teams() -> void:
	stop_earthquake_shake()
	ally_panel.set_team(allies, local_player_id)
	enemy_panel.set_team(enemies)
	attack_button.disabled = allies.is_empty() or enemies.is_empty()
	for child in animation_root.get_children():
		animation_root.remove_child(child)
		child.queue_free()
	fighters.clear()
	_place_team(allies, false)
	_place_team(enemies, true)

static func formation_for(count: int, enemy_side: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var member_index := 0
	var remaining := mini(maxi(count, 0), MAX_TEAM_SIZE)
	for row in range(ROW_CAPACITIES.size()):
		var row_count := mini(remaining, int(ROW_CAPACITIES[row]))
		for column in range(row_count):
			# 后排错开并降低尺寸；前排脚部与前景平台顶边对齐。
			var own_x := 428.0 - column * 90.0 if row != 1 else 390.0 - column * 100.0
			var x := 1280.0 - own_x if enemy_side else own_x
			var floor_y: float = [616.0, 575.0, 536.0][row]
			var height: float = [152.0, 126.0, 108.0][row]
			result.append({"index": member_index, "row": row, "column": column, "feet": Vector2(x, floor_y), "height": height})
			member_index += 1
		remaining -= row_count
	# 超过十名时继续给每只怪物一个场上形象；密集队伍复用后排站位并缩小形象。
	for index in range(MAX_TEAM_SIZE, count):
		var anchor: Dictionary = result[index % MAX_TEAM_SIZE]
		var layer := index / MAX_TEAM_SIZE
		var offset := Vector2((layer % 3 - 1) * 12.0, -minf(layer * 8.0, 32.0))
		result.append({"index": index, "row": anchor["row"], "column": anchor["column"],
			"feet": anchor["feet"] + offset, "height": maxf(68.0, float(anchor["height"]) - layer * 14.0)})
	return result

func _place_team(team_members: Array[Dictionary], enemy_side: bool) -> void:
	var formation := formation_for(team_members.size(), enemy_side)
	for placement in formation:
		var index := int(placement["index"])
		var member := team_members[index]
		var actor := Node2D.new()
		actor.name = "Fighter_" + str(member.get("id", index))
		actor.position = placement["feet"]
		actor.z_index = 3 - int(placement["row"])
		actor.set_meta("formation", placement)
		var shadow := Polygon2D.new()
		var points := PackedVector2Array()
		for point_index in range(20):
			var angle := float(point_index) / 20.0 * TAU
			points.append(Vector2(cos(angle) * 20.0, sin(angle) * 3.0))
		shadow.polygon = points
		shadow.color = Color(0.2, 0.18, 0.2, 0.12)
		actor.add_child(shadow)
		var sprite := Sprite2D.new()
		sprite.name = "Body"
		var custom_texture := member.get("body_texture", null) as Texture2D
		sprite.texture = custom_texture if custom_texture != null else (ENEMY_TEXTURE if enemy_side else PLAYER_TEXTURE)
		sprite.centered = false
		var height := float(placement["height"])
		# 用原图可见轮廓定位脚底，避免透明边距或浅底令人物悬空。
		var visible_bounds := Rect2(299, 62, 423, 1420) if enemy_side else Rect2(24, 24, 278, 887)
		if custom_texture != null:
			visible_bounds = member.get("body_bounds", Rect2(Vector2.ZERO, custom_texture.get_size()))
		var ratio := height / visible_bounds.size.y
		if custom_texture != null:
			ratio = minf(ratio, float(member.get("body_width_limit", 84.0)) / visible_bounds.size.x)
		sprite.scale = Vector2.ONE * ratio
		sprite.position = Vector2(-visible_bounds.get_center().x * ratio, -visible_bounds.end.y * ratio)
		actor.set_meta("visible_bounds", visible_bounds)
		if enemy_side and custom_texture == null:
			var material := ShaderMaterial.new()
			material.shader = ENEMY_CLEAR
			sprite.material = material
		if int(placement["row"]) > 0:
			sprite.modulate = Color("#d8cfd1") if int(placement["row"]) == 2 else Color("#e7dddd")
		actor.add_child(sprite)
		var weapon: Texture2D = member.get("weapon", null) as Texture2D
		if weapon != null:
			var weapon_sprite := Sprite2D.new()
			weapon_sprite.name = "Weapon"
			weapon_sprite.texture = weapon
			weapon_sprite.scale = Vector2.ONE * 45.0 / weapon.get_width()
			weapon_sprite.position = Vector2(-20 if enemy_side else 20, -height * 0.4)
			weapon_sprite.flip_h = enemy_side
			var weapon_kind := StringName(member.get("weapon_kind", &""))
			if WeaponArt.texture_for(weapon_kind) != null:
				WeaponArt.fit_equipped(weapon_sprite, weapon_kind, height, -1.0 if enemy_side else 1.0)
			actor.add_child(weapon_sprite)
		animation_root.add_child(actor)
		fighters[str(member.get("id", index))] = actor

func set_member_health(id: String, health: int) -> void:
	var defeated_enemy := false
	for team in [allies, enemies]:
		for member in team:
			if str(member.get("id", "")) == id:
				member["health"] = clampi(health, 0, int(member["max_health"]))
				defeated_enemy = team == enemies and int(member["health"]) == 0
	ally_panel.update_member(id, health)
	enemy_panel.update_member(id, health)
	if defeated_enemy:
		enemy_panel.remove_member(id)
		if fighters.has(id):
			(fighters[id] as Node2D).hide()

func _make_preview_teams(count: int) -> void:
	var own_team: Array[Dictionary] = []
	var opposing_team: Array[Dictionary] = []
	for index in range(count):
		own_team.append({"id": "ally_%02d" % index, "name": ["小红", "小蓝", "阿木", "小白", "小青", "阿灰", "小紫", "阿金", "小橙", "阿墨"][index], "health": 10 - index % 4, "max_health": 10, "weapon": [DAGGER, GUN, null][index % 3]})
		var maximum: int = [37, 18, 26, 12, 45, 20, 31, 16, 24, 50][index]
		opposing_team.append({"id": "enemy_%02d" % index, "name": "赝人 %02d" % (index + 1), "health": maximum - index % 7, "max_health": maximum, "weapon": null})
	# 刻意把本人放到输入数组最后，验证排序不依赖传入顺序。
	if not own_team.is_empty():
		own_team[-1]["id"] = local_player_id
		own_team[-1]["health"] = 10
		own_team[-1]["weapon"] = DAGGER
	set_participants(own_team, opposing_team)

func _on_attack() -> void:
	if attack_in_progress or not fighters.has(local_player_id):
		return
	for enemy in enemies:
		if int(enemy["health"]) > 0:
			var target_id := str(enemy["id"])
			attack_requested.emit(local_player_id, target_id)
			if preview_mode:
				play_attack(local_player_id, target_id, 2)
			return
	turn_label.text = "敌方已全部倒下"

func play_attack(attacker_id: String, target_id: String, damage: int) -> void:
	if attack_in_progress or not fighters.has(attacker_id) or not fighters.has(target_id):
		return
	attack_in_progress = true
	attack_button.disabled = true
	var attacker := fighters[attacker_id] as Node2D
	var target := fighters[target_id] as Node2D
	var origin := attacker.position
	var target_origin := target.position
	var direction := signf(target.position.x - attacker.position.x)
	var strike_position := Vector2(target.position.x - direction * 62.0, origin.y)
	active_animation = create_tween()
	active_animation.tween_property(attacker, "position", strike_position, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	active_animation.tween_callback(func() -> void:
		var target_name := target_id
		for team in [allies, enemies]:
			for member in team:
				if str(member["id"]) == target_id:
					target_name = str(member.get("name", target_id))
					set_member_health(target_id, int(member["health"]) - maxi(0, damage))
		preview_hit.emit(target_id, maxi(0, damage))
		turn_label.text = "%s 受到 %d 点伤害" % [target_name, maxi(0, damage)]
		target.modulate = Color("#ee8b82")
		target.position = target_origin + Vector2(direction * 14.0, 0)
		var body := target.get_node("Body") as Sprite2D
		body.rotation = direction * 0.08
	)
	active_animation.tween_interval(0.10)
	active_animation.tween_property(target, "position", target_origin, 0.14)
	active_animation.parallel().tween_property(target, "modulate", Color.WHITE, 0.14)
	active_animation.parallel().tween_property(target.get_node("Body"), "rotation", 0.0, 0.14)
	active_animation.tween_property(attacker, "position", origin, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	active_animation.tween_callback(func() -> void:
		attack_in_progress = false
		attack_button.disabled = false
		turn_label.text = "清蒸黄鳝的回合"
	)

func play_combat_video(stream: VideoStream) -> void:
	video_player.stream = stream
	video_player.visible = stream != null
	animation_root.visible = stream == null
	if stream != null:
		video_player.play()

func _exit_tree() -> void:
	stop_earthquake_shake()
	if is_instance_valid(active_animation):
		active_animation.kill()
