shader_type canvas_item;
render_mode blend_add;

// 双层 UV 滚动噪声能量束 / 闪电链着色器（挂载于 Line2D，GL Compatibility 原生加速）
uniform float time_sec = 0.0;
uniform float alpha_fade : hint_range(0.0, 1.0) = 1.0;
uniform float jaggedness : hint_range(0.0, 1.0) = 0.75;
uniform float scroll_speed : hint_range(0.5, 16.0) = 7.5;
uniform vec4 outer_color : source_color = vec4(0.95, 0.78, 0.32, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.97, 0.88, 1.0);

float _hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float _noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(_hash(i), _hash(i + vec2(1.0, 0.0)), u.x),
		mix(_hash(i + vec2(0.0, 1.0)), _hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	// UV.x 沿光束长度方向，UV.y 为垂直宽度方向 [0..1]
	float end_taper = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	float n1 = _noise(vec2(UV.x * 7.5 - time_sec * scroll_speed, UV.y * 3.0 + time_sec * 1.8));
	float n2 = _noise(vec2(UV.x * 15.0 - time_sec * scroll_speed * 1.65, UV.y * 5.0 - time_sec * 2.4));
	float noise_mix = n1 * 0.62 + n2 * 0.38;

	// 噪声偏移中心线形成有机电弧/烈焰抖动
	float center_shift = (noise_mix - 0.5) * 0.52 * jaggedness;
	float dist = abs(UV.y - 0.5 + center_shift) * 2.0;

	// 高温白金细核 + 噪声侵蚀外焰
	float core = (1.0 - smoothstep(0.0, 0.24, dist)) * end_taper;
	float aura = (1.0 - smoothstep(0.08, 0.92, dist + (0.5 - noise_mix) * 0.45)) * end_taper;
	float crackle = smoothstep(0.42, 0.88, n2) * aura;

	vec3 col = outer_color.rgb * (aura * 0.59 + crackle * 0.37) + core_color.rgb * core * 0.58;
	float a = clamp((aura * 0.48 + core * 0.42) * alpha_fade, 0.0, 1.0);
	COLOR = vec4(col, a);
}
