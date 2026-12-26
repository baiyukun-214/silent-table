shader_type canvas_item;

// Use the board's local pixels for the radius and SCREEN_UV only for sampling.
// This keeps the same circular wave and displacement at any stretch scale.
uniform sampler2D scene : hint_screen_texture, filter_linear;
uniform vec2 board_size;
uniform vec2 origin_px;
uniform float progress;
uniform float radius_px;
uniform float displacement_px;
uniform vec4 rim_color : source_color;

void fragment() {
	vec2 p = UV * board_size;
	vec2 offset = p - origin_px;
	float dist = length(offset);
	float radius = mix(14.0, radius_px, 1.0 - pow(1.0 - progress, 2.4));
	float band = 1.0 - smoothstep(0.0, 38.0, abs(dist - radius));
	float margin = min(p.y, board_size.y - p.y);
	float envelope = smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.40, 1.0, progress));
	float wave = band * band * envelope * smoothstep(7.0, 39.0, margin);
	vec2 uv_per_px = vec2(dFdx(SCREEN_UV.x) / dFdx(p.x), dFdy(SCREEN_UV.y) / dFdy(p.y));
	if (wave > 0.002) {
		vec2 shift = offset / max(dist, 1.0) * uv_per_px * displacement_px * wave;
		vec3 colour = texture(scene, SCREEN_UV - shift).rgb;
		colour += (1.0 - colour) * rim_color.rgb * (band * 0.13);
		COLOR = vec4(colour, wave * 0.86);
	} else {
		COLOR = vec4(0.0);
	}
}
