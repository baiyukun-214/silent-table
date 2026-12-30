class_name TarotRenderer
extends RefCounted

const BoardFigures = preload("res://scripts/ui/figure_cache.gd")

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

# ── Global Design System Tokens (silent-table-ui-design-system.html) ─────────
# 严守三层明度纪律：底层压黑 ≤ 18%，最高亮度让给火漆暗牌、3★ 觉醒边缘光与核心 CTA。
const DS_OBSIDIAN := Color("0B0C10")       # 深渊曜石（底层背景、四角暗角、主城深空）
const DS_PAPER := Color("0E1014")          # 深空底板
const DS_SLATE := Color("151820")          # 灰雾石板（暗面主容器）
const DS_SLATE_ALT := Color("1A1D24")      # 灰雾石板亮面（棋盘格底、次级胶囊）
const DS_GILDED := Color("E5B85B")         # 鎏金星轨（边框、高亮、主焦点）
const DS_GILDED_TEXT := Color("F2CC7B")    # 鎏金亮字（标题、强调数值）
const DS_WAX := Color("C83E3B")            # 封蜡猩红（火漆印、警报、高危按钮）
const DS_WAX_BRIGHT := Color("D94A4A")     # 猩红高光
const DS_WAX_TEXT := Color("F27979")       # 猩红警示字
const DS_PARCHMENT := Color("EAE0CC")      # 陈旧羊皮（撕裂纸按钮底、碑文）
const DS_INK_LIGHT := Color("F3EDE2")      # 主浅墨字
const DS_INK_SECONDARY := Color("D8D0C3")  # 次浅墨字
const DS_MUTED := Color("A39B8F")          # 辅助说明灰
const DS_INK_DARK := Color("120E0B")       # 羊皮纸上的厚重深墨字
const DS_HAIRLINE := Color(0.953, 0.929, 0.886, 0.14) # 14% 暖白分隔细线
const DS_BRONZE_TOP := Color("A58E61")     # 古铜卷轴铭牌上沿
const DS_BRONZE_BOT := Color("76623E")     # 古铜卷轴铭牌下沿
const DS_ARCANA_PURPLE := Color("6B4CE6")  # 灵力秘晶紫

# 字体层级与触控/布局硬指标（720×1280 逻辑画布）
const FONT_SERIF_PATH := "res://assets/fonts/NotoSerifSC-VF.ttf"
const FONT_LATIN_PATH := "res://assets/fonts/Cinzel-VF.ttf"
const FONT_FALLBACK_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"
const OPENTYPE_WGHT_TAG := 2003265652  # TextServer.name_to_tag("wght")
const DS_FONT_HERO := 40
const DS_FONT_H1 := 32
const DS_FONT_H2 := 24
const DS_FONT_H3 := 18
const DS_FONT_BODY := 15
const DS_FONT_CAPTION := 12
const DS_FONT_NUM := 16
const DS_NAV_BAR_H := 122.0
const DS_TOUCH_MIN := 88.0

static var _font_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _report_frame_cutout_cache: Texture2D = null
static var _workshop_bg_clean_cache: Texture2D = null
static var _event_peddler_clean_cache: Texture2D = null

# 构建「Cinzel（英文/罗马数字）+ Noto Serif SC（中文/标点）」多字重复合字体
static func _make_composite_font(latin_wght: int, cn_wght: int, glyph_spacing: int = 0) -> Font:
	var key := "%d_%d_%d" % [latin_wght, cn_wght, glyph_spacing]
	if _font_cache.has(key):
		return _font_cache[key] as Font
	var latin_ff := load(FONT_LATIN_PATH) as FontFile
	var serif_ff := load(FONT_SERIF_PATH) as FontFile
	if latin_ff == null or serif_ff == null:
		var fb := load(FONT_FALLBACK_PATH) as Font
		_font_cache[key] = fb
		return fb
	var cn_var := FontVariation.new()
	cn_var.base_font = serif_ff
	cn_var.variation_opentype = {OPENTYPE_WGHT_TAG: cn_wght}
	if glyph_spacing != 0:
		cn_var.spacing_glyph = glyph_spacing
	var main_var := FontVariation.new()
	main_var.base_font = latin_ff
	main_var.variation_opentype = {OPENTYPE_WGHT_TAG: latin_wght}
	if glyph_spacing != 0:
		main_var.spacing_glyph = glyph_spacing
	main_var.fallbacks = [cn_var]
	_font_cache[key] = main_var
	return main_var

# 超粗宋黑标题体（Cinzel 700 + Noto Serif SC 900）：主标题、火漆卷轴主 CTA
static func font_display_black() -> Font:
	return _make_composite_font(700, 900, 0)

# 粗宋体标题（Cinzel 700 + Noto Serif SC 700）：波次、卡牌名、按钮、碑文
static func font_display_bold() -> Font:
	return _make_composite_font(700, 700, 0)

# 中粗宋体正文（Cinzel 600 + Noto Serif SC 500）：全游戏默认正文字体
static func font_body_serif() -> Font:
	return _make_composite_font(600, 500, 0)

# 宽字距古典罗马衬线副标（Cinzel 600 + Noto Serif SC 500, spacing=2）
static func font_latin_caps() -> Font:
	return _make_composite_font(600, 500, 2)
static var _mesh_indices: PackedInt32Array = PackedInt32Array()
static var _mesh_pts: PackedVector2Array = PackedVector2Array()
static var _mesh_uvs: PackedVector2Array = PackedVector2Array()
static var _mesh_cols: PackedColorArray = PackedColorArray()
static var _quad_indices: PackedInt32Array = PackedInt32Array()
static var _quad_pts: PackedVector2Array = PackedVector2Array()
static var _quad_uvs: PackedVector2Array = PackedVector2Array()
static var _quad_cols: PackedColorArray = PackedColorArray()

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

# 遮罩与背景共用渐变，端点可以完全透明，避免安全区出现硬色带。
static func draw_vertical_fade(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color) -> void:
	if not rect.has_area():
		return
	ci.draw_polygon(PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
			rect.end, Vector2(rect.position.x, rect.end.y)]), PackedColorArray([top, top, bottom, bottom]))

# 书页上下衬底仅在屏幕比原稿长时显露，向标题和导航内侧逐步淡出。
static func draw_edge_texture(ci: CanvasItem, screen: Rect2, texture: Texture2D, tint: Color) -> void:
	if texture == null or screen.size.y < 1281.0:
		return
	var clear := Color(tint, 0)
	var aspect := texture.get_size().aspect()
	for is_top in [true, false]:
		var h := 90.0 - screen.position.y if is_top else screen.end.y - 1140.0
		var y := screen.position.y if is_top else screen.end.y - h
		var dv := h * aspect / screen.size.x
		var start := 0.0 if is_top else 1.0 - dv
		var a: Color = tint if is_top else clear
		var b: Color = clear if is_top else tint
		ci.draw_polygon(PackedVector2Array([Vector2(screen.position.x, y), Vector2(screen.end.x, y),
				Vector2(screen.end.x, y + h), Vector2(screen.position.x, y + h)]),
				PackedColorArray([a, a, b, b]), PackedVector2Array([Vector2(0, start), Vector2(1, start),
				Vector2(1, start + dv), Vector2(0, start + dv)]), texture)

# 保留固定舞台中间的牌格、书页和桌面。仅向上下延展画面边缘的雾、拱顶和地面。
static func draw_stage_backdrop(ci: CanvasItem, tex: Texture2D, screen: Rect2, tint: Color, upper: float, lower: float) -> void:
	if tex == null:
		return
	var stage := Vector2(720, 1280)
	var source := tex.get_size() / stage
	if screen.size.x > stage.x + 0.5:
		draw_tex_aspect_fill(ci, tex, screen, tint.darkened(0.35))
	var top := minf(0, screen.position.y)
	var bottom := maxf(stage.y, screen.end.y)
	if top >= -0.5 and bottom <= stage.y + 0.5:
		ci.draw_texture_rect(tex, Rect2(Vector2.ZERO, stage), false, tint)
		return
	var src_y := [0.0, upper, lower, stage.y]
	var dst_y := [top, upper, lower, bottom]
	for i in range(3):
		var src := Rect2(0, src_y[i], stage.x, src_y[i + 1] - src_y[i])
		var dst := Rect2(0, dst_y[i], stage.x, dst_y[i + 1] - dst_y[i])
		ci.draw_texture_rect_region(tex, dst, Rect2(src.position * source, src.size * source), tint, false, false)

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

# Leave from the near edge of the portrait, including shots below or beside it.
static func guardian_muzzle(center: Vector2, target: Vector2, star: int) -> Vector2:
	var aim := center.direction_to(target)
	var radius := 40.0 + 3.0 * (star - 1)
	var reach := radius * (1.0 - 0.19 * absf(aim.y)) - 2.0
	return center + aim * minf(reach, center.distance_to(target) * 0.70)

# 前摇、发力、收势只作用于胸像。底座、冠星、蓄能和铭牌留在格心。
static func _strike_pose(bid: String, kick: float, aim: Vector2, windup: Vector2) -> Vector4:
	var heavy := bid in ["knight", "gargoyle", "colossus"]
	var winged := bid in ["eagle", "storm_eagle", "owl", "obsidian_seraph"]
	var caster := bid in ["prophet", "stag"]
	var draw_back := windup.length()
	var t := 1.0 - clampf(kick, 0.0, 1.0)
	var push := smoothstep(-0.10, 0.18 if heavy else 0.12, t) * (1.0 - smoothstep(0.22 if heavy else 0.13, 1.0, t))
	var offset := aim * push * (9.0 if heavy else 6.0) - windup * (4.2 if heavy else 2.8)
	var turn := offset.x * 0.011
	if winged:
		offset.y -= push * 4.0
		turn *= 1.45
	elif caster:
		offset = offset * 0.46 + Vector2.UP * (push * 5.0 + draw_back * 2.0)
	elif bid in ["scorpion", "plague_hydra"]:
		var lash := sin(t * TAU) * push
		offset += aim.orthogonal() * (lash * 3.5)
		turn += lash * 0.09
	return Vector4(offset.x, offset.y, turn, push * (0.145 if heavy else 0.105) - draw_back * 0.045)

# deprecated: 旧版圆形肖像章棋子，已被 draw_board_figure 抠图角色站台替代
static func draw_board_medallion_guardian(
	ci: CanvasItem, font: Font, center: Vector2, row_ratio: float,
	unit_id: String, star_level: int, kick: float, flash: float,
	anim_t: float, recoil: Vector2, accent_col: Color,
	mp_cur: int, mp_max: int, weapons: Array, short_name: String, windup := Vector2.ZERO
) -> void:
	var bid := CardData.base_card_id(unit_id)
	var is_plus := CardData.is_upgraded_id(unit_id)
	var persp := lerpf(0.91, 1.06, clampf(row_ratio, 0.0, 1.0))
	var phase_off := center.x * 0.023 + center.y * 0.019
	var breathe := sin(anim_t * 2.9 + phase_off) * 1.6
	var pose := Vector4.ZERO
	if (kick > 0.0 and not recoil.is_zero_approx()) or not windup.is_zero_approx():
		pose = _strike_pose(bid, kick, recoil.normalized(), windup)
	var p := center

	var rx := (38.0 if star_level == 1 else (41.0 if star_level == 2 else 44.0)) * persp
	var ry := rx * 0.86
	var base_y := p.y + 4.0 * persp

	# 1. 桌面暖烛斜向柔焦接触阴影 + 高阶星轨底环
	var sh_pts := PackedVector2Array()
	for k in range(20):
		var a := float(k) * TAU / 20.0
		sh_pts.append(Vector2(center.x + 2.5 + cos(a) * rx * 1.06, center.y + 12.0 * persp + sin(a) * ry * 0.72))
	ci.draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.54))

	if star_level >= 2 or pose.w > 0.0:
		var spread := Vector2(rx * 1.44, ry * 1.26)
		var light := accent_col.lerp(CardData.COL_GOLD_FX, 0.32)
		ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(center - spread, spread * 2.0), false, Color(light, 0.29 + maxf(0.0, pose.w)))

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
	var tex := unit_texture(bid, star_level)
	if tex != null:
		var face := CardShowcase.portrait_focus(bid, tex)
		var face_center := Vector2(p.x + pose.x, base_y - 3 * persp + breathe * 0.5 + pose.y)
		var portrait_span := face.z * 1.46 / (rx * (1.0 + pose.w))
		var lift := maxf(0.0, -pose.y) + maxf(0.0, pose.w) * 24.0
		var uv_scale := Vector2(portrait_span, portrait_span * tex.get_width() / float(tex.get_height()))
		var poly_pts := PackedVector2Array()
		var poly_uvs := PackedVector2Array()
		var poly_cols := PackedColorArray()
		var tint := Color(1.06, 1.04, 1.02, 1.0).lerp(Color(1.32, 1.22, 1.10), clampf(flash + pose.w, 0.0, 1.0))
		for k in range(SEG):
			var a := float(k) * TAU / float(SEG)
			var ca := cos(a)
			var sa := sin(a)
			# 上半弧（sa < 0）向上舒展形成立体破框感，下半弧严格收在金属椭圆内槽！
			var expand_top := 1.24 if sa < 0.0 else 0.96
			var px := p.x + ca * (rx - 1.5) * (1.06 if sa < 0.0 else 0.97)
			var py := base_y + sa * (ry * 0.82 - 1.5) * expand_top
			var point := Vector2(px, py) + Vector2(pose.x * 0.70, -lift) * maxf(0, -sa)
			var uv := Vector2(face.x, face.y) + (point - face_center).rotated(-pose.z) * uv_scale
			poly_pts.append(point)
			poly_uvs.append(uv.clamp(Vector2.ZERO, Vector2.ONE))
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
		var crown_y := base_y - ry * 0.73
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
		var pill_w := clampf(float(short_name.length()) * 13.0 + 14.0, 46.0, 86.0) * persp
		var pill_r := Rect2(p.x - pill_w * 0.5, base_y + ry * 0.82 + 5.0, pill_w, 17.0)
		draw_sleek_pill(ci, pill_r, Color(0.07, 0.052, 0.038, 0.90), rim_col, 0.95)
		draw_text_fit(ci, font, pill_r.get_center(), short_name, pill_w - 8.0, 13, CardData.COL_GOLD_BRIGHT if (star_level >= 2 or is_plus) else CardData.COL_IVORY_LIGHT, 9, 0.6)

# 统一计算棋盘抠图站台守卫的透视尺寸、脚底锚点、立绘矩形与胸口视觉锚点
static func board_figure_metrics(
	cell_center: Vector2, row_top: float, row_h: float, cell_w: float,
	row_ratio: float, unit_id: String, star_level: int
) -> Dictionary:
	var persp := lerpf(0.90, 1.06, clampf(row_ratio, 0.0, 1.0))
	var star_scale := 1.0 if star_level <= 1 else (1.06 if star_level == 2 else 1.14)
	var foot := Vector2(cell_center.x, row_top + row_h * 0.78)
	var tune: Dictionary = BoardFigures.get_tune(unit_id)
	var entry: Dictionary = BoardFigures.get_entry(unit_id, star_level)
	var aspect := float(entry.get("aspect", 0.65))

	var fig_h := row_h * 1.30 * persp * float(tune.get("scale", 1.0)) * star_scale
	var fig_w := fig_h * aspect
	var max_w := cell_w * 0.92
	if fig_w > max_w and fig_w > 1.0:
		var shrink := max_w / fig_w
		fig_w = max_w
		fig_h *= shrink

	var off: Vector2 = tune.get("offset", Vector2.ZERO) * persp
	var ped_rx := (32.0 if star_level <= 1 else (35.0 if star_level == 2 else 38.0)) * persp
	var ped_ry := ped_rx * 0.34
	var ped_thick := (5.2 if star_level >= 2 else 4.0) * persp
	# 人物脚底略微嵌入站台半个厚度，消除漂浮感
	var body_foot := foot + off + Vector2(0.0, ped_thick * 0.45)
	var body_rect := Rect2(body_foot.x - fig_w * 0.5, body_foot.y - fig_h, fig_w, fig_h)
	var chest_anchor := Vector2(foot.x, foot.y - fig_h * 0.62)

	return {
		"persp": persp,
		"star_scale": star_scale,
		"foot": foot,
		"body_foot": body_foot,
		"body_rect": body_rect,
		"fig_w": fig_w,
		"fig_h": fig_h,
		"ped_rx": ped_rx,
		"ped_ry": ped_ry,
		"ped_thick": ped_thick,
		"chest_anchor": chest_anchor,
		"entry": entry,
	}

static func _ease_out_back(t: float) -> float:
	var x := clampf(t, 0.0, 1.0)
	const C1 := 1.70158
	const C3 := C1 + 1.0
	return 1.0 + C3 * pow(x - 1.0, 3.0) + C1 * pow(x - 1.0, 2.0)

# 内部辅助：按 reveal(0..1) 沿 y 轴从下向上裁剪展开绘制角色（含 8 向轮廓描边 + 内衬影 + 白闪）
static func _draw_figure_sprite_local(
	ci: CanvasItem, entry: Dictionary, local_rect: Rect2,
	persp: float, star_level: int, anim_t: float, phase_off: float,
	accent_col: Color, ready_ult: bool, fuse_highlight: float,
	flash_alpha: float, reveal: float = 1.0, alpha: float = 1.0
) -> void:
	var body_tex: Texture2D = entry.get("body_tex", null)
	if body_tex == null or reveal <= 0.01 or alpha <= 0.01:
		return
	var sil_tex: Texture2D = entry.get("sil_tex", null)
	var rv := clampf(reveal, 0.0, 1.0)
	var tw := float(body_tex.get_width())
	var th := float(body_tex.get_height())
	var src_r := Rect2(0.0, 0.0, tw, maxf(1.0, th * rv))
	var dst_h := local_rect.size.y * rv
	var dst_r := Rect2(local_rect.position.x, local_rect.end.y - dst_h, local_rect.size.x, dst_h)

	if sil_tex != null:
		var outline_px := (2.2 if star_level >= 3 else 1.6) * persp
		var outline_a := 0.82 if star_level >= 3 else 0.74
		var out_col := accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.35 if star_level >= 2 else 0.18)
		if ready_ult:
			out_col = out_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55)
			outline_a = 0.92
		if star_level >= 3:
			outline_px += sin(anim_t * 4.2 + phase_off) * 0.35 * persp
		if fuse_highlight > 0.01:
			var fp := 0.55 + 0.45 * sin(anim_t * TAU * 6.0)
			out_col = out_col.lerp(CardData.COL_GOLD_BRIGHT, 0.72 * fp)
			outline_px += 0.9 * fp * persp
			outline_a = maxf(outline_a, 0.96 * fp)
		var o_tint := Color(out_col.r, out_col.g, out_col.b, outline_a * alpha)
		const DIRS := [
			Vector2(1.0, 0.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(0.0, -1.0),
			Vector2(0.707, 0.707), Vector2(-0.707, 0.707), Vector2(0.707, -0.707), Vector2(-0.707, -0.707),
		]
		for d: Vector2 in DIRS:
			ci.draw_texture_rect_region(sil_tex, Rect2(dst_r.position + d * outline_px, dst_r.size), src_r, o_tint, false)
		# 轻微深色内衬偏移阴影，让暗色角色从石桌剥离更立体
		ci.draw_texture_rect_region(sil_tex, Rect2(dst_r.position + Vector2(0.0, 1.2 * persp), dst_r.size), src_r, Color(0.0, 0.0, 0.0, 0.35 * alpha), false)

	# 守卫主体立绘（锚定于站台脚底）
	var body_tint := Color(1.05, 1.04, 1.02, alpha)
	ci.draw_texture_rect_region(body_tex, dst_r, src_r, body_tint, false)

	# 受击 / 奥义释放 / 登台白闪叠加
	if flash_alpha > 0.01 and sil_tex != null:
		ci.draw_texture_rect_region(sil_tex, dst_r, src_r, Color(1.0, 0.98, 0.92, clampf(flash_alpha, 0.0, 0.92) * alpha), false)

# 新版棋盘守卫：透明抠图全身/半身站台形态 + 脚底支点动效 + 卡牌落桌碎光登台出场演出
static func draw_board_figure(
	ci: CanvasItem, font: Font,
	cell_center: Vector2, row_top: float, row_h: float, cell_w: float, row_ratio: float,
	unit_id: String, star_level: int, kick: float, flash: float,
	anim_t: float, recoil: Vector2, accent_col: Color,
	mp_cur: int, mp_max: int, weapons: Array, short_name: String,
	windup := Vector2.ZERO, name_alpha: float = 0.0, fuse_highlight: float = 0.0,
	base_offset: Vector2 = Vector2.ZERO, appear_t: float = 1.0,
	cell_quad: PackedVector2Array = PackedVector2Array(),
	is_fusion: bool = false, prev_unit_id: String = "", prev_star: int = 1
) -> void:
	var bid := CardData.base_card_id(unit_id)
	var is_plus := CardData.is_upgraded_id(unit_id)
	var m := board_figure_metrics(cell_center, row_top, row_h, cell_w, row_ratio, bid, star_level)
	var persp: float = m["persp"]
	var foot: Vector2 = m["foot"]
	var body_rect: Rect2 = m["body_rect"]
	var fig_h: float = m["fig_h"]
	var ped_rx: float = m["ped_rx"]
	var ped_ry: float = m["ped_ry"]
	var ped_thick: float = m["ped_thick"]
	var entry: Dictionary = m["entry"]
	var phase_off := cell_center.x * 0.023 + cell_center.y * 0.019
	var ready_ult := (mp_max > 0 and mp_cur >= mp_max - 1)
	var rim_col := CardData.COL_GOLD_BRIGHT if (star_level >= 3 or is_plus) else (accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.55) if star_level == 2 else CardData.COL_BRASS_LIGHT)
	var at := clampf(appear_t, 0.0, 1.0)
	var in_ceremony := at < 0.999
	var fusion_ceremony := in_ceremony and is_fusion and prev_unit_id != ""
	var drop_ceremony := in_ceremony and not fusion_ceremony

	# 计算出场各阶段系数
	var ped_scale := 1.0
	if drop_ceremony:
		ped_scale = clampf((at - 0.30) / 0.15, 0.0, 1.0)
	var ui_alpha := 1.0 if not in_ceremony else clampf((at - 0.78) / 0.22, 0.0, 1.0)

	# === 出场阶段 1（非融合）：0.00..0.45 透视平躺卡牌落桌 + 落地尘环 + 闪白碎裂 ===
	if drop_ceremony and at < 0.48:
		var q := cell_quad
		if q.size() < 4:
			var qw := cell_w * 0.42
			var qh := row_h * 0.40
			q = PackedVector2Array([
				foot + Vector2(-qw * 0.90, -qh),
				foot + Vector2(qw * 0.90, -qh),
				foot + Vector2(qw, qh * 0.55),
				foot + Vector2(-qw, qh * 0.55),
			])
		var t_drop := clampf(at / 0.30, 0.0, 1.0)
		var drop_y := -24.0 * persp * pow(1.0 - t_drop, 2.2)
		var shat_u := clampf((at - 0.30) / 0.15, 0.0, 1.0)
		var card_alpha := 1.0 - shat_u
		if card_alpha > 0.02:
			var q_c := (q[0] + q[1] + q[2] + q[3]) * 0.25
			var sc_card := lerpf(1.06, 1.0, t_drop) * (1.0 + shat_u * 0.12)
			var card_q := PackedVector2Array()
			var sh_q := PackedVector2Array()
			for i in range(4):
				var p_base := q_c + (q[i] - q_c) * Vector2(0.76 * sc_card, 0.86 * sc_card)
				card_q.append(p_base + Vector2(0.0, drop_y))
				sh_q.append(p_base + Vector2(2.0, 4.0 + maxf(0.0, -drop_y * 0.18)))
			ci.draw_colored_polygon(sh_q, Color(0.0, 0.0, 0.0, 0.42 * t_drop * card_alpha))
			var back_tex := get_tex("res://assets/ui/card_back.png")
			if back_tex != null:
				var c_tint := Color(1.05, 1.02, 0.98, card_alpha).lerp(Color(1.85, 1.75, 1.45, card_alpha), shat_u)
				draw_perspective_quad_tex(ci, back_tex, card_q, c_tint)
			else:
				ci.draw_colored_polygon(card_q, Color(0.14, 0.11, 0.09, card_alpha))
			if shat_u > 0.01:
				ci.draw_colored_polygon(card_q, Color(1.0, 0.96, 0.84, 0.78 * shat_u * card_alpha))
			var card_loop := PackedVector2Array([card_q[0], card_q[1], card_q[2], card_q[3], card_q[0]])
			ci.draw_polyline(card_loop, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88 * card_alpha), 2.0, true)

		# 落地尘环（0.22..0.38）
		if at >= 0.22 and at <= 0.38:
			var du := (at - 0.22) / 0.16
			var dust_pts := PackedVector2Array()
			for k in range(21):
				var a := float(k) * TAU / 20.0
				dust_pts.append(foot + Vector2(cos(a) * ped_rx * (0.78 + du * 0.58), sin(a) * ped_ry * (0.85 + du * 0.65)))
			ci.draw_polyline(dust_pts, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, (1.0 - du) * 0.62), 2.2 * persp, true)

	# 1. 双层接触柔影 + 2. 透视符文站台（受 ped_scale 控制展开，保持贴地不随身体倾斜）
	const SEG := 20
	if ped_scale > 0.01:
		var rx_now := ped_rx * ped_scale
		var ry_now := ped_ry * ped_scale
		var th_now := ped_thick * ped_scale
		var sh_out := PackedVector2Array()
		var sh_in := PackedVector2Array()
		var sh_c := foot + Vector2(2.0 * persp, th_now + 3.2 * persp)
		for k in range(SEG):
			var a := float(k) * TAU / float(SEG)
			var ca := cos(a)
			var sa := sin(a)
			sh_out.append(sh_c + Vector2(ca * rx_now * 1.24, sa * ry_now * 1.32))
			sh_in.append(sh_c + Vector2(ca * rx_now * 0.92, sa * ry_now * 0.96))
		ci.draw_colored_polygon(sh_out, Color(0.0, 0.0, 0.0, 0.24 * ped_scale))
		ci.draw_colored_polygon(sh_in, Color(0.0, 0.0, 0.0, 0.50 * ped_scale))

		var wall_col := Color("6E5223") if star_level >= 3 else (Color("524028") if star_level == 2 else Color("342A1E"))
		var bot_oval := PackedVector2Array()
		var top_oval := PackedVector2Array()
		var inner_oval := PackedVector2Array()
		for k in range(SEG):
			var a := float(k) * TAU / float(SEG)
			var ca := cos(a)
			var sa := sin(a)
			bot_oval.append(Vector2(foot.x + ca * rx_now, foot.y + th_now + sa * ry_now))
			top_oval.append(Vector2(foot.x + ca * rx_now, foot.y + sa * ry_now))
			inner_oval.append(Vector2(foot.x + ca * (rx_now * 0.82), foot.y + sa * (ry_now * 0.80)))
		ci.draw_colored_polygon(bot_oval, wall_col)
		ci.draw_colored_polygon(top_oval, Color("1A1511"))
		ci.draw_colored_polygon(inner_oval, Color(0.10, 0.08, 0.06, 1.0).lerp(Color(accent_col.r, accent_col.g, accent_col.b, 1.0), 0.30 if star_level >= 2 else 0.16))

		var top_loop := PackedVector2Array()
		for k in range(SEG + 1):
			top_loop.append(top_oval[k % SEG])
		ci.draw_polyline(top_loop, rim_col, 2.2 if star_level >= 2 else 1.6, true)

		if star_level >= 2:
			var breath := 0.58 + 0.34 * sin(anim_t * 3.2 + phase_off)
			var aura_oval := PackedVector2Array()
			for k in range(SEG + 1):
				var a := float(k) * TAU / float(SEG)
				aura_oval.append(Vector2(foot.x + cos(a) * (rx_now * 1.12), foot.y + sin(a) * (ry_now * 1.15)))
			ci.draw_polyline(aura_oval, Color(accent_col.r, accent_col.g, accent_col.b, 0.56 * breath * ped_scale), 1.6, true)

		if star_level >= 3:
			# 3★ 淡垂直光柱（克制 alpha <= 0.16，绝不遮挡同行或上方单位）
			var col_w := rx_now * 1.32
			var col_h := fig_h * 0.92 * ped_scale
			var col_top := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.0)
			var col_bot := Color(accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.5).r, accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.5).g, accent_col.lerp(CardData.COL_GOLD_BRIGHT, 0.5).b, 0.15 * ped_scale)
			ci.draw_polygon(
				PackedVector2Array([
					Vector2(foot.x - col_w * 0.44, foot.y - col_h),
					Vector2(foot.x + col_w * 0.44, foot.y - col_h),
					Vector2(foot.x + col_w * 0.56, foot.y),
					Vector2(foot.x - col_w * 0.56, foot.y),
				]),
				PackedColorArray([col_top, col_top, col_bot, col_bot])
			)
			# 3★ 旋转双段符文弧（直接椭圆投影采样，仅 2 次 draw_polyline）
			for r_i in range(2):
				var start_a := anim_t * (1.25 if r_i == 0 else -0.95) + phase_off + float(r_i) * PI
				var arc_pts := PackedVector2Array()
				var r_mul := 1.24 if r_i == 0 else 1.34
				for s_i in range(9):
					var aa := start_a + float(s_i) * (PI * 0.55 / 8.0)
					arc_pts.append(Vector2(foot.x + cos(aa) * rx_now * r_mul, foot.y + sin(aa) * ry_now * r_mul))
				ci.draw_polyline(arc_pts, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * ped_scale), 1.6, true)
			# 最多 4 颗上升金尘微粒
			for mi in range(4):
				var mt := fposmod(anim_t * 0.55 + float(mi) * 0.25 + phase_off * 0.1, 1.0)
				var mx := foot.x + sin(float(mi) * 2.1 + anim_t * 1.9) * (rx_now * 0.72)
				var my := foot.y - mt * (fig_h * 0.78)
				var ma := sin(mt * PI) * 0.72 * ped_scale
				ci.draw_circle(Vector2(mx, my), 1.7 + (1.0 - mt) * 0.9, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ma))

		# 融合登台鎏金脉动环（0.32..0.88）
		if fusion_ceremony and at >= 0.30 and at <= 0.90:
			var pu := (at - 0.30) / 0.60
			var pulse_pts := PackedVector2Array()
			for k in range(SEG + 1):
				var a := float(k) * TAU / float(SEG)
				pulse_pts.append(foot + Vector2(cos(a) * ped_rx * (1.05 + pu * 0.72), sin(a) * ped_ry * (1.08 + pu * 0.76)))
			ci.draw_polyline(pulse_pts, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (1.0 - pu) * 0.88), 2.8 * persp, true)

		# 脚底柔和径向属性雾（帮助胸像/宽底角色与站台自然过渡）
		var mist_glow := VfxTextures.soft_glow()
		if mist_glow != null:
			var mist_r := Vector2(rx_now * 1.18, ry_now * 1.65)
			var mist_col := accent_col.lerp(CardData.COL_GOLD_FX, 0.35 if star_level >= 2 else 0.18)
			ci.draw_texture_rect(mist_glow, Rect2(foot - mist_r, mist_r * 2.0), false, Color(mist_col.r, mist_col.g, mist_col.b, (0.42 if star_level >= 2 else 0.30) * ped_scale))

	# 奥义释放爆发环（flash > 0.35 时在脚底绽放金色冲击环）
	if flash > 0.35 and not in_ceremony:
		var fu := clampf((flash - 0.35) / 0.65, 0.0, 1.0)
		var ring_r := 1.08 + (1.0 - fu) * 0.72
		var ult_pts := PackedVector2Array()
		for k in range(SEG + 1):
			var a := float(k) * TAU / float(SEG)
			ult_pts.append(foot + Vector2(cos(a) * ped_rx * ring_r, sin(a) * ped_ry * ring_r))
		ci.draw_polyline(ult_pts, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fu * 0.86), 2.8 * persp, true)

	# === 出场阶段 2（融合旧角闪白收缩）：0.00..0.35 ===
	if fusion_ceremony and at < 0.36:
		var old_u := clampf(at / 0.35, 0.0, 1.0)
		var old_bid := CardData.base_card_id(prev_unit_id)
		var old_m := board_figure_metrics(cell_center, row_top, row_h, cell_w, row_ratio, old_bid, prev_star)
		var old_rect: Rect2 = old_m["body_rect"]
		var old_sc := lerpf(1.0, 0.25, old_u * old_u)
		var old_local := Rect2(old_rect.position - foot, old_rect.size)
		ci.draw_set_transform(base_offset + foot, 0.0, Vector2(old_sc, old_sc))
		_draw_figure_sprite_local(
			ci, old_m["entry"], old_local, persp, prev_star, anim_t, phase_off,
			accent_col, false, 0.0, 0.35 + old_u * 0.60, 1.0, 1.0 - old_u * 0.85
		)
		ci.draw_set_transform(base_offset, 0.0, Vector2.ONE)

	# === 3 & 4 & 5. 守卫主体立绘（锚定于 foot 支点做呼吸、攻击前倾 7° 挤压与登台展开） ===
	var show_body := (not in_ceremony) or (at >= 0.40)
	if show_body:
		var reveal := 1.0
		var pop_sx := 1.0
		var pop_sy := 1.0
		var extra_flash := 0.0
		if in_ceremony:
			var rise_dur := 0.48 if fusion_ceremony else 0.45
			var u_rise := clampf((at - 0.40) / rise_dur, 0.0, 1.0)
			reveal = clampf(u_rise * 1.05, 0.02, 1.0)
			var back := _ease_out_back(u_rise)
			pop_sx = lerpf(0.88, 1.0, back)
			pop_sy = lerpf(0.84, 1.0, back)
			if at < 0.85:
				extra_flash = (1.0 - u_rise) * 0.55
			else:
				extra_flash = (1.0 - clampf((at - 0.85) / 0.15, 0.0, 1.0)) * 0.18

		# 待机呼吸（纵向 1.000..1.015，横向反向 ~0.5%）+ 攻击前倾约 7°(0.122 rad) 与轻微挤压拉伸
		var breathe_w := sin(anim_t * 2.8 + phase_off)
		var fig_sy := (1.0 + 0.0075 * (breathe_w + 1.0)) * pop_sy
		var fig_sx := (1.0 - 0.0025 * (breathe_w + 1.0)) * pop_sx
		var lean_rad := 0.0
		var k_val := clampf(kick, 0.0, 1.0)
		if not in_ceremony and (k_val > 0.001 or not windup.is_zero_approx()):
			var aim_x := recoil.x if absf(recoil.x) > 0.2 else windup.x
			var lean_sign := 1.0 if aim_x >= 0.0 else -1.0
			lean_rad = lean_sign * (k_val * 0.122 - windup.length() * 0.055)
			fig_sx *= (1.0 + k_val * 0.055)
			fig_sy *= (1.0 - k_val * 0.038)

		var local_rect := Rect2(body_rect.position - foot, body_rect.size)
		var total_flash := maxf(clampf(flash * 0.70, 0.0, 0.85), extra_flash)
		ci.draw_set_transform(base_offset + foot, lean_rad, Vector2(fig_sx, fig_sy))
		_draw_figure_sprite_local(
			ci, entry, local_rect, persp, star_level, anim_t, phase_off,
			accent_col, ready_ult, fuse_highlight, total_flash, reveal, 1.0
		)
		ci.draw_set_transform(base_offset, 0.0, Vector2.ONE)

	# === 出场碎光菱形粒子（0.30..0.72，8~12 颗向上飘散） ===
	if in_ceremony and at >= 0.30 and at <= 0.76:
		var su := clampf((at - 0.30) / 0.44, 0.0, 1.0)
		var shard_cnt := 12 if fusion_ceremony else 10
		for si in range(shard_cnt):
			var seed_a := phase_off * 1.7 + float(si) * (TAU / float(shard_cnt))
			var spread_x := cos(seed_a) * ped_rx * (0.45 + 0.75 * su)
			var rise_y := -su * (fig_h * (0.45 + 0.45 * fposmod(sin(seed_a * 3.1) * 43.0, 1.0))) - sin(su * PI) * 10.0 * persp
			var sp := foot + Vector2(spread_x, rise_y)
			var sr := (4.8 if fusion_ceremony else 4.0) * (1.0 - su * 0.72) * persp
			var scol := CardData.COL_GOLD_BRIGHT if (si % 2 == 0) else accent_col.lerp(Color.WHITE, 0.35)
			draw_diamond(ci, sp, sr, Color(scol.r, scol.g, scol.b, (1.0 - su) * 0.92))

	# 6. 透视椭圆前缘弧形奥义 MP 条（满格前 1 击转金色并带流光亮点）
	if ui_alpha > 0.02:
		var mp_rx := ped_rx + 2.8 * persp
		var mp_ry := ped_ry + 2.2 * persp
		var arc_start := PI * 0.18
		var arc_end := PI * 0.82
		var mp_ratio := clampf(float(mp_cur) / float(maxi(1, mp_max)), 0.0, 1.0)
		var bg_arc := PackedVector2Array()
		const MP_SEG := 12
		for k in range(MP_SEG + 1):
			var aa := lerpf(arc_start, arc_end, float(k) / float(MP_SEG))
			bg_arc.append(Vector2(foot.x + cos(aa) * mp_rx, foot.y + ped_thick * 0.65 + sin(aa) * mp_ry))
		ci.draw_polyline(bg_arc, Color(0.04, 0.03, 0.025, 0.92 * ui_alpha), 4.2 * persp, true)
		if mp_ratio > 0.01:
			var fill_pts := PackedVector2Array()
			var fill_end := lerpf(arc_start, arc_end, mp_ratio)
			var f_segs := maxi(2, int(ceil(float(MP_SEG) * mp_ratio)))
			for k in range(f_segs + 1):
				var aa := lerpf(arc_start, fill_end, float(k) / float(f_segs))
				fill_pts.append(Vector2(foot.x + cos(aa) * mp_rx, foot.y + ped_thick * 0.65 + sin(aa) * mp_ry))
			var mp_col := CardData.COL_GOLD_BRIGHT if ready_ult else Color("4CD6FF")
			ci.draw_polyline(fill_pts, Color(mp_col.r, mp_col.g, mp_col.b, ui_alpha), 2.4 * persp, true)
			if ready_ult:
				var flow_u := fposmod(anim_t * 1.45 + phase_off * 0.2, 1.0)
				var flow_a := lerpf(arc_start, fill_end, flow_u)
				var flow_p := Vector2(foot.x + cos(flow_a) * mp_rx, foot.y + ped_thick * 0.65 + sin(flow_a) * mp_ry)
				ci.draw_circle(flow_p, 3.0 * persp, Color(1.0, 0.97, 0.82, 0.95 * ui_alpha))

		# 7. 星阶小星徽（2★ / 3★ 浮于站台前缘正中下方，+ 升级金星置于右侧）
		var star_y := foot.y + ped_ry + ped_thick + 5.2 * persp
		if star_level >= 2:
			var s_gap := 9.2 * persp
			var sx0 := foot.x - float(star_level - 1) * s_gap * 0.5
			for sk in range(star_level):
				var sp := Vector2(sx0 + float(sk) * s_gap, star_y + (1.2 if (star_level == 3 and sk == 1) else 0.0))
				ci.draw_circle(sp, 4.4 * persp, Color(0.06, 0.04, 0.02, 0.88 * ui_alpha))
				draw_icon_star(ci, sp, 3.8 * persp, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ui_alpha))
		if is_plus:
			var plus_p := Vector2(foot.x + ped_rx * 0.78, foot.y + ped_ry * 0.55)
			ci.draw_circle(plus_p, 4.2 * persp, Color(0.08, 0.05, 0.02, 0.90 * ui_alpha))
			draw_icon_star(ci, plus_p, 3.6 * persp, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ui_alpha))

		# 8. 圣器圆形徽章（最多 2 枚，左右贴靠站台前侧）
		var w_cnt := mini(2, weapons.size())
		for wi in range(w_cnt):
			var wid := CardData.base_card_id(str(weapons[wi]))
			var wd: Dictionary = CardData.CARDS.get(wid, {})
			var wcol: Color = wd.get("color", CardData.COL_GOLD_BRIGHT)
			var side_sign := -1.0 if wi == 0 else 1.0
			var wr := 8.0 * persp
			var wc := Vector2(foot.x + side_sign * (ped_rx + 5.0 * persp), foot.y + ped_ry * 0.35 + ped_thick * 0.4)
			ci.draw_circle(wc + Vector2(0.0, 1.5), wr + 1.0, Color(0.0, 0.0, 0.0, 0.55 * ui_alpha))
			ci.draw_circle(wc, wr, Color(0.12, 0.09, 0.06, 0.96 * ui_alpha))
			var wtex := get_tex("res://assets/cards/%s.png" % wid)
			if wtex != null:
				var w_pts := PackedVector2Array()
				var w_uvs := PackedVector2Array()
				var w_cols := PackedColorArray()
				for k in range(12):
					var a := float(k) * TAU / 12.0
					w_pts.append(wc + Vector2(cos(a), sin(a)) * (wr - 1.2))
					w_uvs.append(Vector2(0.5 + cos(a) * 0.28, 0.44 + sin(a) * 0.22))
					w_cols.append(Color(1.0, 1.0, 1.0, ui_alpha))
				ci.draw_polygon(w_pts, w_cols, w_uvs, wtex)
			else:
				draw_weapon_emblem(ci, wc, wid, wr * 0.78, ui_alpha)
			ci.draw_arc(wc, wr, 0.0, TAU, 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ui_alpha), 1.4)
			ci.draw_arc(wc, wr - 1.4, 0.0, TAU, 14, Color(wcol.r, wcol.g, wcol.b, 0.85 * ui_alpha), 0.9)

	# 9. 铭牌默认隐藏：仅在悬停/选中、刚落位 1.6 秒内渐隐、或拖拽融合高亮时显示
	var eff_name_a := clampf(name_alpha, 0.0, 1.0) * ui_alpha
	if font != null and short_name != "" and eff_name_a > 0.02:
		var pill_w := clampf(float(short_name.length()) * 12.5 + 14.0, 44.0, 84.0) * persp
		var pill_h := 16.0
		var pill_y := minf(foot.y + ped_ry + ped_thick + (10.5 if star_level >= 2 else 3.5) * persp, row_top + row_h - pill_h - 1.0)
		var pill_r := Rect2(foot.x - pill_w * 0.5, pill_y, pill_w, pill_h)
		draw_sleek_pill(ci, pill_r, Color(0.07, 0.052, 0.038, 0.88 * eff_name_a), Color(rim_col.r, rim_col.g, rim_col.b, 0.92 * eff_name_a), eff_name_a)
		var txt_col := CardData.COL_GOLD_BRIGHT if (star_level >= 2 or is_plus) else CardData.COL_IVORY_LIGHT
		draw_text_fit(ci, font, pill_r.get_center(), short_name, pill_w - 8.0, 13, Color(txt_col.r, txt_col.g, txt_col.b, eff_name_a), 9, 0.6)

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
		var foil_col := Color(1.0, 0.92, 0.68, (0.10 if is_upgraded else 0.07) * alpha)
		ci.draw_colored_polygon(poly, foil_col)
	if is_upgraded:
		# 升级卡克制鎏金内辉框与 2 颗微光星点（去赌场闪光感）
		ci.draw_rect(rect.grow(-2.0), Color(1.0, 0.88, 0.48, (0.34 + 0.12 * sin(anim_t * 2.0)) * alpha), false, 1.5)
		for si in range(2):
			var ph := anim_t * 1.6 + float(si) * 2.4
			var tw := pow(0.5 + 0.5 * sin(ph), 4.0)
			if tw > 0.22:
				var sx := rect.position.x + rect.size.x * (0.22 if si == 0 else 0.78)
				var sy := rect.position.y + rect.size.y * (0.22 if si == 0 else 0.68)
				draw_icon_star(ci, Vector2(sx, sy), 2.8 * tw + 1.0, Color(1.0, 0.95, 0.76, 0.52 * tw * alpha))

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

static func unit_texture(unit_id: String, star: int = 1) -> Texture2D:
	# Race mounts carry the original _t3 art key. Combat uses the fusion's
	# star level, independent of the base card tier or its + upgrade.
	var art_id := CardData.base_card_id(unit_id)
	var uid := art_id.trim_suffix("_t3")
	if star >= 3 or art_id != uid:
		var crown := get_tex("res://assets/units/crown/%s_t3.webp" % uid)
		if crown == null:
			crown = get_tex("res://assets/units/%s_t3.png" % uid)
		if crown != null:
			return crown
	return get_tex("res://assets/units/%s.png" % uid)

static func get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_tex_cache[path] = tex
	return tex

# 将 report_card_frame.png 中央不透明深蓝拱门内腔抠透为 Alpha=0，保留金框与底部三圆章底座
static func get_report_card_frame_cutout() -> Texture2D:
	if _report_frame_cutout_cache != null:
		return _report_frame_cutout_cache
	var tex := get_tex("res://assets/ui/report_card_frame.png")
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	if w < 520 or h < 820:
		return tex
	var min_x := 96
	var max_x := mini(w - 1, 504)
	var min_y := 132
	var max_y := mini(h - 1, 814)
	var visited := PackedByteArray()
	visited.resize(w * h)
	visited.fill(0)
	var queue := PackedInt32Array()
	var start_x := clampi(300, min_x, max_x)
	var start_y := clampi(450, min_y, max_y)
	var start_idx := start_y * w + start_x
	visited[start_idx] = 1
	queue.append(start_idx)
	var head := 0
	var dx_arr := [1, -1, 0, 0]
	var dy_arr := [0, 0, 1, -1]
	while head < queue.size():
		var idx := queue[head]
		head += 1
		var cx := idx % w
		var cy := idx / w
		var c := img.get_pixel(cx, cy)
		img.set_pixel(cx, cy, Color(c.r, c.g, c.b, 0.0))
		for d in range(4):
			var nx: int = cx + dx_arr[d]
			var ny: int = cy + dy_arr[d]
			if nx < min_x or nx > max_x or ny < min_y or ny > max_y:
				continue
			var nidx := ny * w + nx
			if visited[nidx] != 0:
				continue
			var nc := img.get_pixel(nx, ny)
			if nc.r < 0.19 and nc.g < 0.175 and nc.b < 0.35 and (nc.b - nc.r) >= 0.015 and (nc.r + nc.g + nc.b) < 0.65:
				visited[nidx] = 1
				queue.append(nidx)
	# 紧邻被抠透像素的外缘 1px 深蓝过渡边柔化半透明，避免硬蓝边
	for cy in range(min_y, max_y + 1):
		for cx in range(min_x, max_x + 1):
			var idx := cy * w + cx
			if visited[idx] != 0:
				continue
			var touch := false
			for d in range(4):
				var nx: int = cx + dx_arr[d]
				var ny: int = cy + dy_arr[d]
				if nx >= min_x and nx <= max_x and ny >= min_y and ny <= max_y:
					if visited[ny * w + nx] != 0:
						touch = true
						break
			if touch:
				var c := img.get_pixel(cx, cy)
				if c.b > c.r and (c.r + c.g + c.b) < 0.90:
					img.set_pixel(cx, cy, Color(c.r, c.g, c.b, 0.35))
	_report_frame_cutout_cache = ImageTexture.create_from_image(img)
	return _report_frame_cutout_cache

# 通用羽化覆盖贴片：用干净纹理块无痕覆盖源图局部修补瑕疵
static func _blend_clean_patch(img: Image, src_pos: Vector2i, dst_rect: Rect2i, feather: int = 12) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for dy in range(dst_rect.size.y):
		var ty := dst_rect.position.y + dy
		var sy := clampi(src_pos.y + dy, 0, h - 1)
		if ty < 0 or ty >= h:
			continue
		var ay := minf(1.0, minf(float(dy + 1), float(dst_rect.size.y - dy)) / maxf(1.0, float(feather)))
		for dx in range(dst_rect.size.x):
			var tx := dst_rect.position.x + dx
			var sx := clampi(src_pos.x + dx, 0, w - 1)
			if tx < 0 or tx >= w:
				continue
			var ax := minf(1.0, minf(float(dx + 1), float(dst_rect.size.x - dx)) / maxf(1.0, float(feather)))
			var alpha := smoothstep(0.0, 1.0, minf(ax, ay))
			var dst_c := img.get_pixel(tx, ty)
			var src_c := img.get_pixel(sx, sy)
			img.set_pixel(tx, ty, dst_c.lerp(src_c, alpha))

# 无痕修复 workshop_forge_bg.png 右下角重复烛台残块，保留右侧原金框线
static func get_workshop_bg_clean() -> Texture2D:
	if _workshop_bg_clean_cache != null:
		return _workshop_bg_clean_cache
	var tex := get_tex("res://assets/ui/workshop_forge_bg.png")
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if img.get_width() >= 700 and img.get_height() >= 1200:
		_blend_clean_patch(img, Vector2i(440, 1072), Rect2i(564, 1072, 130, 126), 18)
	_workshop_bg_clean_cache = ImageTexture.create_from_image(img)
	return _workshop_bg_clean_cache

# 无痕修复 event_peddler_art.png 右下角石台修补块
static func get_event_peddler_clean() -> Texture2D:
	if _event_peddler_clean_cache != null:
		return _event_peddler_clean_cache
	var tex := get_tex("res://assets/ui/event_peddler_art.png")
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if img.get_width() >= 470 and img.get_height() >= 630:
		# 采样左侧邻近石台渐变与底部暗阴影无痕过渡
		_blend_clean_patch(img, Vector2i(250, 535), Rect2i(372, 532, 92, 92), 16)
	_event_peddler_clean_cache = ImageTexture.create_from_image(img)
	return _event_peddler_clean_cache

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
		content = content.trim_suffix("…").left(-1).strip_edges() + "…"
	draw_text_outlined(ci, font, center, content, size, col, Color(0.03, 0.025, 0.02, 0.72 * col.a), outline_px)
	return size

# 顶点色插值保留连续明暗，不叠画半透明矩形色带。
static func _bevel_fill(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color, bevel: float) -> void:
	if rect.size.x < 1.0 or rect.size.y < 1.0:
		return
	var cut := minf(bevel, minf(rect.size.x, rect.size.y) * 0.42)
	var x := Vector2.RIGHT * cut
	var y := Vector2.DOWN * cut
	var tr := Vector2(rect.end.x, rect.position.y)
	var bl := Vector2(rect.position.x, rect.end.y)
	var pts := PackedVector2Array([rect.position + x, tr - x, tr + y, rect.end - y, rect.end - x, bl + x, bl - y, rect.position + y])
	var t := cut / rect.size.y
	var hi := top.lerp(bottom, t)
	var lo := bottom.lerp(top, t)
	ci.draw_polygon(pts, PackedColorArray([top, top, hi, lo, bottom, bottom, lo, hi]))

static func _fade_band(ci: CanvasItem, center: Vector2, width: float, height: float, col: Color) -> void:
	if col.a <= 0.001 or width < 1.0 or height < 1.0:
		return
	var clear := Color(col, 0.0)
	var half := Vector2.DOWN * (height * 0.5)
	for side: float in [-1.0, 1.0]:
		var end := center + Vector2(side * width * 0.5, 0.0)
		ci.draw_polygon(PackedVector2Array([center - half, center + half, end + half, end - half]), PackedColorArray([col, col, clear, clear]))

static func draw_fade_rule(ci: CanvasItem, center: Vector2, width: float, col: Color) -> void:
	_fade_band(ci, center, width, 1.5, col)

static func _oct_bevel_poly(rect: Rect2, cut: float) -> PackedVector2Array:
	var c := minf(cut, minf(rect.size.x, rect.size.y) * 0.28)
	return PackedVector2Array([
		Vector2(rect.position.x + c, rect.position.y),
		Vector2(rect.end.x - c, rect.position.y),
		Vector2(rect.end.x, rect.position.y + c),
		Vector2(rect.end.x, rect.end.y - c),
		Vector2(rect.end.x - c, rect.end.y),
		Vector2(rect.position.x + c, rect.end.y),
		Vector2(rect.position.x, rect.end.y - c),
		Vector2(rect.position.x, rect.position.y + c),
		Vector2(rect.position.x + c, rect.position.y),
	])

static func draw_ui_panel(ci: CanvasItem, rect: Rect2, fill: Color, rim: Color, alpha: float = 1.0, elevated: bool = true) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.001:
		return
	var cut := minf(16.0, minf(rect.size.x, rect.size.y) * 0.14)
	if elevated:
		var shade := Rect2(rect.position + Vector2.DOWN * 6.0, rect.size)
		_bevel_fill(ci, shade.grow(3.5), Color(CardData.COL_INK, 0.14 * a), Color(CardData.COL_INK, 0.58 * a), cut + 1.0)
	var light := fill.lerp(CardData.COL_BRASS_DARK, 0.24 if elevated else 0.14)
	var dark := fill.lerp(CardData.COL_INK, 0.32)
	_bevel_fill(ci, rect, Color(light, fill.a * a), Color(dark, fill.a * a), cut)
	# 八角切角双线哥特黄铜浮雕外框 + 内缩细金框（彻底告别光板素盒！）
	var outer_pts := _oct_bevel_poly(rect, cut)
	ci.draw_polyline(outer_pts, Color(rim.r, rim.g, rim.b, rim.a * a * (0.82 if elevated else 0.56)), 1.6 if elevated else 1.2, true)
	if rect.size.x >= 96.0 and rect.size.y >= 64.0:
		var inner_pts := _oct_bevel_poly(rect.grow(-4.5), maxf(4.0, cut - 3.0))
		ci.draw_polyline(inner_pts, Color(rim.r, rim.g, rim.b, rim.a * a * (0.30 if elevated else 0.20)), 1.0, true)
	var top := Vector2(rect.get_center().x, rect.position.y + 1.0)
	draw_fade_rule(ci, top, rect.size.x * 0.78, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * (0.58 if elevated else 0.34)))
	if elevated:
		draw_fade_rule(ci, Vector2(top.x, rect.end.y - 1.0), rect.size.x * 0.68, Color(rim.r, rim.g, rim.b, rim.a * a * 0.42))
		# 顶部中轴精致微星钻 + 四角斜切星钉
		draw_diamond(ci, Vector2(top.x, rect.position.y), 3.6, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * 0.85))
		for cp: Vector2 in [
			Vector2(rect.position.x + cut * 0.5, rect.position.y + cut * 0.5),
			Vector2(rect.end.x - cut * 0.5, rect.position.y + cut * 0.5),
			Vector2(rect.position.x + cut * 0.5, rect.end.y - cut * 0.5),
			Vector2(rect.end.x - cut * 0.5, rect.end.y - cut * 0.5),
		]:
			draw_diamond(ci, cp, 2.2, Color(rim.r, rim.g, rim.b, a * 0.72))

static func draw_ui_section_label(ci: CanvasItem, font: Font, rect: Rect2, title: String, kicker: String = "") -> void:
	var label_rect := Rect2(rect.position.x, rect.position.y, rect.size.x, 28.0)
	ci.draw_line(Vector2(label_rect.position.x, label_rect.end.y), Vector2(label_rect.end.x, label_rect.end.y), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.32), 1.0)
	var title_w := label_rect.size.x * 0.62
	draw_text_fit(ci, font, Vector2(label_rect.position.x + title_w * 0.5, label_rect.get_center().y), title, title_w - 12.0, 16, CardData.COL_UI_PRIMARY, 13, 0.8)
	if kicker != "":
		var kicker_w := label_rect.size.x * 0.34
		draw_text_fit(ci, font, Vector2(label_rect.end.x - kicker_w * 0.5, label_rect.get_center().y), kicker, kicker_w - 8.0, 12, CardData.COL_UI_MUTED, 10, 0.4)

static func draw_brass_frame(ci: CanvasItem, rect: Rect2, thickness: float = 3.0, col: Color = CardData.COL_BRASS, show_diamonds: bool = true) -> void:
	var cut := minf(12.0, minf(rect.size.x, rect.size.y) * 0.10)
	var outer := _oct_bevel_poly(rect, cut)
	var inner := _oct_bevel_poly(rect.grow(-4.5), maxf(4.0, cut - 3.0))
	ci.draw_polyline(outer, col, thickness, true)
	ci.draw_polyline(inner, Color(col.r, col.g, col.b, 0.48), 1.2, true)
	if not show_diamonds:
		return
	var corners := [
		Vector2(rect.position.x + cut * 0.45, rect.position.y + cut * 0.45),
		Vector2(rect.end.x - cut * 0.45, rect.position.y + cut * 0.45),
		Vector2(rect.position.x + cut * 0.45, rect.end.y - cut * 0.45),
		Vector2(rect.end.x - cut * 0.45, rect.end.y - cut * 0.45),
	]
	for p: Vector2 in corners:
		draw_diamond(ci, p, 5.2, col)
		draw_diamond(ci, p, 2.4, CardData.COL_GOLD_BRIGHT)
	# 顶底中点精巧菱星冠饰
	var cx := rect.get_center().x
	draw_diamond(ci, Vector2(cx, rect.position.y), 4.6, col)
	draw_diamond(ci, Vector2(cx, rect.position.y), 2.2, CardData.COL_GOLD_BRIGHT)
	draw_diamond(ci, Vector2(cx, rect.end.y), 4.2, col)
	draw_diamond(ci, Vector2(cx, rect.end.y), 2.0, CardData.COL_GOLD_BRIGHT)

static func draw_diamond(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -r),
		center + Vector2(r, 0),
		center + Vector2(0, r),
		center + Vector2(-r, 0),
	])
	ci.draw_colored_polygon(pts, col)

static func draw_gradient_ribbon(ci: CanvasItem, rect: Rect2, base_col: Color, rim_col: Color, alpha: float = 1.0) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.01 or rect.size.x <= 4.0:
		return
	var top := base_col.lerp(CardData.COL_BRASS_DARK, 0.18)
	_bevel_fill(ci, rect, Color(top, base_col.a * a), Color(base_col, base_col.a * a), 6.0)
	draw_fade_rule(ci, Vector2(rect.get_center().x, rect.position.y), rect.size.x, Color(rim_col, rim_col.a * 0.72 * a))

# 一次填充完整胶囊，避免半透明圆端与中心在接缝处重复着色。
static func draw_sleek_pill(ci: CanvasItem, rect: Rect2, bg_col: Color, rim_col: Color, alpha: float = 1.0) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.01 or minf(rect.size.x, rect.size.y) <= 1.0:
		return
	if rect.size.x <= rect.size.y + 0.01:
		ci.draw_circle(rect.get_center(), rect.size.x * 0.5, Color(bg_col, bg_col.a * a), true, -1.0, true)
		return
	var r := rect.size.y * 0.5
	var points := PackedVector2Array()
	for side: float in [-1.0, 1.0]:
		var c := rect.get_center() + Vector2(side * (rect.size.x * 0.5 - r), 0.0)
		for k in range(11):
			var ang := (float(k) * 0.1 - 0.5) * PI
			points.append(c + Vector2.from_angle(ang) * (r * side))
	ci.draw_colored_polygon(points, Color(bg_col, bg_col.a * a))
	draw_fade_rule(ci, Vector2(rect.get_center().x, rect.position.y + 0.6), rect.size.x * 0.88, Color(rim_col, 0.5 * rim_col.a * a))

# 暗红封蜡章
static func draw_wax_seal(ci: CanvasItem, center: Vector2, radius: float) -> void:
	var seal_tex := get_tex("res://assets/ui/ui_wax_seal_crimson.png")
	if seal_tex != null:
		var s := radius * 2.45
		var dst := Rect2(center.x - s * 0.5, center.y - s * 0.46, s, s)
		ci.draw_circle(center + Vector2(2.0, 4.0), radius * 0.96, Color(0, 0, 0, 0.42))
		ci.draw_texture_rect(seal_tex, dst, false, Color.WHITE)
		return
	ci.draw_circle(center + Vector2(1, 2), radius, Color(0, 0, 0, 0.45))
	ci.draw_circle(center, radius, CardData.COL_WAX)
	ci.draw_circle(center, radius * 0.72, CardData.COL_WAX_LIGHT)
	ci.draw_arc(center, radius * 0.62, 0.0, TAU, 16, Color(0.28, 0.05, 0.05, 0.8), 1.6)
	ci.draw_circle(center - Vector2(radius * 0.22, radius * 0.22), radius * 0.16, Color(1, 0.78, 0.72, 0.25))

# 暗纹盖卡卡背（优先使用正式 PNG 贴图）
static func draw_card_back(ci: CanvasItem, rect: Rect2, glow: float = 0.0, alpha: float = 1.0) -> void:
	var narrow := rect.size.x < 14.0
	var shadow_r := rect if narrow else rect.grow(2.0)
	shadow_r.position += Vector2(0, 3)
	ci.draw_rect(shadow_r, Color(0, 0, 0, 0.48 * alpha), true)
	var tex := get_tex("res://assets/ui/card_back.png")
	if tex != null:
		var tint := Color.WHITE.lerp(Color(1.16, 1.08, 0.92, 1.0), clampf(glow, 0.0, 1.0))
		tint.a = alpha
		ci.draw_texture_rect(tex, rect, false, tint)
		if glow > 0.05 and rect.size.x > 6.0:
			var bc := CardData.COL_BRASS.lerp(CardData.COL_GOLD_FX, clampf(glow, 0.0, 1.0))
			ci.draw_rect(rect, Color(bc.r, bc.g, bc.b, (0.50 + glow * 0.35) * alpha), false, 1.6)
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

# 战中翻牌尽量保留原画面积，效果详情由鉴赏页承接。
static func draw_trap_card_face(ci: CanvasItem, rect: Rect2, trap_id: String, roman: String, title: String, font: Font, alpha: float, chain_level: int) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if rect.size.x <= 1.0 or a <= 0.01:
		return
	var shadow_r := rect
	shadow_r.position += Vector2(0, 5)
	ci.draw_rect(shadow_r, Color(0, 0, 0, 0.56 * a), true)
	var rim := CardData.COL_GOLD_BRIGHT if chain_level >= 2 else CardData.COL_GOLD_FX
	var rim_c := Color(rim.r, rim.g, rim.b, a)
	var tex: Texture2D = get_tex("res://assets/cards/%s.png" % trap_id) if trap_id != "" else null
	if tex != null:
		ci.draw_texture_rect(tex, rect, false, Color(1.08, 1.04, 0.98, a))
		if font != null and rect.size.x > 64.0:
			var bar := Rect2(rect.position.x + 3.0, rect.end.y - 28.0, rect.size.x - 6.0, 24.0)
			draw_gradient_ribbon(ci, bar, Color(CardData.COL_UI_SURFACE, 0.94), rim, a)
			draw_text_fit(ci, font, bar.get_center(), title, bar.size.x - 6.0, 17, Color(CardData.COL_UI_TEXT, a), 12, 0.9)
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

# 法器徽章。战斗中只画已持有的法器，embedded 时不画空位。
static func draw_relic_icon(ci: CanvasItem, center: Vector2, r: float, symbol: String, active: bool, embedded: bool = false, alpha: float = 1.0) -> void:
	if embedded and not active:
		return
	if active and symbol != "":
		var tex := get_tex("res://assets/relics/%s.png" % symbol)
		if tex != null:
			var sz := r * 2.15
			ci.draw_circle(center + Vector2(0, 2.5), r * 0.96, Color(CardData.COL_INK, 0.45 * alpha))
			ci.draw_texture_rect(tex, Rect2(center.x - sz * 0.5, center.y - sz * 0.5, sz, sz), false, Color(Color.WHITE, alpha))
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
	var tex := unit_texture(unit_id, star_level)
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
static func enemy_scale(e: Dictionary) -> float:
	var depth := clampf((float(e.pos.y) - VfxEngine.BOARD_TOP) / (VfxEngine.BOARD_BOTTOM - VfxEngine.BOARD_TOP), 0.0, 1.0)
	return lerpf(0.90, 1.15, depth) * float(e.get("scale_extra", 1.0))

static func enemy_size(kind: String) -> float:
	match kind:
		"boss_final": return 184.0
		"boss": return 164.0
		"golem": return 122.0
		"acolyte": return 110.0
		"wraith": return 104.0
	return 108.0

static func enemy_bob(kind: String, wobble: float) -> Vector2:
	var sway_x := sin(wobble) * (5.5 if (kind == "raven" or kind == "wraith") else (1.8 if kind == "golem" else 3.2))
	var hop_y := sin(wobble * 1.1) * -6.0 if kind == "wraith" else absf(cos(wobble * 1.4)) * (-7.0 if kind == "hound" else (-2.5 if kind == "golem" else -4.5))
	return Vector2(sway_x, hop_y)

static func draw_enemy(ci: CanvasItem, center: Vector2, kind: String, hp_ratio: float, flash: float, wobble: float, frozen: bool, scale_mult: float = 1.0, rooted: bool = false, vuln: bool = false, poisoned: bool = false, draw_health: bool = true, pose := Vector4.ZERO) -> void:
	var is_boss := kind in ["boss", "boss_final"]
	var p := center + enemy_bob(kind, wobble)
	var tex := get_tex("res://assets/enemies/%s.png" % kind)
	if tex != null:
		var sz := enemy_size(kind) * scale_mult
		flash = maxf(flash * 0.42, pose.w)
		var hit_sc := 1.0 + flash * 0.016
		var shadow := Vector2(sz * 0.39, sz * 0.127)
		ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(center + Vector2.DOWN * sz * 0.31 - shadow, shadow * 2), false, Color(CardData.COL_INK, 0.90))
		if is_boss:
			var foot := center + Vector2.DOWN * sz * 0.26
			var spread := Vector2(sz * 0.60, sz * 0.24)
			ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(foot - spread, spread * 2), false, Color(CardData.COL_WAX_LIGHT, 0.49))
		elif kind == "acolyte" or kind == "golem":
			var aura := Vector2(sz * 0.38, sz * 0.16)
			var tone := CardData.COL_AMBER if kind == "golem" else CardData.COL_WAX_LIGHT
			ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(center + Vector2.DOWN * sz * 0.25 - aura, aura * 2.0), false, Color(tone, 0.32))
		# Status badges carry the text. Keep the corresponding marks on the ground.
		if frozen or poisoned or rooted:
			var foot := center + Vector2.DOWN * sz * 0.21
			if frozen:
				for side: float in [-1.0, 1.0]:
					var at := foot + Vector2.RIGHT * sz * side * 0.18
					var tip := at + Vector2(side * 0.085, -0.15) * sz
					ci.draw_polygon(PackedVector2Array([at - Vector2(6, 0), tip, at + Vector2(6, 0)]),
						PackedColorArray([Color(CardData.COL_ICE, 0.10), Color.WHITE, Color(CardData.COL_ICE, 0.68)]))
					ci.draw_line(at, tip, Color(CardData.COL_ICE, 0.93), 1.3, true)
			if poisoned:
				for pb in range(3):
					var bt := fposmod(wobble * 0.35 + float(pb) / 3.0, 1.0)
					var bx := p.x + sin(wobble * 1.3 + float(pb) * 2.1) * (sz * 0.24)
					var by := p.y + sz * 0.16 - bt * (sz * 0.56)
					ci.draw_circle(Vector2(bx, by), (3.4 - bt * 1.6) * scale_mult, Color(CardData.COL_POISON.lightened(0.35), sin(bt * PI) * 0.82), true, -1, true)
			if rooted:
				for side: float in [-1.0, 1.0]:
					var thorn := foot + Vector2(side * sz * 0.26, -4)
					ci.draw_polyline(PackedVector2Array([foot, thorn, thorn + Vector2(-side * 7, -13)]), CardData.COL_WAX_LIGHT, 2.4, true)
		if vuln and draw_health:
			draw_diamond(ci, p + Vector2(0, -sz * 0.46), 7.5, CardData.COL_GOLD_BRIGHT)
		var draw_sz := sz * hit_sc
		var rect := Rect2(p.x - draw_sz * 0.5, p.y - draw_sz * 0.52, draw_sz, draw_sz)
		var tint := Color(1.0, 1.0, 1.0, 0.90 if kind == "wraith" else 1.0)
		if frozen:
			tint = Color(0.68, 0.88, 1.12, tint.a)
		if poisoned:
			tint = tint.lerp(Color(0.70, 1.06, 0.72, tint.a), 0.30)
		if flash > 0.02:
			tint = tint.lerp(Color(1.45, 1.29, 1.15, tint.a), clampf(flash, 0.0, 1.0))
		if pose == Vector4.ZERO:
			ci.draw_texture_rect(tex, rect, false, tint)
		else:
			var pivot := p + Vector2.DOWN * sz * 0.27
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
			for uv: Vector2 in uvs:
				var point := rect.position + uv * draw_sz
				pts.append(pivot + (point - pivot).rotated(pose.z) + Vector2(pose.x, pose.y))
			ci.draw_polygon(pts, PackedColorArray([tint]), uvs, tex)
		if not draw_health:
			return
		var bw_tex := (92.0 if is_boss else (64.0 if kind == "golem" else 56.0)) * scale_mult
		var bh_tex := 10.0 if is_boss else (9.0 if kind == "golem" else 8.0)
		var by_tex := p.y + (68.0 if kind == "boss_final" else (60.0 if kind == "boss" else (46.0 if kind == "golem" else 41.0))) * scale_mult
		var tier_tex := 2 if is_boss else (1 if kind == "golem" else 0)
		draw_enemy_hp_bar(ci, Rect2(p.x - bw_tex * 0.5, by_tex, bw_tex, bh_tex), hp_ratio, -1.0, tier_tex, flash)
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

	if not draw_health:
		return
	var bw := 66.0 if kind == "boss" else 48.0
	var by := p.y + (34.0 if kind == "boss" else 23.0)
	draw_enemy_hp_bar(ci, Rect2(p.x - bw * 0.5, by, bw, 9.0 if kind == "boss" else 7.5), hp_ratio, -1.0, 2 if kind == "boss" else 0, flash)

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
			pt += perp * rng.randf_range(-1.0, 1.0) * clampf(a.distance_to(b) * 0.055, 1.0, 10.0)
		ci.draw_line(prev, pt, Color(col, col.a * 0.24), width * 2.2)
		ci.draw_line(prev, pt, col, width)
		prev = pt

static func draw_ornate_panel(ci: CanvasItem, rect: Rect2, top_col: Color, bot_col: Color, rim_col: Color = CardData.COL_BRASS, corner_gems: bool = true) -> void:
	var cut := minf(18.0, rect.size.y * 0.16)
	var shade := Rect2(rect.position + Vector2.DOWN * 4.0, rect.size)
	_bevel_fill(ci, shade, Color(CardData.COL_INK, 0.15), Color(CardData.COL_INK, 0.62), cut)
	_bevel_fill(ci, rect, top_col, bot_col, cut)
	draw_fade_rule(ci, Vector2(rect.get_center().x, rect.position.y + 1.0), rect.size.x, Color(rim_col, rim_col.a * 0.8))
	draw_fade_rule(ci, Vector2(rect.get_center().x, rect.end.y - 1.0), rect.size.x, Color(rim_col, rim_col.a * 0.4))
	if corner_gems:
		for side: float in [-1.0, 1.0]:
			var x := rect.get_center().x + side * (rect.size.x * 0.5 - cut)
			draw_diamond(ci, Vector2(x, rect.position.y + cut), 3.0, Color(rim_col, rim_col.a * 0.62))

static func draw_choice_card(ci: CanvasItem, font: Font, rect: Rect2, badge_txt: String, title: String, subtitle: String, hovered: bool = false, accent: Color = CardData.COL_GOLD_FX, sealed: bool = false) -> void:
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.end.x
	var y1 := rect.end.y
	var rim := CardData.COL_UI_PRIMARY if hovered else (CardData.COL_BRASS_DARK if sealed else accent)
	var surface := CardData.COL_UI_SURFACE if sealed else CardData.COL_UI_SURFACE_ALT
	draw_ui_panel(ci, rect, surface.lerp(CardData.COL_BRASS_DARK, 0.24 if hovered else 0.0), rim, 1.0, hovered)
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
		var lines := wrap_cn_text(font, subtitle, 15, text_max_w)
		var sub_y0 := y0 + rect.size.y * 0.64 - float(maxi(0, lines.size() - 1)) * 9.0
		for li in range(mini(2, lines.size())):
			draw_text_outlined(ci, font, Vector2(text_cx, sub_y0 + float(li) * 21.0), lines[li], 15, CardData.COL_IVORY_LIGHT if not sealed else Color(0.68, 0.62, 0.52, 0.85), Color(0.03, 0.02, 0.015, 0.94), 1.2)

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
	draw_fade_rule(ci, Vector2(ped_r.get_center().x, ped_r.end.y), ped_r.size.x, Color(rim, 0.58))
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

static func _button_hover(ci: CanvasItem, rect: Rect2) -> bool:
	if ci.get("_pointer_is_touch") == true or DisplayServer.is_touchscreen_available():
		var touch: Variant = ci.get("ui_touch_pos")
		return touch is Vector2 and rect.has_point(touch)
	var pointer: Variant = ci.get("hover_pos")
	return rect.has_point(pointer if pointer is Vector2 else ci.get_local_mouse_position())

# 图标以 28px 的字面落在完整热区内。阴影与笔画使用同一路径。
static func draw_tool_icon(ci: CanvasItem, rect: Rect2, kind: String, active: bool = false, alpha: float = 1.0) -> void:
	if alpha <= 0.001:
		return
	var hot := active or _button_hover(ci, rect)
	var center := rect.get_center()
	var tint := CardData.COL_GOLD_BRIGHT if hot else CardData.COL_UI_PRIMARY
	if hot:
		ci.draw_circle(center, 21.0, Color(CardData.COL_UI_PRIMARY, 0.10 * alpha), true, -1.0, true)
	for shade: bool in [true, false]:
		var c := center + Vector2.DOWN * (1.5 if shade else 0.0)
		var w := 3.8 if shade else 2.1
		var col := Color(CardData.COL_INK, 0.72 * alpha) if shade else Color(tint, alpha)
		match kind:
			"sound", "muted":
				ci.draw_polyline(PackedVector2Array([
					c + Vector2(-13,-5), c + Vector2(-8,-5), c + Vector2(0,-11),
					c + Vector2(0,11), c + Vector2(-8,5), c + Vector2(-13,5), c + Vector2(-13,-5)
				]), col, w, true)
				if kind == "sound":
					for r: float in [7.0, 12.5]:
						ci.draw_arc(c, r, -0.82, 0.82, 12, col, w, true)
				else:
					ci.draw_line(c + Vector2(5,-4), c + Vector2(13,4), col, w, true)
					ci.draw_line(c + Vector2(5,4), c + Vector2(13,-4), col, w, true)
			"book":
				for side: float in [-1.0, 1.0]:
					ci.draw_polyline(PackedVector2Array([
						c + Vector2(0,-8), c + Vector2(side * 6,-11), c + Vector2(side * 13,-11),
						c + Vector2(side * 13,8), c + Vector2(side * 6,8), c + Vector2(0,11)
					]), col, w, true)
				ci.draw_line(c + Vector2(0,-8), c + Vector2(0,11), col, w, true)
				ci.draw_line(c + Vector2(8,-10), c + Vector2(8,-3), col, w, true)
			"gear":
				var pts := PackedVector2Array()
				for k in range(8):
					for j in range(4):
						var angle := float(k) * PI * 0.25 + (float(j) - 1.5) * 0.155
						pts.append(c + Vector2.from_angle(angle) * (13.0 if j == 1 or j == 2 else 10.0))
				pts.append(pts[0])
				ci.draw_polyline(pts, col, w, true)
				ci.draw_arc(c, 4.0, 0.0, TAU, 20, col, w, true)
			"back", "prev", "next":
				var dir := 1.0 if kind == "next" else -1.0
				var tip := c + Vector2(dir * (12.0 if kind == "back" else 5.0), 0.0)
				ci.draw_polyline(PackedVector2Array([tip + Vector2(-dir * 10,-10), tip, tip + Vector2(-dir * 10,10)]), col, w, true)
				if kind == "back":
					ci.draw_line(tip, c + Vector2(13.0,0.0), col, w, true)

static func draw_ornate_button(ci: CanvasItem, rect: Rect2, font: Font, label: String, font_size: int, style: String, enabled: bool, glow: float = 0.0, icon: String = "", alpha: float = 1.0) -> void:
	if alpha <= 0.001 or font == null:
		return
	if label == "返回":
		draw_tool_icon(ci, rect, "back", false, alpha if enabled else 0.42 * alpha)
		return
	var hover := enabled and _button_hover(ci, rect)
	var down: bool = hover and (ci.get("_pointer_is_touch") == true or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	var a := clampf(alpha, 0.0, 1.0)
	var lit := clampf(glow + (0.52 if hover else 0.0), 0.0, 1.0) if enabled else 0.0
	var c := rect.get_center() + Vector2.DOWN * (1.5 if down else 0.0)
	var primary := style == "crimson" or style == "bronze"
	var text_color := CardData.COL_UI_PRIMARY if style == "gold" else CardData.COL_IVORY
	var available := rect.size.x - 14.0
	if primary:
		# 保留原画两端雕花与内嵌金线，光照只落在绒面中央。
		var wax := style == "crimson"
		var plate := get_tex("res://assets/ui/ui_btn_crimson.png" if wax else "res://assets/ui/ui_btn_brass.png")
		var surface := CardData.COL_WAX if wax else CardData.COL_BRASS_DARK
		var face := Rect2(c - rect.size * 0.5, rect.size)
		if plate != null:
			var shade := Rect2(face.position + Vector2.DOWN * (2.0 if down else 5.0), face.size)
			ci.draw_texture_rect(plate, shade, false, Color(CardData.COL_INK, a * 0.8))
			var tint := 1.02 + lit * 0.17 if enabled else 0.60
			ci.draw_texture_rect(plate, face, false, Color(tint, tint, tint, a))
		else:
			_bevel_fill(ci, face, Color(surface, a), Color(CardData.COL_UI_SURFACE, a), 12.0)
		var body := Rect2(c - rect.size * Vector2(0.31, 0.28), rect.size * Vector2(0.62, 0.56))
		_bevel_fill(ci, body, Color(surface, (0.25 + 0.24 * lit) * a), Color(CardData.COL_INK, 0.18 * a), 9.0)
		draw_fade_rule(ci, Vector2(c.x, body.position.y), body.size.x, Color(CardData.COL_UI_PRIMARY, 0.35 * a))
		for dir: float in [-1.0, 1.0]:
			var rivet := c + Vector2(dir * rect.size.x * 0.403, 0.0)
			draw_diamond(ci, rivet, 3.6, Color(CardData.COL_BRASS_DARK, a))
			draw_diamond(ci, rivet - Vector2.DOWN * 0.8, 2.5, Color(CardData.COL_UI_PRIMARY, a))
		available = body.size.x
		text_color = CardData.COL_UI_TEXT
	else:
		var line_color := CardData.COL_BRASS_LIGHT if style == "slate" else CardData.COL_UI_PRIMARY
		var contrast := 0.30 + lit * 0.20
		_fade_band(ci, c, rect.size.x, rect.size.y * 0.85, Color(CardData.COL_INK, a * contrast))
		var edge := Vector2.DOWN * (rect.size.y * 0.425)
		draw_fade_rule(ci, c - edge, rect.size.x, Color(line_color, a * contrast))
		draw_fade_rule(ci, c + edge, rect.size.x, Color(line_color, a * contrast))
	if not enabled:
		text_color = CardData.COL_UI_MUTED
	elif hover:
		text_color = CardData.COL_GOLD_BRIGHT
	var ink := Color(text_color, a)
	var glyph_size := maxi(font_size, 16)
	if icon != "":
		available -= 26.0
		var tw := minf(available, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, glyph_size).x)
		var at := c - Vector2(tw * 0.5 + 4.0, 0.0)
		match icon:
			"swords": draw_icon_swords(ci, at, 9.0, ink)
			"cards": draw_icon_cards(ci, at, 9.0, ink)
			"bolt": draw_icon_bolt(ci, at, 9.0, ink)
		c.x += 13.0
	draw_text_fit(ci, font, c, label, available, glyph_size, ink, 13, 1.2)

# 哥特尖尾切角槽多边形工具（两端锋利矛尖收尾，彻底告别生硬直方块）
static func _spear_bar_poly(rect: Rect2, tip: float) -> PackedVector2Array:
	var cy := rect.get_center().y
	var t := minf(tip, rect.size.x * 0.35)
	return PackedVector2Array([
		Vector2(rect.position.x, cy),
		Vector2(rect.position.x + t, rect.position.y),
		Vector2(rect.end.x - t, rect.position.y),
		Vector2(rect.end.x, cy),
		Vector2(rect.end.x - t, rect.end.y),
		Vector2(rect.position.x + t, rect.end.y),
	])

static func _draw_bar_poly(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	var cols := PackedColorArray()
	cols.resize(pts.size())
	for i in range(pts.size()):
		cols[i] = col
	ci.draw_polygon(pts, cols)

# 场上敌怪三阶哥特雕花血条（tier: 0=普通小怪, 1=重甲石魔, 2=妖王/终局魔王）
static func draw_enemy_hp_bar(ci: CanvasItem, rect: Rect2, ratio: float, trail_ratio: float = -1.0, tier: int = 0, flash: float = 0.0) -> void:
	var r_val := clampf(ratio, 0.0, 1.0)
	var tr_val := clampf(trail_ratio, r_val, 1.0) if trail_ratio >= 0.0 else r_val
	var tip := rect.size.y * 0.58
	var cy := rect.get_center().y

	# 1. 立体深影与黑曜石尖尾底槽
	var outer := rect.grow_individual(tip * 0.55, 1.8, tip * 0.55, 1.8)
	var sh_pts := _spear_bar_poly(Rect2(outer.position + Vector2(0.0, 1.8), outer.size), tip + 1.0)
	_draw_bar_poly(ci, sh_pts, Color(0.0, 0.0, 0.0, 0.68))
	var outer_pts := _spear_bar_poly(outer, tip + 1.0)
	_draw_bar_poly(ci, outer_pts, Color(0.055, 0.042, 0.036, 0.96))

	# 2. 内腔深暗底槽
	var inner := rect.grow_individual(0.0, -0.5, 0.0, -0.5)
	var inner_pts := _spear_bar_poly(inner, tip * 0.72)
	_draw_bar_poly(ci, inner_pts, Color(0.028, 0.018, 0.018, 0.96))

	# 3. 延迟扣血炽白/暖金残影条（打击感核心）
	var fill_x0 := inner.position.x + 1.5
	var fill_w := maxf(0.0, inner.size.x - 3.0)
	var fill_y0 := inner.position.y + 0.8
	var fill_h := maxf(2.0, inner.size.y - 1.6)
	if tr_val > r_val + 0.005:
		var tw := fill_w * tr_val
		var t_col := Color(1.0, 0.88, 0.56, 0.92) if tier >= 2 else Color(0.98, 0.90, 0.72, 0.88)
		ci.draw_rect(Rect2(fill_x0, fill_y0, tw, fill_h), t_col, true)

	# 4. 立体多层渐变血液柱 + 顶部玻璃反光条 + 末端流光锋线
	var fw := fill_w * r_val
	if fw >= 1.0:
		var c_top := Color(0.95, 0.28, 0.24, 1.0) if tier == 2 else (Color(0.88, 0.66, 0.34, 1.0) if tier == 1 else Color(0.86, 0.24, 0.20, 1.0))
		var c_bot := Color(0.42, 0.05, 0.06, 1.0) if tier == 2 else (Color(0.40, 0.24, 0.08, 1.0) if tier == 1 else Color(0.36, 0.05, 0.06, 1.0))
		if flash > 0.05:
			var f_a := clampf(flash, 0.0, 1.0) * 0.55
			c_top = c_top.lerp(Color(1.0, 0.96, 0.86, 1.0), f_a)
		var f_rect := Rect2(fill_x0, fill_y0, fw, fill_h)
		ci.draw_polygon(
			PackedVector2Array([f_rect.position, Vector2(f_rect.end.x, f_rect.position.y), f_rect.end, Vector2(f_rect.position.x, f_rect.end.y)]),
			PackedColorArray([c_top, c_top, c_bot, c_bot])
		)
		# 顶部细玻璃反光高光
		ci.draw_rect(Rect2(fill_x0, fill_y0, fw, maxf(1.2, fill_h * 0.32)), Color(1.0, 0.90, 0.78, 0.42), true)
		if r_val < 0.995:
			ci.draw_line(Vector2(fill_x0 + fw, fill_y0), Vector2(fill_x0 + fw, fill_y0 + fill_h), Color(1.0, 0.95, 0.82, 0.88), 1.4)

	# 5. 分段刻痕（重甲中央刻度，Boss 50% 黄金狂暴刻痕）
	if tier >= 1:
		var mid_x := fill_x0 + fill_w * 0.5
		ci.draw_line(Vector2(mid_x, fill_y0), Vector2(mid_x, fill_y0 + fill_h), Color(0.04, 0.02, 0.02, 0.75), 1.4)
		if tier >= 2:
			draw_diamond(ci, Vector2(mid_x, rect.position.y - 0.8), 2.4, CardData.COL_GOLD_BRIGHT if r_val > 0.5 else CardData.COL_WAX_LIGHT)

	# 6. 哥特黄铜/古银浮雕外框线 + 两端尖矛金钉
	var rim_col := CardData.COL_GOLD_BRIGHT if tier >= 2 else (Color(0.84, 0.86, 0.92, 0.94) if tier == 1 else CardData.COL_BRASS_LIGHT)
	if flash > 0.08:
		rim_col = rim_col.lerp(Color(1.0, 0.98, 0.92, 1.0), clampf(flash, 0.0, 1.0) * 0.7)
	ci.draw_polyline(outer_pts + PackedVector2Array([outer_pts[0]]), rim_col, 1.5 if tier >= 2 else 1.2, true)
	draw_diamond(ci, Vector2(outer.position.x, cy), 3.4 if tier >= 2 else 2.2, rim_col)
	draw_diamond(ci, Vector2(outer.end.x, cy), 3.4 if tier >= 2 else 2.2, rim_col)
	if tier >= 2:
		# 妖王左侧红宝石菱冠微章
		draw_diamond(ci, Vector2(outer.position.x, cy), 2.0, CardData.COL_WAX_LIGHT)

# 玩家「道心」炼金圣血刻度管（含四段 25% 黄铜刻痕、左侧红宝石心钻、延迟扣血残影与低血危急脉动）
static func draw_vitality_meter(ci: CanvasItem, rect: Rect2, ratio: float, trail_ratio: float = -1.0, time_sec: float = 0.0) -> void:
	var r_val := clampf(ratio, 0.0, 1.0)
	var tr_val := clampf(trail_ratio, r_val, 1.0) if trail_ratio >= 0.0 else r_val
	var low_hp := r_val <= 0.35
	var pulse := 0.5 + 0.5 * sin(time_sec * 6.5) if low_hp else 0.0
	var bar_r := Rect2(rect.position.x + 8.0, rect.position.y - 1.0, rect.size.x - 10.0, rect.size.y + 2.0)
	var tip := bar_r.size.y * 0.52
	var cy := bar_r.get_center().y

	# 1. 立体深投影 + 黑曜石雕花尖尾外槽
	var outer := bar_r.grow_individual(3.0, 2.5, 5.0, 2.5)
	_draw_bar_poly(ci, _spear_bar_poly(Rect2(outer.position + Vector2(0.0, 2.5), outer.size), tip + 2.0), Color(0.0, 0.0, 0.0, 0.65))
	var outer_pts := _spear_bar_poly(outer, tip + 2.0)
	_draw_bar_poly(ci, outer_pts, Color(0.075, 0.056, 0.042, 0.98))

	# 2. 内腔深暗炼金玻璃槽
	var slot := bar_r.grow_individual(-2.0, -1.0, -3.0, -1.0)
	_draw_bar_poly(ci, _spear_bar_poly(slot, tip * 0.65), Color(0.025, 0.015, 0.015, 0.98))

	# 3. 延迟扣血炽金残影 + 三层立体圣血液柱
	var fx := slot.position.x + 2.0
	var fw_max := maxf(0.0, slot.size.x - 4.0)
	var fy := slot.position.y + 1.0
	var fh := maxf(3.0, slot.size.y - 2.0)
	if tr_val > r_val + 0.004:
		ci.draw_rect(Rect2(fx, fy, fw_max * tr_val, fh), Color(1.0, 0.90, 0.60, 0.92), true)
	var fw := fw_max * r_val
	if fw >= 1.0:
		var c_top := Color(0.96, 0.24, 0.22, 1.0).lerp(Color(1.0, 0.42, 0.30, 1.0), pulse * 0.5)
		var c_mid := Color(0.68, 0.08, 0.11, 1.0)
		var c_bot := Color(0.32, 0.03, 0.05, 1.0)
		var f_top := Rect2(fx, fy, fw, fh * 0.52)
		var f_bot := Rect2(fx, fy + fh * 0.52, fw, fh * 0.48)
		ci.draw_polygon(
			PackedVector2Array([f_top.position, Vector2(f_top.end.x, f_top.position.y), f_top.end, Vector2(f_top.position.x, f_top.end.y)]),
			PackedColorArray([c_top, c_top, c_mid, c_mid])
		)
		ci.draw_polygon(
			PackedVector2Array([f_bot.position, Vector2(f_bot.end.x, f_bot.position.y), f_bot.end, Vector2(f_bot.position.x, f_bot.end.y)]),
			PackedColorArray([c_mid, c_mid, c_bot, c_bot])
		)
		# 炼金玻璃管顶缘高光丝线 & 液面灼亮火花
		ci.draw_line(Vector2(fx + 1.0, fy + 1.4), Vector2(fx + fw - 1.0, fy + 1.4), Color(1.0, 0.88, 0.80, 0.62), 1.4)
		if r_val < 0.995:
			ci.draw_line(Vector2(fx + fw, fy), Vector2(fx + fw, fy + fh), Color(1.0, 0.95, 0.84, 0.95), 2.0)
			ci.draw_circle(Vector2(fx + fw, fy + fh * 0.5), 2.8, Color(1.0, 0.92, 0.72, 0.55))

	# 4. 25% / 50% / 75% 炼金玻璃黄铜刻度环
	for k in range(1, 4):
		var kx := fx + fw_max * (float(k) * 0.25)
		var is_half := (k == 2)
		ci.draw_line(Vector2(kx, fy - 0.5), Vector2(kx, fy + fh + 0.5), Color(0.04, 0.02, 0.02, 0.65), 2.0 if is_half else 1.4)
		ci.draw_line(Vector2(kx, fy), Vector2(kx, fy + (fh * 0.45 if is_half else fh * 0.32)), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72), 1.0)

	# 5. 双层古董黄铜浮雕外框（危急低血时叠加呼吸红金边）
	var rim := CardData.COL_BRASS_LIGHT.lerp(Color(1.0, 0.48, 0.36, 1.0), pulse * 0.65)
	ci.draw_polyline(outer_pts + PackedVector2Array([outer_pts[0]]), rim, 1.6, true)
	draw_fade_rule(ci, Vector2(bar_r.get_center().x, outer.position.y), outer.size.x * 0.78, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.45))

	# 6. 左侧哥特绯红圣血心钻纹章 + 右侧鎏金尖矛尾饰
	var gem_c := Vector2(rect.position.x + 6.0, cy)
	var gr := rect.size.y * 0.72
	if low_hp:
		ci.draw_circle(gem_c, gr + 6.0 + pulse * 3.0, Color(0.95, 0.20, 0.18, 0.22 + pulse * 0.18))
	draw_diamond(ci, gem_c + Vector2(0.0, 1.5), gr + 3.0, Color(0.0, 0.0, 0.0, 0.62))
	draw_diamond(ci, gem_c, gr + 2.5, CardData.COL_BRASS_DARK)
	draw_diamond(ci, gem_c, gr + 1.0, rim)
	draw_diamond(ci, gem_c, gr - 1.5, Color(0.32, 0.04, 0.05, 1.0))
	draw_diamond(ci, gem_c, gr - 3.0, Color(0.94, 0.22, 0.20, 1.0).lerp(Color(1.0, 0.56, 0.40, 1.0), pulse * 0.55))
	draw_diamond(ci, gem_c + Vector2(-1.6, -2.0), 2.2, Color(1.0, 0.92, 0.86, 0.90))

	var tail_c := Vector2(outer.end.x, cy)
	draw_diamond(ci, tail_c, 5.2, CardData.COL_BRASS_DARK)
	draw_diamond(ci, tail_c, 3.6, rim)
	draw_diamond(ci, tail_c, 1.8, CardData.COL_GOLD_BRIGHT)

# 大教堂魔王顶部大血条（上下层级分明 + 50% 半血狂暴金钻刻度 + 延迟扣血炽金残影 + 哥特双翼尖矛框架）
static func draw_ornate_hp_bar(ci: CanvasItem, font: Font, rect: Rect2, hp: int, max_hp: int, label: String = "道心", trail_ratio: float = -1.0, time_sec: float = 0.0) -> void:
	var ratio := clampf(float(hp) / maxf(1.0, float(max_hp)), 0.0, 1.0)
	var tr_val := clampf(trail_ratio, ratio, 1.0) if trail_ratio >= 0.0 else ratio
	var half_broken := ratio <= 0.5
	var fury_pulse := 0.5 + 0.5 * sin(time_sec * 6.0) if half_broken else 0.0
	var cx := rect.get_center().x

	# 1. 上方浮雕铭文行（Boss 真名居左 + 精准血量居右，清朗零糊字！）
	var hdr_y := rect.position.y - 2.0
	var hdr_bg := Rect2(rect.position.x + 12.0, hdr_y - 13.0, rect.size.x - 24.0, 22.0)
	_draw_bar_poly(ci, _spear_bar_poly(hdr_bg, 14.0), Color(0.035, 0.025, 0.02, 0.78))
	draw_fade_rule(ci, Vector2(cx, hdr_bg.position.y), hdr_bg.size.x * 0.82, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.45))

	var boss_tag := "✦ " + label + (" · 狂暴" if half_broken else "")
	var title_col := Color(1.0, 0.62, 0.48, 1.0) if half_broken else CardData.COL_GOLD_BRIGHT
	var base_l := Vector2(rect.position.x + 28.0, hdr_y + 4.0)
	ci.draw_string_outline(font, base_l, boss_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0.02, 0.01, 0.01, 0.98))
	ci.draw_string(font, base_l, boss_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, title_col)

	var hp_str := "%d / %d" % [maxi(0, hp), maxi(1, max_hp)]
	var hw := font.get_string_size(hp_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var base_r := Vector2(rect.end.x - 28.0 - hw, hdr_y + 4.0)
	ci.draw_string_outline(font, base_r, hp_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0.02, 0.01, 0.01, 0.98))
	ci.draw_string(font, base_r, hp_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CardData.COL_IVORY_LIGHT)

	# 2. 下方哥特双翼尖矛大血槽
	var bar_r := Rect2(rect.position.x + 6.0, rect.position.y + 13.0, rect.size.x - 12.0, 20.0)
	var tip := 11.0
	var bcy := bar_r.get_center().y
	var outer := bar_r.grow_individual(8.0, 3.0, 8.0, 3.0)
	if half_broken:
		_draw_bar_poly(ci, _spear_bar_poly(outer.grow(3.5), tip + 3.0), Color(0.92, 0.16, 0.14, 0.16 + fury_pulse * 0.14))
	_draw_bar_poly(ci, _spear_bar_poly(Rect2(outer.position + Vector2(0.0, 3.0), outer.size), tip + 2.0), Color(0.0, 0.0, 0.0, 0.72))
	var outer_pts := _spear_bar_poly(outer, tip + 2.0)
	_draw_bar_poly(ci, outer_pts, Color(0.09, 0.064, 0.045, 0.98))

	var slot := bar_r.grow_individual(-2.0, -1.5, -2.0, -1.5)
	_draw_bar_poly(ci, _spear_bar_poly(slot, tip * 0.70), Color(0.025, 0.014, 0.014, 0.98))

	# 3. 延迟扣血炽金残影 + 三层魔王炼金血浪
	var fx := slot.position.x + 4.0
	var fw_max := maxf(0.0, slot.size.x - 8.0)
	var fy := slot.position.y + 1.5
	var fh := maxf(4.0, slot.size.y - 3.0)
	if tr_val > ratio + 0.004:
		var tw := fw_max * tr_val
		ci.draw_polygon(
			PackedVector2Array([Vector2(fx, fy), Vector2(fx + tw, fy), Vector2(fx + tw, fy + fh), Vector2(fx, fy + fh)]),
			PackedColorArray([Color(1.0, 0.94, 0.72, 0.94), Color(1.0, 0.84, 0.42, 0.94), Color(0.88, 0.56, 0.18, 0.92), Color(0.88, 0.56, 0.18, 0.92)])
		)
	var fw := fw_max * ratio
	if fw >= 1.0:
		var c_top := Color(0.98, 0.30, 0.24, 1.0) if not half_broken else Color(1.0, 0.22, 0.26, 1.0).lerp(Color(1.0, 0.52, 0.28, 1.0), fury_pulse * 0.45)
		var c_mid := Color(0.70, 0.08, 0.10, 1.0) if not half_broken else Color(0.58, 0.04, 0.12, 1.0)
		var c_bot := Color(0.28, 0.02, 0.04, 1.0)
		var f_top := Rect2(fx, fy, fw, fh * 0.48)
		var f_bot := Rect2(fx, fy + fh * 0.48, fw, fh * 0.52)
		ci.draw_polygon(
			PackedVector2Array([f_top.position, Vector2(f_top.end.x, f_top.position.y), f_top.end, Vector2(f_top.position.x, f_top.end.y)]),
			PackedColorArray([c_top, c_top, c_mid, c_mid])
		)
		ci.draw_polygon(
			PackedVector2Array([f_bot.position, Vector2(f_bot.end.x, f_bot.position.y), f_bot.end, Vector2(f_bot.position.x, f_bot.end.y)]),
			PackedColorArray([c_mid, c_mid, c_bot, c_bot])
		)
		# 顶部折射玻璃高光 + 血浪末端白金灼烧线
		ci.draw_line(Vector2(fx + 2.0, fy + 1.8), Vector2(fx + fw - 2.0, fy + 1.8), Color(1.0, 0.92, 0.84, 0.62), 1.6)
		if ratio < 0.995:
			ci.draw_line(Vector2(fx + fw, fy - 0.5), Vector2(fx + fw, fy + fh + 0.5), Color(1.0, 0.96, 0.84, 0.96), 2.2)
			ci.draw_circle(Vector2(fx + fw, bcy), 3.8, Color(1.0, 0.90, 0.62, 0.45))

	# 4. 25% / 50% / 75% 刻度线 + 正中 50% 半血狂暴黄金菱钉！
	for k in range(1, 4):
		var kx := fx + fw_max * (float(k) * 0.25)
		var is_half := (k == 2)
		ci.draw_line(Vector2(kx, fy - 1.0), Vector2(kx, fy + fh + 1.0), Color(0.03, 0.015, 0.015, 0.78), 2.4 if is_half else 1.4)
		if is_half:
			var nail_col := CardData.COL_GOLD_BRIGHT if not half_broken else Color(0.95, 0.34, 0.28, 0.95)
			draw_diamond(ci, Vector2(kx, outer.position.y), 4.6, CardData.COL_INK)
			draw_diamond(ci, Vector2(kx, outer.position.y), 3.2, nail_col)
			draw_diamond(ci, Vector2(kx, outer.end.y), 4.2, CardData.COL_INK)
			draw_diamond(ci, Vector2(kx, outer.end.y), 2.8, nail_col)

	# 5. 双层雕花鎏金外框 + 左右哥特尖矛翼饰 + 左侧蚀日红宝石冠章
	var frame_col := CardData.COL_GOLD_BRIGHT if not half_broken else CardData.COL_GOLD_BRIGHT.lerp(Color(1.0, 0.45, 0.34, 1.0), fury_pulse * 0.55)
	ci.draw_polyline(outer_pts + PackedVector2Array([outer_pts[0]]), frame_col, 2.0, true)
	var inner_rim := _spear_bar_poly(outer.grow(-2.0), tip)
	ci.draw_polyline(inner_rim + PackedVector2Array([inner_rim[0]]), Color(frame_col.r, frame_col.g, frame_col.b, 0.36), 1.0, true)
	# 左右对称尖矛翼饰
	for side in [-1.0, 1.0]:
		var ex := outer.position.x if side < 0.0 else outer.end.x
		var wing := PackedVector2Array([
			Vector2(ex + side * 12.0, bcy),
			Vector2(ex - side * 2.0, bcy - 8.5),
			Vector2(ex - side * 7.0, bcy),
			Vector2(ex - side * 2.0, bcy + 8.5),
		])
		_draw_bar_poly(ci, wing, Color(0.14, 0.10, 0.06, 0.98))
		ci.draw_polyline(wing + PackedVector2Array([wing[0]]), frame_col, 1.5, true)
		draw_diamond(ci, Vector2(ex, bcy), 4.2, CardData.COL_WAX_LIGHT if half_broken else CardData.COL_GOLD_BRIGHT)
		draw_diamond(ci, Vector2(ex, bcy), 2.0, Color(1.0, 0.95, 0.86, 0.95))

static func draw_mana_orb(ci: CanvasItem, font: Font, center: Vector2, r: float, mana_val: int) -> void:
	# 古铜包边，琥珀内芯。弧形反光留在数字外侧。
	ci.draw_circle(center + Vector2.DOWN * 3.0, r + 2.0, Color(CardData.COL_INK, 0.7), true, -1.0, true)
	ci.draw_circle(center, r, CardData.COL_BRASS_DARK, true, -1.0, true)
	ci.draw_arc(center, r - 1.0, PI * 1.02, PI * 1.95, 36, CardData.COL_UI_PRIMARY, 2.2, true)
	ci.draw_circle(center, r - 2.8, CardData.COL_INK, true, -1.0, true)
	for i in range(8):
		var u := float(i) / 7.0
		var col := CardData.COL_UI_SURFACE_ALT.lerp(CardData.COL_AMBER, 0.14 + u * u * 0.48)
		ci.draw_circle(center + Vector2.DOWN * r * u * 0.38, r * (0.82 - u * 0.38), col, true, -1.0, true)
	ci.draw_arc(center, r * 0.72, PI * 1.13, PI * 1.47, 16, Color(CardData.COL_GOLD_BRIGHT, 0.65), 2.2, true)
	ci.draw_arc(center, r * 0.77, PI * 0.16, PI * 0.68, 20, CardData.COL_AMBER, 1.8, true)
	for side: float in [-1.0, 1.0]:
		var tip := center + Vector2(r * side, 0.0)
		draw_diamond(ci, tip, 4.5, CardData.COL_BRASS)
		draw_diamond(ci, tip, 2.5, CardData.COL_UI_PRIMARY)
	draw_text_fit(ci, font, center, str(mana_val), r * 1.5, roundi(r * 0.94), CardData.COL_GOLD_BRIGHT, 13, 1.5)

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
	# 只在翻牌轴心保留短促反光，避开相邻格位的跳字和血条。
	draw_fade_rule(ci, center, minf(h * 0.58, 78.0), Color(col, 0.67 * a))
	draw_icon_star(ci, center, 6.5 * a + 2.0, Color(CardData.COL_UI_PRIMARY, a))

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
		draw_sleek_pill(ci, pill_r, CardData.COL_UI_SURFACE, Color(CardData.COL_BRASS_LIGHT, 0.55))
		if b_str != "":
			ci.draw_circle(Vector2(pill_r.position.x + 14.5, pill_r.get_center().y), 12.0, Color(CardData.COL_BRASS, 0.18))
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


# ── Commercial Dark-Tarot & Torn-Parchment UI Primitives ─────────────────────

static func _torn_paper_poly(rect: Rect2, seed_val: int = 17, jagged: float = 4.2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var steps_x := clampi(int(rect.size.x / 14.0), 10, 32)
	var steps_y := clampi(int(rect.size.y / 12.0), 6, 18)
	# Top edge (left -> right)
	for i in range(steps_x + 1):
		var u := float(i) / float(steps_x)
		var edge_w := 0.35 if (i == 0 or i == steps_x) else 1.0
		var j1 := sin(float(i * 7 + seed_val) * 1.93) * 0.65
		var j2 := cos(float(i * 19 + seed_val * 3) * 3.17) * 0.35
		pts.append(Vector2(lerpf(rect.position.x, rect.end.x, u), rect.position.y + (j1 + j2) * jagged * edge_w))
	# Right edge (top -> bottom)
	for j in range(1, steps_y):
		var v := float(j) / float(steps_y)
		var j1 := cos(float(j * 11 + seed_val * 3) * 2.17) * 0.68
		var j2 := sin(float(j * 23 + seed_val * 5) * 3.41) * 0.32
		pts.append(Vector2(rect.end.x + (j1 + j2) * (jagged * 1.15), lerpf(rect.position.y, rect.end.y, v)))
	# Bottom edge (right -> left)
	for i in range(steps_x, -1, -1):
		var u := float(i) / float(steps_x)
		var edge_w := 0.35 if (i == 0 or i == steps_x) else 1.0
		var j1 := sin(float(i * 13 + seed_val * 5) * 2.31) * 0.65
		var j2 := cos(float(i * 29 + seed_val * 7) * 3.53) * 0.35
		pts.append(Vector2(lerpf(rect.position.x, rect.end.x, u), rect.end.y + (j1 + j2) * jagged * edge_w))
	# Left edge (bottom -> top)
	for j in range(steps_y - 1, 0, -1):
		var v := float(j) / float(steps_y)
		var j1 := cos(float(j * 17 + seed_val * 7) * 1.87) * 0.68
		var j2 := sin(float(j * 31 + seed_val * 11) * 3.29) * 0.32
		pts.append(Vector2(rect.position.x + (j1 + j2) * (jagged * 1.15), lerpf(rect.position.y, rect.end.y, v)))
	return pts


static func _draw_filigree_inner_frame(ci: CanvasItem, rect: Rect2, col: Color, alpha: float) -> void:
	if alpha <= 0.01 or rect.size.x < 32.0 or rect.size.y < 24.0:
		return
	var main_c := Color(col.r, col.g, col.b, col.a * alpha)
	var sub_c := Color(col.r, col.g, col.b, col.a * 0.52 * alpha)
	var cut := 8.0
	var outer := PackedVector2Array([
		Vector2(rect.position.x + cut, rect.position.y),
		Vector2(rect.end.x - cut, rect.position.y),
		Vector2(rect.end.x, rect.position.y + cut),
		Vector2(rect.end.x, rect.end.y - cut),
		Vector2(rect.end.x - cut, rect.end.y),
		Vector2(rect.position.x + cut, rect.end.y),
		Vector2(rect.position.x, rect.end.y - cut),
		Vector2(rect.position.x, rect.position.y + cut),
		Vector2(rect.position.x + cut, rect.position.y),
	])
	ci.draw_polyline(outer, main_c, 1.35, true)
	var ir := rect.grow(-3.5)
	var icut := 6.0
	var inner := PackedVector2Array([
		Vector2(ir.position.x + icut, ir.position.y),
		Vector2(ir.end.x - icut, ir.position.y),
		Vector2(ir.end.x, ir.position.y + icut),
		Vector2(ir.end.x, ir.end.y - icut),
		Vector2(ir.end.x - icut, ir.end.y),
		Vector2(ir.position.x + icut, ir.end.y),
		Vector2(ir.position.x, ir.end.y - icut),
		Vector2(ir.position.x, ir.position.y + icut),
		Vector2(ir.position.x + icut, ir.position.y),
	])
	ci.draw_polyline(inner, sub_c, 0.9, true)
	# 四角小卷草点缀
	for cinfo: Array in [
		[rect.position, 1.0, 1.0],
		[Vector2(rect.end.x, rect.position.y), -1.0, 1.0],
		[rect.end, -1.0, -1.0],
		[Vector2(rect.position.x, rect.end.y), 1.0, -1.0],
	]:
		var cp: Vector2 = cinfo[0]
		var fx: float = float(cinfo[1])
		var fy: float = float(cinfo[2])
		var sc_c := cp + Vector2(fx * 11.5, fy * 11.5)
		ci.draw_arc(sc_c, 5.2, 0.0, TAU, 14, sub_c, 1.0, true)
		ci.draw_circle(cp + Vector2(fx * 6.5, fy * 6.5), 1.8, main_c)
		ci.draw_circle(cp + Vector2(fx * 19.0, fy * 6.0), 1.3, sub_c)
		ci.draw_circle(cp + Vector2(fx * 6.0, fy * 19.0), 1.3, sub_c)


static func _draw_gold_foil_tape(ci: CanvasItem, center: Vector2, size: Vector2, rot_rad: float, alpha: float = 0.86) -> void:
	if alpha <= 0.01:
		return
	var hw := size.x * 0.5
	var hh := size.y * 0.5
	var local_pts := PackedVector2Array([
		Vector2(-hw - 1.0, -hh + 0.5),
		Vector2(hw + 1.0, -hh),
		Vector2(hw - 2.5, -hh * 0.28),
		Vector2(hw + 1.2, hh * 0.28),
		Vector2(hw - 1.2, hh),
		Vector2(-hw + 1.2, hh - 0.4),
		Vector2(-hw - 1.6, hh * 0.30),
		Vector2(-hw + 1.8, -hh * 0.28),
	])
	var pts := PackedVector2Array()
	var sh := PackedVector2Array()
	for p: Vector2 in local_pts:
		var wp := p.rotated(rot_rad) + center
		pts.append(wp)
		sh.append(wp + Vector2(1.0, 2.2))
	ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.22 * alpha))
	var cols := PackedColorArray([
		Color(0.84, 0.72, 0.42, 0.78 * alpha),
		Color(0.74, 0.58, 0.28, 0.76 * alpha),
		Color(0.94, 0.85, 0.56, 0.84 * alpha),
		Color(0.80, 0.64, 0.34, 0.78 * alpha),
		Color(0.68, 0.52, 0.24, 0.74 * alpha),
		Color(0.76, 0.62, 0.34, 0.76 * alpha),
		Color(0.93, 0.84, 0.54, 0.84 * alpha),
		Color(0.86, 0.74, 0.44, 0.78 * alpha),
	])
	ci.draw_polygon(pts, cols)
	var hi_a := Vector2(-hw + 4.0, -hh * 0.18).rotated(rot_rad) + center
	var hi_b := Vector2(hw - 4.0, -hh * 0.18).rotated(rot_rad) + center
	ci.draw_line(hi_a, hi_b, Color(1.0, 0.96, 0.80, 0.46 * alpha), 1.6, true)
	var lo_a := Vector2(-hw + 4.0, hh * 0.62).rotated(rot_rad) + center
	var lo_b := Vector2(hw - 4.0, hh * 0.62).rotated(rot_rad) + center
	ci.draw_line(lo_a, lo_b, Color(0.46, 0.32, 0.12, 0.32 * alpha), 0.9, true)


static func draw_torn_strip_button(ci: CanvasItem, rect: Rect2, font: Font, label: String, font_size: int = 22, style: String = "crimson", enabled: bool = true, glow: float = 0.0, alpha: float = 1.0, seal_pos: String = "left", sub_label: String = "") -> void:
	var hov := enabled and _button_hover(ci, rect)
	var draw_r := rect
	if hov:
		draw_r = rect.grow(2.5)
	var cta_tex := get_tex("res://assets/ui/ui_torn_parchment_cta.png")
	if cta_tex != null and style == "crimson" and enabled:
		var tex_r := draw_r.grow_individual(30.0, 24.0, 30.0, 24.0) if seal_pos == "bottom_center" else draw_r.grow_individual(24.0, 20.0, 24.0, 20.0)
		if glow > 0.02:
			ci.draw_rect(draw_r.grow(5.0), Color(DS_GILDED.r, DS_GILDED.g, DS_GILDED.b, 0.10 * glow * alpha), true)
		var tint := Color(1.06, 1.03, 0.98, alpha) if hov else Color(0.99, 0.96, 0.90, alpha)
		ci.draw_texture_rect(cta_tex, tex_r, false, tint)
		if seal_pos == "top_center":
			var crimson_backing := draw_r.grow_individual(12.0, 4.0, 12.0, 6.0)
			draw_torn_paper_rect(ci, crimson_backing, Color(0.56, 0.14, 0.13, 0.96), Color(0.86, 0.68, 0.36, 0.58), 91, 4.6, Vector2(0.0, 5.0), alpha, false)
			var parchment_inner := draw_r.grow_individual(-6.0, -2.0, -6.0, -4.0)
			draw_torn_paper_rect(ci, parchment_inner, Color(0.92, 0.86, 0.74, 0.98), Color(0.52, 0.38, 0.20, 0.65), 107, 3.2, Vector2(0.0, 2.0), alpha, true)
			draw_masking_tape(ci, Vector2(draw_r.position.x + 12.0, draw_r.position.y + 8.0), Vector2(48.0, 13.0), -0.45, 0.76 * alpha, Color(0.14, 0.13, 0.12, 0.88))
			draw_masking_tape(ci, Vector2(draw_r.end.x - 14.0, draw_r.end.y - 6.0), Vector2(54.0, 13.0), -0.42, 0.80 * alpha, Color(0.12, 0.11, 0.10, 0.90))
			draw_wax_seal(ci, Vector2(draw_r.get_center().x, draw_r.position.y - 6.0), clampf(draw_r.size.y * 0.44, 30.0, 40.0))
		elif seal_pos == "bottom_center":
			var inner_r := draw_r.grow_individual(-20.0, -11.0, -20.0, -14.0)
			_draw_filigree_inner_frame(ci, inner_r, Color(0.48, 0.35, 0.18, 0.50), alpha)
			_draw_gold_foil_tape(ci, Vector2(draw_r.position.x + 28.0, draw_r.position.y + 18.0), Vector2(72.0, 14.0), -0.68, 0.84 * alpha)
			_draw_gold_foil_tape(ci, Vector2(draw_r.end.x - 28.0, draw_r.end.y - 16.0), Vector2(72.0, 14.0), -0.68, 0.84 * alpha)
		if seal_pos == "left":
			draw_wax_seal(ci, Vector2(draw_r.position.x + 18.0, draw_r.position.y + 18.0), clampf(draw_r.size.y * 0.44, 24.0, 42.0))
		elif seal_pos == "bottom_center":
			draw_wax_seal(ci, Vector2(draw_r.get_center().x, draw_r.end.y + 6.0), clampf(draw_r.size.y * 0.42, 36.0, 46.0))
		var ink_col := Color(0.18, 0.11, 0.06, alpha) if seal_pos == "bottom_center" else Color(DS_INK_DARK.r, DS_INK_DARK.g, DS_INK_DARK.b, alpha)
		var sub_map := {
			"开启第零牌局": "START THE ZERO HAND",
			"碾碎火漆 · 入局": "BREAK THE SEAL · ENTER",
			"押下筹码 · 迎战": "PLACE CHIPS · ENGAGE",
			"再开牌局": "NEW ZERO HAND",
		}
		var sub_en := sub_label if sub_label != "" else str(sub_map.get(label, ""))
		var has_sub := sub_en.strip_edges() != ""
		var x_shift := 14.0 if seal_pos == "left" else 0.0
		var y_shift := -7.0 if has_sub else (-8.0 if seal_pos == "bottom_center" else 0.0)
		var max_tw := draw_r.size.x - (74.0 if seal_pos == "left" else 48.0)
		var title_font := font_display_black()
		var sub_font := font_latin_caps()
		if title_font == null:
			title_font = font
		if sub_font == null:
			sub_font = font
		if seal_pos == "bottom_center":
			# 轻微暖光底衬，提升羊皮纸上深褐字体的雕刻立体感
			draw_text_heavy_fit(ci, title_font, draw_r.get_center() + Vector2(x_shift, y_shift + 1.2), label, max_tw, font_size, Color(0.98, 0.93, 0.80, 0.36 * alpha), 14, 0.0)
		draw_text_heavy_fit(ci, title_font, draw_r.get_center() + Vector2(x_shift, y_shift), label, max_tw, font_size, ink_col, 13, 0.0)
		if has_sub:
			draw_text_fit(ci, sub_font, draw_r.get_center() + Vector2(x_shift, 20.0), sub_en, max_tw - 10.0, 11, Color(0.30, 0.20, 0.12, 0.90 * alpha), 9, 0.0)
		return
	var seed_val := int(rect.position.x * 0.37 + rect.position.y * 0.71) + label.length() * 13
	var poly := _torn_paper_poly(draw_r, seed_val, 3.8)
	# Crumpled drop shadow
	var sh_poly := PackedVector2Array()
	for p in poly:
		sh_poly.append(p + Vector2(2.0, 5.5))
	ci.draw_colored_polygon(sh_poly, Color(0.0, 0.0, 0.0, 0.56 * alpha))

	var fill_col: Color
	var edge_col: Color
	var txt_col: Color
	if not enabled:
		fill_col = Color(0.18, 0.16, 0.14, 0.72 * alpha)
		edge_col = Color(0.36, 0.32, 0.28, 0.55 * alpha)
		txt_col = Color(0.56, 0.52, 0.46, 0.75 * alpha)
	elif style == "parchment":
		fill_col = Color(0.92, 0.88, 0.80, 0.96 * alpha) if not hov else Color(0.97, 0.93, 0.85, 0.98 * alpha)
		edge_col = Color(0.72, 0.62, 0.46, 0.92 * alpha)
		txt_col = Color(DS_INK_DARK.r, DS_INK_DARK.g, DS_INK_DARK.b, alpha)
	elif style == "gold":
		fill_col = Color(0.24, 0.18, 0.10, 0.96 * alpha) if not hov else Color(0.32, 0.24, 0.13, 0.98 * alpha)
		edge_col = Color(DS_GILDED_TEXT.r, DS_GILDED_TEXT.g, DS_GILDED_TEXT.b, 0.95 * alpha)
		txt_col = Color(DS_GILDED_TEXT.r, DS_GILDED_TEXT.g, DS_GILDED_TEXT.b, alpha)
	else: # crimson wax strip
		fill_col = Color(0.56, 0.13, 0.12, 0.97 * alpha) if not hov else Color(0.72, 0.19, 0.17, 0.99 * alpha)
		edge_col = Color(0.92, 0.74, 0.48, 0.86 * alpha)
		txt_col = Color(DS_INK_LIGHT.r, DS_INK_LIGHT.g, DS_INK_LIGHT.b, alpha)

	if enabled and glow > 0.02:
		var glow_c := Color(0.86, 0.24, 0.20, 0.22 * glow * alpha) if style == "crimson" else Color(DS_GILDED_TEXT.r, DS_GILDED_TEXT.g, DS_GILDED_TEXT.b, 0.20 * glow * alpha)
		var g_poly := _torn_paper_poly(draw_r.grow(5.5), seed_val, 4.6)
		ci.draw_colored_polygon(g_poly, glow_c)

	ci.draw_colored_polygon(poly, fill_col)
	# Subtle paper fold / bevel sheen across upper half
	var hi_r := Rect2(draw_r.position + Vector2(6.0, 4.0), Vector2(draw_r.size.x - 12.0, draw_r.size.y * 0.42))
	ci.draw_rect(hi_r, Color(1.0, 0.98, 0.92, (0.14 if style == "parchment" else 0.09) * alpha), true)
	var closed := PackedVector2Array(poly)
	closed.append(poly[0])
	ci.draw_polyline(closed, edge_col, 1.8 if hov else 1.3, true)
	if style == "crimson" and enabled and seal_pos == "left":
		draw_wax_seal(ci, Vector2(draw_r.position.x + 28.0, draw_r.get_center().y), minf(11.0, draw_r.size.y * 0.22))
		draw_diamond(ci, Vector2(draw_r.end.x - 24.0, draw_r.get_center().y), 4.2, edge_col)
	draw_text_fit(ci, font, draw_r.get_center(), label, draw_r.size.x - 54.0, font_size, txt_col, 12, 1.1 if style != "parchment" else 0.0)


# 厚重宋体标题渲染（使用真实 NotoSerifSC 900/700 矢量字形，默认零重影糊边）
static func draw_text_heavy(ci: CanvasItem, font: Font, center: Vector2, text: String, font_size: int, col: Color, weight: float = 0.0) -> void:
	if font == null or text == "":
		return
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos := Vector2(center.x - sz.x * 0.5, center.y + font.get_ascent(font_size) * 0.5 - font.get_descent(font_size) * 0.35)
	if weight > 0.05:
		for off: Vector2 in [Vector2(-weight, 0.0), Vector2(weight, 0.0), Vector2(0.0, weight * 0.72), Vector2(0.0, -weight * 0.45)]:
			ci.draw_string(font, pos + off, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(col.r, col.g, col.b, col.a * 0.72))
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)


static func draw_text_heavy_fit(ci: CanvasItem, font: Font, center: Vector2, text: String, max_width: float, font_size: int, col: Color, min_size: int = 12, weight: float = 0.0) -> void:
	if font == null or text == "":
		return
	var sz_i := font_size
	while sz_i > min_size and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz_i).x > max_width:
		sz_i -= 1
	draw_text_heavy(ci, font, center, text, sz_i, col, weight)


# 不规则毛边撕裂羊皮纸块（融合真实旧羊皮纸纹路、做旧焦边与金箔残边）
static func draw_torn_paper_rect(ci: CanvasItem, rect: Rect2, fill_col: Color, rim_col: Color, seed_val: int = 17, jagged: float = 4.2, shadow_offset: Vector2 = Vector2(3.0, 5.5), alpha: float = 1.0, gold_edge_accent: bool = false) -> void:
	if alpha <= 0.01 or rect.size.x <= 4.0 or rect.size.y <= 4.0:
		return
	var poly := _torn_paper_poly(rect, seed_val, jagged)
	if shadow_offset.length_squared() > 0.01:
		var sh := PackedVector2Array()
		for p in poly:
			sh.append(p + shadow_offset)
		ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.54 * alpha))
	var paper_tex := get_tex("res://assets/ui/ui_paper_strip_rough.png") if fill_col.get_luminance() > 0.35 else null
	if paper_tex != null and not Geometry2D.triangulate_polygon(poly).is_empty():
		var rng_uv := RandomNumberGenerator.new()
		rng_uv.seed = seed_val * 97 + 13
		var u0 := rng_uv.randf_range(0.08, 0.52)
		var u_span := rng_uv.randf_range(0.28, 0.38)
		var v0 := rng_uv.randf_range(0.20, 0.30)
		var v_span := rng_uv.randf_range(0.46, 0.56)
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		var c_base := Color(
			clampf(fill_col.r * 1.05, 0.0, 1.0),
			clampf(fill_col.g * 1.04, 0.0, 1.0),
			clampf(fill_col.b * 1.02, 0.0, 1.0),
			fill_col.a * alpha
		)
		var center := rect.get_center()
		var rx := maxf(1.0, rect.size.x * 0.5)
		var ry := maxf(1.0, rect.size.y * 0.5)
		for p in poly:
			var nx := clampf((p.x - rect.position.x) / maxf(1.0, rect.size.x), 0.0, 1.0)
			var ny := clampf((p.y - rect.position.y) / maxf(1.0, rect.size.y), 0.0, 1.0)
			uvs.append(Vector2(u0 + nx * u_span, v0 + ny * v_span))
			# 四周微暗焦旧感，中央透亮
			var edge_d := clampf(Vector2((p.x - center.x) / rx, (p.y - center.y) / ry).length(), 0.0, 1.4)
			var vig := lerpf(1.03, 0.86, clampf((edge_d - 0.55) / 0.75, 0.0, 1.0))
			cols.append(Color(c_base.r * vig, c_base.g * vig, c_base.b * (vig * 0.96), c_base.a))
		ci.draw_polygon(poly, cols, uvs, paper_tex)
	else:
		ci.draw_colored_polygon(poly, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * alpha))
	# 纸张做旧折痕与微弱纤维暗痕（不再画突兀的大圆点）
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val * 31 + 7
	if fill_col.get_luminance() > 0.35:
		for k in range(4):
			var lx0 := rng.randf_range(rect.position.x + 10.0, rect.end.x - 10.0)
			var ly0 := rng.randf_range(rect.position.y + 8.0, rect.end.y - 8.0)
			var ang := rng.randf_range(-0.9, 0.9)
			var llen := rng.randf_range(16.0, minf(rect.size.x, rect.size.y) * 0.52)
			var d := Vector2.from_angle(ang) * (llen * 0.5)
			ci.draw_line(Vector2(lx0, ly0) - d, Vector2(lx0, ly0) + d, Color(0.42, 0.30, 0.16, rng.randf_range(0.05, 0.11) * alpha), 1.2, true)
	var closed := PackedVector2Array(poly)
	closed.append(poly[0])
	# 撕纸纤维浅毛边 + 外暗边
	if fill_col.get_luminance() > 0.35:
		ci.draw_polyline(closed, Color(0.96, 0.92, 0.84, 0.55 * alpha), 2.2, true)
	ci.draw_polyline(closed, Color(rim_col.r, rim_col.g, rim_col.b, rim_col.a * alpha), 1.35, true)
	if gold_edge_accent and poly.size() > 8:
		# 做旧金箔撕边（右缘、底缘与局部左缘，双层古铜金+亮金箔层次）
		var n := poly.size()
		var seg_start := int(n * 0.22)
		var seg_end := int(n * 0.84)
		var accent_pts := PackedVector2Array()
		for i in range(seg_start, mini(seg_end, n)):
			accent_pts.append(poly[i])
		if accent_pts.size() >= 2:
			ci.draw_polyline(accent_pts, Color(0.68, 0.48, 0.16, 0.72 * alpha), 4.2, true)
			ci.draw_polyline(accent_pts, Color(0.94, 0.79, 0.40, 0.88 * alpha), 2.0, true)


# 半透明旧羊皮纸美纹胶带（纯顶点变换，永不重置外部 draw_set_transform！）
static func draw_masking_tape(ci: CanvasItem, center: Vector2, size: Vector2, rot_rad: float = -0.58, alpha: float = 0.62, tint: Color = Color(0.88, 0.84, 0.72, 1.0)) -> void:
	if alpha <= 0.01:
		return
	var hw := size.x * 0.5
	var hh := size.y * 0.5
	var tape_tex := get_tex("res://assets/ui/ui_masking_tape_strip.png")
	if tape_tex != null:
		var quad_local := PackedVector2Array([
			Vector2(-hw, -hh),
			Vector2(hw, -hh),
			Vector2(hw, hh),
			Vector2(-hw, hh),
		])
		var quad := PackedVector2Array()
		var sh_q := PackedVector2Array()
		for p: Vector2 in quad_local:
			var wp := p.rotated(rot_rad) + center
			quad.append(wp)
			sh_q.append(wp + Vector2(1.5, 3.0))
		var uvs := PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)])
		var sh_c := Color(0.0, 0.0, 0.0, 0.24 * alpha)
		ci.draw_polygon(sh_q, PackedColorArray([sh_c, sh_c, sh_c, sh_c]), uvs, tape_tex)
		var tc := Color(tint.r, tint.g, tint.b, tint.a * alpha)
		ci.draw_polygon(quad, PackedColorArray([tc, tc, tc, tc]), uvs, tape_tex)
		return
	var local_pts := PackedVector2Array([
		Vector2(-hw, -hh),
		Vector2(hw, -hh),
		Vector2(hw - 3.0, -hh * 0.3),
		Vector2(hw + 1.5, hh * 0.25),
		Vector2(hw - 2.0, hh),
		Vector2(-hw + 2.0, hh),
		Vector2(-hw - 1.5, hh * 0.35),
		Vector2(-hw + 2.5, -hh * 0.25),
	])
	var pts := PackedVector2Array()
	var sh := PackedVector2Array()
	for p: Vector2 in local_pts:
		var wp := p.rotated(rot_rad) + center
		pts.append(wp)
		sh.append(wp + Vector2(1.0, 2.5))
	ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.22 * alpha))
	ci.draw_colored_polygon(pts, Color(tint.r, tint.g, tint.b, tint.a * alpha))
	var hi_a := Vector2(-hw + 2.0, -hh + 1.0).rotated(rot_rad) + center
	var hi_b := Vector2(hw - 2.0, -hh + 1.0).rotated(rot_rad) + center
	ci.draw_line(hi_a, hi_b, Color(1.0, 0.98, 0.90, 0.35 * alpha), 1.0)


# 古典哥特雕花暗金次级按钮（对齐图 1「继续牌局 / 设置」：内凹切角双层金框 + 四角小卷耳 + 左右尖菱饰）
static func draw_gothic_corner_button(ci: CanvasItem, rect: Rect2, font: Font, label: String, font_size: int = 16, alpha: float = 1.0, enabled: bool = true) -> void:
	if alpha <= 0.01:
		return
	var hov := enabled and _button_hover(ci, rect)
	var bg := Color(0.07, 0.065, 0.075, (0.90 if hov else 0.78) * alpha)
	var rim := Color(0.76, 0.63, 0.38, (0.98 if hov else 0.84) * alpha)
	var inner_rim := Color(0.76, 0.63, 0.38, (0.58 if hov else 0.42) * alpha)
	var txt_c := Color(0.95, 0.90, 0.80, (1.0 if enabled else 0.45) * alpha)
	if hov:
		txt_c = Color(DS_GILDED_TEXT.r, DS_GILDED_TEXT.g, DS_GILDED_TEXT.b, alpha)
	var cut := 8.0
	var outer := PackedVector2Array([
		Vector2(rect.position.x + cut, rect.position.y),
		Vector2(rect.end.x - cut, rect.position.y),
		Vector2(rect.end.x, rect.position.y + cut),
		Vector2(rect.end.x, rect.end.y - cut),
		Vector2(rect.end.x - cut, rect.end.y),
		Vector2(rect.position.x + cut, rect.end.y),
		Vector2(rect.position.x, rect.end.y - cut),
		Vector2(rect.position.x, rect.position.y + cut),
	])
	var sh := PackedVector2Array()
	for p: Vector2 in outer:
		sh.append(p + Vector2(0.0, 3.5))
	ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.52 * alpha))
	ci.draw_colored_polygon(outer, bg)
	var closed_outer := PackedVector2Array(outer)
	closed_outer.append(outer[0])
	ci.draw_polyline(closed_outer, rim, 1.65, true)
	# 内层细金框
	var ir := rect.grow(-4.5)
	var icut := 5.5
	var inner := PackedVector2Array([
		Vector2(ir.position.x + icut, ir.position.y),
		Vector2(ir.end.x - icut, ir.position.y),
		Vector2(ir.end.x, ir.position.y + icut),
		Vector2(ir.end.x, ir.end.y - icut),
		Vector2(ir.end.x - icut, ir.end.y),
		Vector2(ir.position.x + icut, ir.end.y),
		Vector2(ir.position.x, ir.end.y - icut),
		Vector2(ir.position.x, ir.position.y + icut),
		Vector2(ir.position.x + icut, ir.position.y),
	])
	ci.draw_polyline(inner, inner_rim, 1.0, true)
	# 四角古典雕花耳点
	for cinfo: Array in [
		[rect.position, 1.0, 1.0],
		[Vector2(rect.end.x, rect.position.y), -1.0, 1.0],
		[rect.end, -1.0, -1.0],
		[Vector2(rect.position.x, rect.end.y), 1.0, -1.0],
	]:
		var cp: Vector2 = cinfo[0]
		var fx: float = float(cinfo[1])
		var fy: float = float(cinfo[2])
		ci.draw_line(cp + Vector2(fx * 2.0, fy * 2.0), cp + Vector2(fx * 9.0, fy * 2.0), rim, 1.25, true)
		ci.draw_line(cp + Vector2(fx * 2.0, fy * 2.0), cp + Vector2(fx * 2.0, fy * 9.0), rim, 1.25, true)
		ci.draw_circle(cp + Vector2(fx * 4.5, fy * 4.5), 2.0, rim)
	# 左右中点对称尖菱饰与上/下中点微金珠
	var cy := rect.get_center().y
	var cx := rect.get_center().x
	for side: float in [-1.0, 1.0]:
		var ex := rect.position.x if side < 0.0 else rect.end.x
		var tip := Vector2(ex + side * 6.5, cy)
		var dp := PackedVector2Array([
			tip,
			Vector2(ex, cy - 5.0),
			Vector2(ex - side * 4.0, cy),
			Vector2(ex, cy + 5.0),
		])
		ci.draw_colored_polygon(dp, bg)
		ci.draw_polyline(PackedVector2Array([dp[0], dp[1], dp[2], dp[3], dp[0]]), rim, 1.25, true)
		ci.draw_circle(Vector2(ex + side * 1.0, cy), 1.4, rim)
	ci.draw_circle(Vector2(cx, rect.position.y), 1.8, rim)
	ci.draw_circle(Vector2(cx, rect.end.y), 1.8, rim)
	draw_text_fit(ci, font, rect.get_center() + Vector2(0.0, 0.5), label, rect.size.x - 24.0, font_size, txt_c, 12, 0.9)


# 古铜羊皮卷草雕花铭牌（对齐图 1 标题页副标 ARCANA ZERO · 塔罗×肉鸽塔防）
static func draw_gothic_scroll_plaque(ci: CanvasItem, rect: Rect2, font: Font, label: String, font_size: int = 16, alpha: float = 1.0) -> void:
	if alpha <= 0.01:
		return
	var cy := rect.get_center().y
	var gold_rim := Color(0.82, 0.69, 0.42, 0.92 * alpha)
	var gold_dim := Color(0.54, 0.42, 0.22, 0.80 * alpha)
	var dark_rim := Color(0.18, 0.13, 0.08, 0.94 * alpha)
	# 左右精致古典卷草雕花尖翼
	var wing := 30.0
	for side: float in [-1.0, 1.0]:
		var ex := rect.position.x if side < 0.0 else rect.end.x
		# 主翼底板
		var wp := PackedVector2Array([
			Vector2(ex + side * wing, cy),
			Vector2(ex + side * (wing * 0.48), cy - 9.5),
			Vector2(ex - side * 2.0, rect.position.y + 5.0),
			Vector2(ex - side * 2.0, rect.end.y - 5.0),
			Vector2(ex + side * (wing * 0.48), cy + 9.5),
		])
		var wp_sh := PackedVector2Array()
		for p: Vector2 in wp:
			wp_sh.append(p + Vector2(0.0, 3.5))
		ci.draw_colored_polygon(wp_sh, Color(0.0, 0.0, 0.0, 0.46 * alpha))
		ci.draw_colored_polygon(wp, Color(0.46, 0.37, 0.22, 0.96 * alpha))
		var wp_closed := PackedVector2Array(wp)
		wp_closed.append(wp[0])
		ci.draw_polyline(wp_closed, gold_rim, 1.45, true)
		# 上下对称小卷须耳饰
		for vy: float in [-1.0, 1.0]:
			var ear_c := Vector2(ex + side * 10.0, cy + vy * 12.5)
			ci.draw_arc(ear_c, 6.2, 0.0, TAU, 14, gold_rim, 1.5, true)
			ci.draw_circle(ear_c, 2.2, Color(0.16, 0.12, 0.08, 0.90 * alpha))
			ci.draw_arc(Vector2(ex + side * 19.0, cy + vy * 7.5), 4.0, 0.0, TAU, 10, gold_dim, 1.2, true)
		# 中央镂空菱形眼与尖端金珠
		draw_diamond(ci, Vector2(ex + side * 11.0, cy), 4.4, Color(0.14, 0.10, 0.06, 0.92 * alpha))
		ci.draw_circle(Vector2(ex + side * 11.0, cy), 2.0, gold_rim)
		ci.draw_circle(Vector2(ex + side * (wing + 2.0), cy), 2.4, gold_rim)
	# 牌匾主体圆角切角轮廓与暖古铜金属渐变
	var rcut := 9.0
	var body := PackedVector2Array([
		Vector2(rect.position.x + rcut, rect.position.y),
		Vector2(rect.end.x - rcut, rect.position.y),
		Vector2(rect.end.x, rect.position.y + rcut),
		Vector2(rect.end.x, rect.end.y - rcut),
		Vector2(rect.end.x - rcut, rect.end.y),
		Vector2(rect.position.x + rcut, rect.end.y),
		Vector2(rect.position.x, rect.end.y - rcut),
		Vector2(rect.position.x, rect.position.y + rcut),
	])
	var body_sh := PackedVector2Array()
	for p: Vector2 in body:
		body_sh.append(p + Vector2(0.0, 4.5))
	ci.draw_colored_polygon(body_sh, Color(0.0, 0.0, 0.0, 0.56 * alpha))
	var top_c := Color(0.75, 0.65, 0.45, 0.98 * alpha)
	var mid_c := Color(0.68, 0.57, 0.38, 0.98 * alpha)
	var bot_c := Color(0.49, 0.40, 0.24, 0.98 * alpha)
	ci.draw_polygon(
		body,
		PackedColorArray([top_c, top_c, mid_c, bot_c, bot_c, bot_c, mid_c, top_c])
	)
	# 顶部高光柔带
	ci.draw_line(Vector2(rect.position.x + rcut + 2.0, rect.position.y + 2.2), Vector2(rect.end.x - rcut - 2.0, rect.position.y + 2.2), Color(0.98, 0.90, 0.68, 0.46 * alpha), 1.6, true)
	var body_closed := PackedVector2Array(body)
	body_closed.append(body[0])
	ci.draw_polyline(body_closed, dark_rim, 2.2, true)
	# 内层鎏金细框
	var ir := rect.grow(-3.5)
	var ircut := 6.0
	var inner_b := PackedVector2Array([
		Vector2(ir.position.x + ircut, ir.position.y),
		Vector2(ir.end.x - ircut, ir.position.y),
		Vector2(ir.end.x, ir.position.y + ircut),
		Vector2(ir.end.x, ir.end.y - ircut),
		Vector2(ir.end.x - ircut, ir.end.y),
		Vector2(ir.position.x + ircut, ir.end.y),
		Vector2(ir.position.x, ir.end.y - ircut),
		Vector2(ir.position.x, ir.position.y + ircut),
		Vector2(ir.position.x + ircut, ir.position.y),
	])
	ci.draw_polyline(inner_b, Color(0.94, 0.84, 0.56, 0.68 * alpha), 1.1, true)
	# 牌匾左右内侧暗金铆钉
	ci.draw_circle(Vector2(rect.position.x + 11.0, cy), 2.1, dark_rim)
	ci.draw_circle(Vector2(rect.end.x - 11.0, cy), 2.1, dark_rim)
	var plaque_font := font_display_bold()
	if plaque_font == null:
		plaque_font = font
	draw_text_heavy_fit(ci, plaque_font, rect.get_center() + Vector2(0.0, 0.5), label, rect.size.x - 32.0, font_size, Color(0.10, 0.07, 0.04, alpha), 12, 0.0)


# 完整闭合圆角半透明描边胶囊（无拼接色差，用于主据点顶部资源栏）
static func draw_bordered_pill(ci: CanvasItem, rect: Rect2, bg_col: Color, rim_col: Color, rim_w: float = 1.2, alpha: float = 1.0) -> void:
	var a := clampf(alpha, 0.0, 1.0)
	if a <= 0.01 or minf(rect.size.x, rect.size.y) <= 2.0:
		return
	var r := rect.size.y * 0.5
	var pts := PackedVector2Array()
	var seg := 12
	var c_right := Vector2(rect.end.x - r, rect.get_center().y)
	var c_left := Vector2(rect.position.x + r, rect.get_center().y)
	for k in range(seg + 1):
		var ang := lerpf(-PI * 0.5, PI * 0.5, float(k) / float(seg))
		pts.append(c_right + Vector2(cos(ang), sin(ang)) * r)
	for k in range(seg + 1):
		var ang := lerpf(PI * 0.5, PI * 1.5, float(k) / float(seg))
		pts.append(c_left + Vector2(cos(ang), sin(ang)) * r)
	ci.draw_colored_polygon(pts, Color(bg_col.r, bg_col.g, bg_col.b, bg_col.a * a))
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	ci.draw_polyline(closed, Color(rim_col.r, rim_col.g, rim_col.b, rim_col.a * a), rim_w, true)


# 屏边斜切深曜石暗金小牌（用于 Boss 押注底部「首领情报 / 筹码说明」）
static func draw_side_bevel_tab(ci: CanvasItem, rect: Rect2, is_left: bool, font: Font, label: String, font_size: int = 15, alpha: float = 1.0) -> void:
	if alpha <= 0.01:
		return
	var cut := 20.0
	var pts: PackedVector2Array
	if is_left:
		pts = PackedVector2Array([
			Vector2(rect.position.x, rect.position.y),
			Vector2(rect.end.x - cut, rect.position.y),
			Vector2(rect.end.x, rect.end.y),
			Vector2(rect.position.x, rect.end.y),
		])
	else:
		pts = PackedVector2Array([
			Vector2(rect.position.x + cut, rect.position.y),
			Vector2(rect.end.x, rect.position.y),
			Vector2(rect.end.x, rect.end.y),
			Vector2(rect.position.x, rect.end.y),
		])
	var sh := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(0.0, 3.0))
	ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.48 * alpha))
	ci.draw_colored_polygon(pts, Color(DS_OBSIDIAN.r, DS_OBSIDIAN.g, DS_OBSIDIAN.b, 0.90 * alpha))
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	ci.draw_polyline(closed, Color(DS_GILDED.r, DS_GILDED.g, DS_GILDED.b, 0.72 * alpha), 1.5, true)
	var inner_pad := 4.0
	var in_pts: PackedVector2Array
	if is_left:
		in_pts = PackedVector2Array([
			Vector2(rect.position.x, rect.position.y + inner_pad),
			Vector2(rect.end.x - cut - inner_pad * 0.6, rect.position.y + inner_pad),
			Vector2(rect.end.x - inner_pad * 1.1, rect.end.y - inner_pad),
			Vector2(rect.position.x, rect.end.y - inner_pad),
		])
	else:
		in_pts = PackedVector2Array([
			Vector2(rect.position.x + cut + inner_pad * 0.6, rect.position.y + inner_pad),
			Vector2(rect.end.x, rect.position.y + inner_pad),
			Vector2(rect.end.x, rect.end.y - inner_pad),
			Vector2(rect.position.x + inner_pad * 1.1, rect.end.y - inner_pad),
		])
	ci.draw_polyline(in_pts, Color(DS_GILDED.r, DS_GILDED.g, DS_GILDED.b, 0.34 * alpha), 1.0, true)
	var tab_font := font_display_bold()
	if tab_font == null:
		tab_font = font
	var tx := rect.get_center().x + (-cut * 0.18 if is_left else cut * 0.18)
	draw_text_fit(ci, tab_font, Vector2(tx, rect.get_center().y), label, rect.size.x - 24.0, font_size, Color(DS_INK_LIGHT.r, DS_INK_LIGHT.g, DS_INK_LIGHT.b, 0.96 * alpha), 11, 0.6)


# 反色错落 Zine 勒索信拼贴主标题（单字独立撕裂字块 + 黑白反色 + 微微倾角）
static func draw_zine_ransom_title(ci: CanvasItem, center: Vector2, chars: Array, font_size: int, step_x: float, seed_base: int, invert_mask: Array = [], alpha: float = 1.0, tilt_amp: float = 0.085, jitter_y: float = 5.0, bold_extra: float = 0.0) -> void:
	if chars.is_empty() or alpha <= 0.01:
		return
	var title_font := font_display_black()
	var n := chars.size()
	var start_x := center.x - float(n - 1) * step_x * 0.5
	var bw := step_x * 0.96
	var bh := float(font_size) * 1.24
	for i in range(n):
		var ch := str(chars[i])
		var inv := (i < invert_mask.size() and bool(invert_mask[i]))
		var tilt := sin(float(i * 17 + seed_base) * 1.43) * tilt_amp
		if n == 4 and tilt_amp > 0.10:
			var alt_dir := -1.0 if (i % 2 == 0) else 1.0
			tilt = alt_dir * (0.68 + 0.32 * absf(sin(float(i * 19 + seed_base) * 1.27))) * tilt_amp
		var dy := cos(float(i * 13 + seed_base * 3) * 1.71) * jitter_y
		var pos := Vector2(start_x + float(i) * step_x, center.y + dy)
		var fill := Color(0.08, 0.075, 0.078, 0.98) if inv else Color(0.93, 0.89, 0.80, 0.98)
		var rim := Color(0.86, 0.72, 0.44, 0.42) if inv else Color(0.42, 0.34, 0.22, 0.56)
		var ink := Color(0.96, 0.93, 0.86, alpha) if inv else Color(0.07, 0.055, 0.045, alpha)
		var local_r := Rect2(-bw * 0.5, -bh * 0.5, bw, bh)
		ci.draw_set_transform(pos, tilt, Vector2.ONE)
		draw_torn_paper_rect(ci, local_r, fill, rim, seed_base + i * 29, 2.8, Vector2(2.5, 4.5), alpha, false)
		if title_font != null:
			if bold_extra > 0.01:
				draw_text_heavy(ci, title_font, Vector2(bold_extra, 1.0), ch, font_size, ink, 0.0)
				draw_text_heavy(ci, title_font, Vector2(-bold_extra, 1.0), ch, font_size, ink, 0.0)
				draw_text_heavy(ci, title_font, Vector2(0.0, 1.0 + bold_extra), ch, font_size, ink, 0.0)
				draw_text_heavy(ci, title_font, Vector2(0.0, 1.0 - bold_extra), ch, font_size, ink, 0.0)
			draw_text_heavy(ci, title_font, Vector2(0.0, 1.0), ch, font_size, ink, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# 银色金属别针/回形针点缀（强化 Zine 撕纸拼贴手工感）
static func draw_safety_pin(ci: CanvasItem, center: Vector2, rot_rad: float = -0.65, scale_val: float = 1.0, alpha: float = 0.88) -> void:
	if alpha <= 0.01:
		return
	var s := scale_val
	ci.draw_set_transform(center, rot_rad, Vector2.ONE)
	var sh_col := Color(0.0, 0.0, 0.0, 0.42 * alpha)
	var wire := Color(0.76, 0.78, 0.80, alpha)
	var hi := Color(0.95, 0.97, 0.99, 0.90 * alpha)
	ci.draw_line(Vector2(-18.0 * s, -4.0 * s) + Vector2(1.5, 2.5), Vector2(16.0 * s, -4.0 * s) + Vector2(1.5, 2.5), sh_col, 2.6 * s, true)
	ci.draw_line(Vector2(-18.0 * s, 4.0 * s) + Vector2(1.5, 2.5), Vector2(16.0 * s, 4.0 * s) + Vector2(1.5, 2.5), sh_col, 2.6 * s, true)
	ci.draw_line(Vector2(-16.0 * s, -4.0 * s), Vector2(16.0 * s, -4.0 * s), wire, 2.2 * s, true)
	ci.draw_line(Vector2(-16.0 * s, 4.0 * s), Vector2(16.0 * s, 4.0 * s), wire, 2.0 * s, true)
	ci.draw_arc(Vector2(-16.0 * s, 0.0), 4.2 * s, PI * 0.5, PI * 1.5, 10, wire, 2.1 * s, true)
	ci.draw_arc(Vector2(16.0 * s, 0.0), 4.6 * s, -PI * 0.5, PI * 0.5, 10, wire, 2.4 * s, true)
	ci.draw_line(Vector2(-12.0 * s, -4.4 * s), Vector2(10.0 * s, -4.4 * s), hi, 1.0 * s, true)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _cubic_bezier_pts(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, steps: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var it := 1.0 - t
		var p := p0 * (it * it * it) + p1 * (3.0 * it * it * t) + p2 * (3.0 * it * t * t) + p3 * (t * t * t)
		pts.append(p)
	return pts


# 屏幕底角古典欧式鎏金卷草蔓藤角饰（对齐图 1 底角精致卷草花纹）
static func draw_gothic_corner_flourish(ci: CanvasItem, corner: Vector2, flip_x: float = 1.0, flip_y: float = -1.0, alpha: float = 0.72) -> void:
	if alpha <= 0.01:
		return
	var col := Color(0.78, 0.65, 0.39, alpha)
	var hi := Color(0.92, 0.80, 0.52, alpha * 0.85)
	var sub := Color(0.72, 0.58, 0.34, alpha * 0.58)
	var pt := func(x: float, y: float) -> Vector2:
		return corner + Vector2(flip_x * x, flip_y * y)
	# 外角L形主枝与内副细线（精致贴边，不遮挡上方次级按钮）
	var hx: Vector2 = pt.call(84.0, 0.0)
	var vy: Vector2 = pt.call(0.0, 62.0)
	ci.draw_line(corner, hx, col, 1.45, true)
	ci.draw_line(corner, vy, col, 1.45, true)
	ci.draw_line(pt.call(4.5, 4.5), pt.call(58.0, 4.5), sub, 0.95, true)
	ci.draw_line(pt.call(4.5, 4.5), pt.call(4.5, 44.0), sub, 0.95, true)
	# 水平主卷草 S 弯蔓藤
	var h_vine := _cubic_bezier_pts(pt.call(9.0, 9.0), pt.call(32.0, 5.0), pt.call(46.0, 20.0), pt.call(66.0, 9.0), 16)
	ci.draw_polyline(h_vine, col, 1.4, true)
	var h_curl := _cubic_bezier_pts(pt.call(66.0, 9.0), pt.call(74.0, 4.0), pt.call(72.0, 15.0), pt.call(62.0, 14.0), 12)
	ci.draw_polyline(h_curl, hi, 1.2, true)
	# 垂直主卷草 S 弯蔓藤
	var v_vine := _cubic_bezier_pts(pt.call(9.0, 9.0), pt.call(5.0, 26.0), pt.call(19.0, 38.0), pt.call(9.0, 50.0), 16)
	ci.draw_polyline(v_vine, col, 1.4, true)
	var v_curl := _cubic_bezier_pts(pt.call(9.0, 50.0), pt.call(4.0, 57.0), pt.call(15.0, 55.0), pt.call(13.0, 47.0), 12)
	ci.draw_polyline(v_curl, hi, 1.2, true)
	# 角落斜向卷草螺旋主花
	var diag_vine := _cubic_bezier_pts(pt.call(7.0, 7.0), pt.call(18.0, 12.0), pt.call(28.0, 21.0), pt.call(23.0, 29.0), 14)
	ci.draw_polyline(diag_vine, hi, 1.35, true)
	var diag_curl := _cubic_bezier_pts(pt.call(23.0, 29.0), pt.call(18.0, 34.0), pt.call(12.0, 27.0), pt.call(18.0, 21.0), 12)
	ci.draw_polyline(diag_curl, col, 1.15, true)
	# 辅助小卷须与花蕊点珠
	var sub_h := _cubic_bezier_pts(pt.call(28.0, 10.0), pt.call(38.0, 18.0), pt.call(49.0, 21.0), pt.call(46.0, 13.0), 12)
	ci.draw_polyline(sub_h, sub, 1.1, true)
	var sub_v := _cubic_bezier_pts(pt.call(10.0, 25.0), pt.call(18.0, 31.0), pt.call(21.0, 40.0), pt.call(13.0, 37.0), 12)
	ci.draw_polyline(sub_v, sub, 1.1, true)
	draw_diamond(ci, pt.call(10.0, 10.0), 3.8, hi)
	ci.draw_circle(hx, 2.0, col)
	ci.draw_circle(vy, 2.0, col)
	ci.draw_circle(pt.call(38.0, 11.0), 1.5, hi)
	ci.draw_circle(pt.call(11.0, 32.0), 1.5, hi)
	ci.draw_circle(pt.call(76.0, 4.5), 1.4, sub)
	ci.draw_circle(pt.call(4.5, 56.0), 1.4, sub)


static func draw_kinetic_stamp(ci: CanvasItem, font: Font, center: Vector2, text: String, font_size: int = 20, bg_col: Color = Color(0.78, 0.22, 0.20, 0.96), txt_col: Color = Color(0.98, 0.94, 0.86, 1.0), tilt_rad: float = -0.07, alpha: float = 1.0) -> void:
	var tw := maxf(88.0, float(text.length()) * float(font_size) * 0.88 + 34.0)
	var th := float(font_size) + 18.0
	var local_r := Rect2(-tw * 0.5, -th * 0.5, tw, th)
	var poly := _torn_paper_poly(local_r, text.length() * 19 + 5, 3.2)
	ci.draw_set_transform(center, tilt_rad, Vector2.ONE)
	var sh := PackedVector2Array()
	for p in poly:
		sh.append(p + Vector2(2.0, 4.0))
	ci.draw_colored_polygon(sh, Color(0.0, 0.0, 0.0, 0.52 * alpha))
	ci.draw_colored_polygon(poly, Color(bg_col.r, bg_col.g, bg_col.b, bg_col.a * alpha))
	var closed := PackedVector2Array(poly)
	closed.append(poly[0])
	ci.draw_polyline(closed, Color(0.95, 0.84, 0.62, 0.82 * alpha), 1.5, true)
	draw_text_outlined(ci, font, Vector2.ZERO, text, font_size, Color(txt_col.r, txt_col.g, txt_col.b, alpha), Color(0.05, 0.02, 0.02, 0.88 * alpha), 1.4)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_smoke_whisper(ci: CanvasItem, font: Font, center: Vector2, text: String, font_size: int = 17, alpha: float = 1.0, max_width: float = 560.0) -> void:
	if text == "" or alpha <= 0.01:
		return
	var band_w := minf(max_width + 64.0, 660.0)
	var band_h := float(font_size) * 2.15
	_fade_band(ci, center, band_w, band_h, Color(0.02, 0.016, 0.014, 0.56 * alpha))
	draw_fade_rule(ci, Vector2(center.x, center.y - band_h * 0.44), band_w * 0.66, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34 * alpha))
	draw_fade_rule(ci, Vector2(center.x, center.y + band_h * 0.44), band_w * 0.66, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34 * alpha))
	draw_text_fit(ci, font, center, text, max_width, font_size, Color(0.95, 0.88, 0.72, 0.94 * alpha), 12, 1.2)


# 冒险页沿用同一条黄铜分隔线和左侧返回区，右侧留给线索、战力或出战方案。
static func draw_round_tool(ci: CanvasItem, rect: Rect2, kind: String, active: bool = false) -> void:
	var center := rect.get_center()
	ci.draw_circle(center, 27.0, Color("130f11", 0.95))
	ci.draw_arc(center, 26.0, 0.0, TAU, 36, Color(DS_GILDED, 0.88), 1.8, true)
	ci.draw_arc(center, 22.5, 0.0, TAU, 32, Color(DS_GILDED, 0.32), 1.0, true)
	draw_tool_icon(ci, rect, kind, active)

static func draw_page_rule(ci: CanvasItem, y: float) -> void:
	for x in [42.0, 378.0]:
		ci.draw_line(Vector2(x, y), Vector2(x + 300.0, y), Color("a58450", 0.72), 1.3, true)
	draw_diamond(ci, Vector2(360, y), 5.5, DS_GILDED_TEXT)

static func draw_page_back(ci: CanvasItem, font: Font, cy: float, label: String, pressed: bool) -> Rect2:
	var area := Rect2(24, cy - 41, 166, 82)
	var color := Color("ffe4a8") if pressed else Color("edd8b2")
	var c := Vector2(52.0 if pressed else 55.0, cy)
	ci.draw_polyline(PackedVector2Array([c + Vector2(6, -10), c + Vector2(-4, 0), c + Vector2(6, 10)]), color, 3.0, true)
	draw_text_fit(ci, font, c + Vector2(18 + label.length() * 11.5, 0), label, 112, 23, color, 20, 0.9)
	return area

static func hub_nav_slot_rect(idx: int, view_w: float, bottom_y: float) -> Rect2:
	# 尖拱只作装饰，五个热区等宽相邻，不侵入上方的“再开新局”和牌典翻页区。
	var slot_w := view_w / 5.0
	return Rect2(slot_w * float(idx), bottom_y - DS_NAV_BAR_H, slot_w, DS_NAV_BAR_H)


static func _draw_hub_nav_icon(ci: CanvasItem, idx: int, c: Vector2, col: Color, is_act: bool = false) -> void:
	const ICON_PATHS: Array[String] = [
		"res://assets/ui/ui_nav_icon_vault.png",
		"res://assets/ui/ui_nav_icon_codex.png",
		"res://assets/ui/ui_nav_icon_battle.png",
		"res://assets/ui/ui_nav_icon_race.png",
		"res://assets/ui/ui_nav_icon_chronicle.png",
	]
	if idx >= 0 and idx < ICON_PATHS.size():
		var icon_tex := get_tex(ICON_PATHS[idx])
		if icon_tex != null:
			var sz := 52.0 if is_act else 46.0
			var dst := Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz)
			var sh_dst := Rect2(dst.position + Vector2(0.0, 2.5), dst.size)
			ci.draw_texture_rect(icon_tex, sh_dst, false, Color(0.0, 0.0, 0.0, 0.55))
			var tint := Color(1.22, 1.14, 0.98, 1.0) if is_act else Color(0.84, 0.79, 0.72, 0.92)
			ci.draw_texture_rect(icon_tex, dst, false, tint)
			return
	match idx:
		0: # 密藏：暗金保险匣
			var r := Rect2(c.x - 13.0, c.y - 12.0, 26.0, 24.0)
			ci.draw_rect(r, col, false, 1.8)
			ci.draw_circle(c, 5.5, Color(col.r, col.g, col.b, 0.25))
			ci.draw_arc(c, 5.5, 0.0, TAU, 16, col, 1.6)
			ci.draw_circle(c, 2.0, col)
		1: # 牌典：精装塔罗典籍
			var b := Rect2(c.x - 11.0, c.y - 13.0, 22.0, 26.0)
			ci.draw_rect(b, col, false, 1.8)
			ci.draw_line(Vector2(b.position.x + 5.0, b.position.y), Vector2(b.position.x + 5.0, b.end.y), col, 1.4)
			draw_diamond(ci, c + Vector2(2.0, 0.0), 4.2, col)
		2: # 牌局：烛火祭坛牌桌
			ci.draw_rect(Rect2(c.x - 16.0, c.y - 6.0, 32.0, 6.0), col, true)
			ci.draw_line(Vector2(c.x - 12.0, c.y), Vector2(c.x - 12.0, c.y + 12.0), col, 2.2)
			ci.draw_line(Vector2(c.x + 12.0, c.y), Vector2(c.x + 12.0, c.y + 12.0), col, 2.2)
			ci.draw_rect(Rect2(c.x - 6.0, c.y - 13.0, 12.0, 5.0), col, false, 1.4)
		3: # 竞速：星轨秒表
			ci.draw_arc(c + Vector2(0.0, 2.0), 11.5, 0.0, TAU, 24, col, 1.8)
			ci.draw_line(c + Vector2(0.0, 2.0), c + Vector2(5.5, -3.5), col, 1.8)
			ci.draw_line(c + Vector2(-4.0, -12.5), c + Vector2(4.0, -12.5), col, 2.0)
			ci.draw_line(c + Vector2(-18.0, -1.0), c + Vector2(-14.0, -1.0), col, 1.4)
			ci.draw_line(c + Vector2(-17.0, 4.0), c + Vector2(-13.5, 4.0), col, 1.4)
		_: # 残章：撕裂羊皮书页
			var pts := PackedVector2Array([c + Vector2(-10, -13), c + Vector2(8, -13), c + Vector2(11, -7), c + Vector2(11, 13), c + Vector2(-10, 13), c + Vector2(-10, -13)])
			ci.draw_polyline(pts, col, 1.8, true)
			ci.draw_line(c + Vector2(-5, -4), c + Vector2(5, -4), col, 1.4)
			ci.draw_line(c + Vector2(-5, 2), c + Vector2(4, 2), col, 1.4)
			ci.draw_line(c + Vector2(-5, 7), c + Vector2(2, 7), col, 1.4)


# 立体古铜浮雕蜡封圆章（直接挂载 ui_bronze_wax_medallion.png，彻底移除矢量八边形）
static func draw_bronze_wax_medallion(ci: CanvasItem, center: Vector2, radius: float, alpha: float = 1.0) -> void:
	if alpha <= 0.01 or radius <= 4.0:
		return
	var glow_tex := VfxTextures.soft_glow()
	if glow_tex != null:
		var sh_s := radius * 2.55
		ci.draw_texture_rect(glow_tex, Rect2(center.x - sh_s * 0.5 + 1.0, center.y - sh_s * 0.5 + 6.0, sh_s, sh_s), false, Color(0.0, 0.0, 0.0, 0.62 * alpha))
	var medal_tex := get_tex("res://assets/ui/ui_bronze_wax_medallion.png")
	if medal_tex != null:
		var d := radius * 2.26
		ci.draw_texture_rect(medal_tex, Rect2(center.x - d * 0.5, center.y - d * 0.5, d, d), false, Color(1.0, 1.0, 1.0, alpha))


static func draw_hub_nav_bar(ci: CanvasItem, font: Font, active_idx: int, view_w: float, bottom_y: float, anim_t: float, badges: Array = [], screen_bottom_y: float = -1.0) -> void:
	var bar_h := DS_NAV_BAR_H
	var bar_y := bottom_y - bar_h
	var phys_bottom := maxf(bottom_y, screen_bottom_y) if screen_bottom_y > 0.0 else bottom_y
	var slot_w := view_w / 5.0
	var tex_normal := get_tex("res://assets/ui/ui_nav_tab_normal.png")
	var tex_selected := get_tex("res://assets/ui/ui_nav_tab_selected.png")
	var glow_tex := VfxTextures.soft_glow()

	# 底座只承托导航，手势区露出同一幅场景的下沿。
	var base := Color(0.035, 0.030, 0.028, 0.88)
	ci.draw_rect(Rect2(0, bar_y + 4.0, view_w, bar_h - 4.0), base)
	draw_vertical_fade(ci, Rect2(0, bottom_y, view_w, phys_bottom - bottom_y), base, Color(base, 0.08))
	# 参考图标志性顶部撕纸骨白粗边 + 暗金装订线
	ci.draw_line(Vector2(-16.0, bar_y + 2.0), Vector2(view_w + 16.0, bar_y + 2.0), Color(0.90, 0.86, 0.78, 0.88), 4.0, true)
	ci.draw_line(Vector2(-16.0, bar_y + 5.0), Vector2(view_w + 16.0, bar_y + 5.0), Color(0.05, 0.04, 0.035, 0.95), 2.0, true)

	var labels: Array[String] = ["密藏", "牌典", "牌局", "竞速", "残章"]
	# 先绘 4 个未选中槽位，再绘 1 个选中槽位（确保选中态哥特金顶与外溢金光浮在顶层）
	var draw_order: Array[int] = []
	for i in range(5):
		if i != active_idx:
			draw_order.append(i)
	if active_idx >= 0 and active_idx < 5:
		draw_order.append(active_idx)

	for i in draw_order:
		var is_act := (i == active_idx)
		var x0 := slot_w * float(i)
		var cx := x0 + slot_w * 0.5

		if is_act:
			if tex_selected != null:
				# 按实体 opaque_bbox=(76,49,733,1022) / 833x1071 精准对齐相邻槽宽，并向上突出约 12px
				var sel_w := (slot_w + 10.0) / 0.789
				var sel_h := (bar_h + 16.0) / 0.908
				var sel_x := cx - sel_w * 0.4856
				var sel_y := (bottom_y + 4.0) - sel_h * (1022.0 / 1071.0)
				ci.draw_texture_rect(tex_selected, Rect2(sel_x, sel_y, sel_w, sel_h), false, Color.WHITE)
		else:
			if tex_normal != null:
				ci.draw_texture_rect(tex_normal, Rect2(x0 - 1.0, bar_y - 10.0, slot_w + 2.0, bar_h + 14.0), false, Color(0.95, 0.93, 0.89, 1.0))

		# 选中态微浮 ±2.0px + 金色光晕柔和呼吸（纯 GPU 贴图混合）
		var float_dy := -2.0 * sin(anim_t * 2.4) if is_act else 0.0
		var icon_y := bar_y + (35.0 if is_act else 39.0) + float_dy
		var text_y := bar_y + 85.0
		if is_act and glow_tex != null:
			var glow_a := 0.28 + 0.14 * sin(anim_t * 2.2)
			var gsz := 92.0 + 8.0 * sin(anim_t * 2.2)
			ci.draw_texture_rect(glow_tex, Rect2(cx - gsz * 0.5, icon_y - gsz * 0.5, gsz, gsz), false, Color(1.0, 0.84, 0.36, glow_a))
		var g_col := Color(1.0, 0.93, 0.66, 1.0) if is_act else Color(0.82, 0.70, 0.48, 0.92)
		var t_col := Color(1.0, 0.94, 0.66, 1.0) if is_act else Color(0.90, 0.85, 0.74, 0.98)
		_draw_hub_nav_icon(ci, i, Vector2(cx, icon_y), g_col, is_act)
		var nav_font := font_display_black() if is_act else font_display_bold()
		if nav_font == null:
			nav_font = font
		# 统一五个文字基线，图标保留轻微浮动
		draw_text_outlined(ci, nav_font, Vector2(cx, text_y), labels[i], 25 if is_act else 23, t_col, Color(0.025, 0.018, 0.012, 0.99), 2.6 if is_act else 2.2)
		if is_act:
			# 以绯红菱钉和短金线收尾
			var mark := Vector2(cx, bottom_y - 13.0)
			draw_fade_rule(ci, mark, 80.0, DS_GILDED_TEXT)
			draw_diamond(ci, mark, 6.5, DS_GILDED_TEXT)
			draw_diamond(ci, mark, 4.0, DS_WAX_BRIGHT)

		if i < badges.size() and str(badges[i]) != "":
			var b_pos := Vector2(cx + 26.0, bar_y + (16.0 if is_act else 22.0))
			var seal_tex := get_tex("res://assets/ui/ui_wax_seal_crimson.png")
			if seal_tex != null:
				ci.draw_texture_rect(seal_tex, Rect2(b_pos.x - 11.0, b_pos.y - 11.0, 22.0, 22.0), false, Color.WHITE)
			else:
				ci.draw_circle(b_pos, 7.5, DS_WAX_BRIGHT)
			ci.draw_arc(b_pos, 7.5, 0.0, TAU, 16, DS_GILDED_TEXT, 1.2)

# ── 第一批交互与动效只读绘制辅助（贴地预览环 / 拒绝短条纹 / 按钮按压外框）──────────

## 贴地透视四段 58° 预览环（r=34–42 px，线宽 2 px）：
## - valid=true：补齐实环感 + 上下菱钉；valid=false：仅断弧 + 短横
static func draw_ground_preview_ring(ci: CanvasItem, center: Vector2, radius: float, col: Color, valid: bool, anim_t: float, perspective_y: float = 0.72, alpha: float = 1.0) -> void:
	if ci == null or alpha <= 0.01:
		return
	var r := clampf(radius, 34.0, 42.0)
	var span := deg_to_rad(58.0)
	var rot := anim_t * 0.45 if valid else 0.0
	var line_col := Color(col.r, col.g, col.b, (0.92 if valid else 0.72) * alpha)
	# 4 段 58° 透视压扁弧
	for k in range(4):
		var a0 := rot + float(k) * (PI * 0.5) - span * 0.5
		var pts := PackedVector2Array()
		for s in range(9):
			var a := a0 + span * (float(s) / 8.0)
			pts.append(center + Vector2(cos(a) * r, sin(a) * r * perspective_y))
		ci.draw_polyline(pts, line_col, 2.0, true)
	if valid:
		# 可用态：内层轻实环 + 上下菱钉
		var ring_pts := PackedVector2Array()
		for k in range(29):
			var a := float(k) * TAU / 28.0
			ring_pts.append(center + Vector2(cos(a) * (r - 3.5), sin(a) * (r - 3.5) * perspective_y))
		ci.draw_polyline(ring_pts, Color(col.r, col.g, col.b, 0.34 * alpha), 1.2, true)
		draw_diamond(ci, center + Vector2(0.0, -r * perspective_y), 4.2, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.94 * alpha))
		draw_diamond(ci, center + Vector2(0.0, r * perspective_y), 4.2, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.94 * alpha))
	else:
		# 不可用态：中心两道短横阻滞标记
		var bar_c := Color(DS_WAX_BRIGHT.r, DS_WAX_BRIGHT.g, DS_WAX_BRIGHT.b, 0.88 * alpha)
		ci.draw_line(center + Vector2(-11.0, -4.0), center + Vector2(11.0, -4.0), bar_c, 2.0, true)
		ci.draw_line(center + Vector2(-11.0, 4.0), center + Vector2(11.0, 4.0), bar_c, 2.0, true)

## 拒绝阻滞双短条纹（0–120 ms 内收 3 px），先单色清晰轮廓再配原因胶囊
static func draw_reject_bars(ci: CanvasItem, center: Vector2, half_w: float, elapsed_sec: float, col: Color = DS_WAX_BRIGHT, alpha: float = 1.0) -> void:
	if ci == null or alpha <= 0.01:
		return
	var u := clampf(elapsed_sec / 0.12, 0.0, 1.0)
	var squeeze := 3.0 * (1.0 - (1.0 - u) * (1.0 - u))
	var bar_len := clampf(half_w * 0.42, 18.0, 36.0)
	var left_x := center.x - half_w + squeeze
	var right_x := center.x + half_w - squeeze
	var c_main := Color(col.r, col.g, col.b, 0.92 * alpha)
	var c_ink := Color(0.04, 0.02, 0.02, 0.72 * alpha)
	for dy in [-5.0, 5.0]:
		ci.draw_line(Vector2(left_x, center.y + dy + 1.0), Vector2(left_x + bar_len, center.y + dy + 1.0), c_ink, 3.2, true)
		ci.draw_line(Vector2(left_x, center.y + dy), Vector2(left_x + bar_len, center.y + dy), c_main, 2.2, true)
		ci.draw_line(Vector2(right_x - bar_len, center.y + dy + 1.0), Vector2(right_x, center.y + dy + 1.0), c_ink, 3.2, true)
		ci.draw_line(Vector2(right_x - bar_len, center.y + dy), Vector2(right_x, center.y + dy), c_main, 2.2, true)


