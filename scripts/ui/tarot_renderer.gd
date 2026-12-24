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
static func draw_text_outlined(ci: CanvasItem, font: Font, center: Vector2, text: String, size: int, col: Color, outline_col: Color = Color(0.04, 0.035, 0.03, 0.92), outline_px: float = 2.0) -> void:
	if font == null or text == "":
		return
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var ascent := font.get_ascent(size)
	var pos := Vector2(center.x - w * 0.5, center.y + ascent * 0.35)
	var ocol := Color(outline_col.r, outline_col.g, outline_col.b, outline_col.a * col.a)
	if outline_px > 0.1:
		ci.draw_string(font, pos + Vector2(-outline_px, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ocol)
		ci.draw_string(font, pos + Vector2(outline_px, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ocol)
		ci.draw_string(font, pos + Vector2(0, -outline_px), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ocol)
		ci.draw_string(font, pos + Vector2(0, outline_px), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ocol)
		ci.draw_string(font, pos + Vector2(outline_px * 0.7, outline_px * 0.9), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ocol)
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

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

# 我方守卫：象牙白石雕半身像 + 方形石座（带待机呼吸微动、攻击后坐力、上位双色光环轨道灵珠与★★★冠冕）
static func draw_guardian(ci: CanvasItem, center: Vector2, unit_id: String, tier: int, kick: float, flash: float, sprite_size: float = 104.0, anim_t: float = 0.0, recoil: Vector2 = Vector2.ZERO, accent_col: Color = CardData.COL_GOLD_FX, star_level: int = 1, orb_cols: Array = []) -> void:
	var breathe := sin(anim_t * 2.8 + center.x * 0.02 + center.y * 0.015) * 2.4
	var squash := 1.0 + kick * 0.11
	var p := center + Vector2(0, -kick * 9.0 + breathe) + recoil * kick
	var eff_tier := maxi(tier, 2 if star_level >= 2 else 1)
	var tex := get_tex("res://assets/units/%s.png" % unit_id)
	if tex != null:
		ci.draw_circle(center + Vector2(0, sprite_size * 0.28), sprite_size * 0.34, Color(0, 0, 0, 0.42))
		if eff_tier >= 2:
			var halo_c := center + Vector2(0, sprite_size * 0.20)
			var pulse := 0.58 + 0.30 * sin(anim_t * 4.2)
			var ring_col := accent_col if accent_col != CardData.COL_GOLD_FX else CardData.COL_GOLD_FX
			ci.draw_arc(halo_c, sprite_size * 0.50, 0.0, TAU, 36, Color(ring_col.r, ring_col.g, ring_col.b, 0.32 * pulse), 6.0 if star_level >= 3 else 5.0)
			ci.draw_arc(halo_c, sprite_size * 0.47, 0.0, TAU, 36, Color(ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).r, ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).g, ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).b, 0.90 * pulse), 2.5 if star_level >= 3 else 2.2)
			if star_level >= 3:
				ci.draw_arc(halo_c, sprite_size * 0.54, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.55 * pulse), 1.6)
			# 轨道属性灵珠（直观体现融合了哪些守卫元素）
			var count := orb_cols.size() if orb_cols.size() > 0 else 4
			for k in range(count):
				var ang := anim_t * (1.55 if star_level >= 3 else 1.15) + float(k) * (TAU / float(count))
				var op := halo_c + Vector2(cos(ang), sin(ang)) * (sprite_size * 0.48)
				var oc: Color = orb_cols[k] if k < orb_cols.size() else CardData.COL_GOLD_BRIGHT
				ci.draw_circle(op, 6.2, Color(oc.r, oc.g, oc.b, 0.35))
				ci.draw_circle(op, 4.0, oc)
				ci.draw_circle(op, 1.8, Color(1.0, 0.99, 0.92, 0.95))
		var w := sprite_size * squash
		var h := sprite_size * (1.0 + kick * 0.06)
		var rect := Rect2(p.x - w * 0.5, p.y - h * 0.54, w, h)
		var tint := Color.WHITE.lerp(Color(1.55, 1.48, 1.25, 1.0), clampf(flash, 0.0, 1.0))
		ci.draw_texture_rect(tex, rect, false, tint)
		if star_level >= 3:
			var cp := p + Vector2(0, -h * 0.47)
			var cw := 26.0
			var crown := PackedVector2Array([
				cp + Vector2(-cw * 0.5, 4.0),
				cp + Vector2(-cw * 0.58, -9.0),
				cp + Vector2(-cw * 0.22, -2.0),
				cp + Vector2(0.0, -14.0),
				cp + Vector2(cw * 0.22, -2.0),
				cp + Vector2(cw * 0.58, -9.0),
				cp + Vector2(cw * 0.5, 4.0),
			])
			ci.draw_colored_polygon(crown, CardData.COL_GOLD_BRIGHT)
			ci.draw_polyline(PackedVector2Array([crown[0], crown[1], crown[2], crown[3], crown[4], crown[5], crown[6], crown[0]]), Color(0.28, 0.16, 0.04, 0.85), 1.2)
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

# 敌方妖物：纯黑墨蚀刻剪影 + 无底座 + 动态压迫光环 + 状态环（支持重甲石魔/焚咒侍从/影魅分身/终局魔王）
static func draw_enemy(ci: CanvasItem, center: Vector2, kind: String, hp_ratio: float, flash: float, wobble: float, frozen: bool, scale_mult: float = 1.0, rooted: bool = false, vuln: bool = false) -> void:
	var is_boss := (kind == "boss" or kind == "boss_final")
	var sway_x := sin(wobble) * (5.5 if (kind == "raven" or kind == "wraith") else (1.8 if kind == "golem" else 3.2))
	var hop_y := sin(wobble * 1.1) * -6.0 if kind == "wraith" else absf(cos(wobble * 1.4)) * (-7.0 if kind == "hound" else (-2.5 if kind == "golem" else -4.5))
	var p := center + Vector2(sway_x, hop_y)
	var tex := get_tex("res://assets/enemies/%s.png" % kind)
	if tex != null:
		var base_sz := 108.0
		match kind:
			"boss_final":
				base_sz = 184.0
			"boss":
				base_sz = 164.0
			"golem":
				base_sz = 122.0
			"acolyte":
				base_sz = 110.0
			"wraith":
				base_sz = 104.0
		var sz := base_sz * scale_mult
		var hit_sc := 1.0 + flash * 0.14
		ci.draw_circle(center + Vector2(0, sz * 0.28), sz * 0.30, Color(0, 0, 0, 0.46))
		if kind == "boss_final":
			var bp := 0.6 + 0.4 * sin(wobble * 1.6)
			ci.draw_arc(p, 74.0 * scale_mult, 0.0, TAU, 40, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.36 * bp), 7.5)
			ci.draw_arc(p, 68.0 * scale_mult, 0.0, TAU, 40, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.78 * bp), 2.4)
			for k in range(4):
				var ang := wobble * 0.6 + float(k) * (PI * 0.5)
				draw_diamond(ci, p + Vector2(cos(ang), sin(ang)) * (68.0 * scale_mult), 5.0, CardData.COL_GOLD_BRIGHT)
		elif kind == "boss":
			var bp := 0.6 + 0.4 * sin(wobble * 1.5)
			ci.draw_arc(p, 64.0 * scale_mult, 0.0, TAU, 36, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.35 * bp), 6.5)
			ci.draw_arc(p, 60.0 * scale_mult, 0.0, TAU, 36, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.85 * bp), 2.4)
		elif kind == "golem":
			ci.draw_arc(center + Vector2(0, sz * 0.24), sz * 0.36, 0.0, TAU, 24, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 2.6)
		elif kind == "acolyte":
			var ap := 0.5 + 0.5 * sin(wobble * 2.2)
			ci.draw_arc(p, sz * 0.38, 0.0, TAU, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.36 * ap), 2.2)
		if frozen:
			ci.draw_arc(center + Vector2(0, sz * 0.24), sz * 0.34, 0.0, TAU, 24, Color(CardData.COL_ICE.r, CardData.COL_ICE.g, CardData.COL_ICE.b, 0.75), 2.6)
		if rooted:
			ci.draw_arc(center + Vector2(0, sz * 0.24), sz * 0.40, 0.0, TAU, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.85), 3.0)
		if vuln:
			draw_diamond(ci, p + Vector2(0, -sz * 0.46), 7.5, CardData.COL_GOLD_BRIGHT)
		var draw_sz := sz * hit_sc
		var rect := Rect2(p.x - draw_sz * 0.5, p.y - draw_sz * 0.52, draw_sz, draw_sz)
		var tint := Color(1.0, 1.0, 1.0, 0.90 if kind == "wraith" else 1.0)
		if frozen:
			tint = Color(0.68, 0.88, 1.12, tint.a)
		if flash > 0.02:
			tint = tint.lerp(Color(1.9, 1.75, 1.5, tint.a), clampf(flash, 0.0, 1.0))
		ci.draw_texture_rect(tex, rect, false, tint)
		var bw_tex := (96.0 if kind == "boss_final" else (84.0 if kind == "boss" else (64.0 if kind == "golem" else 56.0))) * scale_mult
		var bh_tex := 9.0 if is_boss else 6.5
		var by_tex := p.y + (68.0 if kind == "boss_final" else (60.0 if kind == "boss" else (46.0 if kind == "golem" else 41.0))) * scale_mult
		ci.draw_rect(Rect2(p.x - bw_tex * 0.5 - 1.5, by_tex - 1.5, bw_tex + 3.0, bh_tex + 3.0), Color(0.03, 0.02, 0.02, 0.92), true)
		var fill_tex := CardData.COL_WAX_LIGHT if is_boss else (CardData.COL_BRASS_LIGHT if kind == "golem" else CardData.COL_GOLD_FX)
		ci.draw_rect(Rect2(p.x - bw_tex * 0.5, by_tex, bw_tex * clampf(hp_ratio, 0.0, 1.0), bh_tex), fill_tex, true)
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

# ── Ornate Vintage Tarot UI Chrome (消灭廉价纯色矩形与错位系统 Emoji) ─────────
static func draw_ornate_panel(ci: CanvasItem, rect: Rect2, top_col: Color, bot_col: Color, rim_col: Color = CardData.COL_BRASS, corner_gems: bool = true) -> void:
	# 外投影
	var sh := rect.grow(2.0)
	sh.position += Vector2(0, 4.0)
	ci.draw_rect(sh, Color(0, 0, 0, 0.56), true)
	# 双段质感渐变底色
	var half_h := rect.size.y * 0.46
	ci.draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, half_h), top_col, true)
	ci.draw_rect(Rect2(rect.position.x, rect.position.y + half_h, rect.size.x, rect.size.y - half_h), bot_col, true)
	# 顶部金属高光倒角 & 底部暗倒角
	ci.draw_line(rect.position + Vector2(3, 2), Vector2(rect.end.x - 3, rect.position.y + 2), Color(1.0, 0.94, 0.78, 0.22), 1.6)
	ci.draw_line(Vector2(rect.position.x + 3, rect.end.y - 2), rect.end + Vector2(-3, -2), Color(0.0, 0.0, 0.0, 0.48), 1.8)
	# 双层黄铜雕花边
	ci.draw_rect(rect, rim_col, false, 2.4)
	if rect.size.y >= 34.0:
		ci.draw_rect(rect.grow(-4.0), Color(rim_col.r, rim_col.g, rim_col.b, 0.42), false, 1.1)
	if corner_gems:
		var pts := [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]
		for p: Vector2 in pts:
			draw_diamond(ci, p, 4.8, rim_col)
			draw_diamond(ci, p, 2.2, CardData.COL_GOLD_BRIGHT)

static func draw_inscription_banner(ci: CanvasItem, rect: Rect2, tint: Color = Color.WHITE, alpha: float = 1.0) -> void:
	var tex := get_tex("res://assets/ui/ui_banner_scroll.png")
	if tex != null:
		var dst := rect.grow_individual(12.0, 5.0, 12.0, 5.0)
		var sh := dst
		sh.position += Vector2(0.0, 2.5)
		ci.draw_texture_rect(tex, sh, false, Color(0.0, 0.0, 0.0, 0.52 * alpha))
		ci.draw_texture_rect(tex, dst, false, Color(tint.r, tint.g, tint.b, tint.a * alpha))
	else:
		draw_ornate_panel(ci, rect, Color("241E17"), Color("14110D"), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, alpha), false)

static func draw_ornate_button(ci: CanvasItem, rect: Rect2, font: Font, label: String, font_size: int, style: String, enabled: bool, glow: float = 0.0, icon: String = "") -> void:
	var txt_c := CardData.COL_IVORY_LIGHT
	var tint := Color.WHITE
	if not enabled:
		tint = Color(0.56, 0.54, 0.52, 0.88)
		txt_c = Color("8C8375")
	elif style == "crimson":
		tint = Color(1.08, 1.02, 1.0, 1.0) if glow > 0.2 else Color.WHITE
		txt_c = CardData.COL_GOLD_BRIGHT
	elif style == "gold":
		tint = Color(1.18, 1.08, 0.88, 1.0)
		txt_c = CardData.COL_GOLD_BRIGHT
	elif style == "slate":
		tint = Color(0.95, 0.93, 0.90, 1.0)
		txt_c = CardData.COL_IVORY_LIGHT

	var aspect := rect.size.x / maxf(1.0, rect.size.y)
	var tex_path := "res://assets/ui/ui_btn_brass.png"
	if style == "crimson":
		tex_path = "res://assets/ui/ui_btn_crimson.png"
	elif aspect <= 2.75:
		tex_path = "res://assets/ui/ui_btn_small.png"
	var tex := get_tex(tex_path)

	if tex != null:
		var pad_x := 11.0 if aspect > 2.75 else 3.5
		var pad_y := 4.5 if rect.size.y >= 42.0 else 3.0
		var dst := rect.grow_individual(pad_x, pad_y, pad_x, pad_y)
		if glow > 0.05 and enabled:
			var gcol := CardData.COL_GOLD_BRIGHT if style == "gold" else CardData.COL_GOLD_FX
			var gc := rect.get_center()
			ci.draw_circle(gc, rect.size.y * 0.72, Color(gcol.r, gcol.g, gcol.b, 0.16 * glow))
			ci.draw_circle(gc + Vector2(-rect.size.x * 0.26, 0.0), rect.size.y * 0.52, Color(gcol.r, gcol.g, gcol.b, 0.12 * glow))
			ci.draw_circle(gc + Vector2(rect.size.x * 0.26, 0.0), rect.size.y * 0.52, Color(gcol.r, gcol.g, gcol.b, 0.12 * glow))
		var sh := dst
		sh.position += Vector2(0.0, 3.0)
		ci.draw_texture_rect(tex, sh, false, Color(0.0, 0.0, 0.0, 0.54))
		ci.draw_texture_rect(tex, dst, false, tint)
	else:
		var top_c := Color("2A241D")
		var bot_c := Color("181410")
		var rim_c := CardData.COL_BRASS_LIGHT
		if style == "crimson" and enabled:
			top_c = Color("5A1B19"); bot_c = Color("2E0D0C"); rim_c = CardData.COL_GOLD_BRIGHT
		draw_ornate_panel(ci, rect, top_c, bot_c, rim_c, rect.size.y >= 42.0)

	var text_center := rect.get_center()
	if icon != "":
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x if font != null else 0.0
		var icon_x := text_center.x - tw * 0.5 - 12.0
		text_center.x += 9.0
		match icon:
			"swords":
				draw_icon_swords(ci, Vector2(icon_x, text_center.y), 9.0, txt_c)
			"cards":
				draw_icon_cards(ci, Vector2(icon_x, text_center.y), 9.0, txt_c)
			"bolt":
				draw_icon_bolt(ci, Vector2(icon_x, text_center.y), 9.0, txt_c)
	draw_text_outlined(ci, font, text_center, label, font_size, txt_c, Color(0.04, 0.025, 0.015, 0.96), 1.5)

static func draw_ornate_hp_bar(ci: CanvasItem, font: Font, rect: Rect2, hp: int, max_hp: int) -> void:
	var ratio := clampf(float(hp) / maxf(1.0, float(max_hp)), 0.0, 1.0)
	var housing := get_tex("res://assets/ui/ui_btn_brass.png")
	if housing != null:
		var hdst := rect.grow_individual(12.0, 5.0, 12.0, 5.0)
		var sh := hdst
		sh.position += Vector2(0.0, 2.5)
		ci.draw_texture_rect(housing, sh, false, Color(0.0, 0.0, 0.0, 0.55))
		ci.draw_texture_rect(housing, hdst, false, Color(0.95, 0.92, 0.88, 1.0))
	else:
		ci.draw_rect(rect, Color("14110F"), true)
	# 雕花暗槽内嵌猩红珐琅血条
	var inner := Rect2(rect.position.x + 14.0, rect.position.y + 5.0, rect.size.x - 28.0, rect.size.y - 10.0)
	ci.draw_rect(inner, Color(0.07, 0.04, 0.04, 0.92), true)
	var fill_w := inner.size.x * ratio
	if fill_w > 1.0:
		var fr := Rect2(inner.position.x, inner.position.y, fill_w, inner.size.y)
		ci.draw_rect(Rect2(fr.position.x, fr.position.y, fr.size.x, fr.size.y * 0.48), Color("C43232"), true)
		ci.draw_rect(Rect2(fr.position.x, fr.position.y + fr.size.y * 0.48, fr.size.x, fr.size.y * 0.52), Color("7A1616"), true)
		ci.draw_line(fr.position + Vector2(1.0, 1.0), Vector2(fr.end.x - 1.0, fr.position.y + 1.0), Color(1.0, 0.82, 0.72, 0.48), 1.3)
	ci.draw_rect(inner, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.78), false, 1.1)
	draw_text_outlined(ci, font, rect.get_center(), "道心 %d" % hp, 16, CardData.COL_IVORY_LIGHT, Color(0.05, 0.02, 0.02, 0.95), 1.5)

static func draw_mana_orb(ci: CanvasItem, font: Font, center: Vector2, r: float, mana_val: int) -> void:
	# 浑天仪鎏金灵气星盘宝珠
	ci.draw_circle(center + Vector2(0.0, 2.5), r + 3.0, Color(0.0, 0.0, 0.0, 0.58))
	ci.draw_circle(center, r + 4.5, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14))
	ci.draw_circle(center, r, Color("22170B"))
	ci.draw_circle(center, r * 0.82, Color("4D3514"))
	ci.draw_circle(center, r * 0.58, Color(0.74, 0.54, 0.20, 0.46))
	ci.draw_circle(center + Vector2(-r * 0.18, -r * 0.22), r * 0.36, Color(1.0, 0.90, 0.58, 0.42))
	ci.draw_arc(center, r, 0.0, TAU, 32, CardData.COL_BRASS_LIGHT, 2.6)
	ci.draw_arc(center, r - 3.2, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.62), 1.2)
	# 四向星盘菱形刻度
	for k in range(4):
		var ang := float(k) * PI * 0.5
		var tip := center + Vector2(cos(ang), sin(ang)) * (r + 1.5)
		draw_diamond(ci, tip, 3.0, CardData.COL_GOLD_BRIGHT)
	draw_text_outlined(ci, font, center, str(mana_val), 20, CardData.COL_GOLD_BRIGHT, Color(0.05, 0.03, 0.01, 0.96), 1.6)
static func draw_icon_swords(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	ci.draw_line(c + Vector2(-s, s), c + Vector2(s, -s), col, 2.4)
	ci.draw_line(c + Vector2(s, s), c + Vector2(-s, -s), col, 2.4)
	ci.draw_line(c + Vector2(-s * 0.75, s * 0.25), c + Vector2(-s * 0.25, s * 0.75), col, 2.2)
	ci.draw_line(c + Vector2(s * 0.75, s * 0.25), c + Vector2(s * 0.25, s * 0.75), col, 2.2)

static func draw_icon_bolt(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array([
		c + Vector2(s * 0.15, -s),
		c + Vector2(-s * 0.55, s * 0.05),
		c + Vector2(s * 0.05, s * 0.05),
		c + Vector2(-s * 0.18, s),
		c + Vector2(s * 0.58, -s * 0.08),
		c + Vector2(-s * 0.02, -s * 0.08),
	])
	ci.draw_colored_polygon(pts, col)

static func draw_icon_cards(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	ci.draw_rect(Rect2(c.x - s * 0.75, c.y - s * 0.75, s * 0.95, s * 1.35), col, false, 1.8)
	ci.draw_rect(Rect2(c.x - s * 0.18, c.y - s * 0.55, s * 0.95, s * 1.35), CardData.COL_SLATE_DARK, true)
	ci.draw_rect(Rect2(c.x - s * 0.18, c.y - s * 0.55, s * 0.95, s * 1.35), col, false, 1.8)

static func draw_icon_star(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	var outer := PackedVector2Array([
		c + Vector2(0, -s * 1.18), c + Vector2(s * 0.40, -s * 0.40),
		c + Vector2(s * 1.18, 0), c + Vector2(s * 0.40, s * 0.40),
		c + Vector2(0, s * 1.18), c + Vector2(-s * 0.40, s * 0.40),
		c + Vector2(-s * 1.18, 0), c + Vector2(-s * 0.40, -s * 0.40),
	])
	ci.draw_colored_polygon(outer, Color(col.r, col.g, col.b, col.a * 0.28))
	var pts := PackedVector2Array([
		c + Vector2(0, -s), c + Vector2(s * 0.34, -s * 0.34),
		c + Vector2(s, 0), c + Vector2(s * 0.34, s * 0.34),
		c + Vector2(0, s), c + Vector2(-s * 0.34, s * 0.34),
		c + Vector2(-s, 0), c + Vector2(-s * 0.34, -s * 0.34),
	])
	ci.draw_colored_polygon(pts, col)

# 3D 卡牌反转过零点破光十字剑芒（发卡 / 择牌 / 翻牌 / 融合反转通用）
static func draw_flip_flash(ci: CanvasItem, center: Vector2, h: float, intensity: float, col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	var a := clampf(intensity, 0.0, 1.0)
	if a <= 0.02:
		return
	var vh := h * (0.62 + 0.55 * a)
	var hw := h * (0.28 + 0.34 * a)
	# 垂直亮金破光柱
	ci.draw_line(center + Vector2(0, -vh), center + Vector2(0, vh), Color(col.r, col.g, col.b, 0.34 * a), 14.0 * a + 2.0)
	ci.draw_line(center + Vector2(0, -vh * 0.88), center + Vector2(0, vh * 0.88), Color(1.0, 0.99, 0.92, 0.92 * a), 3.6 * a + 1.0)
	# 水平星芒
	ci.draw_line(center + Vector2(-hw, 0), center + Vector2(hw, 0), Color(col.r, col.g, col.b, 0.30 * a), 8.0 * a + 1.5)
	ci.draw_line(center + Vector2(-hw * 0.82, 0), center + Vector2(hw * 0.82, 0), Color(1.0, 0.99, 0.92, 0.85 * a), 2.2 * a + 0.8)
	# 四角星尘
	var off := h * (0.24 + (1.0 - a) * 0.22)
	for d: Vector2 in [Vector2(-off * 0.72, -off * 0.55), Vector2(off * 0.72, -off * 0.55), Vector2(-off * 0.65, off * 0.55), Vector2(off * 0.65, off * 0.55)]:
		draw_icon_star(ci, center + d, 5.5 * a + 2.0, Color(col.r, col.g, col.b, 0.88 * a))

# 复古塔罗融合属性详卡（悬停场上任意守卫时在侧边展示）
static func draw_fusion_inspector(ci: CanvasItem, font: Font, rect: Rect2, title: String, star_level: int, sources_text: String, stats: Dictionary, accent_col: Color, dmg_mult: float = 1.0) -> void:
	var top_c := Color("351A16") if star_level >= 3 else (Color("2D2218") if star_level >= 2 else Color("231E18"))
	var bot_c := Color("190B09") if star_level >= 3 else (Color("17120D") if star_level >= 2 else Color("14110E"))
	var rim_c := CardData.COL_GOLD_BRIGHT if star_level >= 3 else (accent_col if star_level >= 2 else CardData.COL_BRASS)
	draw_ornate_panel(ci, rect, top_c, bot_c, rim_c, true)
	var cx := rect.get_center().x
	# 顶部星阶与尊称
	var sy := rect.position.y + 22.0
	var star_gap := 15.0
	var sx0 := cx - float(star_level - 1) * star_gap * 0.5
	for i in range(star_level):
		draw_icon_star(ci, Vector2(sx0 + float(i) * star_gap, sy), 6.4, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_BRASS_LIGHT)
	draw_text_outlined(ci, font, Vector2(cx, rect.position.y + 46.0), title, 20, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_IVORY_LIGHT)
	if sources_text != "":
		draw_text_outlined(ci, font, Vector2(cx, rect.position.y + 68.0), sources_text, 12, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.95), Color(0.04, 0.03, 0.02, 0.9), 1.0)
	var div_y := rect.position.y + (82.0 if sources_text != "" else 66.0)
	ci.draw_line(Vector2(rect.position.x + 14.0, div_y), Vector2(rect.end.x - 14.0, div_y), Color(rim_c.r, rim_c.g, rim_c.b, 0.55), 1.2)
	# 核心数值行
	var dmg_val := int(roundf(float(stats.get("dmg", 0.0)) * dmg_mult))
	var rate_val := float(stats.get("rate", 1.0))
	var rng_val := float(stats.get("range", 2.0))
	var cols_x := [rect.position.x + rect.size.x * 0.20, rect.position.x + rect.size.x * 0.52, rect.position.x + rect.size.x * 0.82]
	var labels := ["伤害", "间隔", "射程"]
	var vals := [str(dmg_val), "%.2fs" % rate_val, "%.1f格" % rng_val]
	for k in range(3):
		draw_text_outlined(ci, font, Vector2(cols_x[k], div_y + 18.0), labels[k], 12, CardData.COL_IVORY_SHADOW, Color(0.04, 0.03, 0.02, 0.9), 0.9)
		draw_text_outlined(ci, font, Vector2(cols_x[k], div_y + 38.0), vals[k], 16, CardData.COL_GOLD_BRIGHT if k == 0 and star_level >= 2 else CardData.COL_IVORY_LIGHT, Color(0.04, 0.03, 0.02, 0.9), 1.2)
	# 继承特性列表
	var traits: Array = stats.get("traits", [])
	var badges: Array = stats.get("badges", [])
	if traits.is_empty():
		var sh := str(stats.get("short", ""))
		if sh != "":
			traits = [sh]
	var ty := div_y + 62.0
	for ti in range(mini(traits.size(), 4)):
		var pill_r := Rect2(rect.position.x + 14.0, ty, rect.size.x - 28.0, 22.0)
		var b_str: String = str(badges[ti]) if ti < badges.size() else ""
		var bc: Color = CardData.BADGE_COLORS.get(b_str, accent_col)
		ci.draw_rect(pill_r, Color(0.09, 0.075, 0.06, 0.92), true)
		ci.draw_rect(pill_r, Color(bc.r, bc.g, bc.b, 0.72), false, 1.2)
		if b_str != "":
			ci.draw_rect(Rect2(pill_r.position.x + 2.0, pill_r.position.y + 2.0, 20.0, 18.0), Color(bc.r, bc.g, bc.b, 0.25), true)
			draw_text_outlined(ci, font, Vector2(pill_r.position.x + 12.0, pill_r.get_center().y), b_str, 12, bc, Color(0.04, 0.03, 0.02, 0.9), 0.9)
		draw_text_outlined(ci, font, Vector2(pill_r.get_center().x + (8.0 if b_str != "" else 0.0), pill_r.get_center().y), str(traits[ti]), 12, CardData.COL_IVORY_LIGHT, Color(0.04, 0.03, 0.02, 0.9), 1.0)
		ty += 26.0
