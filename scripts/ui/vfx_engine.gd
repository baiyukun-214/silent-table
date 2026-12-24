class_name VfxEngine
extends RefCounted

# 复古塔罗木刻风高质感特效系统（光束/弹道/震荡波/融合光柱/碎墨/横幅/环境浮尘/Boss警报/连锁符文网）
var motes: Array[Dictionary] = []
var rain_streaks: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var beams: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var decals: Array[Dictionary] = []
var pillars: Array[Dictionary] = []
var fusion_reveals: Array[Dictionary] = []
var banners: Array[Dictionary] = []
var chain_stamps: Array[Dictionary] = []
var chain_links: Array[Dictionary] = []
var board_resonance_t: float = 0.0
var boss_alert_t: float = 0.0
var boss_alert_max: float = 2.0
var boss_alert_x: float = 360.0
var boss_alert_title: String = ""
var boss_alert_sub: String = ""
var screen_flash_t: float = 0.0
var screen_flash_col: Color = CardData.COL_GOLD_FX
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	_rng.randomize()
	init_motes(720.0, 1280.0)

func reset(view_w: float, view_h: float) -> void:
	projectiles.clear()
	beams.clear()
	rings.clear()
	sparks.clear()
	decals.clear()
	pillars.clear()
	fusion_reveals.clear()
	banners.clear()
	chain_stamps.clear()
	chain_links.clear()
	board_resonance_t = 0.0
	boss_alert_t = 0.0
	screen_flash_t = 0.0
	init_motes(view_w, view_h)

func init_motes(view_w: float, view_h: float) -> void:
	motes.clear()
	for _i in range(36):
		motes.append({
			"pos": Vector2(_rng.randf_range(30.0, view_w - 30.0), _rng.randf_range(40.0, view_h - 40.0)),
			"vy": _rng.randf_range(14.0, 38.0),
			"drift": _rng.randf_range(0.6, 2.1),
			"phase": _rng.randf() * TAU,
			"r": _rng.randf_range(1.4, 3.3),
			"alpha": _rng.randf_range(0.15, 0.44),
			"gold": _rng.randf() < 0.72,
		})
	rain_streaks.clear()
	for _j in range(26):
		rain_streaks.append({
			"pos": Vector2(_rng.randf_range(0.0, view_w), _rng.randf_range(0.0, view_h)),
			"spd": _rng.randf_range(290.0, 440.0),
			"len": _rng.randf_range(26.0, 52.0),
			"alpha": _rng.randf_range(0.09, 0.22),
		})

func trigger_flash(col: Color, duration: float = 0.22) -> void:
	screen_flash_col = col
	screen_flash_t = maxf(screen_flash_t, duration)

func trigger_boss_alert(col_x: float, title: String, sub: String = "") -> void:
	boss_alert_x = col_x
	boss_alert_title = title
	boss_alert_sub = sub
	boss_alert_max = 2.1
	boss_alert_t = boss_alert_max
	trigger_flash(CardData.COL_WAX_LIGHT, 0.42)
	add_ring(Vector2(col_x, 220.0), 16.0, 175.0, CardData.COL_WAX_LIGHT, 0.65, 5.5)
	add_ring(Vector2(col_x, 220.0), 10.0, 120.0, CardData.COL_GOLD_FX, 0.50, 3.2)
	add_sparks(Vector2(col_x, 220.0), CardData.COL_WAX_LIGHT, 24, 90.0, 320.0, 0.60)
	add_banner(title, sub, CardData.COL_WAX_LIGHT, 2.0)

func add_chain_link(from_pos: Vector2, to_pos: Vector2, dur: float = 0.68) -> void:
	chain_links.append({
		"a": from_pos, "b": to_pos, "t": dur, "max_t": dur,
	})
	board_resonance_t = maxf(board_resonance_t, 0.95)

func add_projectile(from: Vector2, to: Vector2, col: Color, dur: float = 0.14, radius: float = 6.0) -> void:
	projectiles.append({
		"a": from, "b": to, "col": col,
		"t": dur, "max_t": dur, "r": radius,
	})

func add_beam(from: Vector2, to: Vector2, col: Color, dur: float = 0.22, width: float = 3.2, jagged: bool = true) -> void:
	beams.append({
		"a": from, "b": to, "col": col,
		"t": dur, "max_t": dur, "w": width, "jagged": jagged, "seed": _rng.randi(),
	})

func add_ring(pos: Vector2, start_r: float, end_r: float, col: Color, dur: float = 0.34, width: float = 4.0) -> void:
	rings.append({
		"pos": pos, "r0": start_r, "r1": end_r, "col": col,
		"t": dur, "max_t": dur, "w": width,
	})

func add_sparks(pos: Vector2, col: Color, count: int = 12, speed_min: float = 90.0, speed_max: float = 280.0, dur: float = 0.36) -> void:
	for _i in range(count):
		var a := _rng.randf() * TAU
		var spd := _rng.randf_range(speed_min, speed_max)
		sparks.append({
			"pos": pos,
			"vel": Vector2(cos(a), sin(a)) * spd,
			"col": col,
			"t": _rng.randf_range(dur * 0.65, dur * 1.15),
			"max_t": dur * 1.15,
			"len": _rng.randf_range(7.0, 18.0),
			"w": _rng.randf_range(1.8, 3.4),
		})

func add_decal(pos: Vector2, radius: float, col: Color, dur: float = 1.6) -> void:
	decals.append({
		"pos": pos, "r": radius, "col": col, "t": dur, "max_t": dur,
	})

func add_fusion_pillar(pos: Vector2, title: String) -> void:
	pillars.append({"pos": pos, "t": 0.72, "max_t": 0.72, "title": title})
	add_ring(pos, 18.0, 155.0, CardData.COL_GOLD_BRIGHT, 0.52, 5.5)
	add_ring(pos, 10.0, 108.0, CardData.COL_GOLD_FX, 0.40, 3.2)
	add_sparks(pos, CardData.COL_GOLD_BRIGHT, 28, 120.0, 360.0, 0.55)
	add_sparks(pos, CardData.COL_WAX_LIGHT, 10, 80.0, 220.0, 0.42)
	trigger_flash(CardData.COL_GOLD_FX, 0.28)

# 融合觉醒 3D 高速反转展示卡（旧卡爆光翻面为全新神兽形态 + 尊称 + 星阶）
func add_fusion_reveal(pos: Vector2, from_id: String, to_visual_id: String, title: String, subtitle: String, star_level: int, accent_col: Color) -> void:
	fusion_reveals.append({
		"pos": pos, "from_id": from_id, "to_id": to_visual_id,
		"title": title, "sub": subtitle, "star": star_level,
		"col": accent_col, "t": 0.0, "dur": 1.05,
	})

func add_death_burst(pos: Vector2, is_boss: bool = false) -> void:
	add_decal(pos, 52.0 if is_boss else 28.0, Color(0.05, 0.04, 0.04, 0.68), 2.4 if is_boss else 1.3)
	add_ring(pos, 12.0, 130.0 if is_boss else 54.0, CardData.COL_WAX_LIGHT if is_boss else CardData.COL_GOLD_FX, 0.45 if is_boss else 0.24, 4.5 if is_boss else 2.6)
	add_sparks(pos, Color("1A1614"), 18 if is_boss else 9, 80.0, 260.0, 0.42)
	add_sparks(pos, CardData.COL_GOLD_FX if is_boss else CardData.COL_AMBER, 16 if is_boss else 6, 110.0, 300.0, 0.36)
	if is_boss:
		trigger_flash(CardData.COL_WAX_LIGHT, 0.35)

func add_chain_stamp(chain_lv: int, mult: float) -> void:
	chain_stamps.clear()
	chain_stamps.append({
		"lv": chain_lv, "mult": mult, "t": 1.15, "max_t": 1.15,
	})
	if chain_lv >= 2:
		board_resonance_t = maxf(board_resonance_t, 1.05)
		trigger_flash(CardData.COL_GOLD_FX if chain_lv < 3 else CardData.COL_GOLD_BRIGHT, 0.22 + float(mini(chain_lv, 4)) * 0.04)

func add_banner(title: String, subtitle: String, accent: Color, dur: float = 1.65) -> void:
	banners.clear()
	banners.append({
		"title": title, "sub": subtitle, "col": accent,
		"t": dur, "max_t": dur,
	})

func update(delta: float, real_delta: float, view_w: float, view_h: float) -> void:
	if screen_flash_t > 0.0:
		screen_flash_t = maxf(0.0, screen_flash_t - real_delta)
	if board_resonance_t > 0.0:
		board_resonance_t = maxf(0.0, board_resonance_t - real_delta)
	if boss_alert_t > 0.0:
		boss_alert_t = maxf(0.0, boss_alert_t - real_delta)

	for m: Dictionary in motes:
		m["phase"] = float(m["phase"]) + real_delta * float(m["drift"])
		var p: Vector2 = m["pos"]
		p.y -= float(m["vy"]) * real_delta
		p.x += sin(float(m["phase"])) * 10.0 * real_delta
		if p.y < -10.0:
			p.y = view_h + 10.0
			p.x = _rng.randf_range(30.0, view_w - 30.0)
		m["pos"] = p

	for rs: Dictionary in rain_streaks:
		var rp: Vector2 = rs["pos"]
		rp.y += float(rs["spd"]) * real_delta
		rp.x -= float(rs["spd"]) * 0.22 * real_delta
		if rp.y > view_h + 60.0 or rp.x < -40.0:
			rp.y = _rng.randf_range(-80.0, -10.0)
			rp.x = _rng.randf_range(0.0, view_w + 140.0)
		rs["pos"] = rp

	for arr in [projectiles, beams, rings, decals, pillars, chain_links]:
		for i in range(arr.size() - 1, -1, -1):
			arr[i]["t"] = float(arr[i]["t"]) - delta
			if float(arr[i]["t"]) <= 0.0:
				arr.remove_at(i)

	for i in range(sparks.size() - 1, -1, -1):
		var s: Dictionary = sparks[i]
		s["t"] = float(s["t"]) - delta
		s["pos"] = s["pos"] + s["vel"] * delta
		s["vel"] = s["vel"] * pow(0.08, delta)
		if float(s["t"]) <= 0.0:
			sparks.remove_at(i)

	for arr_rt in [banners, chain_stamps]:
		for i in range(arr_rt.size() - 1, -1, -1):
			arr_rt[i]["t"] = float(arr_rt[i]["t"]) - real_delta
			if float(arr_rt[i]["t"]) <= 0.0:
				arr_rt.remove_at(i)
	for i in range(fusion_reveals.size() - 1, -1, -1):
		fusion_reveals[i]["t"] = float(fusion_reveals[i]["t"]) + real_delta
		if float(fusion_reveals[i]["t"]) >= float(fusion_reveals[i]["dur"]):
			fusion_reveals.remove_at(i)

# 波次递进环境氛围（1-3波暖金烛尘 / 4-7波绯红余烬 / 8-10波血雾斜雨）
func draw_background_fx(ci: CanvasItem, view_w: float, view_h: float, global_time: float, wave: int = 1) -> void:
	var flicker := 0.04 + 0.025 * sin(global_time * 3.1) + 0.015 * sin(global_time * 7.3)
	var glow_col := CardData.COL_BRASS
	if wave >= 8:
		glow_col = CardData.COL_WAX_LIGHT
		flicker += 0.028
	elif wave >= 4:
		glow_col = CardData.COL_BRASS.lerp(CardData.COL_WAX_LIGHT, 0.42)
		flicker += 0.012
	ci.draw_circle(Vector2(view_w * 0.5, 560.0), 350.0, Color(glow_col.r, glow_col.g, glow_col.b, flicker))

	# 第 8-10 波终局绯红暗角与细密暗雨
	if wave >= 8:
		var mist_a := 0.14 + 0.05 * sin(global_time * 2.4)
		ci.draw_rect(Rect2(0.0, 0.0, view_w, 120.0), Color(CardData.COL_WAX.r, CardData.COL_WAX.g, CardData.COL_WAX.b, mist_a * 0.65), true)
		ci.draw_rect(Rect2(0.0, view_h - 140.0, view_w, 140.0), Color(CardData.COL_WAX.r, CardData.COL_WAX.g, CardData.COL_WAX.b, mist_a * 0.55), true)
		for rs: Dictionary in rain_streaks:
			var p: Vector2 = rs["pos"]
			var l: float = float(rs["len"])
			var ra: float = float(rs["alpha"])
			ci.draw_line(p, p + Vector2(-l * 0.22, l), Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, ra), 1.1)

	# 漂浮的暗金尘埃 / 绯红余烬微粒
	for m: Dictionary in motes:
		var tw := 0.65 + 0.35 * sin(float(m["phase"]) * 2.2)
		var base_c := CardData.COL_GOLD_FX if bool(m["gold"]) else CardData.COL_IVORY
		if wave >= 8 and not bool(m["gold"]):
			base_c = CardData.COL_WAX_LIGHT
		elif wave >= 4 and not bool(m["gold"]):
			base_c = CardData.COL_AMBER
		var a := float(m["alpha"]) * tw * (1.25 if wave >= 4 else 1.0)
		ci.draw_circle(m["pos"], float(m["r"]) * 2.0, Color(base_c.r, base_c.g, base_c.b, a * 0.28))
		ci.draw_circle(m["pos"], float(m["r"]), Color(base_c.r, base_c.g, base_c.b, minf(0.85, a)))

# 守卫脚下缓慢旋转的古典星盘符文阵（1阶细铜环，2阶专属双色金环，3阶加速星芒冠环）
func draw_unit_rune(ci: CanvasItem, center: Vector2, radius: float, tier: int, global_time: float, accent_col: Color = CardData.COL_GOLD_FX, star_level: int = 1) -> void:
	var eff_tier := maxi(tier, 2 if star_level >= 2 else 1)
	var base_c := accent_col if eff_tier >= 2 else CardData.COL_BRASS_LIGHT
	var pulse := 0.65 + 0.35 * sin(global_time * (3.6 if star_level >= 3 else (3.0 if eff_tier >= 2 else 1.8)) + center.x * 0.02)
	var a := (0.62 if star_level >= 3 else (0.48 if eff_tier >= 2 else 0.24)) * pulse
	ci.draw_arc(center, radius, 0.0, TAU, 28, Color(base_c.r, base_c.g, base_c.b, a), 2.0 if star_level >= 3 else (1.6 if eff_tier >= 2 else 1.1))
	var rot := global_time * (1.15 if star_level >= 3 else (0.65 if eff_tier >= 2 else 0.35))
	var spokes := 8 if star_level >= 3 else (6 if eff_tier >= 2 else 4)
	for i in range(spokes):
		var ang := rot + float(i) * (TAU / float(spokes))
		var p1 := center + Vector2(cos(ang), sin(ang)) * (radius * 0.78)
		var p2 := center + Vector2(cos(ang), sin(ang)) * (radius * (1.12 if star_level >= 3 else 1.06))
		ci.draw_line(p1, p2, Color(base_c.r, base_c.g, base_c.b, a * 1.15), 1.5 if star_level >= 3 else 1.3)
	if eff_tier >= 2:
		var inner_r := radius * 0.72
		ci.draw_arc(center, inner_r, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * 0.85), 1.3)
		var rot2 := -global_time * (1.45 if star_level >= 3 else 0.95)
		for j in range(4):
			var ang2 := rot2 + float(j) * (PI * 0.5)
			TarotRenderer.draw_diamond(ci, center + Vector2(cos(ang2), sin(ang2)) * inner_r, 3.6 if star_level >= 3 else 3.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * 1.25))

# 棋盘连锁共鸣边框与暗牌金线连结
func draw_board_resonance(ci: CanvasItem, board_rect: Rect2) -> void:
	if board_resonance_t > 0.0:
		var ra := clampf(board_resonance_t, 0.0, 1.0) * 0.65
		ci.draw_rect(board_rect.grow(3.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ra * 0.38), false, 7.0)
		ci.draw_rect(board_rect, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ra), false, 2.4)
	for lk: Dictionary in chain_links:
		var prog := clampf(1.0 - float(lk["t"]) / float(lk["max_t"]), 0.0, 1.0)
		var a := (1.0 - prog)
		var p0: Vector2 = lk["a"]
		var p1: Vector2 = lk["b"]
		ci.draw_line(p0, p1, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a * 0.36), 8.0)
		ci.draw_line(p0, p1, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a * 0.95), 2.4)
		var pulse_pt := p0.lerp(p1, clampf(prog * 1.6, 0.0, 1.0))
		TarotRenderer.draw_diamond(ci, pulse_pt, 6.5 * a + 2.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, a))
		TarotRenderer.draw_diamond(ci, p0, 4.5, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a))
		TarotRenderer.draw_diamond(ci, p1, 4.5, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, a))

func draw_ground_decals(ci: CanvasItem) -> void:
	for d: Dictionary in decals:
		var a := clampf(float(d["t"]) / float(d["max_t"]), 0.0, 1.0)
		var col: Color = d["col"]
		ci.draw_circle(d["pos"], float(d["r"]), Color(col.r, col.g, col.b, col.a * a))
		ci.draw_arc(d["pos"], float(d["r"]) * 0.82, 0.0, TAU, 20, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.25 * a), 1.4)

func draw_combat_fx(ci: CanvasItem, font: Font, view_w: float, view_h: float) -> void:
	# 0. 妖王降临全屏血红裂隙警报（持续 2.1s）
	if boss_alert_t > 0.0:
		var prog := clampf(1.0 - boss_alert_t / maxf(0.01, boss_alert_max), 0.0, 1.0)
		var env := clampf(prog / 0.12, 0.0, 1.0) * (1.0 if prog < 0.72 else clampf((1.0 - prog) / 0.28, 0.0, 1.0))
		var pulse := 0.55 + 0.45 * sin(prog * TAU * 4.0)
		var col_r := CardData.COL_WAX_LIGHT
		# 妖王降临纵列猩红裂隙光柱
		var beam_w := lerpf(118.0, 36.0, prog)
		ci.draw_rect(Rect2(boss_alert_x - beam_w * 0.5, 160.0, beam_w, 790.0), Color(col_r.r, col_r.g, col_r.b, 0.22 * env), true)
		ci.draw_rect(Rect2(boss_alert_x - beam_w * 0.18, 160.0, beam_w * 0.36, 790.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.42 * env * pulse), true)
		# 全屏边缘脉冲红框
		var edge_a := 0.46 * env * pulse
		ci.draw_rect(Rect2(0, 0, view_w, 16.0), Color(col_r.r, col_r.g, col_r.b, edge_a), true)
		ci.draw_rect(Rect2(0, view_h - 16.0, view_w, 16.0), Color(col_r.r, col_r.g, col_r.b, edge_a), true)
		ci.draw_rect(Rect2(0, 0, 14.0, view_h), Color(col_r.r, col_r.g, col_r.b, edge_a), true)
		ci.draw_rect(Rect2(view_w - 14.0, 0, 14.0, view_h), Color(col_r.r, col_r.g, col_r.b, edge_a), true)
		ci.draw_rect(Rect2(8.0, 8.0, view_w - 16.0, view_h - 16.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.55 * env), false, 2.5)

	# 1. 融合降临光柱
	for pl: Dictionary in pillars:
		var prog := clampf(1.0 - float(pl["t"]) / float(pl["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = pl["pos"]
		var w := lerpf(92.0, 18.0, prog)
		ci.draw_rect(Rect2(p.x - w * 0.5, 0.0, w, p.y + 30.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.22 * fade), true)
		ci.draw_rect(Rect2(p.x - w * 0.22, 0.0, w * 0.44, p.y + 20.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.58 * fade), true)
		ci.draw_circle(p, 48.0 * (0.4 + prog), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.35 * fade))

	# 2. 震荡波扩散环
	for r: Dictionary in rings:
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var ease_out := 1.0 - pow(1.0 - prog, 2.5)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ease_out)
		var a := (1.0 - prog)
		var col: Color = r["col"]
		var w := maxf(1.0, float(r["w"]) * (1.0 - prog * 0.5))
		ci.draw_arc(r["pos"], rad, 0.0, TAU, 36, Color(col.r, col.g, col.b, a * 0.32), w * 2.4)
		ci.draw_arc(r["pos"], rad, 0.0, TAU, 36, Color(col.r, col.g, col.b, a * 0.95), w)

	# 3. 多层辉光闪电/能量光束
	for b: Dictionary in beams:
		var a := clampf(float(b["t"]) / float(b["max_t"]), 0.0, 1.0)
		var col: Color = b["col"]
		if bool(b["jagged"]):
			TarotRenderer.draw_lightning(ci, b["a"], b["b"], Color(col.r, col.g, col.b, a), float(b["w"]), int(b["seed"]))
			TarotRenderer.draw_lightning(ci, b["a"], b["b"], Color(1.0, 0.98, 0.88, a * 0.85), float(b["w"]) * 0.45, int(b["seed"]))
		else:
			ci.draw_line(b["a"], b["b"], Color(col.r, col.g, col.b, a * 0.32), float(b["w"]) * 3.0)
			ci.draw_line(b["a"], b["b"], Color(col.r, col.g, col.b, a * 0.9), float(b["w"]))
			ci.draw_line(b["a"], b["b"], Color(1.0, 0.98, 0.92, a), float(b["w"]) * 0.42)

	# 4. 飞行光球弹道（带拖尾）
	for pr: Dictionary in projectiles:
		var prog := clampf(1.0 - float(pr["t"]) / float(pr["max_t"]), 0.0, 1.0)
		var a_pos: Vector2 = pr["a"]
		var b_pos: Vector2 = pr["b"]
		var cur := a_pos.lerp(b_pos, prog)
		var tail := a_pos.lerp(b_pos, maxf(0.0, prog - 0.35))
		var col: Color = pr["col"]
		var rad: float = float(pr["r"])
		ci.draw_line(tail, cur, Color(col.r, col.g, col.b, 0.35), rad * 1.9)
		ci.draw_line(tail, cur, Color(col.r, col.g, col.b, 0.85), rad * 0.95)
		ci.draw_circle(cur, rad * 1.75, Color(col.r, col.g, col.b, 0.30))
		ci.draw_circle(cur, rad, col)
		ci.draw_circle(cur, rad * 0.52, Color(1.0, 0.99, 0.92, 0.95))

	# 5. 方向性火花拖尾
	for s: Dictionary in sparks:
		var a := clampf(float(s["t"]) / float(s["max_t"]), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var dir := vel.normalized() if vel.length_squared() > 1.0 else Vector2.UP
		var tail := pos - dir * float(s["len"]) * clampf(a + 0.2, 0.0, 1.0)
		var col: Color = s["col"]
		ci.draw_line(tail, pos, Color(col.r, col.g, col.b, a * 0.35), float(s["w"]) * 2.2)
		ci.draw_line(tail, pos, Color(col.r, col.g, col.b, a), float(s["w"]))

	# 6. 全屏暗角闪光（连锁 / 融合 / 妖王击杀）
	if screen_flash_t > 0.0:
		var fa := clampf(screen_flash_t * 1.6, 0.0, 0.34)
		var fc := screen_flash_col
		ci.draw_rect(Rect2(0, 0, view_w, view_h), Color(fc.r, fc.g, fc.b, fa * 0.35), true)
		ci.draw_rect(Rect2(6, 6, view_w - 12, view_h - 12), Color(fc.r, fc.g, fc.b, fa * 1.6), false, 8.0)

	# 7. 中央雕刻质感连锁纹章（CHAIN ×2+，去系统 Emoji）
	for st: Dictionary in chain_stamps:
		var prog := clampf(1.0 - float(st["t"]) / float(st["max_t"]), 0.0, 1.0)
		var alpha := 1.0 if prog < 0.65 else clampf((1.0 - prog) / 0.35, 0.0, 1.0)
		var punch := 1.0 + maxf(0.0, (0.20 - prog) / 0.20) * 0.32
		var cy := 326.0 - prog * 18.0
		var bw := 386.0 * punch
		var bh := 56.0
		var box := Rect2(view_w * 0.5 - bw * 0.5, cy - bh * 0.5, bw, bh)
		TarotRenderer.draw_ornate_panel(ci, box, Color(0.32, 0.09, 0.07, 0.94 * alpha), Color(0.14, 0.04, 0.04, 0.96 * alpha), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), true)
		TarotRenderer.draw_icon_bolt(ci, Vector2(box.position.x + 26.0, cy), 12.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		TarotRenderer.draw_icon_bolt(ci, Vector2(box.end.x - 26.0, cy), 12.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		var txt := "CHAIN ×%d  ·  %.1f倍伤害" % [int(st["lv"]), float(st["mult"])]
		TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5, cy), txt, int(roundf(25.0 * minf(punch, 1.2))), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.08, 0.02, 0.02, alpha), 2.5)

	# 7b. 融合觉醒 3D 高速反转展示卡
	for fr: Dictionary in fusion_reveals:
		var u := clampf(float(fr["t"]) / maxf(0.01, float(fr["dur"])), 0.0, 1.0)
		var base_p: Vector2 = fr["pos"]
		var lift := -48.0 - sin(minf(u * 1.4, 1.0) * PI * 0.5) * 32.0
		var cp := base_p + Vector2(0, lift)
		var ac: Color = fr["col"]
		var alpha := 1.0 if u < 0.72 else clampf((1.0 - u) / 0.28, 0.0, 1.0)
		var flip_t := clampf((u - 0.14) / 0.36, 0.0, 1.0)
		var sx := maxf(0.06, absf(cos(flip_t * PI)))
		var punch := 1.0 + sin(flip_t * PI) * 0.14
		var cw := 132.0 * punch * sx
		var ch := 188.0 * punch
		# 背后旋转法阵光环
		var halo_r := lerpf(42.0, 118.0, clampf(u * 1.8, 0.0, 1.0))
		ci.draw_arc(cp, halo_r, 0.0, TAU, 36, Color(ac.r, ac.g, ac.b, 0.55 * alpha), 3.0)
		ci.draw_arc(cp, halo_r * 0.74, 0.0, TAU, 28, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.45 * alpha), 1.8)
		var card_r := Rect2(cp.x - cw * 0.5, cp.y - ch * 0.5, cw, ch)
		if flip_t < 0.5:
			TarotRenderer.draw_card_back(ci, card_r, 0.85)
		else:
			var top_bg := Color(0.28, 0.12, 0.10, 0.96 * alpha) if int(fr["star"]) >= 3 else Color(0.20, 0.16, 0.12, 0.96 * alpha)
			ci.draw_rect(card_r, top_bg, true)
			var ubg := TarotRenderer.get_tex("res://assets/ui/unit_card_bg.png")
			if ubg != null and sx > 0.18:
				ci.draw_texture_rect(ubg, card_r, false, Color(1.05, 1.0, 0.92, alpha))
			ci.draw_rect(card_r, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), false, 3.2)
			if sx > 0.32:
				TarotRenderer.draw_guardian(ci, cp + Vector2(0, -10.0), str(fr["to_id"]), 2, 0.0, 0.35 * (1.0 - u), 84.0 * sx, u * 4.0, Vector2.ZERO, ac, int(fr["star"]), [ac, CardData.COL_GOLD_BRIGHT])
				var s_n := int(fr["star"])
				var star_x0 := cp.x - float(s_n - 1) * 14.0 * 0.5
				for k in range(s_n):
					TarotRenderer.draw_icon_star(ci, Vector2(star_x0 + float(k) * 14.0, card_r.position.y + 20.0), 6.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
				if sx > 0.65:
					var b_bar := Rect2(card_r.position.x + 8.0, card_r.end.y - 52.0, card_r.size.x - 16.0, 42.0)
					ci.draw_rect(b_bar, Color(0.08, 0.06, 0.05, 0.92 * alpha), true)
					ci.draw_rect(b_bar, Color(ac.r, ac.g, ac.b, 0.85 * alpha), false, 1.4)
					TarotRenderer.draw_text_outlined(ci, font, Vector2(cp.x, b_bar.position.y + 15.0), str(fr["title"]), 17, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.04, 0.03, 0.02, alpha), 1.5)
					TarotRenderer.draw_text_outlined(ci, font, Vector2(cp.x, b_bar.position.y + 33.0), str(fr["sub"]), 11, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha), Color(0.04, 0.03, 0.02, alpha), 1.0)
		# 过零点侧边厚金边 + 破光十字剑芒
		if flip_t > 0.34 and flip_t < 0.66:
			var edge_a := 1.0 - absf(flip_t - 0.5) / 0.16
			ci.draw_rect(Rect2(cp.x - 3.0, cp.y - ch * 0.5, 6.0, ch), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, edge_a), true)
			TarotRenderer.draw_flip_flash(ci, cp, ch, edge_a, CardData.COL_GOLD_BRIGHT)

	# 8. 波次开启 / 妖王降临横幅
	for bn: Dictionary in banners:
		var prog := clampf(1.0 - float(bn["t"]) / float(bn["max_t"]), 0.0, 1.0)
		var alpha := clampf(prog / 0.14, 0.0, 1.0) * (1.0 if prog < 0.72 else clampf((1.0 - prog) / 0.28, 0.0, 1.0))
		var slide := (1.0 - clampf(prog / 0.16, 0.0, 1.0)) * 44.0
		var cy := 470.0
		var band := Rect2(0.0, cy - 46.0, view_w, 92.0)
		var ac: Color = bn["col"]
		ci.draw_rect(band, Color(0.06, 0.05, 0.045, 0.86 * alpha), true)
		ci.draw_line(Vector2(0, band.position.y), Vector2(view_w, band.position.y), Color(ac.r, ac.g, ac.b, alpha), 3.0)
		ci.draw_line(Vector2(0, band.end.y), Vector2(view_w, band.end.y), Color(ac.r, ac.g, ac.b, alpha), 3.0)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5 - slide, cy - 10.0), str(bn["title"]), 34, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.05, 0.02, 0.02, alpha), 3.0)
		if str(bn["sub"]) != "":
			TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5 + slide, cy + 24.0), str(bn["sub"]), 17, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha), Color(0.04, 0.03, 0.03, alpha), 2.0)
