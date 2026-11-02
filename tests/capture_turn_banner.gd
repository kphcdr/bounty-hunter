extends SceneTree
const BANNER := preload("res://scenes/battle_turn_banner.tscn")
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	root.gui_disable_input = true
	root.get_node("GameState").set_process(false)
	var background := TextureRect.new()
	background.texture = load("res://assets/ui/battle/wilderness-battle-background-v1.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	var banner: Control = BANNER.instantiate()
	root.add_child(banner)
	var own := OS.get_environment("BOUNTY_TURN_SIDE") != "enemy"
	banner.play(0,own)
	await banner.finished
	await create_timer(0.3).timeout
	quit()
