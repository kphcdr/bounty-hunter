extends Node

signal changed
signal notice_requested(text: String)
signal purchase_succeeded(item_name: String)
signal wilderness_monster_spawned(record: Dictionary)
signal death_requested(cause: String)

const MAX_HEALTH := 10
const MAX_HUNGER := 9
const INVENTORY_COLUMNS := 6
const INVENTORY_ROWS := 4
const SHOTS_PER_AMMO_BOX := 3
const ITEM_DESCRIPTIONS := {
	&"dagger": "轻便的武器，有1/2的概率命中，命中造成5点伤害",
	&"bread": "朴素而又健康的轻食，吃一次回复两点饥饿值",
	&"giant_burger": "外酥里嫩，肥而不腻而又口口爆汁的大汉堡，可以吃两次，吃一次回复4点饥饿值",
	&"gun": "超好用的远程攻击武器，一定会命中，但只能造成两点伤害",
	&"earthquake_staff": "砸地释放地震波，一定命中所有敌人，对每个敌人造成3点伤害，不消耗子弹。",
	&"machine_gun": "一次发射6发子弹，每发有1/6的概率命中，至少命中1发，每发命中造成2点伤害。",
	&"gatling": "一次发射12发子弹，每发有1/12的概率命中，至少命中1发，每发命中造成2点伤害。",
	&"ammo": "一盒装有3发子弹，用于枪械射击，不占背包格。",
}
const SHOP_PRODUCTS := {
	&"dagger": {"name": "匕首", "price": 10, "cells": [Vector2i(0, 1), Vector2i(1, 0)], "icon": preload("res://assets/weapons/dagger-diagonal-2slot.png")},
	&"gun": {"name": "手枪", "price": 10, "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)], "icon": preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png")},
	&"earthquake_staff": {"name": "地震法杖", "price": 25, "cells": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)], "icon": preload("res://assets/weapons/earthquake-staff-v2-black-cracks.png")},
	&"machine_gun": {"name": "机关枪", "price": 30, "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)], "icon": preload("res://assets/weapons/machine-gun-v1.png")},
	&"gatling": {"name": "加特林", "price": 50, "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)], "icon": preload("res://assets/weapons/gatling-m314-v1.png")},
	&"ammo": {"name": "子弹", "price": 1, "cells": [], "icon": preload("res://assets/items/ammo-box-three-bullets.png")},
	&"bread": {"name": "面包", "price": 3, "cells": [Vector2i(0, 0), Vector2i(1, 0)], "icon": preload("res://assets/items/bread-2x1.png")},
	&"giant_burger": {"name": "超级无敌大汉堡", "price": 6, "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "icon": preload("res://assets/items/super-invincible-giant-burger-v2.png")},
}
const MONSTER_TYPES := {
	&"yanren": {"name": "赝人", "max_health": 15, "attack_kind": &"claw", "bounty": 10, "drop_kind": &"yanren_claw"},
	&"slime": {"name": "史莱姆", "max_health": 5, "attack_kind": &"slime_bump", "bounty": 3, "drop_kind": &"slime_crystal_orb"},
}
const MONSTER_PARTS := {
	&"yanren_claw": {"name": "赝人的爪子", "monster_kind": &"yanren", "icon": preload("res://assets/items/monster_parts/yanren-claw-v1.png")},
	&"slime_crystal_orb": {"name": "史莱姆晶球", "monster_kind": &"slime", "icon": preload("res://assets/items/monster_parts/slime-crystal-orb-v2-soft.png")},
}
const INITIAL_WILDERNESS_MONSTERS := {&"yanren": 3, &"slime": 4}
const PORTAL_REENTRY_COOLDOWN := 2.0
const DAY_CYCLE_SECONDS := 720.0
const DAY_START_FRACTION := 0.235
const HOTEL_RESPAWN_POSITION := Vector2(920, 630)
const MONSTER_SPAWN_INTERVAL := 180.0
const WILDERNESS_STONE_ROOMS: Array[Rect2] = [
	Rect2(1370, 390, 330, 210),
	Rect2(2820, 430, 390, 170),
]

var health := MAX_HEALTH
var hunger := MAX_HUNGER
var currency := 100
var ammo := 3
# ammo 包含正在使用的一盒；累计射击满三发才扣掉该盒。
var ammo_shots_used := 0
var hunger_clock := 0.0
var damage_clock := 0.0
var heal_clock := 0.0
var access_tags: Dictionary = {}
var portal_cooldown_remaining := 0.0
var portal_arrival_pending := false
var portal_reentry_locked := false
var day_cycle_time := DAY_CYCLE_SECONDS * DAY_START_FRACTION
var night_monster_clock := 0.0
var wilderness_monsters: Dictionary = {}
var wilderness_drops: Dictionary = {}
var initial_wilderness_monsters_spawned := false
var next_monster_id := 1
var monster_spawn_rng := RandomNumberGenerator.new()
var next_shop_item_id := 1
var is_dead := false
var death_cause := ""
var death_fall_direction := 0.0
var hotel_respawn_pending := false

func _ready() -> void:
	monster_spawn_rng.randomize()
	# 仅供自动截图验收指定时刻；正常游戏始终从日出前开始并连续计时。
	if OS.has_environment("BOUNTY_DAY_FRACTION"):
		day_cycle_time = DAY_CYCLE_SECONDS * clampf(OS.get_environment("BOUNTY_DAY_FRACTION").to_float(), 0.0, 0.9999)
	spawn_initial_wilderness_monsters()

# cells 是相对 origin 的真实占格；匕首只占左下和右上，不占另外两格。
var items: Array[Dictionary] = [
	{"id": &"dagger", "name": "匕首", "kind": &"dagger", "origin": Vector2i(0, 0), "cells": [Vector2i(0, 1), Vector2i(1, 0)], "rotation": 0},
	{"id": &"bread_1", "name": "面包", "kind": &"bread", "origin": Vector2i(2, 0), "cells": [Vector2i(0, 0), Vector2i(1, 0)], "rotation": 0},
	{"id": &"giant_burger_1", "name": "超级无敌大汉堡", "kind": &"giant_burger", "origin": Vector2i(4, 0), "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "rotation": 0, "servings": 2},
]

func _process(delta: float) -> void:
	if is_dead:
		return
	portal_cooldown_remaining = maxf(0.0, portal_cooldown_remaining - delta)
	advance_world_time(delta)
	hunger_clock += delta
	if hunger_clock >= 90.0:
		hunger_clock -= 90.0
		hunger = maxi(0, hunger - 1)
		changed.emit()
	if hunger == 0 and health > 0:
		damage_clock += delta
		if damage_clock >= 4.0:
			damage_clock = 0.0
			health = maxi(0, health - 1)
			changed.emit()
			if health == 0:
				request_death("忘记背包里有吃的")
				return
	else:
		damage_clock = 0.0
	if hunger == MAX_HUNGER and health < MAX_HEALTH:
		heal_clock += delta
		if heal_clock >= 6.0:
			heal_clock = 0.0
			health = mini(MAX_HEALTH, health + 1)
			changed.emit()
	else:
		heal_clock = 0.0

func day_fraction() -> float:
	return fposmod(day_cycle_time / DAY_CYCLE_SECONDS, 1.0)

func is_night() -> bool:
	var fraction := day_fraction()
	return fraction < 0.25 or fraction >= 0.75

func advance_world_time(delta: float) -> void:
	# 分段经过日出、日落与午夜；大帧间隔也只累计真正的夜间秒数。
	var remaining := maxf(delta, 0.0)
	while remaining > 0.0:
		var night_segment := is_night()
		var boundary := DAY_CYCLE_SECONDS
		if day_cycle_time < DAY_CYCLE_SECONDS * 0.25:
			boundary = DAY_CYCLE_SECONDS * 0.25
		elif day_cycle_time < DAY_CYCLE_SECONDS * 0.75:
			boundary = DAY_CYCLE_SECONDS * 0.75
		var step := minf(remaining, boundary - day_cycle_time)
		day_cycle_time = fposmod(day_cycle_time + step, DAY_CYCLE_SECONDS)
		remaining = maxf(0.0, remaining - step)
		if night_segment:
			night_monster_clock += step
			while night_monster_clock >= MONSTER_SPAWN_INTERVAL:
				night_monster_clock -= MONSTER_SPAWN_INTERVAL
				spawn_wilderness_monster()
		if not is_night():
			night_monster_clock = 0.0

func spawn_initial_wilderness_monsters() -> void:
	# 世界启动时只生成一次；切换地图或击败怪物后不会重新补足数量。
	if initial_wilderness_monsters_spawned:
		return
	initial_wilderness_monsters_spawned = true
	for kind: StringName in INITIAL_WILDERNESS_MONSTERS:
		for index in range(INITIAL_WILDERNESS_MONSTERS[kind]):
			spawn_wilderness_monster(kind)

func spawn_wilderness_monster(kind: StringName = &"") -> void:
	if kind.is_empty():
		var kinds := MONSTER_TYPES.keys()
		kind = kinds[monster_spawn_rng.randi_range(0, kinds.size() - 1)]
	if not MONSTER_TYPES.has(kind):
		return
	var record := {
		"id": next_monster_id,
		"kind": kind,
		"health": int(MONSTER_TYPES[kind].max_health),
		"position": random_wilderness_monster_position(),
	}
	next_monster_id += 1
	wilderness_monsters[record.id] = record
	# 野区未加载时只保存世界数据；进入野区时再恢复为实体节点。
	wilderness_monster_spawned.emit(record)

func monster_definition(kind: StringName) -> Dictionary:
	return MONSTER_TYPES.get(kind, {})

func bounty_reward(monster_kind: StringName) -> int:
	return int(monster_definition(monster_kind).get("bounty", 0))

func collect_wilderness_drop(monster_id: int) -> bool:
	if is_dead or not wilderness_drops.has(monster_id):
		return false
	var record: Dictionary = wilderness_drops[monster_id]
	var kind := StringName(monster_definition(StringName(record.kind)).get("drop_kind", &""))
	var part: Dictionary = MONSTER_PARTS.get(kind, {})
	if part.is_empty():
		return false
	var placement := find_item_placement([Vector2i.ZERO])
	if placement.is_empty():
		notice_requested.emit("背包已满，无法拾取")
		return false
	items.append({"id": StringName("monster_drop_%d" % monster_id), "kind": kind, "name": part.name,
		"origin": placement.origin, "cells": placement.cells, "rotation": placement.rotation})
	wilderness_drops.erase(monster_id)
	changed.emit()
	notice_requested.emit("拾取了%s" % part.name)
	return true

func redeem_bounty_items() -> int:
	if is_dead:
		return 0
	var reward := 0
	var count := 0
	var retained: Array[Dictionary] = []
	for item in items:
		var part: Dictionary = MONSTER_PARTS.get(StringName(item.kind), {})
		var amount := bounty_reward(StringName(part.get("monster_kind", &"")))
		if amount <= 0:
			retained.append(item)
			continue
		reward += amount
		count += 1
	if reward == 0:
		notice_requested.emit("没有可兑换的怪物掉落物")
		return 0
	# 同时移除上交物品并增加货币，按住或重复按 F 都不会重复领取赏金。
	items.assign(retained)
	currency += reward
	changed.emit()
	notice_requested.emit("已兑换%d件掉落物，获得%d S币" % [count, reward])
	return reward

func random_wilderness_monster_position() -> Vector2:
	while true:
		var position := Vector2(monster_spawn_rng.randf_range(340.0, 3720.0), 598.0)
		var blocked := false
		for room in WILDERNESS_STONE_ROOMS:
			if room.grow(50.0).has_point(position):
				blocked = true
				break
		if not blocked:
			return position
	return Vector2(340.0, 598.0)

func update_wilderness_monster_position(monster_id: int, position: Vector2) -> void:
	if wilderness_monsters.has(monster_id):
		wilderness_monsters[monster_id]["position"] = position

func sun_progress() -> float:
	return clampf((day_fraction() - 0.25) / 0.5, 0.0, 1.0)

func sun_elevation() -> float:
	var fraction := day_fraction()
	if fraction < 0.25 or fraction > 0.75:
		return 0.0
	return sin(sun_progress() * PI)

func sun_horizontal_direction() -> float:
	# 日出在左，光线把影子投向右；日落时方向反转。
	return cos(sun_progress() * PI)

func shadow_length() -> float:
	var elevation := sun_elevation()
	if elevation <= 0.0:
		return 12.0
	return lerpf(190.0, 24.0, pow(elevation, 0.55))

func shadow_opacity() -> float:
	var elevation := sun_elevation()
	if elevation <= 0.0:
		return 0.08
	return lerpf(0.18, 0.30, sqrt(elevation))

func world_light_color() -> Color:
	var fraction := day_fraction()
	if fraction < 0.18:
		return Color("#30384f")
	if fraction < 0.25:
		return blend_day_color(Color("#30384f"), Color("#e0a579"), inverse_lerp(0.18, 0.25, fraction))
	if fraction < 0.36:
		return blend_day_color(Color("#e0a579"), Color("#fff4dc"), inverse_lerp(0.25, 0.36, fraction))
	if fraction < 0.64:
		return Color("#fff4dc")
	if fraction < 0.75:
		return blend_day_color(Color("#fff4dc"), Color("#d98767"), inverse_lerp(0.64, 0.75, fraction))
	if fraction < 0.84:
		return blend_day_color(Color("#d98767"), Color("#30384f"), inverse_lerp(0.75, 0.84, fraction))
	return Color("#30384f")

func blend_day_color(from: Color, to: Color, amount: float) -> Color:
	var smooth_amount := smoothstep(0.0, 1.0, clampf(amount, 0.0, 1.0))
	return from.lerp(to, smooth_amount)

func prepare_portal_arrival() -> void:
	portal_arrival_pending = true
	# 抵达、重组和走出门洞期间保持锁定；这段时间不消耗两秒冷却。
	portal_reentry_locked = true
	portal_cooldown_remaining = 0.0

func consume_portal_arrival() -> bool:
	if not portal_arrival_pending:
		return false
	portal_arrival_pending = false
	return true

func start_portal_reentry_cooldown() -> void:
	# 只在角色完成抵达动画并走到安全落点后，才正式开始计算两秒。
	portal_reentry_locked = false
	portal_cooldown_remaining = PORTAL_REENTRY_COOLDOWN

func can_enter_portal() -> bool:
	return not portal_reentry_locked and portal_cooldown_remaining <= 0.0

func can_open(tag: StringName) -> bool:
	return tag.is_empty() or access_tags.has(tag) or access_tags.has(&"master_key")

func item_description(item: Dictionary) -> String:
	var kind := StringName(item.get("kind", &""))
	if MONSTER_PARTS.has(kind):
		var part: Dictionary = MONSTER_PARTS[kind]
		return "%s，可在国际赏金大楼兑换%d S币。" % [part.name, bounty_reward(part.monster_kind)]
	if ITEM_DESCRIPTIONS.has(kind):
		var description: String = ITEM_DESCRIPTIONS[kind]
		if kind == &"giant_burger" and int(item.get("servings", 2)) == 1:
			description += "\n已吃一次，还剩一次。"
		return description
	if kind == &"card":
		return "迷雾酒店的房间钥匙卡。\n持有后可以进入对应编号的房间。"
	return "一件放在背包里的物品。\n可以拖动它重新整理储物空间。"

func shop_products() -> Array[Dictionary]:
	var products: Array[Dictionary] = []
	for kind: StringName in SHOP_PRODUCTS:
		var product: Dictionary = SHOP_PRODUCTS[kind].duplicate(true)
		product["id"] = kind
		product["description"] = item_description({"kind": kind})
		products.append(product)
	return products

func buy_item(kind: StringName) -> bool:
	if not SHOP_PRODUCTS.has(kind):
		notice_requested.emit("没有这件商品")
		return false
	var product: Dictionary = SHOP_PRODUCTS[kind]
	var price: int = product.price
	if currency < price:
		notice_requested.emit("S币不足")
		return false
	if kind == &"ammo":
		currency -= price
		ammo += 1
		changed.emit()
		purchase_succeeded.emit(product.name)
		notice_requested.emit("购买了%s" % product.name)
		return true
	var placement := find_item_placement(product.cells)
	if placement.is_empty():
		notice_requested.emit("背包放不下这件物品")
		return false
	var item_id := StringName("shop_%s_%d" % [kind, next_shop_item_id])
	while items.any(func(item: Dictionary) -> bool: return item.id == item_id):
		next_shop_item_id += 1
		item_id = StringName("shop_%s_%d" % [kind, next_shop_item_id])
	var item := {"id": item_id, "kind": kind, "name": product.name,
		"origin": placement.origin, "cells": placement.cells, "rotation": placement.rotation}
	if kind == &"giant_burger":
		item["servings"] = 2
	# 余额和真实占格全部通过后才同时扣款、入包，不会买失败却扣钱。
	currency -= price
	items.append(item)
	next_shop_item_id += 1
	changed.emit()
	purchase_succeeded.emit(product.name)
	notice_requested.emit("购买了%s" % product.name)
	return true

func remaining_ammo_shots() -> int:
	return maxi(0, ammo * SHOTS_PER_AMMO_BOX - ammo_shots_used)

func consume_ammo_shots(shots: int) -> bool:
	if shots < 0 or remaining_ammo_shots() < shots:
		return false
	if shots == 0:
		return true
	var used := ammo_shots_used + shots
	ammo -= used / SHOTS_PER_AMMO_BOX
	ammo_shots_used = used % SHOTS_PER_AMMO_BOX
	changed.emit()
	return true

func find_item_placement(cells: Array) -> Dictionary:
	var blocked := occupied_cells()
	var rotated := cells.duplicate()
	for quarter_turn in 4:
		for y in INVENTORY_ROWS:
			for x in INVENTORY_COLUMNS:
				var origin := Vector2i(x, y)
				var fits := true
				for offset: Vector2i in rotated:
					var cell := origin + offset
					if cell.x >= INVENTORY_COLUMNS or cell.y >= INVENTORY_ROWS or blocked.has(cell):
						fits = false
						break
				if fits:
					return {"origin": origin, "cells": rotated.duplicate(), "rotation": quarter_turn * 90}
		var next_cells: Array[Vector2i] = []
		var minimum := Vector2i(99, 99)
		for offset: Vector2i in rotated:
			var next := Vector2i(-offset.y, offset.x)
			next_cells.append(next)
			minimum = minimum.min(next)
		for index in next_cells.size():
			next_cells[index] -= minimum
		rotated = next_cells
	return {}

func owned_room_number() -> int:
	for item in items:
		if item.kind == &"card" and item.has("access_tag"):
			return int(String(item.access_tag).trim_prefix("room_"))
	return 0

func buy_room(room_number: int, price: int) -> bool:
	var tag := StringName("room_%02d" % room_number)
	if not access_tags.is_empty():
		notice_requested.emit("每名玩家只能购买一张房卡")
		return false
	if access_tags.has(tag):
		notice_requested.emit("已经持有 %02d 号房卡" % room_number)
		return false
	if currency < price:
		notice_requested.emit("S币不足")
		return false
	var free_cell := find_free_single_cell()
	if free_cell.x < 0:
		notice_requested.emit("背包没有空位")
		return false
	currency -= price
	access_tags[tag] = true
	items.append({"id": StringName("card_%02d" % room_number), "name": "%02d号房卡" % room_number, "kind": &"card", "origin": free_cell, "cells": [Vector2i.ZERO], "access_tag": tag})
	notice_requested.emit("购买了 %02d 号房" % room_number)
	purchase_succeeded.emit("%02d号房卡" % room_number)
	changed.emit()
	return true

func consume_bread(item_id: StringName) -> bool:
	for index in items.size():
		if items[index].id == item_id and items[index].kind == &"bread":
			if not restore_food_hunger(2):
				return false
			items.remove_at(index)
			notice_requested.emit("吃下面包，饥饿恢复 2 点")
			changed.emit()
			return true
	return false

func consume_giant_burger(item_id: StringName) -> bool:
	for index in items.size():
		var item := items[index]
		if item.id != item_id or item.kind != &"giant_burger":
			continue
		if not restore_food_hunger(4):
			return false
		var servings := int(item.get("servings", 2)) - 1
		if servings > 0:
			items[index]["servings"] = servings
			items[index]["name"] = "还剩一半的超级无敌大汉堡"
			notice_requested.emit("吃掉一半汉堡，饥饿恢复 4 点")
		else:
			items.remove_at(index)
			notice_requested.emit("吃完超级无敌大汉堡，饥饿恢复 4 点")
		changed.emit()
		return true
	return false

func restore_food_hunger(amount: int) -> bool:
	if hunger >= MAX_HUNGER:
		notice_requested.emit("现在还不饿")
		return false
	# 只需还有空缺就允许吃，超过空缺的部分截到饱食度上限。
	hunger = mini(MAX_HUNGER, hunger + amount)
	return true

func consume_food(item_id: StringName) -> bool:
	for item in items:
		if item.id != item_id:
			continue
		if item.kind == &"bread":
			return consume_bread(item_id)
		if item.kind == &"giant_burger":
			return consume_giant_burger(item_id)
		return false
	return false

func take_damage(amount: int, cause: String = "受到致命伤害") -> void:
	if is_dead:
		return
	health = maxi(0, health - amount)
	notice_requested.emit("受到 %d 点伤害" % amount)
	changed.emit()
	if health == 0:
		request_death(cause)

func request_death(cause: String, fall_direction: float = 0.0) -> void:
	if is_dead or health > 0:
		return
	is_dead = true
	death_cause = cause.strip_edges() if not cause.strip_edges().is_empty() else "受到致命伤害"
	death_fall_direction = signf(fall_direction)
	death_requested.emit(death_cause)

func revive_at_hotel() -> void:
	# 保留 items 本身及其旋转、占格、食用次数，不重建初始背包。
	health = MAX_HEALTH
	is_dead = false
	death_cause = ""
	death_fall_direction = 0.0
	hunger_clock = 0.0
	damage_clock = 0.0
	heal_clock = 0.0
	portal_arrival_pending = false
	portal_reentry_locked = false
	portal_cooldown_remaining = PORTAL_REENTRY_COOLDOWN
	hotel_respawn_pending = true
	changed.emit()

func consume_hotel_respawn() -> bool:
	var pending := hotel_respawn_pending
	hotel_respawn_pending = false
	return pending

func occupied_cells(except_id: StringName = &"") -> Dictionary:
	var result := {}
	for item in items:
		if item.id == except_id:
			continue
		for offset in item.cells:
			result[item.origin + offset] = item.id
	return result

func move_item(item_id: StringName, target: Vector2i) -> bool:
	var blocked := occupied_cells(item_id)
	for item in items:
		if item.id != item_id:
			continue
		for offset in item.cells:
			var cell: Vector2i = target + offset
			if cell.x < 0 or cell.y < 0 or cell.x >= INVENTORY_COLUMNS or cell.y >= INVENTORY_ROWS or blocked.has(cell):
				return false
		item.origin = target
		changed.emit()
		return true
	return false

func rotate_item(item_id: StringName, direction: int = 1) -> bool:
	var blocked := occupied_cells(item_id)
	for item in items:
		if item.id != item_id:
			continue
		var rotated: Array[Vector2i] = []
		for offset in item.cells:
			rotated.append(Vector2i(-offset.y, offset.x) if direction > 0 else Vector2i(offset.y, -offset.x))
		var min_x := 99
		var min_y := 99
		for offset in rotated:
			min_x = mini(min_x, offset.x)
			min_y = mini(min_y, offset.y)
		for index in rotated.size():
			rotated[index] -= Vector2i(min_x, min_y)
		for offset in rotated:
			var cell: Vector2i = item.origin + offset
			if cell.x < 0 or cell.y < 0 or cell.x >= INVENTORY_COLUMNS or cell.y >= INVENTORY_ROWS or blocked.has(cell):
				return false
		item.cells = rotated
		item["rotation"] = int(item.get("rotation", 0)) + 90 * direction
		changed.emit()
		return true
	return false

func find_free_single_cell() -> Vector2i:
	var blocked := occupied_cells()
	for y in INVENTORY_ROWS:
		for x in INVENTORY_COLUMNS:
			var cell := Vector2i(x, y)
			if not blocked.has(cell):
				return cell
	return Vector2i(-1, -1)
