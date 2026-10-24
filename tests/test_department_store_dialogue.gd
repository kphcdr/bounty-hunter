extends SceneTree

class PreviewUI extends Control:
	func close_panels() -> void:
		pass

var failures := 0
var close_count := 0

func _initialize() -> void:
	run_checks.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func run_checks() -> void:
	var state := root.get_node("GameState")
	var initial_items: Array = state.items.duplicate(true)
	var initial_currency: int = state.currency
	var player := CharacterBody2D.new()
	player.position = Vector2(10, 10)
	root.add_child(player)
	var ui := PreviewUI.new()
	root.add_child(ui)
	var shop := load("res://scripts/department_store_shop.gd").new() as CanvasLayer
	shop.player = player
	shop.game_ui = ui
	shop.counter_rect = Rect2(0, 0, 20, 20)
	root.add_child(shop)
	await process_frame
	shop.page.close_requested.connect(func() -> void: close_count += 1)
	shop.open_shop()
	check(shop.status_label == shop.page.dialogue_label, "真实商店与预览使用同一个对白节点，文字不会重叠")
	check(shop.page.dialogue_label.text == "欢迎光临", "打开商店显示欢迎光临")
	state.items.clear()
	state.currency = 100
	shop._buy_product(&"bread")
	check(shop.page.dialogue_label.text == "谢谢你购买了我们的面包商品", "真实购买面包后替换为实际商品名")
	check(state.items.size() == 1 and state.items[0].kind == &"bread", "感谢语只在实际购买成功后出现")
	shop._buy_product(&"gun")
	var gun_name := str(state.SHOP_PRODUCTS[&"gun"]["name"])
	check(shop.page.dialogue_label.text == "谢谢你购买了我们的%s商品" % gun_name, "其他商品使用商品数据中的名字")
	state.currency = 0
	var item_count: int = state.items.size()
	shop._buy_product(&"bread")
	check(shop.page.dialogue_label.text == "S币不足" and state.items.size() == item_count, "购买失败保留错误提示，不误显示感谢语")
	shop.close_shop()
	shop.close_shop()
	check(shop.page.visible and shop.is_open and shop.page.is_closing, "离开时先保留页面，防止感谢语瞬间消失")
	check(shop.page.dialogue_label.text == "谢谢惠顾", "离开显示谢谢惠顾")
	state.notice_requested.emit("其它通知")
	check(shop.page.dialogue_label.text == "谢谢惠顾", "告别期间其它通知不会覆盖告别语")
	state.currency = 100
	shop._buy_product(&"bread")
	check(state.items.size() == item_count, "告别期间不会继续购买")
	shop.open_shop()
	await create_timer(DepartmentStorePage.FAREWELL_SECONDS + 0.1).timeout
	check(shop.page.visible and shop.is_open and not shop.page.is_closing, "重新打开会取消上一次延迟关闭")
	check(shop.page.dialogue_label.text == "欢迎光临" and close_count == 0, "重新打开恢复问候，不发出过期关闭事件")
	shop.close_shop()
	await create_timer(DepartmentStorePage.FAREWELL_SECONDS + 0.1).timeout
	check(not shop.page.visible and not shop.is_open and close_count == 1, "告别结束才关闭一次商店")
	state.items.assign(initial_items)
	state.currency = initial_currency
	shop.free()
	ui.free()
	player.free()
	print("RESULT: salesperson dialogue failures=", failures)
	quit(1 if failures > 0 else 0)
