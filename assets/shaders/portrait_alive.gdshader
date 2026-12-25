shader_type canvas_item;

// 2.5D 镜面流光 + 灵动呼吸着色器（GL Compatibility 移动端友好）
// 暗部衣袍保持哑光天鹅绒质感，亮部镜面/金属/彩璃元素随倾斜与时间产生棱镜反光与星芒闪烁
uniform float time_sec = 0.0;
uniform float breath_amp : hint_range(0.0, 0.03) = 0.0075;
uniform float breath_speed : hint_range(0.5, 4.0) = 1.75;
uniform float wind_amp : hint_range(0.0, 0.025) = 0.006;
uniform float wind_speed : hint_range(0.5, 5.0) = 2.1;
// 镜面材质闪耀参数（由 3D 陀螺仪 tilt 或自动时间驱动）
uniform float glint_pos : hint_range(-1.5, 1.5) = -0.4;
uniform float mirror_strength : hint_range(0.0, 1.2) = 0.65;
uniform float sparkle_strength : hint_range(0.0, 1.2) = 0.55;
uniform float foil_threshold : hint_range(0.25, 0.85) = 0.46;
uniform vec4 glint_color : source_color = vec4(1.0, 0.94, 0.78, 1.0);
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;

float _hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;

	// 1. 轻柔呼吸起伏
	float upper_mask = clamp(1.0 - uv.y, 0.0, 1.0);
	float breath = sin(time_sec * breath_speed) * breath_amp;
	uv.y += breath * upper_mask * 0.85;
	uv.x = 0.5 + (uv.x - 0.5) * (1.0 - breath * 0.42 * upper_mask);

	// 2. 外侧衣袂/彩璃丝带微风波动（稳定保护中心主体）
	float edge_x = smoothstep(0.16, 0.46, abs(uv.x - 0.5));
	float sway_mask = edge_x * smoothstep(0.06, 0.90, uv.y);
	float wave = sin(uv.y * 8.5 - time_sec * wind_speed + uv.x * 3.0);
	uv.x += wave * wind_amp * sway_mask;

	vec4 tex = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float max_c = max(tex.r, max(tex.g, tex.b));
	float min_c = min(tex.r, min(tex.g, tex.b));
	float sat = max_c - min_c;

	// 3. 选择性镜面材质遮罩：仅命中高光碎镜、金属描边、彩璃羽翼与法印，暗袍保持哑光
	float mirror_mask = smoothstep(foil_threshold, foil_threshold + 0.24, lum + sat * 0.28);

	// 4. 双重斜向镜面高光扫带（随 tilt + 缓慢时间巡游）
	float auto_sweep = sin(time_sec * 0.85) * 0.55;
	float sweep_center = clamp(glint_pos * 0.65 + auto_sweep * 0.45, -1.2, 1.2);
	float diag1 = (uv.x * 0.78 + uv.y * 0.46) - (sweep_center * 0.5 + 0.58);
	float diag2 = (uv.x * 0.55 - uv.y * 0.62) - (sweep_center * 0.35 - 0.12);
	float sharp_spec = pow(smoothstep(0.13, 0.0, abs(diag1)), 2.2);
	float soft_spec = smoothstep(0.26, 0.0, abs(diag1)) * 0.45 + smoothstep(0.18, 0.0, abs(diag2)) * 0.35;

	// 5. 微妙棱镜色散（碎镜折射的冰蓝/暖金/紫罗兰虹彩）
	float prism_phase = (uv.x * 6.0 + uv.y * 4.5 + sweep_center * 3.2);
	vec3 prism_tint = vec3(
		0.86 + 0.14 * sin(prism_phase),
		0.88 + 0.12 * sin(prism_phase + 2.094),
		0.92 + 0.08 * sin(prism_phase + 4.188)
	);
	vec3 mirror_glow = (glint_color.rgb * sharp_spec * 1.15 + prism_tint * soft_spec * 0.72) * mirror_mask * mirror_strength;

	// 6. 镜面碎晶星芒闪烁（在镜面区域内随机点状星辉呼吸）
	vec2 cell = floor(uv * 22.0);
	vec2 local = fract(uv * 22.0) - 0.5;
	float rnd = _hash21(cell);
	float twinkle = pow(0.5 + 0.5 * sin(time_sec * (2.6 + rnd * 3.2) + rnd * 6.2831), 6.0);
	float star_core = smoothstep(0.16, 0.0, length(local));
	float star_cross = smoothstep(0.055, 0.0, abs(local.x)) * smoothstep(0.36, 0.0, abs(local.y))
		+ smoothstep(0.055, 0.0, abs(local.y)) * smoothstep(0.36, 0.0, abs(local.x));
	float sparkle_gate = step(0.74, rnd);
	float sparkle = (star_core * 0.9 + star_cross * 0.65) * twinkle * sparkle_gate * mirror_mask * sparkle_strength;

	vec3 col = tex.rgb + mirror_glow + vec3(1.0, 0.97, 0.88) * sparkle;

	// 7. 奥义/受击闪白
	col = mix(col, vec3(1.0, 0.96, 0.86), hit_flash * 0.78);

	COLOR = vec4(col, tex.a) * COLOR;
}
