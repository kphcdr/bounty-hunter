extends SceneTree

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var state := root.get_node("GameState")
	state.set_process(false)
	state.day_cycle_time = state.DAY_CYCLE_SECONDS * 0.5
	change_scene_to_file("res://scenes/wilderness.tscn")
	await process_frame
	await process_frame
	current_scene.get_node("Music").stop()
	current_scene.get_node("WildernessCombat").set_physics_process(false)
	var directory := "res://tmp/death-transition-frames"
	DirAccess.make_dir_recursive_absolute(directory)
	await RenderingServer.frame_post_draw
	state.health = 0
	state.request_death("挑逗史莱姆", 1.0)
	var flow := root.get_node("DeathFlow")
	var ready_frames := 0
	for index in range(70):
		# 页面静止后可能不再重绘；用始终处理的计时器采样，避免等不到绘制信号。
		await create_timer(0.05, true).timeout
		# 允许预览窗口内手动点击重生；录制流程仍应正常退出。
		if not is_instance_valid(flow.page):
			break
		root.get_texture().get_image().save_png(directory + "/frame-%03d.png" % index)
		if flow.page.phase == &"ready":
			root.get_texture().get_image().save_png("res://assets/player/death/death-page-preview.png")
			ready_frames += 1
			if ready_frames >= 12:
				break
	print("CAPTURE: death presentation recorded")
	if is_instance_valid(current_scene):
		current_scene.queue_free()
		current_scene = null
	if is_instance_valid(flow.overlay):
		flow.overlay.queue_free()
	paused = false
	await process_frame
	await process_frame
	quit()
