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
var slash_arcs: Array[Dictionary] = []
var frost_novas: Array[Dictionary] = []
var venom_clouds: Array[Dictionary] = []
var arcane_sigils: Array[Dictionary] = []
var quake_cracks: Array[Dictionary] = []
var ult_sig_fx: Array[Dictionary] = []
var ult_cutins: Array[Dictionary] = []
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
	slash_arcs.clear()
	frost_novas.clear()
	venom_clouds.clear()
	arcane_sigils.clear()
	quake_cracks.clear()
	ult_sig_fx.clear()
	ult_cutins.clear()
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
	add_ring(Vector2(col_x, 362.0), 16.0, 175.0, CardData.COL_WAX_LIGHT, 0.65, 5.5)
	add_ring(Vector2(col_x, 362.0), 10.0, 120.0, CardData.COL_GOLD_FX, 0.50, 3.2)
	add_sparks(Vector2(col_x, 362.0), CardData.COL_WAX_LIGHT, 24, 90.0, 320.0, 0.60)
	add_banner(title, sub, CardData.COL_WAX_LIGHT, 2.0)

func add_chain_link(from_pos: Vector2, to_pos: Vector2, dur: float = 0.68) -> void:
	chain_links.append({
		"a": from_pos, "b": to_pos, "t": dur, "max_t": dur,
	})
	board_resonance_t = maxf(board_resonance_t, 0.95)

func add_projectile(from: Vector2, to: Vector2, col: Color, dur: float = 0.14, radius: float = 6.0, style: String = "orb") -> void:
	projectiles.append({
		"a": from, "b": to, "col": col, "style": style,
		"t": dur, "max_t": dur, "r": radius,
	})

func add_blade_arc(pos: Vector2, aim_angle: float, radius: float, col: Color, dur: float = 0.30, arc_span: float = 1.65) -> void:
	slash_arcs.append({
		"pos": pos, "ang": aim_angle, "r": radius, "col": col,
		"span": arc_span, "t": dur, "max_t": dur,
	})
	add_sparks(pos + Vector2(cos(aim_angle), sin(aim_angle)) * radius * 0.7, col, 8, 90.0, 240.0, 0.28)

func add_frost_burst(pos: Vector2, radius: float = 68.0, dur: float = 0.44) -> void:
	frost_novas.append({
		"pos": pos, "r": radius, "t": dur, "max_t": dur, "rot": _rng.randf() * TAU,
	})
	add_ring(pos, 10.0, radius, CardData.COL_ICE, dur * 0.85, 3.2)
	add_sparks(pos, Color("C8EEFF"), 12, 70.0, 220.0, 0.36)

func add_venom_cloud(pos: Vector2, radius: float = 72.0, dur: float = 0.78) -> void:
	var blobs: Array[Vector2] = []
	for _k in range(6):
		var a := _rng.randf() * TAU
		blobs.append(Vector2(cos(a), sin(a)) * _rng.randf_range(0.18, 0.56))
	venom_clouds.append({
		"pos": pos, "r": radius, "t": dur, "max_t": dur, "blobs": blobs,
	})
	add_sparks(pos, CardData.COL_POISON, 10, 45.0, 150.0, 0.42)

func add_arcane_nova(pos: Vector2, radius: float = 76.0, col: Color = CardData.COL_GOLD_BRIGHT, dur: float = 0.48) -> void:
	arcane_sigils.append({
		"pos": pos, "r": radius, "col": col, "t": dur, "max_t": dur, "rot": _rng.randf() * TAU,
	})
	add_sparks(pos, col, 10, 75.0, 210.0, 0.34)

func add_quake_slam(pos: Vector2, radius: float = 96.0, col: Color = CardData.COL_AMBER, dur: float = 0.52) -> void:
	var rays: Array[float] = []
	for k in range(7):
		rays.append(float(k) * (TAU / 7.0) + _rng.randf_range(-0.22, 0.22))
	quake_cracks.append({
		"pos": pos, "r": radius, "col": col, "t": dur, "max_t": dur, "rays": rays,
	})
	add_ring(pos, 14.0, radius, col, dur * 0.72, 4.6)
	add_ring(pos, 8.0, radius * 0.65, CardData.COL_GOLD_BRIGHT, dur * 0.52, 2.8)
	add_sparks(pos, col, 16, 100.0, 290.0, 0.40)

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

# 拍桌落牌实体冲击波（石桌微尘圈 + 四向金砂迸射）
func add_card_slam(pos: Vector2, col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	add_ring(pos, 14.0, 74.0, col, 0.30, 3.6)
	add_ring(pos, 8.0, 48.0, Color(0.95, 0.88, 0.72, 0.85), 0.24, 2.0)
	add_sparks(pos, col, 12, 65.0, 195.0, 0.30)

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

# 二阶神兽/三星冠位奥义复古胶片 Cut-in（0.62s 实时演出，不遮挡手牌与主棋盘）
func add_ult_cutin(unit_id: String, true_name: String, ult_name: String, quote: String, accent: Color, star_level: int = 2) -> void:
	ult_cutins.clear()
	ult_cutins.append({
		"uid": unit_id,
		"true_name": true_name,
		"ult_name": ult_name,
		"quote": quote,
		"col": accent,
		"star": star_level,
		"t": 0.0,
		"dur": 0.68 if star_level >= 3 else 0.62,
	})

# 五大二阶神兽专属大招视觉奇观（风暴雷鹰 / 圣殿巨像 / 星界先知 / 蚀毒九首 / 黑曜炽天使）
func add_signature_ult_vfx(unit_id: String, u_pos: Vector2, t_pos: Vector2, star_level: int = 2) -> void:
	var dur := 0.88 if star_level >= 3 else 0.76
	ult_sig_fx.append({
		"uid": unit_id,
		"u_pos": u_pos,
		"t_pos": t_pos,
		"star": star_level,
		"t": dur,
		"max_t": dur,
		"seed": _rng.randi(),
	})
	board_resonance_t = maxf(board_resonance_t, 0.85)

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

	for arr in [projectiles, beams, rings, decals, pillars, chain_links, slash_arcs, frost_novas, venom_clouds, arcane_sigils, quake_cracks, ult_sig_fx]:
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
	for i in range(ult_cutins.size() - 1, -1, -1):
		ult_cutins[i]["t"] = float(ult_cutins[i]["t"]) + real_delta
		if float(ult_cutins[i]["t"]) >= float(ult_cutins[i]["dur"]):
			ult_cutins.remove_at(i)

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
	ci.draw_circle(Vector2(view_w * 0.5, 645.0), 350.0, Color(glow_col.r, glow_col.g, glow_col.b, flicker))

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
		# 妖王降临纵列猩红裂隙光柱（严格对齐棋盘区域，不穿入顶部法器石匾）
		var beam_w := lerpf(118.0, 36.0, prog)
		ci.draw_rect(Rect2(boss_alert_x - beam_w * 0.5, 346.0, beam_w, 600.0), Color(col_r.r, col_r.g, col_r.b, 0.22 * env), true)
		ci.draw_rect(Rect2(boss_alert_x - beam_w * 0.18, 346.0, beam_w * 0.36, 600.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.42 * env * pulse), true)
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

	# 3b. 6 系元素专属特效（剧毒云雾 / 裂地冲击 / 寒霜六棱冰星 / 星穹法阵 / 弧形剑气斩）
	for vc: Dictionary in venom_clouds:
		var prog := clampf(1.0 - float(vc["t"]) / float(vc["max_t"]), 0.0, 1.0)
		var env := clampf(prog / 0.18, 0.0, 1.0) * (1.0 - clampf((prog - 0.55) / 0.45, 0.0, 1.0))
		var p: Vector2 = vc["pos"]
		var rad := float(vc["r"]) * lerpf(0.55, 1.05, prog)
		ci.draw_circle(p, rad, Color(0.14, 0.36, 0.20, 0.22 * env))
		var blobs: Array = vc["blobs"]
		for bi in range(blobs.size()):
			var off: Vector2 = blobs[bi] * rad
			var bp := p + off + Vector2(0.0, -prog * 14.0)
			ci.draw_circle(bp, rad * 0.36, Color(0.38, 0.82, 0.44, 0.28 * env))
			ci.draw_arc(bp, rad * 0.24, 0.0, TAU, 14, Color(0.72, 1.0, 0.68, 0.50 * env), 1.4)

	for qk: Dictionary in quake_cracks:
		var prog := clampf(1.0 - float(qk["t"]) / float(qk["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = qk["pos"]
		var rad := float(qk["r"]) * clampf(prog * 2.4, 0.2, 1.0)
		var col: Color = qk["col"]
		for ang_v in qk["rays"]:
			var ang := float(ang_v)
			var mid := p + Vector2(cos(ang + 0.16), sin(ang + 0.16)) * (rad * 0.52)
			var tip := p + Vector2(cos(ang - 0.08), sin(ang - 0.08)) * rad
			ci.draw_line(p, mid, Color(col.r, col.g, col.b, 0.85 * fade), 3.4 * fade + 1.0)
			ci.draw_line(mid, tip, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.90 * fade), 2.0 * fade + 0.6)

	for fn: Dictionary in frost_novas:
		var prog := clampf(1.0 - float(fn["t"]) / float(fn["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = fn["pos"]
		var rad := float(fn["r"]) * (0.32 + 0.72 * (1.0 - pow(1.0 - prog, 2.2)))
		var rot := float(fn["rot"]) + prog * 1.1
		for k in range(6):
			var a := rot + float(k) * (TAU / 6.0)
			var dir := Vector2(cos(a), sin(a))
			var tip := p + dir * rad
			var b1 := p + dir * (rad * 0.58) + Vector2(-dir.y, dir.x) * (rad * 0.18)
			var b2 := p + dir * (rad * 0.58) - Vector2(-dir.y, dir.x) * (rad * 0.18)
			ci.draw_line(p, tip, Color(0.55, 0.86, 1.0, 0.92 * fade), 2.8 * fade + 0.8)
			ci.draw_line(p + dir * (rad * 0.42), b1, Color(0.84, 0.97, 1.0, 0.85 * fade), 1.8)
			ci.draw_line(p + dir * (rad * 0.42), b2, Color(0.84, 0.97, 1.0, 0.85 * fade), 1.8)
		TarotRenderer.draw_diamond(ci, p, rad * 0.24, Color(0.86, 0.98, 1.0, 0.65 * fade))

	for asig: Dictionary in arcane_sigils:
		var prog := clampf(1.0 - float(asig["t"]) / float(asig["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = asig["pos"]
		var rad := float(asig["r"]) * (0.45 + 0.62 * prog)
		var rot := float(asig["rot"]) + prog * 1.8
		var col: Color = asig["col"]
		ci.draw_arc(p, rad, 0.0, TAU, 32, Color(col.r, col.g, col.b, 0.78 * fade), 2.2)
		for tri_off: float in [0.0, PI / 3.0]:
			var pts := PackedVector2Array()
			for k in range(4):
				var a: float = rot + tri_off + float(k) * (TAU / 3.0)
				pts.append(p + Vector2(cos(a), sin(a)) * rad * 0.88)
			ci.draw_polyline(pts, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * fade), 1.6)

	for sa: Dictionary in slash_arcs:
		var prog := clampf(1.0 - float(sa["t"]) / float(sa["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = sa["pos"]
		var ang := float(sa["ang"])
		var span := float(sa["span"])
		var rad := float(sa["r"]) * lerpf(0.68, 1.18, prog)
		var col: Color = sa["col"]
		var a0 := ang - span * 0.5
		var a1 := ang + span * 0.5
		ci.draw_arc(p, rad, a0, a1, 18, Color(col.r, col.g, col.b, 0.34 * fade), 16.0 * fade + 3.0)
		ci.draw_arc(p, rad, a0, a1, 18, Color(col.r, col.g, col.b, 0.92 * fade), 6.2 * fade + 1.5)
		ci.draw_arc(p, rad * 1.03, a0 + 0.14, a1 - 0.14, 14, Color(1.0, 0.98, 0.90, 0.95 * fade), 2.6 * fade + 0.8)

	# 3c. 五大二阶神兽专属大招奇观
	for sig: Dictionary in ult_sig_fx:
		var prog := clampf(1.0 - float(sig["t"]) / maxf(0.01, float(sig["max_t"])), 0.0, 1.0)
		var env := clampf(prog / 0.14, 0.0, 1.0) * (1.0 if prog < 0.62 else clampf((1.0 - prog) / 0.38, 0.0, 1.0))
		var uid := str(sig["uid"])
		var tp: Vector2 = sig["t_pos"]
		var up: Vector2 = sig["u_pos"]
		var star_sc := 1.20 if int(sig["star"]) >= 3 else 1.0
		var s_seed := int(sig["seed"])
		if uid == "storm_eagle":
			# 天穹冰雷律：旋转极光冰雷漩涡 + 三道落雷 + 冰晶碎镜
			var vr := lerpf(42.0, 168.0 * star_sc, 1.0 - pow(1.0 - prog, 2.0))
			ci.draw_circle(tp, vr * 0.72, Color(0.36, 0.78, 1.0, 0.14 * env))
			for ring_i in range(2):
				var rr := vr * (1.0 - float(ring_i) * 0.34)
				var r_ang := prog * (5.2 if ring_i == 0 else -6.4)
				ci.draw_arc(tp, rr, r_ang, r_ang + PI * 1.35, 28, Color(0.55, 0.90, 1.0, 0.85 * env), 3.6 - float(ring_i))
			for bolt_i in range(3):
				var bx := tp.x + float(bolt_i - 1) * 58.0 * star_sc
				TarotRenderer.draw_lightning(ci, Vector2(bx, 330.0), Vector2(bx, tp.y + 18.0), Color(0.74, 0.95, 1.0, 0.88 * env), 3.6, s_seed + bolt_i * 31)
			for shard_i in range(6):
				var sa_ang := prog * 4.0 + float(shard_i) * (TAU / 6.0)
				var sp := tp + Vector2(cos(sa_ang), sin(sa_ang)) * (vr * 0.88)
				TarotRenderer.draw_diamond(ci, sp, 7.5 * env, Color(0.88, 0.98, 1.0, 0.92 * env))
		elif uid == "colossus":
			# 圣碑镇岳：三座黄金圣殿石碑升腾 + 鎏金圣盾震荡环
			var rise := clampf(prog / 0.24, 0.0, 1.0)
			for pi in range(3):
				var px := tp.x + float(pi - 1) * 64.0 * star_sc
				var ph := (118.0 if pi == 1 else 84.0) * rise * star_sc
				var pw := 22.0 if pi == 1 else 16.0
				var pillar_r := Rect2(px - pw * 0.5, tp.y + 18.0 - ph, pw, ph)
				ci.draw_rect(pillar_r, Color(0.24, 0.16, 0.06, 0.72 * env), true)
				ci.draw_rect(pillar_r, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 * env), false, 2.2)
				ci.draw_line(Vector2(px, pillar_r.position.y + 6.0), Vector2(px, pillar_r.end.y - 6.0), Color(1.0, 0.95, 0.72, 0.75 * env), 2.0)
			var wave_r := lerpf(24.0, 162.0 * star_sc, prog)
			ci.draw_arc(tp, wave_r, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88 * env), 4.2 * (1.0 - prog * 0.5))
			ci.draw_arc(tp, wave_r * 0.68, 0.0, TAU, 28, Color(CardData.COL_AMBER.r, CardData.COL_AMBER.g, CardData.COL_AMBER.b, 0.65 * env), 2.4)
		elif uid == "prophet":
			# 星盘终局演算：巨型液态镜金浑天仪 + 十二星宫刻度 + 棱镜星芒射线
			var ar := lerpf(44.0, 172.0 * star_sc, 1.0 - pow(1.0 - prog, 2.2))
			var rot1 := prog * 2.8
			var rot2 := -prog * 3.6
			ci.draw_circle(tp, ar * 0.88, Color(0.28, 0.22, 0.48, 0.18 * env))
			ci.draw_arc(tp, ar, 0.0, TAU, 44, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.90 * env), 2.8)
			ci.draw_arc(tp, ar * 0.74, 0.0, TAU, 36, Color(0.72, 0.86, 1.0, 0.82 * env), 2.0)
			ci.draw_arc(tp, ar * 0.44, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.78 * env), 1.8)
			for sp_i in range(8):
				var a_sp := rot1 + float(sp_i) * (TAU / 8.0)
				var p_in := tp + Vector2(cos(a_sp), sin(a_sp)) * (ar * 0.44)
				var p_out := tp + Vector2(cos(a_sp), sin(a_sp)) * (ar * 1.08)
				ci.draw_line(p_in, p_out, Color(0.95, 0.88, 0.65, 0.72 * env), 1.6)
				TarotRenderer.draw_diamond(ci, p_out, 5.2 * env, Color(0.84, 0.94, 1.0, 0.95 * env))
			var hex := PackedVector2Array()
			for h_i in range(7):
				var ah := rot2 + float(h_i) * (TAU / 6.0)
				hex.append(tp + Vector2(cos(ah), sin(ah)) * (ar * 0.74))
			ci.draw_polyline(hex, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.76 * env), 1.8)
		elif uid == "plague_hydra":
			# 万毒归流：翡翠金炼金漩涡 + 六道蚀毒蛇影弧线噬咬
			var mr := lerpf(38.0, 158.0 * star_sc, 1.0 - pow(1.0 - prog, 2.0))
			ci.draw_circle(tp, mr * 0.85, Color(0.10, 0.42, 0.22, 0.24 * env))
			for arc_i in range(6):
				var base_a := prog * 3.8 + float(arc_i) * (TAU / 6.0)
				var head_p := tp + Vector2(cos(base_a), sin(base_a)) * (mr * (1.0 - prog * 0.35))
				ci.draw_arc(tp, mr * (0.55 + float(arc_i % 2) * 0.32), base_a - 0.85, base_a, 14, Color(0.42, 0.95, 0.48, 0.85 * env), 3.4)
				TarotRenderer.draw_diamond(ci, head_p, 6.8 * env, Color(0.82, 1.0, 0.64, 0.95 * env))
			ci.draw_arc(tp, mr * 0.98, 0.0, TAU, 32, Color(0.58, 0.94, 0.44, 0.72 * env), 2.2)
		elif uid == "obsidian_seraph":
			# 日蚀终审：黑日蚀环 + 绯红鎏金十字裁决光幕
			var sun_p := Vector2(view_w * 0.5, 452.0)
			var sun_r := lerpf(26.0, 92.0 * star_sc, clampf(prog * 2.1, 0.0, 1.0))
			var beam_w := lerpf(116.0, 26.0, prog) * star_sc
			ci.draw_rect(Rect2(sun_p.x - beam_w * 0.5, 336.0, beam_w, 540.0), Color(0.88, 0.22, 0.16, 0.26 * env), true)
			ci.draw_rect(Rect2(sun_p.x - beam_w * 0.18, 336.0, beam_w * 0.36, 540.0), Color(1.0, 0.86, 0.54, 0.62 * env), true)
			ci.draw_rect(Rect2(48.0, sun_p.y - beam_w * 0.42, view_w - 96.0, beam_w * 0.84), Color(0.88, 0.22, 0.16, 0.24 * env), true)
			ci.draw_rect(Rect2(48.0, sun_p.y - beam_w * 0.14, view_w - 96.0, beam_w * 0.28), Color(1.0, 0.88, 0.60, 0.58 * env), true)
			ci.draw_circle(sun_p, sun_r * 1.38, Color(0.92, 0.24, 0.14, 0.24 * env))
			ci.draw_circle(sun_p, sun_r * 1.12, Color(1.0, 0.78, 0.36, 0.42 * env))
			ci.draw_circle(sun_p, sun_r * 0.76, Color(0.04, 0.02, 0.03, 0.92 * env))
			ci.draw_arc(sun_p, sun_r * 0.78, 0.0, TAU, 36, Color(1.0, 0.88, 0.56, 0.98 * env), 3.4)
			ci.draw_arc(sun_p, sun_r * 1.06, prog * 3.0, prog * 3.0 + PI * 1.5, 32, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.85 * env), 2.4)
			ci.draw_line(up, sun_p, Color(1.0, 0.84, 0.48, 0.52 * env), 2.2)

	# 4. 差异化飞行弹道（冰锥 / 星羽 / 毒液弹 / 金光球）
	for pr: Dictionary in projectiles:
		var prog := clampf(1.0 - float(pr["t"]) / float(pr["max_t"]), 0.0, 1.0)
		var a_pos: Vector2 = pr["a"]
		var b_pos: Vector2 = pr["b"]
		var cur := a_pos.lerp(b_pos, prog)
		var tail := a_pos.lerp(b_pos, maxf(0.0, prog - 0.38))
		var dir := (b_pos - a_pos).normalized() if b_pos.distance_to(a_pos) > 1.0 else Vector2.UP
		var perp := Vector2(-dir.y, dir.x)
		var col: Color = pr["col"]
		var rad: float = float(pr["r"])
		var style := str(pr.get("style", "orb"))
		if style == "ice":
			ci.draw_line(tail, cur, Color(0.55, 0.86, 1.0, 0.40), rad * 1.5)
			var spear := PackedVector2Array([cur + dir * rad * 2.2, cur + perp * rad * 0.85, cur - dir * rad * 1.6, cur - perp * rad * 0.85])
			ci.draw_colored_polygon(spear, Color(0.75, 0.94, 1.0, 0.95))
			ci.draw_polyline(PackedVector2Array([spear[0], spear[1], spear[2], spear[3], spear[0]]), Color(1.0, 1.0, 1.0, 0.90), 1.4)
		elif style == "venom":
			ci.draw_line(tail, cur, Color(0.28, 0.72, 0.34, 0.45), rad * 1.6)
			ci.draw_circle(cur, rad * 1.45, Color(0.20, 0.56, 0.28, 0.42))
			ci.draw_circle(cur, rad * 0.95, Color(0.54, 0.96, 0.52, 0.95))
			ci.draw_circle(cur - dir * rad * 1.1, rad * 0.52, Color(0.72, 1.0, 0.65, 0.75))
		elif style == "feather":
			ci.draw_line(tail, cur, Color(col.r, col.g, col.b, 0.38), rad * 1.3)
			var fpoly := PackedVector2Array([cur + dir * rad * 2.0, cur + perp * rad * 0.95 - dir * rad * 0.3, cur - dir * rad * 1.8, cur - perp * rad * 0.95 - dir * rad * 0.3])
			ci.draw_colored_polygon(fpoly, col)
			ci.draw_line(cur - dir * rad * 1.6, cur + dir * rad * 1.9, Color(1.0, 0.98, 0.88, 0.95), 1.6)
		else:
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
		var cy := 396.0 - prog * 18.0
		var bw := 386.0 * punch
		var bh := 56.0
		var box := Rect2(view_w * 0.5 - bw * 0.5, cy - bh * 0.5, bw, bh)
		TarotRenderer.draw_ornate_panel(ci, box, Color(0.32, 0.09, 0.07, 0.94 * alpha), Color(0.14, 0.04, 0.04, 0.96 * alpha), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), true)
		TarotRenderer.draw_icon_bolt(ci, Vector2(box.position.x + 26.0, cy), 12.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		TarotRenderer.draw_icon_bolt(ci, Vector2(box.end.x - 26.0, cy), 12.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		var txt := "CHAIN ×%d  ·  %.1f倍伤害" % [int(st["lv"]), float(st["mult"])]
		# 连锁是战斗中的第一信息层级，采用 30–36px 粗描边与 1.35→1.0 弹性缩放。
		TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5, cy), txt, int(roundf(30.0 * minf(punch, 1.2))), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.08, 0.02, 0.02, alpha), 2.8)

	# 7b. 融合觉醒 3D 高速反转展示大卡（放大卡面 + 大字号尊称与继承特性）
	for fr: Dictionary in fusion_reveals:
		var u := clampf(float(fr["t"]) / maxf(0.01, float(fr["dur"])), 0.0, 1.0)
		var base_p: Vector2 = fr["pos"]
		var lift := -54.0 - sin(minf(u * 1.4, 1.0) * PI * 0.5) * 34.0
		var cp := Vector2(clampf(base_p.x, 120.0, view_w - 120.0), maxf(240.0, base_p.y + lift))
		var ac: Color = fr["col"]
		var alpha := 1.0 if u < 0.72 else clampf((1.0 - u) / 0.28, 0.0, 1.0)
		var flip_t := clampf((u - 0.14) / 0.36, 0.0, 1.0)
		var sx := maxf(0.06, absf(cos(flip_t * PI)))
		var punch := 1.0 + sin(flip_t * PI) * 0.14
		# 融合揭示卡统一为 220×330 逻辑尺寸，保证竖屏下仍有足够的画面与文字留白。
		var cw := 220.0 * punch * sx
		var ch := 330.0 * punch
		# 背后旋转法阵光环
		var halo_r := lerpf(54.0, 148.0, clampf(u * 1.8, 0.0, 1.0))
		ci.draw_arc(cp, halo_r, 0.0, TAU, 36, Color(ac.r, ac.g, ac.b, 0.55 * alpha), 3.2)
		ci.draw_arc(cp, halo_r * 0.74, 0.0, TAU, 28, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.45 * alpha), 1.9)
		var card_r := Rect2(cp.x - cw * 0.5, cp.y - ch * 0.5, cw, ch)
		if flip_t < 0.5:
			TarotRenderer.draw_card_back(ci, card_r, 0.85)
		else:
			var top_bg := Color(0.28, 0.12, 0.10, 0.96 * alpha) if int(fr["star"]) >= 3 else Color(0.20, 0.16, 0.12, 0.96 * alpha)
			ci.draw_rect(card_r, top_bg, true)
			var uframe := TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
			if uframe != null and sx > 0.18:
				ci.draw_texture_rect(uframe, card_r.grow_individual(8.0 * sx, 10.0, 8.0 * sx, 8.0), false, Color(1.06, 1.02, 0.96, alpha))
			else:
				ci.draw_rect(card_r, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), false, 3.2)
			if sx > 0.32:
				TarotRenderer.draw_guardian(ci, cp + Vector2(0, -18.0), str(fr["to_id"]), 2, 0.0, 0.35 * (1.0 - u), 132.0 * sx, u * 4.0, Vector2.ZERO, ac, int(fr["star"]), [ac, CardData.COL_GOLD_BRIGHT])
				var s_n := int(fr["star"])
				var star_x0 := cp.x - float(s_n - 1) * 18.0 * 0.5
				for k in range(s_n):
					TarotRenderer.draw_icon_star(ci, Vector2(star_x0 + float(k) * 18.0, card_r.position.y + 24.0), 7.6, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
				if sx > 0.62:
					var b_bar := Rect2(card_r.position.x + 8.0, card_r.end.y - 68.0, card_r.size.x - 16.0, 56.0)
					ci.draw_rect(b_bar, Color(0.06, 0.05, 0.04, 0.95 * alpha), true)
					ci.draw_rect(b_bar, Color(ac.r, ac.g, ac.b, 0.90 * alpha), false, 1.6)
					TarotRenderer.draw_text_outlined(ci, font, Vector2(cp.x, b_bar.position.y + 20.0), str(fr["title"]), 26, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.03, 0.02, 0.01, alpha), 2.2)
					TarotRenderer.draw_text_outlined(ci, font, Vector2(cp.x, b_bar.position.y + 47.0), str(fr["sub"]), 18, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha), Color(0.03, 0.02, 0.01, alpha), 1.8)
		# 过零点侧边厚金边 + 破光十字剑芒
		if flip_t > 0.34 and flip_t < 0.66:
			var edge_a := 1.0 - absf(flip_t - 0.5) / 0.16
			ci.draw_rect(Rect2(cp.x - 3.5, cp.y - ch * 0.5, 7.0, ch), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, edge_a), true)
			TarotRenderer.draw_flip_flash(ci, cp, ch, edge_a, CardData.COL_GOLD_BRIGHT)

	# 8. 波次开启 / 妖王降临横幅（置顶于棋盘上沿仪式带 y=318，不与中央交战区及 CHAIN 印记叠罗汉）
	for bn: Dictionary in banners:
		var prog := clampf(1.0 - float(bn["t"]) / float(bn["max_t"]), 0.0, 1.0)
		var alpha := clampf(prog / 0.14, 0.0, 1.0) * (1.0 if prog < 0.72 else clampf((1.0 - prog) / 0.28, 0.0, 1.0))
		var slide := (1.0 - clampf(prog / 0.16, 0.0, 1.0)) * 44.0
		var cy := 318.0
		var band := Rect2(34.0, cy - 42.0, view_w - 68.0, 84.0)
		var ac: Color = bn["col"]
		# 战中横幅采用统一的暗金卷轴底条，避免提示落在细小的顶部盲区。
		TarotRenderer.draw_inscription_banner(ci, band, Color(1.0, 0.94, 0.78, alpha), alpha)
		ci.draw_line(Vector2(band.position.x + 20.0, band.position.y + 4.0), Vector2(band.end.x - 20.0, band.position.y + 4.0), Color(ac.r, ac.g, ac.b, alpha * 0.72), 1.8)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5 - slide, cy - 10.0), str(bn["title"]), 34, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.05, 0.02, 0.02, alpha), 3.0)
		if str(bn["sub"]) != "":
			TarotRenderer.draw_text_outlined(ci, font, Vector2(view_w * 0.5 + slide, cy + 24.0), str(bn["sub"]), 17, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha), Color(0.04, 0.03, 0.03, alpha), 2.0)

	# 9. 二阶神兽/冠位奥义复古胶片 Cut-in（位于棋盘上方 218..332，不遮挡手牌与交战中心）
	for ci_fx: Dictionary in ult_cutins:
		var u := clampf(float(ci_fx["t"]) / maxf(0.01, float(ci_fx["dur"])), 0.0, 1.0)
		var in_e := clampf(u / 0.16, 0.0, 1.0)
		var out_e := 1.0 if u < 0.74 else clampf((1.0 - u) / 0.26, 0.0, 1.0)
		var alpha := in_e * out_e
		var slide_x := (1.0 - pow(in_e, 0.45)) * 110.0 - (1.0 - out_e) * 70.0
		var ac: Color = ci_fx["col"]
		var strip_r := Rect2(0.0, 218.0, view_w, 114.0)
		ci.draw_rect(strip_r, Color(0.06, 0.04, 0.05, 0.90 * alpha), true)
		ci.draw_rect(Rect2(0.0, strip_r.position.y + 12.0, view_w, strip_r.size.y - 24.0), Color(ac.r * 0.22, ac.g * 0.18, ac.b * 0.20, 0.55 * alpha), true)
		ci.draw_line(Vector2(0.0, strip_r.position.y), Vector2(view_w, strip_r.position.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 * alpha), 2.2)
		ci.draw_line(Vector2(0.0, strip_r.end.y), Vector2(view_w, strip_r.end.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 * alpha), 2.2)
		var sprocket_off := fmod(u * 68.0, 24.0)
		for sx_i in range(-1, int(view_w / 24.0) + 2):
			var spx := float(sx_i) * 24.0 + sprocket_off
			ci.draw_rect(Rect2(spx, strip_r.position.y + 3.0, 11.0, 6.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.55 * alpha), true)
			ci.draw_rect(Rect2(spx, strip_r.end.y - 9.0, 11.0, 6.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.55 * alpha), true)
		var p_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % str(ci_fx["uid"]))
		if p_tex != null:
			var pr := Rect2(26.0 - slide_x * 0.65, strip_r.position.y - 36.0, 152.0, 228.0)
			ci.draw_texture_rect(p_tex, Rect2(pr.position + Vector2(6.0, 8.0), pr.size), false, Color(0.0, 0.0, 0.0, 0.45 * alpha))
			ci.draw_texture_rect(p_tex, pr, false, Color(1.06, 1.04, 1.0, alpha))
		var tx := 436.0 + slide_x * 0.45
		var star_tag := "★★★ 冠位奥义" if int(ci_fx["star"]) >= 3 else "★★ 神兽奥义"
		var header_txt := "%s  ·  %s" % [str(ci_fx["true_name"]), star_tag]
		TarotRenderer.draw_text_outlined(ci, font, Vector2(tx, strip_r.position.y + 30.0), header_txt, 17, Color(ac.r, ac.g, ac.b, alpha), Color(0.04, 0.02, 0.02, alpha), 1.8)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(tx, strip_r.position.y + 62.0), str(ci_fx["ult_name"]), 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.05, 0.02, 0.02, alpha), 2.8)
		if str(ci_fx["quote"]) != "":
			TarotRenderer.draw_text_outlined(ci, font, Vector2(tx, strip_r.position.y + 92.0), str(ci_fx["quote"]), 15, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, 0.92 * alpha), Color(0.04, 0.02, 0.02, alpha), 1.6)

# 独立 Additive（BLEND_MODE_ADD）真发光渲染通道：让闪电、圣光柱、连锁网与星尘呈现刺破暗夜的魔法辉晕
func draw_additive_glow(ci: CanvasItem) -> void:
	for pl: Dictionary in pillars:
		var prog := clampf(1.0 - float(pl["t"]) / float(pl["max_t"]), 0.0, 1.0)
		var fade := 1.0 - prog
		var p: Vector2 = pl["pos"]
		var w := lerpf(104.0, 24.0, prog)
		ci.draw_rect(Rect2(p.x - w * 0.5, 0.0, w, p.y + 24.0), Color(0.95, 0.72, 0.26, 0.26 * fade), true)
		ci.draw_circle(p, 58.0 * (0.45 + prog), Color(1.0, 0.86, 0.42, 0.34 * fade))

	for r: Dictionary in rings:
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), 1.0 - pow(1.0 - prog, 2.5))
		var a := (1.0 - prog)
		var col: Color = r["col"]
		ci.draw_arc(r["pos"], rad, 0.0, TAU, 36, Color(col.r, col.g, col.b, a * 0.42), maxf(2.0, float(r["w"]) * 2.2))

	for b: Dictionary in beams:
		var a := clampf(float(b["t"]) / float(b["max_t"]), 0.0, 1.0)
		var col: Color = b["col"]
		if bool(b["jagged"]):
			TarotRenderer.draw_lightning(ci, b["a"], b["b"], Color(col.r, col.g, col.b, a * 0.75), float(b["w"]) * 1.8, int(b["seed"]))
		else:
			ci.draw_line(b["a"], b["b"], Color(col.r, col.g, col.b, a * 0.55), float(b["w"]) * 3.4)

	for cl: Dictionary in chain_links:
		var a := clampf(float(cl["t"]) / maxf(0.01, float(cl["max_t"])), 0.0, 1.0)
		ci.draw_line(cl["a"], cl["b"], Color(1.0, 0.82, 0.35, 0.48 * a), 7.5 * a)
		ci.draw_circle(cl["b"], 22.0 * a, Color(1.0, 0.88, 0.48, 0.36 * a))

	for sp: Dictionary in sparks:
		var a := clampf(float(sp["t"]) / maxf(0.01, float(sp["max_t"])), 0.0, 1.0)
		var col: Color = sp["col"]
		var p: Vector2 = sp["pos"]
		ci.draw_circle(p, float(sp["w"]) * 2.2, Color(col.r, col.g, col.b, 0.36 * a))

	for pr: Dictionary in projectiles:
		var u := clampf(1.0 - float(pr["t"]) / maxf(0.01, float(pr["max_t"])), 0.0, 1.0)
		var cur: Vector2 = (pr["a"] as Vector2).lerp(pr["b"], u)
		var col: Color = pr["col"]
		ci.draw_circle(cur, float(pr["r"]) * 2.4, Color(col.r, col.g, col.b, 0.44))
