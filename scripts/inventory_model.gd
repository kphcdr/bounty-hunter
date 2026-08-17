class_name InventoryModel
extends RefCounted

const COLUMNS := 4
const ROWS := 3

# 匕首固定占左下 + 右上，刀尖朝右上。
const DAGGER_CELLS: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 0)]

var dagger_origin := Vector2i(0, 0)
var room_cards: Array[StringName] = []

func occupied_dagger_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for offset in DAGGER_CELLS:
		result.append(dagger_origin + offset)
	return result

func add_room_card(access_tag: StringName) -> void:
	if not room_cards.has(access_tag):
		room_cards.append(access_tag)

