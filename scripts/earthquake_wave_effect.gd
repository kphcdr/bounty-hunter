extends Node2D
## 纯视觉地震波；调用 play(杖尖位置, 最后一个敌人后方位置)。
signal finished
@export var rock_texture: Texture2D
@export var travel_speed := 680.0
@export var spacing := 58.0
@export var peak_height := 116.0
@export var rise_time := 0.16
@export var hold_time := 0.07
@export var fall_time := 0.32
var _elapsed := 0.0
var _segments: Array[Dictionary] = []
var _playing := false
func play(from: Vector2, to: Vector2) -> void:
	for segment in _segments:
		segment.sprite.queue_free()
	_segments.clear()
	_elapsed = 0.0
	if rock_texture == null:
		push_warning("地震波需要设置 rock_texture")
		finished.emit()
		return
	var length := from.distance_to(to)
	var count := maxi(2, int(ceil(length / maxf(1.0, spacing))) + 1)
	var atlas := AtlasTexture.new()
	atlas.atlas = rock_texture
	# 去除生成图安全边距；固定脚底，纵向伸缩时岩峰从地面生长。
	atlas.region = Rect2(180, 70, 1110, 970)
	for index in range(count):
		var ratio := float(index) / float(count - 1)
		var rock := Sprite2D.new()
		rock.texture = atlas
		rock.position = from.lerp(to, ratio)
		rock.centered = false
		rock.offset = Vector2(-555, -970)
		rock.visible = false
		add_child(rock)
		var height_variation: float = [0.80, 1.0, 0.9, 1.08][index % 4]
		_segments.append({"sprite": rock, "delay": length * ratio / maxf(1.0, travel_speed),
			"scale": peak_height * height_variation / 970.0})
	_playing = true
func _process(delta: float) -> void:
	if not _playing:
		return
	_elapsed += delta
	var lifetime := rise_time + hold_time + fall_time
	var any_pending := false
	for segment in _segments:
		var age: float = _elapsed - float(segment.delay)
		var rock: Sprite2D = segment.sprite
		if age < 0.0:
			any_pending = true
			continue
		if age >= lifetime:
			rock.visible = false
			continue
		any_pending = true
		rock.visible = true
		var amount := 1.0
		if age < rise_time:
			amount = sin(clampf(age / rise_time, 0.0, 1.0) * PI * 0.5)
		elif age > rise_time + hold_time:
			amount = 1.0 - smoothstep(0.0, 1.0, (age - rise_time - hold_time) / fall_time)
		rock.scale = Vector2(float(segment.scale), float(segment.scale) * maxf(0.001, amount))
		rock.modulate.a = clampf(amount * 4.0, 0.0, 1.0)
	if not any_pending:
		_playing = false
		finished.emit()
		queue_free()
