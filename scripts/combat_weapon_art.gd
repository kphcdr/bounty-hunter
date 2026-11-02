extends RefCounted

const TEXTURES := {
	&"dagger": preload("res://assets/weapons/dagger-diagonal-2slot.png"),
	&"gun": preload("res://assets/weapons/semiautomatic-pistol-v2-metal-grip.png"),
	&"machine_gun": preload("res://assets/weapons/machine-gun-v1.png"),
	&"gatling": preload("res://assets/weapons/gatling-m314-v1.png"),
	&"earthquake_staff": preload("res://assets/weapons/earthquake-staff-v2-black-cracks.png"),
}
static func texture_for(kind: StringName) -> Texture2D:
	return TEXTURES.get(kind) as Texture2D

static func fit_equipped(sprite: Sprite2D, kind: StringName, height: float, direction: float) -> void:
	var texture := texture_for(kind)
	if texture == null:
		sprite.hide()
		return
	sprite.texture = texture
	sprite.centered = true
	sprite.offset = Vector2.ZERO
	sprite.rotation = 0.0
	if kind == &"earthquake_staff":
		# 法杖高度为角色九成，不按横向枪械的宽度规则缩放。
		sprite.scale = Vector2.ONE * height * 0.9 / 1500.0
		sprite.position = Vector2(direction * height * 0.15, -height * 0.46)
	else:
		var width := 45.0 if kind in [&"dagger", &"gun"] else 78.0
		sprite.scale = Vector2.ONE * width / texture.get_width()
		sprite.position = Vector2(direction * 20.0, -height * 0.4)
	sprite.flip_h = direction < 0.0
	sprite.show()
