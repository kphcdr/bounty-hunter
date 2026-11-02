extends CanvasLayer

const PAGE_SCENE := preload("res://scenes/department_store_page.tscn")

var player: CharacterBody2D
var game_ui: Control
var counter_rect := Rect2()
var is_open := false
var page: DepartmentStorePage
var balance_label: Label
var status_label: Label
var purchase_buttons: Dictionary = {}

func _ready() -> void:
	layer = 30
	page = PAGE_SCENE.instantiate() as DepartmentStorePage
	page.preview_mode = false
	page.set_catalogue(GameState.shop_products())
	add_child(page)
	page.close_requested.connect(_finish_close_shop)
	page.hide()
	balance_label = Label.new()
	balance_label.position = Vector2(210, 30)
	balance_label.add_theme_font_size_override("font_size", 18)
	balance_label.add_theme_color_override("font_color", Color("#efd188"))
	balance_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.panel.add_child(balance_label)
	status_label = page.dialogue_label
	# 用运行时控件对接美术页面，不改商品卡、边框和柜台原素材。
	for index in page.cards.size():
		var card := page.cards[index]
		var product: Dictionary = page.catalogue[index]
		var price := Label.new()
		price.text = "%d S币" % int(product.price)
		price.add_theme_font_size_override("font_size", 14)
		price.add_theme_color_override("font_color", Color("#efd188"))
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(price)
		var buy := Button.new()
		buy.text = "购买"
		buy.add_theme_font_size_override("font_size", 15)
		buy.pressed.connect(_buy_product.bind(StringName(product.id)))
		card.add_child(buy)
		purchase_buttons[StringName(product.id)] = buy
		card.resized.connect(_layout_purchase_controls.bind(card, price, buy))
		_layout_purchase_controls(card, price, buy)
	GameState.changed.connect(_refresh_balance)
	GameState.notice_requested.connect(_show_purchase_notice)
	_refresh_balance()

func _layout_purchase_controls(card: Control, price: Label, buy: Button) -> void:
	price.position = Vector2(card.size.x - 156.0, 26.0)
	price.size = Vector2(64.0, 24.0)
	buy.position = Vector2(card.size.x - 86.0, 22.0)
	buy.size = Vector2(64.0, 30.0)
	card.name_label.size.x = price.position.x - card.name_label.position.x - 8.0

func open_shop() -> void:
	if not is_instance_valid(player) or player.global_position.distance_to(counter_rect.get_center()) > 80.0:
		return
	game_ui.close_panels()
	is_open = true
	_refresh_balance()
	page.open_page()
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

func close_shop() -> void:
	if is_open:
		page.close_page()

func _finish_close_shop() -> void:
	is_open = false
	page.hide()

func _input(event: InputEvent) -> void:
	if is_open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory")):
		close_shop()
		get_viewport().set_input_as_handled()

func _buy_product(kind: StringName) -> void:
	if is_open and not page.is_closing:
		if GameState.buy_item(kind):
			# buy_item 返回成功后再显示真实商品名，避免同步的普通购买通知覆盖感谢语。
			page.notify_purchase_succeeded(str(GameState.SHOP_PRODUCTS[kind]["name"]))

func _refresh_balance() -> void:
	balance_label.text = "%d S币" % GameState.currency

func _show_purchase_notice(message: String) -> void:
	if is_open and not page.is_closing:
		status_label.text = message
