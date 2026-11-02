extends Node

const PICKUP_DISTANCE := 42.0
var blocked_drops: Dictionary = {}

func _physics_process(_delta: float) -> void:
	var world := get_parent()
	if GameState.is_dead or get_tree().paused or world.portal_transfer_started:
		return
	if world.ui.inventory_open or world.ui.trade_open:
		return
	for monster_id: int in GameState.wilderness_drops.keys():
		var record: Dictionary = GameState.wilderness_drops[monster_id]
		if world.player.global_position.distance_to(Vector2(record.position)) > PICKUP_DISTANCE:
			blocked_drops.erase(monster_id)
			continue
		# 满包后不逐帧重复提示；整理出空格或走开再靠近时可以重试。
		if blocked_drops.has(monster_id) and GameState.find_free_single_cell().x < 0:
			continue
		if not GameState.collect_wilderness_drop(monster_id):
			blocked_drops[monster_id] = true
			continue
		blocked_drops.erase(monster_id)
		var sprite: Node = world.spawned_drops.get(monster_id)
		if is_instance_valid(sprite):
			sprite.queue_free()
		world.spawned_drops.erase(monster_id)
