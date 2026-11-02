extends Node

const PAGE_SCENE := preload("res://scenes/death_page.tscn")

var active := false
var restarting := false
var duration_scale := 1.0
var overlay: CanvasLayer
var page: BountyHunterDeathPage

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.death_requested.connect(_on_death_requested)

func _on_death_requested(cause: String) -> void:
	if active:
		return
	active = true
	var world := get_tree().current_scene
	var player := world.get_node_or_null("Player") as CharacterBody2D if world != null else null
	var feet := get_viewport().get_visible_rect().size * Vector2(0.5, 0.8)
	var facing := 1.0
	if player != null:
		feet = player.get_global_transform_with_canvas().origin
		facing = float(player.facing)
		player.velocity = Vector2.ZERO
		player.footstep_audio.stop()
		player.hide()
	# 原件向左倒；按致命攻击来源整体镜像，血泊与倒地方向同步。
	if not is_zero_approx(GameState.death_fall_direction):
		facing = -GameState.death_fall_direction
	if world != null:
		for child in world.get_children():
			if child is CanvasLayer:
				child.hide()
	get_tree().paused = true
	overlay = CanvasLayer.new()
	overlay.name = "DeathOverlay"
	overlay.layer = 100
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	page = PAGE_SCENE.instantiate() as BountyHunterDeathPage
	page.hide()
	page.duration_scale = duration_scale
	overlay.add_child(page)
	page.restart_requested.connect(respawn_player)
	var snapshot: Texture2D
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		if not is_instance_valid(page):
			return
		snapshot = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	var wilderness := world != null and world.scene_file_path.ends_with("wilderness.tscn")
	page.play_death(feet, facing, snapshot, cause, wilderness)

func respawn_player() -> void:
	if not active or restarting or not is_instance_valid(page) or page.phase != &"ready":
		return
	restarting = true
	page.restart_button.disabled = true
	var error := get_tree().change_scene_to_file("res://scenes/main.tscn")
	if error != OK:
		restarting = false
		page.restart_button.disabled = false
		push_error("Unable to load hotel respawn scene: %s" % error)
		return
	GameState.revive_at_hotel()
	get_tree().paused = false
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(overlay):
		overlay.queue_free()
	page = null
	active = false
	restarting = false
