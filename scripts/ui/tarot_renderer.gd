class_name TarotRenderer
extends RefCounted

static var _tex_cache: Dictionary = {}
static var _mesh_indices: PackedInt32Array = PackedInt32Array()
static var _mesh_pts: PackedVector2Array = PackedVector2Array()
static var _mesh_uvs: PackedVector2Array = PackedVector2Array()
static var _mesh_cols: PackedColorArray = PackedColorArray()

# 中文像素级智能折行（严格执行避头尾标点禁则，消灭句号/逗号掉行首）
static func wrap_cn_text(font: Font, text: String, font_size: int, max_width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	if text == "":
		return lines
	const NO_START := "，。！？；：、」』）》—…·,.;:!?)】"
	const NO_END := "「『（《(【"
	for raw_para: String in text.split("\n"):
		if raw_para == "":
			lines.append("")
			continue
		var cur := ""
		var n := raw_para.length()
		for i in range(n):
			var ch := raw_para.substr(i, 1)
			var candidate := cur + ch
			var w := font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x if font != null else float(candidate.length() * font_size)
			if cur != "" and w > max_width:
				# 若当前字符属于禁置行首标点，允许轻微溢出留在上一行尾
				if NO_START.contains(ch):
					lines.append(candidate)
					cur = ""
					continue
				# 若上一行末尾是左引号/左括号，将其挪到下一行首
				var last_ch := cur.substr(cur.length() - 1, 1)
				if cur.length() > 1 and NO_END.contains(last_ch):
					lines.append(cur.substr(0, cur.length() - 1))
					cur = last_ch + ch
				else:
					lines.append(cur)
					cur = ch
			else:
				cur = candidate
		if cur != "":
			lines.append(cur)
	return lines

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

# 盖卡翻开正面（大尺寸展示正式卡面 + 高对比大号卡名与重点效果徽章）
static func draw_trap_card_face(ci: CanvasItem, rect: Rect2, trap_id: String, roman: String, title: String, font: Font, alpha: float, chain_level: int) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if rect.size.x <= 1.0 or a <= 0.01:
		return
	var shadow_r := rect
	shadow_r.position += Vector2(0, 5)
	ci.draw_rect(shadow_r, Color(0, 0, 0, 0.56 * a), true)
	var rim := CardData.COL_GOLD_BRIGHT if chain_level >= 2 else CardData.COL_GOLD_FX
	var rim_c := Color(rim.r, rim.g, rim.b, a)
	var effect_txt := str(CardData.CARDS.get(trap_id, {}).get("short", ""))
	var tex: Texture2D = get_tex("res://assets/cards/%s.png" % trap_id) if trap_id != "" else null
	if tex != null:
		ci.draw_texture_rect(tex, rect, false, Color(1.08, 1.04, 0.98, a))
		ci.draw_rect(rect, rim_c, false, 3.0 if chain_level >= 2 else 2.2)
		if font != null and rect.size.x > 64.0:
			var r_bar := Rect2(rect.get_center().x - 24.0, rect.position.y + 5.0, 48.0, 18.0)
			ci.draw_rect(r_bar, Color(0.06, 0.05, 0.04, 0.88 * a), true)
			draw_text_outlined(ci, font, r_bar.get_center(), roman, 12, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a), Color(0.03, 0.02, 0.02, a), 1.2)
			var bh := 48.0 if effect_txt != "" else 26.0
			var t_bar := Rect2(rect.position.x + 3.0, rect.end.y - bh - 3.0, rect.size.x - 6.0, bh)
			ci.draw_rect(t_bar, Color(0.06, 0.045, 0.04, 0.93 * a), true)
			ci.draw_line(t_bar.position, Vector2(t_bar.end.x, t_bar.position.y), rim_c, 1.4)
			draw_text_outlined(ci, font, Vector2(rect.get_center().x, t_bar.position.y + 17.0), title, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a), Color(0.03, 0.02, 0.02, a), 2.0)
			if effect_txt != "":
				draw_text_outlined(ci, font, Vector2(rect.get_center().x, t_bar.position.y + 42.0), effect_txt, 17, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, a), Color(0.03, 0.02, 0.02, a), 1.7)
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
		draw_text_outlined(ci, font, Vector2(rect.get_center().x, rect.position.y + 18.0), roman, 11, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a), Color(0.03, 0.02, 0.02, a), 1.1)
		draw_text_outlined(ci, font, Vector2(rect.get_center().x, rect.end.y - 11.0), title, 12, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, a), Color(0.03, 0.02, 0.02, a), 1.1)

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
	var phase_off := center.x * 0.021 + center.y * 0.017
	var breathe_wave := sin(anim_t * 3.1 + phase_off)
	var breathe_y := breathe_wave * (4.2 if star_level >= 3 else 3.0)
	var sway_x := cos(anim_t * 1.55 + phase_off) * (2.4 if star_level >= 2 else 1.5)
	var ult_leap := -clampf(flash, 0.0, 1.0) * 12.0
	var lunge := recoil * kick * 1.85
	var p := center + Vector2(sway_x, -kick * 12.0 + breathe_y + ult_leap) + lunge
	var eff_tier := maxi(tier, 2 if star_level >= 2 else 1)
	var tex: Texture2D = null
	if star_level >= 3:
		tex = get_tex("res://assets/units/%s_t3.png" % unit_id)
	if tex == null:
		tex = get_tex("res://assets/units/%s.png" % unit_id)
	if tex != null:
		# 动态脚底投影（随浮空与跳跃动态缩放）
		var lift_f := clampf((-breathe_y + kick * 12.0 - ult_leap) / 28.0, -0.15, 1.0)
		ci.draw_circle(center + Vector2(sway_x * 0.4, sprite_size * 0.28), sprite_size * (0.34 - lift_f * 0.08), Color(0, 0, 0, 0.44 - lift_f * 0.14))
		# 奥义释放时的垂直圣光柱
		if flash > 0.25:
			var fa := clampf((flash - 0.25) / 0.75, 0.0, 1.0)
			var beam_w := sprite_size * (0.42 + (1.0 - fa) * 0.28)
			ci.draw_rect(Rect2(p.x - beam_w * 0.5, p.y - sprite_size * 1.25, beam_w, sprite_size * 1.6), Color(accent_col.r, accent_col.g, accent_col.b, 0.26 * fa), true)
			ci.draw_arc(p, sprite_size * (0.58 + (1.0 - fa) * 0.25), 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * fa), 3.2)
		# 3阶冠位觉醒专属：背后旋转神圣光环与星芒射线
		if star_level >= 3:
			var divine_c := p + Vector2(0, -sprite_size * 0.14)
			var rot_a := anim_t * 0.95 + phase_off
			var r_out := sprite_size * 0.52
			ci.draw_arc(divine_c, r_out, 0.0, TAU, 40, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.34), 2.2)
			ci.draw_arc(divine_c, r_out * 0.84, 0.0, TAU, 36, Color(accent_col.r, accent_col.g, accent_col.b, 0.46), 1.6)
			for sp in range(8):
				var sa := rot_a + float(sp) * (TAU / 8.0)
				var s_dir := Vector2(cos(sa), sin(sa))
				ci.draw_line(divine_c + s_dir * (r_out * 0.76), divine_c + s_dir * (r_out * 1.14), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.52), 1.8)
		if eff_tier >= 2:
			var halo_c := center + Vector2(0, sprite_size * 0.20)
			var pulse := 0.58 + 0.30 * sin(anim_t * 4.2)
			var ring_col := accent_col if accent_col != CardData.COL_GOLD_FX else CardData.COL_GOLD_FX
			ci.draw_arc(halo_c, sprite_size * 0.50, 0.0, TAU, 36, Color(ring_col.r, ring_col.g, ring_col.b, 0.32 * pulse), 6.0 if star_level >= 3 else 5.0)
			ci.draw_arc(halo_c, sprite_size * 0.47, 0.0, TAU, 36, Color(ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).r, ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).g, ring_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55).b, 0.90 * pulse), 2.5 if star_level >= 3 else 2.2)
			if star_level >= 3:
				ci.draw_arc(halo_c, sprite_size * 0.55, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.62 * pulse), 1.8)
			# 轨道属性灵珠（直观体现融合了哪些守卫元素）
			var count := orb_cols.size() if orb_cols.size() > 0 else 4
			for k in range(count):
				var ang := anim_t * (1.65 if star_level >= 3 else 1.15) + float(k) * (TAU / float(count))
				var op := halo_c + Vector2(cos(ang), sin(ang)) * (sprite_size * 0.48)
				var oc: Color = orb_cols[k] if k < orb_cols.size() else CardData.COL_GOLD_BRIGHT
				ci.draw_circle(op, 6.2, Color(oc.r, oc.g, oc.b, 0.35))
				ci.draw_circle(op, 4.0, oc)
				ci.draw_circle(op, 1.8, Color(1.0, 0.99, 0.92, 0.95))
		# 呼吸挤压拉伸 + 攻击拉伸 + 奥义放大
		var breathe_sx := 1.0 + sin(anim_t * 3.1 + phase_off + 0.5) * 0.026
		var breathe_sy := 1.0 - sin(anim_t * 3.1 + phase_off + 0.5) * 0.026
		var ult_sc := 1.0 + clampf(flash, 0.0, 1.0) * 0.14
		var w := sprite_size * breathe_sx * (1.0 + kick * 0.15) * ult_sc
		var h := sprite_size * breathe_sy * (1.0 + kick * 0.07) * ult_sc
		var rect := Rect2(p.x - w * 0.5, p.y - h * 0.54, w, h)
		# 攻击瞬间的双层元素残影（Afterimage）
		if kick > 0.08:
			for gi in range(2, 0, -1):
				var g_off := -lunge * (0.45 * float(gi)) + Vector2(0, kick * 4.5 * float(gi))
				var g_rect := Rect2(rect.position + g_off, rect.size)
				var ga := clampf(kick * (0.36 if gi == 1 else 0.18), 0.0, 0.45)
				ci.draw_texture_rect(tex, g_rect, false, Color(accent_col.r, accent_col.g, accent_col.b, ga))
		var tint := Color.WHITE.lerp(Color(1.58, 1.50, 1.28, 1.0), clampf(flash, 0.0, 1.0))
		_draw_live_guardian_mesh(ci, tex, rect, tint, anim_t, phase_off, kick, recoil, star_level)
		# 3阶冠位觉醒持续上升的金色/元素星尘粒子
		if star_level >= 3:
			for mi in range(6):
				var mt := fmod(anim_t * 0.85 + float(mi) * 0.167 + phase_off * 0.1, 1.0)
				var mx := p.x + sin(float(mi) * 2.3 + anim_t * 2.2) * (sprite_size * 0.34)
				var my := p.y + sprite_size * 0.24 - mt * (sprite_size * 0.78)
				var ma := sin(mt * PI) * 0.88
				var mc := CardData.COL_GOLD_BRIGHT if mi % 2 == 0 else accent_col
				ci.draw_circle(Vector2(mx, my), 2.4 + (1.0 - mt) * 1.4, Color(mc.r, mc.g, mc.b, ma))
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


# 局部形变渲染：静态展示走 1 次 draw_texture_rect；动态场内守卫走 4×4 网格单次 canvas_item_add_triangle_array 批量提交（零每帧碎片 GC）
static func _draw_live_guardian_mesh(ci: CanvasItem, tex: Texture2D, rect: Rect2, tint: Color, anim_t: float, phase_off: float, kick: float, recoil: Vector2, star_level: int) -> void:
	if anim_t == 0.0 and kick <= 0.001:
		ci.draw_texture_rect(tex, rect, false, tint)
		return
	const GRID_N := 4
	var cols := GRID_N + 1
	var vcount := cols * cols
	if _mesh_indices.is_empty():
		_mesh_indices.resize(GRID_N * GRID_N * 6)
		var w_i := 0
		for iy in range(GRID_N):
			for ix in range(GRID_N):
				var i00 := iy * cols + ix
				var i10 := i00 + 1
				var i01 := i00 + cols
				var i11 := i01 + 1
				_mesh_indices[w_i] = i00
				_mesh_indices[w_i + 1] = i10
				_mesh_indices[w_i + 2] = i11
				_mesh_indices[w_i + 3] = i00
				_mesh_indices[w_i + 4] = i11
				_mesh_indices[w_i + 5] = i01
				w_i += 6
		_mesh_pts.resize(vcount)
		_mesh_uvs.resize(vcount)
		_mesh_cols.resize(vcount)

	var flap_amp := 1.45 if star_level >= 3 else (1.15 if star_level >= 2 else 0.85)
	var flap_spd := 3.8 if star_level >= 3 else 3.0
	var lean_dir := clampf(recoil.x * 0.08, -1.0, 1.0)
	var rw := rect.size.x
	var rh := rect.size.y
	var rx := rect.position.x
	var ry := rect.position.y

	for iy in range(cols):
		var v := float(iy) / float(GRID_N)
		var hem_mask := clampf((v - 0.50) / 0.50, 0.0, 1.0)
		var wing_v := clampf(1.0 - absf(v - 0.36) * 2.1, 0.0, 1.0)
		for ix in range(cols):
			var u := float(ix) / float(GRID_N)
			var dx_c := u - 0.5
			var wing_mask := clampf((absf(dx_c) - 0.16) / 0.34, 0.0, 1.0)
			var upper_wing := wing_mask * wing_v

			var vx := rx + u * rw
			var vy := ry + v * rh

			if upper_wing > 0.001:
				var flap_w := sin(anim_t * flap_spd + phase_off - absf(dx_c) * 2.6)
				vy += upper_wing * flap_w * rh * 0.055 * flap_amp
				vx += signf(dx_c) * upper_wing * cos(anim_t * flap_spd + phase_off) * rw * 0.022 * flap_amp

			if hem_mask > 0.001:
				var wind := sin(anim_t * 3.6 + v * 7.5 + u * 3.2 + phase_off)
				vx += hem_mask * wind * rw * 0.036 * (1.2 if star_level >= 2 else 0.9)
				vy += hem_mask * cos(anim_t * 3.6 + u * 5.0 + phase_off) * rh * 0.012

			if kick > 0.01:
				vx += (1.0 - v) * lean_dir * kick * rw * 0.14
				vy -= upper_wing * kick * rh * 0.045

			var idx := iy * cols + ix
			_mesh_pts[idx] = Vector2(vx, vy)
			_mesh_uvs[idx] = Vector2(u, v)
			_mesh_cols[idx] = tint

	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(),
		_mesh_indices,
		_mesh_pts,
		_mesh_cols,
		_mesh_uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		tex.get_rid()
	)

# 敌方妖物：纯黑墨蚀刻剪影 + 无底座 + 动态压迫光环 + 状态环（支持重甲石魔/焚咒侍从/影魅分身/终局魔王 + 中毒/冰冻/定身/易伤）
static func draw_enemy(ci: CanvasItem, center: Vector2, kind: String, hp_ratio: float, flash: float, wobble: float, frozen: bool, scale_mult: float = 1.0, rooted: bool = false, vuln: bool = false, poisoned: bool = false) -> void:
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
		if poisoned:
			var pp := 0.65 + 0.35 * sin(wobble * 2.4)
			ci.draw_arc(center + Vector2(0, sz * 0.24), sz * 0.37, 0.0, TAU, 24, Color(CardData.COL_POISON.r, CardData.COL_POISON.g, CardData.COL_POISON.b, 0.80 * pp), 2.4)
			for pb in range(3):
				var bt := fmod(wobble * 0.35 + float(pb) * 0.33, 1.0)
				var bx := p.x + sin(wobble * 1.3 + float(pb) * 2.1) * (sz * 0.24)
				var by := p.y + sz * 0.16 - bt * (sz * 0.56)
				ci.draw_circle(Vector2(bx, by), (3.4 - bt * 1.6) * scale_mult, Color(0.56, 0.96, 0.52, sin(bt * PI) * 0.82))
		if rooted:
			ci.draw_arc(center + Vector2(0, sz * 0.24), sz * 0.40, 0.0, TAU, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.85), 3.0)
		if vuln:
			draw_diamond(ci, p + Vector2(0, -sz * 0.46), 7.5, CardData.COL_GOLD_BRIGHT)
		var draw_sz := sz * hit_sc
		var rect := Rect2(p.x - draw_sz * 0.5, p.y - draw_sz * 0.52, draw_sz, draw_sz)
		var tint := Color(1.0, 1.0, 1.0, 0.90 if kind == "wraith" else 1.0)
		if frozen:
			tint = Color(0.68, 0.88, 1.12, tint.a)
		if poisoned:
			tint = tint.lerp(Color(0.70, 1.06, 0.72, tint.a), 0.30)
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

# 敌人血条旁的高对比机制徽章。徽章采用短词和色彩双重编码，移动端无需放大即可读懂。
static func draw_enemy_status_badges(ci: CanvasItem, font: Font, center: Vector2, statuses: Array, y: float = -1.0, max_badges: int = 4) -> void:
	if statuses.is_empty():
		return
	var shown := mini(statuses.size(), max_badges)
	var badge_size := 24.0
	var gap := 3.0
	var total_w := float(shown) * badge_size + float(maxi(0, shown - 1)) * gap
	var y_pos := y if y >= 0.0 else center.y + 50.0
	var x0 := center.x - total_w * 0.5
	for i in range(shown):
		var key := str(statuses[i])
		var badge_col: Color = CardData.BADGE_COLORS.get(key, CardData.COL_GOLD_FX)
		if key == "定":
			badge_col = CardData.COL_ICE
		elif key == "伤":
			badge_col = CardData.COL_WAX_LIGHT
		var rr := Rect2(x0 + float(i) * (badge_size + gap), y_pos, badge_size, badge_size)
		ci.draw_rect(rr.grow(1.5), Color(0.02, 0.015, 0.012, 0.82), true)
		ci.draw_rect(rr, Color(badge_col.r, badge_col.g, badge_col.b, 0.22), true)
		ci.draw_rect(rr, Color(badge_col.r, badge_col.g, badge_col.b, 0.92), false, 1.5)
		draw_diamond(ci, Vector2(rr.position.x + 3.0, rr.position.y + 3.0), 2.2, badge_col)
		if font != null:
			draw_text_outlined(ci, font, rr.get_center() + Vector2(0.0, 0.5), key, 13, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.015, 0.96), 1.2)

# 手牌焦点卡的统一高光框。边框会随 pulse 呼吸，避免各绘制路径出现不同的金色规范。
static func draw_focus_card_frame(ci: CanvasItem, rect: Rect2, pulse: float = 0.0, alpha: float = 1.0) -> void:
	var p := clampf(pulse, 0.0, 1.0)
	var a := clampf(alpha, 0.0, 1.0)
	var glow := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * (0.16 + p * 0.22))
	ci.draw_rect(rect.grow(5.0 + p * 2.0), glow, false, 6.0 + p * 2.5)
	draw_brass_frame(ci, rect, 2.8 + p * 1.8, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a * (0.76 + p * 0.22)), true)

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
	if aspect <= 2.55:
		tex_path = "res://assets/ui/ui_btn_small.png"
		if style == "crimson" and enabled:
			tint = Color(1.22, 0.58, 0.54, 1.0)
	elif style == "crimson":
		tex_path = "res://assets/ui/ui_btn_crimson.png"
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

# 复古塔罗融合属性详卡（悬停场上任意守卫时在侧边大字号清晰展示）
static func draw_fusion_inspector(ci: CanvasItem, font: Font, rect: Rect2, title: String, star_level: int, sources_text: String, stats: Dictionary, accent_col: Color, dmg_mult: float = 1.0) -> void:
	var top_c := Color("351A16") if star_level >= 3 else (Color("2D2218") if star_level >= 2 else Color("231E18"))
	var bot_c := Color("190B09") if star_level >= 3 else (Color("17120D") if star_level >= 2 else Color("14110E"))
	var rim_c := CardData.COL_GOLD_BRIGHT if star_level >= 3 else (accent_col if star_level >= 2 else CardData.COL_BRASS)
	draw_ornate_panel(ci, rect, top_c, bot_c, rim_c, true)
	var cx := rect.get_center().x
	# 顶部星阶与尊称
	var sy := rect.position.y + 22.0
	var star_gap := 16.0
	var sx0 := cx - float(star_level - 1) * star_gap * 0.5
	for i in range(star_level):
		draw_icon_star(ci, Vector2(sx0 + float(i) * star_gap, sy), 6.8, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_BRASS_LIGHT)
	draw_text_outlined(ci, font, Vector2(cx, rect.position.y + 50.0), title, 26, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.02, 0.96), 2.2)
	if sources_text != "":
		draw_text_outlined(ci, font, Vector2(cx, rect.position.y + 78.0), sources_text, 16, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.98), Color(0.04, 0.03, 0.02, 0.94), 1.5)
	var div_y := rect.position.y + (96.0 if sources_text != "" else 78.0)
	ci.draw_line(Vector2(rect.position.x + 14.0, div_y), Vector2(rect.end.x - 14.0, div_y), Color(rim_c.r, rim_c.g, rim_c.b, 0.58), 1.3)
	# 核心数值行
	var dmg_val := int(roundf(float(stats.get("dmg", 0.0)) * dmg_mult))
	var rate_val := float(stats.get("rate", 1.0))
	var rng_val := float(stats.get("range", 2.0))
	var cols_x := [rect.position.x + rect.size.x * 0.20, rect.position.x + rect.size.x * 0.51, rect.position.x + rect.size.x * 0.82]
	var labels := ["伤害", "间隔", "射程"]
	var vals := [str(dmg_val), "%.2fs" % rate_val, "%.1f格" % rng_val]
	for k in range(3):
		draw_text_outlined(ci, font, Vector2(cols_x[k], div_y + 20.0), labels[k], 15, CardData.COL_BRASS_LIGHT, Color(0.04, 0.03, 0.02, 0.92), 1.3)
		draw_text_outlined(ci, font, Vector2(cols_x[k], div_y + 45.0), vals[k], 20, CardData.COL_GOLD_BRIGHT if k == 0 and star_level >= 2 else CardData.COL_IVORY_LIGHT, Color(0.04, 0.03, 0.02, 0.95), 1.8)
	# 继承特性列表（大号重点效果胶囊）
	var traits: Array = stats.get("traits", [])
	var badges: Array = stats.get("badges", [])
	if traits.is_empty():
		var sh := str(stats.get("short", ""))
		if sh != "":
			traits = [sh]
	var ty := div_y + 74.0
	for ti in range(mini(traits.size(), 4)):
		var pill_r := Rect2(rect.position.x + 14.0, ty, rect.size.x - 28.0, 30.0)
		var b_str: String = str(badges[ti]) if ti < badges.size() else ""
		var bc: Color = CardData.BADGE_COLORS.get(b_str, accent_col)
		ci.draw_rect(pill_r, Color(0.08, 0.065, 0.05, 0.95), true)
		ci.draw_rect(pill_r, Color(bc.r, bc.g, bc.b, 0.80), false, 1.4)
		if b_str != "":
			ci.draw_rect(Rect2(pill_r.position.x + 2.0, pill_r.position.y + 2.0, 25.0, 24.0), Color(bc.r, bc.g, bc.b, 0.28), true)
			draw_text_outlined(ci, font, Vector2(pill_r.position.x + 14.5, pill_r.get_center().y), b_str, 15, bc, Color(0.03, 0.02, 0.02, 0.95), 1.3)
		draw_text_outlined(ci, font, Vector2(pill_r.get_center().x + (10.0 if b_str != "" else 0.0), pill_r.get_center().y), str(traits[ti]), 16, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.02, 0.95), 1.6)
		ty += 34.0
