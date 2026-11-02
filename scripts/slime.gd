extends "res://scripts/yanren.gd"

func update_visual(horizontal_speed: float) -> void:
	if not is_zero_approx(horizontal_speed):
		sprite.flip_h = horizontal_speed < 0.0
	if not is_zero_approx(horizontal_speed) and sprite.sprite_frames.has_animation(&"move"):
		sprite.play(&"move")
	else:
		sprite.animation = &"idle"
		sprite.frame = 0
		sprite.stop()
	# 美术帧已经用 margin 对齐蠕动的落地点，使用固定比例保留压缩与伸展。
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var reference_height := float(sprite.sprite_frames.get_meta("reference_body_height", texture.get_height()))
	var padding := float(sprite.sprite_frames.get_meta("ground_padding", 0.0))
	var scale_factor := display_height / reference_height
	sprite.scale = Vector2.ONE * scale_factor
	sprite.position = Vector2(0.0, -(texture.get_height() * 0.5 - padding) * scale_factor)
