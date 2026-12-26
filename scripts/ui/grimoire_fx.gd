class_name GrimoireFx
extends RefCounted

## 商业级「古籍书本 × 塔罗卡牌」华丽动效引擎
## 负责：
## 1) 古籍装帧（书页厚度叠边、立体书脊、微风飘动书签丝带、黄铜护角）
## 2) 3D 曲面立体翻页动画 + 沿折缝迸发金箔碎页粒子
## 3) 拖拽卡牌流光丝带残影 + 落格双层旋转炼金召唤阵
## 4) 术法释放巨型十二宫浑天仪法阵 + 契约流派光环
## 5) 3D 陀螺仪鉴赏分层景深星尘与切星爆光

var _rng := RandomNumberGenerator.new()

# 古籍 3D 翻页状态
var page_flip_t: float = 1.0
var page_flip_dur: float = 0.46
var page_flip_dir: int = 1
var page_flip_rect := Rect2()
var page_flip_accent: Color = CardData.COL_GOLD_BRIGHT
var page_flip_mid_fired: bool = true

# 飘浮书页金箔 & 通用卡牌星尘粒子
var dust: Array[Dictionary] = []
# 拖牌光轨节点
var drag_trail: Array[Dictionary] = []
# 术法浑天仪爆发阵
var spell_rituals: Array[Dictionary] = []
# 3D 鉴赏切星爆光冲击
var star_burst_t: float = 0.0
var star_burst_col: Color = CardData.COL_GOLD_BRIGHT
# 3D 鉴赏固定视差星尘种子
var _inspector_stars: Array[Dictionary] = []

func _init() -> void:
	_rng.randomize()
	for i in range(20):
		_inspector_stars.append({
			"offset": Vector2(_rng.randf_range(-255.0, 255.0), _rng.randf_range(-295.0, 295.0)),
			"depth": _rng.randf_range(0.35, 1.85),
			"r": _rng.randf_range(1.8, 4.6),
			"phase": _rng.randf() * TAU,
			"speed": _rng.randf_range(1.2, 2.8),
			"is_diamond": (i % 3 == 0),
		})

func reset() -> void:
	page_flip_t = 1.0
	page_flip_mid_fired = true
	dust.clear()
	drag_trail.clear()
	spell_rituals.clear()
	star_burst_t = 0.0

func trigger_page_flip(book_rect: Rect2, dir: int = 1, accent: Color = CardData.COL_GOLD_BRIGHT) -> void:
	page_flip_rect = book_rect
	page_flip_dir = 1 if dir >= 0 else -1
	page_flip_accent = accent
	page_flip_t = 0.0
	page_flip_dur = 0.20
	page_flip_mid_fired = true

func trigger_star_burst(accent: Color = CardData.COL_GOLD_BRIGHT) -> void:
	star_burst_t = 1.0
	star_burst_col = accent

func emit_card_dust(pos: Vector2, col: Color, count: int = 4, spd_min: float = 28.0, spd_max: float = 110.0, dur: float = 0.48) -> void:
	if dust.size() > 180:
		return
	for _i in range(count):
		var ang := _rng.randf() * TAU
		var spd := _rng.randf_range(spd_min, spd_max)
		dust.append({
			"pos": pos + Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-10.0, 10.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd + Vector2(0.0, -24.0),
			"col": col,
			"r": _rng.randf_range(2.0, 4.8),
			"rot": _rng.randf() * TAU,
			"vrot": _rng.randf_range(-5.5, 5.5),
			"t": _rng.randf_range(dur * 0.70, dur * 1.15),
			"max_t": dur * 1.15,
			"leaf": _rng.randf() < 0.42,
		})

func push_drag_trail(pos: Vector2, accent: Color) -> void:
	if not drag_trail.is_empty():
		var last_p: Vector2 = drag_trail[drag_trail.size() - 1]["pos"]
		if last_p.distance_to(pos) < 8.0:
			return
	drag_trail.append({
		"pos": pos, "col": accent, "t": 0.24, "max_t": 0.24,
	})
	if drag_trail.size() > 14:
		drag_trail.pop_front()
	if _rng.randf() < 0.65:
		emit_card_dust(pos, accent, 1, 22.0, 72.0, 0.36)

func clear_drag_trail() -> void:
	drag_trail.clear()

func spawn_spell_ritual(center: Vector2, accent: Color = CardData.COL_GOLD_BRIGHT, dur: float = 0.78) -> void:
	spell_rituals.append({
		"pos": center, "col": accent, "t": 0.0, "dur": dur,
	})
	emit_card_dust(center, accent, 20, 75.0, 230.0, 0.62)

func update(delta: float) -> void:
	if page_flip_t < 1.0:
		page_flip_t = minf(1.0, page_flip_t + delta / maxf(0.05, page_flip_dur))

	if star_burst_t > 0.0:
		star_burst_t = maxf(0.0, star_burst_t - delta * 2.1)

	for i in range(dust.size() - 1, -1, -1):
		var d: Dictionary = dust[i]
		d["t"] = float(d["t"]) - delta
		if float(d["t"]) <= 0.0:
			dust.remove_at(i)
			continue
		var v: Vector2 = d["vel"]
		v = v.lerp(Vector2(0.0, -28.0), minf(1.0, delta * 2.8))
		d["vel"] = v
		d["pos"] = Vector2(d["pos"]) + v * delta
		d["rot"] = float(d["rot"]) + float(d["vrot"]) * delta

	for i in range(drag_trail.size() - 1, -1, -1):
		var tr: Dictionary = drag_trail[i]
		tr["t"] = float(tr["t"]) - delta
		if float(tr["t"]) <= 0.0:
			drag_trail.remove_at(i)

	for i in range(spell_rituals.size() - 1, -1, -1):
		var sr: Dictionary = spell_rituals[i]
		sr["t"] = float(sr["t"]) + delta
		if float(sr["t"]) >= float(sr["dur"]):
			spell_rituals.remove_at(i)

# ── 1. 古籍摊开装帧底壳（书页厚边 + 立体书脊 + 飘动书签丝带 + 黄铜护角）─────────
func draw_grimoire_binding(ci: CanvasItem, book_rect: Rect2, page_idx: int, page_count: int, time_sec: float, dual_page: bool = true) -> void:
	# 底层重影
	var sh := book_rect.grow(10.0)
	sh.position += Vector2(0.0, 12.0)
	ci.draw_rect(sh, Color(0.0, 0.0, 0.0, 0.62), true)

	# 皮革硬封底边
	var cover := book_rect.grow_individual(12.0, 10.0, 12.0, 12.0)
	ci.draw_rect(cover, Color(0.11, 0.075, 0.048, 0.98), true)
	TarotRenderer.draw_brass_frame(ci, cover, 2.4, CardData.COL_BRASS, true)

	# 左侧 / 右侧动态书页叠层纸边（真实反映剩余页厚）
	var left_pages := clampi(page_idx + 1, 1, 5)
	var right_pages := clampi(maxi(1, page_count - page_idx), 1, 5)
	for li in range(left_pages):
		var lx := book_rect.position.x - float(li + 1) * 2.1
		var a := 0.58 - float(li) * 0.08
		ci.draw_line(Vector2(lx, book_rect.position.y + 6.0), Vector2(lx, book_rect.end.y - 6.0), Color(0.76, 0.66, 0.48, a), 1.4)
	for ri in range(right_pages):
		var rx := book_rect.end.x + float(ri + 1) * 2.1
		var a := 0.58 - float(ri) * 0.08
		ci.draw_line(Vector2(rx, book_rect.position.y + 6.0), Vector2(rx, book_rect.end.y - 6.0), Color(0.76, 0.66, 0.48, a), 1.4)

	# 摊开羊皮内页底色
	TarotRenderer.draw_ornate_panel(ci, book_rect, Color(0.135, 0.105, 0.072, 0.96), Color(0.055, 0.042, 0.030, 0.97), CardData.COL_GOLD_FX, false)

	# 中缝立体书脊阴影（双栏古籍）
	if dual_page:
		var sx := book_rect.get_center().x
		for k in range(5):
			var w := 42.0 - float(k) * 7.5
			var a := 0.07 + float(k) * 0.05
			ci.draw_rect(Rect2(sx - w * 0.5, book_rect.position.y + 4.0, w, book_rect.size.y - 8.0), Color(0.015, 0.010, 0.008, a), true)
		ci.draw_line(Vector2(sx, book_rect.position.y + 6.0), Vector2(sx, book_rect.end.y - 6.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34), 1.4)

	# 右上垂落绯红鎏金书签丝带（克制静置摆幅）
	var rib_x := book_rect.get_center().x + (24.0 if dual_page else book_rect.size.x * 0.34)
	var rib_top := book_rect.position.y - 6.0
	var rib_len := 46.0
	var sway := sin(time_sec * 1.1) * 0.8
	var rib_pts := PackedVector2Array([
		Vector2(rib_x - 7.0, rib_top),
		Vector2(rib_x + 7.0, rib_top),
		Vector2(rib_x + 7.0 + sway, rib_top + rib_len),
		Vector2(rib_x + sway * 0.9, rib_top + rib_len - 10.0),
		Vector2(rib_x - 7.0 + sway, rib_top + rib_len),
	])
	ci.draw_colored_polygon(rib_pts, Color(0.52, 0.13, 0.13, 0.92))
	ci.draw_polyline(PackedVector2Array([rib_pts[0], rib_pts[4], rib_pts[3], rib_pts[2], rib_pts[1]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.52), 1.0)

# ── 2. 克制页间暗金过渡（替代旧版 2D 伪 3D 棕色折页块）────────────────────────
func draw_page_flip_fx(ci: CanvasItem, book_rect: Rect2) -> void:
	if page_flip_t >= 1.0:
		return
	var u := clampf(page_flip_t, 0.0, 1.0)
	var ease_u := 1.0 - pow(1.0 - u, 3.0)
	var fade := sin(u * PI)
	var top_y := book_rect.position.y + 4.0
	var h := book_rect.size.y - 8.0
	var x_pos := lerpf(book_rect.end.x, book_rect.position.x, ease_u) if page_flip_dir >= 0 else lerpf(book_rect.position.x, book_rect.end.x, ease_u)
	var band_w := 32.0
	ci.draw_rect(Rect2(x_pos - band_w * 0.5, top_y, band_w, h), Color(0.02, 0.015, 0.01, 0.14 * fade), true)
	ci.draw_line(Vector2(x_pos, top_y), Vector2(x_pos, top_y + h), Color(page_flip_accent.r, page_flip_accent.g, page_flip_accent.b, 0.28 * fade), 1.4)

func draw_page_drag_preview(_ci: CanvasItem, _book_rect: Rect2, _progress: float, _accent: Color = CardData.COL_GOLD_BRIGHT) -> void:
	# 法典已改为真实卡面跟手横滑分页，不再叠画半透明假折页块
	return

# ── 3. 拖牌流光丝带残影 & 棋盘落格旋转炼金召唤阵 ──────────────────────────────
func draw_drag_trail(ci: CanvasItem) -> void:
	if drag_trail.size() < 2:
		return
	for i in range(1, drag_trail.size()):
		var prev: Dictionary = drag_trail[i - 1]
		var cur: Dictionary = drag_trail[i]
		var u := clampf(float(cur["t"]) / maxf(0.01, float(cur["max_t"])), 0.0, 1.0)
		var col: Color = cur["col"]
		var w := lerpf(2.0, 18.0, u)
		ci.draw_line(prev["pos"], cur["pos"], Color(col.r, col.g, col.b, 0.24 * u), w)
		ci.draw_line(prev["pos"], cur["pos"], Color(1.0, 0.96, 0.84, 0.65 * u), w * 0.28)

func draw_card_drop_circle(ci: CanvasItem, center: Vector2, card_type: int, time_sec: float) -> void:
	var accent := CardData.COL_GOLD_BRIGHT
	var outer_r := 48.0
	if card_type == CardData.CardType.TRAP:
		accent = CardData.COL_WAX_LIGHT
		outer_r = 52.0
	elif card_type == CardData.CardType.SPELL:
		accent = CardData.COL_STORM
		outer_r = 58.0
	var pulse := 0.55 + 0.45 * sin(time_sec * 5.8)
	# 外层柔光圈
	ci.draw_circle(center, outer_r * 0.92, Color(accent.r, accent.g, accent.b, 0.11 * pulse))
	ci.draw_arc(center, outer_r + pulse * 3.0, 0.0, TAU, 36, Color(accent.r, accent.g, accent.b, 0.78), 2.2)
	# 外旋转虚线星环
	var rot1 := time_sec * 1.15
	for s in range(12):
		var a0 := rot1 + float(s) * (TAU / 12.0)
		ci.draw_arc(center, outer_r - 7.0, a0, a0 + 0.28, 4, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.82), 1.6)
	# 内逆向多边形魔法阵（守卫=双正方八芒，暗牌=三角荆棘阵，术法=六芒星）
	var rot2 := -time_sec * 0.95
	var sides := 4 if card_type == CardData.CardType.UNIT else (3 if card_type == CardData.CardType.TRAP else 6)
	var inner_r := outer_r * 0.66
	for layer in range(2):
		var off := rot2 + float(layer) * (PI / float(sides))
		var poly := PackedVector2Array()
		for k in range(sides + 1):
			var a := off + float(k) * (TAU / float(sides))
			poly.append(center + Vector2(cos(a), sin(a)) * inner_r)
		ci.draw_polyline(poly, Color(accent.r, accent.g, accent.b, 0.58 if layer == 0 else 0.36), 1.5)
	for m in range(4):
		var ma := rot1 * 1.4 + float(m) * PI * 0.5
		TarotRenderer.draw_diamond(ci, center + Vector2(cos(ma), sin(ma)) * (outer_r + 2.0), 3.6, CardData.COL_GOLD_BRIGHT)

# ── 4. 术法释放巨型十二宫浑天仪法阵 ──────────────────────────────────────────
func draw_spell_rituals(ci: CanvasItem) -> void:
	for sr: Dictionary in spell_rituals:
		var u := clampf(float(sr["t"]) / maxf(0.01, float(sr["dur"])), 0.0, 1.0)
		var pos: Vector2 = sr["pos"]
		var col: Color = sr["col"]
		var open_e := 1.0 - pow(1.0 - clampf(u / 0.32, 0.0, 1.0), 3.0)
		var fade := 1.0 - clampf((u - 0.55) / 0.45, 0.0, 1.0)
		var r := lerpf(34.0, 168.0, open_e) + u * 26.0
		# 中心圣光脉冲
		ci.draw_circle(pos, r * 0.72, Color(col.r, col.g, col.b, 0.14 * fade))
		# 双层旋转浑天仪外环与内环
		ci.draw_arc(pos, r, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.85 * fade), 3.2)
		ci.draw_arc(pos, r * 0.82, 0.0, TAU, 44, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * fade), 1.8)
		ci.draw_arc(pos, r * 0.54, 0.0, TAU, 36, Color(col.r, col.g, col.b, 0.62 * fade), 1.5)
		# 12 宫放射星芒与刻度点
		var rot := u * 2.2
		for k in range(12):
			var a := rot + float(k) * (TAU / 12.0)
			var dir := Vector2(cos(a), sin(a))
			ci.draw_line(pos + dir * (r * 0.54), pos + dir * (r * (1.14 if k % 3 == 0 else 0.96)), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (0.76 if k % 3 == 0 else 0.42) * fade), 2.2 if k % 3 == 0 else 1.2)
			if k % 2 == 0:
				TarotRenderer.draw_diamond(ci, pos + dir * r, 4.2 * fade, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fade))
		# 旋转六芒星
		for layer in range(2):
			var off := -rot * 1.3 + float(layer) * (PI / 3.0)
			var tri := PackedVector2Array()
			for m in range(4):
				var ma := off + float(m) * (TAU / 3.0)
				tri.append(pos + Vector2(cos(ma), sin(ma)) * (r * 0.80))
			ci.draw_polyline(tri, Color(col.r, col.g, col.b, 0.70 * fade), 2.0)

# ── 5. 契约流派悬停星盘光环 ──────────────────────────────────────────────────
func draw_pact_aura(ci: CanvasItem, center: Vector2, pact_id: String, time_sec: float, hovered: bool) -> void:
	var col := CardData.COL_STORM if pact_id == "storm_oath" else (CardData.COL_WAX_LIGHT if pact_id == "wax_pact" else CardData.COL_GOLD_BRIGHT)
	var a := 0.72 if hovered else 0.24
	var r := 118.0 if hovered else 96.0
	ci.draw_circle(center, r * 0.95, Color(col.r, col.g, col.b, 0.12 * a))
	ci.draw_arc(center, r, time_sec * 0.6, time_sec * 0.6 + TAU * 0.84, 36, Color(col.r, col.g, col.b, 0.68 * a), 2.2 if hovered else 1.3)
	if hovered:
		ci.draw_arc(center, r * 0.78, -time_sec * 0.9, -time_sec * 0.9 + TAU * 0.72, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65), 1.6)
		for k in range(6):
			var ang := time_sec * 0.9 + float(k) * (TAU / 6.0)
			TarotRenderer.draw_diamond(ci, center + Vector2(cos(ang), sin(ang)) * r, 4.2, CardData.COL_GOLD_BRIGHT)

# ── 6. 3D 鉴赏分层视差星尘 ─────────────────────────────────────
func draw_inspector_depth_fx(ci: CanvasItem, center: Vector2, tilt: Vector2, open_a: float, time_sec: float, star_level: int, accent: Color) -> void:
	if open_a <= 0.02:
		return
	# 星阶切换时只让背景星尘短暂亮起，避免光环穿过人物与文字。
	var glimmer := sin(star_burst_t * PI)
	var gold := CardData.COL_UI_PRIMARY if star_level >= 3 else accent
	for st: Dictionary in _inspector_stars:
		var d: float = float(st["depth"])
		var base_off: Vector2 = st["offset"]
		var drift := Vector2(sin(time_sec * float(st["speed"]) + float(st["phase"])) * 10.0, cos(time_sec * float(st["speed"]) * 0.8 + float(st["phase"])) * 12.0)
		var pos := center + base_off + drift + tilt * (38.0 * d)
		var tw := 0.38 + 0.62 * absf(sin(time_sec * float(st["speed"]) * 1.4 + float(st["phase"])))
		var col := (CardData.COL_GOLD_BRIGHT if d > 1.15 else gold).lerp(star_burst_col, glimmer * 0.5)
		var a := tw * ((0.28 if d < 0.9 else 0.52) + glimmer * 0.4) * open_a
		if bool(st["is_diamond"]):
			TarotRenderer.draw_icon_star(ci, pos, float(st["r"]) * 1.35, Color(col.r, col.g, col.b, a))
		else:
			ci.draw_circle(pos, float(st["r"]) * 1.4, Color(col.r, col.g, col.b, a * 0.28))
			ci.draw_circle(pos, float(st["r"]) * 0.72, Color(1.0, 0.98, 0.90, a))

# ── 7. 焦点手牌斜向周期全息流光 ──────────────────────────────────────────────
func draw_ambient_card_glint(ci: CanvasItem, local_rect: Rect2, time_sec: float, alpha: float = 1.0) -> void:
	var cycle := fmod(time_sec * 0.42, 1.0)
	if cycle > 0.34:
		return
	var sp := cycle / 0.34
	var half := local_rect.size * 0.5
	var cx0 := lerpf(-half.x - 28.0, half.x + 28.0, sp)
	var w_band := 28.0
	var tilt := 22.0
	var x_tl := clampf(cx0, -half.x, half.x)
	var x_tr := clampf(cx0 + w_band, -half.x, half.x)
	var x_br := clampf(cx0 + w_band - tilt, -half.x, half.x)
	var x_bl := clampf(cx0 - tilt, -half.x, half.x)
	if x_tr > x_tl or x_br > x_bl:
		var wave_a := sin(sp * PI) * 0.24 * alpha
		var poly := PackedVector2Array([
			Vector2(x_tl, -half.y),
			Vector2(x_tr, -half.y),
			Vector2(x_br, half.y),
			Vector2(x_bl, half.y),
		])
		ci.draw_colored_polygon(poly, Color(1.0, 0.95, 0.78, wave_a))

# ── 8. 统一绘制所有书页金箔 & 卡牌星尘粒子 ───────────────────────────────────
func draw_dust(ci: CanvasItem) -> void:
	for d: Dictionary in dust:
		var u := clampf(float(d["t"]) / maxf(0.01, float(d["max_t"])), 0.0, 1.0)
		var pos: Vector2 = d["pos"]
		var col: Color = d["col"]
		var r := float(d["r"]) * (0.45 + 0.55 * u)
		if bool(d["leaf"]):
			# 飘舞金箔碎页（随旋转改变宽度模拟 3D 翻滚）
			var rot := float(d["rot"])
			var w := r * 2.2 * absf(cos(rot))
			if w < 0.25:
				continue # Edge-on foil has no drawable area.
			var h := r * 1.4
			var dir := Vector2(cos(rot * 0.5), sin(rot * 0.5))
			var perp := Vector2(-dir.y, dir.x)
			var pts := PackedVector2Array([
				pos - dir * w - perp * h,
				pos + dir * w - perp * h,
				pos + dir * w + perp * h,
				pos - dir * w + perp * h,
			])
			ci.draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.86 * u))
		else:
			TarotRenderer.draw_icon_star(ci, pos, r * 1.25, Color(col.r, col.g, col.b, 0.90 * u))
