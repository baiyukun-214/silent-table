shader_type canvas_item;

// 石桌俯视 2.5D 透视着色器（真投影单应性 + 边缘 fwidth 抗锯齿平滑 + 轻微远暗近亮受光）
uniform float tilt_deg : hint_range(0.0, 35.0) = 20.0;
uniform float perspective_strength : hint_range(0.0, 0.8) = 0.41;
uniform float shade_strength : hint_range(0.0, 0.25) = 0.08;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	float taper = clamp(sin(radians(tilt_deg)) * perspective_strength, 0.0, 0.38);
	float s_top = 1.0 - taper;
	float w = mix(s_top, 1.0, UV.y);

	vec2 src_uv = vec2(
		0.5 + (UV.x - 0.5) / w,
		UV.y / w
	);

	// 分析导数边缘抗锯齿（杜绝梯形斜边锯齿）
	vec2 aa = max(fwidth(src_uv), vec2(0.0015));
	float mx = smoothstep(0.0, aa.x * 1.6, src_uv.x) * (1.0 - smoothstep(1.0 - aa.x * 1.6, 1.0, src_uv.x));
	float my = smoothstep(0.0, aa.y * 1.6, src_uv.y) * (1.0 - smoothstep(1.0 - aa.y * 1.6, 1.0, src_uv.y));
	float edge_mask = mx * my;

	vec4 tex = texture(TEXTURE, clamp(src_uv, vec2(0.0), vec2(1.0)));
	// 极轻的桌面远暗近亮烛火受光层次
	float depth_shade = mix(1.0 - shade_strength, 1.0 + shade_strength * 0.35, UV.y);
	COLOR = vec4(tex.rgb * depth_shade * v_modulate.rgb, tex.a * edge_mask * v_modulate.a);
}
