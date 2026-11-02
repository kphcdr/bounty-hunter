extends RefCounted

const TEXTURES := {
	&"yanren": preload("res://assets/items/monster_parts/yanren-claw-v1.png"),
	&"slime": preload("res://assets/items/monster_parts/slime-crystal-orb-v2-soft.png"),
}
static var bounds_cache: Dictionary = {}

static func texture_for(monster_kind: StringName) -> Texture2D:
	return TEXTURES.get(monster_kind) as Texture2D

static func make_sprite(monster_kind: StringName) -> Sprite2D:
	var texture := texture_for(monster_kind)
	if texture == null:
		return null
	if not bounds_cache.has(monster_kind):
		bounds_cache[monster_kind] = texture.get_image().get_used_rect()
	var bounds: Rect2i = bounds_cache[monster_kind]
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	var maximum := Vector2(58.0, 42.0) if monster_kind == &"slime" else Vector2(54.0, 54.0)
	var ratio := minf(maximum.x / float(bounds.size.x), maximum.y / float(bounds.size.y))
	sprite.scale = Vector2.ONE * ratio
	# 爪子和软塌塌的晶球都以原怪物脚下为底线。
	sprite.position = Vector2(-bounds.get_center().x * ratio, -bounds.end.y * ratio)
	return sprite
