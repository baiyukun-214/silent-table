shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
uniform vec4 tone : source_color;
uniform float seed;
uniform vec2 axis;
uniform bool armored;

// Fixed in texture space. A time stop freezes the burnt edge as well as the sprite.
float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise2d(vec2 p) {
	vec2 c = floor(p);
	vec2 u = fract(p);
	u = u * u * (3.0 - 2.0 * u);
	return mix(mix(grain(c), grain(c + vec2(1,0)), u.x),
		mix(grain(c + vec2(0,1)), grain(c + vec2(1,1)), u.x), u.y);
}

void fragment() {
	vec2 q = UV * (armored ? 10.0 : 7.5) + seed;
	float coarse = noise2d(q);
	float fine = noise2d(q * 3.1);
	float field = dot(UV - 0.5, axis) * 0.48 + coarse * 0.43 + fine * 0.22;
	if (armored) {
		field += (grain(floor(q + fine * 0.2)) - 0.5) * 0.17;
	}
	float burn = field - mix(-0.34, 1.01, smoothstep(0.02, 0.94, progress));
	float heat = 1.0 - smoothstep(0.0, 0.15, burn);
	float body = smoothstep(-0.025, 0.016, burn);
	vec3 edge = mix(tone.rgb, vec3(1.0, 0.88, 0.60), 1.0 - smoothstep(0.0, 0.042, burn));
	vec3 ash = COLOR.rgb * (1.0 - 0.63 * smoothstep(0.05, 0.47, progress));
	COLOR = vec4(mix(ash, edge, heat), COLOR.a * body * (1.0 - smoothstep(0.78, 0.97, progress)));
}
