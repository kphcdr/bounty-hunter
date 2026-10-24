extends SceneTree

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var page := load("res://scenes/department_store_page.tscn").instantiate() as DepartmentStorePage
	root.add_child(page)
	await process_frame
	await process_frame
	assert(is_equal_approx(DepartmentStorePanelArt.COUNTER_BAND.size.y / DepartmentStorePage.DESIGN_SIZE.y, 2.0 / 5.0))
	assert(page.cards.size() == 4)
	assert(page.dialogue_slot.get_child_count() == 1)
	assert(page.dialogue_label.text == "欢迎光临")
	for card in page.cards:
		assert(card.product_name.is_empty() and card.description.is_empty() and card.icon == null)
		assert(is_equal_approx(card.icon_rect().size.x, card.icon_rect().size.y))
		assert(card.name_label.get_theme_font_size("font_size") > card.description_label.get_theme_font_size("font_size"))
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/department_store/purchase-page-welcome-v3-preview.png")
	# 导出无标题、无关闭按钮、无商品的透明组合底板。
	var shell_viewport := SubViewport.new()
	shell_viewport.size = Vector2i(1040, 600)
	shell_viewport.transparent_bg = true
	shell_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(shell_viewport)
	var art := DepartmentStorePanelArt.new()
	shell_viewport.add_child(art)
	art.add_child(page.panel.get_node("PanelBorder").duplicate())
	await RenderingServer.frame_post_draw
	var shell_image := shell_viewport.get_texture().get_image()
	assert(shell_image.get_pixel(520, 300).a > 0.70 and shell_image.get_pixel(520, 300).a < 0.74)
	shell_image.save_png("res://assets/ui/department_store/purchase-page-shell-v2.png")
	shell_viewport.queue_free()
	var sample_products: Array[Dictionary] = [
		{"id": "dagger", "name": "匕首", "description": "一把轻便的近身武器。", "icon": preload("res://assets/weapons/dagger-diagonal-2slot.png")},
		{"id": "bread", "name": "面包", "description": "便于携带的基础食物。", "icon": preload("res://assets/items/bread-2x1.png")},
		{"id": "ammo", "name": "子弹", "description": "三发包装的子弹。", "icon": preload("res://assets/items/ammo-box-three-bullets.png")},
		{"id": "burger", "name": "超级无敌大汉堡", "description": "可以分两次食用的大汉堡。", "icon": preload("res://assets/items/super-invincible-giant-burger-v2.png")},
	]
	page.set_catalogue(sample_products)
	await process_frame
	await process_frame
	assert(page.cards[0].name_label.text == "匕首")
	assert(page.cards[3].product_name == "超级无敌大汉堡")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/department_store/purchase-page-sample-v3-preview.png")
	page.notify_purchase_succeeded("面包")
	assert(page.dialogue_label.text == "谢谢你购买了我们的面包商品")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/department_store/purchase-page-thanks-v3-preview.png")
	var many_products: Array[Dictionary] = []
	for index in range(100):
		var item := sample_products[index % sample_products.size()].duplicate()
		item["id"] = "item_%03d" % index
		many_products.append(item)
	page.set_catalogue(many_products)
	await process_frame
	await process_frame
	assert(page.cards.size() == 100)
	assert(page.scroll.get_v_scroll_bar().max_value > page.scroll.size.y)
	page.scroll.scroll_vertical = int(page.scroll.get_v_scroll_bar().max_value)
	await process_frame
	assert(page.scroll.scroll_vertical > 0)
	assert(page.dialogue_slot.position.y > DepartmentStorePage.GOODS_RECT.end.y)
	page.set_catalogue(sample_products)
	await process_frame
	page.close_page()
	assert(page.visible and page.dialogue_label.text == "谢谢惠顾")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/department_store/purchase-page-farewell-v3-preview.png")
	await create_timer(DepartmentStorePage.FAREWELL_SECONDS + 0.1).timeout
	assert(not page.visible)
	print("PASS: 页面布局、动态商品、100 件滚动，以及欢迎/实际商品名感谢/告别三种对白。")
	page.free()
	quit()
