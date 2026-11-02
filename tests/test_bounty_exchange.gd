extends SceneTree

var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func close_world(world: Node) -> void:
	for audio in world.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	world.queue_free()
	await process_frame
	await process_frame

func press_f(city: Node2D) -> void:
	Input.action_press("interact")
	city._process(1.0 / 60.0)
	Input.action_release("interact")

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	var initial_items: Array = state.items.duplicate(true)
	check(state.bounty_reward(&"yanren") == 10 and state.bounty_reward(&"slime") == 3, "公示栏与兑换统一使用爪子10、晶球3 S币")
	state.wilderness_monsters.clear()
	state.wilderness_drops.clear()
	state.wilderness_drops[501] = {"id": 501, "kind": &"yanren", "position": Vector2(800, 598)}
	state.wilderness_drops[502] = {"id": 502, "kind": &"slime", "position": Vector2(850, 598)}
	var world: Node2D = load("res://scenes/wilderness.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.get_node("Music").stop()
	world.set_process(false)
	world.player.set_physics_process(false)
	world.get_node("WildernessCombat").set_physics_process(false)
	check(world.get_node("WildernessCombat").get_script() != null, "野区战斗脚本正常加载，可承接怪物死亡掉落")
	var pickup := world.get_node("BountyLootPickup")
	pickup.set_physics_process(false)
	world.player.global_position = Vector2(800, 598)
	state.items.clear()
	for y in state.INVENTORY_ROWS:
		for x in state.INVENTORY_COLUMNS:
			state.items.append({"id": StringName("occupied_%d_%d" % [x, y]), "kind": &"fixture", "origin": Vector2i(x, y), "cells": [Vector2i.ZERO]})
	pickup._physics_process(1.0 / 60.0)
	check(state.wilderness_drops.has(501) and world.spawned_drops.has(501) and state.items.size() == 24, "满包拾取失败时掉落物仍留在原地")
	state.items.assign(initial_items)
	pickup._physics_process(1.0 / 60.0)
	check(not state.wilderness_drops.has(501) and not world.spawned_drops.has(501), "整理出空位后可重新拾取，并移除世界记录与图标")
	check(state.items.back().kind == &"yanren_claw" and state.items.back().cells == [Vector2i.ZERO], "爪子以一格真实物品放入背包")
	check(state.wilderness_drops.has(502), "远处晶球不会隔空拾取")
	world.player.global_position = Vector2(850, 598)
	pickup._physics_process(1.0 / 60.0)
	check(state.items.back().kind == &"slime_crystal_orb" and state.wilderness_drops.is_empty(), "第二版晶球也可拾取入包")
	pickup._physics_process(1.0 / 60.0)
	check(state.items.size() == initial_items.size() + 2 and not state.collect_wilderness_drop(501), "已拾取的掉落物不会重复发放")
	check(state.item_description(state.items.back()).contains("3 S币"), "背包简介显示真实兑换金额")
	await close_world(world)
	var city: Node2D = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	city.get_node("Music").stop()
	city.set_process(false)
	city.player.set_physics_process(false)
	var counter: Rect2 = city.BOUNTY_EXCHANGE_COUNTER_RECT
	city.player.global_position = Vector2(counter.get_center().x, counter.end.y)
	city.update_bounty_exchange_prompt()
	check(city.can_exchange_at_bounty_counter() and city.bounty_exchange_prompt.visible, "脚下与柜台底边同高时正确进入图片范围")
	check(city.bounty_exchange_prompt.text == "按F键可以兑换", "提示文字与用户指定内容完全一致")
	var head: Vector2 = city.player.get_global_transform_with_canvas() * Vector2(0, -62)
	var hint: Rect2 = city.bounty_exchange_prompt.get_global_rect()
	check(absf(hint.get_center().x - head.x) < 1.0 and hint.end.y < head.y, "提示居中显示在玩家头顶上方")
	city.player.global_position.y = city.BOUNTY_FLOOR_LEVELS[1]
	city.update_bounty_exchange_prompt()
	check(not city.bounty_exchange_prompt.visible, "上层楼板同一横坐标不会触发柜台提示")
	city.player.global_position = Vector2(counter.end.x + 1, counter.end.y)
	city.update_bounty_exchange_prompt()
	press_f(city)
	check(not city.bounty_exchange_prompt.visible and state.currency == 100, "离开图片范围后提示消失，按F不会远程兑换")
	city.player.global_position = Vector2(counter.get_center().x, counter.end.y)
	city.ui.selected_item = state.items.back().id
	city.ui.toggle_inventory()
	await process_frame
	city.update_bounty_exchange_prompt()
	press_f(city)
	check(not city.bounty_exchange_prompt.visible and state.currency == 100, "背包打开时不显示或触发兑换")
	city.ui.toggle_inventory()
	city.portal_transfer_started = true
	city.update_bounty_exchange_prompt()
	check(not city.bounty_exchange_prompt.visible, "传送过程中不显示兑换提示")
	city.portal_transfer_started = false
	city.update_bounty_exchange_prompt()
	press_f(city)
	check(state.currency == 113 and state.items == initial_items, "按F上交两种掉落物，获得13 S币并完整保留原武器和食物")
	press_f(city)
	check(state.currency == 113 and state.items == initial_items, "空背包或重复按F不能重复领取赏金")
	await close_world(city)
	for frame in 12:
		await physics_frame
	print("RESULT: bounty exchange failures=", failures)
	quit(1 if failures > 0 else 0)
