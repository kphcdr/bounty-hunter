extends Node

signal changed
signal notice_requested(text: String)
signal purchase_succeeded(item_name: String)

const MAX_HEALTH := 10
const MAX_HUNGER := 9
const INVENTORY_COLUMNS := 6
const INVENTORY_ROWS := 4
const PORTAL_REENTRY_COOLDOWN := 2.0
const DAY_CYCLE_SECONDS := 720.0
const DAY_START_FRACTION := 0.235

var health := MAX_HEALTH
var hunger := MAX_HUNGER
var currency := 100
var ammo := 3
var hunger_clock := 0.0
var damage_clock := 0.0
var heal_clock := 0.0
var access_tags: Dictionary = {}
var portal_cooldown_remaining := 0.0
var portal_arrival_pending := false
var portal_reentry_locked := false
var day_cycle_time := DAY_CYCLE_SECONDS * DAY_START_FRACTION

func _ready() -> void:
	# 仅供自动截图验收指定时刻；正常游戏始终从日出前开始并连续计时。
	if OS.has_environment("BOUNTY_DAY_FRACTION"):
		day_cycle_time = DAY_CYCLE_SECONDS * clampf(OS.get_environment("BOUNTY_DAY_FRACTION").to_float(), 0.0, 0.9999)

# cells 是相对 origin 的真实占格；匕首只占左下和右上，不占另外两格。
var items: Array[Dictionary] = [
	{"id": &"dagger", "name": "匕首", "kind": &"dagger", "origin": Vector2i(0, 0), "cells": [Vector2i(0, 1), Vector2i(1, 0)], "rotation": 0},
	{"id": &"bread_1", "name": "面包", "kind": &"bread", "origin": Vector2i(2, 0), "cells": [Vector2i(0, 0), Vector2i(1, 0)], "rotation": 0},
	{"id": &"giant_burger_1", "name": "超级无敌大汉堡", "kind": &"giant_burger", "origin": Vector2i(4, 0), "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "rotation": 0, "servings": 2},
]

func _process(delta: float) -> void:
	portal_cooldown_remaining = maxf(0.0, portal_cooldown_remaining - delta)
	day_cycle_time = fmod(day_cycle_time + delta, DAY_CYCLE_SECONDS)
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
			if hunger >= MAX_HUNGER:
				notice_requested.emit("现在还不饿")
				return false
			items.remove_at(index)
			hunger = mini(MAX_HUNGER, hunger + 2)
			notice_requested.emit("吃下面包，饥饿恢复 2 点")
			changed.emit()
			return true
	return false

func consume_giant_burger(item_id: StringName) -> bool:
	for index in items.size():
		var item := items[index]
		if item.id != item_id or item.kind != &"giant_burger":
			continue
		if hunger >= MAX_HUNGER:
			notice_requested.emit("现在还不饿")
			return false
		var servings := int(item.get("servings", 2)) - 1
		hunger = mini(MAX_HUNGER, hunger + 4)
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

func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	notice_requested.emit("受到 %d 点伤害" % amount)
	changed.emit()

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
