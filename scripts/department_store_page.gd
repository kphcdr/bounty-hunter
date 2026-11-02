class_name DepartmentStorePage
extends Control

signal close_requested

const PANEL_ART := preload("res://scripts/department_store_panel_art.gd")
const CARD_SCRIPT := preload("res://scripts/department_store_product_card.gd")
const FRAME := preload("res://assets/ui/department_store/purchase-panel-frame-v1.png")
const PREVIEW_BACKGROUND := preload("res://assets/environment/mist-city-dense-background-v3.png")
const DESIGN_SIZE := Vector2(1040, 600)
const GOODS_RECT := Rect2(32, 70, 976, 266)
const FAREWELL_SECONDS := 0.9

@export var preview_mode := false
var catalogue: Array[Dictionary] = []
var panel: DepartmentStorePanelArt
var scroll: ScrollContainer
var grid: GridContainer
var cards: Array[DepartmentStoreProductCard] = []
var dialogue_slot: Control
var dialogue_label: Label
var is_closing := false
var _open_generation := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ui_theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	ui_theme.default_font = font
	theme = ui_theme
	if preview_mode:
		var background := TextureRect.new()
		background.texture = PREVIEW_BACKGROUND
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_SCALE
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(background)
	panel = PANEL_ART.new()
	panel.name = "PurchasePanel"
	add_child(panel)
	var frame := NinePatchRect.new()
	frame.name = "PanelBorder"
	frame.texture = FRAME
	frame.size = DESIGN_SIZE
	frame.patch_margin_left = 36
	frame.patch_margin_right = 36
	frame.patch_margin_top = 36
	frame.patch_margin_bottom = 36
	frame.draw_center = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(frame)
	var title := Label.new()
	title.name = "PageTitle"
	title.text = "百货大楼"
	title.position = Vector2(38, 27)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#f2dfb9"))
	panel.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.tooltip_text = "关闭"
	close.position = Vector2(970, 28)
	close.size = Vector2(32, 30)
	close.add_theme_font_size_override("font_size", 23)
	close.pressed.connect(close_page)
	panel.add_child(close)
	scroll = ScrollContainer.new()
	scroll.name = "ProductList"
	scroll.position = GOODS_RECT.position
	scroll.size = GOODS_RECT.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = true
	panel.add_child(scroll)
	grid = GridContainer.new()
	grid.name = "ReusableProductCards"
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	dialogue_slot = Control.new()
	dialogue_slot.name = "DialogueContent"
	dialogue_slot.position = DepartmentStorePanelArt.DIALOGUE_RECT.position + Vector2(22, 18)
	dialogue_slot.size = DepartmentStorePanelArt.DIALOGUE_RECT.size - Vector2(44, 36)
	dialogue_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(dialogue_slot)
	dialogue_label = Label.new()
	dialogue_label.name = "SalespersonDialogue"
	dialogue_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialogue_label.add_theme_font_size_override("font_size", 20)
	dialogue_label.add_theme_color_override("font_color", Color("#24202b"))
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_slot.add_child(dialogue_label)
	resized.connect(_layout)
	_layout()
	if preview_mode and catalogue.is_empty():
		var blank_catalogue: Array[Dictionary] = [{}, {}, {}, {}]
		set_catalogue(blank_catalogue)
	else:
		_rebuild_catalogue()
	if visible:
		open_page()

func _layout() -> void:
	if not is_instance_valid(panel):
		return
	var factor := minf(1.0, minf(maxf(1.0, size.x - 32.0) / DESIGN_SIZE.x, maxf(1.0, size.y - 32.0) / DESIGN_SIZE.y))
	panel.scale = Vector2.ONE * factor
	panel.position = (size - DESIGN_SIZE * factor) * 0.5

func set_catalogue(products: Array[Dictionary]) -> void:
	catalogue = products.duplicate()
	if is_node_ready():
		_rebuild_catalogue()

func _rebuild_catalogue() -> void:
	for card in cards:
		grid.remove_child(card)
		card.queue_free()
	cards.clear()
	for product in catalogue:
		var card := CARD_SCRIPT.new() as DepartmentStoreProductCard
		card.set_product(product)
		grid.add_child(card)
		cards.append(card)
	scroll.scroll_vertical = 0

func open_page() -> void:
	_open_generation += 1
	is_closing = false
	show()
	set_dialogue("欢迎光临")

func set_dialogue(text: String) -> void:
	dialogue_label.text = text

func notify_purchase_succeeded(item_name: String) -> void:
	if not visible or is_closing or item_name.strip_edges().is_empty():
		return
	set_dialogue("谢谢你购买了我们的%s商品" % item_name)

func close_page() -> void:
	if not visible or is_closing:
		return
	is_closing = true
	set_dialogue("谢谢惠顾")
	var generation := _open_generation
	await get_tree().create_timer(FAREWELL_SECONDS).timeout
	if generation != _open_generation or not is_closing:
		return
	is_closing = false
	hide()
	close_requested.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_page()
		get_viewport().set_input_as_handled()
