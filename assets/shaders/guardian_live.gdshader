shader_type canvas_item;

// 缄默牌桌 · 守卫立绘伪 Live2D 局部波浪 Shader（可用于独立 Sprite2D / 卡面预览）
uniform float u_phase : hint_range(0.0, 6.283) = 0.0;
uniform float u_star : hint_range(1.0, 3.0) = 1.0;
uniform float u_kick : hint_range(0.0, 1.0) = 0.0;
uniform float u_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 u_accent : source_color = vec4(0.95, 0.78, 0.36, 1.0);

// Fragment COLOR already includes TEXTURE at the original UV. Pass only
// CanvasItem tint and opacity so animated UVs sample RGBA exactly once.
varying vec4 vertex_tint;

void vertex() {
	vertex_tint = COLOR;
	vec2 uv = UV;
	float dx = uv.x - 0.5;
	// 保护头部与面部中心不被扭曲，仅驱动双翼外缘与下摆披风
	float wing_mask = clamp((abs(dx) - 0.16) / 0.34, 0.0, 1.0);
	float upper_wing = wing_mask * clamp(1.0 - abs(uv.y - 0.36) * 2.1, 0.0, 1.0);
	float hem_mask = clamp((uv.y - 0.50) / 0.50, 0.0, 1.0);
	float amp = mix(0.85, 1.45, (u_star - 1.0) * 0.5);
	float spd = mix(3.0, 3.9, (u_star - 1.0) * 0.5);

	// 羽翼扇动
	float flap = sin(TIME * spd + u_phase - abs(dx) * 2.6);
	VERTEX.y += upper_wing * flap * 14.0 * amp;
	VERTEX.x += sign(dx) * upper_wing * cos(TIME * spd + u_phase) * 6.0 * amp;

	// 披风/长袍/发梢随风波动
	float wind = sin(TIME * 3.6 + uv.y * 7.5 + uv.x * 3.2 + u_phase);
	VERTEX.x += hem_mask * wind * 9.0 * amp;
	VERTEX.y -= upper_wing * u_kick * 10.0;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	// 2★/3★ 周期性斜向鎏金扫光
	float sheen = 0.0;
	if (u_star >= 2.0 && tex.a > 0.1) {
		float sweep = fract(TIME * 0.36 + u_phase * 0.15) * 2.6 - 0.8;
		float diag = UV.x * 0.75 + UV.y * 0.45;
		sheen = (1.0 - smoothstep(0.0, 0.14, abs(diag - sweep))) * (u_star >= 3.0 ? 0.38 : 0.22);
	}
	vec3 col = tex.rgb + (1.0 - tex.rgb) * (u_accent.rgb * sheen + vec3(0.45, 0.38, 0.22) * u_flash);
	COLOR = vec4(col, tex.a) * vertex_tint;
}
