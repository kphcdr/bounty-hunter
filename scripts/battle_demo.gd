extends Node

# 独立试玩入口；正式游戏主场景、初始背包和正常刷怪流程保持原有配置。
func _ready() -> void:
	var monster_id := GameState.next_monster_id
	GameState.next_monster_id += 1
	GameState.wilderness_monsters[monster_id] = {
		"id": monster_id,
		"kind": &"yanren",
		"position": Vector2(330, 598),
		"health": 15,
	}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	add_child(world)
	var combat := world.get_node("WildernessCombat")
	combat.begin_encounter(world.spawned_monsters[monster_id])
