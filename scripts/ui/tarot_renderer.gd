class_name TarotRenderer
extends RefCounted

static var _tex_cache: Dictionary = {}

static func get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_tex_cache[path] = tex
	return tex

# 绘制带黄铜铆钉与菱形角饰的复古塔罗边框
static func draw_brass_frame(ci: CanvasItem, rect: Rect2, thickness: float = 3.0, col: Color = CardData.COL_BRASS, show_diamonds: bool = true) -> void:
	ci.draw_rect(rect, col, false, thickness)
	var inner := rect.grow(-4.0)
	ci.draw_rect(inner, Color(col.r, col.g, col.b, 0.42), false, 1.2)
	if not show_diamonds:
		return
	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		Vector2(rect.position.x, rect.end.y),
		rect.end,
	]
	for p: Vector2 in corners:
		draw_diamond(ci, p, 5.5, col)
		draw_diamond(ci, p, 2.5, CardData.COL_BRASS_LIGHT)

static func draw_diamond(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -r),
		center + Vector2(r, 0),
		center + Vector2(0, r),
		center + Vector2(-r, 0),
	])
	ci.draw_colored_polygon(pts, col)

# 暗红封蜡章
static func draw_wax_seal(ci: CanvasItem, center: Vector2, radius: float) -> void:
	ci.draw_circle(center + Vector2(1, 2), radius, Color(0, 0, 0, 0.45))
	ci.draw_circle(center, radius, CardData.COL_WAX)
	ci.draw_circle(center, radius * 0.72, CardData.COL_WAX_LIGHT)
	ci.draw_arc(center, radius * 0.62, 0.0, TAU, 16, Color(0.28, 0.05, 0.05, 0.8), 1.6)
	ci.draw_circle(center - Vector2(radius * 0.22, radius * 0.22), radius * 0.16, Color(1, 0.78, 0.72, 0.25))

# 暗纹盖卡卡背（优先使用正式 PNG 贴图）
static func draw_card_back(ci: CanvasItem, rect: Rect2, glow: float = 0.0) -> void:
	var narrow := rect.size.x < 14.0
	var shadow_r := rect if narrow else rect.grow(2.0)
	shadow_r.position += Vector2(0, 3)
	ci.draw_rect(shadow_r, Color(0, 0, 0, 0.48), true)
	var tex := get_tex("res://assets/ui/card_back.png")
	if tex != null:
		var tint := Color.WHITE.lerp(Color(1.16, 1.08, 0.92, 1.0), clampf(glow, 0.0, 1.0))
		ci.draw_texture_rect(tex, rect, false, tint)
		if glow > 0.05 and rect.size.x > 6.0:
			var bc := CardData.COL_BRASS.lerp(CardData.COL_GOLD_FX, clampf(glow, 0.0, 1.0))
			ci.draw_rect(rect, Color(bc.r, bc.g, bc.b, 0.50 + glow * 0.35), false, 1.6)
		return
	ci.draw_rect(rect, Color("1A1815"), true)
	var border_col := CardData.COL_BRASS.lerp(CardData.COL_GOLD_FX, clampf(glow, 0.0, 1.0))
	ci.draw_rect(rect, border_col, false, 2.2)
	ci.draw_rect(rect.grow(-5.0), Color(border_col.r, border_col.g, border_col.b, 0.55), false, 1.0)
	var c := rect.get_center()
	var r := minf(rect.size.x, rect.size.y) * 0.29
	ci.draw_arc(c, r, 0.0, TAU, 24, Color(border_col.r, border_col.g, border_col.b, 0.85), 1.5)
	ci.draw_arc(c, r * 0.58, 0.0, TAU, 16, Color(border_col.r, border_col.g, border_col.b, 0.65), 1.2)
	for i in range(8):
		var a := float(i) * TAU / 8.0
		var p1 := c + Vector2(cos(a), sin(a)) * (r * 0.35)
		var p2 := c + Vector2(cos(a), sin(a)) * (r * 1.18)
		ci.draw_line(p1, p2, Color(border_col.r, border_col.g, border_col.b, 0.65), 1.1)
	draw_diamond(ci, c, r * 0.28, CardData.COL_WAX_LIGHT if glow < 0.2 else CardData.COL_GOLD_BRIGHT)
	draw_wax_seal(ci, Vector2(rect.end.x - 10, rect.position.y + 10), 6.5)

# 盖卡翻开正面（优先绘制 res://assets/cards/*.png 正式卡面，缺失时回退几何菱形）
static func draw_trap_card_face(ci: CanvasItem, rect: Rect2, trap_id: String, roman: String, title: String, font: Font, alpha: float, chain_level: int) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if rect.size.x <= 1.0 or a <= 0.01:
		return
	var shadow_r := rect
	shadow_r.position += Vector2(0, 4)
	ci.draw_rect(shadow_r, Color(0, 0, 0, 0.52 * a), true)
	var rim := CardData.COL_GOLD_BRIGHT if chain_level >= 2 else CardData.COL_GOLD_FX
	var rim_c := Color(rim.r, rim.g, rim.b, a)
	var tex: Texture2D = get_tex("res://assets/cards/%s.png" % trap_id) if trap_id != "" else null
	if tex != null:
		ci.draw_texture_rect(tex, rect, false, Color(1.08, 1.04, 0.98, a))
		ci.draw_rect(rect, rim_c, false, 2.6 if chain_level >= 2 else 1.9)
		if font != null and rect.size.x > 40.0:
			var r_bar := Rect2(rect.get_center().x - 19.0, rect.position.y + 4.0, 38.0, 14.0)
			ci.draw_rect(r_bar, Color(0.07, 0.06, 0.05, 0.84 * a), true)
			var rw := font.get_string_size(roman, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			ci.draw_string(font, Vector2(rect.get_center().x - rw * 0.5, r_bar.end.y - 3.5), roman, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a))
			var t_bar := Rect2(rect.position.x + 2.0, rect.end.y - 20.0, rect.size.x - 4.0, 18.0)
			ci.draw_rect(t_bar, Color(0.07, 0.06, 0.05, 0.88 * a), true)
			var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			ci.draw_string(font, Vector2(rect.get_center().x - tw * 0.5, rect.end.y - 6.5), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, a))
		return
	ci.draw_rect(rect, Color(0.15, 0.07, 0.06, 0.96 * a), true)
	ci.draw_rect(rect, rim_c, false, 2.4 if chain_level >= 2 else 1.8)
	if rect.size.x > 16.0:
		ci.draw_rect(rect.grow(-4.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65 * a), false, 1.0)
		var c := rect.get_center()
		var dr := minf(rect.size.x * 0.34, rect.size.y * 0.24)
		var dia := PackedVector2Array([c + Vector2(0, -dr), c + Vector2(dr, 0), c + Vector2(0, dr), c + Vector2(-dr, 0)])
		ci.draw_colored_polygon(dia, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.92 * a))
		var dr2 := dr * 0.52
		var dia2 := PackedVector2Array([c + Vector2(0, -dr2), c + Vector2(dr2, 0), c + Vector2(0, dr2), c + Vector2(-dr2, 0)])
		ci.draw_colored_polygon(dia2, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.95 * a))
	if font != null and rect.size.x > 42.0:
		var rw := font.get_string_size(roman, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		ci.draw_string(font, Vector2(rect.get_center().x - rw * 0.5, rect.position.y + 18.0), roman, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a))
		var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		ci.draw_string(font, Vector2(rect.get_center().x - tw * 0.5, rect.end.y - 11.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, a))

# 顶部圆形法器徽章（embedded=true 时贴合 board_bg.png 自带的黄铜圆环槽，避免双层重框）
static func draw_relic_icon(ci: CanvasItem, center: Vector2, r: float, symbol: String, active: bool, embedded: bool = false) -> void:
	if embedded and not active:
		return
	if active and symbol != "":
		var tex := get_tex("res://assets/relics/%s.png" % symbol)
		if tex != null:
			var sz := r * 2.15
			ci.draw_circle(center + Vector2(0, 2.5), r * 0.96, Color(0, 0, 0, 0.45))
			ci.draw_arc(center, r * 1.03, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.30), 2.0)
			ci.draw_texture_rect(tex, Rect2(center.x - sz * 0.5, center.y - sz * 0.5, sz, sz), false)
			return
	if embedded:
		ci.draw_circle(center, r - 1.0, Color(0.11, 0.10, 0.09, 0.88))
		ci.draw_arc(center, r - 1.5, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.65), 1.6)
	else:
		ci.draw_circle(center + Vector2(0, 2), r + 2.0, Color(0, 0, 0, 0.5))
		ci.draw_circle(center, r, Color("201E1A") if active else Color("161513"))
		var rim := CardData.COL_BRASS_LIGHT if active else Color("494235")
		ci.draw_arc(center, r, 0.0, TAU, 28, rim, 2.6)
		ci.draw_arc(center, r - 4.5, 0.0, TAU, 24, Color(rim.r, rim.g, rim.b, 0.45), 1.1)
	if not active:
		ci.draw_arc(center, r * 0.26, 0.0, TAU, 12, Color("3A342A"), 1.5)
		return
	var fg := CardData.COL_IVORY_LIGHT
	match symbol:
		"eye":
			ci.draw_arc(center + Vector2(0, 4), r * 0.52, PI * 1.18, PI * 1.82, 16, fg, 2.0)
			ci.draw_arc(center - Vector2(0, 4), r * 0.52, PI * 0.18, PI * 0.82, 16, fg, 2.0)
			ci.draw_circle(center, r * 0.16, CardData.COL_GOLD_FX)
		"hourglass":
			var t := PackedVector2Array([center + Vector2(-r * 0.34, -r * 0.4), center + Vector2(r * 0.34, -r * 0.4), center])
			var b := PackedVector2Array([center + Vector2(-r * 0.34, r * 0.4), center + Vector2(r * 0.34, r * 0.4), center])
			ci.draw_colored_polygon(t, CardData.COL_BRASS)
			ci.draw_colored_polygon(b, fg)
		"serpent":
			ci.draw_arc(center, r * 0.40, 0.2, TAU - 0.35, 22, fg, 3.2)
			ci.draw_circle(center + Vector2(r * 0.38, -r * 0.06), 3.6, CardData.COL_WAX_LIGHT)
		"crown":
			var cr := PackedVector2Array([
				center + Vector2(-r * 0.42, r * 0.24),
				center + Vector2(-r * 0.42, -r * 0.24),
				center + Vector2(-r * 0.18, -r * 0.02),
				center + Vector2(0, -r * 0.36),
				center + Vector2(r * 0.18, -r * 0.02),
				center + Vector2(r * 0.42, -r * 0.24),
				center + Vector2(r * 0.42, r * 0.24),
			])
			ci.draw_colored_polygon(cr, CardData.COL_GOLD_FX)
		"keys":
			ci.draw_line(center + Vector2(-r * 0.35, r * 0.32), center + Vector2(r * 0.3, -r * 0.3), fg, 2.6)
			ci.draw_line(center + Vector2(r * 0.35, r * 0.32), center + Vector2(-r * 0.3, -r * 0.3), fg, 2.6)
			ci.draw_circle(center + Vector2(-r * 0.32, r * 0.3), 4.2, CardData.COL_GOLD_FX)
			ci.draw_circle(center + Vector2(r * 0.32, r * 0.3), 4.2, CardData.COL_GOLD_FX)
		"bell":
			var bl := PackedVector2Array([
				center + Vector2(-r * 0.16, -r * 0.36),
				center + Vector2(r * 0.16, -r * 0.36),
				center + Vector2(r * 0.42, r * 0.28),
				center + Vector2(-r * 0.42, r * 0.28),
			])
			ci.draw_colored_polygon(bl, CardData.COL_GOLD_FX)
			ci.draw_circle(center + Vector2(0, r * 0.32), 4.5, CardData.COL_WAX_LIGHT)
	draw_wax_seal(ci, center + Vector2(r * 0.72, -r * 0.62), 6.2)

# 我方守卫：象牙白石雕半身像 + 方形石座（优先使用正式 PNG 贴图，缺失时自动矢量兜底）
static func draw_guardian(ci: CanvasItem, center: Vector2, unit_id: String, tier: int, kick: float, flash: float, sprite_size: float = 104.0) -> void:
	var p := center + Vector2(0, -kick * 7.0)
	var tex := get_tex("res://assets/units/%s.png" % unit_id)
	if tex != null:
		if tier >= 2:
			ci.draw_arc(p + Vector2(0, sprite_size * 0.14), sprite_size * 0.45, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.62), 2.2)
		var rect := Rect2(p.x - sprite_size * 0.5, p.y - sprite_size * 0.54, sprite_size, sprite_size)
		var tint := Color.WHITE.lerp(Color(1.45, 1.4, 1.25, 1.0), clampf(flash, 0.0, 1.0))
		ci.draw_texture_rect(tex, rect, false, tint)
		return
	var ped_col := CardData.COL_BRASS_DARK if tier >= 2 else Color("4A443B")
	var ped_top := CardData.COL_BRASS if tier >= 2 else Color("776E5F")
	var stone := CardData.COL_IVORY.lerp(Color.WHITE, clampf(flash, 0.0, 1.0))
	var shadow := CardData.COL_IVORY_SHADOW

	# 上位神兽底座光环
	if tier >= 2:
		ci.draw_arc(p + Vector2(0, 22), 42.0, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.55), 2.0)

	# 石质方形底座
	var base := Rect2(p.x - 30, p.y + 16, 60, 20)
	ci.draw_rect(base.grow(2), Color(0, 0, 0, 0.45), true)
	ci.draw_rect(base, ped_col, true)
	ci.draw_rect(Rect2(p.x - 34, p.y + 12, 68, 9), ped_top, true)
	ci.draw_rect(base, CardData.COL_BRASS_LIGHT if tier >= 2 else CardData.COL_INK_EDGE, false, 1.5)

	# 雕塑主体（按 ID 区分剪影）
	match unit_id:
		"owl", "prophet":
			var body := PackedVector2Array([p + Vector2(0, -28), p + Vector2(20, -6), p + Vector2(18, 16), p + Vector2(-18, 16), p + Vector2(-20, -6)])
			ci.draw_colored_polygon(body, stone)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -22), p + Vector2(-9, -34), p + Vector2(-4, -20)]), stone)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(18, -22), p + Vector2(9, -34), p + Vector2(4, -20)]), stone)
			ci.draw_circle(p + Vector2(-7, -11), 4.5, CardData.COL_INK)
			ci.draw_circle(p + Vector2(7, -11), 4.5, CardData.COL_INK)
			ci.draw_circle(p + Vector2(-7, -11), 2.2, CardData.COL_GOLD_BRIGHT if unit_id == "prophet" else CardData.COL_AMBER)
			ci.draw_circle(p + Vector2(7, -11), 2.2, CardData.COL_GOLD_BRIGHT if unit_id == "prophet" else CardData.COL_AMBER)
			if unit_id == "prophet":
				ci.draw_arc(p + Vector2(0, -28), 16.0, 0.0, TAU, 20, CardData.COL_GOLD_FX, 1.8)
		"wolf":
			var head := PackedVector2Array([p + Vector2(-24, 15), p + Vector2(-18, -14), p + Vector2(-22, -30), p + Vector2(-6, -20), p + Vector2(8, -26), p + Vector2(26, -4), p + Vector2(16, 15)])
			ci.draw_colored_polygon(head, stone)
			ci.draw_line(p + Vector2(-10, -8), p + Vector2(12, 0), shadow, 2.0)
			ci.draw_circle(p + Vector2(2, -11), 3.4, CardData.COL_ICE)
		"eagle", "storm_eagle":
			var lwing := PackedVector2Array([p + Vector2(0, -2), p + Vector2(-34, -24), p + Vector2(-28, 8), p + Vector2(-8, 12)])
			var rwing := PackedVector2Array([p + Vector2(0, -2), p + Vector2(34, -24), p + Vector2(28, 8), p + Vector2(8, 12)])
			var wing_col := stone.lerp(CardData.COL_STORM, 0.35) if unit_id == "storm_eagle" else stone
			ci.draw_colored_polygon(lwing, wing_col)
			ci.draw_colored_polygon(rwing, wing_col)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -30), p + Vector2(13, -8), p + Vector2(10, 15), p + Vector2(-10, 15), p + Vector2(-13, -8)]), stone)
			ci.draw_circle(p + Vector2(0, -14), 3.8, CardData.COL_GOLD_BRIGHT)
		"knight", "colossus":
			var shoulders := PackedVector2Array([p + Vector2(-26, 15), p + Vector2(-24, -10), p + Vector2(-10, -18), p + Vector2(10, -18), p + Vector2(24, -10), p + Vector2(26, 15)])
			ci.draw_colored_polygon(shoulders, stone)
			var helm := Rect2(p.x - 11, p.y - 32, 22, 22)
			ci.draw_rect(helm, CardData.COL_IVORY_LIGHT, true)
			ci.draw_line(p + Vector2(-10, -30), p + Vector2(-20, -40), CardData.COL_BRASS_LIGHT, 3.0)
			ci.draw_line(p + Vector2(10, -30), p + Vector2(20, -40), CardData.COL_BRASS_LIGHT, 3.0)
			ci.draw_rect(Rect2(p.x - 7, p.y - 23, 14, 4), CardData.COL_INK, true)
			ci.draw_line(p + Vector2(0, -6), p + Vector2(0, 16), CardData.COL_BRASS_LIGHT, 3.0)
		"stag":
			ci.draw_line(p + Vector2(-8, -22), p + Vector2(-26, -38), stone, 2.8)
			ci.draw_line(p + Vector2(-18, -31), p + Vector2(-14, -42), stone, 2.2)
			ci.draw_line(p + Vector2(8, -22), p + Vector2(26, -38), stone, 2.8)
			ci.draw_line(p + Vector2(18, -31), p + Vector2(14, -42), stone, 2.2)
			var face := PackedVector2Array([p + Vector2(0, -24), p + Vector2(15, -6), p + Vector2(10, 15), p + Vector2(-10, 15), p + Vector2(-15, -6)])
			ci.draw_colored_polygon(face, stone)
			ci.draw_circle(p + Vector2(0, -13), 3.6, CardData.COL_GOLD_BRIGHT)
			ci.draw_circle(p + Vector2(-6, -4), 2.5, CardData.COL_INK)
			ci.draw_circle(p + Vector2(6, -4), 2.5, CardData.COL_INK)

# 敌方妖物：纯黑墨蚀刻剪影 + 无底座 + 琥珀微光眼（优先使用正式 PNG 贴图）
static func draw_enemy(ci: CanvasItem, center: Vector2, kind: String, hp_ratio: float, flash: float, wobble: float, frozen: bool, scale_mult: float = 1.0) -> void:
	var p := center + Vector2(sin(wobble) * 3.0, absf(cos(wobble * 1.4)) * -4.0)
	var tex := get_tex("res://assets/enemies/%s.png" % kind)
	if tex != null:
		var sz := (144.0 if kind == "boss" else 94.0) * scale_mult
		if kind == "boss":
			ci.draw_arc(p, 54.0 * scale_mult, 0.0, TAU, 28, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.55), 2.0)
		var rect := Rect2(p.x - sz * 0.5, p.y - sz * 0.52, sz, sz)
		var tint := Color.WHITE
		if frozen:
			tint = Color(0.68, 0.86, 1.05, 1.0)
		if flash > 0.02:
			tint = tint.lerp(Color(1.75, 1.65, 1.45, 1.0), clampf(flash, 0.0, 1.0))
		ci.draw_texture_rect(tex, rect, false, tint)
		var bw_tex := (68.0 if kind == "boss" else 46.0) * scale_mult
		var by_tex := p.y + (55.0 if kind == "boss" else 37.0) * scale_mult
		ci.draw_rect(Rect2(p.x - bw_tex * 0.5, by_tex, bw_tex, 5.5), Color(0, 0, 0, 0.78), true)
		var fill_tex := CardData.COL_WAX_LIGHT if kind == "boss" else CardData.COL_BRASS_LIGHT
		ci.draw_rect(Rect2(p.x - bw_tex * 0.5, by_tex, bw_tex * clampf(hp_ratio, 0.0, 1.0), 5.5), fill_tex, true)
		return
	var ink := CardData.COL_INK.lerp(CardData.COL_IVORY_LIGHT, clampf(flash, 0.0, 1.0))
	if frozen:
		ink = ink.lerp(CardData.COL_ICE, 0.45)
	var eye := CardData.COL_ICE if frozen else (CardData.COL_WAX_LIGHT if kind == "boss" else CardData.COL_AMBER)

	match kind:
		"boss":
			var s := 1.45
			var body := PackedVector2Array([
				p + Vector2(-24, 18) * s, p + Vector2(-28, -8) * s, p + Vector2(-16, -24) * s,
				p + Vector2(0, -18) * s, p + Vector2(16, -24) * s, p + Vector2(28, -8) * s, p + Vector2(24, 18) * s
			])
			ci.draw_colored_polygon(body, ink)
			ci.draw_line(p + Vector2(-14, -22) * s, p + Vector2(-28, -36) * s, ink, 4.5)
			ci.draw_line(p + Vector2(14, -22) * s, p + Vector2(28, -36) * s, ink, 4.5)
			ci.draw_arc(p, 38.0, 0.0, TAU, 28, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.65), 2.0)
			ci.draw_circle(p + Vector2(-8, -10) * s, 4.2, eye)
			ci.draw_circle(p + Vector2(8, -10) * s, 4.2, eye)
		"hound":
			var hb := PackedVector2Array([p + Vector2(-26, 6), p + Vector2(-18, -12), p + Vector2(6, -12), p + Vector2(24, -4), p + Vector2(18, 12), p + Vector2(-18, 14)])
			ci.draw_colored_polygon(hb, ink)
			ci.draw_line(p + Vector2(-24, 0), p + Vector2(-34, -10), ink, 3.0)
			ci.draw_circle(p + Vector2(12, -5), 2.8, eye)
		"raven":
			var rb := PackedVector2Array([p + Vector2(0, -18), p + Vector2(30, -8), p + Vector2(10, 12), p + Vector2(-10, 12), p + Vector2(-30, -8)])
			ci.draw_colored_polygon(rb, ink)
			ci.draw_circle(p + Vector2(-5, -4), 2.6, eye)
			ci.draw_circle(p + Vector2(5, -4), 2.6, eye)
		_:
			var fb := PackedVector2Array([p + Vector2(-16, 18), p + Vector2(-18, -8), p + Vector2(-8, -22), p + Vector2(8, -22), p + Vector2(18, -8), p + Vector2(16, 18)])
			ci.draw_colored_polygon(fb, ink)
			ci.draw_line(p + Vector2(-8, -20), p + Vector2(-16, -30), ink, 3.0)
			ci.draw_line(p + Vector2(8, -20), p + Vector2(16, -30), ink, 3.0)
			ci.draw_line(p + Vector2(-18, -2), p + Vector2(-28, -10), ink, 2.5)
			ci.draw_line(p + Vector2(18, -2), p + Vector2(28, -10), ink, 2.5)
			ci.draw_circle(p + Vector2(-6, -10), 2.8, eye)
			ci.draw_circle(p + Vector2(6, -10), 2.8, eye)

	# 简洁血条
	var bw := 58.0 if kind == "boss" else 42.0
	var by := p.y + (34.0 if kind == "boss" else 23.0)
	ci.draw_rect(Rect2(p.x - bw * 0.5, by, bw, 5.0), Color(0, 0, 0, 0.72), true)
	var fill_col := CardData.COL_WAX_LIGHT if kind == "boss" else CardData.COL_BRASS_LIGHT
	ci.draw_rect(Rect2(p.x - bw * 0.5, by, bw * clampf(hp_ratio, 0.0, 1.0), 5.0), fill_col, true)

# 闪电折线特效
static func draw_lightning(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, width: float, seed_val: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var steps := 6
	var prev := a
	var dir := (b - a).normalized()
	var perp := Vector2(-dir.y, dir.x)
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var pt := a.lerp(b, t)
		if i < steps:
			pt += perp * rng.randf_range(-16.0, 16.0)
		ci.draw_line(prev, pt, Color(col.r, col.g, col.b, 0.35), width * 2.4)
		ci.draw_line(prev, pt, col, width)
		prev = pt
