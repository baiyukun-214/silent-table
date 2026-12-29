extends RefCounted

# Local-space attack art. All samples are deterministic, so the glow and ink passes
# share a trajectory and pausing a battle also freezes the fragments.
const Textures = preload("res://scripts/ui/vfx_textures.gd")

static func _light(ci: CanvasItem, at: Vector2, size: Vector2, tone: Color, alpha: float) -> void:
	ci.draw_texture_rect(Textures.soft_glow(), Rect2(at - size, size * 2.0), false, Color(tone, alpha))

# A split face and a sharp specular ridge. Used for both flying ice and falling chips.
static func facet(ci: CanvasItem, base: Vector2, tip: Vector2, width: float, tone: Color, alpha: float) -> void:
	if alpha < 0.015 or base.distance_squared_to(tip) < 1.0 or width < 0.2:
		return
	var edge := base.direction_to(tip).orthogonal() * width
	var waist := base.lerp(tip, 0.35)
	var light := tone.lerp(CardData.COL_UI_TEXT, 0.66)
	var colors := PackedColorArray([Color(tone, alpha * 0.16), Color(tone, alpha * 0.58), Color(light, alpha)])
	ci.draw_polygon(PackedVector2Array([base, waist - edge, tip]), colors)
	colors[1] = Color(light, alpha)
	ci.draw_polygon(PackedVector2Array([base, waist + edge, tip]), colors)
	ci.draw_line(base.lerp(tip, 0.25), tip, Color(light, alpha * 0.82), 1.15, true)

static func _drop(ci: CanvasItem, p: Vector2, r: float, alpha: float) -> void:
	var tone := CardData.COL_POISON
	ci.draw_circle(p, r, Color(tone.darkened(0.53), alpha), true, -1, true)
	ci.draw_circle(p - Vector2.UP * r * 0.16, r * 0.81, Color(tone, alpha), true, -1, true)
	ci.draw_circle(p - Vector2.ONE * r * 0.30, r * 0.28, Color(CardData.COL_GOLD_BRIGHT, alpha), true, -1, true)

static func point(shot: Dictionary, t: float, side: float = 1.0) -> Vector2:
	var a: Vector2 = shot.a
	var b: Vector2 = shot.b
	var p := a.lerp(b, t)
	var bend := minf(a.distance_to(b) * 0.16, 28.0) * sin(PI * t)
	match shot.style:
		"twin": return p + a.direction_to(b).orthogonal() * bend * side
		"venom": return p + Vector2.UP * bend
		"leaf": return p + a.direction_to(b).orthogonal() * bend * 0.74
	return p

static func draw_shot(ci: CanvasItem, shot: Dictionary, u: float, glow: bool) -> void:
	var tone: Color = shot.col
	var r: float = shot.r
	var twin: bool = shot.style == "twin"
	if twin:
		r *= 0.77
	for n in range(2 if twin else 1):
		var side := 1.0 if n == 0 else -1.0
		var p := point(shot, u, side)
		if glow:
			_light(ci, p, Vector2.ONE * r * 3.1, tone, 0.33 if twin else 0.44)
			continue
		var tail := point(shot, maxf(0.0, u - 0.44), side)
		var d := point(shot, u - 0.045, side).direction_to(p)
		if d.is_zero_approx():
			d = Vector2.UP
		var across := d.orthogonal()
		if tail.distance_squared_to(p) > 2.0:
			var mid := point(shot, u * 0.5 + maxf(0.0, u - 0.44) * 0.5, side)
			var edge := tail.direction_to(p).orthogonal() * r
			ci.draw_polygon(PackedVector2Array([tail, mid + edge * 0.56, p, mid - edge * 0.56]),
				PackedColorArray([Color(tone, 0), Color(tone, 0.32), Color(tone, 0.92), Color(tone, 0.20)]))
		match shot.style:
			"venom", "twin":
				_drop(ci, p, r * 0.94, 1.0)
				for k in range(1, 4):
					var lag := u - k * 0.093
					if lag > 0:
						_drop(ci, point(shot, lag, side), r * (0.60 - k * 0.125), 0.92)
			"feather":
				# Swept barbs and a narrow ivory shaft.
				ci.draw_line(p - d * 23.0, p + d * 9.0, CardData.COL_UI_TEXT, 1.6, true)
				for k in range(3):
					var quill := p - d * k * 5.0
					facet(ci, quill, quill - d * 13 + across * (9 - k), 2.8, tone, 0.95)
					facet(ci, quill, quill - d * 10 - across * (6 - k), 2.3, tone, 0.89)
			"leaf":
				for sign_y: float in [-1, 1]:
					var bud := p + across * 5 * sign_y
					facet(ci, p - d * 14, bud + d * 4, 4.5, CardData.COL_AMBER, 1.0)
				facet(ci, p - d * 7, p + d * 10, 3.4, tone, 1.0)
			"star":
				facet(ci, p - d * 24, p + d * 11, 5.5, tone, 1.0)
				facet(ci, p - across * 13, p + across * 13, 3.2, CardData.COL_GOLD_BRIGHT, 1.0)
				_light(ci, p, Vector2.ONE * 10, Color.WHITE, 0.94)
			_:
				facet(ci, p - d * r * 2.8, p + d * r * 1.6, r * 0.85, tone, 1.0)
				if shot.style == "ice":
					for k: float in [-1, 1]:
						var edge := p + across * r * 0.78 * k
						facet(ci, edge - d * 20, edge + d * (3 + k * 4), 2.6, tone, 0.88)

# Spines catch the light in the incoming direction, then separate and fall.
static func shatter(ci: CanvasItem, fx: Dictionary, u: float) -> void:
	var p: Vector2 = fx.pos
	var r: float = fx.r
	var aim: Vector2 = fx.aim
	var wide := r > 70
	var reach := 1.0 - pow(1.0 - minf(1.0, u * 2.6), 3.0)
	var fade := 1.0 - smoothstep(0.22, 0.89, u)
	var ice := CardData.COL_ICE
	_light(ci, p, Vector2(36, 29), ice, 0.54 * fade)
	# 三道清晰主方向短晶棱（去饱和下几何轮廓仍一眼可辨）
	var base_ang := aim.angle() if not aim.is_zero_approx() else float(fx.rot)
	for tri_i in range(3):
		var a3 := base_ang + (float(tri_i) - 1.0) * 0.92
		var dir3 := Vector2.from_angle(a3)
		var tip3 := p + dir3 * (r * (0.58 + 0.34 * reach))
		var tail3 := p + dir3 * (r * 0.14)
		facet(ci, tail3, tip3, minf(7.2, r * 0.12) * (1.0 - u * 0.65), ice, fade * 0.98)
	for i in range(11 if wide else 7):
		var phase := float(fx.rot) + i * 2.40
		var ray := Vector2.from_angle(phase) * Vector2(1.0, 0.81)
		if not wide:
			ray += aim * 0.28
		var dist := r * (0.66 + 0.29 * sin(i * 4.9 + 1.3))
		var tip := p + ray * dist * (0.26 + 0.74 * reach)
		var base := p.lerp(tip, 0.20 + 0.66 * u)
		facet(ci, base, tip, minf(6.5, r * 0.107) * (1.0 - u), ice, fade)
		var t := maxf(0, u - 0.09)
		var chip := tip + ray * 15 * t + Vector2.DOWN * (54 * t * t - 21 * t)
		var spin := Vector2.from_angle(phase + 5 * t)
		facet(ci, chip - spin * 5.2, chip + spin * 4.6, 2.8, ice.lightened(0.32), sin(t * PI) * (1.0 - u * u))

static func poison(ci: CanvasItem, cloud: Dictionary, u: float) -> void:
	var opacity := smoothstep(0.0, 0.09, u) * (1.0 - smoothstep(0.28, 1.0, u))
	var at: Vector2 = cloud.pos
	var spread: float = cloud.r * (0.28 + 0.78 * (1.0 - pow(1.0 - u, 3)))
	# 贴地扩散扁平毒雾轮廓（去饱和后仍可凭扁平扩散双环区分于冰/雷/重击）
	var ground_c := at + Vector2(0.0, 12.0)
	for ring_k in range(2):
		var rx := spread * (0.62 + float(ring_k) * 0.36)
		var ry := rx * 0.44
		var pts := PackedVector2Array()
		for seg in range(25):
			var ang := float(seg) * TAU / 24.0
			pts.append(ground_c + Vector2(cos(ang) * rx, sin(ang) * ry))
		ci.draw_polyline(pts, Color(CardData.COL_POISON, opacity * (0.52 - float(ring_k) * 0.18)), 2.2 - float(ring_k) * 0.6, true)
	var half := Vector2(0.53, 0.42) * spread
	for offset: Vector2 in cloud.blobs:
		var p := at + offset * spread * Vector2(1.6, 0.94)
		var mist := p + Vector2.UP * (u * 25)
		ci.draw_texture_rect(Textures.smoke_puff(), Rect2(mist - half, half * 2), false, Color(CardData.COL_POISON, 0.29 * opacity))
		p.y += 72 * u * u - 42 * u
		_drop(ci, p, (2.8 + offset.y * 2.2) * (1.0 - 0.5 * u), opacity)

# Cutting the floor is a separate pass so that the cracks stay behind the figures.
static func fault(ci: CanvasItem, crack: Dictionary, bounds: Rect2) -> void:
	var u := 1.0 - float(crack.t) / float(crack.max_t)
	var tone: Color = crack.col
	var radius := float(crack.r) * (1.0 - pow(1.0 - minf(u * 3.2, 1.0), 3))
	var fade := 1.0 - smoothstep(0.21, 0.94, u)
	if radius < 4 or fade < 0.02:
		return
	var p: Vector2 = crack.pos + Vector2.DOWN * 18
	# 重击贴地同心压痕（两圈透视椭圆，去饱和时仍具清晰几何辨识）
	for ring_i in range(2):
		var rx := radius * (0.52 + float(ring_i) * 0.42)
		var ry := rx * 0.50
		var ring_pts := PackedVector2Array()
		for s in range(25):
			var ang := float(s) * TAU / 24.0
			ring_pts.append(p + Vector2(cos(ang) * rx, sin(ang) * ry))
		ci.draw_polyline(ring_pts, Color(CardData.COL_INK, 0.62 * fade), 3.0 - float(ring_i) * 0.8, true)
		ci.draw_polyline(ring_pts, Color(tone, (0.66 - float(ring_i) * 0.22) * fade), 1.6, true)
	for a: float in crack.rays:
		var d := Vector2.from_angle(a) * Vector2(1, 0.56)
		var length := radius * (0.90 + 0.18 * sin(a * 5.3))
		var across := d.orthogonal() * length
		var path := PackedVector2Array()
		for k in range(7):
			var f := float(k) / 6.0
			var point := p + d * length * f + across * (sin(a * 7.1 + k * 4.3) * 0.093)
			if not bounds.has_point(point):
				break
			path.append(point)
		if path.size() < 3:
			continue
		ci.draw_polyline(path, Color(CardData.COL_INK, 0.90 * fade), 4.0, true)
		ci.draw_polyline(path, Color(tone, 0.73 * fade), 1.35, true)
		var chip := path[2]
		var tip := chip + across * 0.13 + d * length * 0.17
		if bounds.has_point(tip):
			facet(ci, chip, tip, 4.0, tone, fade)

# One batch of curved flame ribbons per strike, with a narrow core and translucent edges.
const ROWS := 9
const FLAMES := 7
static var _indices := PackedInt32Array()

static func cinders(ci: CanvasItem, fx: Dictionary, u: float) -> void:
	var p: Vector2 = fx.pos
	var r: float = fx.r
	var life := smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.25, 0.84, u))
	var red := CardData.COL_WAX_LIGHT
	var amber := CardData.COL_AMBER
	_light(ci, p, Vector2(r * 1.15, r * 0.82), red, life * 0.49)
	if _indices.is_empty():
		for i in range(FLAMES):
			for k in range(ROWS - 1):
				for side in range(4):
					var n := (i * ROWS + k) * 5 + side
					_indices.append_array(PackedInt32Array([n, n + 1, n + 5, n + 5, n + 1, n + 6]))
	var pts := PackedVector2Array()
	var colors := PackedColorArray()
	for i in range(FLAMES):
		var f := float(i) / (FLAMES - 1)
		var phase := i * 3.71 + u * 9.0
		var root := p + Vector2((f - 0.5) * 1.48, 0.35 - absf(f - 0.5) * 0.37) * r
		var ember := root + Vector2(sin(phase) * r * 0.17 + 14 * u, -r * u * (1.13 + 0.45 * sin(f * 9)))
		var brightness := sin(PI * u) * (0.8 + 0.19 * cos(phase))
		ci.draw_line(ember, ember + Vector2(1.6, -4.3), Color(amber, brightness), 1.8, true)
		_light(ci, ember, Vector2.ONE * 6.5, amber, brightness * 0.60)
		if life < 0.03:
			continue
		var h := r * (0.68 + 0.29 * sin(i * 2.4) + 0.18 * sin(phase)) * (0.76 + 0.24 * life)
		for row in range(ROWS):
			var t := float(row) / (ROWS - 1)
			var drift := sin(phase - t * 6) * t * 0.20 + (f - 0.3) * t * 0.4
			var at := root + Vector2(drift * r, -h * t - r * u * 0.33)
			var width := minf(13.0, r * 0.33) * (1.0 - t) * (0.8 + sin(t * 3.0))
			var opacity := life * (1.0 - t * t) * smoothstep(0, 0.26, t)
			var core := CardData.COL_GOLD_BRIGHT.lerp(amber, t)
			var rim := amber.lerp(red, minf(1, t * 1.6))
			for x: float in [-1.0, -0.44, 0.0, 0.44, 1.0]:
				pts.append(at + Vector2.RIGHT * width * x)
				colors.append(Color(core if x == 0 else rim, opacity * (1 - absf(x))))
	if not pts.is_empty():
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _indices, pts, colors)
