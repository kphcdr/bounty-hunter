extends SceneTree

const Art := preload("res://scripts/combat_weapon_art.gd")
const Rules := preload("res://scripts/combat_weapon_rules.gd")
const SHAPES := {
	&"gun": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)],
	&"earthquake_staff": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	&"machine_gun": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)],
	&"gatling": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
}
const PRICES := {&"gun": 10, &"earthquake_staff": 25, &"machine_gun": 30, &"gatling": 50}
var failures := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func fill_except(state: Node, free: Array) -> void:
	state.items.clear()
	for y in state.INVENTORY_ROWS:
		for x in state.INVENTORY_COLUMNS:
			var cell := Vector2i(x, y)
			if not free.has(cell):
				state.items.append({"id": StringName("block_%d_%d" % [x, y]), "kind": &"fixture", "origin": cell, "cells": [Vector2i.ZERO]})

func click(control: Control) -> void:
	# 先等滚动容器的焦点跟随完成，避免按下后滚动把按钮移出释放位置。
	control.grab_focus()
	await process_frame
	await process_frame
	var point := control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	await process_frame
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame

func run_checks() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	var blockers := {&"gun": Vector2i(0, 1), &"earthquake_staff": Vector2i(1, 0),
		&"machine_gun": Vector2i(1, 1), &"gatling": Vector2i(0, 2)}
	for kind: StringName in SHAPES:
		state.items.clear()
		state.currency = PRICES[kind]
		check(state.buy_item(kind), "可用真实价格购买武器: %s" % kind)
		var item: Dictionary = state.items[0]
		check(state.currency == 0 and item.cells == SHAPES[kind] and item.origin == Vector2i.ZERO, "默认占格与价格正确: %s" % kind)
		check(state.SHOP_PRODUCTS[kind].icon == Art.texture_for(kind), "商店与背包、战斗使用同一个正式图标: %s" % kind)
		check(Rules.inventory_weapons(state.items) == [kind], "买到的武器进入正式战斗武器列表: %s" % kind)
		state.items.append({"id": &"blocker", "kind": &"fixture", "origin": blockers[kind], "cells": [Vector2i.ZERO]})
		check(state.occupied_cells().size() == SHAPES[kind].size() + 1, "空缺格可放物品，不按外接矩形额外占格: %s" % kind)
		var before: Array = item.cells.duplicate()
		check(not state.rotate_item(item.id) and item.cells == before and item.rotation == 0, "旋转碰到其他物品时完整拒绝，不破坏原占格: %s" % kind)
		state.items.pop_back()
		for turn in 4:
			check(state.rotate_item(item.id), "空背包允许正常旋转: %s" % kind)
		check(item.cells == before and item.rotation == 360, "旋转四次恢复原形且格数不变: %s" % kind)
		check(not state.move_item(item.id, Vector2i(5, 3)) and item.origin == Vector2i.ZERO, "拖到边界外不会丢失或越界: %s" % kind)
		fill_except(state, [Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0), Vector2i(0, 2), Vector2i(2, 2), Vector2i(4, 2)])
		state.currency = PRICES[kind]
		check(not state.buy_item(kind) and state.currency == PRICES[kind] and state.items.size() == 18, "空格数足够但形状不合时不扣钱: %s" % kind)
	fill_except(state, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)])
	state.currency = 25
	check(state.buy_item(&"earthquake_staff") and state.items.back().rotation == 90, "只有横排三格时法杖自动旋转入包")
	fill_except(state, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)])
	state.currency = 50
	check(state.buy_item(&"gatling") and state.items.back().rotation == 90, "加特林也能自动旋转为两列三行入包")
	state.items.clear()
	state.currency = 100
	var city: Node2D = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	city.get_node("Music").stop()
	city.player.global_position = city.STORE_COUNTER_RECT.get_center() + Vector2(0, 40)
	city.shop.open_shop()
	await process_frame
	await process_frame
	check(city.shop.page.cards.size() == 8, "真实商店展示八件商品")
	for kind: StringName in [&"earthquake_staff", &"machine_gun", &"gatling"]:
		state.items.clear()
		state.currency = 100
		city.shop.page.scroll.ensure_control_visible(city.shop.purchase_buttons[kind])
		await process_frame
		await process_frame
		await click(city.shop.purchase_buttons[kind])
		check(state.currency == 100 - PRICES[kind] and state.items.size() == 1 and state.items[0].kind == kind, "滚动页面后点击真实新武器购买按钮完成入包: %s" % kind)
		check(city.shop.status_label.text == "谢谢你购买了我们的%s商品" % state.SHOP_PRODUCTS[kind].name, "购买新武器显示正确商品名: %s" % kind)
	city.shop.page.hide()
	city.shop.is_open = false
	state.items.clear()
	state.currency = 200
	for kind: StringName in SHAPES:
		check(state.buy_item(kind), "四种武器可同时放进背包: %s" % kind)
	city.ui.toggle_inventory()
	await process_frame
	if OS.has_environment("BOUNTY_WEAPON_INVENTORY_SCREENSHOT"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BOUNTY_WEAPON_INVENTORY_SCREENSHOT"))
	for audio in city.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
	city.queue_free()
	for frame in 12:
		await physics_frame
	await process_frame
	print("RESULT: weapon inventory failures=", failures)
	quit(1 if failures > 0 else 0)
