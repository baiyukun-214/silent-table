class_name TarotRenderer
extends RefCounted

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

static var _tex_cache: Dictionary = {}
static var _mesh_indices: PackedInt32Array = PackedInt32Array()
static var _mesh_pts: PackedVector2Array = PackedVector2Array()
static var _mesh_uvs: PackedVector2Array = PackedVector2Array()
static var _mesh_cols: PackedColorArray = PackedColorArray()
static var _quad_indices: PackedInt32Array = PackedInt32Array()
static var _quad_pts: PackedVector2Array = PackedVector2Array()
static var _quad_uvs: PackedVector2Array = PackedVector2Array()
static var _quad_cols: PackedColorArray = PackedColorArray()
static var _btn_springs: Dictionary = {}

static func guardian_source_rect(unit_id: String, tex: Texture2D) -> Rect2:
	if tex == null:
		return Rect2()
	# Use the same transparent-margin crop as the inspector and MVP showcase.
	# This keeps a guardian's visible height stable across every surface.
	var source := CardShowcase.portrait_source_rect(tex)
	if source.size.x > 1.0 and source.size.y > 1.0:
		return source
	return Rect2(0.0, 0.0, float(tex.get_width()), float(tex.get_height()))

# 无损等比填充采样（Aspect-Fill）：彻底消灭任何卡面、窗口或肖像的横向/纵向拉伸变形！
static func draw_tex_aspect_fill(ci: CanvasItem, tex: Texture2D, dst_rect: Rect2, tint: Color = Color.WHITE, focus_y: float = 0.5, zoom: float = 1.0) -> void:
	if tex == null or dst_rect.size.x <= 1.0 or dst_rect.size.y <= 1.0:
		return
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 1.0 or th <= 1.0:
		return
	var tex_asp := tw / th
	var dst_asp := dst_rect.size.x / dst_rect.size.y
	var src_w := tw
	var src_h := th
	if tex_asp > dst_asp:
		src_w = th * dst_asp
	else:
		src_h = tw / maxf(0.05, dst_asp)
	var z := clampf(zoom, 1.0, 3.0)
	src_w /= z
	src_h /= z
	var sx := (tw - src_w) * 0.5
	var sy := clampf(th * focus_y - src_h * 0.5, 0.0, maxf(0.0, th - src_h))
	ci.draw_texture_rect_region(tex, dst_rect, Rect2(sx, sy, src_w, src_h), tint, false)

# 真 3D 四点梯形透视贴图网格（4x4 双线性细分，零对角线折痕，严丝合缝贴合斜俯视棋盘格）
static func draw_perspective_quad_tex(ci: CanvasItem, tex: Texture2D, quad: PackedVector2Array, tint: Color = Color.WHITE, uv_rect: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0)) -> void:
	if tex == null or quad.size() < 4:
		return
	const SUB := 4
	var stride := SUB + 1
	var vcnt := stride * stride
	if _quad_indices.is_empty():
		_quad_indices.resize(SUB * SUB * 6)
		var wi := 0
		for iy in range(SUB):
			for ix in range(SUB):
				var i00 := iy * stride + ix
				var i10 := i00 + 1
				var i01 := i00 + stride
				var i11 := i01 + 1
				_quad_indices[wi] = i00
				_quad_indices[wi + 1] = i10
				_quad_indices[wi + 2] = i11
				_quad_indices[wi + 3] = i00
				_quad_indices[wi + 4] = i11
				_quad_indices[wi + 5] = i01
				wi += 6
		_quad_pts.resize(vcnt)
		_quad_uvs.resize(vcnt)
		_quad_cols.resize(vcnt)
	# quad 顺序: [0]=TL, [1]=TR, [2]=BR, [3]=BL
	for iy in range(stride):
		var v := float(iy) / float(SUB)
		var left_p := quad[0].lerp(quad[3], v)
		var right_p := quad[1].lerp(quad[2], v)
		var uv_y := uv_rect.position.y + v * uv_rect.size.y
		# 轻微近亮远暗透视受光梯度
		var shade := lerpf(0.90, 1.06, v)
		var row_col := Color(tint.r * shade, tint.g * shade, tint.b * shade, tint.a)
		for ix in range(stride):
			var u := float(ix) / float(SUB)
			var idx := iy * stride + ix
			_quad_pts[idx] = left_p.lerp(right_p, u)
			_quad_uvs[idx] = Vector2(uv_rect.position.x + u * uv_rect.size.x, uv_y)
			_quad_cols[idx] = row_col
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), _quad_indices, _quad_pts, _quad_cols, _quad_uvs,
		PackedInt32Array(), PackedFloat32Array(), tex.get_rid()
	)

# 棋盘 3D 斜透视镶嵌盖卡（带实体厚牌边、石槽投影与中央微缩火漆印，彻底终结越界纸片与大耳朵胶囊！）
static func draw_perspective_trap_tile(ci: CanvasItem, raw_quad: PackedVector2Array, glow: float, trig_type: String, is_battle: bool, anim_t: float, pop_scale: float = 1.0) -> void:
	if raw_quad.size() < 4:
		return
	var center := (raw_quad[0] + raw_quad[1] + raw_quad[2] + raw_quad[3]) * 0.25
	# 在梯形石格内保持优雅呼吸边距，保持塔罗牌修长感又绝不戳出石格边界
	var shrink_x := 0.72 * pop_scale
	var shrink_y := 0.84 * pop_scale
	var quad := PackedVector2Array()
	for i in range(4):
		var d := raw_quad[i] - center
		quad.append(center + Vector2(d.x * shrink_x, d.y * shrink_y))

	# 1. 石槽接触软阴影
	var sh_quad := PackedVector2Array()
	for p: Vector2 in quad:
		sh_quad.append(p + Vector2(1.5, 5.0))
	ci.draw_colored_polygon(sh_quad, Color(0.0, 0.0, 0.0, 0.56))

	# 2. 实体木刻塔罗厚牌侧壁（3.2px 古铜金纸边厚度）
	var side_col := Color(0.36, 0.26, 0.14, 0.96)
	var edge_front := PackedVector2Array([
		quad[3], quad[2],
		quad[2] + Vector2(0.0, 3.4), quad[3] + Vector2(0.0, 3.4),
	])
	ci.draw_colored_polygon(edge_front, side_col)
	ci.draw_line(quad[3] + Vector2(0.0, 3.4), quad[2] + Vector2(0.0, 3.4), Color(0.14, 0.09, 0.05, 0.95), 1.2)

	# 3. 真 3D 透视卡背贴图映射
	var back_tex := get_tex("res://assets/ui/card_back.png")
	var g := clampf(glow, 0.0, 1.2)
	if back_tex != null:
		var tint := Color(1.04, 1.00, 0.95, 1.0).lerp(Color(1.26, 1.14, 0.92, 1.0), clampf(g * 0.6, 0.0, 1.0))
		draw_perspective_quad_tex(ci, back_tex, quad, tint)
	else:
		ci.draw_colored_polygon(quad, Color("1D1814"))

	# 4. 梯形烫金边框与战斗期可引爆呼吸微焰
	var loop := PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]])
	var rim_c := CardData.COL_GOLD_BRIGHT if is_battle else CardData.COL_BRASS_LIGHT
	var rim_a := (0.62 + 0.36 * sin(anim_t * 5.8)) if is_battle else (0.55 + g * 0.28)
	ci.draw_polyline(loop, Color(rim_c.r, rim_c.g, rim_c.b, clampf(rim_a, 0.35, 1.0)), 2.2 if is_battle else 1.5)

	# 5. 中央斜透视微缩火漆符印（零文字膏药，一眼区分踩踏/半血/亡语）
	var seal_c := center + Vector2(0.0, 1.0)
	var seal_col := CardData.COL_WAX_LIGHT
	var rune_col := CardData.COL_GOLD_BRIGHT
	if trig_type == "low_hp":
		seal_col = Color("7C2848")
		rune_col = Color("FFD4E8")
	elif trig_type == "death":
		seal_col = Color("4A2B68")
		rune_col = Color("E6C8FF")
	# 压扁一点的透视椭圆火漆蜡印
	var seal_pts := PackedVector2Array()
	var seal_sh := PackedVector2Array()
	for k in range(16):
		var ang := float(k) * TAU / 16.0
		var pt := seal_c + Vector2(cos(ang) * 11.5, sin(ang) * 8.6)
		seal_pts.append(pt)
		seal_sh.append(pt + Vector2(0.0, 1.8))
	ci.draw_colored_polygon(seal_sh, Color(0, 0, 0, 0.48))
	ci.draw_colored_polygon(seal_pts, seal_col)
	ci.draw_polyline(PackedVector2Array([seal_pts[0], seal_pts[4], seal_pts[8], seal_pts[12], seal_pts[0]]), Color(rune_col.r, rune_col.g, rune_col.b, 0.45), 1.0)
	if trig_type == "low_hp":
		ci.draw_arc(seal_c, 4.8, 0.4, PI + 0.9, 10, rune_col, 1.8)
	elif trig_type == "death":
		draw_diamond(ci, seal_c, 4.6, rune_col)
	else:
		# 踩踏锋芒十字星
		draw_icon_star(ci, seal_c, 5.2, rune_col)

# 棋盘立体黑曜石鎏金半身浮雕棋座（对标《炉石传说》《百闻牌》立体沙盘棋子，零全身缩微黑影、零三层文字膏药！）
static func draw_board_medallion_guardian(
	ci: CanvasItem, font: Font, center: Vector2, row_ratio: float,
	unit_id: String, star_level: int, kick: float, flash: float,
	anim_t: float, recoil: Vector2, accent_col: Color,
	mp_cur: int, mp_max: int, weapons: Array, short_name: String
) -> void:
	var bid := CardData.base_card_id(unit_id)
	var is_plus := CardData.is_upgraded_id(unit_id)
	var persp := lerpf(0.91, 1.06, clampf(row_ratio, 0.0, 1.0))
	var phase_off := center.x * 0.023 + center.y * 0.019
	var breathe := sin(anim_t * 2.9 + phase_off) * 1.6
	var lunge := recoil * kick * 1.6
	var p := center + Vector2(0.0, -kick * 8.0 + breathe * 0.4) + lunge

	var rx := (38.0 if star_level == 1 else (41.0 if star_level == 2 else 44.0)) * persp
	var ry := rx * 0.86
	var base_y := p.y + 4.0 * persp

	# 1. 桌面暖烛斜向柔焦接触阴影 + 高阶星轨底环
	var sh_pts := PackedVector2Array()
	for k in range(20):
		var a := float(k) * TAU / 20.0
		sh_pts.append(Vector2(center.x + 2.5 + cos(a) * rx * 1.06, center.y + 12.0 * persp + sin(a) * ry * 0.72))
	ci.draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.54))

	if star_level >= 2:
		var halo_pulse := 0.62 + 0.34 * sin(anim_t * 3.8 + phase_off)
		ci.draw_arc(Vector2(p.x, base_y + 4.0), rx * 1.16, 0.0, TAU, 36, Color(accent_col.r, accent_col.g, accent_col.b, 0.36 * halo_pulse), 2.4 if star_level >= 3 else 1.7)

	# 2. 3D 立体金属厚底座侧壁（下层椭圆）
	var thick := (5.5 if star_level >= 2 else 4.5) * persp
	var wall_col := Color("6E5223") if star_level >= 3 else (Color("524028") if star_level == 2 else Color("342A1E"))
	var rim_col := CardData.COL_GOLD_BRIGHT if (star_level >= 3 or is_plus) else (accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55) if star_level == 2 else CardData.COL_BRASS_LIGHT)
	var bot_oval := PackedVector2Array()
	var top_oval := PackedVector2Array()
	var inner_oval := PackedVector2Array()
	const SEG := 24
	for k in range(SEG):
		var a := float(k) * TAU / float(SEG)
		var ca := cos(a)
		var sa := sin(a)
		bot_oval.append(Vector2(p.x + ca * (rx + 2.5), base_y + thick + sa * (ry * 0.82 + 2.0)))
		top_oval.append(Vector2(p.x + ca * (rx + 2.5), base_y + sa * (ry * 0.82 + 2.0)))
		inner_oval.append(Vector2(p.x + ca * (rx - 2.2), base_y + sa * (ry * 0.82 - 2.0)))
	ci.draw_colored_polygon(bot_oval, wall_col)
	var bot_arc := PackedVector2Array()
	for k in range(SEG + 1):
		bot_arc.append(bot_oval[k % SEG])
	ci.draw_polyline(bot_arc, Color(0.08, 0.05, 0.03, 0.92), 1.4)

	# 3. 棋座顶盘深曜石底衬 + 属性色暖金轮廓剥离背光（彻底解决黑衣角色与黑石砖糊成一团！）
	ci.draw_colored_polygon(top_oval, Color("1A1511"))
	ci.draw_colored_polygon(inner_oval, Color(0.11, 0.085, 0.065, 1.0).lerp(Color(accent_col.r, accent_col.g, accent_col.b, 1.0), 0.28))
	ci.draw_circle(Vector2(p.x, base_y - ry * 0.12), rx * 0.68, Color(accent_col.r, accent_col.g, accent_col.b, 0.26))
	ci.draw_circle(Vector2(p.x, base_y - ry * 0.18), rx * 0.44, Color(1.0, 0.90, 0.66, 0.18))

	# 4. 高清等比半身胸像浮雕（使用椭圆多边形 UV 采样上半身精华区域 + 头部微破框，清晰度暴涨 2.2 倍且 100% 零拉伸！）
	var tex: Texture2D = null
	if star_level >= 3:
		tex = get_tex("res://assets/units/%s_t3.png" % bid)
	if tex == null:
		tex = get_tex("res://assets/units/%s.png" % bid)
	if tex != null:
		var source_rect := guardian_source_rect(bid, tex)
		var tw := maxf(1.0, source_rect.size.x)
		var th := maxf(1.0, source_rect.size.y)
		var tex_asp := tw / th
		# 定义一个覆盖椭圆并允许头顶向上破框 14px 的等比肖像采样框
		var port_w := rx * 2.08
		var port_h := port_w / maxf(0.2, tex_asp) # 对应原图全高比例
		# 让原图 y=0.27（胸口与面部黄金中心）对齐到棋座中心偏上
		var port_top := (base_y - ry * 0.16 + breathe * 0.6) - port_h * 0.27
		var port_left := p.x - port_w * 0.5
		var poly_pts := PackedVector2Array()
		var poly_uvs := PackedVector2Array()
		var poly_cols := PackedColorArray()
		var tint := Color(1.06, 1.04, 1.02, 1.0).lerp(Color(1.75, 1.62, 1.35, 1.0), clampf(flash, 0.0, 1.0))
		for k in range(SEG):
			var a := float(k) * TAU / float(SEG)
			var ca := cos(a)
			var sa := sin(a)
			# 上半弧（sa < 0）向上舒展形成立体破框感，下半弧严格收在金属椭圆内槽！
			var expand_top := 1.24 if sa < 0.0 else 0.96
			var px := p.x + ca * (rx - 1.5) * (1.06 if sa < 0.0 else 0.97)
			var py := base_y + sa * (ry * 0.82 - 1.5) * expand_top
			var u_local := clampf((px - port_left) / port_w, 0.02, 0.98)
			var v_local := clampf((py - port_top) / port_h, 0.01, 0.98)
			var u := lerpf(source_rect.position.x / float(tex.get_width()), source_rect.end.x / float(tex.get_width()), u_local)
			var v := lerpf(source_rect.position.y / float(tex.get_height()), source_rect.end.y / float(tex.get_height()), v_local)
			poly_pts.append(Vector2(px, py))
			poly_uvs.append(Vector2(u, v))
			poly_cols.append(tint)
		ci.draw_polygon(poly_pts, poly_cols, poly_uvs, tex)

	# 5. 鎏金椭圆前环压边（上半圈细、下半圈厚，形成人物从框中探出的 3D 层次！）
	var full_rim := PackedVector2Array()
	for k in range(SEG + 1):
		full_rim.append(top_oval[k % SEG])
	ci.draw_polyline(full_rim, rim_col, 2.6 if star_level >= 2 else 2.0)
	var front_lip := PackedVector2Array()
	for k in range(0, SEG / 2 + 1):
		var a := float(k) * PI / float(SEG / 2)
		front_lip.append(Vector2(p.x + cos(a) * (rx + 2.5), base_y + sin(a) * (ry * 0.82 + 2.0)))
	ci.draw_polyline(front_lip, CardData.COL_GOLD_BRIGHT if star_level >= 2 else rim_col, 3.0)

	# 6. 顶冠星阶徽记（2★ / 3★ / +升级星）
	if star_level >= 2 or is_plus:
		var crown_y := base_y - ry * 0.88 - 4.0
		if star_level >= 2:
			var s_gap := 10.5 * persp
			var sx0 := p.x - float(star_level - 1) * s_gap * 0.5
			for sk in range(star_level):
				var sp_pos := Vector2(sx0 + float(sk) * s_gap, crown_y - (2.0 if sk == 1 and star_level == 3 else 0.0))
				ci.draw_circle(sp_pos, 5.2, Color(0.08, 0.05, 0.02, 0.90))
				draw_icon_star(ci, sp_pos, 4.6, CardData.COL_GOLD_BRIGHT)
		elif is_plus:
			var sp_pos := Vector2(p.x + rx * 0.72, base_y - ry * 0.62)
			ci.draw_circle(sp_pos, 5.2, Color(0.10, 0.06, 0.02, 0.92))
			draw_icon_star(ci, sp_pos, 4.4, CardData.COL_GOLD_BRIGHT)

	# 7. 侧翼圆形圣器原画挂坠（每件已穿戴圣器镶嵌在棋座左右两侧，精致如宝石胸针！）
	var w_cnt := mini(2, weapons.size())
	for wi in range(w_cnt):
		var wid := CardData.base_card_id(str(weapons[wi]))
		var wd: Dictionary = CardData.CARDS.get(wid, {})
		var wcol: Color = wd.get("color", CardData.COL_GOLD_BRIGHT)
		var side_sign := -1.0 if wi == 0 else 1.0
		var wc := Vector2(p.x + side_sign * (rx + 3.0), base_y + 2.0)
		var wr := 11.5 * persp
		ci.draw_circle(wc + Vector2(0, 2.0), wr + 1.5, Color(0, 0, 0, 0.58))
		ci.draw_circle(wc, wr, Color(0.12, 0.09, 0.06, 0.98))
		var wtex := get_tex("res://assets/cards/%s.png" % wid)
		if wtex != null:
			var w_pts := PackedVector2Array()
			var w_uvs := PackedVector2Array()
			var w_cols := PackedColorArray()
			for k in range(14):
				var a := float(k) * TAU / 14.0
				w_pts.append(wc + Vector2(cos(a), sin(a)) * (wr - 1.5))
				w_uvs.append(Vector2(0.5 + cos(a) * 0.28, 0.44 + sin(a) * 0.22))
				w_cols.append(Color.WHITE)
			ci.draw_polygon(w_pts, w_cols, w_uvs, wtex)
		else:
			draw_weapon_emblem(ci, wc, wid, wr * 0.78, 1.0)
		ci.draw_arc(wc, wr, 0.0, TAU, 20, CardData.COL_GOLD_BRIGHT, 1.8)
		ci.draw_arc(wc, wr - 1.8, 0.0, TAU, 16, Color(wcol.r, wcol.g, wcol.b, 0.85), 1.0)

	# 8. 奥义能量晶石槽（镶嵌在椭圆前唇弧线上，替代生硬矩形蓝条）
	var pips := clampi(mp_max, 2, 5)
	var pip_span := 9.2 * persp
	var px0 := p.x - float(pips - 1) * pip_span * 0.5
	for pi in range(pips):
		var t_off := (float(pi) - float(pips - 1) * 0.5) / maxf(1.0, float(pips))
		var pip_p := Vector2(px0 + float(pi) * pip_span, base_y + ry * 0.80 + 2.5 - absf(t_off) * 3.0)
		var filled := pi < mp_cur
		var ready_ult := (mp_cur >= mp_max - 1) and filled
		ci.draw_circle(pip_p, 4.0, Color(0.05, 0.04, 0.03, 0.95))
		if filled:
			var pcol := CardData.COL_GOLD_BRIGHT if ready_ult else Color("4CD6FF")
			draw_diamond(ci, pip_p, 3.4, pcol)
		else:
			ci.draw_arc(pip_p, 2.8, 0.0, TAU, 10, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 1.0)

	# 9. 袖珍精致弧角名牌（紧收于棋座下沿，绝不越界遮挡下一行！）
	if font != null and short_name != "":
		var pill_w := clampf(float(short_name.length()) * 11.5 + 16.0, 48.0, 74.0) * persp
		var pill_r := Rect2(p.x - pill_w * 0.5, base_y + ry * 0.82 + 8.0, pill_w, 15.0)
		draw_sleek_pill(ci, pill_r, Color(0.07, 0.052, 0.038, 0.90), rim_col, 0.95)
		draw_text_fit(ci, font, pill_r.get_center(), short_name, pill_w - 8.0, 11, CardData.COL_GOLD_BRIGHT if (star_level >= 2 or is_plus) else CardData.COL_IVORY_LIGHT, 9, 0.6)

# 全卡面实时 2.5D 悬停光泽 + 升级卡 Card+ 专属鎏金棱镜闪卡（Foil Sheen）
static func draw_card_holo_foil(ci: CanvasItem, rect: Rect2, tilt: Vector2, anim_t: float, is_upgraded: bool, is_hovered: bool, alpha: float = 1.0) -> void:
	if alpha <= 0.02 or (not is_upgraded and not is_hovered):
		return
	var sweep := clampf(0.5 + tilt.x * 0.45 + (sin(anim_t * 1.65) * 0.38 if is_upgraded else 0.0), 0.05, 0.95)
	var band_w := rect.size.x * (0.26 if is_upgraded else 0.20)
	var skew := rect.size.x * 0.24
	var cx := rect.position.x + rect.size.x * sweep
	var x_tl := clampf(cx - band_w * 0.5 + skew * 0.5, rect.position.x, rect.end.x)
	var x_tr := clampf(cx + band_w * 0.5 + skew * 0.5, rect.position.x, rect.end.x)
	var x_br := clampf(cx + band_w * 0.5 - skew * 0.5, rect.position.x, rect.end.x)
	var x_bl := clampf(cx - band_w * 0.5 - skew * 0.5, rect.position.x, rect.end.x)
	if x_tr > x_tl + 1.0 or x_br > x_bl + 1.0:
		var poly := PackedVector2Array([
			Vector2(x_tl, rect.position.y), Vector2(x_tr, rect.position.y),
			Vector2(x_br, rect.end.y), Vector2(x_bl, rect.end.y),
		])
		var foil_col := Color(1.0, 0.91, 0.58, (0.19 if is_upgraded else 0.13) * alpha)
		ci.draw_colored_polygon(poly, foil_col)
	if is_upgraded:
		# 升级卡专属鎏金内辉框与 5 颗呼吸闪烁金箔星点
		ci.draw_rect(rect.grow(-2.0), Color(1.0, 0.88, 0.46, (0.45 + 0.25 * sin(anim_t * 3.2)) * alpha), false, 2.0)
		for si in range(5):
			var ph := anim_t * 2.4 + float(si) * 1.37
			var tw := pow(0.5 + 0.5 * sin(ph), 4.0)
			if tw > 0.12:
				var sx := rect.position.x + rect.size.x * (0.18 + fmod(float(si) * 0.19, 0.68))
				var sy := rect.position.y + rect.size.y * (0.20 + fmod(float(si) * 0.23 + 0.11, 0.56))
				draw_icon_star(ci, Vector2(sx, sy), 4.2 * tw + 1.5, Color(1.0, 0.95, 0.72, 0.85 * tw * alpha))

# 炉石式高拱铰链贝塞尔符文瞄准弧线（拖拽圣器/融合/指向法术时零遮挡瞄准目标格！）
static func draw_targeting_arc(ci: CanvasItem, from_pos: Vector2, to_pos: Vector2, col: Color, anim_t: float, locked: bool = false) -> void:
	var dist := from_pos.distance_to(to_pos)
	if dist < 24.0:
		return
	var bend_x := clampf((to_pos.x - from_pos.x) * 0.25, -95.0, 95.0)
	var mid := (from_pos + to_pos) * 0.5 + Vector2(-bend_x, -clampf(dist * 0.34, 65.0, 170.0))
	const NODES := 16
	var flow := fmod(anim_t * 2.2, 1.0)
	for i in range(NODES):
		var u := clampf((float(i) + flow) / float(NODES), 0.02, 0.96)
		var p := from_pos.lerp(mid, u).lerp(mid.lerp(to_pos, u), u)
		var p2 := from_pos.lerp(mid, minf(1.0, u + 0.03)).lerp(mid.lerp(to_pos, minf(1.0, u + 0.03)), minf(1.0, u + 0.03))
		var ang := (p2 - p).angle()
		var sz := lerpf(3.2, 7.6, u) * (1.18 if locked else 1.0)
		var a := sin(u * PI) * 0.92 + 0.08
		ci.draw_circle(p, sz * 1.45, Color(col.r, col.g, col.b, 0.18 * a))
		var fwd := Vector2(cos(ang), sin(ang))
		var side := Vector2(-fwd.y, fwd.x)
		var chev := PackedVector2Array([
			p + fwd * sz * 1.25,
			p - fwd * sz * 0.55 + side * sz * 0.85,
			p - fwd * sz * 0.15,
			p - fwd * sz * 0.55 - side * sz * 0.85,
		])
		ci.draw_colored_polygon(chev, Color(1.0, 0.95, 0.78, a) if locked else Color(col.r, col.g, col.b, a))
	# 落点旋转锁定准星法阵
	var r_aim := (36.0 + sin(anim_t * 8.0) * 3.5) if locked else 28.0
	ci.draw_circle(to_pos, r_aim * 1.15, Color(col.r, col.g, col.b, 0.16 if locked else 0.08))
	ci.draw_arc(to_pos, r_aim, anim_t * 2.4, anim_t * 2.4 + TAU * 0.82, 32, CardData.COL_GOLD_BRIGHT if locked else col, 2.8 if locked else 1.8)
	for k in range(4):
		var ka := -anim_t * 1.8 + float(k) * PI * 0.5
		var kp := to_pos + Vector2(cos(ka), sin(ka)) * r_aim
		draw_diamond(ci, kp, 5.2 if locked else 3.6, CardData.COL_GOLD_BRIGHT if locked else col)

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

# Text that respects a real layout width. Most UI copy is short enough to fit
# unchanged, while long Chinese names receive a smaller size and an ellipsis
# before they can collide with neighbouring controls.
static func draw_text_fit(ci: CanvasItem, font: Font, center: Vector2, text: String, max_width: float, preferred_size: int, col: Color, min_size: int = 11, outline_px: float = 0.9) -> int:
	if font == null or text == "" or max_width <= 0.0:
		return 0
	var content := text
	var size := maxi(min_size, preferred_size)
	while size > min_size and font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_width:
		size -= 1
	while font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_width and content.length() > 2:
		content = content.substr(0, content.length() - 1).strip_edges() + "…"
	draw_text_outlined(ci, font, center, content, size, col, Color(0.03, 0.025, 0.02, 0.72 * col.a), outline_px)
	return size

static func draw_ui_panel(ci: CanvasItem, rect: Rect2, fill: Color, rim: Color, alpha: float = 1.0, elevated: bool = true) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if elevated:
		var shadow := rect.grow(6.0)
		shadow.position += Vector2(0.0, 7.0)
		ci.draw_rect(shadow, Color(0.0, 0.0, 0.0, 0.44 * a), true)
	ci.draw_rect(rect, Color(fill.r, fill.g, fill.b, fill.a * a), true)
	ci.draw_rect(rect, Color(rim.r, rim.g, rim.b, rim.a * a), false, 1.4)
	ci.draw_line(rect.position + Vector2(12.0, 1.0), Vector2(rect.end.x - 12.0, rect.position.y + 1.0), Color(1.0, 0.93, 0.74, 0.20 * a), 1.0)

static func draw_ui_section_label(ci: CanvasItem, font: Font, rect: Rect2, title: String, kicker: String = "") -> void:
	var label_rect := Rect2(rect.position.x, rect.position.y, rect.size.x, 28.0)
	ci.draw_line(Vector2(label_rect.position.x, label_rect.end.y), Vector2(label_rect.end.x, label_rect.end.y), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.32), 1.0)
	var title_w := label_rect.size.x * 0.62
	draw_text_fit(ci, font, Vector2(label_rect.position.x + title_w * 0.5, label_rect.get_center().y), title, title_w - 12.0, 16, CardData.COL_UI_PRIMARY, 13, 0.8)
	if kicker != "":
		var kicker_w := label_rect.size.x * 0.34
		draw_text_fit(ci, font, Vector2(label_rect.end.x - kicker_w * 0.5, label_rect.get_center().y), kicker, kicker_w - 8.0, 12, CardData.COL_UI_MUTED, 10, 0.4)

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

# 现代切角渐变暗绒丝带（替代廉价纯黑直角 draw_rect）
static func draw_gradient_ribbon(ci: CanvasItem, rect: Rect2, base_col: Color, rim_col: Color, alpha: float = 1.0) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.01 or rect.size.x <= 4.0:
		return
	var cut := minf(rect.size.y * 0.34, 9.0)
	var pts := PackedVector2Array([
		Vector2(rect.position.x + cut, rect.position.y),
		Vector2(rect.end.x - cut, rect.position.y),
		Vector2(rect.end.x, rect.get_center().y),
		Vector2(rect.end.x - cut, rect.end.y),
		Vector2(rect.position.x + cut, rect.end.y),
		Vector2(rect.position.x, rect.get_center().y),
	])
	ci.draw_colored_polygon(pts, Color(base_col.r, base_col.g, base_col.b, base_col.a * a))
	ci.draw_line(Vector2(rect.position.x + cut, rect.position.y), Vector2(rect.end.x - cut, rect.position.y), Color(rim_col.r, rim_col.g, rim_col.b, 0.82 * a), 1.2)
	ci.draw_line(Vector2(rect.position.x + cut, rect.end.y), Vector2(rect.end.x - cut, rect.end.y), Color(rim_col.r, rim_col.g, rim_col.b, 0.65 * a), 1.0)
	draw_diamond(ci, Vector2(rect.position.x + cut * 0.55, rect.get_center().y), 2.3, Color(rim_col.r, rim_col.g, rim_col.b, 0.90 * a))
	draw_diamond(ci, Vector2(rect.end.x - cut * 0.55, rect.get_center().y), 2.3, Color(rim_col.r, rim_col.g, rim_col.b, 0.90 * a))

# 精致圆角胶囊标签（替代生硬直角方框）
static func draw_sleek_pill(ci: CanvasItem, rect: Rect2, bg_col: Color, rim_col: Color, alpha: float = 1.0) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.01 or rect.size.x <= 4.0:
		return
	var r := rect.size.y * 0.5
	var bg := Color(bg_col.r, bg_col.g, bg_col.b, bg_col.a * a)
	var rm := Color(rim_col.r, rim_col.g, rim_col.b, rim_col.a * a)
	var cy := rect.get_center().y
	var mid_w := maxf(1.0, rect.size.x - r * 2.0)
	ci.draw_circle(Vector2(rect.position.x + r, cy), r, bg)
	ci.draw_circle(Vector2(rect.end.x - r, cy), r, bg)
	ci.draw_rect(Rect2(rect.position.x + r, rect.position.y, mid_w, rect.size.y), bg, true)
	ci.draw_arc(Vector2(rect.position.x + r, cy), r, PI * 0.5, PI * 1.5, 10, rm, 1.2)
	ci.draw_arc(Vector2(rect.end.x - r, cy), r, -PI * 0.5, PI * 0.5, 10, rm, 1.2)
	ci.draw_line(Vector2(rect.position.x + r, rect.position.y), Vector2(rect.end.x - r, rect.position.y), rm, 1.2)
	ci.draw_line(Vector2(rect.position.x + r, rect.end.y), Vector2(rect.end.x - r, rect.end.y), rm, 1.2)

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
		var source_rect := guardian_source_rect(unit_id, tex)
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
		# 呼吸挤压拉伸 + 攻击拉伸 + 奥义放大（严格保持 2:3 原始宽高比，彻底消除棋盘立绘压扁）
		var tex_aspect := source_rect.size.x / maxf(1.0, source_rect.size.y)
		var breathe_sx := 1.0 + sin(anim_t * 3.1 + phase_off + 0.5) * 0.024
		var breathe_sy := 1.0 - sin(anim_t * 3.1 + phase_off + 0.5) * 0.024
		var ult_sc := 1.0 + clampf(flash, 0.0, 1.0) * 0.14
		var h := sprite_size * (1.28 if tex_aspect < 0.85 else 1.0) * breathe_sy * (1.0 + kick * 0.07) * ult_sc
		var w := h * tex_aspect * breathe_sx * (1.0 + kick * 0.13)
		var rect := Rect2(p.x - w * 0.5, p.y + sprite_size * 0.30 - h * 0.90, w, h)
		# 攻击瞬间的双层元素残影（Afterimage）
		if kick > 0.08:
			for gi in range(2, 0, -1):
				var g_off := -lunge * (0.45 * float(gi)) + Vector2(0, kick * 4.5 * float(gi))
				var g_rect := Rect2(rect.position + g_off, rect.size)
				var ga := clampf(kick * (0.36 if gi == 1 else 0.18), 0.0, 0.45)
				ci.draw_texture_rect_region(tex, g_rect, source_rect, Color(accent_col.r, accent_col.g, accent_col.b, ga))
		var tint := Color.WHITE.lerp(Color(1.58, 1.50, 1.28, 1.0), clampf(flash, 0.0, 1.0))
		_draw_live_guardian_mesh(ci, tex, source_rect, rect, tint, anim_t, phase_off, kick, recoil, star_level)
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
static func _draw_live_guardian_mesh(ci: CanvasItem, tex: Texture2D, source_rect: Rect2, rect: Rect2, tint: Color, anim_t: float, phase_off: float, kick: float, recoil: Vector2, star_level: int) -> void:
	if anim_t == 0.0 and kick <= 0.001:
		ci.draw_texture_rect_region(tex, rect, source_rect, tint)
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
			_mesh_uvs[idx] = Vector2(
				lerpf(source_rect.position.x / float(tex.get_width()), source_rect.end.x / float(tex.get_width()), u),
				lerpf(source_rect.position.y / float(tex.get_height()), source_rect.end.y / float(tex.get_height()), v)
			)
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

# ── Ornate Vintage Tarot UI Chrome (多段平滑暗绒渐变 + 雕花折角 + 卷轴选项 + 展台) ──
static func draw_ornate_panel(ci: CanvasItem, rect: Rect2, top_col: Color, bot_col: Color, rim_col: Color = CardData.COL_BRASS, corner_gems: bool = true) -> void:
	# 外投影
	var sh := rect.grow(3.0)
	sh.position += Vector2(0, 5.0)
	ci.draw_rect(sh, Color(0, 0, 0, 0.58), true)
	# 8 段平滑垂直微渐变（彻底消灭硬切水平色带断层）
	const BANDS := 8
	var band_h := rect.size.y / float(BANDS)
	for bi in range(BANDS):
		var t := float(bi) / float(BANDS - 1)
		var eased := t * t * (3.0 - 2.0 * t)
		var c := top_col.lerp(bot_col, eased)
		var y0 := rect.position.y + float(bi) * band_h
		ci.draw_rect(Rect2(rect.position.x, y0, rect.size.x, band_h + 1.0), c, true)
	# 顶部暖金柔光渐变 & 底部压暗收口
	ci.draw_rect(Rect2(rect.position.x + 2.0, rect.position.y + 2.0, rect.size.x - 4.0, minf(22.0, rect.size.y * 0.16)), Color(1.0, 0.90, 0.66, 0.06), true)
	ci.draw_line(rect.position + Vector2(6, 2), Vector2(rect.end.x - 6, rect.position.y + 2), Color(1.0, 0.94, 0.78, 0.24), 1.4)
	ci.draw_line(Vector2(rect.position.x + 6, rect.end.y - 2), rect.end + Vector2(-6, -2), Color(0.0, 0.0, 0.0, 0.52), 1.6)
	# 双轨黄铜雕花边
	ci.draw_rect(rect, rim_col, false, 2.2)
	if rect.size.y >= 34.0:
		ci.draw_rect(rect.grow(-5.0), Color(rim_col.r, rim_col.g, rim_col.b, 0.36), false, 1.0)
	if corner_gems:
		var arm := minf(16.0, minf(rect.size.x, rect.size.y) * 0.16)
		var gold_hi := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85)
		var tl := rect.position + Vector2(5.0, 5.0)
		var tr := Vector2(rect.end.x - 5.0, rect.position.y + 5.0)
		var bl := Vector2(rect.position.x + 5.0, rect.end.y - 5.0)
		var br := rect.end - Vector2(5.0, 5.0)
		ci.draw_polyline(PackedVector2Array([tl + Vector2(0, arm), tl, tl + Vector2(arm, 0)]), gold_hi, 1.6)
		ci.draw_polyline(PackedVector2Array([tr + Vector2(-arm, 0), tr, tr + Vector2(0, arm)]), gold_hi, 1.6)
		ci.draw_polyline(PackedVector2Array([bl + Vector2(0, -arm), bl, bl + Vector2(arm, 0)]), gold_hi, 1.6)
		ci.draw_polyline(PackedVector2Array([br + Vector2(-arm, 0), br, br + Vector2(0, -arm)]), gold_hi, 1.6)
		var pts := [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]
		for p: Vector2 in pts:
			draw_diamond(ci, p, 4.8, rim_col)
			draw_diamond(ci, p, 2.2, CardData.COL_GOLD_BRIGHT)

# 商业级切角羊皮卷轴选项卡片（供庄家奇遇、钟楼纪事与叙事分支复用）
static func draw_choice_card(ci: CanvasItem, font: Font, rect: Rect2, badge_txt: String, title: String, subtitle: String, hovered: bool = false, accent: Color = CardData.COL_GOLD_FX, sealed: bool = false) -> void:
	var cut := minf(14.0, rect.size.y * 0.20)
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.end.x
	var y1 := rect.end.y
	var pts := PackedVector2Array([
		Vector2(x0 + cut, y0), Vector2(x1 - cut, y0),
		Vector2(x1, y0 + cut), Vector2(x1, y1 - cut),
		Vector2(x1 - cut, y1), Vector2(x0 + cut, y1),
		Vector2(x0, y1 - cut), Vector2(x0, y0 + cut),
	])
	# 柔和投影
	var sh_pts := PackedVector2Array()
	for p: Vector2 in pts:
		sh_pts.append(p + Vector2(0.0, 4.0))
	ci.draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.54))
	# 多层质感底色（暗羊皮绒面，悬停泛起暖金流光）
	var bg_top := CardData.COL_UI_SURFACE_ALT if hovered else (Color("171310") if sealed else Color("221A14"))
	var bg_bot := Color("18120E") if hovered else (Color("110D0A") if sealed else Color("15100C"))
	ci.draw_colored_polygon(pts, bg_bot)
	var top_strip := PackedVector2Array([
		Vector2(x0 + cut, y0), Vector2(x1 - cut, y0),
		Vector2(x1, y0 + cut), Vector2(x1, y0 + rect.size.y * 0.48),
		Vector2(x0, y0 + rect.size.y * 0.48), Vector2(x0, y0 + cut),
	])
	ci.draw_colored_polygon(top_strip, Color(bg_top.r, bg_top.g, bg_top.b, 0.72))
	# 左侧徽章竖隔与鎏金圆章
	var rim := CardData.COL_UI_PRIMARY if hovered else (CardData.COL_BRASS_DARK if sealed else accent)
	var poly_loop := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[6], pts[7], pts[0]])
	ci.draw_polyline(poly_loop, Color(rim.r, rim.g, rim.b, 0.92 if hovered else 0.76), 2.2 if hovered else 1.5)
	var inner_cut := cut - 2.0
	var inner_loop := PackedVector2Array([
		Vector2(x0 + inner_cut + 4.0, y0 + 4.0), Vector2(x1 - inner_cut - 4.0, y0 + 4.0),
		Vector2(x1 - 4.0, y0 + inner_cut + 4.0), Vector2(x1 - 4.0, y1 - inner_cut - 4.0),
		Vector2(x1 - inner_cut - 4.0, y1 - 4.0), Vector2(x0 + inner_cut + 4.0, y1 - 4.0),
		Vector2(x0 + 4.0, y1 - inner_cut - 4.0), Vector2(x0 + 4.0, y0 + inner_cut + 4.0),
		Vector2(x0 + inner_cut + 4.0, y0 + 4.0),
	])
	ci.draw_polyline(inner_loop, Color(rim.r, rim.g, rim.b, 0.28), 1.0)

	var text_cx := rect.get_center().x
	if badge_txt != "":
		var bc := Vector2(x0 + 42.0, rect.get_center().y)
		if sealed:
			draw_wax_seal(ci, bc, 18.0)
			draw_text_outlined(ci, font, bc, badge_txt, 14, CardData.COL_GOLD_BRIGHT, Color(0.05, 0.02, 0.02, 0.95), 1.4)
		else:
			ci.draw_circle(bc, 20.0, Color(0.16, 0.11, 0.055, 0.95))
			ci.draw_arc(bc, 20.0, 0.0, TAU, 24, rim, 1.8)
			ci.draw_arc(bc, 15.5, 0.0, TAU, 20, Color(rim.r, rim.g, rim.b, 0.42), 1.0)
			draw_text_outlined(ci, font, bc, badge_txt, 15, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.96), 1.4)
		ci.draw_line(Vector2(x0 + 74.0, y0 + 16.0), Vector2(x0 + 74.0, y1 - 16.0), Color(rim.r, rim.g, rim.b, 0.34), 1.1)
		text_cx = (x0 + 78.0 + x1 - 24.0) * 0.5
	# 右侧精致菱形指示
	if not sealed:
		draw_diamond(ci, Vector2(x1 - 18.0, rect.get_center().y), 4.2 if hovered else 3.0, CardData.COL_GOLD_BRIGHT if hovered else Color(rim.r, rim.g, rim.b, 0.65))
	# 标题与副文案（统一宽度适配，避免动态叙事文案碰撞右侧指示）
	var title_y := y0 + (rect.size.y * 0.32 if subtitle != "" else rect.size.y * 0.50)
	var text_max_w := (x1 - 28.0) - (x0 + 82.0 if badge_txt != "" else x0 + 28.0)
	draw_text_fit(ci, font, Vector2(text_cx, title_y), title, text_max_w, 18, CardData.COL_GOLD_BRIGHT if not sealed else CardData.COL_BRASS_LIGHT, 12, 0.8)
	if subtitle != "":
		var lines := wrap_cn_text(font, subtitle, 13, text_max_w)
		var sub_y0 := y0 + rect.size.y * 0.64 - float(maxi(0, lines.size() - 1)) * 9.0
		for li in range(mini(2, lines.size())):
			draw_text_outlined(ci, font, Vector2(text_cx, sub_y0 + float(li) * 19.0), lines[li], 13, CardData.COL_IVORY_LIGHT if not sealed else Color(0.68, 0.62, 0.52, 0.85), Color(0.03, 0.02, 0.015, 0.94), 1.2)

# 星屑工坊木刻黄铜展台底座 + 嵌入式价格徽章
static func draw_shelf_pedestal(ci: CanvasItem, font: Font, card_rect: Rect2, price_text: String, affordable: bool, sold: bool = false) -> void:
	var ped_y := card_rect.end.y + 4.0
	var ped_r := Rect2(card_rect.position.x - 4.0, ped_y, card_rect.size.x + 8.0, 40.0)
	# 台面投影
	ci.draw_rect(Rect2(ped_r.position + Vector2(2.0, 5.0), ped_r.size), Color(0.0, 0.0, 0.0, 0.56), true)
	# 梯形木刻展台顶面 + 暗铜立面
	var top_poly := PackedVector2Array([
		Vector2(ped_r.position.x + 8.0, ped_y),
		Vector2(ped_r.end.x - 8.0, ped_y),
		Vector2(ped_r.end.x, ped_y + 10.0),
		Vector2(ped_r.position.x, ped_y + 10.0),
	])
	ci.draw_colored_polygon(top_poly, Color(0.24, 0.175, 0.10, 0.95))
	ci.draw_rect(Rect2(ped_r.position.x, ped_y + 10.0, ped_r.size.x, 30.0), Color(0.11, 0.078, 0.048, 0.97), true)
	var rim := CardData.COL_BRASS_DARK if sold else (CardData.COL_GOLD_BRIGHT if affordable else CardData.COL_WAX_LIGHT)
	ci.draw_line(Vector2(ped_r.position.x + 8.0, ped_y), Vector2(ped_r.end.x - 8.0, ped_y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65), 1.4)
	ci.draw_rect(Rect2(ped_r.position.x, ped_y + 10.0, ped_r.size.x, 30.0), Color(rim.r, rim.g, rim.b, 0.72), false, 1.3)
	# 中央嵌入式圆角价格胶囊
	var pill := Rect2(ped_r.get_center().x - 56.0, ped_y + 13.0, 112.0, 24.0)
	var pbg := Color(0.12, 0.10, 0.08, 0.92) if sold else (Color(0.24, 0.14, 0.05, 0.96) if affordable else Color(0.24, 0.06, 0.06, 0.94))
	draw_sleek_pill(ci, pill, pbg, rim, 1.0)
	draw_text_outlined(ci, font, pill.get_center(), "已 收 归" if sold else price_text, 14, CardData.COL_BRASS_LIGHT if sold else (CardData.COL_GOLD_BRIGHT if affordable else CardData.COL_WAX_LIGHT), Color(0.03, 0.02, 0.01, 0.96), 1.4)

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
	# 全局按钮微交互弹簧：自动感知鼠标悬停上浮、按下缩沉 (0.94x) 与松手弹性过冲 (1.04x -> 1.0x)
	var bkey := "%d_%d_%d_%d" % [int(rect.position.x), int(rect.position.y), int(rect.size.x), int(rect.size.y)]
	var mpos := ci.get_local_mouse_position()
	var is_touch := DisplayServer.is_touchscreen_available()
	var hovered := enabled and (not is_touch) and rect.has_point(mpos)
	var mouse_down := enabled and rect.has_point(mpos) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var st: Dictionary = _btn_springs.get(bkey, {"sc": 1.0, "vel": 0.0, "was_down": false, "sheen": 0.0, "ms": Time.get_ticks_msec()})
	var now_ms := Time.get_ticks_msec()
	var dt := clampf(float(now_ms - int(st["ms"])) / 1000.0, 0.0, 0.05)
	st["ms"] = now_ms
	var target_sc := 0.945 if mouse_down else (1.032 if hovered else 1.0)
	if bool(st["was_down"]) and not mouse_down and hovered:
		st["vel"] = float(st["vel"]) + 1.35 # 松手瞬间清脆回弹脉冲
		st["sheen"] = 1.0
	elif hovered and float(st["sheen"]) <= 0.01 and float(st["sc"]) < 1.01:
		st["sheen"] = 0.85
	st["was_down"] = mouse_down
	if dt > 0.0:
		var cur_sc := float(st["sc"])
		var cur_vel := float(st["vel"])
		var acc := (target_sc - cur_sc) * 320.0 - cur_vel * 24.0
		cur_vel += acc * dt
		cur_sc += cur_vel * dt
		st["sc"] = clampf(cur_sc, 0.88, 1.10)
		st["vel"] = cur_vel
		st["sheen"] = maxf(0.0, float(st["sheen"]) - dt * 2.4)
	if _btn_springs.size() > 96:
		_btn_springs.clear()
	_btn_springs[bkey] = st

	var sc_f := float(st["sc"])
	var c_btn := rect.get_center()
	var r_size := rect.size * sc_f
	var d_rect := Rect2(c_btn - r_size * 0.5 + Vector2(0.0, 2.0 if mouse_down else (-1.2 if hovered else 0.0)), r_size)

	var txt_c := CardData.COL_IVORY_LIGHT
	var top_c := Color("3B3025") if hovered else Color("2C241D")
	var bot_c := Color("1E1813") if hovered else Color("16120E")
	var rim_c := CardData.COL_GOLD_BRIGHT if hovered else CardData.COL_BRASS_LIGHT
	if style == "gold":
		top_c = Color("4E422B") if hovered else Color("3D3524")
		bot_c = Color("261D13") if hovered else Color("1D160F")
		rim_c = CardData.COL_GOLD_BRIGHT if hovered else CardData.COL_GOLD_FX
		txt_c = CardData.COL_GOLD_BRIGHT
	elif style == "crimson":
		top_c = Color("6B2C35") if hovered else Color("54242B")
		bot_c = Color("2E1517") if hovered else Color("221012")
		rim_c = CardData.COL_GOLD_BRIGHT if hovered else Color("D39B68")
		txt_c = Color("FFF1D6") if hovered else Color("FFE8C2")
	if not enabled:
		top_c = Color("1D1814")
		bot_c = Color("120F0C")
		rim_c = Color("4E443A")
		txt_c = Color("8E8476")

	var cut := minf(10.0, d_rect.size.y * 0.22)
	var pts := PackedVector2Array([
		Vector2(d_rect.position.x + cut, d_rect.position.y), Vector2(d_rect.end.x - cut, d_rect.position.y),
		Vector2(d_rect.end.x, d_rect.position.y + cut), Vector2(d_rect.end.x, d_rect.end.y - cut),
		Vector2(d_rect.end.x - cut, d_rect.end.y), Vector2(d_rect.position.x + cut, d_rect.end.y),
		Vector2(d_rect.position.x, d_rect.end.y - cut), Vector2(d_rect.position.x, d_rect.position.y + cut)
	])
	var sh_drop := 1.8 if mouse_down else (5.5 if hovered else 4.0)
	var shadow_pts := PackedVector2Array()
	for p: Vector2 in pts:
		shadow_pts.append(p + Vector2(0.0, sh_drop))
	ci.draw_colored_polygon(shadow_pts, Color(0.0, 0.0, 0.0, 0.52))
	var mid := top_c.lerp(bot_c, 0.48)
	ci.draw_colored_polygon(pts, bot_c)
	var top_pts := PackedVector2Array([
		Vector2(d_rect.position.x + cut, d_rect.position.y), Vector2(d_rect.end.x - cut, d_rect.position.y),
		Vector2(d_rect.end.x, d_rect.position.y + cut), Vector2(d_rect.end.x, d_rect.get_center().y),
		Vector2(d_rect.position.x, d_rect.get_center().y), Vector2(d_rect.position.x, d_rect.position.y + cut)
	])
	ci.draw_colored_polygon(top_pts, top_c)
	var mid_rect := Rect2(d_rect.position.x + 2.0, d_rect.get_center().y - 1.0, d_rect.size.x - 4.0, 2.0)
	ci.draw_rect(mid_rect, Color(mid.r, mid.g, mid.b, 0.34), true)
	# 悬停/点击斜向金属流光扫掠
	var sheen_v := float(st["sheen"])
	if sheen_v > 0.02 and enabled:
		var sp := 1.0 - sheen_v
		var sx := lerpf(d_rect.position.x - 16.0, d_rect.end.x + 16.0, sp)
		var x0 := clampf(sx - 18.0, d_rect.position.x + cut, d_rect.end.x - cut)
		var x1 := clampf(sx + 18.0, d_rect.position.x + cut, d_rect.end.x - cut)
		if x1 > x0 + 1.0:
			ci.draw_rect(Rect2(x0, d_rect.position.y + 2.0, x1 - x0, d_rect.size.y - 4.0), Color(1.0, 0.94, 0.76, 0.18 * sheen_v), true)
	var loop := PackedVector2Array(pts)
	loop.append(pts[0])
	ci.draw_polyline(loop, Color(rim_c.r, rim_c.g, rim_c.b, 0.96 if hovered else (0.90 if enabled else 0.52)), 2.0 if hovered else 1.5)
	ci.draw_line(Vector2(d_rect.position.x + cut + 8.0, d_rect.position.y + 2.0), Vector2(d_rect.end.x - cut - 8.0, d_rect.position.y + 2.0), Color(1.0, 0.95, 0.82, 0.24 if hovered else 0.16), 1.1)
	var corner_a := Color(rim_c.r, rim_c.g, rim_c.b, 0.76 if enabled else 0.30)
	ci.draw_line(Vector2(d_rect.position.x + cut * 0.55, d_rect.get_center().y), Vector2(d_rect.position.x + cut + 4.0, d_rect.get_center().y), corner_a, 1.0)
	ci.draw_line(Vector2(d_rect.end.x - cut * 0.55, d_rect.get_center().y), Vector2(d_rect.end.x - cut - 4.0, d_rect.get_center().y), corner_a, 1.0)
	var eff_glow := maxf(glow, 0.55 if hovered else 0.0)
	if eff_glow > 0.05 and enabled:
		var gc := d_rect.get_center()
		var gcol := CardData.COL_GOLD_BRIGHT if style == "gold" else (CardData.COL_WAX_LIGHT if style == "crimson" else CardData.COL_UI_CYAN)
		ci.draw_circle(gc, d_rect.size.y * 0.72, Color(gcol.r, gcol.g, gcol.b, 0.12 * eff_glow))
		ci.draw_line(Vector2(d_rect.position.x + cut + 6.0, d_rect.position.y + 3.0), Vector2(d_rect.end.x - cut - 6.0, d_rect.position.y + 3.0), Color(gcol.r, gcol.g, gcol.b, 0.42 * eff_glow), 1.4)

	var text_center := d_rect.get_center()
	var text_max_w := d_rect.size.x - (42.0 if icon != "" else 26.0)
	if icon != "":
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x if font != null else 0.0
		var icon_x := text_center.x - tw * 0.5 - 12.0
		text_center.x += 9.0
		match icon:
			"swords":
				draw_icon_swords(ci, Vector2(icon_x, text_center.y), 9.0 * sc_f, txt_c)
			"cards":
				draw_icon_cards(ci, Vector2(icon_x, text_center.y), 9.0 * sc_f, txt_c)
			"bolt":
				draw_icon_bolt(ci, Vector2(icon_x, text_center.y), 9.0 * sc_f, txt_c)
	draw_text_fit(ci, font, text_center, label, text_max_w, maxi(11, int(roundf(float(font_size) * sc_f))), txt_c, 11, 0.8)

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
	draw_text_fit(ci, font, rect.get_center(), "道心 %d/%d" % [hp, max_hp], rect.size.x - 18.0, 14, CardData.COL_IVORY_LIGHT, 11, 0.8)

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
	draw_text_fit(ci, font, Vector2(cx, rect.position.y + 50.0), title, rect.size.x - 26.0, 22, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_IVORY_LIGHT, 13, 0.9)
	if sources_text != "":
		draw_text_fit(ci, font, Vector2(cx, rect.position.y + 78.0), sources_text, rect.size.x - 26.0, 14, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.98), 11, 0.7)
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
		draw_text_fit(ci, font, Vector2(cols_x[k], div_y + 20.0), labels[k], rect.size.x * 0.28, 13, CardData.COL_BRASS_LIGHT, 10, 0.6)
		draw_text_fit(ci, font, Vector2(cols_x[k], div_y + 45.0), vals[k], rect.size.x * 0.28, 17, CardData.COL_GOLD_BRIGHT if k == 0 and star_level >= 2 else CardData.COL_IVORY_LIGHT, 11, 0.8)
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
		draw_text_fit(ci, font, Vector2(pill_r.get_center().x + (10.0 if b_str != "" else 0.0), pill_r.get_center().y), str(traits[ti]), pill_r.size.x - (38.0 if b_str != "" else 12.0), 14, CardData.COL_GOLD_BRIGHT if star_level >= 2 else CardData.COL_IVORY_LIGHT, 11, 0.7)
		ty += 34.0

# 复古鎏金/绯红扑克花色+点数角标（印在每张塔罗卡左上费用珠下方或右上）
static func draw_poker_pip(ci: CanvasItem, font: Font, pos: Vector2, suit: String, rank: int, scale_val: float = 1.0, alpha: float = 1.0) -> void:
	if alpha <= 0.02:
		return
	var is_red := CardData.is_red_suit(suit)
	var w := 36.0 * scale_val
	var h := 20.0 * scale_val
	var r := Rect2(pos.x - w * 0.5, pos.y - h * 0.5, w, h)
	var bg := Color(0.24, 0.065, 0.065, 0.92) if is_red else Color(0.09, 0.08, 0.072, 0.92)
	var rim := Color(0.88, 0.34, 0.32, 0.90) if is_red else Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.88)
	draw_sleek_pill(ci, r, bg, rim, alpha)
	var fg := Color(1.0, 0.62, 0.58, alpha) if is_red else Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha)
	var lbl := "%s%s" % [CardData.suit_symbol(suit), CardData.rank_label(rank)]
	draw_text_outlined(ci, font, r.get_center(), lbl, clampi(int(roundf(11.5 * scale_val)), 10, 16), fg, Color(0.03, 0.02, 0.015, 0.95 * alpha), 1.2)

# 五件圣器武器卡面矢量金属兵器圣徽（高辨识度木刻金属质感）
static func draw_weapon_emblem(ci: CanvasItem, center: Vector2, weapon_id: String, radius: float, alpha: float = 1.0) -> void:
	var bid := CardData.base_card_id(weapon_id)
	var wd: Dictionary = CardData.CARDS.get(bid, {})
	var col: Color = wd.get("color", CardData.COL_GOLD_BRIGHT)
	var ac := Color(col.r, col.g, col.b, alpha)
	var gold := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha)
	# 背后锻造符文圆阵
	ci.draw_circle(center, radius * 1.05, Color(col.r, col.g, col.b, 0.14 * alpha))
	ci.draw_arc(center, radius * 0.96, 0.0, TAU, 32, Color(col.r, col.g, col.b, 0.68 * alpha), 2.0)
	ci.draw_arc(center, radius * 0.72, 0.0, TAU, 24, Color(gold.r, gold.g, gold.b, 0.40 * alpha), 1.2)
	match bid:
		"weapon_halberd":
			# 雷鸣长戟：斜向长杆 + 月牙戟刃 + 雷电折芒
			ci.draw_line(center + Vector2(-radius * 0.58, radius * 0.62), center + Vector2(radius * 0.52, -radius * 0.58), gold, 3.8)
			var blade := PackedVector2Array([
				center + Vector2(radius * 0.12, -radius * 0.36),
				center + Vector2(radius * 0.68, -radius * 0.72),
				center + Vector2(radius * 0.44, -radius * 0.08),
				center + Vector2(radius * 0.18, -radius * 0.18),
			])
			ci.draw_colored_polygon(blade, ac)
			ci.draw_arc(center + Vector2(-radius * 0.06, -radius * 0.18), radius * 0.34, -2.5, -0.5, 12, gold, 2.8)
		"weapon_fang":
			# 噬魂血刃：绯红弯刀弧刃 + 护手宝石
			var fang := PackedVector2Array([
				center + Vector2(-radius * 0.45, radius * 0.45),
				center + Vector2(-radius * 0.10, -radius * 0.10),
				center + Vector2(radius * 0.58, -radius * 0.62),
				center + Vector2(radius * 0.36, 0.04),
				center + Vector2(-radius * 0.22, radius * 0.48),
			])
			ci.draw_colored_polygon(fang, ac)
			ci.draw_line(center + Vector2(-radius * 0.52, radius * 0.22), center + Vector2(-radius * 0.08, radius * 0.58), gold, 3.6)
			draw_diamond(ci, center + Vector2(-radius * 0.28, radius * 0.38), radius * 0.16, gold)
		"weapon_prism":
			# 寒霜棱镜：八面冰晶棱柱 + 折射星芒
			var crystal := PackedVector2Array([
				center + Vector2(0, -radius * 0.72),
				center + Vector2(radius * 0.42, -radius * 0.12),
				center + Vector2(0, radius * 0.72),
				center + Vector2(-radius * 0.42, -radius * 0.12),
			])
			ci.draw_colored_polygon(crystal, ac)
			ci.draw_polyline(PackedVector2Array([crystal[0], crystal[1], crystal[2], crystal[3], crystal[0]]), gold, 2.0)
			ci.draw_line(center + Vector2(0, -radius * 0.70), center + Vector2(0, radius * 0.70), Color(1.0, 1.0, 1.0, 0.72 * alpha), 1.8)
		"weapon_hammer":
			# 破甲重锤：鎏金巨锤头 + 锻铁锤柄
			ci.draw_line(center + Vector2(-radius * 0.52, radius * 0.58), center + Vector2(radius * 0.22, -radius * 0.22), gold, 4.4)
			var head := PackedVector2Array([
				center + Vector2(-radius * 0.20, -radius * 0.58),
				center + Vector2(radius * 0.64, -radius * 0.10),
				center + Vector2(radius * 0.36, radius * 0.28),
				center + Vector2(-radius * 0.48, -radius * 0.20),
			])
			ci.draw_colored_polygon(head, ac)
			ci.draw_polyline(PackedVector2Array([head[0], head[1], head[2], head[3], head[0]]), gold, 2.0)
		_:
			# 星界狙镜：浑天仪狙击十字镜圈
			ci.draw_arc(center, radius * 0.58, 0.0, TAU, 28, gold, 3.0)
			ci.draw_arc(center, radius * 0.32, 0.0, TAU, 20, ac, 2.0)
			ci.draw_line(center + Vector2(-radius * 0.78, 0), center + Vector2(radius * 0.78, 0), gold, 1.8)
			ci.draw_line(center + Vector2(0, -radius * 0.78), center + Vector2(0, radius * 0.78), gold, 1.8)
			ci.draw_circle(center, radius * 0.12, ac)
