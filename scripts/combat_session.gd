class_name CombatSession
extends RefCounted

const Weapons := preload("res://scripts/combat_weapon_rules.gd")
enum Side { PLAYER, ENEMY }
enum Outcome { ACTIVE, WON, LOST }

var allies: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var acting_side := Side.PLAYER
var outcome := Outcome.ACTIVE
var round_number := 0
var selected_weapons: Dictionary = {}
var selected_instances: Dictionary = {}
var remaining_weapons: Dictionary = {}
var rng := RandomNumberGenerator.new()
var ready := false
# 负数供独立规则模拟使用；真实战斗传入玩家当前剩余发数。
var ammo_remaining := -1

func _init() -> void:
	rng.randomize()

func setup(own_team: Array[Dictionary], enemy_team: Array[Dictionary], ammunition: int = -1) -> bool:
	# 每个战斗成员由外部提供真实血量与武器，不在规则层填造敌方属性。
	if not _valid_team(own_team) or not _valid_team(enemy_team):
		return false
	var ids := {}
	for member in own_team + enemy_team:
		if ids.has(str(member.id)):
			return false
		ids[str(member.id)] = true
	allies = own_team.duplicate(true)
	enemies = enemy_team.duplicate(true)
	ammo_remaining = ammunition
	for member in allies + enemies:
		member["health"] = clampi(int(member.health), 0, int(member.max_health))
		var weapon_instances: Array[StringName] = []
		for value in member.weapons:
			var kind := StringName(value)
			weapon_instances.append(kind)
		member["weapons"] = weapon_instances
	ready = true
	round_number = 0
	_refresh_outcome()
	if outcome == Outcome.ACTIVE:
		begin_round()
	return true

func _valid_team(team: Array[Dictionary]) -> bool:
	if team.is_empty():
		return false
	for member in team:
		if not member.has_all(["id", "health", "max_health", "weapons"]):
			return false
		if str(member.id).is_empty() or int(member.max_health) <= 0 or not member.weapons is Array:
			return false
		for kind in member.weapons:
			if not Weapons.DEFINITIONS.has(StringName(kind)):
				return false
	return true

func begin_round() -> bool:
	if not ready or outcome != Outcome.ACTIVE:
		return false
	# 同一回合尚有武器可用时不能提前重抽行动方，也不能刷新使用次数。
	if round_number > 0 and not round_complete():
		return false
	acting_side = Side.PLAYER if rng.randf() < 0.5 else Side.ENEMY
	round_number += 1
	remaining_weapons.clear()
	selected_weapons.clear()
	selected_instances.clear()
	for member in acting_team():
		if int(member.health) <= 0:
			continue
		var id := str(member.id)
		# 数组槽位代表实际的每一把武器；同类的两把也有不同槽位。
		remaining_weapons[id] = range(member.weapons.size())
		_select_next(id)
	return true

func acting_team() -> Array[Dictionary]:
	return allies if acting_side == Side.PLAYER else enemies

func opposing_team() -> Array[Dictionary]:
	return enemies if acting_side == Side.PLAYER else allies

func round_complete() -> bool:
	for available: Array in remaining_weapons.values():
		if not available.is_empty():
			return false
	return true

func _select_next(id: String) -> void:
	var available: Array = remaining_weapons.get(id, [])
	if id == "player" and ammo_remaining >= 0:
		var weapons: Array = find_member(id).weapons
		for index in available.duplicate():
			if Weapons.ammo_cost(StringName(weapons[index])) > ammo_remaining:
				available.erase(index)
	if available.is_empty():
		selected_weapons.erase(id)
		selected_instances.erase(id)
	else:
		var instance_index := int(available[rng.randi_range(0, available.size() - 1)])
		selected_instances[id] = instance_index
		selected_weapons[id] = find_member(id).weapons[instance_index]

func find_member(id: String) -> Dictionary:
	for member in allies + enemies:
		if str(member.id) == id:
			return member
	return {}

func attack(actor_id: String, target_id: String) -> Dictionary:
	if not ready or outcome != Outcome.ACTIVE or not selected_weapons.has(actor_id):
		return {}
	var actor := find_member(actor_id)
	if actor.is_empty() or int(actor.health) <= 0 or not acting_team().has(actor):
		return {}
	var kind := StringName(selected_weapons[actor_id])
	var targets: Array[Dictionary] = []
	if bool(Weapons.DEFINITIONS[kind].all_targets):
		for member in opposing_team():
			if int(member.health) > 0:
				targets.append(member)
	else:
		var target := find_member(target_id)
		if target.is_empty() or int(target.health) <= 0 or not opposing_team().has(target):
			return {}
		targets.append(target)
	var cost := Weapons.ammo_cost(kind) if actor_id == "player" else 0
	if ammo_remaining >= 0 and cost > ammo_remaining:
		_select_next(actor_id)
		return {}
	# 未命中也算使用一次；无效目标、非行动方或重复请求不消耗次数。
	remaining_weapons[actor_id].erase(selected_instances[actor_id])
	selected_weapons.erase(actor_id)
	selected_instances.erase(actor_id)
	var report := Weapons.roll(kind, rng)
	if ammo_remaining >= 0:
		ammo_remaining -= cost
	report["ammo_cost"] = cost
	report["actor_id"] = actor_id
	report["targets"] = []
	for target in targets:
		var before := int(target.health)
		target["health"] = maxi(0, before - int(report.damage))
		report.targets.append({"id": str(target.id), "damage": before - int(target.health), "health": int(target.health)})
	_select_next(actor_id)
	_refresh_outcome()
	return report

func _refresh_outcome() -> void:
	var own_alive := false
	var enemy_alive := false
	for member in allies:
		own_alive = own_alive or int(member.health) > 0
	for member in enemies:
		enemy_alive = enemy_alive or int(member.health) > 0
	outcome = Outcome.LOST if not own_alive else (Outcome.WON if not enemy_alive else Outcome.ACTIVE)
