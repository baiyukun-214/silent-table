class_name CardDealMotion
extends RefCounted

## E 节牌组入场共通只读表现底座（供本批 02 开局发牌及后续 03/08/09 复用）：
## 1) 两轴分工：屏内旋转绕 Z 轴保留累计角度（不走最短路径跳过整圈）；正反翻面绕牌心局部 Y 轴，
##    越过 90° 才显示正面（文字严禁镜像），侧立仅绘 1–2 逻辑 px 金属边。
## 2) 抛起分层：先算牌心弧线再叠 Z 旋转与 Y 翻面；牌角拖尾取最近 70 ms 轨迹并反向淡出；
##    落桌光圈画在牌下不遮画心。
## 3) 减弱动态与容错：reduced_motion 取消抛转/翻面/拖尾/回弹，改为 120 ms 在终点淡入正确一面；
##    切后台、重入、跳过调用 snap_card_to_rest 静默补齐静态位置，不重抽、不改顺序、不补放声音。

const REDUCED_FADE_SEC := 0.12
const TRAIL_WINDOW_SEC := 0.070
const START_ROT_RAD := -0.34906585 # -20 deg
const FLIGHT_OVERSHOOT_RAD := 0.20943951 # +12 deg along flight direction
const FLIP_START_U := 0.28
const FLIP_END_U := 0.84 # midpoint u=0.56 => ~202 ms for 360 ms deal

static func ease_quad_out(t: float) -> float:
	var u := clampf(t, 0.0, 1.0)
	return 1.0 - (1.0 - u) * (1.0 - u)

static func ease_cubic_out(t: float) -> float:
	var u := clampf(t, 0.0, 1.0)
	var inv := 1.0 - u
	return 1.0 - inv * inv * inv

static func smoothstep01(t: float) -> float:
	var u := clampf(t, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)

## 计算单张发牌在归一化进度 u ∈ [0, 1] 时的分层姿态（纯只读计算）：
## - pos: 牌心弧线坐标
## - z_rot: 累计 Z 轴平面角（弧度）
## - yaw_deg: 局部 Y 轴翻面角（0°=牌背，90°=侧立，180°=正面；越过 90° 才显示正面）
## - scale: 卡片缩放
## - alpha: 卡片透明度（减弱动态用于 120 ms 淡入）
## - shadow_lift: 抛起相对桌面的抬升量（像素）
## - flip_t: 兼容旧字段 [0..1]（= yaw_deg / 180.0）
## - ring_alpha / ring_radius_u: 牌下落桌光圈参数
static func eval_hand_deal_pose(
	from_pos: Vector2,
	target_pos: Vector2,
	target_rot: float,
	target_scale: float,
	elapsed_sec: float,
	dur_sec: float,
	reduced_motion: bool = false
) -> Dictionary:
	if reduced_motion:
		var ru := clampf(elapsed_sec / REDUCED_FADE_SEC, 0.0, 1.0)
		return {
			"pos": target_pos,
			"z_rot": target_rot,
			"yaw_deg": 180.0,
			"flip_t": 1.0,
			"scale": target_scale,
			"alpha": smoothstep01(ru),
			"shadow_lift": 0.0,
			"ring_alpha": 0.0,
			"ring_u": 1.0,
			"settled": elapsed_sec >= REDUCED_FADE_SEC,
		}

	var u := clampf(elapsed_sec / maxf(0.01, dur_sec), 0.0, 1.0)
	var h := ease_cubic_out(u)
	var arc := sin(PI * u)

	# 1. 先算牌心抛物弧线
	var pos := from_pos.lerp(target_pos, h) + Vector2(0.0, -145.0 * h * (1.0 - h))

	# 2. 叠加 Z 轴平面旋转（累计角度：起手 -20°，沿飞行方向多带 +12° 再回扇形目标角）
	var flight_dir := 1.0 if target_pos.x >= from_pos.x else -1.0
	var z_rot := lerpf(START_ROT_RAD, target_rot, h) + flight_dir * FLIGHT_OVERSHOOT_RAD * arc

	# 3. 叠加局部 Y 轴翻面（0°=背面 -> 90° 侧立约在 202 ms -> 180° 正面）
	var flip_u := clampf((u - FLIP_START_U) / maxf(0.01, FLIP_END_U - FLIP_START_U), 0.0, 1.0)
	var flip_smooth := smoothstep01(flip_u)
	var yaw_deg := flip_smooth * 180.0

	# 4. 缩放与抬升阴影（无夸张弹跳，落定平滑收住）
	var scale := lerpf(0.42, target_scale, h) + 0.045 * arc
	var shadow_lift := 24.0 * arc
	var ring_u := clampf((u - 0.72) / 0.28, 0.0, 1.0)
	var ring_alpha := sin(PI * ring_u) * 0.55 if u >= 0.72 and u < 1.0 else 0.0

	return {
		"pos": pos,
		"z_rot": z_rot,
		"yaw_deg": yaw_deg,
		"flip_t": flip_smooth,
		"scale": scale,
		"alpha": 1.0,
		"shadow_lift": shadow_lift,
		"ring_alpha": ring_alpha,
		"ring_u": ring_u,
		"settled": u >= 1.0,
	}

## 由局部 Y 轴翻面角 yaw_deg ∈ [0..180] 计算水平投影系数与正反面：
## - face_up: 严格越过 90° 才显示正面，避免正面文字镜像
## - scale_x: 永远保持正值（避免翻转镜像文字）
## - edge_weight: 侧立区权重 [0..1]，用于绘制 1–2 逻辑 px 金属边
static func eval_yaw_projection(yaw_deg: float) -> Dictionary:
	var rad := deg_to_rad(clampf(yaw_deg, 0.0, 180.0))
	var cos_y := cos(rad)
	var abs_cos := absf(cos_y)
	var face_up := yaw_deg > 90.0
	var edge_w := clampf(1.0 - abs_cos / 0.16, 0.0, 1.0)
	return {
		"face_up": face_up,
		"scale_x": maxf(0.015, abs_cos),
		"edge_weight": edge_w,
	}

## 计算当前姿态的右上牌角世界坐标（用于 70 ms 轨迹采样）
static func card_trail_corner(center: Vector2, z_rot: float, yaw_deg: float, scale_val: float, card_size: Vector2) -> Vector2:
	var proj := eval_yaw_projection(yaw_deg)
	var local_corner := Vector2(card_size.x * 0.48 * float(proj["scale_x"]) * scale_val, -card_size.y * 0.46 * scale_val)
	return center + local_corner.rotated(z_rot)

## 在牌 anim 字典中记录最近 70 ms 牌角轨迹（按真实时间老化）
static func push_corner_trail(anim: Dictionary, corner_pos: Vector2, real_delta: float, active: bool) -> void:
	var trail: Array = anim.get("corner_trail", [])
	for i in range(trail.size() - 1, -1, -1):
		var pt: Dictionary = trail[i]
		pt["age"] = float(pt.get("age", 0.0)) + real_delta
		if float(pt["age"]) > TRAIL_WINDOW_SEC:
			trail.remove_at(i)
	if active:
		if trail.is_empty() or Vector2(trail[trail.size() - 1]["pos"]).distance_to(corner_pos) >= 2.5:
			trail.append({"pos": corner_pos, "age": 0.0})
		while trail.size() > 12:
			trail.pop_front()
	anim["corner_trail"] = trail

## 绘制 70 ms 牌角拖尾（沿运动反方向淡出）
static func draw_corner_trail(ci: CanvasItem, trail: Array, col: Color = CardData.COL_GOLD_BRIGHT, alpha: float = 1.0) -> void:
	if trail.size() < 2 or alpha <= 0.01:
		return
	for i in range(1, trail.size()):
		var prev: Dictionary = trail[i - 1]
		var cur: Dictionary = trail[i]
		var age_u := clampf(1.0 - float(cur.get("age", 0.0)) / TRAIL_WINDOW_SEC, 0.0, 1.0)
		var seg_a := age_u * age_u * 0.52 * alpha
		if seg_a <= 0.01:
			continue
		var w := lerpf(0.8, 3.0, age_u)
		ci.draw_line(Vector2(prev["pos"]), Vector2(cur["pos"]), Color(col.r, col.g, col.b, seg_a), w, true)

## 绘制落桌光圈（严格画在牌下，不遮挡画心）
static func draw_under_ring(ci: CanvasItem, center: Vector2, ring_u: float, ring_alpha: float, col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	if ring_alpha <= 0.01:
		return
	var r := lerpf(32.0, 74.0, ease_cubic_out(ring_u))
	var pts := PackedVector2Array()
	for k in range(25):
		var a := float(k) * TAU / 24.0
		pts.append(center + Vector2(cos(a) * r, sin(a) * r * 0.42))
	ci.draw_polyline(pts, Color(col.r, col.g, col.b, ring_alpha * 0.65), 1.6, true)

## 绘制侧立金属薄边（严格 1–2 逻辑 px，不遮挡牌面）
static func draw_thin_metallic_edge(ci: CanvasItem, center: Vector2, z_rot: float, card_h: float, scale_val: float, edge_weight: float, col: Color = CardData.COL_GOLD_BRIGHT, alpha: float = 1.0) -> void:
	if edge_weight <= 0.05 or alpha <= 0.01:
		return
	var half_h := card_h * 0.5 * scale_val
	var axis := Vector2(0.0, 1.0).rotated(z_rot)
	var p0 := center - axis * half_h
	var p1 := center + axis * half_h
	var thickness := lerpf(1.0, 2.0, edge_weight)
	ci.draw_line(p0, p1, Color(col.r, col.g, col.b, edge_weight * alpha * 0.94), thickness, true)

## 容错静态补齐：切后台、重入或快进跳过时直接落到终点，不重抽、不改顺序、不补声音
static func snap_card_to_rest(anim: Dictionary, target_pos: Vector2, target_rot: float, target_scale: float, target_fold_sx: float = 1.0) -> void:
	var dur := float(anim.get("deal_dur", 0.36))
	anim["deal_delay"] = 0.0
	anim["deal_t"] = dur
	anim["pos"] = target_pos
	anim["pos_velocity"] = Vector2.ZERO
	anim["rot"] = target_rot
	anim["rot_velocity"] = 0.0
	anim["scale"] = target_scale
	anim["scale_velocity"] = 0.0
	anim["fold_sx"] = target_fold_sx
	anim["fold_velocity"] = 0.0
	anim["yaw_deg"] = 180.0
	anim["flip_t"] = 1.0
	anim["deal_alpha"] = 1.0
	anim["shadow_lift"] = 0.0
	anim["ring_alpha"] = 0.0
	anim["ring_u"] = 1.0
	anim["sheen_t"] = 0.0
	anim["sheen_fired"] = true
	anim["sound_played"] = true
	anim["brush_played"] = true
	anim["settle_haptic_done"] = true
	anim["corner_trail"] = []

## ── E 节「序章旋牌」（03）：0–880 ms（首见整圈 Z 轴累计角抛转）/ 220 ms（重温短版）/ 120 ms（减弱动态）──
static func eval_prologue_spin_pose(
	idx: int,
	stack_center: Vector2,
	target_pos: Vector2,
	target_rot: float,
	elapsed_sec: float,
	replay_short: bool = false,
	reduced_motion: bool = false
) -> Dictionary:
	if reduced_motion:
		var ru := clampf(elapsed_sec / REDUCED_FADE_SEC, 0.0, 1.0)
		return {
			"pos": target_pos,
			"z_rot": target_rot,
			"yaw_deg": 0.0,
			"scale": 1.0,
			"alpha": smoothstep01(ru),
			"shadow_lift": 0.0,
			"ring_alpha": 0.0,
			"ring_u": 1.0,
			"settled": elapsed_sec >= REDUCED_FADE_SEC,
		}
	if replay_short:
		var su := clampf(elapsed_sec / 0.22, 0.0, 1.0)
		var se := ease_cubic_out(su)
		return {
			"pos": stack_center.lerp(target_pos, se),
			"z_rot": lerpf(0.0, target_rot, se),
			"yaw_deg": 0.0,
			"scale": lerpf(0.92, 1.0, se),
			"alpha": 1.0,
			"shadow_lift": 10.0 * sin(PI * su),
			"ring_alpha": 0.0,
			"ring_u": 1.0,
			"settled": su >= 1.0,
		}
	var ms := clampf(elapsed_sec * 1000.0, 0.0, 880.0)
	var squash := smoothstep01(clampf(ms / 120.0, 0.0, 1.0)) - smoothstep01(clampf((ms - 120.0) / 120.0, 0.0, 1.0))
	if idx == 1:
		# 顶牌：0-120ms 逆时针蓄势 8° -> 120-630ms 顺时针整圈旋转（保留累计角 +371°）并最高抬起 76 逻辑 px -> 630-690ms 越中线 3° 停正
		var lift := sin(PI * clampf((ms - 120.0) / 583.0, 0.0, 1.0))
		var spin_u := smoothstep01(clampf((ms - 120.0) / 510.0, 0.0, 1.0))
		var settle_u := smoothstep01(clampf((ms - 630.0) / 60.0, 0.0, 1.0))
		var cum_deg := -8.0 * smoothstep01(clampf(ms / 120.0, 0.0, 1.0)) + 371.0 * spin_u - 3.0 * settle_u
		var base_rot := deg_to_rad(cum_deg) + target_rot * settle_u
		var pos := stack_center.lerp(target_pos, ease_cubic_out(clampf((ms - 120.0) / 560.0, 0.0, 1.0)))
		pos += Vector2(18.0 * sin(spin_u * TAU), -76.0 * lift + 12.0 * squash)
		var ring_u := clampf((ms - 632.0) / 248.0, 0.0, 1.0)
		var ring_a := sin(PI * ring_u) * 0.72 if ms >= 632.0 and ms < 880.0 else 0.0
		return {
			"pos": pos,
			"z_rot": base_rot,
			"yaw_deg": 0.0,
			"scale": 1.0 + 0.14 * lift - 0.03 * squash,
			"alpha": 1.0,
			"shadow_lift": 76.0 * lift,
			"ring_alpha": ring_a,
			"ring_u": ring_u,
			"settled": ms >= 880.0,
		}
	# 左右两张：沿桌面向两侧滑出，各自转约 ±14° 扇形展开，晚半拍贴稳
	var side := -1.0 if idx == 0 else 1.0
	var open_u := smoothstep01(clampf((ms - 122.0) / 521.0, 0.0, 1.0))
	var settle_bob := sin(PI * clampf((ms - 554.0) / 244.0, 0.0, 1.0)) * 8.0
	var start_p := stack_center + Vector2(side * (10.0 - 5.0 * squash), 10.0)
	var pos_lr := start_p.lerp(target_pos, open_u) + Vector2(0.0, -settle_bob)
	var rot_lr := lerpf(side * deg_to_rad(5.0), target_rot + side * deg_to_rad(4.0) * (1.0 - open_u), open_u)
	return {
		"pos": pos_lr,
		"z_rot": rot_lr,
		"yaw_deg": 0.0,
		"scale": lerpf(0.94, 1.0, open_u),
		"alpha": 1.0,
		"shadow_lift": 12.0 * sin(PI * open_u),
		"ring_alpha": 0.0,
		"ring_u": 1.0,
		"settled": ms >= 880.0,
	}

## ── E 节「契约对翻」（08）：0–580 ms（0-100ms 错开三层 -> 中牌先翻、左右晚 45/90ms 错峰翻开 -> 430-580ms 落稳）──
static func eval_pact_flip_pose(
	idx: int,
	stack_center: Vector2,
	target_pos: Vector2,
	target_rot: float,
	elapsed_sec: float,
	reduced_motion: bool = false
) -> Dictionary:
	if reduced_motion:
		var ru := clampf(elapsed_sec / REDUCED_FADE_SEC, 0.0, 1.0)
		return {
			"pos": target_pos,
			"z_rot": target_rot,
			"yaw_deg": 180.0,
			"scale": 1.0,
			"alpha": smoothstep01(ru),
			"name_alpha": smoothstep01(ru),
			"settled": elapsed_sec >= REDUCED_FADE_SEC,
		}
	var ms := clampf(elapsed_sec * 1000.0, 0.0, 580.0)
	var d := float(idx - 1)
	var delay := 0.0 if idx == 1 else (45.0 if idx == 0 else 90.0)
	var split := smoothstep01(clampf(ms / 300.0, 0.0, 1.0))
	var flip_u := smoothstep01(clampf((ms - (100.0 + delay)) / 294.0, 0.0, 1.0))
	var float_arc := sin(PI * clampf(ms / 500.0, 0.0, 1.0))
	var start_p := stack_center + Vector2(d * 18.0, absf(d) * 10.0)
	var pos := start_p.lerp(target_pos, split) + Vector2(-d * 18.0 * float_arc, -28.0 * float_arc)
	var z_rot := lerpf(d * deg_to_rad(5.0), target_rot, split) + d * deg_to_rad(10.0) * float_arc
	var yaw_deg := flip_u * 180.0
	var settle_ms := 430.0 + delay
	var name_a := smoothstep01(clampf((ms - (settle_ms - 40.0)) / 110.0, 0.0, 1.0))
	return {
		"pos": pos,
		"z_rot": z_rot,
		"yaw_deg": yaw_deg,
		"scale": 1.0 + 0.06 * float_arc,
		"alpha": 1.0,
		"name_alpha": name_a,
		"settled": ms >= settle_ms,
	}

## ── E 节「战后揭牌」（09）：复用 480 ms 单张 + 140 ms 错峰（三张合计 760 ms，约 221/361/501 ms 依次过 90° 侧面）──
static func eval_card_pick_reveal_pose(
	idx: int,
	deck_origin: Vector2,
	target_pos: Vector2,
	target_rot: float,
	elapsed_sec: float,
	dur_sec: float = 0.48,
	reduced_motion: bool = false
) -> Dictionary:
	if reduced_motion:
		var ru := clampf(elapsed_sec / REDUCED_FADE_SEC, 0.0, 1.0)
		return {
			"pos": target_pos,
			"z_rot": target_rot,
			"yaw_deg": 180.0,
			"scale": 1.0,
			"alpha": smoothstep01(ru),
			"ring_alpha": 0.0,
			"ring_u": 1.0,
			"settled": elapsed_sec >= REDUCED_FADE_SEC,
		}
	var u := clampf(elapsed_sec / maxf(0.01, dur_sec), 0.0, 1.0)
	var v := ease_cubic_out(u)
	var tilt := sin(PI * u)
	var d := float(idx - 1)
	var start_p := deck_origin + Vector2(d * 10.0, 0.0)
	var pos := start_p.lerp(target_pos, v) + Vector2(0.0, -58.0 * tilt)
	var flip_u := smoothstep01(clampf((u - 0.10) / 0.72, 0.0, 1.0))
	var yaw_deg := flip_u * 180.0
	var z_rot := lerpf(-d * deg_to_rad(7.0), target_rot, v) + d * deg_to_rad(23.0) * sin(PI * v)
	return {
		"pos": pos,
		"z_rot": z_rot,
		"yaw_deg": yaw_deg,
		"scale": lerpf(0.88, 1.0, v) + 0.07 * tilt,
		"alpha": 1.0,
		"ring_alpha": tilt * 0.62 if u < 1.0 else 0.0,
		"ring_u": u,
		"settled": u >= 1.0,
	}
