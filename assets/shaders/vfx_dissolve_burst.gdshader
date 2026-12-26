shader_type canvas_item;

// 噪声侵蚀焦边鎏金爆发着色器（无需外部噪声贴图，GL Compatibility 零异步闪烁）
// 遵循暗底衬亮核原则：外缘深墨焦烟压暗棋盘，内圈噪声侵蚀出高温鎏金/属性烈焰裂纹
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 1.0;
uniform vec4 core_color : source_color = vec4(1.0, 0.90, 0.56, 1.0);
uniform vec4 rim_color : source_color = vec4(0.86, 0.28, 0.14, 1.0);
uniform vec4 smoke_color : source_color = vec4(0.06, 0.04, 0.04, 0.88);
uniform float noise_scale : hint_range(2.0, 16.0) = 6.5;

float _hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7) + seed * 17.3);
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float _vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = _hash(i);
	float b = _hash(i + vec2(1.0, 0.0));
	float c = _hash(i + vec2(0.0, 1.0));
	float d = _hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float _fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.55;
	for (int i = 0; i < 3; i++) {
		v += amp * _vnoise(p);
		p = p * 2.08 + vec2(4.2, -3.1);
		amp *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV * 2.0 - vec2(1.0);
	float r = length(p);
	float ang = atan(p.y, p.x);

	// 极坐标 + 笛卡尔双层噪声，让爆发兼具放射张力与羊皮纸烧蚀纹理
	vec2 polar_uv = vec2(ang * 1.6, r * noise_scale - progress * 2.2);
	float n = _fbm(p * noise_scale + vec2(progress * 1.4, -progress * 1.1)) * 0.65 + _fbm(polar_uv) * 0.35;

	float ease = 1.0 - pow(1.0 - progress, 2.2);
	float outer_r = mix(0.24, 0.96, ease);
	float inner_r = max(0.12, outer_r - mix(0.21, 0.055, ease));
	float torn = r + (n - 0.5) * 0.33;
	float mask = smoothstep(inner_r - 0.075, inner_r + 0.08, torn)
		* (1.0 - smoothstep(outer_r - 0.09, outer_r + 0.08, torn));
	float fire = smoothstep(0.46, 0.78, n);
	float rim = 1.0 - smoothstep(0.0, 0.045, abs(torn - outer_r + 0.035));
	float smoke = (1.0 - smoothstep(0.0, 0.22, abs(torn - inner_r))) * (1.0 - progress);
	float life = smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.32, 1.0, progress));
	vec3 ink = mix(rim_color.rgb, core_color.rgb, 0.22 + fire * 0.58);
	vec3 final_rgb = mix(smoke_color.rgb, ink, clamp(mask * 1.35 + rim, 0.0, 1.0));
	float alpha = (mask * (0.20 + 0.30 * fire) + rim * 0.26 + smoke * 0.07)
		* life * (1.0 - smoothstep(0.88, 1.0, r));

	COLOR = vec4(final_rgb, alpha);
}
