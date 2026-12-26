shader_type canvas_item;

// 全局牌桌光影焊合着色器（GL Compatibility 移动端零负担）
// 统一暗角、暖烛中心氛围、极细油画羊皮纸微粒与波次情绪色温
uniform float time_sec = 0.0;
uniform float wave_mood : hint_range(0.0, 2.0) = 0.0; // 0=灰烬回廊暖金, 1=星象废墟冷靛, 2=蚀日圣殿绯红
uniform float vignette_strength : hint_range(0.0, 0.85) = 0.18;
uniform float grain_strength : hint_range(0.0, 0.08) = 0.018;

float _hash(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	vec2 centered = (uv - vec2(0.5, 0.48)) * vec2(1.0, 1.15);
	float dist = length(centered);

	// 1. 轻柔电影边缘暗角（仅轻裹最外缘，绝不压黑按钮与主体）
	float vig = smoothstep(0.54, 1.08, dist) * vignette_strength;

	// 2. 随波次演进的边缘氛围色温
	vec3 mood_warm = vec3(0.18, 0.12, 0.05);
	vec3 mood_star = vec3(0.07, 0.10, 0.22);
	vec3 mood_eclipse = vec3(0.22, 0.05, 0.06);
	vec3 edge_tint = wave_mood < 1.0
		? mix(mood_warm, mood_star, clamp(wave_mood, 0.0, 1.0))
		: mix(mood_star, mood_eclipse, clamp(wave_mood - 1.0, 0.0, 1.0));

	// 3. 轻盈动态烛火暖光
	float candle_flicker = 0.92 + 0.08 * sin(time_sec * 2.7) * cos(time_sec * 1.9);
	float center_glow = (1.0 - smoothstep(0.0, 0.65, dist)) * 0.06 * candle_flicker;

	// 4. 极细油画/羊皮纸胶片颗粒
	float g = (_hash(floor(uv * vec2(360.0, 640.0)) + floor(time_sec * 12.0) * 0.01) - 0.5) * grain_strength;

	vec3 final_rgb = mix(vec3(0.05, 0.04, 0.03), edge_tint, 0.58) + vec3(1.0, 0.88, 0.66) * center_glow + vec3(g);
	float final_a = clamp(vig + center_glow * 0.45 + abs(g) * 0.5, 0.0, 0.36);
	COLOR = vec4(final_rgb, final_a * COLOR.a);
}
