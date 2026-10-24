class_name DepartmentStoreProductCard
extends Control

const FRAME := preload("res://assets/ui/department_store/product-card-frame-v1.png")
const NAME_SIZE := 22
const DESCRIPTION_SIZE := 14
const MINIMUM_SIZE := Vector2(472, 126)

var product_id := ""
var product_name := ""
var description := ""
var icon: Texture2D
var icon_slot: TextureRect
var name_label: Label
var description_label: Label

func _init() -> void:
	custom_minimum_size = MINIMUM_SIZE
	size = MINIMUM_SIZE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	icon_slot = TextureRect.new()
	icon_slot.name = "ProductIcon"
	icon_slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon_slot)
	name_label = Label.new()
	name_label.name = "ProductName"
	name_label.add_theme_font_size_override("font_size", NAME_SIZE)
	name_label.add_theme_color_override("font_color", Color("#f2dfb9"))
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(name_label)
	description_label = Label.new()
	description_label.name = "ProductDescription"
	description_label.add_theme_font_size_override("font_size", DESCRIPTION_SIZE)
	description_label.add_theme_color_override("font_color", Color("#cec5b6"))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.max_lines_visible = 2
	description_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	description_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(description_label)
	resized.connect(_layout)
	_apply_product()
	_layout()

func set_product(data: Dictionary) -> void:
	product_id = str(data.get("id", ""))
	product_name = str(data.get("name", ""))
	description = str(data.get("description", ""))
	icon = data.get("icon", null) as Texture2D
	if is_node_ready():
		_apply_product()

func _apply_product() -> void:
	icon_slot.texture = icon
	name_label.text = product_name
	description_label.text = description

func icon_rect() -> Rect2:
	var side := minf(size.y * 0.625, size.x * 0.164)
	return Rect2(Vector2(size.x * 0.132, size.y * 0.5) - Vector2.ONE * side * 0.5, Vector2.ONE * side)

func _layout() -> void:
	if not is_instance_valid(icon_slot):
		return
	icon_slot.position = icon_rect().position
	icon_slot.size = icon_rect().size
	var text_x := size.x * 0.283
	name_label.position = Vector2(text_x, 21)
	name_label.size = Vector2(size.x - text_x - 22, 31)
	description_label.position = Vector2(text_x, 59)
	description_label.size = Vector2(size.x - text_x - 24, 43)
	queue_redraw()

func _draw() -> void:
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(0, 0, 0, 0.12)
	backing.set_corner_radius_all(8)
	draw_style_box(backing, Rect2(Vector2(5, 5), size - Vector2(10, 10)))
	draw_texture_rect(FRAME, Rect2(Vector2.ZERO, size), false)
