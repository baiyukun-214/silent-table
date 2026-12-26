class_name VfxEngine
extends RefCounted

const FxTextures := preload("res://scripts/ui/vfx_textures.gd")

# 信息带在 HUD 下方、第一格上方，不随移动端状态栏二次下移。
const NOTICE_Y := 303.0
const BOARD_TOP := 354.0
const BOARD_BOTTOM := 846.0
const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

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
var shockwaves: Array[Dictionary] = []
var dissolve_bursts: Array[Dictionary] = []
var shader_beams: Array[Dictionary] = []
var board_resonance_t: float = 0.0
var boss_alert_t: float = 0.0
var boss_alert_max: float = 2.0
var boss_alert_x: float = 360.0
var boss_alert_title: String = ""
var boss_alert_sub: String = ""
var boss_phase_t: float = 0.0
var boss_phase_max: float = 0.60
var boss_phase_pos := Vector2.ZERO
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
	shockwaves.clear()
	dissolve_bursts.clear()
	shader_beams.clear()
	board_resonance_t = 0.0
	boss_alert_t = 0.0
	boss_phase_t = 0.0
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

func add_shockwave(pos: Vector2, max_r: float = 0.32, dur: float = 0.44, strength: float = 0.024, col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	shockwaves.append({
		"pos": pos, "max_r": max_r, "t": dur, "max_t": dur,
		"strength": strength, "col": col,
	})
	if shockwaves.size() > 3:
		shockwaves.remove_at(0)

func add_dissolve_burst(pos: Vector2, radius: float = 84.0, core_col: Color = CardData.COL_GOLD_BRIGHT, rim_col: Color = CardData.COL_WAX_LIGHT, dur: float = 0.46) -> void:
	dissolve_bursts.append({
		"pos": pos, "r": radius, "core_col": core_col, "rim_col": rim_col,
		"t": dur, "max_t": dur, "seed": _rng.randf_range(0.0, 100.0),
	})
	if dissolve_bursts.size() > 10:
		dissolve_bursts.remove_at(0)

func add_shader_beam(from_pos: Vector2, to_pos: Vector2, col: Color, dur: float = 0.24, width: float = 20.0, jagged: bool = true) -> void:
	shader_beams.append({
		"a": from_pos, "b": to_pos, "col": col, "t": dur, "max_t": dur,
		"w": width, "jagged": jagged, "seed": _rng.randf_range(0.0, 50.0),
	})
	if shader_beams.size() > 12:
		shader_beams.remove_at(0)

func trigger_boss_alert(col_x: float, title: String, sub: String = "") -> void:
	boss_alert_x = col_x
	boss_alert_title = title
	boss_alert_sub = sub
	boss_alert_max = 2.1
	boss_alert_t = boss_alert_max
	trigger_flash(CardData.COL_WAX_LIGHT, 0.42)
	var origin := Vector2(col_x, BOARD_TOP + 38.0)
	add_shockwave(origin, 0.42, 0.54, 0.028, CardData.COL_WAX_LIGHT)
	add_dissolve_burst(origin, 118.0, CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, 0.56)
	add_sparks(origin, CardData.COL_WAX_LIGHT, 14, 60.0, 175.0, 0.42)
	add_banner(title, "", CardData.COL_WAX_LIGHT, 1.55)

func trigger_boss_phase_warning(pos: Vector2) -> void:
	boss_phase_pos = pos
	boss_phase_max = 0.60
	boss_phase_t = boss_phase_max
	trigger_flash(CardData.COL_WAX_LIGHT, 0.22)
	add_shockwave(pos, 0.34, 0.46, 0.024, CardData.COL_WAX_LIGHT)
	add_dissolve_burst(pos, 108.0, CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, 0.48)
	add_sparks(pos, CardData.COL_WAX_LIGHT, 18, 90.0, 260.0, 0.34)

func add_chain_link(from_pos: Vector2, to_pos: Vector2, dur: float = 0.68) -> void:
	chain_links.append({
		"a": from_pos, "b": to_pos, "t": dur, "max_t": dur,
	})
	add_shader_beam(from_pos, to_pos, CardData.COL_GOLD_BRIGHT, minf(dur, 0.42), 22.0, true)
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
	add_shader_beam(from, to, col, dur, maxf(14.0, width * 5.2), jagged)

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
	add_dissolve_burst(pos, 64.0, col, CardData.COL_BRASS, 0.32)
	add_sparks(pos, col, 12, 65.0, 195.0, 0.30)

func add_fusion_pillar(pos: Vector2, title: String) -> void:
	pillars.append({"pos": pos, "t": 0.38, "max_t": 0.38, "title": title})
	add_shockwave(pos, 0.36, 0.46, 0.025, CardData.COL_GOLD_BRIGHT)
	add_dissolve_burst(pos, 116.0, CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, 0.50)
	add_ring(pos, 16.0, 93.0, CardData.COL_UI_PRIMARY, 0.40, 2.5)
	add_sparks(pos, CardData.COL_UI_PRIMARY, 16, 80.0, 215.0, 0.38)
	trigger_flash(CardData.COL_GOLD_FX, 0.28)

# 融合揭示卡只保留卡名与星阶。
func add_fusion_reveal(pos: Vector2, from_id: String, to_visual_id: String, title: String, subtitle: String, star_level: int, accent_col: Color) -> void:
	fusion_reveals.append({
		"pos": pos, "from_id": from_id, "to_id": to_visual_id,
		"title": title, "sub": subtitle, "star": star_level,
		"col": accent_col, "t": 0.0, "dur": 0.82,
	})

func add_death_burst(pos: Vector2, is_boss: bool = false) -> void:
	add_decal(pos, 52.0 if is_boss else 28.0, Color(0.05, 0.04, 0.04, 0.68), 2.4 if is_boss else 1.3)
	add_dissolve_burst(pos, 136.0 if is_boss else 66.0, CardData.COL_GOLD_BRIGHT if is_boss else CardData.COL_AMBER, CardData.COL_WAX_LIGHT if is_boss else CardData.COL_WAX, 0.54 if is_boss else 0.34)
	add_ring(pos, 12.0, 130.0 if is_boss else 54.0, CardData.COL_WAX_LIGHT if is_boss else CardData.COL_GOLD_FX, 0.45 if is_boss else 0.24, 4.5 if is_boss else 2.6)
	add_sparks(pos, Color("1A1614"), 18 if is_boss else 9, 80.0, 260.0, 0.42)
	add_sparks(pos, CardData.COL_GOLD_FX if is_boss else CardData.COL_AMBER, 16 if is_boss else 6, 110.0, 300.0, 0.36)
	if is_boss:
		add_shockwave(pos, 0.46, 0.56, 0.032, CardData.COL_WAX_LIGHT)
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

# 奥义特写与连锁共享信息带，互相避让。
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
	var ult_col := CardData.COL_GOLD_BRIGHT
	if unit_id == "storm_eagle":
		ult_col = CardData.COL_ICE
	elif unit_id == "plague_hydra":
		ult_col = CardData.COL_POISON
	elif unit_id == "obsidian_seraph":
		ult_col = CardData.COL_WAX_LIGHT
	add_shockwave(t_pos, 0.40 if star_level >= 3 else 0.32, 0.48, 0.028 if star_level >= 3 else 0.022, ult_col)
	add_dissolve_burst(t_pos, 128.0 if star_level >= 3 else 102.0, CardData.COL_GOLD_BRIGHT, ult_col, 0.52)
	board_resonance_t = maxf(board_resonance_t, 0.85)

func update(delta: float, real_delta: float, view_w: float, view_h: float) -> void:
	if screen_flash_t > 0.0:
		screen_flash_t = maxf(0.0, screen_flash_t - real_delta)
	if board_resonance_t > 0.0:
		board_resonance_t = maxf(0.0, board_resonance_t - real_delta)
	if boss_alert_t > 0.0:
		boss_alert_t = maxf(0.0, boss_alert_t - real_delta)
	if boss_phase_t > 0.0:
		boss_phase_t = maxf(0.0, boss_phase_t - real_delta)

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

	for arr in [projectiles, beams, rings, decals, pillars, chain_links, slash_arcs, frost_novas, venom_clouds, arcane_sigils, quake_cracks, ult_sig_fx, shockwaves, dissolve_bursts, shader_beams]:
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
func draw_background_fx(ci: CanvasItem, view_w: float, view_h: float, global_time: float, wave: int = 1, particle_limit: int = -1) -> void:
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
		var rain_count := rain_streaks.size() if particle_limit < 0 else mini(particle_limit, rain_streaks.size())
		for ri in range(rain_count):
			var rs: Dictionary = rain_streaks[ri]
			var p: Vector2 = rs["pos"]
			var l: float = float(rs["len"])
			var ra: float = float(rs["alpha"])
			ci.draw_line(p, p + Vector2(-l * 0.22, l), Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, ra), 1.1)

	# 漂浮的暗金尘埃 / 绯红余烬微粒（软光斑 + 星芒贴图，告别死板圆点）
	var glow_tex := FxTextures.soft_glow()
	var star_tex := FxTextures.star_flare()
	var mote_count := motes.size() if particle_limit < 0 else mini(particle_limit, motes.size())
	for mi in range(mote_count):
		var m: Dictionary = motes[mi]
		var tw := 0.65 + 0.35 * sin(float(m["phase"]) * 2.2)
		var base_c := CardData.COL_GOLD_FX if bool(m["gold"]) else CardData.COL_IVORY
		if wave >= 8 and not bool(m["gold"]):
			base_c = CardData.COL_WAX_LIGHT
		elif wave >= 4 and not bool(m["gold"]):
			base_c = CardData.COL_AMBER
		var a := float(m["alpha"]) * tw * (1.25 if wave >= 4 else 1.0)
		var mp: Vector2 = m["pos"]
		var mr := float(m["r"]) * 3.4
		ci.draw_texture_rect(glow_tex, Rect2(mp - Vector2(mr, mr), Vector2(mr * 2.0, mr * 2.0)), false, Color(base_c.r, base_c.g, base_c.b, minf(0.65, a * 0.72)))
		if bool(m["gold"]) and tw > 0.82:
			var sr := mr * 1.15
			ci.draw_texture_rect(star_tex, Rect2(mp - Vector2(sr, sr), Vector2(sr * 2.0, sr * 2.0)), false, Color(1.0, 0.95, 0.78, minf(0.75, a)))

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

func draw_combat_fx(ci: CanvasItem, font: Font, view_w: float, _view_h: float, _top_offset: float = 0.0, include_notices: bool = true) -> void:
	if boss_phase_t > 0.0:
		var phase_u := clampf(1.0 - boss_phase_t / maxf(0.01, boss_phase_max), 0.0, 1.0)
		var phase_env := clampf(phase_u / 0.16, 0.0, 1.0) * clampf((1.0 - phase_u) / 0.28, 0.0, 1.0)
		var phase_r := lerpf(24.0, 115.0, 1.0 - pow(1.0 - phase_u, 2.0))
		var warning_at := boss_phase_pos
		warning_at.y = clampf(warning_at.y, BOARD_TOP + phase_r, BOARD_BOTTOM - phase_r)
		ci.draw_arc(warning_at, phase_r, -PI * 0.10, PI * 1.10, 36, Color(CardData.COL_UI_DANGER, phase_env * 0.78), 3.0, true)
		ci.draw_arc(warning_at, phase_r * 0.79, PI * 0.74, PI * 1.82, 24, Color(CardData.COL_UI_PRIMARY, phase_env * 0.58), 1.5, true)
	if boss_alert_t > 0.0:
		var prog := clampf(1.0 - boss_alert_t / maxf(0.01, boss_alert_max), 0.0, 1.0)
		var env := smoothstep(0.0, 0.08, prog) * (1.0 - smoothstep(0.28, 0.76, prog))
		# 用两侧短弧指示妖王入场列，保留中间立绘和血条。
		var origin := Vector2(boss_alert_x, BOARD_TOP + 42.0)
		for angle: float in [0.0, PI]:
			var radius := lerpf(45.0, 66.0, 1.0 - pow(1.0 - prog, 3.0))
			ci.draw_arc(origin, radius, angle - 0.60, angle + 0.60, 16, Color(CardData.COL_UI_DANGER, env * 0.84), 2.4, true)
			TarotRenderer.draw_diamond(ci, origin + Vector2(cos(angle) * radius, 0.0), 4.0, Color(CardData.COL_UI_PRIMARY, env))
	for pl: Dictionary in pillars:
		var fade := clampf(float(pl["t"]) / float(pl["max_t"]), 0.0, 1.0)
		ci.draw_circle(pl["pos"], 40.0, Color(CardData.COL_UI_PRIMARY, 0.13 * fade))

	var ring_tex := FxTextures.rune_ring()
	var smoke_tex := FxTextures.smoke_puff()
	var glow_tex := FxTextures.soft_glow()
	var star_tex := FxTextures.star_flare()

	# 2. 羽化符文扩散环（先暗墨托底再柔光环，取代生硬双线圆弧）
	for r: Dictionary in rings:
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var ease_out := 1.0 - pow(1.0 - prog, 2.5)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ease_out)
		var a := (1.0 - prog)
		var col: Color = r["col"]
		var rp: Vector2 = r["pos"]
		var rr := rad * 1.24
		ci.draw_texture_rect(smoke_tex, Rect2(rp - Vector2(rr * 0.85, rr * 0.85), Vector2(rr * 1.7, rr * 1.7)), false, Color(0.05, 0.04, 0.04, a * 0.14))
		ci.draw_texture_rect(ring_tex, Rect2(rp - Vector2(rr, rr), Vector2(rr * 2.0, rr * 2.0)), false, Color(col.r, col.g, col.b, a * 0.45))

	# 3. 轻量核心电弧骨架（主外焰交由 VfxShaderLayer 的双层噪声滚动 Shader 渲染）
	for b: Dictionary in beams:
		var a := clampf(float(b["t"]) / float(b["max_t"]), 0.0, 1.0)
		var col: Color = b["col"]
		if bool(b["jagged"]):
			TarotRenderer.draw_lightning(ci, b["a"], b["b"], Color(1.0, 0.98, 0.90, a * 0.78), float(b["w"]) * 0.55, int(b["seed"]))
		else:
			ci.draw_line(b["a"], b["b"], Color(1.0, 0.98, 0.92, a * 0.82), float(b["w"]) * 0.48)
		var end_r := maxf(14.0, float(b["w"]) * 4.5) * a
		ci.draw_texture_rect(star_tex, Rect2(b["b"] - Vector2(end_r, end_r), Vector2(end_r * 2.0, end_r * 2.0)), false, Color(col.r, col.g, col.b, a * 0.85))

	# 3b. 6 系元素专属特效（软烟雾毒云 / 裂地冲击 / 寒霜六棱冰星 / 星穹法阵 / 弧形剑气斩）
	for vc: Dictionary in venom_clouds:
		var prog := clampf(1.0 - float(vc["t"]) / float(vc["max_t"]), 0.0, 1.0)
		var env := clampf(prog / 0.18, 0.0, 1.0) * (1.0 - clampf((prog - 0.55) / 0.45, 0.0, 1.0))
		var p: Vector2 = vc["pos"]
		var rad := float(vc["r"]) * lerpf(0.62, 1.12, prog)
		ci.draw_texture_rect(smoke_tex, Rect2(p - Vector2(rad * 1.1, rad * 1.1), Vector2(rad * 2.2, rad * 2.2)), false, Color(0.06, 0.18, 0.10, 0.42 * env))
		var blobs: Array = vc["blobs"]
		for bi in range(blobs.size()):
			var off: Vector2 = blobs[bi] * rad
			var bp := p + off + Vector2(0.0, -prog * 16.0)
			var br := rad * 0.56
			ci.draw_texture_rect(smoke_tex, Rect2(bp - Vector2(br, br), Vector2(br * 2.0, br * 2.0)), false, Color(0.28, 0.78, 0.38, 0.36 * env))
			ci.draw_texture_rect(glow_tex, Rect2(bp - Vector2(br * 0.55, br * 0.55), Vector2(br * 1.1, br * 1.1)), false, Color(0.68, 1.0, 0.62, 0.28 * env))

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
				TarotRenderer.draw_lightning(ci, Vector2(bx, BOARD_TOP), Vector2(bx, tp.y + 18.0), Color(0.74, 0.95, 1.0, 0.88 * env), 3.6, s_seed + bolt_i * 31)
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
			var sun_p := Vector2(view_w * 0.5, 514.0)
			var sun_r := lerpf(26.0, 92.0 * star_sc, clampf(prog * 2.1, 0.0, 1.0))
			for axis in [Vector2.RIGHT, Vector2.DOWN]:
				var arm: Vector2 = axis * (sun_r + 36.0)
				ci.draw_line(sun_p - arm, sun_p + arm, Color(CardData.COL_UI_DANGER, 0.25 * env), 8.0, true)
				ci.draw_line(sun_p - arm, sun_p + arm, Color(CardData.COL_UI_PRIMARY, 0.68 * env), 1.8, true)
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

	# 5. 方向性针芒火花拖尾（流星贴图 quad，不改动 CanvasItem 变换栈以保留震屏偏移）
	var streak_tex := FxTextures.spark_streak()
	var streak_uvs := PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)])
	for s: Dictionary in sparks:
		var a := clampf(float(s["t"]) / float(s["max_t"]), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var dir := vel.normalized() if vel.length_squared() > 1.0 else Vector2.UP
		var perp := Vector2(-dir.y, dir.x)
		var slen := float(s["len"]) * (0.75 + 0.55 * a)
		var half_w := float(s["w"]) * 1.5
		var p_tail := pos - dir * slen
		var p_head := pos + dir * (slen * 0.45)
		var pts := PackedVector2Array([
			p_tail - perp * half_w,
			p_head - perp * half_w,
			p_head + perp * half_w,
			p_tail + perp * half_w,
		])
		var tint := Color(col.r, col.g, col.b, a * 0.92)
		ci.draw_polygon(pts, PackedColorArray([tint, tint, tint, tint]), streak_uvs, streak_tex)

	# 瞬时色温变化，保持道心、手牌和操作栏原色。
	if screen_flash_t > 0.0:
		var fa := minf(screen_flash_t * 0.16, 0.055)
		ci.draw_rect(Rect2(0.0, BOARD_TOP, view_w, BOARD_BOTTOM - BOARD_TOP), Color(screen_flash_col, fa))
	if include_notices:
		draw_combat_notices(ci, font, view_w)

func draw_combat_notices(ci: CanvasItem, font: Font, view_w: float) -> void:
	if not fusion_reveals.is_empty():
		_draw_fusion_reveal(ci, font, view_w, fusion_reveals.back())
		return
	# 融合 > 奥义、连锁 > 开波或妖王。共存时左右分区，动画也不跨区。
	var has_chain := not chain_stamps.is_empty()
	var has_cutin := not ult_cutins.is_empty()
	var center := Vector2(view_w * 0.5, NOTICE_Y)
	if not has_cutin and not has_chain and not banners.is_empty():
		var banner: Dictionary = banners.back()
		var u := 1.0 - float(banner["t"]) / float(banner["max_t"])
		var fade := smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.73, 1.0, u))
		var tint := CardData.COL_UI_TEXT.lerp(banner["col"], 0.22)
		TarotRenderer.draw_inscription_banner(ci, Rect2(center - Vector2(225, 26), Vector2(450, 52)), tint, fade)
		TarotRenderer.draw_text_fit(ci, font, center, str(banner["title"]), 332.0, 27, Color(CardData.COL_UI_TEXT, fade), 17, 1.8)
	if has_chain:
		var stamp: Dictionary = chain_stamps.back()
		var u := 1.0 - float(stamp["t"]) / float(stamp["max_t"])
		var fade := 1.0 - smoothstep(0.65, 1.0, u)
		var crest := Vector2(view_w - 169.0, NOTICE_Y) if has_cutin else center
		var half_w := 117.0 if has_cutin else 162.0
		var tint := CardData.COL_UI_TEXT.lerp(CardData.COL_UI_DANGER, 0.46)
		TarotRenderer.draw_inscription_banner(ci, Rect2(crest - Vector2(half_w, 25), Vector2(half_w * 2.0, 50)), tint, fade)
		var label := "CHAIN ×%d" % int(stamp["lv"])
		var ink := CardData.COL_UI_TEXT.lerp(CardData.COL_UI_PRIMARY, smoothstep(0.0, 0.18, u))
		TarotRenderer.draw_text_fit(ci, font, crest, label, half_w * 1.52, 25 if has_cutin else 30, Color(ink, fade), 19, 1.7)
	if has_cutin:
		var cutin: Dictionary = ult_cutins.back()
		var u := float(cutin["t"]) / float(cutin["dur"])
		var enter := smoothstep(0.0, 0.16, u)
		var fade := enter * (1.0 - smoothstep(0.74, 1.0, u))
		var mark := Vector2(229.0, NOTICE_Y) if has_chain else center
		TarotRenderer.draw_inscription_banner(ci, Rect2(mark - Vector2(177, 26), Vector2(354, 52)), CardData.COL_UI_TEXT, fade)
		var uid := str(cutin["uid"])
		var art := TarotRenderer.unit_texture(uid, int(cutin["star"]))
		if art != null:
			# 沿脸部取横向特写，图像上下界与卷轴平齐。
			var portrait := Rect2(mark.x - 143.0 - (1.0 - enter) * 14.0, mark.y - 31.0, 104.0, 62.0)
			_draw_cutin_portrait(ci, art, uid, portrait, fade)
		var text_at := mark + Vector2(49.0 + (1.0 - enter) * 8.0, 0.0)
		TarotRenderer.draw_text_fit(ci, font, text_at, str(cutin["ult_name"]), 180.0, 26, Color(CardData.COL_UI_PRIMARY, fade), 16, 1.6)

func _draw_cutin_portrait(ci: CanvasItem, art: Texture2D, uid: String, rect: Rect2, fade: float) -> void:
	# 只羽化四周，避免立绘裁成一块矩形贴纸。
	var face := CardShowcase.portrait_focus(uid, art)
	var focus := Vector2(face.x, face.y)
	var zoom := 1.20 if uid == "prophet" else 1.85
	if CardShowcase.is_crown_portrait(art):
		zoom *= 0.94
	var scale := rect.size.x / float(art.get_width()) * zoom
	var inner := rect.grow_individual(-14, -9, -14, -9)
	var ink := Color(Color.WHITE, fade)
	var clear := Color(Color.WHITE, 0.0)
	var origin := art.get_size() * focus - rect.get_center() / scale
	ci.draw_texture_rect_region(art, inner, Rect2(origin + inner.position / scale, inner.size / scale), ink)
	var colors := PackedColorArray([clear, clear, ink, ink])
	const CORNERS := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in range(4):
		var a: Vector2 = CORNERS[i]
		var b: Vector2 = CORNERS[(i + 1) % 4]
		var corners := PackedVector2Array([rect.get_support(a), rect.get_support(b), inner.get_support(b), inner.get_support(a)])
		var uvs := PackedVector2Array()
		for point in corners:
			uvs.append((origin + point / scale) / art.get_size())
		ci.draw_polygon(corners, colors, uvs, art)

func _draw_fusion_reveal(ci: CanvasItem, font: Font, view_w: float, fr: Dictionary) -> void:
	var u := float(fr["t"]) / float(fr["dur"])
	var fade := 1.0 - smoothstep(0.74, 1.0, u)
	var flip := smoothstep(0.03, 0.42, u)
	var sx := maxf(0.035, absf(cos(flip * PI)))
	var base: Vector2 = fr["pos"]
	var cp := Vector2(clampf(base.x, 104.0, view_w - 104.0), clampf(base.y - 54.0, BOARD_TOP + 135.0, BOARD_BOTTOM - 135.0))
	cp.y += 6.0 * (1.0 - smoothstep(0.0, 0.44, u))
	var size := Vector2(164.0 * sx, 246.0)
	var card := Rect2(cp - size * 0.5, size)
	if flip < 0.5:
		TarotRenderer.draw_card_back(ci, card)
		return
	var frame := TarotRenderer.get_tex("res://assets/ui/card_base_t2.png")
	if frame != null:
		ci.draw_texture_rect(frame, card, false, Color(Color.WHITE, fade))
	var uid := str(fr["to_id"])
	var star := int(fr["star"])
	var tex := TarotRenderer.unit_texture(uid, star)
	if tex != null:
		var src := TarotRenderer.guardian_source_rect(uid, tex)
		var height := minf(183.0, 150.0 * src.size.y / src.size.x)
		var body_size := Vector2(height * src.size.x / src.size.y * sx, height)
		var body := Rect2(cp - body_size * 0.5 - Vector2(0, 3), body_size)
		ci.draw_texture_rect_region(tex, body, src, Color(Color.WHITE, fade))
	if sx > 0.72:
		var ink := Color(CardData.COL_UI_PRIMARY, fade * smoothstep(0.72, 1.0, sx))
		for k in range(star):
			var dx := (float(k) - float(star - 1) * 0.5) * 19.0
			TarotRenderer.draw_icon_star(ci, cp + Vector2(dx, -101), 7.0, ink)
		TarotRenderer.draw_text_fit(ci, font, cp + Vector2(0, 96), str(fr["title"]), size.x - 18.0, 21, ink, 14, 1.8)

# 加法混合通道只补局部辉光。
func draw_additive_glow(ci: CanvasItem) -> void:
	var glow_tex := FxTextures.soft_glow()
	var star_tex := FxTextures.star_flare()
	var ring_tex := FxTextures.rune_ring()

	for pl: Dictionary in pillars:
		var fade := clampf(float(pl["t"]) / float(pl["max_t"]), 0.0, 1.0)
		var pp: Vector2 = pl["pos"]
		var gr := 78.0 * (1.2 - 0.3 * fade)
		ci.draw_texture_rect(glow_tex, Rect2(pp - Vector2(gr, gr), Vector2(gr * 2.0, gr * 2.0)), false, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.34 * fade))
		ci.draw_texture_rect(star_tex, Rect2(pp - Vector2(gr * 0.9, gr * 0.9), Vector2(gr * 1.8, gr * 1.8)), false, Color(1.0, 0.96, 0.82, 0.42 * fade))

	for r: Dictionary in rings:
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), 1.0 - pow(1.0 - prog, 2.5))
		if float(r["pos"].y) - rad < BOARD_TOP:
			continue
		var a := (1.0 - prog)
		var col: Color = r["col"]
		var rp: Vector2 = r["pos"]
		var rr := rad * 1.28
		ci.draw_texture_rect(ring_tex, Rect2(rp - Vector2(rr, rr), Vector2(rr * 2.0, rr * 2.0)), false, Color(col.r, col.g, col.b, a * 0.13))

	for cl: Dictionary in chain_links:
		var a := clampf(float(cl["t"]) / maxf(0.01, float(cl["max_t"])), 0.0, 1.0)
		var bp: Vector2 = cl["b"]
		var sr := 34.0 * a
		ci.draw_texture_rect(star_tex, Rect2(bp - Vector2(sr, sr), Vector2(sr * 2.0, sr * 2.0)), false, Color(1.0, 0.90, 0.52, 0.62 * a))

	for sp: Dictionary in sparks:
		var a := clampf(float(sp["t"]) / maxf(0.01, float(sp["max_t"])), 0.0, 1.0)
		var col: Color = sp["col"]
		var p: Vector2 = sp["pos"]
		if p.y < BOARD_TOP:
			continue
		var sr := float(sp["w"]) * 4.2
		ci.draw_texture_rect(glow_tex, Rect2(p - Vector2(sr, sr), Vector2(sr * 2.0, sr * 2.0)), false, Color(col.r, col.g, col.b, 0.28 * a))

	for pr: Dictionary in projectiles:
		var u := clampf(1.0 - float(pr["t"]) / maxf(0.01, float(pr["max_t"])), 0.0, 1.0)
		var cur: Vector2 = (pr["a"] as Vector2).lerp(pr["b"], u)
		var col: Color = pr["col"]
		var gr := float(pr["r"]) * 3.8
		ci.draw_texture_rect(glow_tex, Rect2(cur - Vector2(gr, gr), Vector2(gr * 2.0, gr * 2.0)), false, Color(col.r, col.g, col.b, 0.56))
		var sr := gr * 0.68
		ci.draw_texture_rect(star_tex, Rect2(cur - Vector2(sr, sr), Vector2(sr * 2.0, sr * 2.0)), false, Color(1.0, 0.98, 0.90, 0.45))
