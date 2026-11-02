extends SceneTree

var failures := 0
var purchase_count := 0
var state: Node

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func fill_except(free: Array[Vector2i]) -> void:
	state.items.clear()
	for y in state.INVENTORY_ROWS:
		for x in state.INVENTORY_COLUMNS:
			var cell := Vector2i(x, y)
			if not free.has(cell):
				state.items.append({"id": StringName("fixture_%d_%d" % [x, y]), "kind": &"fixture", "origin": cell, "cells": [Vector2i.ZERO]})

func food(kind: StringName, servings := 2) -> Dictionary:
	return {"id": &"food", "kind": kind, "name": "测试食物", "origin": Vector2i.ZERO,
		"cells": [Vector2i.ZERO], "rotation": 0, "servings": servings}

func click(control: Control) -> void:
	var point := control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame

func double_click_food(ui: Control, item: Dictionary) -> void:
	var event := InputEventMouseButton.new()
	event.position = ui.inventory_origin() + Vector2(item.origin) * ui.INVENTORY_CELL_SIZE + Vector2(20, 20)
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.double_click = true
	ui._unhandled_input(event)

func run_checks() -> void:
	state = root.get_node("GameState")
	state.set_process(false)
	var initial_items: Array = state.items.duplicate(true)
	state.purchase_succeeded.connect(func(_name: String) -> void: purchase_count += 1)
	var prices := {&"dagger": 10, &"bread": 3, &"giant_burger": 6, &"gun": 10, &"ammo": 1,
		&"earthquake_staff": 25, &"machine_gun": 30, &"gatling": 50}
	for kind: StringName in prices:
		state.items.clear()
		state.currency = 100
		var ammo_before: int = state.ammo
		check(state.buy_item(kind), "每种商品都可以购买: %s" % kind)
		check(state.currency == 100 - prices[kind], "商品价格正确: %s" % kind)
		if kind == &"ammo":
			check(state.ammo == ammo_before + 1 and state.items.is_empty(), "子弹购买一盒且不占背包格")
		else:
			check(state.items.size() == 1 and state.items[0].kind == kind, "背包实际物品种类正确且只发一件")
		if kind == &"giant_burger":
			check(state.items[0].servings == 2 and state.items[0].cells.size() == 4, "新汉堡是完整两份并占四格")
	state.items.clear()
	state.currency = 0
	var count_before := purchase_count
	check(not state.buy_item(&"dagger") and state.currency == 0 and state.items.is_empty(), "余额不足不扣款、不发物品")
	check(purchase_count == count_before, "购买失败不触发成功音效信号")
	state.currency = 100
	fill_except([])
	check(not state.buy_item(&"gun") and state.currency == 100 and state.items.size() == 24, "背包满时不扣钱")
	check(state.buy_item(&"ammo") and state.currency == 99 and state.items.size() == 24, "背包满时仍可购买不占格子的子弹")
	state.currency = 100
	fill_except([Vector2i(0, 1), Vector2i(1, 0)])
	check(not state.buy_item(&"bread") and state.currency == 100, "两格分散空位放不下面包时不扣钱")
	check(state.buy_item(&"dagger") and state.occupied_cells().size() == 24, "斜向空位能正确放入匕首")
	fill_except([Vector2i(0, 0), Vector2i(0, 1)])
	check(state.buy_item(&"bread") and state.items.back().rotation == 90, "仅竖向空位时能旋转后入包")
	state.items.clear()
	state.currency = 100
	check(state.buy_item(&"gun") and state.buy_item(&"gun"), "允许购买两把实际武器")
	check(state.items[0].id != state.items[1].id, "重复商品有独立ID")
	var rules := load("res://scripts/combat_weapon_rules.gd")
	check(rules.inventory_weapons(state.items) == [&"gun", &"gun"], "买到的手枪计入真实战斗武器把数")
	for kind: StringName in [&"bread", &"giant_burger"]:
		state.items.clear()
		state.items.append(food(kind))
		state.hunger = state.MAX_HUNGER
		var before: Array = state.items.duplicate(true)
		check(not state.consume_food(&"food") and state.items == before, "满饱食度不消耗食物或次数: %s" % kind)
		state.hunger = state.MAX_HUNGER - 1
		check(state.consume_food(&"food") and state.hunger == state.MAX_HUNGER, "只差一点也允许吃，恢复量截到上限: %s" % kind)
		if kind == &"giant_burger":
			check(state.items[0].servings == 1, "超量恢复仍正确消耗第一份汉堡")
			check(not state.consume_food(&"food") and state.items[0].servings == 1, "吃满后不能继续吃第二份")
			state.hunger -= 1
			check(state.consume_food(&"food") and state.items.is_empty() and state.hunger == state.MAX_HUNGER, "第二份消耗后释放物品且不超上限")
	state.items.assign(initial_items)
	state.currency = 100
	state.hunger = state.MAX_HUNGER
	var city: Node2D = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	city.get_node("Music").stop()
	await process_frame
	await process_frame
	var shop: CanvasLayer = city.shop
	shop.open_shop()
	check(not shop.is_open, "离售货员太远时不能开商店")
	city.player.global_position = city.STORE_COUNTER_RECT.get_center() + Vector2(0, 40)
	shop.open_shop()
	await process_frame
	await process_frame
	check(shop.is_open and shop.page.visible and not city.player.is_physics_processing(), "柜台附近打开真实页面并暂停移动")
	check(shop.page.cards.size() == 8 and shop.purchase_buttons.has(&"ammo"), "八件商品含新武器和子弹共用现有美术页面")
	if OS.has_environment("BOUNTY_SHOP_SCREENSHOT"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BOUNTY_SHOP_SCREENSHOT"))
	for index in shop.page.cards.size():
		var card: Control = shop.page.cards[index]
		var kind := StringName(card.product_id)
		check(card.description == state.item_description({"kind": kind}), "商店和背包简介一致")
		check(shop.page.catalogue[index].price == prices[kind], "页面价格正确")
	count_before = state.items.size()
	await click(shop.purchase_buttons[&"gun"])
	check(state.currency == 90 and state.items.size() == count_before + 1 and state.items.back().kind == &"gun", "点击真实购买按钮完成扣款及入包")
	check(not city.ui.inventory_audio.playing and city.ui.purchase_audio.playing, "购买只播放成功音效，不播放翻找声")
	check(shop.balance_label.text == "90 S币", "余额立即刷新")
	check(shop.status_label.text == "谢谢你购买了我们的手枪商品", "复用售货页面的购买感谢对白")
	var ammo_before: int = state.ammo
	shop.page.scroll.ensure_control_visible(shop.purchase_buttons[&"ammo"])
	await process_frame
	await process_frame
	await click(shop.purchase_buttons[&"ammo"])
	check(state.currency == 89 and state.ammo == ammo_before + 1 and state.items.size() == count_before + 1, "真实子弹按钮扣1币加一盒，不加入背包")
	check(shop.status_label.text == "谢谢你购买了我们的子弹商品" and shop.balance_label.text == "89 S币", "子弹购买同步显示余额和真实感谢语")
	shop.close_shop()
	check(shop.status_label.text == "谢谢惠顾", "关闭时保留原页面告别对白")
	for _frame in 90:
		if not shop.is_open:
			break
		await physics_frame
		await process_frame
	check(not shop.is_open and not shop.page.visible, "告别后关闭商店并解除移动锁")
	city.ui.toggle_inventory()
	var bread: Dictionary = state.items[1]
	city.ui.eat_audio.stop()
	double_click_food(city.ui, bread)
	check(state.hunger == state.MAX_HUNGER and state.items.has(bread), "真实背包双击满饱食度不消耗")
	check(not city.ui.eat_audio.playing and city.ui.dragged_item.is_empty(), "满饱食度双击不播放吃东西声，也不进入拖拽")
	state.hunger -= 1
	double_click_food(city.ui, bread)
	check(state.hunger == state.MAX_HUNGER and not state.items.has(bread), "真实背包双击差一点时消耗并只补至满")
	check(city.ui.eat_audio.playing, "成功食用才播放食用音效")
	for audio in [city.ui.eat_audio, city.ui.purchase_audio, city.ui.select_audio, city.ui.inventory_audio, city.player.footstep_audio]:
		audio.stop()
	for _frame in 12:
		await physics_frame
		await process_frame
	city.queue_free()
	await process_frame
	await process_frame
	print("RESULT: shop and food failures=", failures)
	quit(1 if failures > 0 else 0)
