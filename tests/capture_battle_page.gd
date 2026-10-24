extends SceneTree

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var page := load("res://scenes/battle_page.tscn").instantiate() as BountyHunterBattlePage
	root.add_child(page)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/battle/battle-page-v3-preview.png")
	page.ally_panel.set_expanded(true)
	page.enemy_panel.set_expanded(true)
	page.ally_panel.scroll_to(page.ally_panel.maximum_scroll())
	page.enemy_panel.scroll_to(page.enemy_panel.maximum_scroll())
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/battle/battle-page-v3-expanded-preview.png")
	page.ally_panel.set_expanded(false)
	page.enemy_panel.set_expanded(false)
	page.set_member_health("player", 5)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/battle/battle-page-v3-health-preview.png")
	page.set_member_health("player", 10)
	page.play_attack("player", "enemy_00", 2)
	await create_timer(0.30).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/battle/battle-page-v3-hit-preview.png")
	await create_timer(0.65).timeout
	page.set_member_health("enemy_00", 0)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/ui/battle/battle-page-v3-defeat-preview.png")
	page.free()
	quit()
