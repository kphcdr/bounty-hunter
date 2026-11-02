shader_type canvas_item;

// 现有仿人素材是带浅色棋盘底的 RGB 图。只在显示时清除脸外的浅底，
// 保留圆脸内白色及红眼黑线，不改动原始人物图片。
void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec2 head = (UV - vec2(0.5, 0.176)) / vec2(0.205, 0.137);
	if (dot(head, head) > 1.0) {
		float pale = min(source.r, min(source.g, source.b));
		COLOR.a *= 1.0 - smoothstep(0.85, 0.975, pale);
	}
}
