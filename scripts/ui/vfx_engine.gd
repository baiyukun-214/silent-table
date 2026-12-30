class_name VfxEngine
extends RefCounted

signal projectile_arrived(enemy: Dictionary, before: Dictionary)

const StrikeArt = preload("res://scripts/ui/strike_art.gd")
const FxTextures := preload("res://scripts/ui/vfx_textures.gd")

# 信息带在 HUD 下方、第一格上方，不随移动端状态栏二次下移。
const NOTICE_Y := 303.0
const BOARD_TOP := 180.0
const BOARD_BOTTOM := 948.0
const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

var foes := preload("res://scripts/ui/enemy_motion.gd").new()
var motes: Array[Dictionary] = []
var rain_streaks: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
# 接触后只留下最后一小段轨迹，不再持有敌人或命中前的快照。
var _afterstrokes: Array[Dictionary] = []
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
var cinder_hits: Array[Dictionary] = []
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
var reduced_motion: bool = false
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	_rng.randomize()
	init_motes(720.0, 1280.0)

func reset(view_w: float, view_h: float) -> void:
	foes.reset()
	projectiles.clear()
	_afterstrokes.clear()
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
	cinder_hits.clear()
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
	if reduced_motion:
		return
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

func trigger_boss_alert(col_x: float, title: String, sub: String = "", show_banner: bool = true) -> void:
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
	if show_banner:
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
	board_resonance_t = maxf(board_resonance_t, 0.95)

func add_projectile(from: Vector2, to: Vector2, col: Color, dur: float = 0.14, radius: float = 6.0, style: String = "orb", target: Dictionary = {}, before: Dictionary = {}) -> void:
	var terminal := bool(target.get("dead", false))
	var tracked := not target.is_empty() and foes.await_contact(target, dur)
	if terminal and not tracked:
		add_beam(from, to, col, 0.10, 2.2, false)
		return
	# 同一发奥义散射多枚弹体，出手处只画一个金印。
	var first := true
	if not projectiles.is_empty():
		var last := projectiles.back() as Dictionary
		first = last.a != from or last.t < last.max_t
	projectiles.append({
		"target": target, "before": before, "terminal": terminal,
		"a": from, "b": to, "col": col, "style": style, "release": first,
		"t": dur, "max_t": dur, "r": radius,
	})

func pending_visual(enemy: Dictionary) -> Dictionary:
	for shot: Dictionary in projectiles:
		if is_same(shot.target, enemy):
			return shot.before
	return {}

func _update_projectiles(delta: float) -> void:
	if delta <= 0.0:
		return
	for i in range(projectiles.size() - 1, -1, -1):
		var shot := projectiles[i]
		var enemy: Dictionary = shot.target
		if enemy.get("dead", false) and not shot.terminal:
			projectiles.remove_at(i)
			continue
		shot.b = enemy.get("pos", shot.b)
		shot.t -= delta
		if shot.t > 0.0:
			continue
		projectiles.remove_at(i)
		if not enemy.is_empty():
			projectile_arrived.emit(enemy, shot.before)
		var p: Vector2 = shot.b
		if reduced_motion:
			# 命中停顿和生命条仍按同一时钟推进，关闭飞散及扩张光圈。
			continue
		# 沿最后一段切线收尾，避免曲线毒弹命中时突然折向发射点。
		_add_afterstroke(StrikeArt.point(shot, 0.73), p, shot.col, 0.088, 2.7)
		if shot.style == "twin":
			_add_afterstroke(StrikeArt.point(shot, 0.73, -1.0), p, shot.col, 0.088, 2.7)
		match shot.style:
			"ice": add_frost_burst(p, 52, 0.33, (shot.a as Vector2).direction_to(p))
			"venom", "twin": add_venom_cloud(p, 58 if shot.style == "twin" else 47, 0.40)
			"leaf": add_arcane_nova(p, 39, CardData.COL_AMBER, 0.27)
			"star": add_arcane_nova(p, 56, shot.col, 0.34)
			"feather": add_sparks(p, shot.col, 8, 95, 210, 0.26)
			_: _flare_hit(p, shot.col)

func _add_afterstroke(origin: Vector2, hit: Vector2, col: Color, duration: float, width: float) -> void:
	if reduced_motion or hit.distance_squared_to(origin) < 64.0:
		return
	if _afterstrokes.size() >= 10:
		_afterstrokes.pop_front()
	_afterstrokes.append({"a": origin, "b": hit, "col": col, "w": width, "t": duration, "max_t": duration})

# Place the midpoint of the cut on the hit, even outside the caster's own cell.
func add_melee_strike(uid: String, origin: Vector2, hit: Vector2, tone: Color, scale: float, area: float) -> void:
	var aim := origin.direction_to(hit)
	if aim.is_zero_approx():
		aim = Vector2.UP
	# 一笔从武器指向落点，近战出手和敌人身上的刃弧接在一起。
	_add_afterstroke(origin + aim * 9.0, hit, tone, 0.135, 5.6 * scale)
	if reduced_motion:
		add_blade_arc(hit - aim * 32.0, aim.angle(), 32.0, tone, 0.17, 1.2)
		return
	match uid:
		"knight":
			var blade := aim.rotated(-0.42)
			add_blade_arc(hit - blade * 56, blade.angle(), 56, tone, 0.22, 1.87)
			add_sparks(hit, CardData.COL_GOLD_BRIGHT, 7, 85, 210, 0.22)
		"gargoyle":
			add_quake_slam(hit, 55 * scale, tone, 0.33)
			# Paired stone talons.
			for side: float in [-1, 1]:
				var claw := aim.rotated(0.55 * side)
				add_blade_arc(hit - claw * 39, claw.angle(), 39, CardData.COL_IVORY, 0.23, side * 1.7)
		"colossus":
			add_quake_slam(hit, maxf(58.0, area * 0.85) * scale, tone, 0.38)
			add_shockwave(hit, 0.11, 0.25, 0.008, tone)

func add_cinder_slash(origin: Vector2, hit: Vector2, scale: float, ultimate: bool = false) -> void:
	# A simultaneous ultimate supersedes the local embers.
	for i in range(cinder_hits.size() - 1, -1, -1):
		if hit.distance_squared_to(cinder_hits[i].pos) < 25:
			cinder_hits.remove_at(i)
	if cinder_hits.size() >= 4:
		cinder_hits.pop_front()
	var dur := 0.49 if ultimate else 0.36
	var r := (54 if ultimate else 34) * scale
	cinder_hits.append({"pos": hit, "r": r, "t": dur, "max_t": dur})
	if not ultimate:
		var d := Vector2.from_angle((hit - origin).angle() + 0.28)
		add_blade_arc(hit - d * 62, d.angle(), 62, CardData.COL_WAX_LIGHT, 0.24, 1.91)

func add_blade_arc(pos: Vector2, aim_angle: float, radius: float, col: Color, dur: float = 0.30, arc_span: float = 1.65) -> void:
	if slash_arcs.size() >= 10:
		slash_arcs.pop_front()
	slash_arcs.append({
		"pos": pos, "ang": aim_angle, "r": radius, "col": col,
		"span": arc_span, "t": dur, "max_t": dur,
	})
	add_sparks(pos + Vector2.from_angle(aim_angle) * radius * 0.9, col, 4, 90.0, 240.0, 0.28)

func add_frost_burst(pos: Vector2, radius: float = 68.0, dur: float = 0.44, aim := Vector2.ZERO) -> void:
	if frost_novas.size() >= 8:
		frost_novas.pop_front()
	frost_novas.append({
		"aim": aim,
		"pos": pos, "r": radius, "t": dur, "max_t": dur, "rot": _rng.randf() * TAU,
	})
	add_sparks(pos, CardData.COL_ICE.lightened(0.36), 6, 75.0, 215.0, 0.28)

func add_venom_cloud(pos: Vector2, radius: float = 72.0, dur: float = 0.78) -> void:
	if venom_clouds.size() >= 8:
		venom_clouds.pop_front()
	var blobs: Array[Vector2] = []
	for _k in range(6):
		var a := _rng.randf() * TAU
		blobs.append(Vector2(cos(a), sin(a)) * _rng.randf_range(0.18, 0.56))
	venom_clouds.append({
		"pos": pos, "r": radius, "t": dur, "max_t": dur, "blobs": blobs,
	})
	add_sparks(pos, CardData.COL_POISON, 4, 62.0, 140.0, 0.24)

func add_arcane_nova(pos: Vector2, radius: float = 76.0, col: Color = CardData.COL_GOLD_BRIGHT, dur: float = 0.48) -> void:
	arcane_sigils.append({
		"pos": pos, "r": radius, "col": col, "t": dur, "max_t": dur, "rot": _rng.randf() * TAU,
	})
	add_sparks(pos, col, 10, 75.0, 210.0, 0.34)

func add_quake_slam(pos: Vector2, radius: float = 96.0, col: Color = CardData.COL_AMBER, dur: float = 0.52) -> void:
	if quake_cracks.size() >= 6:
		quake_cracks.pop_front()
	var rays: Array[float] = []
	for k in range(7):
		rays.append(float(k) * (TAU / 7.0) + _rng.randf_range(-0.22, 0.22))
	quake_cracks.append({
		"pos": pos, "r": radius, "col": col, "t": dur, "max_t": dur, "rays": rays,
	})
	add_sparks(pos, col, 10, 110.0, 275.0, 0.34)

func _flare_hit(pos: Vector2, col: Color) -> void:
	add_sparks(pos, col, 4, 65, 145, 0.20)

func add_beam(from: Vector2, to: Vector2, col: Color, dur: float = 0.22, width: float = 3.2, jagged: bool = true) -> void:
	if from.distance_squared_to(to) < 36.0:
		_flare_hit(to, col)
		return
	for recent: Dictionary in beams:
		if recent.t > recent.max_t - 0.04 and from.distance_squared_to(recent.a) < 25.0 and to.distance_squared_to(recent.b) < 25.0:
			return
	if beams.size() >= 12:
		beams.pop_front()
	var bolt := PackedVector2Array([from])
	if jagged:
		# 固定电弧骨架，停帧时不抖动，绘制时无需逐帧生成随机数。
		var distance := from.distance_to(to)
		var across := from.direction_to(to).orthogonal() * minf(distance * 0.055, 9.5)
		var steps := clampi(roundi(distance / 25.0), 4, 12)
		var sign_y := 1.0 if _rng.randf() < 0.5 else -1.0
		for i in range(1, steps):
			var progress := (i + _rng.randf_range(-0.29, 0.29)) / steps
			bolt.append(from.lerp(to, progress) + across * sign_y * _rng.randf_range(0.28, 1.0))
			sign_y *= -1.0
	bolt.append(to)
	beams.append({
		"a": from, "b": to, "col": col,
		"t": dur, "max_t": dur, "w": width, "jagged": jagged, "bolt": bolt,
	})
	if not reduced_motion:
		add_shader_beam(from, to, col, dur, clampf(width * 3.4, 9.0, 18.0), jagged)

func add_ring(pos: Vector2, start_r: float, end_r: float, col: Color, dur: float = 0.34, width: float = 4.0) -> void:
	rings.append({
		"pos": pos, "r0": start_r, "r1": end_r, "col": col,
		"t": dur, "max_t": dur, "w": width,
	})

func add_sparks(pos: Vector2, col: Color, count: int = 12, speed_min: float = 90.0, speed_max: float = 280.0, dur: float = 0.36) -> void:
	# 战斗新增装饰硬预算 <= 64；减弱动态下不生成飞散碎片
	if reduced_motion:
		return
	var budget := maxi(0, 64 - sparks.size())
	for _i in range(mini(count, budget)):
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
	add_dissolve_burst(pos, 54.0, col, CardData.COL_BRASS, 0.24)
	add_sparks(pos, col, 9, 128.0, 246.0, 0.24)

func add_fusion_pillar(pos: Vector2, title: String) -> void:
	pillars.append({"pos": pos, "t": 0.38, "max_t": 0.38, "title": title})
	add_shockwave(pos, 0.36, 0.46, 0.025, CardData.COL_GOLD_BRIGHT)
	add_dissolve_burst(pos, 116.0, CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, 0.50)
	add_ring(pos, 16.0, 93.0, CardData.COL_UI_PRIMARY, 0.40, 2.5)
	add_sparks(pos, CardData.COL_UI_PRIMARY, 16, 80.0, 215.0, 0.38)
	# 严禁用全屏白光遮挡换图，只留局部星轨与立绘升华

# 融合揭示卡只保留卡名与星阶。
func add_fusion_reveal(pos: Vector2, from_id: String, to_visual_id: String, title: String, subtitle: String, star_level: int, accent_col: Color) -> void:
	fusion_reveals.append({
		"pos": pos, "from_id": from_id, "to_id": to_visual_id,
		"title": title, "sub": subtitle, "star": star_level,
		"col": accent_col, "t": 0.0, "dur": 0.78 if star_level >= 3 else 0.64,
	})

func add_death_burst(pos: Vector2, is_boss: bool = false) -> void:
	# The enemy texture itself is the silhouette for the ash effect.
	if is_boss:
		add_shockwave(pos, 0.30, 0.42, 0.017, CardData.COL_WAX_LIGHT)
		trigger_flash(CardData.COL_WAX_LIGHT, 0.18)

func add_chain_stamp(chain_lv: int, mult: float) -> void:
	# 链二起显示小倍率；链四首次撕纸重音占 220 ms；更高层在 1.15 s 共用同一条横幅原地改数字
	var prev_lv := 0
	var already_tore := false
	if not chain_stamps.is_empty():
		var cur: Dictionary = chain_stamps.back()
		prev_lv = int(cur.get("lv", 0))
		already_tore = bool(cur.get("tore_four", false))
		cur["lv"] = chain_lv
		cur["mult"] = mult
		cur["t"] = 1.15
		cur["max_t"] = 1.15
		cur["bump_t"] = 0.16
		if chain_lv >= 4 and not already_tore and prev_lv < 4:
			cur["tear_t"] = 0.22
			cur["tore_four"] = true
	else:
		var first_four := (chain_lv >= 4)
		chain_stamps.append({
			"lv": chain_lv, "mult": mult, "t": 1.15, "max_t": 1.15,
			"bump_t": 0.16, "tear_t": 0.22 if first_four else 0.0, "tore_four": first_four,
		})
	if chain_lv >= 2:
		board_resonance_t = maxf(board_resonance_t, 1.05)
		trigger_flash(CardData.COL_GOLD_FX if chain_lv < 3 else CardData.COL_GOLD_BRIGHT, 0.16 + float(mini(chain_lv, 4)) * 0.025)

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
	if ult_sig_fx.size() >= 3:
		ult_sig_fx.pop_front()
	var dur := 0.66 if star_level >= 3 else 0.54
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
	add_shockwave(t_pos, 0.24 if star_level >= 3 else 0.18, 0.33, 0.016 if star_level >= 3 else 0.012, ult_col)
	add_dissolve_burst(t_pos, 95.0 if star_level >= 3 else 80.0, CardData.COL_GOLD_BRIGHT, ult_col, 0.38)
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

	foes.advance(delta)
	for arr in [beams, _afterstrokes, rings, decals, pillars, chain_links, slash_arcs, cinder_hits, frost_novas, venom_clouds, arcane_sigils, quake_cracks, ult_sig_fx, shockwaves, dissolve_bursts, shader_beams]:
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

	# 本帧刚刚落地的冰片、毒液和余迹从零龄开始，避免重复扣掉飞行帧的时间。
	_update_projectiles(delta)

	for arr_rt in [banners, chain_stamps]:
		for i in range(arr_rt.size() - 1, -1, -1):
			arr_rt[i]["t"] = float(arr_rt[i]["t"]) - real_delta
			if arr_rt[i].has("tear_t"):
				arr_rt[i]["tear_t"] = maxf(0.0, float(arr_rt[i]["tear_t"]) - real_delta)
			if arr_rt[i].has("bump_t"):
				arr_rt[i]["bump_t"] = maxf(0.0, float(arr_rt[i]["bump_t"]) - real_delta)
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
	# 短光痕贴着两边的铜饰，避免画矩形覆盖梯形桌面。
	if board_resonance_t <= 0.0:
		return
	var life := minf(1, board_resonance_t)
	for side: float in [-1, 1]:
		var p := board_rect.get_center() + Vector2(side * 270, (0.5 - life) * 316)
		ci.draw_texture_rect(FxTextures.soft_glow(), Rect2(p - Vector2(32, 128), Vector2(64, 256)), false, Color(CardData.COL_AMBER, life * 0.22))
	for link: Dictionary in chain_links:
		var t := 1.0 - float(link.t) / float(link.max_t)
		var a: Vector2 = link.a
		var b: Vector2 = link.b
		var mid := a.lerp(b, 0.5) + a.direction_to(b).orthogonal() * 18
		var head := smoothstep(0, 0.52, t)
		var prev := a
		for i in range(1, 11):
			var point := a.bezier_interpolate(mid, mid, b, head * i * 0.1)
			ci.draw_line(prev, point, Color(CardData.COL_AMBER, 0.36 * (1 - t)), 5.0, true)
			ci.draw_line(prev, point, Color(CardData.COL_GOLD_BRIGHT, 1 - t), 1.7, true)
			prev = point
		_flare(ci, prev, 20, CardData.COL_GOLD_FX, 1.0 - t)

func draw_ground_decals(ci: CanvasItem) -> void:
	for crack: Dictionary in quake_cracks:
		StrikeArt.fault(ci, crack, Rect2(82, BOARD_TOP + 3, 556, BOARD_BOTTOM - BOARD_TOP - 6))
	for d: Dictionary in decals:
		var a := clampf(float(d["t"]) / float(d["max_t"]), 0.0, 1.0)
		var col: Color = d["col"]
		ci.draw_circle(d["pos"], float(d["r"]), Color(col.r, col.g, col.b, col.a * a))
		ci.draw_arc(d["pos"], float(d["r"]) * 0.82, 0.0, TAU, 20, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.25 * a), 1.4)

func _flare(ci: CanvasItem, p: Vector2, radius: float, tone: Color, alpha: float) -> void:
	if radius > 0.01 and alpha > 0.01:
		var half := Vector2.ONE * radius
		ci.draw_texture_rect(FxTextures.star_flare(), Rect2(p - half, half * 2), false, Color(tone, alpha))

# 双翼小金印在出手瞬间向两边打开，翼尖始终朝着这一次的目标。
func _draw_release(ci: CanvasItem, source: Vector2, aim: Vector2, tone: Color, u: float) -> void:
	if reduced_motion or u >= 0.75 or aim.is_zero_approx():
		return
	var alpha := 1.0 - smoothstep(0.05, 0.75, u)
	var across := aim.orthogonal() * (8.0 + 11.0 * (1.0 - alpha))
	_flare(ci, source, 21.0, tone, alpha)
	for side in [-1.0, 1.0]:
		var wing: Vector2 = source + across * side
		var tip: Vector2 = wing + aim * 8.0
		var points := PackedVector2Array([source - aim * 7.0, wing - aim * 2.0, tip])
		ci.draw_polyline(points, Color(CardData.COL_INK, alpha * 0.8), 3.6, true)
		ci.draw_polyline(points, Color(CardData.COL_GOLD_BRIGHT, alpha), 1.5, true)
	StrikeArt.facet(ci, source - aim * 6.0, source + aim * 14.0, 4.0, tone, alpha)

func _draw_projectile(ci: CanvasItem, shot: Dictionary, glow: bool) -> void:
	var u := clampf(1.0 - float(shot.t) / maxf(0.001, shot.max_t), 0.0, 1.0)
	# 出手较快，临近命中时稍缓，两次绘制共用同一条轨迹。
	var flight := u * (1.32 - 0.32 * u)
	var src: Vector2 = shot.a
	var dst: Vector2 = shot.b
	var aim := src.direction_to(dst)
	var tone: Color = shot.col
	if reduced_motion:
		if not glow:
			# 只显示短小的指向箭头，不做分叉、螺旋和残影。
			var p := src.lerp(dst, u)
			StrikeArt.facet(ci, p - aim * 15.0, p + aim * 5.0, 4.0, tone, 0.95)
		return
	if not glow:
		if shot.release:
			_draw_release(ci, src, aim, tone, u)
		# 冰箭双细棱与羽箭金线。近身时缩短尾迹，避免箭尾穿过守卫。
		var span := src.distance_to(dst)
		if shot.style in ["ice", "feather"] and span * flight > 28.0:
			var head := src.lerp(dst, flight)
			var reach := minf(84.0, span * flight)
			var edge := aim.orthogonal() * 5.0
			if shot.style == "ice":
				for side in [-1.0, 1.0]:
					var offset: Vector2 = edge * side
					StrikeArt.facet(ci, head - aim * reach + offset, head - aim * 15.0 + offset, 1.6, tone, 0.72)
			else:
				var base := head - aim * reach
				ci.draw_line(base, head, Color(CardData.COL_INK, 0.56), 3.6, true)
				ci.draw_line(base, head, Color(CardData.COL_GOLD_BRIGHT, 0.86), 1.4, true)
				TarotRenderer.draw_diamond(ci, base.lerp(head, 0.24), 2.7, tone)
	StrikeArt.draw_shot(ci, shot, flight, glow)

func _draw_beam(ci: CanvasItem, b: Dictionary) -> void:
	var fade := clampf(float(b.t) / float(b.max_t), 0.0, 1.0)
	var points: PackedVector2Array = b.bolt
	var tone: Color = b.col
	var width := clampf(float(b.w) * 0.5, 1.25, 2.4)
	if reduced_motion:
		ci.draw_polyline(points, Color(tone, fade * 0.82), width, true)
		return
	ci.draw_polyline(points, Color(CardData.COL_INK, fade * 0.55), width * 3.0, true)
	ci.draw_polyline(points, Color(tone, fade * 0.86), width * 2.0, true)
	ci.draw_polyline(points, Color(1.0, 0.98, 0.89, fade), width, true)
	# 电弧命中立即连通，随后一道白芯沿固定折线奔向落点。
	if b.jagged and points.size() > 3:
		var t := minf(1.0, (1.0 - fade) * 2.65) * (points.size() - 1)
		var index := mini(floori(t), points.size() - 2)
		var tip := points[index].lerp(points[index + 1], t - index)
		if fade > 0.63:
			_flare(ci, tip, 15.0, CardData.COL_IVORY, fade)
		if points.size() >= 7:
			var k := points.size() >> 1
			var fork := points[k].lerp(points[k + 2], 0.72)
			var axis := points[k].direction_to(points[k + 1])
			var elbow := points[k].lerp(points[k + 1], 0.66) + axis.orthogonal() * 11.0
			ci.draw_polyline(PackedVector2Array([points[k], elbow, fork]), Color(tone, fade * 0.80), 1.5, true)
	_flare(ci, b.a, 13.5, tone, 0.74 * fade)
	_flare(ci, b.b, maxf(14.0, float(b.w) * 4.5) * fade, tone, fade * 0.85)

# 剑刃从一端切入，尾部追上刃尖。沿同一条弧逐段收窄。
func _sweep(ci: CanvasItem, center: Vector2, radius: Vector2, start: float, span: float, u: float, width: float, tone: Color, opacity: float) -> void:
	var lead := 1.0 - pow(1.0 - minf(1.0, u * 2.5), 3.0)
	var tail := smoothstep(0.06, 0.96, u)
	if lead - tail < 0.025:
		return
	var last := center + Vector2.from_angle(start + span * tail) * radius
	var alpha := opacity * (1.0 - smoothstep(0.28, 0.94, u))
	for i in range(1, 17):
		var f := float(i) / 16.0
		var point := center + Vector2.from_angle(start + span * lerpf(tail, lead, f)) * radius
		var w := maxf(0.75, width * sin(f * 2.94) * (1.0 - tail))
		ci.draw_line(last, point, Color(tone, alpha * 0.33), w * 1.6, true)
		ci.draw_line(last, point, Color(tone.lerp(CardData.COL_UI_TEXT, f), alpha * f), maxf(1.0, w * 0.40), true)
		last = point
	_flare(ci, last, 17.0, tone, alpha)

func _draw_elements(ci: CanvasItem) -> void:
	for cloud: Dictionary in venom_clouds:
		StrikeArt.poison(ci, cloud, 1.0 - float(cloud.t) / float(cloud.max_t))
	for ember: Dictionary in cinder_hits:
		StrikeArt.cinders(ci, ember, 1.0 - float(ember.t) / float(ember.max_t))
	for frost: Dictionary in frost_novas:
		var u := 1.0 - float(frost.t) / float(frost.max_t)
		StrikeArt.shatter(ci, frost, u)
		_flare(ci, frost.pos, 29, CardData.COL_ICE, 0.86 * (1.0 - u))
	for glyph: Dictionary in arcane_sigils:
		var u := 1.0 - float(glyph.t) / float(glyph.max_t)
		var p: Vector2 = glyph.pos
		for k in range(5):
			var d := Vector2.from_angle(float(glyph.rot) + k * TAU / 5)
			var point := p + d * float(glyph.r) * (0.26 + 0.63 * (1.0 - pow(1.0 - u, 2)))
			_flare(ci, point, 16, glyph.col, 0.95 * (1.0 - u))
			StrikeArt.facet(ci, point - d * 12, point, 2.6, glyph.col, 1.0 - u)
	for slash: Dictionary in slash_arcs:
		var u := 1.0 - float(slash.t) / float(slash.max_t)
		var start := float(slash.ang) - float(slash.span) * 0.5
		if reduced_motion:
			ci.draw_arc(slash.pos, slash.r, start, start + float(slash.span), 12, Color(slash.col, 1.0 - u), 2.8, true)
		else:
			_sweep(ci, slash.pos, Vector2.ONE * float(slash.r), start, slash.span, u, 13, slash.col, 1.0)

func _draw_signature(ci: CanvasItem, fx: Dictionary) -> void:
	var u := clampf(1.0 - float(fx.t) / float(fx.max_t), 0, 1)
	var life := smoothstep(0.0, 0.09, u) * (1.0 - smoothstep(0.42, 0.96, u))
	var reach := 1.0 - pow(1.0 - minf(1.0, u * 1.85), 3.0)
	var tp: Vector2 = fx.t_pos
	var up: Vector2 = fx.u_pos
	var crown := int(fx.star) >= 3
	var radius := (121.0 if crown else 96.0) * reach
	match fx.uid:
		"storm_eagle":
			# 两翼在目标两侧展开，锁定中心留给受击立绘。
			for side: float in [-1.0, 1.0]:
				for k in range(6 if crown else 4):
					var t := clampf((u - k * 0.032) * 1.36, 0.0, 1.0)
					var base := tp + Vector2(side * (22 + k * 5), 24 - k * 8)
					var tip := tp + Vector2(side * (46 + k * 15), 64 - k * 25)
					tip.y = maxf(BOARD_TOP + 9 + 8 * k, tip.y)
					var aim := base.lerp(tip, 1.0 - pow(1.0 - t, 4))
					StrikeArt.facet(ci, base.lerp(aim, t * t), aim, 7.0, CardData.COL_ICE, life * (1.0 - t * 0.5))
				var time := clampf(u * 1.44 - (0.09 if side < 0 else 0.0), 0.0, 1.0)
				_sweep(ci, tp, Vector2(radius, radius * 0.64), PI * 0.5, -side * 1.46, time, 6, CardData.COL_ICE, life)
			_flare(ci, tp, 49, CardData.COL_ICE, life * (1.0 - reach))
		"colossus":
			# 石面震裂后，两排带有金脊的玄武岩碎片向外掀起。
			for side: float in [-1.0, 1.0]:
				for k in range(5 if crown else 3):
					var t := clampf(u * 1.28 - k * 0.047, 0, 1)
					var base := tp + Vector2(side * (30 + k * 15) * reach, 36 - k * 6)
					var h := sin(t * PI) * (36.0 + 15.0 * (k % 3))
					var tip := base + Vector2(side * h * (0.2 + t * 0.4), -h)
					StrikeArt.facet(ci, base, tip, 10, CardData.COL_BRASS_DARK, life)
					StrikeArt.facet(ci, base + Vector2(0, 8), tip, 3, CardData.COL_AMBER, life)
					_flare(ci, base, 18, CardData.COL_AMBER, life)
		"prophet":
			# 两端先点亮，随后以线勾出星座。
			var prev := Vector2.ZERO
			for k in range(9):
				var angle := -2.9 + k * 0.72
				var point := tp + Vector2.from_angle(angle) * Vector2(1, 0.66) * (radius + (12 if k % 2 else -5))
				var a := life * smoothstep(k * 0.036, k * 0.036 + 0.12, u)
				if k > 0:
					ci.draw_line(prev, point, Color(CardData.COL_GOLD_FX, 0.60 * a), 1.4, true)
				_flare(ci, point, 26 if k % 2 else 17, CardData.COL_STORM, a)
				TarotRenderer.draw_icon_star(ci, point, 5 if k % 2 else 3, Color(CardData.COL_GOLD_BRIGHT, a))
				prev = point
		"plague_hydra":
			# 两道蛇形毒流从施法者出发，沿不同曲线合围。
			var dir := (tp - up).normalized()
			for side: float in [-1.0, 1.0]:
				var bend := up.lerp(tp, 0.55) + dir.orthogonal() * side * (180 if crown else 130)
				var prev := up
				for k in range(1, 21):
					var t := k * 0.05
					var point := up.bezier_interpolate(bend, bend + dir * 65, tp, t)
					var ripple := sin(3.0 * TAU * t - u * 6.0 + side) * sin(t * PI)
					point += dir.orthogonal() * (ripple * 14.0)
					var a := life * smoothstep(t - 0.12, t + 0.04, reach) * (1.0 - smoothstep(t, t + 0.51, u))
					if a > 0.01:
						var width := 2.0 + 8.0 * sin(PI * t)
						ci.draw_line(prev, point, Color(CardData.COL_POISON, 0.36 * a), width, true)
						if k % 2 == 0:
							StrikeArt.facet(ci, prev, point + dir.orthogonal() * side * 9, 3, CardData.COL_POISON, a)
						ci.draw_line(prev, point, Color(CardData.COL_POISON.lerp(CardData.COL_UI_PRIMARY, t), a), 2, true)
						if k % 3 == 0:
							_flare(ci, point, 16, CardData.COL_POISON, a)
					prev = point
		"obsidian_seraph":
			# 日蚀只画外焰与裁决刃，保留目标亮度和位置。
			for side: float in [-1.0, 1.0]:
				var angle := (PI if side < 0 else 0.0) - 0.84
				var ring := Vector2.ONE * (36.0 + radius * 0.47)
				_sweep(ci, tp, ring, angle, 2.84, u, 18, CardData.COL_WAX_LIGHT, life)
				_sweep(ci, tp, ring * 1.05, angle - 0.16, 2.90, u, 4, CardData.COL_AMBER, life)
				for k in range(5 if crown else 3):
					var ray := Vector2.from_angle(angle + k * 0.28)
					var tip := tp + ray * radius * (1.28 - k * 0.09)
					StrikeArt.facet(ci, tp + ray * ring.x, tip, 6, CardData.COL_UI_DANGER, life)
			_flare(ci, tp + Vector2(0, -34), 44, CardData.COL_AMBER, life)

func draw_combat_fx(ci: CanvasItem, font: Font, view_w: float, _view_h: float, _top_offset: float = 0.0, include_notices: bool = true) -> void:
	if boss_phase_t > 0.0:
		var phase_u := clampf(1.0 - boss_phase_t / maxf(0.01, boss_phase_max), 0.0, 1.0)
		var phase_env := clampf(phase_u / 0.16, 0.0, 1.0) * clampf((1.0 - phase_u) / 0.28, 0.0, 1.0)
		var phase_r := lerpf(24.0, 90.0, 1.0 - pow(1.0 - phase_u, 2.0))
		var warning_at := boss_phase_pos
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

	# 2. 羽化符文扩散环（帧预算硬限：同屏发光主环 <= 2，其余仅留细线轮廓）
	var ring_start := maxi(0, rings.size() - 2)
	for r_idx in range(rings.size()):
		var r: Dictionary = rings[r_idx]
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var ease_out := 1.0 - pow(1.0 - prog, 2.5)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ease_out)
		var a := (1.0 - prog) * minf(1.0, 2.4 / maxf(1, rings.size()))
		var col: Color = r["col"]
		var rp: Vector2 = r["pos"]
		if r_idx >= ring_start and not reduced_motion:
			var rr := rad * 1.24
			ci.draw_texture_rect(smoke_tex, Rect2(rp - Vector2(rr * 0.85, rr * 0.85), Vector2(rr * 1.7, rr * 1.7)), false, Color(0.05, 0.04, 0.04, a * 0.14))
			ci.draw_texture_rect(ring_tex, Rect2(rp - Vector2(rr, rr), Vector2(rr * 2.0, rr * 2.0)), false, Color(col.r, col.g, col.b, a * 0.45))
		else:
			ci.draw_arc(rp, rad, 0.0, TAU, 24, Color(col.r, col.g, col.b, a * 0.42), 1.6, true)

	# 3. 接触余迹以命中点为锚，收细后消失。不会再次触发命中特效。
	if not reduced_motion:
		for cut: Dictionary in _afterstrokes:
			var remaining := float(cut.t) / float(cut.max_t)
			var hit: Vector2 = cut.b
			var base := hit.lerp(cut.a, remaining)
			StrikeArt.facet(ci, base, hit, float(cut.w) * remaining, cut.col, remaining * 0.88)
	for b: Dictionary in beams:
		_draw_beam(ci, b)

	foes.draw_hit_slices(ci, reduced_motion)
	foes.draw_fragments(ci, reduced_motion)
	_draw_elements(ci)
	for sig: Dictionary in ult_sig_fx:
		_draw_signature(ci, sig)

	for pr: Dictionary in projectiles:
		_draw_projectile(ci, pr, false)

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

	# 瞬时色温变化，保持道心、手牌和操作栏原色（减弱动态关闭）
	if screen_flash_t > 0.0 and not reduced_motion:
		var fa := minf(screen_flash_t * 0.16, 0.055)
		ci.draw_rect(Rect2(0.0, BOARD_TOP, view_w, BOARD_BOTTOM - BOARD_TOP), Color(screen_flash_col, fa))
	if include_notices:
		draw_combat_notices(ci, font, view_w)

func draw_combat_notices(ci: CanvasItem, font: Font, view_w: float, battling: bool = false, compact_cutin: bool = false, suppress_ult_for_victory: bool = false) -> void:
	if not fusion_reveals.is_empty():
		var fr: Dictionary = fusion_reveals.back()
		if battling and int(fr.get("star", 2)) < 3:
			# 战中二阶合体沿用消息带；三阶冠位升华直接在格位走五段演绎（保留脚座且无全屏白光）
			var u := float(fr.t) / float(fr.dur)
			var opacity := smoothstep(0, 0.10, u) * (1.0 - smoothstep(0.76, 1.0, u))
			var center := Vector2(view_w * 0.5, NOTICE_Y)
			TarotRenderer.draw_inscription_banner(ci, Rect2(center - Vector2(207, 26), Vector2(414, 52)), CardData.COL_UI_TEXT, opacity)
			var tex := TarotRenderer.unit_texture(fr.to_id, fr.star)
			if tex:
				_draw_cutin_portrait(ci, tex, fr.to_id, Rect2(center - Vector2(161, 31), Vector2(104, 62)), opacity)
			var title := "%s · %d★" % [fr.title, fr.star]
			TarotRenderer.draw_text_fit(ci, font, center + Vector2(48, 0), title, 208, 24, Color(CardData.COL_UI_PRIMARY, opacity), 16, 1.6)
		else:
			_draw_fusion_reveal(ci, font, view_w, fr)
		return
	# 融合 > 奥义、连锁 > 开波或妖王。共存时左右分区，动画也不跨区。
	var has_chain := not chain_stamps.is_empty()
	var has_cutin := (not ult_cutins.is_empty()) and (not suppress_ult_for_victory)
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
		var fade := 1.0 - smoothstep(0.72, 1.0, u)
		var lv := int(stamp["lv"])
		var mult := float(stamp.get("mult", 1.0))
		var tear_u := clampf(float(stamp.get("tear_t", 0.0)) / 0.22, 0.0, 1.0)
		var bump_u := clampf(float(stamp.get("bump_t", 0.0)) / 0.16, 0.0, 1.0)
		var crest := Vector2(view_w - 169.0, NOTICE_Y) if (has_cutin and not compact_cutin) else center
		var half_w := 124.0 if (has_cutin and not compact_cutin) else 174.0
		var tint := CardData.COL_UI_TEXT.lerp(CardData.COL_UI_DANGER, 0.62 if lv >= 4 else 0.46)
		var tear_off := (Vector2(0.0, -3.0) * sin(tear_u * PI)) if (not reduced_motion and tear_u > 0.0) else Vector2.ZERO
		var banner_r := Rect2(crest + tear_off - Vector2(half_w, 25), Vector2(half_w * 2.0, 50))
		TarotRenderer.draw_inscription_banner(ci, banner_r, tint, fade)
		# 链四首次撕纸重音（220 ms 内左右两道撕纸亮缝）
		if tear_u > 0.0 and not reduced_motion:
			var split := (1.0 - tear_u) * 14.0
			for side_s: float in [-1.0, 1.0]:
				var sx := crest.x + side_s * (half_w - 6.0 + split)
				ci.draw_line(Vector2(sx, banner_r.position.y + 4.0), Vector2(sx - side_s * 7.0, banner_r.end.y - 4.0), Color(CardData.COL_GOLD_BRIGHT, fade * tear_u * 0.95), 2.4, true)
		var num_sc := 1.0 + (0.14 * sin(bump_u * PI) if (not reduced_motion and bump_u > 0.0) else 0.0)
		var mult_txt := ("  ×%.2f" % mult) if lv >= 2 else ""
		var label := "连锁 ×%d%s" % [lv, mult_txt]
		var ink := CardData.COL_GOLD_BRIGHT if lv >= 4 else CardData.COL_UI_TEXT.lerp(CardData.COL_UI_PRIMARY, smoothstep(0.0, 0.18, u))
		ci.draw_set_transform(crest + tear_off, 0.0, Vector2(num_sc, num_sc))
		TarotRenderer.draw_text_fit(ci, font, Vector2.ZERO, label, half_w * 1.62, 23 if (has_cutin and not compact_cutin) else 27, Color(ink, fade), 16, 1.7)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if has_cutin:
		var cutin: Dictionary = ult_cutins.back()
		var t_ms := float(cutin["t"]) * 1000.0
		var dur_ms := maxf(620.0, float(cutin["dur"]) * 1000.0)
		var uid := str(cutin["uid"])
		var art := TarotRenderer.unit_texture(uid, int(cutin["star"]))
		var acc_col: Color = cutin.get("col", CardData.COL_GOLD_BRIGHT)
		if compact_cutin:
			# 拖拽/瞄准或出口告急时自动缩为顶栏小章，绝不挡操作与出口视线
			var fade_c := smoothstep(0.0, 90.0, t_ms) * (1.0 - smoothstep(dur_ms - 140.0, dur_ms, t_ms))
			var pill := Rect2(view_w - 236.0, 126.0, 218.0, 34.0)
			TarotRenderer.draw_sleek_pill(ci, pill, Color(0.10, 0.07, 0.05, 0.92 * fade_c), Color(acc_col, 0.86 * fade_c), fade_c)
			TarotRenderer.draw_text_fit(ci, font, pill.get_center(), "✦ %s" % str(cutin["ult_name"]), pill.size.x - 18.0, 14, Color(CardData.COL_GOLD_BRIGHT, fade_c), 11, 0.9)
		else:
			# 0–100 ms 斜纸切入上部安全区 → 100–400 ms 眼部与招式名 → 400–620 ms 顺攻击方向撕开
			var in_u := clampf(t_ms / 100.0, 0.0, 1.0)
			var out_u := clampf((t_ms - 400.0) / maxf(180.0, dur_ms - 400.0), 0.0, 1.0)
			var enter_e := 1.0 - pow(1.0 - in_u, 3.0)
			var fade := in_u * (1.0 - smoothstep(0.15, 1.0, out_u))
			var mark := Vector2(229.0, NOTICE_Y) if has_chain else center
			var slide_in := 0.0 if reduced_motion else ((1.0 - enter_e) * -68.0)
			var tear_dx := 0.0 if reduced_motion else (out_u * out_u * 82.0)
			var skew_x := 0.0 if reduced_motion else 16.0
			var box := Rect2(mark.x - 177.0 + slide_in + tear_dx, mark.y - 28.0, 354.0, 56.0)
			# 斜纸底条（顺攻击方向斜切）
			var slant_poly := PackedVector2Array([
				Vector2(box.position.x + skew_x, box.position.y),
				Vector2(box.end.x + skew_x, box.position.y),
				Vector2(box.end.x - skew_x, box.end.y),
				Vector2(box.position.x - skew_x, box.end.y),
			])
			ci.draw_colored_polygon(slant_poly, Color(0.09, 0.065, 0.05, 0.92 * fade))
			ci.draw_polyline(PackedVector2Array([slant_poly[0], slant_poly[1], slant_poly[2], slant_poly[3], slant_poly[0]]), Color(acc_col, 0.88 * fade), 2.0, true)
			# 400–620 ms 顺攻击方向斜向撕开亮痕
			if out_u > 0.01 and not reduced_motion:
				var slash_x := lerpf(box.position.x + 26.0, box.end.x - 20.0, out_u)
				ci.draw_line(Vector2(slash_x + 12.0, box.position.y - 4.0), Vector2(slash_x - 14.0, box.end.y + 4.0), Color(CardData.COL_GOLD_BRIGHT, fade * 0.95), 2.6, true)
			if art != null:
				var portrait := Rect2(box.position.x + 34.0, mark.y - 31.0, 104.0, 62.0)
				_draw_cutin_portrait(ci, art, uid, portrait, fade)
			var text_at := Vector2(box.position.x + 226.0, mark.y)
			TarotRenderer.draw_text_fit(ci, font, text_at, str(cutin["ult_name"]), 184.0, 25, Color(CardData.COL_UI_PRIMARY, fade), 15, 1.6)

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
	var t_ms := float(fr["t"]) * 1000.0
	var dur_ms := maxf(1.0, float(fr["dur"]) * 1000.0)
	var u := clampf(t_ms / dur_ms, 0.0, 1.0)
	var crown := int(fr.star) >= 3
	var base: Vector2 = fr.pos
	var tex := TarotRenderer.unit_texture(fr.to_id, fr.star)
	if tex == null:
		return
	var accent: Color = fr.col
	if crown:
		# 冠位升华（2★→3★）780 ms 五段演绎：
		# 0–70 ms 脚边双环反向收拢并压出剪影 -> 70–240 ms 第三颗星从背面升起 ->
		# 240–560 ms 露出冠位立绘（无全屏白光遮挡） -> 560–780 ms 星轨降回地面保留脚座
		var foot_c := base + Vector2(0.0, 26.0)
		var gather_u := clampf(t_ms / 70.0, 0.0, 1.0)
		var star_u := clampf((t_ms - 70.0) / 170.0, 0.0, 1.0)
		var reveal_u := clampf((t_ms - 240.0) / 320.0, 0.0, 1.0)
		var settle_u := clampf((t_ms - 560.0) / 220.0, 0.0, 1.0)
		var fade := smoothstep(0.0, 40.0, t_ms) * (1.0 - smoothstep(690.0, 780.0, t_ms))
		if fade < 0.01:
			return
		# 脚边双环反向收拢，最后阶段（560–780 ms）降回脚座平面
		var ring_r_outer := lerpf(62.0, 38.0, gather_u) if t_ms < 560.0 else lerpf(38.0, 44.0, settle_u)
		var ring_r_inner := lerpf(46.0, 26.0, gather_u) if t_ms < 560.0 else lerpf(26.0, 32.0, settle_u)
		var ring_y_off := lerpf(0.0, -24.0, star_u) * (1.0 - settle_u) if not reduced_motion else 0.0
		var ring_c := foot_c + Vector2(0.0, ring_y_off)
		var rot_a := (t_ms * 0.008) if not reduced_motion else 0.0
		var ring_a := fade * (0.90 if t_ms < 560.0 else lerpf(0.90, 0.32, settle_u))
		ci.draw_arc(ring_c, ring_r_outer, rot_a, rot_a + PI * 1.45, 24, Color(CardData.COL_GOLD_BRIGHT, ring_a), 2.2, true)
		ci.draw_arc(ring_c, ring_r_inner, -rot_a * 1.3, -rot_a * 1.3 + PI * 1.35, 20, Color(accent, ring_a * 0.85), 1.8, true)
		var height := 224.0
		var pad := height * 0.5 + 49.0
		var center := Vector2(clampf(base.x, 129.0, view_w - 129.0), clampf(base.y - 36.0, BOARD_TOP + pad, BOARD_BOTTOM - pad))
		var cp := base.lerp(center, (1.0 - pow(1.0 - minf(1.0, t_ms / 240.0), 3.0)) * (1.0 - settle_u * 0.65))
		var sc := 1.0 if reduced_motion else lerpf(0.84, 1.0, smoothstep(0.0, 280.0, t_ms)) * (1.0 - settle_u * 0.22)
		var src := TarotRenderer.guardian_source_rect(fr.to_id, tex)
		var sz := src.size * minf(height / src.size.y, 232.0 / src.size.x) * sc
		var card := Rect2(cp - sz * 0.5, sz)
		# 0–70 ms 压剪影，70–240 ms 背面第三颗星升起，240–560 ms 渐现冠位立绘
		if t_ms < 240.0 and not reduced_motion:
			ci.draw_texture_rect_region(tex, card, src, Color(0.06, 0.05, 0.04, 0.88 * fade))
		else:
			var art_a := 1.0 if reduced_motion else smoothstep(0.0, 0.45, reveal_u)
			if not reduced_motion:
				for k in range(-6, 7):
					var d := Vector2.from_angle(-PI * 0.5 + k * 0.23)
					var span := (144.0 - absf(k) * 4.0) * sc * (0.45 + 0.55 * art_a)
					StrikeArt.facet(ci, cp + d * 26.0, cp + d * span, 7.5, CardData.COL_GOLD_BRIGHT, fade * art_a * 0.62 * (1.0 - settle_u * 0.5))
			ci.draw_texture_rect_region(tex, Rect2(card.position + Vector2(3, 8), sz), src, Color(CardData.COL_INK, 0.62 * fade * art_a))
			ci.draw_texture_rect_region(tex, card, src, Color(1.0, 1.0, 1.0, fade * art_a))
		# 第三颗星从背面升起至冠位顶
		var foot := cp + Vector2(0.0, height * 0.45 * sc)
		var star3_from := cp + Vector2(0.0, 42.0)
		var star3_to := foot + Vector2(0.0, -34.0)
		if t_ms >= 70.0 or reduced_motion:
			var s_e := 1.0 if reduced_motion else (1.0 - pow(1.0 - star_u, 3.0))
			var s3_pos := star3_from.lerp(star3_to, s_e)
			TarotRenderer.draw_icon_star(ci, s3_pos, 12.0, Color(CardData.COL_GOLD_BRIGHT, fade))
			if t_ms >= 240.0 or reduced_motion:
				for side_star: float in [-1.0, 1.0]:
					TarotRenderer.draw_icon_star(ci, foot + Vector2(side_star * 26.0, -28.0), 9.0, Color(CardData.COL_GOLD_BRIGHT, fade * smoothstep(220.0, 360.0, t_ms)))
		var ink := smoothstep(220.0, 340.0, t_ms) * (1.0 - smoothstep(640.0, 760.0, t_ms))
		if ink > 0.01:
			TarotRenderer.draw_inscription_banner(ci, Rect2(foot - Vector2(116, 22), Vector2(232, 44)), CardData.COL_UI_TEXT, ink)
			TarotRenderer.draw_text_fit(ci, font, foot, "%s · 冠位" % str(fr.title), 170.0, 22, Color(CardData.COL_GOLD_BRIGHT, ink), 14, 1.6)
		return

	var enter := 1.0 - pow(1.0 - minf(u * 3.5, 1.0), 3)
	var leave := smoothstep(0.73, 1.0, u)
	var fade := smoothstep(0, 0.09, u) * (1.0 - leave)
	var height := 196.0
	var pad := height * 0.5 + 49
	var center := Vector2(clampf(base.x, 129, view_w - 129), clampf(base.y - 40.0, BOARD_TOP + pad, BOARD_BOTTOM - pad))
	var cp := base.lerp(center, enter * (1.0 - leave))
	var scale := (0.30 + enter * 0.70) * (1.0 - leave * 0.72)
	if fade < 0.01:
		return
	var src := TarotRenderer.guardian_source_rect(fr.to_id, tex)
	var size := src.size * minf(height / src.size.y, 240.0 / src.size.x) * scale
	var aura := Vector2(height, height) * 0.86 * scale
	ci.draw_texture_rect(FxTextures.soft_glow(), Rect2(cp - aura, aura * 2), false, Color(CardData.COL_INK, 0.91 * fade))
	var back := Vector2(110, 165) * scale
	var frame := TarotRenderer.get_tex("res://assets/ui/card_base_t2.png")
	if frame != null:
		ci.draw_texture_rect(frame, Rect2(cp - back * 0.5, back), false, Color(Color.WHITE, fade))
	var card := Rect2(cp - size * 0.5, size)
	ci.draw_texture_rect_region(tex, Rect2(card.position + Vector2(3, 9), size), src, Color(CardData.COL_INK, 0.68 * fade))
	ci.draw_texture_rect_region(tex, card, src, Color(Color.WHITE, fade))
	var foot := cp + Vector2(0, height * 0.45 * scale)
	var ink := smoothstep(0.19, 0.33, u) * (1.0 - smoothstep(0.73, 0.86, u))
	if ink <= 0.01:
		return
	TarotRenderer.draw_inscription_banner(ci, Rect2(foot - Vector2(116, 22), Vector2(232, 44)), CardData.COL_UI_TEXT, ink)
	TarotRenderer.draw_text_fit(ci, font, foot, fr.title, 160, 23, Color(CardData.COL_UI_TEXT, ink), 14, 1.6)
	for k in range(int(fr.star)):
		var offset := k - (int(fr.star) - 1) * 0.5
		var at := foot + Vector2(offset * 26, -28)
		var lit := smoothstep(0.20 + absf(offset) * 0.09, 0.35 + absf(offset) * 0.09, u) * ink
		_flare(ci, at, 23.0, CardData.COL_AMBER, lit)
		TarotRenderer.draw_icon_star(ci, at, 9, Color(CardData.COL_GOLD_BRIGHT, lit))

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

	# 加法主发光环硬预算 <= 2
	var glow_ring_start := maxi(0, rings.size() - 2)
	for r_i in range(glow_ring_start, rings.size()):
		var r: Dictionary = rings[r_i]
		var prog := clampf(1.0 - float(r["t"]) / float(r["max_t"]), 0.0, 1.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), 1.0 - pow(1.0 - prog, 2.5))
		if float(r["pos"].y) - rad < BOARD_TOP:
			continue
		var a := (1.0 - prog) * minf(1.0, 2.4 / maxf(1, rings.size()))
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
		_draw_projectile(ci, pr, true)
