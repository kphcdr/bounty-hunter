class_name CombatWeaponRules
extends RefCounted

# 按每枚子弹独立判定，供规则结算和战斗中的逐发反馈共用。
const DEFINITIONS := {
	&"dagger": {"name": "匕首", "shots": 1, "chance": 0.5, "damage": 5, "minimum_hits": 0, "all_targets": false},
	&"gun": {"name": "手枪", "shots": 1, "chance": 1.0, "damage": 2, "minimum_hits": 1, "all_targets": false},
	&"machine_gun": {"name": "机关枪", "shots": 6, "chance": 1.0 / 6.0, "damage": 2, "minimum_hits": 1, "all_targets": false},
	&"gatling": {"name": "加特林", "shots": 12, "chance": 1.0 / 12.0, "damage": 2, "minimum_hits": 1, "all_targets": false},
	&"earthquake_staff": {"name": "地震法杖", "shots": 1, "chance": 1.0, "damage": 3, "minimum_hits": 1, "all_targets": true},
	&"claw": {"name": "爪子", "shots": 1, "chance": 1.0, "damage": 2, "minimum_hits": 1, "all_targets": false},
	&"slime_bump": {"name": "撞击", "shots": 1, "chance": 1.0, "damage": 1, "minimum_hits": 1, "all_targets": false},
}

static func ammo_cost(kind: StringName) -> int:
	if kind in [&"gun", &"machine_gun", &"gatling"]:
		return int(DEFINITIONS[kind].shots)
	return 0

static func inventory_weapons(items: Array[Dictionary]) -> Array[StringName]:
	var kinds: Array[StringName] = []
	for item in items:
		var kind := StringName(item.get("weapon_kind", item.get("kind", &"")))
		if kind not in [&"claw", &"slime_bump"] and DEFINITIONS.has(kind):
			kinds.append(kind)
	return kinds

static func roll(kind: StringName, rng: RandomNumberGenerator) -> Dictionary:
	if not DEFINITIONS.has(kind):
		return {}
	var definition: Dictionary = DEFINITIONS[kind]
	var hits := 0
	var hit_sequence: Array[bool] = []
	for _shot in int(definition.shots):
		var hit := rng.randf() < float(definition.chance)
		hit_sequence.append(hit)
		if hit:
			hits += 1
	# 每颗独立判定；全部落空时补到保底一颗，不重新抽整轮。
	while hits < int(definition.minimum_hits):
		var missed: Array[int] = []
		for index in hit_sequence.size():
			if not hit_sequence[index]:
				missed.append(index)
		if missed.is_empty():
			break
		hit_sequence[missed[rng.randi_range(0, missed.size() - 1)]] = true
		hits += 1
	return {"kind": kind, "hits": hits, "shots": int(definition.shots), "damage": hits * int(definition.damage),
		"all_targets": bool(definition.all_targets), "hit_sequence": hit_sequence}
