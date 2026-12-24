extends Node2D

# ── Layout Constants (720 x 1280 Portrait) ───────────────────────────────────
const VIEW_W := 720.0
const VIEW_H := 1280.0
const COLS := 3
const ROWS := 5
const GRID_RECT := Rect2(73.0, 233.0, 574.0, 690.0)
const ROW_YS: Array[float] = [233.0, 349.0, 474.0, 610.0, 758.0, 923.0]
const GRID_TOP_LEFT_X := 135.0
const GRID_TOP_RIGHT_X := 585.0
const GRID_BOT_LEFT_X := 73.0
const GRID_BOT_RIGHT_X := 647.0
const CELL_W := 180.0
const CELL_H := 138.0
const MAX_HAND := 5
const MAX_WAVES := 10
const MAX_HP := 4000
const DRAW_COST := 2

# 顶部功能小按钮（清晰区隔：核心操作在底部，辅助功能在右上）
const BTN_CODEX := Rect2(492.0, 146.0, 74.0, 32.0)
const BTN_RESET := Rect2(572.0, 146.0, 52.0, 32.0)
const BTN_MUTE := Rect2(630.0, 146.0, 44.0, 32.0)

# 底部核心操作栏（2 个大号主按钮 + 1 个倍速开关）
const BTN_DRAW := Rect2(54.0, 944.0, 212.0, 54.0)
const BTN_WAVE := Rect2(278.0, 944.0, 294.0, 54.0)
const BTN_SPEED := Rect2(584.0, 944.0, 82.0, 54.0)

const BTN_TITLE_START := Rect2(216.0, 814.0, 288.0, 72.0)
const BTN_CARD_SKIP := Rect2(205.0, 854.0, 310.0, 54.0)
const BTN_TUT_SKIP := Rect2(574.0, 184.0, 100.0, 34.0)
const CODEX_RECT := Rect2(28.0, 166.0, 664.0, 884.0)
const END_PANEL_RECT := Rect2(88.0, 290.0, 544.0, 668.0)
const BTN_END_RETRY := Rect2(240.0, 796.0, 240.0, 66.0)
const GAME_FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"

enum Phase { TITLE, PREP, BATTLE, CARD_PICK, RELIC_PICK, VICTORY, DEFEAT }

# ── Fonts, Audio, VFX & State ────────────────────────────────────────────────
var font: Font
var sfx: TarotSfx
var vfx: VfxEngine
var phase: Phase = Phase.TITLE
var wave: int = 1
var hp: int = MAX_HP
var mana: int = 8
var max_mana_per_wave: int = 6

var hand: Array[String] = []
var hand_lift: Array[float] = []
var hand_anim: Array[Dictionary] = []
var play_fly_fx: Array[Dictionary] = []
var deck_in_fx: Array[Dictionary] = []
var draw_btn_pulse: float = 0.0
var _frame_shake := Vector2.ZERO
var _last_play_origin := Vector2.ZERO
var _last_play_from_drag: bool = false
var _deal_seq: int = 0
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []
var card_choices: Array[String] = []
var card_pick_anim: Array[Dictionary] = []
var pending_card_pick_after_relic: bool = false
var codex_open: bool = false
var hover_pick_idx: int = -1

# 第 1 波 3 步交互引导（0=放霜狼, 1=雷鹰叠放融合, 2=埋暗牌并开战, 3=完成）
const IDLE_GUIDE_DELAY := 4.5
var tutorial_step: int = 0
var tutorial_first_cell := Vector2i(1, 2)
var idle_timer: float = 0.0
var guide_fade: float = 0.0

var selected_hand_idx: int = -1
var drag_hand_idx: int = -1
var is_dragging: bool = false
var drag_start_pos := Vector2.ZERO
var drag_pos := Vector2.ZERO
var hover_cell := Vector2i(-1, -1)
var hover_pos := Vector2(-999.0, -999.0)
var hover_hand_idx: int = -1
var hover_relic_idx: int = -1
var hover_codex_idx: int = -1

# 3D 陀螺仪 / 视差卡牌鉴赏状态
var inspect_card_id: String = ""
var inspect_is_relic: bool = false
var inspect_open_t: float = 0.0
var inspect_tilt := Vector2.ZERO
var inspect_tilt_target := Vector2.ZERO
var inspect_gyro_accum := Vector2.ZERO
var inspect_press_idx: int = -1
var inspect_press_t: float = 0.0

var grid_units: Dictionary = {}   # Vector2i -> Dictionary
var grid_traps: Dictionary = {}   # Vector2i -> Dictionary
var enemies: Array[Dictionary] = []
var spawn_queue: Array[Dictionary] = []
var wave_timer: float = 0.0

var relics: Array[String] = []
var relic_choices: Array[String] = []
var bell_used: bool = false
var hourglass_used_this_wave: bool = false

var chain_count: int = 0
var chain_decay_timer: float = 0.0
var chain_bonus_mult: float = 0.5
var last_trap_pos := Vector2.ZERO
var battle_speed: float = 1.0
var wave_preview_text: String = ""
var wave_preview_is_boss: bool = false
var max_chain: int = 0
var total_kills: int = 0
var total_fusions: int = 0

var hitstop_timer: float = 0.0
var shake_timer: float = 0.0
var shake_strength: float = 0.0
var global_time: float = 0.0
var toast_text: String = ""
var toast_timer: float = 0.0

var flip_fx: Array[Dictionary] = []
var floaters: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	var bundled_font := load(GAME_FONT_PATH) as Font
	if bundled_font != null:
		font = bundled_font
	else:
		push_warning("内置字体加载失败，回退至 SystemFont: " + GAME_FONT_PATH)
		var sys_font := SystemFont.new()
		sys_font.font_names = PackedStringArray([
			"PingFang SC", "STHeiti", "Hiragino Sans GB",
			"Noto Sans CJK SC", "Microsoft YaHei", "sans-serif"
		])
		font = sys_font
	sfx = TarotSfx.new()
	add_child(sfx)
	vfx = VfxEngine.new()
	_start_new_game()
	phase = Phase.TITLE

func _start_new_game() -> void:
	phase = Phase.PREP
	wave = 1
	hp = MAX_HP
	mana = 8
	hand.clear()
	hand_lift.clear()
	hand_anim.clear()
	play_fly_fx.clear()
	deck_in_fx.clear()
	draw_btn_pulse = 0.0
	_last_play_origin = Vector2.ZERO
	_last_play_from_drag = false
	_deal_seq = 0
	draw_pile.clear()
	discard_pile.clear()
	card_choices.clear()
	card_pick_anim.clear()
	pending_card_pick_after_relic = false
	codex_open = false
	hover_pick_idx = -1
	tutorial_step = 0
	tutorial_first_cell = Vector2i(1, 2)
	idle_timer = 0.0
	guide_fade = 0.0
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	hover_cell = Vector2i(-1, -1)
	hover_pos = Vector2(-999.0, -999.0)
	hover_hand_idx = -1
	hover_relic_idx = -1
	hover_codex_idx = -1
	inspect_card_id = ""
	inspect_is_relic = false
	inspect_open_t = 0.0
	inspect_tilt = Vector2.ZERO
	inspect_tilt_target = Vector2.ZERO
	inspect_gyro_accum = Vector2.ZERO
	inspect_press_idx = -1
	inspect_press_t = 0.0
	grid_units.clear()
	grid_traps.clear()
	enemies.clear()
	spawn_queue.clear()
	relics.clear()
	relic_choices.clear()
	bell_used = false
	hourglass_used_this_wave = false
	chain_count = 0
	chain_decay_timer = 0.0
	chain_bonus_mult = 0.5
	last_trap_pos = Vector2.ZERO
	battle_speed = 1.0
	max_chain = 0
	total_kills = 0
	total_fusions = 0
	flip_fx.clear()
	floaters.clear()
	wave_timer = 0.0
	if vfx != null:
		vfx.reset(VIEW_W, VIEW_H)

	# 起手赠送 1 件开局法器 & 4 张高联动起手牌（霜狼+雷鹰可直接体验融合）+ 12 张抽牌堆
	relics.append("eye")
	hand = ["wolf", "eagle", "spike_trap", "chain_fuse"]
	hand_lift = [0.0, 0.0, 0.0, 0.0]
	for i in range(hand.size()):
		_enqueue_hand_deal(i, BTN_DRAW.get_center(), float(i) * 0.085, 0.36)
	draw_pile.assign(CardData.STARTER_DRAW_PILE)
	_shuffle_strings(draw_pile)
	_refresh_wave_preview()
	_show_toast("按金色指引 3 步上手，或直接拖拽手牌布阵")
	queue_redraw()

func _hand_slot_target_center(idx: int, total: int) -> Vector2:
	var cw := 130.0
	var ch := 194.0
	var gap := 8.0 if total >= 5 else 14.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var norm := 0.0 if total <= 1 else (float(idx) / float(total - 1) - 0.5) * 2.0
	var lift := hand_lift[idx] if idx < hand_lift.size() else (28.0 if idx == selected_hand_idx else 0.0)
	var arc_dip := absf(norm) * 5.0 if (idx != selected_hand_idx and idx != hover_hand_idx) else 0.0
	var x := start_x + float(idx) * (cw + gap) + cw * 0.5
	var y := 1040.0 + ch * 0.5 - lift + arc_dip
	return Vector2(x, y)

func _hand_slot_fan_rot(idx: int, total: int) -> float:
	if total <= 1 or idx == selected_hand_idx or idx == hover_hand_idx:
		return 0.0
	var norm := (float(idx) / float(total - 1) - 0.5) * 2.0
	return norm * 0.036

func _enqueue_hand_deal(idx: int, from_pos: Vector2, delay: float, dur: float = 0.36) -> void:
	while hand_anim.size() <= idx:
		hand_anim.append({})
	_deal_seq += 1
	hand_anim[idx] = {
		"pos": from_pos,
		"from_pos": from_pos,
		"rot": -0.34,
		"scale": 0.42,
		"deal_delay": delay,
		"deal_t": 0.0,
		"deal_dur": dur,
		"flip_t": 0.0,
		"sheen_t": 0.0,
		"sheen_fired": false,
		"sound_played": false,
		"seq": _deal_seq,
	}

func _sync_hand_lift(delta: float) -> void:
	while hand_lift.size() < hand.size():
		hand_lift.append(0.0)
	while hand_lift.size() > hand.size():
		hand_lift.pop_back()
	for i in range(hand.size()):
		var target := 0.0
		if i == selected_hand_idx:
			target = 28.0
		elif i == hover_hand_idx and not is_dragging:
			target = 16.0
		hand_lift[i] = lerpf(hand_lift[i], target, minf(1.0, delta * 14.0))

func _sync_hand_anim(delta: float) -> void:
	var n := hand.size()
	while hand_anim.size() < n:
		var k := hand_anim.size()
		var tc := _hand_slot_target_center(k, n)
		hand_anim.append({
			"pos": tc, "from_pos": tc, "rot": _hand_slot_fan_rot(k, n), "scale": 1.0,
			"deal_delay": 0.0, "deal_t": 1.0, "deal_dur": 0.36, "flip_t": 1.0,
			"sheen_t": 0.0, "sheen_fired": true, "sound_played": true, "seq": 0,
		})
	while hand_anim.size() > n:
		hand_anim.pop_back()

	for i in range(n):
		var a: Dictionary = hand_anim[i]
		var target_c := _hand_slot_target_center(i, n)
		var target_rot := _hand_slot_fan_rot(i, n)
		var target_sc := 1.05 if i == selected_hand_idx else (1.03 if (i == hover_hand_idx and not is_dragging) else 1.0)
		var delay := float(a.get("deal_delay", 0.0))
		if delay > 0.0:
			# 标题幕布下暂停发牌计时，入座开局后才开始 4 连发牌飞出
			if phase != Phase.TITLE:
				delay = maxf(0.0, delay - delta)
				a["deal_delay"] = delay
			continue
		var dur := float(a.get("deal_dur", 0.36))
		var dt := float(a.get("deal_t", dur))
		if dt < dur:
			if not bool(a.get("sound_played", true)):
				a["sound_played"] = true
				draw_btn_pulse = 1.0
				var fp: Vector2 = a.get("from_pos", BTN_DRAW.get_center())
				if vfx != null:
					vfx.add_sparks(fp, CardData.COL_GOLD_FX, 5, 45.0, 125.0, 0.22)
					vfx.add_ring(fp, 8.0, 36.0, CardData.COL_GOLD_BRIGHT, 0.22, 2.2)
				if sfx != null:
					sfx.play_card_deal(int(a.get("seq", 0)) % 6)
			dt = minf(dur, dt + delta)
			a["deal_t"] = dt
			var u := clampf(dt / maxf(0.01, dur), 0.0, 1.0)
			# ease-out-cubic 飞入轨迹 + 二次贝塞尔拱起弧线
			var e := 1.0 - pow(1.0 - u, 3.0)
			var from_p: Vector2 = a.get("from_pos", BTN_DRAW.get_center())
			var mid_p := (from_p + target_c) * 0.5 + Vector2(0.0, -145.0)
			a["pos"] = from_p.lerp(mid_p, e).lerp(mid_p.lerp(target_c, e), e)
			# ease-out-back 轻微弹性放大
			var c1 := 1.70158
			var c3 := c1 + 1.0
			var eb := 1.0 + c3 * pow(u - 1.0, 3.0) + c1 * pow(u - 1.0, 2.0)
			a["scale"] = lerpf(0.42, target_sc, eb)
			a["rot"] = lerpf(-0.36, target_rot, e)
			var flip_t := clampf((u - 0.28) / 0.56, 0.0, 1.0)
			a["flip_t"] = flip_t
			if flip_t >= 0.5 and not bool(a.get("sheen_fired", false)):
				a["sheen_fired"] = true
				a["sheen_t"] = 1.0
		else:
			var k := minf(1.0, delta * 15.0)
			a["pos"] = a["pos"].lerp(target_c, k)
			a["rot"] = lerpf(float(a["rot"]), target_rot, minf(1.0, delta * 14.0))
			a["scale"] = lerpf(float(a["scale"]), target_sc, minf(1.0, delta * 14.0))
			a["flip_t"] = 1.0
		a["sheen_t"] = maxf(0.0, float(a.get("sheen_t", 0.0)) - delta * 2.1)

func _process(delta: float) -> void:
	global_time += delta
	_sync_hand_lift(delta)
	_sync_hand_anim(delta)
	_update_inspector_motion(delta)
	var can_idle_guide := (phase == Phase.PREP and wave == 1 and tutorial_step < 3 and not codex_open and inspect_card_id == "" and not is_dragging and not _is_hand_dealing() and play_fly_fx.is_empty())
	if can_idle_guide:
		idle_timer += delta
	else:
		idle_timer = 0.0
	if can_idle_guide and idle_timer >= IDLE_GUIDE_DELAY:
		guide_fade = minf(1.0, guide_fade + delta * 1.4)
	else:
		guide_fade = maxf(0.0, guide_fade - delta * 4.8)
	if draw_btn_pulse > 0.0:
		draw_btn_pulse = maxf(0.0, draw_btn_pulse - delta * 3.2)
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - delta)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		if vfx != null:
			vfx.update(0.0, delta, VIEW_W, VIEW_H)
		_update_card_flight_fx(delta)
		queue_redraw()
		return

	var sim_delta := delta * (battle_speed if phase == Phase.BATTLE else 1.0)
	if chain_decay_timer > 0.0:
		chain_decay_timer -= sim_delta
		if chain_decay_timer <= 0.0:
			chain_count = 0
			last_trap_pos = Vector2.ZERO

	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["kick"] = maxf(0.0, float(u["kick"]) - sim_delta * 4.8)
		u["flash"] = maxf(0.0, float(u["flash"]) - sim_delta * 5.2)
		var s_del := float(u.get("spawn_delay", 0.0))
		if s_del > 0.0:
			s_del = maxf(0.0, s_del - delta)
			u["spawn_delay"] = s_del
			if s_del <= 0.0 and not bool(u.get("impact_done", true)):
				u["impact_done"] = true
				u.erase("prev_id")
				var cc := _cell_center(key)
				if bool(u.get("is_fusion", false)):
					var fused_name := _unit_display_name(u)
					var u_star := _unit_star(u)
					var u_stats := _unit_stats(u)
					var is_asc := bool(u.get("is_ascend", false))
					var is_myth := bool(u_stats.get("is_mythic", false))
					var ac: Color = u_stats.get("accent", CardData.COL_GOLD_BRIGHT)
					var traits_arr: Array = u_stats.get("traits", [])
					var sub_txt := " · ".join(PackedStringArray(traits_arr.slice(0, mini(2, traits_arr.size()))))
					if vfx != null:
						vfx.add_fusion_pillar(cc, fused_name)
						vfx.add_fusion_reveal(cc, str(u.get("prev_id", u["id"])), str(u["id"]), fused_name, sub_txt, u_star, ac)
					hitstop_timer = maxf(hitstop_timer, 0.09 if is_asc else (0.08 if is_myth else 0.065))
					_add_shake(0.32 if is_asc else 0.26, 12.0 if is_asc else 9.5)
					var prefix := "★★★ 冠位升华 · %s!" if is_asc else ("神话融合 · %s!" if is_myth else "万象融合 · %s!")
					_add_floater(cc + Vector2(0, -158), prefix % fused_name, ac if not is_asc else CardData.COL_GOLD_BRIGHT, 25 if is_asc else 23)
					if sfx != null:
						sfx.play_fusion()
				else:
					if vfx != null:
						vfx.add_ring(cc + Vector2(0, 12.0), 12.0, 68.0, CardData.COL_IVORY_LIGHT, 0.30, 3.4)
						vfx.add_sparks(cc + Vector2(0, 10.0), CardData.COL_IVORY, 12, 65.0, 200.0, 0.32)
					_add_shake(0.08, 3.2)
					if sfx != null:
						sfx.play_unit_place()
		elif float(u.get("spawn_t", 0.0)) > 0.0:
			u["spawn_t"] = maxf(0.0, float(u["spawn_t"]) - delta)

	for key: Vector2i in grid_traps.keys():
		var t: Dictionary = grid_traps[key]
		var p_del := float(t.get("place_delay", 0.0))
		if p_del > 0.0:
			p_del = maxf(0.0, p_del - delta)
			t["place_delay"] = p_del
			if p_del <= 0.0 and not bool(t.get("impact_done", true)):
				t["impact_done"] = true
				var cc := _cell_center(key)
				if vfx != null:
					vfx.add_ring(cc, 10.0, 60.0, CardData.COL_WAX_LIGHT, 0.28, 3.2)
					vfx.add_sparks(cc, CardData.COL_WAX_LIGHT, 10, 60.0, 175.0, 0.28)
				_add_floater(cc, "已盖牌", CardData.COL_IVORY_LIGHT, 19)
				if sfx != null:
					sfx.play_trap_place()
		elif float(t.get("place_t", 0.0)) > 0.0:
			t["place_t"] = maxf(0.0, float(t["place_t"]) - delta)

	_update_fx(sim_delta)
	_update_card_flight_fx(delta)
	_update_card_pick_anim(delta)
	if vfx != null:
		vfx.update(sim_delta, delta, VIEW_W, VIEW_H)

	if phase == Phase.BATTLE:
		_update_battle(sim_delta)

	queue_redraw()

func _update_battle(delta: float) -> void:
	wave_timer += delta

	# 刷怪（沿微透视列中心进入，Boss/终局魔王降临带全屏血裂警报与震屏）
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", rng.randi_range(0, COLS - 1)))
		var spawn_y := ROW_YS[0] - 18.0
		var pos := Vector2(_lane_x(col, spawn_y), spawn_y)
		var kind: String = item["kind"]
		var is_boss := (kind == "boss" or kind == "boss_final")
		enemies.append({
			"kind": kind,
			"col": col,
			"pos": pos,
			"hp": float(item["hp"]),
			"max_hp": float(item["hp"]),
			"speed": float(item["speed"]),
			"dmg": int(item["dmg"]),
			"slow_immune": bool(item.get("slow_immune", false)),
			"haste_t": 0.0,
			"split_done": false,
			"scale_extra": 1.0,
			"boss_skill_cd": 5.2,
			"boss_title": str(item.get("boss_title", "守关妖王")),
			"flash": 0.0,
			"freeze": 0.0,
			"root": 0.0,
			"vuln": 1.0,
			"poison_t": 0.0,
			"poison_dps": 0.0,
			"poison_spread": false,
			"poison_tick": 0.0,
			"wobble": rng.randf() * TAU,
			"dash_t": rng.randf_range(0.6, 1.4),
			"dead": false,
		})
		if vfx != null:
			vfx.add_ring(pos + Vector2(0, 18.0), 8.0, 64.0 if is_boss else 34.0, CardData.COL_WAX_LIGHT, 0.32, 3.2)
		if is_boss:
			_add_shake(0.42 if kind == "boss_final" else 0.35, 13.0 if kind == "boss_final" else 11.0)
			if sfx != null:
				sfx.play_core_hit()
			if vfx != null:
				var b_title := str(item.get("boss_title", "守关妖王降临"))
				var b_sub := str(item.get("boss_sub", "第 %d 波终极压迫 · 优先叠连锁破防" % wave))
				vfx.trigger_boss_alert(pos.x, b_title, b_sub)

	# 重置骑士阻挡计数
	var blocked_by: Dictionary = {}
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var block_cap: int = int(_unit_stats(u).get("block", 0))
		if block_cap > 0:
			blocked_by[key] = block_cap

	# 敌人移动（含猎犬突袭 / 石魔免控 / 焚咒加速 / 终局魔王裂隙召唤）& 触发盖卡
	var summoned_this_tick: Array[Dictionary] = []
	for e: Dictionary in enemies:
		if bool(e["dead"]):
			continue
		e["wobble"] = float(e["wobble"]) + delta * (8.5 if e["kind"] == "hound" else (4.2 if e["kind"] == "golem" else 6.8))
		e["flash"] = maxf(0.0, float(e["flash"]) - delta * 5.5)
		e["freeze"] = maxf(0.0, float(e["freeze"]) - delta)
		e["root"] = maxf(0.0, float(e["root"]) - delta)
		e["haste_t"] = maxf(0.0, float(e.get("haste_t", 0.0)) - delta)
		var pt := float(e.get("poison_t", 0.0))
		if pt > 0.0:
			pt = maxf(0.0, pt - delta)
			e["poison_t"] = pt
			var p_tick := float(e.get("poison_tick", 0.0)) + delta
			if p_tick >= 0.50:
				p_tick -= 0.50
				var pdmg := float(e.get("poison_dps", 16.0)) * 0.50
				_damage_enemy(e, pdmg, false)
				if vfx != null:
					vfx.add_sparks(e["pos"] + Vector2(0, -14.0), CardData.COL_POISON, 3, 24.0, 68.0, 0.24)
			e["poison_tick"] = p_tick
			if bool(e["dead"]):
				continue

		# 终局魔王周期裂隙召唤：每 5.5 秒在邻列唤出 1 只黑墨猎犬
		if e["kind"] == "boss_final" and float(e["pos"].y) > ROW_YS[0] + 40.0:
			e["boss_skill_cd"] = float(e.get("boss_skill_cd", 5.5)) - delta
			if float(e["boss_skill_cd"]) <= 0.0:
				e["boss_skill_cd"] = 5.6
				var s_col := (int(e["col"]) + (1 if rng.randf() < 0.5 else 2)) % COLS
				var sy := maxf(ROW_YS[0] + 10.0, float(e["pos"].y) - 24.0)
				var spos := Vector2(_lane_x(s_col, sy), sy)
				summoned_this_tick.append({
					"kind": "hound", "col": s_col, "pos": spos,
					"hp": roundf(58.0 * (1.0 + float(wave - 1) * 0.30)),
					"max_hp": roundf(58.0 * (1.0 + float(wave - 1) * 0.30)),
					"speed": 72.0, "dmg": 190, "slow_immune": false,
					"haste_t": 0.0, "split_done": false, "scale_extra": 0.88,
					"flash": 0.5, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
					"wobble": rng.randf() * TAU, "dash_t": 1.2, "dead": false,
				})
				if vfx != null:
					vfx.add_beam(e["pos"], spos, CardData.COL_WAX_LIGHT, 0.36, 4.0, true)
					vfx.add_ring(spos, 10.0, 62.0, CardData.COL_WAX_LIGHT, 0.35, 3.2)
				_add_floater(e["pos"] + Vector2(0, -56.0), "蚀日裂隙 · 召唤!", CardData.COL_WAX_LIGHT, 20)

		var cell := _pos_to_cell(e["pos"])
		var is_blocked := false
		if cell.x >= 0 and blocked_by.has(cell) and int(blocked_by[cell]) > 0:
			is_blocked = true
			blocked_by[cell] = int(blocked_by[cell]) - 1
			var knight: Dictionary = grid_units[cell]
			if rng.randf() < delta * 1.45:
				_damage_enemy(e, 14.0 * _unit_dmg_mult(knight), false)
			if bool(e["dead"]):
				continue

		if float(e["root"]) <= 0.0 and not is_blocked:
			var dash_mult := 1.0
			if e["kind"] == "hound":
				e["dash_t"] = float(e["dash_t"]) - delta
				if float(e["dash_t"]) <= 0.0:
					e["dash_t"] = 2.1
				elif float(e["dash_t"]) > 1.65:
					dash_mult = 1.65
			var haste_mult := 1.38 if float(e.get("haste_t", 0.0)) > 0.0 else 1.0
			var freeze_mult := 1.0 if bool(e.get("slow_immune", false)) else (0.50 if float(e["freeze"]) > 0.0 else 1.0)
			var spd := float(e["speed"]) * dash_mult * haste_mult * freeze_mult
			var ny := float(e["pos"].y) + spd * delta
			e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)

		# 检查踩到盖卡
		cell = _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tr: Dictionary = grid_traps[cell]
			var tid: String = tr["id"]
			var trigger: String = CardData.CARDS[tid]["trigger"]
			if trigger == "step":
				_trigger_trap(cell, e)
			elif trigger == "low_hp" and float(e["hp"]) <= float(e["max_hp"]) * 0.55:
				_trigger_trap(cell, e)

		# 抵达底线扣道心
		if float(e["pos"].y) >= ROW_YS[5] + 6.0 and not bool(e["dead"]):
			e["dead"] = true
			_take_core_damage(int(e["dmg"]))

	for sm: Dictionary in summoned_this_tick:
		enemies.append(sm)

	# 我方石雕守卫攻击（带方向后坐力 + 高质感弹道/连锁光束 + 命中震荡波）
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["cd"] = float(u["cd"]) - delta
		if float(u["cd"]) > 0.0:
			continue
		var data := _unit_stats(u)
		var u_star := _unit_star(u)
		var range_px := float(data["range"]) * CELL_H
		var u_pos := _cell_center(key)
		var target: Dictionary = _find_target(u_pos, range_px)
		if target.is_empty():
			continue
		u["cd"] = float(data["rate"])
		u["kick"] = 1.0
		var aim_dir: Vector2 = (target["pos"] - u_pos).normalized()
		u["recoil"] = aim_dir * 8.0
		var dmg := float(data["dmg"]) * _unit_dmg_mult(u)
		var col: Color = data.get("accent", data.get("color", CardData.COL_GOLD_FX))
		var muzzle := u_pos + Vector2(0, -18.0)
		_damage_enemy(target, dmg, false)
		if sfx != null:
			sfx.play_attack()

		var chain_hits: int = int(data.get("chain_hits", 0))
		var aoe: float = float(data.get("aoe", 0.0))
		var w_boost := 1.4 if u_star >= 3 else (1.18 if u_star >= 2 else 1.0)
		if vfx != null:
			if chain_hits > 0:
				vfx.add_beam(muzzle, target["pos"], col, 0.24, 3.6 * w_boost, true)
				vfx.add_ring(target["pos"], 6.0, (44.0 if aoe > 0.0 else 36.0) * w_boost, col, 0.24, 2.6 * w_boost)
				vfx.add_sparks(target["pos"], col, 7 + (u_star - 1) * 3, 70.0, 210.0, 0.26)
			elif aoe > 0.0:
				vfx.add_beam(muzzle, target["pos"], col, 0.20, 4.2 * w_boost, false)
				vfx.add_ring(target["pos"], 14.0, aoe * CELL_W * 0.85, col, 0.34, 4.2 * w_boost)
				vfx.add_sparks(target["pos"], CardData.COL_GOLD_BRIGHT, 12 + (u_star - 1) * 4, 100.0, 270.0, 0.35)
			else:
				vfx.add_projectile(muzzle, target["pos"], col, 0.14, 6.5 * w_boost)
				vfx.add_sparks(target["pos"], col, 5 + (u_star - 1) * 2, 60.0, 170.0, 0.22)

		if float(data.get("slow", 0.0)) > 0.0:
			if not bool(target.get("slow_immune", false)):
				target["freeze"] = maxf(float(target["freeze"]), 2.2)
				if vfx != null:
					vfx.add_ring(target["pos"], 8.0, 42.0, CardData.COL_ICE, 0.28, 2.8)

		var pdps := float(data.get("poison_dps", 0.0))
		if pdps > 0.0:
			target["poison_t"] = maxf(float(target.get("poison_t", 0.0)), float(data.get("poison_dur", 3.2)))
			target["poison_dps"] = maxf(float(target.get("poison_dps", 0.0)), pdps * _unit_dmg_mult(u))
			if bool(data.get("poison_spread", false)):
				target["poison_spread"] = true
			if vfx != null:
				vfx.add_ring(target["pos"], 6.0, 38.0, CardData.COL_POISON, 0.26, 2.4)

		var ab := float(data.get("armor_break", 0.0))
		if ab > 1.0:
			target["vuln"] = maxf(float(target["vuln"]), ab)
			if vfx != null:
				vfx.add_ring(target["pos"], 8.0, 44.0, CardData.COL_BRASS_LIGHT, 0.24, 2.6)

		if chain_hits > 0:
			var prev_pos: Vector2 = target["pos"]
			var hit_list: Array = [target]
			for _h in range(chain_hits):
				var nxt := _find_nearest_excluding(prev_pos, 260.0, hit_list)
				if nxt.is_empty():
					break
				hit_list.append(nxt)
				if ab > 1.0:
					nxt["vuln"] = maxf(float(nxt["vuln"]), ab)
				_damage_enemy(nxt, dmg * 0.72, false)
				if vfx != null:
					vfx.add_beam(prev_pos, nxt["pos"], CardData.COL_GOLD_FX, 0.24, 3.0, true)
					vfx.add_sparks(nxt["pos"], CardData.COL_GOLD_BRIGHT, 6, 70.0, 180.0, 0.24)
				prev_pos = nxt["pos"]

		if aoe > 0.0:
			for other: Dictionary in enemies:
				if other != target and not bool(other["dead"]) and other["pos"].distance_to(target["pos"]) <= aoe * CELL_W:
					_damage_enemy(other, dmg * 0.65, false)

	# 清理死亡敌人
	for i in range(enemies.size() - 1, -1, -1):
		if bool(enemies[i]["dead"]):
			enemies.remove_at(i)

	# 波次结束判定
	if phase == Phase.BATTLE and spawn_queue.is_empty() and enemies.is_empty():
		_finish_wave()

func _trigger_trap(cell: Vector2i, trigger_enemy: Dictionary) -> void:
	if not grid_traps.has(cell):
		return
	var tr: Dictionary = grid_traps[cell]
	var tid: String = tr["id"]
	grid_traps.erase(cell)

	chain_count += 1
	max_chain = maxi(max_chain, chain_count)
	var trigger_chain := chain_count
	chain_decay_timer = 2.8
	var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
	var data: Dictionary = CardData.CARDS[tid]
	var base_dmg := float(data["dmg"])
	var c_pos := _cell_center(cell)
	if vfx != null and trigger_chain >= 2 and last_trap_pos != Vector2.ZERO and last_trap_pos.distance_to(c_pos) > 10.0:
		vfx.add_chain_link(last_trap_pos, c_pos)
	last_trap_pos = c_pos

	for fi in range(floaters.size() - 1, -1, -1):
		if str(floaters[fi]["text"]) == "已盖牌" and floaters[fi]["pos"].distance_to(c_pos) < 80.0:
			floaters.remove_at(fi)

	flip_fx.append({
		"pos": c_pos, "t": 0.62, "max_t": 0.62,
		"id": tid, "name": data["name"], "roman": data.get("roman", ""), "chain": trigger_chain,
	})
	hitstop_timer = maxf(hitstop_timer, minf(0.04 + float(trigger_chain) * 0.025, 0.12))
	_add_shake(0.20 + float(trigger_chain) * 0.06, 6.5 + float(trigger_chain) * 3.6)
	if vfx != null:
		vfx.add_ring(c_pos, 18.0, 128.0 + float(mini(trigger_chain, 4)) * 22.0, CardData.COL_GOLD_BRIGHT, 0.44, 4.8)
		vfx.add_ring(c_pos, 10.0, 88.0, CardData.COL_WAX_LIGHT, 0.34, 3.2)
		vfx.add_sparks(c_pos, CardData.COL_GOLD_BRIGHT, 16 + mini(trigger_chain * 6, 24), 100.0, 320.0, 0.45)
		vfx.add_sparks(c_pos, CardData.COL_WAX_LIGHT, 8, 80.0, 220.0, 0.36)
		vfx.add_decal(c_pos, 46.0, Color(0.28, 0.07, 0.05, 0.42), 1.8)
		if trigger_chain >= 2:
			vfx.add_chain_stamp(trigger_chain, mult)
	if sfx != null:
		sfx.play_chain(trigger_chain)

	if chain_count <= 1:
		_add_floater(c_pos + Vector2(0, -40), "翻牌 · %s!" % data["name"], CardData.COL_GOLD_BRIGHT, 21)

	if relics.has("eye"):
		mana += 1

	# 星界先知被动：翻牌射出双金箭
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var extra_bolts: int = int(_unit_stats(u).get("on_flip_bolts", 0))
		if extra_bolts > 0:
			u["kick"] = 1.0
			for _b in range(extra_bolts):
				var tgt := _find_target(_cell_center(key), 999.0)
				if not tgt.is_empty():
					_damage_enemy(tgt, 52.0 * mult, true)
					if vfx != null:
						vfx.add_beam(_cell_center(key) + Vector2(0, -20), tgt["pos"], CardData.COL_GOLD_BRIGHT, 0.26, 3.6, true)

	# 秘银沙漏：首张盖卡双发
	var times := 1
	if relics.has("hourglass") and not hourglass_used_this_wave:
		hourglass_used_this_wave = true
		times = 2
		_add_floater(c_pos + Vector2(0, -72), "秘银沙漏 · 双发!", CardData.COL_BRASS_LIGHT, 19)

	for _r in range(times):
		match tid:
			"spike_trap":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 0.95:
						e["root"] = 2.0
						e["vuln"] = 1.35
						_damage_enemy(e, base_dmg * mult, true)
			"eclipse_mirror":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.4:
						var ny := maxf(ROW_YS[0] + 10.0, float(e["pos"].y) - 210.0)
						e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)
						_damage_enemy(e, base_dmg * mult, true)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.28, 3.8, true)
			"chain_fuse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.1:
						_damage_enemy(e, base_dmg * mult, true)
				var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
				for d: Vector2i in dirs:
					var nc := cell + d
					if grid_traps.has(nc):
						if vfx != null:
							vfx.add_beam(c_pos, _cell_center(nc), CardData.COL_GOLD_BRIGHT, 0.34, 4.4, true)
							vfx.add_chain_link(c_pos, _cell_center(nc))
						_trigger_trap(nc, trigger_enemy)
			"chalice_doom":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.45:
						_damage_enemy(e, base_dmg * mult, true)
			"blood_altar":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.10:
						_damage_enemy(e, base_dmg * mult, true)
				hp = mini(MAX_HP, hp + 150)
				_add_floater(c_pos + Vector2(0, -68), "+150 道心", CardData.COL_WAX_LIGHT, 21)
			"time_snare":
				if vfx != null:
					vfx.add_ring(c_pos, 16.0, CELL_W * 1.35, CardData.COL_ICE, 0.42, 3.8)
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.35:
						e["root"] = maxf(float(e["root"]), 2.6)
						if not bool(e.get("slow_immune", false)):
							e["freeze"] = maxf(float(e["freeze"]), 2.6)
						e["vuln"] = maxf(float(e["vuln"]), 1.25)
						_damage_enemy(e, base_dmg * mult, true)
			"mirror_curse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.15:
						var pct_dmg := minf(360.0, float(e["hp"]) * 0.22 * mult)
						_damage_enemy(e, maxf(base_dmg * mult, pct_dmg), true)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.26, 3.6, true)

	# 双匙印：连锁>=3 全屏落雷
	if relics.has("keys") and trigger_chain >= 3:
		_add_floater(GRID_RECT.get_center(), "双匙印 · 全屏落雷!", CardData.COL_GOLD_BRIGHT, 28)
		for e: Dictionary in enemies:
			if not bool(e["dead"]):
				_damage_enemy(e, 95.0 * mult, true)
				if vfx != null:
					vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 40.0), e["pos"], CardData.COL_GOLD_BRIGHT, 0.34, 4.5, true)
					vfx.add_ring(e["pos"], 8.0, 52.0, CardData.COL_GOLD_BRIGHT, 0.30, 3.2)

func _damage_enemy(e: Dictionary, raw_dmg: float, from_trap: bool) -> void:
	if bool(e["dead"]):
		return
	var dmg := raw_dmg * float(e["vuln"])
	e["hp"] = float(e["hp"]) - dmg
	e["flash"] = 1.0
	if from_trap or dmg >= 45.0:
		_add_floater(e["pos"] + Vector2(rng.randf_range(-16, 16), -22), str(int(roundf(dmg))), CardData.COL_GOLD_BRIGHT if from_trap else CardData.COL_IVORY_LIGHT, 21 if from_trap else 17)
	# 影魅分身半血分裂：拆出 1 只小型高速分身
	if e["kind"] == "wraith" and not bool(e.get("split_done", false)) and float(e["hp"]) > 0.0 and float(e["hp"]) <= float(e["max_hp"]) * 0.50:
		e["split_done"] = true
		e["scale_extra"] = 0.78
		var alt_col := (int(e["col"]) + (1 if rng.randf() < 0.5 else 2)) % COLS
		var ny := float(e["pos"].y)
		var clone_pos := Vector2(_lane_x(alt_col, ny), ny)
		var clone_hp := maxf(32.0, float(e["hp"]))
		enemies.append({
			"kind": "wraith", "col": alt_col, "pos": clone_pos,
			"hp": clone_hp, "max_hp": clone_hp, "speed": float(e["speed"]) * 1.15,
			"dmg": 150, "slow_immune": false, "haste_t": 0.0, "split_done": true,
			"scale_extra": 0.74, "flash": 0.6, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
			"wobble": rng.randf() * TAU, "dash_t": 1.0, "dead": false,
		})
		if vfx != null:
			vfx.add_beam(e["pos"], clone_pos, CardData.COL_STORM, 0.28, 3.0, true)
			vfx.add_ring(clone_pos, 8.0, 48.0, CardData.COL_STORM, 0.30, 2.8)
		_add_floater(e["pos"] + Vector2(0, -40), "影魅分裂!", CardData.COL_STORM, 18)
	if float(e["hp"]) <= 0.0:
		e["dead"] = true
		total_kills += 1
		var is_boss: bool = (e["kind"] == "boss" or e["kind"] == "boss_final")
		if is_boss:
			_add_shake(0.36, 13.0)
		# 蚀毒多头蛇剧毒传染：宿敌毙命时向周边扩散剧毒
		if bool(e.get("poison_spread", false)) and float(e.get("poison_t", 0.0)) > 0.0:
			var spread_cnt := 0
			for ally: Dictionary in enemies:
				if ally != e and not bool(ally["dead"]) and ally["pos"].distance_to(e["pos"]) <= 220.0:
					ally["poison_t"] = maxf(float(ally.get("poison_t", 0.0)), 3.2)
					ally["poison_dps"] = maxf(float(ally.get("poison_dps", 0.0)), float(e.get("poison_dps", 24.0)))
					ally["poison_spread"] = true
					spread_cnt += 1
			if spread_cnt > 0:
				if vfx != null:
					vfx.add_ring(e["pos"], 10.0, 140.0, CardData.COL_POISON, 0.38, 3.6)
				_add_floater(e["pos"] + Vector2(0, -32), "蚀毒传染!", CardData.COL_POISON, 18)
		# 焚咒侍从亡语：为周边妖物施加 2.4 秒狂热加速
		if e["kind"] == "acolyte":
			var boosted := 0
			for ally: Dictionary in enemies:
				if ally != e and not bool(ally["dead"]) and ally["pos"].distance_to(e["pos"]) <= 260.0:
					ally["haste_t"] = maxf(float(ally.get("haste_t", 0.0)), 2.4)
					boosted += 1
			if boosted > 0:
				if vfx != null:
					vfx.add_ring(e["pos"], 12.0, 160.0, CardData.COL_WAX_LIGHT, 0.42, 4.2)
				_add_floater(e["pos"] + Vector2(0, -34), "焚咒狂热!", CardData.COL_WAX_LIGHT, 19)
		if sfx != null:
			sfx.play_enemy_kill()
		if vfx != null:
			vfx.add_death_burst(e["pos"], is_boss)
		var cell := _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tid: String = grid_traps[cell]["id"]
			if CardData.CARDS[tid]["trigger"] == "death":
				_trigger_trap(cell, e)

func _take_core_damage(amount: int) -> void:
	hp -= amount
	_add_shake(0.28, 10.0)
	if vfx != null:
		vfx.trigger_flash(CardData.COL_WAX_LIGHT, 0.24)
	if sfx != null:
		sfx.play_core_hit()
	_add_floater(Vector2(VIEW_W * 0.5, ROW_YS[5] - 18.0), "-%d 道心" % amount, CardData.COL_WAX_LIGHT, 26)
	if hp <= 0:
		if relics.has("bell") and not bell_used:
			bell_used = true
			hp = 1200
			for e: Dictionary in enemies:
				e["dead"] = true
				if vfx != null:
					vfx.add_death_burst(e["pos"], e["kind"] == "boss")
			_show_toast("黑金金钟发动！免死并震退全屏妖物")
		else:
			hp = 0
			phase = Phase.DEFEAT

func _finish_wave() -> void:
	if wave >= MAX_WAVES:
		phase = Phase.VICTORY
		if sfx != null:
			sfx.play_fusion()
		return
	var bonus_mana := 0
	for key: Vector2i in grid_units.keys():
		bonus_mana += int(_unit_stats(grid_units[key]).get("mana_gen", 0))
	if relics.has("compass"):
		bonus_mana += 2
	if relics.has("chalice"):
		hp = mini(MAX_HP, hp + 400)
		_add_floater(Vector2(VIEW_W * 0.5, 220.0), "圣血圣杯 · +400 道心", CardData.COL_GOLD_BRIGHT, 21)
	mana += max_mana_per_wave + bonus_mana
	chain_bonus_mult = 0.5
	chain_count = 0
	hourglass_used_this_wave = false
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	codex_open = false
	tutorial_step = 3

	if wave == 3 or wave == 5 or wave == 8:
		var pool: Array[String] = []
		for r_id: String in CardData.RELICS.keys():
			if not relics.has(r_id):
				pool.append(r_id)
		_shuffle_strings(pool)
		relic_choices = pool.slice(0, mini(3, pool.size()))
		if relic_choices.size() > 0:
			pending_card_pick_after_relic = true
			phase = Phase.RELIC_PICK
			_show_toast("击败守关妖王！请先选择 1 件法器")
			return

	_enter_card_pick("第 %d 波捷报 · 灵气 +%d，请择 1 张牌入库" % [wave, max_mana_per_wave + bonus_mana])

func _enter_card_pick(msg: String) -> void:
	_prepare_card_choices()
	card_pick_anim.clear()
	for i in range(card_choices.size()):
		card_pick_anim.append({
			"delay": float(i) * 0.14, "t": 0.0, "dur": 0.48,
			"flip_t": 0.0, "sheen_t": 0.0, "sheen_fired": false, "sound_played": false,
		})
	phase = Phase.CARD_PICK
	hover_pick_idx = -1
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	_show_toast(msg)

func _update_card_pick_anim(delta: float) -> void:
	if phase != Phase.CARD_PICK:
		return
	for i in range(card_pick_anim.size()):
		var a: Dictionary = card_pick_anim[i]
		var dl := float(a["delay"])
		if dl > 0.0:
			a["delay"] = maxf(0.0, dl - delta)
			continue
		var t := float(a["t"])
		var dur := float(a["dur"])
		if t < dur:
			if not bool(a["sound_played"]):
				a["sound_played"] = true
				if sfx != null:
					sfx.play_card_deal(i)
			t = minf(dur, t + delta)
			a["t"] = t
			var u := t / maxf(0.01, dur)
			var ft := clampf((u - 0.10) / 0.72, 0.0, 1.0)
			a["flip_t"] = ft
			if ft >= 0.5 and not bool(a["sheen_fired"]):
				a["sheen_fired"] = true
				a["sheen_t"] = 1.0
				if sfx != null:
					sfx.play_ui_click()
		else:
			a["flip_t"] = 1.0
		a["sheen_t"] = maxf(0.0, float(a["sheen_t"]) - delta * 1.9)

func _prepare_card_choices() -> void:
	card_choices.clear()
	var unit_pool: Array[String] = []
	var non_unit_pool: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if int(CardData.CARDS[cid]["type"]) == CardData.CardType.UNIT:
			unit_pool.append(cid)
		else:
			non_unit_pool.append(cid)
	_shuffle_strings(unit_pool)
	_shuffle_strings(non_unit_pool)
	if unit_pool.size() > 0:
		card_choices.append(unit_pool[0])
	if non_unit_pool.size() > 0:
		card_choices.append(non_unit_pool[0])
	var rest: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if not card_choices.has(cid):
			rest.append(cid)
	_shuffle_strings(rest)
	while card_choices.size() < 3 and rest.size() > 0:
		card_choices.append(rest.pop_back())
	_shuffle_strings(card_choices)

func _advance_to_next_wave(msg: String) -> void:
	wave += 1
	phase = Phase.PREP
	hover_pick_idx = -1
	_refresh_wave_preview()
	_draw_cards(3 if relics.has("compass") else 2)
	_show_toast(msg)

func _refresh_wave_preview() -> void:
	var list := CardData.get_wave_enemies(wave)
	wave_preview_is_boss = CardData.BOSS_WAVES.has(wave)
	if wave_preview_is_boss:
		wave_preview_text = "第 %d 波预警：%d 敌 · 含守关妖王！" % [wave, list.size()]
	else:
		wave_preview_text = "第 %d 波预告：共 %d 敌 · 拖牌布阵后点击开战" % [wave, list.size()]

func _shuffle_strings(arr: Array[String]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

func _start_wave() -> void:
	if phase != Phase.PREP:
		return
	codex_open = false
	tutorial_step = 3
	phase = Phase.BATTLE
	selected_hand_idx = -1
	wave_timer = 0.0
	spawn_queue = CardData.get_wave_enemies(wave)
	for item: Dictionary in spawn_queue:
		item["col"] = rng.randi_range(0, COLS - 1)
	if vfx != null:
		var sub := "守关妖王压阵 · 巧用盖牌连锁破局" if CardData.BOSS_WAVES.has(wave) else "共 %d 只妖物突进 · 可随时补埋暗牌" % spawn_queue.size()
		vfx.add_banner("第 %d 波 · 妖潮来袭" % wave, sub, CardData.COL_WAX_LIGHT if CardData.BOSS_WAVES.has(wave) else CardData.COL_GOLD_FX, 1.55)
	_show_toast("第 %d 波开始！盖卡将在触发时自动翻开" % wave)

func _draw_cards(count: int) -> int:
	var drawn := 0
	var start_pt := BTN_DRAW.get_center()
	for _i in range(count):
		if hand.size() >= MAX_HAND:
			break
		if draw_pile.is_empty():
			if not discard_pile.is_empty():
				draw_pile.assign(discard_pile)
				discard_pile.clear()
				_shuffle_strings(draw_pile)
				_show_toast("牌库已重洗（%d 张）" % draw_pile.size())
			else:
				var fallback: String = CardData.DRAW_POOL[rng.randi_range(0, CardData.DRAW_POOL.size() - 1)]
				draw_pile.append(fallback)
		var cid: String = draw_pile.pop_back()
		hand.append(cid)
		hand_lift.append(0.0)
		_enqueue_hand_deal(hand.size() - 1, start_pt, float(drawn) * 0.095, 0.36)
		drawn += 1
	if drawn > 0:
		draw_btn_pulse = 1.0
	return drawn

func _enqueue_play_fly(cid: String, mode: String, from_pos: Vector2, to_pos: Vector2, dur: float) -> void:
	play_fly_fx.append({
		"id": cid, "mode": mode, "from": from_pos, "to": to_pos,
		"t": 0.0, "dur": dur,
	})

func _consume_hand_card(idx: int) -> Vector2:
	var origin := _last_play_origin
	if origin == Vector2.ZERO:
		if idx < hand_anim.size() and hand_anim[idx].has("pos"):
			origin = hand_anim[idx]["pos"]
		else:
			origin = _hand_card_rect(idx).get_center()
	_last_play_origin = Vector2.ZERO
	hand.remove_at(idx)
	if idx < hand_lift.size():
		hand_lift.remove_at(idx)
	if idx < hand_anim.size():
		hand_anim.remove_at(idx)
	return origin

func _try_play_card(idx: int, cell: Vector2i) -> void:
	if idx < 0 or idx >= hand.size():
		_last_play_origin = Vector2.ZERO
		_last_play_from_drag = false
		return
	var cid: String = hand[idx]
	var data: Dictionary = CardData.CARDS[cid]
	var cost: int = int(data["cost"])
	if mana < cost:
		_last_play_origin = Vector2.ZERO
		_last_play_from_drag = false
		_show_toast("灵气不足（需要 %d）" % cost)
		return

	var from_drag := _last_play_from_drag
	_last_play_from_drag = false
	var ctype: int = int(data["type"])
	if ctype == CardData.CardType.UNIT:
		if not grid_units.has(cell):
			mana -= cost
			var origin := _consume_hand_card(idx)
			discard_pile.append(cid)
			selected_hand_idx = -1
			var fly_dur := 0.16 if from_drag else 0.25
			_enqueue_play_fly(cid, "unit", origin, _cell_center(cell), fly_dur)
			grid_units[cell] = {
				"id": cid, "cd": 0.25, "kick": 1.0, "flash": 0.8, "recoil": Vector2.ZERO,
				"spawn_delay": fly_dur * 0.72, "spawn_t": 0.30, "spawn_max": 0.30,
				"impact_done": false, "is_fusion": false,
			}
			if tutorial_step == 0:
				tutorial_first_cell = cell
				tutorial_step = 1
		else:
			var existing: Dictionary = grid_units[cell]
			var ex_star := _unit_star(existing)
			if ex_star == 1:
				var res := CardData.resolve_fusion(existing["id"], cid)
				if not res.is_empty():
					var prev_id: String = existing["id"]
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					if tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": res["visual_id"], "prev_id": prev_id, "fusion": res,
						"cd": 0.2, "kick": 1.3, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.38, "spawn_max": 0.38,
						"impact_done": false, "is_fusion": true, "is_ascend": false,
					}
					if relics.has("serpent"):
						_draw_cards(2)
			elif ex_star == 2:
				var base_f: Dictionary = existing.get("fusion", {}).duplicate(true)
				if base_f.is_empty():
					var bdata: Dictionary = CardData.CARDS[existing["id"]]
					base_f = {
						"id": existing["id"], "visual_id": existing["id"], "name": bdata["name"],
						"dmg": float(bdata["dmg"]), "rate": float(bdata["rate"]), "range": float(bdata["range"]),
						"slow": float(bdata.get("slow", 0.0)), "chain_hits": int(bdata.get("chain_hits", 0)),
						"block": int(bdata.get("block", 0)), "aoe": float(bdata.get("aoe", 0.0)),
						"mana_gen": int(bdata.get("mana_gen", 0)), "on_flip_bolts": int(bdata.get("on_flip_bolts", 0)),
						"poison_dps": float(bdata.get("poison_dps", 0.0)), "poison_dur": float(bdata.get("poison_dur", 0.0)),
						"poison_spread": bool(bdata.get("poison_spread", false)), "armor_break": float(bdata.get("armor_break", 1.0)),
						"accent": bdata.get("color", CardData.COL_GOLD_BRIGHT), "color": bdata.get("color", CardData.COL_GOLD_BRIGHT),
						"is_mythic": true, "star": 2, "tier": 2, "sources": [existing["id"]],
					}
				var asc := CardData.ascend_fusion(base_f, cid)
				if not asc.is_empty():
					var prev_id: String = existing["id"]
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					if tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": asc["visual_id"], "prev_id": prev_id, "fusion": asc,
						"cd": 0.15, "kick": 1.45, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.42, "spawn_max": 0.42,
						"impact_done": false, "is_fusion": true, "is_ascend": true,
					}
					if relics.has("serpent"):
						_draw_cards(2)
			else:
				_last_play_origin = Vector2.ZERO
				_show_toast("此处已达 ★★★ 冠位巅峰")

	elif ctype == CardData.CardType.TRAP:
		if grid_traps.has(cell):
			_last_play_origin = Vector2.ZERO
			_show_toast("此格已埋有暗牌")
			return
		mana -= cost
		var origin := _consume_hand_card(idx)
		discard_pile.append(cid)
		selected_hand_idx = -1
		var fly_dur := 0.19 if from_drag else 0.29
		_enqueue_play_fly(cid, "trap", origin, _cell_center(cell), fly_dur)
		grid_traps[cell] = {
			"id": cid, "place_delay": fly_dur * 0.85, "place_t": 0.24, "place_max": 0.24,
			"impact_done": false,
		}

	elif ctype == CardData.CardType.SPELL:
		match cid:
			"fusion_pact":
				if _auto_fuse_on_board():
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.44)
					if tutorial_step <= 1:
						tutorial_step = 2
					if sfx != null:
						sfx.play_fusion()
					if relics.has("serpent"):
						_draw_cards(2)
				else:
					_last_play_origin = Vector2.ZERO
					_show_toast("场上暂无可融合的一对灵兽")
			"draw_tome":
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.42)
				_draw_cards(2)
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("秘典抽牌：抽取 2 张")
			"overload":
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.42)
				chain_bonus_mult += 0.5
				if vfx != null:
					vfx.trigger_flash(CardData.COL_GOLD_FX, 0.20)
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("黑金超载：本波连锁每层 +50% 伤害")
			"soul_harvest":
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.42)
				var harvested := 0
				for e: Dictionary in enemies:
					if not bool(e["dead"]):
						var was_alive := not bool(e["dead"])
						_damage_enemy(e, 85.0, true)
						if vfx != null:
							vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 28.0), e["pos"], CardData.COL_WAX_LIGHT, 0.30, 4.2, true)
						if was_alive and bool(e["dead"]):
							harvested += 1
				if harvested > 0:
					mana += harvested
					_add_floater(GRID_RECT.get_center(), "灵魂收割 · 灵气 +%d" % harvested, CardData.COL_GOLD_BRIGHT, 24)
				if vfx != null:
					vfx.trigger_flash(CardData.COL_WAX_LIGHT, 0.18)
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("灵魂收割：全屏 85 伤，斩杀回灵 +%d" % harvested)
			"trap_echo":
				var empty_cells: Array[Vector2i] = []
				for rr in [1, 2, 3, 0, 4]:
					for cc_i in range(COLS):
						var c_try := Vector2i(cc_i, rr)
						if not grid_traps.has(c_try):
							empty_cells.append(c_try)
				if empty_cells.is_empty():
					_last_play_origin = Vector2.ZERO
					_show_toast("棋盘暗牌已满，无法发动暗牌回响")
					return
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.42)
				var echo_traps := ["spike_trap", "chain_fuse"]
				var placed := 0
				for k in range(mini(2, empty_cells.size())):
					var pick_i := rng.randi_range(0, empty_cells.size() - 1)
					var ec := empty_cells[pick_i]
					empty_cells.remove_at(pick_i)
					grid_traps[ec] = {"id": echo_traps[k], "place_delay": 0.14, "place_t": 0.24, "place_max": 0.24, "impact_done": false}
					placed += 1
				if sfx != null:
					sfx.play_trap_place()
				_show_toast("暗牌回响：已在 %d 处自动埋下暗牌" % placed)

func _auto_fuse_on_board() -> bool:
	var keys := grid_units.keys()
	var pick_a := Vector2i(-1, -1)
	var pick_b := Vector2i(-1, -1)
	var pick_res := {}
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var ka: Vector2i = keys[i]
			var kb: Vector2i = keys[j]
			if _unit_star(grid_units[ka]) != 1 or _unit_star(grid_units[kb]) != 1:
				continue
			var res := CardData.resolve_fusion(grid_units[ka]["id"], grid_units[kb]["id"])
			if res.is_empty():
				continue
			if bool(res.get("is_mythic", false)):
				pick_a = ka
				pick_b = kb
				pick_res = res
				break
			elif pick_res.is_empty():
				pick_a = ka
				pick_b = kb
				pick_res = res
		if not pick_res.is_empty() and bool(pick_res.get("is_mythic", false)):
			break
	if pick_res.is_empty():
		return false
	var pa := _cell_center(pick_a)
	var pb := _cell_center(pick_b)
	var prev_id: String = grid_units[pick_a]["id"]
	grid_units.erase(pick_b)
	grid_units[pick_a] = {
		"id": pick_res["visual_id"], "fusion": pick_res,
		"cd": 0.15, "kick": 1.3, "flash": 1.0, "recoil": Vector2.ZERO,
	}
	var traits_arr: Array = pick_res.get("traits", [])
	var sub_txt := " · ".join(PackedStringArray(traits_arr.slice(0, mini(2, traits_arr.size()))))
	if vfx != null:
		vfx.add_beam(pb, pa, CardData.COL_GOLD_BRIGHT, 0.42, 5.0, true)
		vfx.add_fusion_pillar(pa, str(pick_res["name"]))
		vfx.add_fusion_reveal(pa, prev_id, str(pick_res["visual_id"]), str(pick_res["name"]), sub_txt, 2, pick_res.get("accent", CardData.COL_GOLD_BRIGHT))
	_add_shake(0.28, 10.0)
	_add_floater(pa + Vector2(0, -64), "契约融合 · %s!" % str(pick_res["name"]), CardData.COL_GOLD_BRIGHT, 26)
	return true

# ── Fusion Detection & Unit Metadata Helpers ─────────────────────────────────
func _unit_stats(u: Dictionary) -> Dictionary:
	if u.has("fusion") and u["fusion"] is Dictionary and not (u["fusion"] as Dictionary).is_empty():
		return u["fusion"]
	return CardData.CARDS[u["id"]]

func _unit_display_name(u: Dictionary) -> String:
	return str(_unit_stats(u).get("name", u["id"]))

func _unit_star(u: Dictionary) -> int:
	if u.has("fusion") and u["fusion"] is Dictionary:
		return int(u["fusion"].get("star", 2))
	return int(CardData.CARDS[u["id"]].get("tier", 1))

func _unit_sources_text(u: Dictionary) -> String:
	if not u.has("fusion"):
		return ""
	var srcs: Array = u["fusion"].get("sources", [])
	if srcs.is_empty():
		return ""
	var names: PackedStringArray = []
	for sid in srcs:
		var k := str(sid)
		names.append(str(CardData.CARDS[k]["name"]) if CardData.CARDS.has(k) else k)
	return "来源：" + " + ".join(names)

func _get_board_fusion_targets(cid: String) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	if not CardData.CARDS.has(cid):
		return res
	if int(CardData.CARDS[cid]["type"]) != CardData.CardType.UNIT:
		return res
	for cell: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[cell]
		var st := _unit_star(u)
		if st == 1:
			var f := CardData.resolve_fusion(u["id"], cid)
			if not f.is_empty():
				res.append({
					"cell": cell, "result": f["visual_id"], "result_name": f["name"],
					"is_mythic": bool(f.get("is_mythic", false)), "is_ascend": false,
					"accent": f.get("accent", CardData.COL_GOLD_BRIGHT), "partner": u["id"],
				})
		elif st == 2:
			res.append({
				"cell": cell, "result": u["id"], "result_name": _unit_display_name(u),
				"is_mythic": false, "is_ascend": true,
				"accent": CardData.COL_GOLD_BRIGHT, "partner": u["id"],
			})
	return res

func _has_hand_fusion_pair(idx: int) -> bool:
	if idx < 0 or idx >= hand.size():
		return false
	var cid := hand[idx]
	if not CardData.CARDS.has(cid) or int(CardData.CARDS[cid]["type"]) != CardData.CardType.UNIT:
		return false
	for j in range(hand.size()):
		if j == idx:
			continue
		var oid := hand[j]
		if CardData.CARDS.has(oid) and int(CardData.CARDS[oid]["type"]) == CardData.CardType.UNIT:
			return true
	return false

func _has_hand_mythic_pair(idx: int) -> bool:
	if idx < 0 or idx >= hand.size():
		return false
	var cid := hand[idx]
	if not CardData.CARDS.has(cid) or int(CardData.CARDS[cid]["type"]) != CardData.CardType.UNIT:
		return false
	for j in range(hand.size()):
		if j == idx:
			continue
		if CardData.find_fusion(cid, hand[j]) != "":
			return true
	return false

# ── Input ────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover(event.position)
		if inspect_card_id == "" and not codex_open and drag_hand_idx >= 0 and drag_hand_idx < hand.size():
			drag_pos = event.position
			if not is_dragging and drag_pos.distance_to(drag_start_pos) >= 10.0:
				is_dragging = true
				idle_timer = 0.0
				selected_hand_idx = drag_hand_idx
				inspect_press_idx = -1
				inspect_press_t = 0.0
	elif event is InputEventKey and event.pressed and not event.echo:
		idle_timer = 0.0
		if inspect_card_id != "" and event.keycode == KEY_ESCAPE:
			_close_card_inspector()
			return
		if codex_open and event.keycode == KEY_ESCAPE:
			codex_open = false
			if sfx != null:
				sfx.play_ui_click()
			return
		if phase == Phase.TITLE and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_KP_ENTER):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
			return
		if not codex_open and (phase == Phase.PREP or phase == Phase.BATTLE):
			if event.keycode >= KEY_1 and event.keycode <= KEY_5:
				var idx: int = event.keycode - KEY_1
				if idx < hand.size():
					selected_hand_idx = -1 if selected_hand_idx == idx else idx
					if sfx != null:
						sfx.play_ui_click()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		idle_timer = 0.0
		if inspect_card_id != "":
			_close_card_inspector()
			return
		if phase == Phase.CARD_PICK:
			for i in range(card_choices.size()):
				if _pick_card_rect(i, card_choices.size()).has_point(event.position):
					_open_card_inspector(card_choices[i], false)
					return
		elif phase == Phase.RELIC_PICK:
			for i in range(relic_choices.size()):
				if _relic_card_rect(i, relic_choices.size()).has_point(event.position):
					_open_card_inspector(relic_choices[i], true)
					return
		elif phase == Phase.PREP or phase == Phase.BATTLE:
			for i in range(hand.size()):
				if _hand_card_rect(i).has_point(event.position):
					_open_card_inspector(hand[i], false)
					return
			for i in range(relics.size()):
				if event.position.distance_to(_relic_slot_center(i)) <= 38.0:
					_open_card_inspector(relics[i], true)
					return
			var rcell := _pos_to_cell(event.position)
			if rcell.x >= 0:
				if grid_units.has(rcell):
					_open_card_inspector(str(grid_units[rcell]["id"]), false)
					return
				elif grid_traps.has(rcell):
					_open_card_inspector(str(grid_traps[rcell]["id"]), false)
					return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		idle_timer = 0.0
		if event.pressed:
			if inspect_card_id != "":
				_close_card_inspector()
				return
			if codex_open:
				var codex_res := ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"]
				var inner_l := CODEX_RECT.position.x + 106.0
				var inner_r := CODEX_RECT.end.x - 106.0
				var row_start_y := CODEX_RECT.position.y + 230.0
				for r_i in range(codex_res.size()):
					var cy := row_start_y + float(r_i) * 66.0
					var row_r := Rect2(inner_l - 4.0, cy - 30.0, (inner_r - inner_l) + 8.0, 60.0)
					if row_r.has_point(event.position):
						_open_card_inspector(codex_res[r_i], false)
						return
				if BTN_CODEX.has_point(event.position) or not CODEX_RECT.has_point(event.position):
					codex_open = false
					if sfx != null:
						sfx.play_ui_click()
				return
			if phase == Phase.PREP or phase == Phase.BATTLE:
				if tutorial_step < 3 and BTN_TUT_SKIP.has_point(event.position):
					tutorial_step = 3
					if sfx != null:
						sfx.play_ui_click()
					return
				for i in range(hand.size()):
					if _hand_card_rect(i).has_point(event.position):
						drag_hand_idx = i
						drag_start_pos = event.position
						drag_pos = event.position
						is_dragging = false
						inspect_press_idx = i
						inspect_press_t = 0.0
						return
			_handle_click(event.position)
		else:
			inspect_press_idx = -1
			inspect_press_t = 0.0
			if drag_hand_idx >= 0:
				var idx := drag_hand_idx
				var was_drag := is_dragging
				drag_hand_idx = -1
				is_dragging = false
				if idx < hand.size():
					var is_spell := int(CardData.CARDS[hand[idx]]["type"]) == CardData.CardType.SPELL
					if was_drag:
						var cell := _pos_to_cell(event.position)
						if cell.x >= 0:
							_last_play_origin = drag_pos
							_last_play_from_drag = true
							_try_play_card(idx, cell)
						elif is_spell and event.position.y < 960.0:
							_last_play_origin = drag_pos
							_last_play_from_drag = true
							_try_play_card(idx, Vector2i(1, 2))
						else:
							selected_hand_idx = -1
					else:
						if is_spell and selected_hand_idx == idx:
							_try_play_card(idx, Vector2i(1, 2))
						else:
							selected_hand_idx = -1 if selected_hand_idx == idx else idx
							if sfx != null:
								sfx.play_ui_click()

func _update_hover(pos: Vector2) -> void:
	hover_pos = pos
	hover_pick_idx = -1
	if phase == Phase.CARD_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(card_choices.size()):
			if _pick_card_rect(i, card_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if phase == Phase.RELIC_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(relic_choices.size()):
			if _relic_card_rect(i, relic_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if codex_open:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		hover_codex_idx = -1
		var inner_l := CODEX_RECT.position.x + 106.0
		var inner_r := CODEX_RECT.end.x - 106.0
		var row_start_y := CODEX_RECT.position.y + 230.0
		for r_i in range(5):
			var cy := row_start_y + float(r_i) * 66.0
			if Rect2(inner_l - 4.0, cy - 30.0, (inner_r - inner_l) + 8.0, 60.0).has_point(pos):
				hover_codex_idx = r_i
				break
		return
	hover_codex_idx = -1
	if phase != Phase.PREP and phase != Phase.BATTLE:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		return
	hover_cell = _pos_to_cell(pos)
	hover_hand_idx = -1
	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			hover_hand_idx = i
			break
	hover_relic_idx = -1
	for i in range(5):
		if pos.distance_to(_relic_slot_center(i)) <= 38.0:
			hover_relic_idx = i
			break

func _handle_click(pos: Vector2) -> void:
	if phase == Phase.TITLE:
		if BTN_TITLE_START.has_point(pos):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
		return

	if phase == Phase.RELIC_PICK:
		for i in range(relic_choices.size()):
			var r := _relic_card_rect(i, relic_choices.size())
			if r.has_point(pos):
				relics.append(relic_choices[i])
				var rname: String = CardData.RELICS[relic_choices[i]]["name"]
				relic_choices.clear()
				hover_pick_idx = -1
				if sfx != null:
					sfx.play_ui_click()
				if pending_card_pick_after_relic:
					pending_card_pick_after_relic = false
					_enter_card_pick("获得法器【%s】，请择 1 张牌入库" % rname)
				else:
					_advance_to_next_wave("获得法器【%s】，进入第 %d 波" % [rname, wave + 1])
				return
		return

	if phase == Phase.CARD_PICK:
		for i in range(card_choices.size()):
			var cr := _pick_card_rect(i, card_choices.size())
			if cr.has_point(pos):
				var chosen: String = card_choices[i]
				var cname: String = CardData.CARDS[chosen]["name"]
				deck_in_fx.append({
					"id": chosen, "from": cr.get_center(), "to": BTN_DRAW.get_center(),
					"t": 0.0, "dur": 0.36,
				})
				draw_pile.append(chosen)
				card_choices.clear()
				if sfx != null:
					sfx.play_ui_click()
				_advance_to_next_wave("【%s】已入牌库 · 进入第 %d 波" % [cname, wave + 1])
				return
		if BTN_CARD_SKIP.has_point(pos):
			mana += 1
			card_choices.clear()
			if sfx != null:
				sfx.play_ui_click()
			_advance_to_next_wave("跳过择牌 · 灵气 +1，进入第 %d 波" % (wave + 1))
		return

	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		if BTN_END_RETRY.has_point(pos):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
		return

	if BTN_CODEX.has_point(pos):
		codex_open = not codex_open
		selected_hand_idx = -1
		if sfx != null:
			sfx.play_ui_click()
		return

	if BTN_SPEED.has_point(pos):
		battle_speed = 2.0 if battle_speed < 1.5 else 1.0
		if sfx != null:
			sfx.play_ui_click()
		_show_toast("已切换至 2× 战斗倍速" if battle_speed > 1.5 else "已恢复 1× 常速")
		return

	if BTN_MUTE.has_point(pos):
		if sfx != null:
			var now_muted := sfx.toggle_mute()
			if not now_muted:
				sfx.play_ui_click()
			_show_toast("已开启音效" if not now_muted else "已静音")
		return

	if BTN_RESET.has_point(pos):
		_start_new_game()
		if sfx != null:
			sfx.play_ui_click()
		return

	if BTN_DRAW.has_point(pos):
		if hand.size() >= MAX_HAND:
			_show_toast("手牌已满（上限 5 张）")
		elif mana < DRAW_COST:
			_show_toast("灵气不足（抽牌需要 %d）" % DRAW_COST)
		else:
			mana -= DRAW_COST
			_draw_cards(1)
			if sfx != null:
				sfx.play_ui_click()
		return

	if BTN_WAVE.has_point(pos) and phase == Phase.PREP:
		_start_wave()
		if sfx != null:
			sfx.play_ui_click()
		return

	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			selected_hand_idx = -1 if selected_hand_idx == i else i
			if sfx != null:
				sfx.play_ui_click()
			return

	if selected_hand_idx >= 0:
		var cell := _pos_to_cell(pos)
		if cell.x >= 0:
			_try_play_card(selected_hand_idx, cell)
			return

	selected_hand_idx = -1

# ── Helpers ──────────────────────────────────────────────────────────────────
func _unit_dmg_mult(u: Dictionary) -> float:
	var star := _unit_star(u)
	return 1.4 if (star >= 2 and relics.has("crown")) else 1.0

func _find_target(origin: Vector2, range_px: float) -> Dictionary:
	var best: Dictionary = {}
	var best_y := -9999.0
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and e["pos"].distance_to(origin) <= range_px:
			if float(e["pos"].y) > best_y:
				best_y = float(e["pos"].y)
				best = e
	return best

func _find_nearest_excluding(origin: Vector2, max_dist: float, exclude: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for e: Dictionary in enemies:
		if bool(e["dead"]) or exclude.has(e):
			continue
		var d := origin.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best

func _find_active_boss() -> Dictionary:
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and (e["kind"] == "boss" or e["kind"] == "boss_final"):
			return e
	return {}

func _has_bg() -> bool:
	return TarotRenderer.get_tex("res://assets/ui/board_bg.png") != null

func _relic_slot_center(i: int) -> Vector2:
	if _has_bg():
		return Vector2(148.0 + float(i) * 105.9, 78.0)
	return Vector2(124.0 + float(i) * 118.0, 80.0)

func _grid_x_bounds(y: float) -> Vector2:
	var t := clampf((y - ROW_YS[0]) / (ROW_YS[5] - ROW_YS[0]), 0.0, 1.0)
	return Vector2(lerpf(GRID_TOP_LEFT_X, GRID_BOT_LEFT_X, t), lerpf(GRID_TOP_RIGHT_X, GRID_BOT_RIGHT_X, t))

func _lane_x(col: int, y: float) -> float:
	var b := _grid_x_bounds(y)
	return lerpf(b.x, b.y, (float(col) + 0.5) / float(COLS))

func _cell_quad(cell: Vector2i, inset: float = 0.0) -> PackedVector2Array:
	var y0 := ROW_YS[cell.y] + inset
	var y1 := ROW_YS[cell.y + 1] - inset
	var b0 := _grid_x_bounds(y0)
	var b1 := _grid_x_bounds(y1)
	var w0 := (b0.y - b0.x) / float(COLS)
	var w1 := (b1.y - b1.x) / float(COLS)
	return PackedVector2Array([
		Vector2(b0.x + float(cell.x) * w0 + inset, y0),
		Vector2(b0.x + float(cell.x + 1) * w0 - inset, y0),
		Vector2(b1.x + float(cell.x + 1) * w1 - inset, y1),
		Vector2(b1.x + float(cell.x) * w1 + inset, y1),
	])

func _cell_rect(cell: Vector2i) -> Rect2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	var bm := _grid_x_bounds(ym)
	var wm := (bm.y - bm.x) / float(COLS)
	return Rect2(bm.x + float(cell.x) * wm, y0, wm, y1 - y0)

func _cell_center(cell: Vector2i) -> Vector2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	return Vector2(_lane_x(cell.x, ym), ym)

func _pos_to_cell(pos: Vector2) -> Vector2i:
	if pos.y < ROW_YS[0] or pos.y > ROW_YS[5]:
		return Vector2i(-1, -1)
	var ry := -1
	for r in range(ROWS):
		if pos.y >= ROW_YS[r] and pos.y <= ROW_YS[r + 1]:
			ry = r
			break
	if ry < 0:
		return Vector2i(-1, -1)
	var bx := _grid_x_bounds(pos.y)
	if pos.x < bx.x or pos.x > bx.y:
		return Vector2i(-1, -1)
	var cx := clampi(int((pos.x - bx.x) / ((bx.y - bx.x) / float(COLS))), 0, COLS - 1)
	return Vector2i(cx, ry)

func _hand_card_rect(idx: int) -> Rect2:
	var count := hand.size()
	var cw := 130.0
	var ch := 194.0
	var gap := 8.0 if count >= 5 else 14.0
	var total_w := float(count) * cw + float(maxi(0, count - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var lift := hand_lift[idx] if idx < hand_lift.size() else (28.0 if idx == selected_hand_idx else 0.0)
	var y := 1040.0 - lift
	return Rect2(start_x + float(idx) * (cw + gap), y, cw, ch)

func _relic_card_rect(idx: int, total: int) -> Rect2:
	var cw := 196.0
	var ch := 294.0
	var gap := 20.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	return Rect2(start_x + float(idx) * (cw + gap), 456.0, cw, ch)

func _pick_card_rect(idx: int, total: int) -> Rect2:
	var cw := 196.0
	var ch := 284.0
	var gap := 20.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 464.0 - (16.0 if idx == hover_pick_idx else 0.0)
	return Rect2(start_x + float(idx) * (cw + gap), y, cw, ch)

func _add_shake(duration: float, strength: float) -> void:
	shake_timer = maxf(shake_timer, duration)
	shake_strength = maxf(shake_strength, strength)

func _show_toast(msg: String) -> void:
	toast_text = msg
	toast_timer = 2.8

func _add_floater(pos: Vector2, text: String, col: Color, size: int) -> void:
	floaters.append({"pos": pos, "text": text, "col": col, "size": size, "t": 1.0, "max_t": 1.0})

func _update_fx(delta: float) -> void:
	for i in range(flip_fx.size() - 1, -1, -1):
		flip_fx[i]["t"] = float(flip_fx[i]["t"]) - delta
		if float(flip_fx[i]["t"]) <= 0.0:
			flip_fx.remove_at(i)
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
		f["t"] = float(f["t"]) - delta
		f["pos"] = Vector2(f["pos"].x, float(f["pos"].y) - 38.0 * delta)
		if float(f["t"]) <= 0.0:
			floaters.remove_at(i)

func _update_card_flight_fx(delta: float) -> void:
	for i in range(play_fly_fx.size() - 1, -1, -1):
		var fx: Dictionary = play_fly_fx[i]
		fx["t"] = float(fx["t"]) + delta
		if float(fx["t"]) >= float(fx["dur"]):
			play_fly_fx.remove_at(i)
	for i in range(deck_in_fx.size() - 1, -1, -1):
		var dx: Dictionary = deck_in_fx[i]
		dx["t"] = float(dx["t"]) + delta
		if float(dx["t"]) >= float(dx["dur"]):
			draw_btn_pulse = 1.0
			if vfx != null:
				vfx.add_ring(dx["to"], 8.0, 42.0, CardData.COL_GOLD_BRIGHT, 0.24, 2.5)
			deck_in_fx.remove_at(i)

# ── Rendering ────────────────────────────────────────────────────────────────
func _draw() -> void:
	var shake_off := Vector2.ZERO
	if shake_timer > 0.0:
		shake_off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake_strength
	_frame_shake = shake_off
	draw_set_transform(shake_off, 0.0, Vector2.ONE)

	# 1. 背景炭灰石桌
	draw_rect(Rect2(-20, -20, VIEW_W + 40, VIEW_H + 40), CardData.COL_BG, true)
	var bg_tex := TarotRenderer.get_tex("res://assets/ui/board_bg.png")
	if bg_tex != null:
		draw_texture_rect_region(bg_tex, Rect2(0, 146, VIEW_W, 74), Rect2(0, 180, VIEW_W, 34), Color(0.64, 0.62, 0.60, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(0, 938, VIEW_W, 138), Rect2(0, 960, VIEW_W, 110), Color(0.72, 0.70, 0.68, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(0, 210, VIEW_W, 744), Rect2(0, 214, VIEW_W, 744), Color(0.88, 0.86, 0.83, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(0, 2, VIEW_W, 144), Rect2(0, 34, VIEW_W, 148), Color(0.90, 0.88, 0.85, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(0, 1076, VIEW_W, 184), Rect2(0, 1072, VIEW_W, 184), Color(0.88, 0.86, 0.84, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(578, 1142, 56, 86), Rect2(95, 1138, 56, 86), Color(0.88, 0.86, 0.84, 1.0))
	else:
		draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	# 2. 环境动态烛火微尘（随波次演进）
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave)

	_draw_relic_bar()
	_draw_status_strip()
	_draw_grid()
	_draw_action_bar()
	_draw_hand()
	_draw_fusion_tethers()
	_draw_play_fly_fx()
	_draw_fx()
	_draw_info_banner()
	_draw_tutorial_guide()
	_draw_unit_inspector()
	_draw_drag_ghost()

	if phase == Phase.TITLE:
		_draw_title_overlay()
	elif phase == Phase.RELIC_PICK:
		_draw_relic_pick_overlay()
	elif phase == Phase.CARD_PICK:
		_draw_card_pick_overlay()
	elif phase == Phase.VICTORY or phase == Phase.DEFEAT:
		_draw_end_overlay()
	elif codex_open:
		_draw_codex_overlay()
	_draw_deck_in_fx()
	if inspect_card_id != "":
		_draw_card_inspector_overlay()

func _draw_relic_bar() -> void:
	var has_bg := _has_bg()
	if not has_bg:
		var bar_rect := Rect2(56, 32, VIEW_W - 112, 92)
		draw_rect(bar_rect, Color(0.09, 0.08, 0.07, 0.84), true)
		TarotRenderer.draw_brass_frame(self, bar_rect, 2.2, CardData.COL_BRASS, true)
	var unlock_tags := ["", "3波", "5波", "8波", "法器"]
	for i in range(5):
		var rc := _relic_slot_center(i)
		if i < relics.size():
			var sym: String = CardData.RELICS[relics[i]]["symbol"]
			TarotRenderer.draw_relic_icon(self, rc, 36.5 if has_bg else 34.0, sym, true, has_bg)
		else:
			TarotRenderer.draw_relic_icon(self, rc, 36.5 if has_bg else 34.0, "", false, has_bg)
			if i > 0 and i < unlock_tags.size():
				_txt_center(rc, unlock_tags[i], 14, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.58))
		if i == hover_relic_idx:
			draw_arc(rc, 40.5 if has_bg else 37.5, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.95), 2.6)

func _draw_status_strip() -> void:
	# 雕花道心血条
	TarotRenderer.draw_ornate_hp_bar(self, font, Rect2(48, 146, 192, 32), hp, MAX_HP)

	# 波次铭文牌（微雕星轨衬底 + 描边字）
	var w_c := Vector2(308, 162)
	var w_txt := "第 %d/%d 波" % [wave, MAX_WAVES]
	var w_col := CardData.COL_GOLD_BRIGHT if CardData.BOSS_WAVES.has(wave) else CardData.COL_IVORY_LIGHT
	draw_line(Vector2(262.0, 174.0), Vector2(354.0, 174.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 1.2)
	TarotRenderer.draw_diamond(self, Vector2(260.0, 174.0), 2.8, CardData.COL_GOLD_FX)
	TarotRenderer.draw_diamond(self, Vector2(356.0, 174.0), 2.8, CardData.COL_GOLD_FX)
	TarotRenderer.draw_text_outlined(self, font, w_c - Vector2(0.0, 1.0), w_txt, 18, w_col, Color(0.04, 0.03, 0.02, 0.95), 1.5)

	# 鎏金浑天仪灵气宝珠
	TarotRenderer.draw_text_outlined(self, font, Vector2(394, 162), "灵气", 15, CardData.COL_BRASS_LIGHT, Color(0.04, 0.03, 0.02, 0.95), 1.3)
	TarotRenderer.draw_mana_orb(self, font, Vector2(444, 162), 20.0, mana)

	# 顶部 3 个金属质感辅助按钮（配方 / 重开 / 音）
	TarotRenderer.draw_ornate_button(self, BTN_CODEX, font, "配方", 16, "gold" if codex_open else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_RESET, font, "重开", 15, "slate", true)
	var is_muted := (sfx != null and sfx.is_muted())
	TarotRenderer.draw_ornate_button(self, BTN_MUTE, font, "静" if is_muted else "音", 15, "crimson" if is_muted else "slate", true)

func _draw_info_banner() -> void:
	var bar := Rect2(46, 184, VIEW_W - 92, 34)

	# 1. Boss 在场时优先显示醒目妖王血条
	var boss := _find_active_boss()
	if not boss.is_empty():
		var bratio := clampf(float(boss["hp"]) / maxf(1.0, float(boss["max_hp"])), 0.0, 1.0)
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.18, 0.72, 0.68, 1.0), 1.0)
		var fw := (bar.size.x - 6.0) * bratio
		if fw > 1.0:
			draw_rect(Rect2(bar.position.x + 3, bar.position.y + 3, fw, (bar.size.y - 6) * 0.5), Color("C43030"), true)
			draw_rect(Rect2(bar.position.x + 3, bar.position.y + 3 + (bar.size.y - 6) * 0.5, fw, (bar.size.y - 6) * 0.5), Color("7E1717"), true)
		var b_label := "终局魔王·蚀日之主" if boss["kind"] == "boss_final" else "守关妖王"
		_txt_center(bar.get_center(), "%s  %d / %d" % [b_label, int(ceilf(float(boss["hp"]))), int(boss["max_hp"])], 18, CardData.COL_GOLD_BRIGHT)
		return

	# 2. 连锁中
	if chain_count >= 2:
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.22, 0.85, 0.70, 1.0), 1.0)
		var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
		var ctxt := "CHAIN ×%d  ·  %.1f倍伤害" % [chain_count, mult]
		var tw := font.get_string_size(ctxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		TarotRenderer.draw_icon_bolt(self, Vector2(bar.get_center().x - tw * 0.5 - 14.0, bar.get_center().y), 9.0, CardData.COL_GOLD_BRIGHT)
		_txt_center(bar.get_center() + Vector2(8.0, 0.0), ctxt, 19, CardData.COL_GOLD_BRIGHT)
		return

	# 3. 第 1 波新手引导直接整合在顶部信息栏（绝不遮挡棋盘或被箭头穿过！）
	var tut := _get_tutorial_guide_info()
	if not tut.is_empty():
		var tut_bar := Rect2(46.0, 184.0, 520.0, 34.0)
		TarotRenderer.draw_inscription_banner(self, tut_bar, Color(1.12, 1.04, 0.90, 1.0), 1.0)
		_txt_center(tut_bar.get_center(), str(tut["tip"]), 15, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_ornate_button(self, BTN_TUT_SKIP, font, "跳过指引", 14, "slate", true)
		return

	# 4. Toast 提示
	if toast_timer > 0.0 and toast_text != "":
		var alpha := clampf(toast_timer / 0.45, 0.0, 1.0)
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.06, 1.02, 0.96, 1.0), alpha)
		_txt_center(bar.get_center(), toast_text, 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		return

	if phase != Phase.PREP and phase != Phase.BATTLE:
		return

	# 5. 悬停详情 / 波次预告
	var hint := ""
	var hint_col := CardData.COL_IVORY_LIGHT
	if hover_relic_idx >= 0:
		if hover_relic_idx < relics.size():
			hint = _get_relic_hint(relics[hover_relic_idx])
			hint_col = CardData.COL_GOLD_BRIGHT
		else:
			hint = "空法器槽 · 击败第 3 / 5 / 8 波妖王解锁强力被动"
			hint_col = CardData.COL_BRASS_LIGHT
	elif hover_hand_idx >= 0 and hover_hand_idx < hand.size():
		hint = _get_card_hint(hand[hover_hand_idx])
		hint_col = CardData.COL_GOLD_BRIGHT
	elif selected_hand_idx >= 0 and selected_hand_idx < hand.size():
		hint = _get_card_hint(hand[selected_hand_idx])
		hint_col = CardData.COL_GOLD_BRIGHT
	elif hover_cell.x >= 0:
		var has_u := grid_units.has(hover_cell)
		var has_t := grid_traps.has(hover_cell)
		if has_u and has_t:
			hint = "上层【%s】 + 底层暗牌【%s】" % [_unit_display_name(grid_units[hover_cell]), CardData.CARDS[grid_traps[hover_cell]["id"]]["name"]]
		elif has_u:
			var hu: Dictionary = grid_units[hover_cell]
			if _unit_star(hu) >= 2:
				var st_data := _unit_stats(hu)
				var tr_arr: Array = st_data.get("traits", [])
				hint = "%s（%d★）· %s | %s" % [_unit_display_name(hu), _unit_star(hu), _unit_sources_text(hu), " / ".join(PackedStringArray(tr_arr.slice(0, mini(2, tr_arr.size()))))]
			else:
				hint = _get_card_hint(hu["id"])
		elif has_t:
			hint = _get_card_hint(grid_traps[hover_cell]["id"])

	if hint == "" and phase == Phase.PREP and wave_preview_text != "":
		hint = wave_preview_text
		hint_col = CardData.COL_GOLD_BRIGHT if wave_preview_is_boss else CardData.COL_BRASS_LIGHT

	if hint != "":
		var is_boss_bar := (hint == wave_preview_text and wave_preview_is_boss)
		if is_boss_bar:
			TarotRenderer.draw_inscription_banner(self, bar, Color(0.96, 0.94, 0.92, 1.0), 0.96)
		else:
			TarotRenderer.draw_inscription_banner(self, bar, Color(0.96, 0.94, 0.92, 1.0), 0.96)
		_txt_center(bar.get_center(), hint, 16, hint_col)

func _get_relic_hint(rid: String) -> String:
	match rid:
		"eye": return "【全知之眼】每次翻牌回复 +1 灵气"
		"hourglass": return "【秘银沙漏】每波首张暗牌触发双倍"
		"serpent": return "【衔尾蛇】每次融合或献祭抽 2 张牌"
		"crown": return "【骸骨王冠】上位融合神兽伤害 +40%"
		"keys": return "【双匙印】连锁≥3 时降下全屏落雷"
		"bell": return "【黑金金钟】致命伤免死 1 次并清屏"
		"chalice": return "【圣血圣杯】每波结束回复 +400 道心"
		"compass": return "【星盘罗盘】每波额外 +2 灵气且多抽 1 张牌"
	var r: Dictionary = CardData.RELICS.get(rid, {})
	return "【%s】%s" % [r.get("name", rid), r.get("short", "")]

func _get_card_hint(cid: String) -> String:
	match cid:
		"owl": return "夜枭 · 远程快射 | 叠【三眼鹿】融合→星界先知"
		"wolf": return "霜狼 · 寒霜减速 | 叠【雷鹰】→风暴天鹰 / 【毒蝎】→多头蛇"
		"eagle": return "雷鹰 · 连锁闪电 | 叠【霜狼】→风暴天鹰 / 【石像鬼】→炽天使"
		"knight": return "重甲骑 · 阻挡反伤 | 双骑叠放融合→圣殿巨像"
		"stag": return "三眼鹿 · 每波+2灵气 | 叠【夜枭】融合→星界先知"
		"scorpion": return "毒蝎 · 剧毒蚀甲持续伤 | 叠【霜狼】融合→蚀毒多头蛇"
		"gargoyle": return "石像鬼 · 高伤重击破甲 | 叠【雷鹰】融合→黑曜炽天使"
		"storm_eagle": return "风暴天鹰（2阶）· 冰霜减速 + 3段连锁闪电"
		"colossus": return "圣殿巨像（2阶）· 阻挡4敌 + 广域震击"
		"prophet": return "星界先知（2阶）· 每波+2灵气 + 翻牌射双箭"
		"plague_hydra": return "蚀毒多头蛇（2阶）· 冰毒双蚀 + 亡语剧毒传染"
		"obsidian_seraph": return "黑曜炽天使（2阶）· 破甲易伤 + 2段天雷连锁"
		"spike_trap": return "尖刺阵（暗牌）· 踩踏定身2秒 + 易伤35%"
		"eclipse_mirror": return "日蚀镜（暗牌）· 敌半血以下击退重伤"
		"chain_fuse": return "连环引信（暗牌）· 踩踏引爆四邻暗牌叠连锁"
		"chalice_doom": return "亡语圣杯（暗牌）· 敌死于此格时引爆周边"
		"blood_altar": return "血祭祭坛（暗牌）· 踩踏伤敌并回复 +150 道心"
		"time_snare": return "时停沙网（暗牌）· 大范围定身 2.6 秒 + 易伤"
		"mirror_curse": return "镜咒反噬（暗牌）· 按敌当前血量 22% 反噬重伤"
		"fusion_pact": return "融合契约（术法）· 双击/拖出直接合体场上灵兽"
		"draw_tome": return "秘典抽牌（术法）· 双击/拖出立刻抽 2 张牌"
		"overload": return "黑金超载（术法）· 双击/拖出使连锁伤害+50%"
		"soul_harvest": return "灵魂收割（术法）· 全屏 85 伤，每斩杀 1 敌回 +1 灵气"
		"trap_echo": return "暗牌回响（术法）· 随机 2 空格自动埋下尖刺与引信"
	var d: Dictionary = CardData.CARDS.get(cid, {})
	return "%s · %s" % [d.get("name", cid), d.get("short", "")]

func _draw_dashed_circle(center: Vector2, radius: float, col: Color, width: float = 2.0, dash_count: int = 44, clip_rect: Rect2 = Rect2()) -> void:
	var step := TAU / float(dash_count)
	var use_clip := clip_rect.size.x > 0.0 and clip_rect.size.y > 0.0
	for i in range(dash_count):
		var a0 := float(i) * step
		var a1 := a0 + step * 0.56
		if use_clip:
			var mid := center + Vector2(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)) * radius
			if not clip_rect.has_point(mid):
				continue
		draw_arc(center, radius, a0, a1, 3, col, width)

func _draw_grid() -> void:
	var has_bg := _has_bg()
	if not has_bg:
		TarotRenderer.draw_brass_frame(self, GRID_RECT.grow(8), 4.0, CardData.COL_BRASS, true)

	# 地面碎墨/焦痕贴花 + 棋盘连锁共鸣符文网
	if vfx != null:
		vfx.draw_ground_decals(self)
		vfx.draw_board_resonance(self, GRID_RECT)

	var active_idx := selected_hand_idx if selected_hand_idx >= 0 else hover_hand_idx
	var sel_cid := ""
	var sel_type := -1
	if active_idx >= 0 and active_idx < hand.size():
		sel_cid = hand[active_idx]
		sel_type = int(CardData.CARDS[sel_cid]["type"])

	# 底线濒危红光告警（有敌人进入最后 2 行时强烈脉动）
	var danger := false
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and float(e["pos"].y) >= ROW_YS[3]:
			danger = true
			break
	if danger:
		var dp := 0.45 + 0.45 * sin(global_time * 9.0)
		draw_rect(Rect2(GRID_BOT_LEFT_X, ROW_YS[5] - 12.0, GRID_BOT_RIGHT_X - GRID_BOT_LEFT_X, 16.0), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.55 * dp), true)
		draw_line(Vector2(GRID_BOT_LEFT_X, ROW_YS[5]), Vector2(GRID_BOT_RIGHT_X, ROW_YS[5]), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, dp), 4.0)

	var fuse_targets: Array[Dictionary] = []
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var quad := _cell_quad(cell, 4.0)
			if not has_bg:
				var rect := _cell_rect(cell)
				var fill := CardData.COL_SLATE_MID if (r + c) % 2 == 0 else CardData.COL_SLATE_ALT
				draw_rect(rect, fill, true)
				draw_rect(rect.grow(-4), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.32), false, 1.2)

			# 悬停或选中守卫时，醒目脉动标出场上所有可融合（1阶）或可升华（2阶）的格
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell):
				var u_exist: Dictionary = grid_units[cell]
				var ex_st := _unit_star(u_exist)
				if ex_st == 1:
					var fres := CardData.resolve_fusion(u_exist["id"], sel_cid)
					if not fres.is_empty():
						var is_m := bool(fres.get("is_mythic", false))
						var f_ac: Color = fres.get("accent", CardData.COL_GOLD_BRIGHT)
						fuse_targets.append({"cell": cell, "result": fres["visual_id"], "result_name": fres["name"], "is_mythic": is_m, "is_ascend": false, "accent": f_ac})
						var pulse := 0.65 + 0.35 * sin(global_time * 6.5)
						draw_colored_polygon(quad, Color(f_ac.r, f_ac.g, f_ac.b, (0.26 if is_m else 0.16) * pulse))
						draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(f_ac.r, f_ac.g, f_ac.b, pulse), 3.8 if is_m else 2.8)
				elif ex_st == 2:
					fuse_targets.append({"cell": cell, "result": u_exist["id"], "result_name": _unit_display_name(u_exist), "is_mythic": false, "is_ascend": true, "accent": CardData.COL_GOLD_BRIGHT})
					var pulse := 0.65 + 0.35 * sin(global_time * 6.8)
					draw_colored_polygon(quad, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.22 * pulse))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, pulse), 3.6)

			# 选中/拖拽时的有效落格高亮
			if selected_hand_idx >= 0 and hover_cell == cell:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = (not grid_units.has(cell)) or _unit_star(grid_units[cell]) <= 2
				elif sel_type == CardData.CardType.TRAP:
					valid = not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				if valid:
					draw_colored_polygon(quad, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.26))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), CardData.COL_GOLD_BRIGHT, 3.2)

	# 守卫射程虚线圆环
	if hover_cell.x >= 0:
		if selected_hand_idx >= 0 and sel_type == CardData.CardType.UNIT:
			var valid_unit_cell := (not grid_units.has(hover_cell)) or _unit_star(grid_units[hover_cell]) <= 2
			if valid_unit_cell:
				var range_val := float(CardData.CARDS[sel_cid]["range"])
				if grid_units.has(hover_cell):
					var ex_u: Dictionary = grid_units[hover_cell]
					var ex_st := _unit_star(ex_u)
					if ex_st == 1:
						var fr := CardData.resolve_fusion(ex_u["id"], sel_cid)
						if not fr.is_empty():
							range_val = float(fr["range"])
					elif ex_st == 2:
						range_val = float(_unit_stats(ex_u)["range"]) + 0.35
				var range_px := range_val * CELL_H
				_draw_dashed_circle(_cell_center(hover_cell), range_px, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.55), 2.2, 56, GRID_RECT.grow(4.0))
		elif selected_hand_idx < 0 and grid_units.has(hover_cell):
			var g_range := float(_unit_stats(grid_units[hover_cell])["range"]) * CELL_H
			_draw_dashed_circle(_cell_center(hover_cell), g_range, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.36), 1.8, 56, GRID_RECT.grow(4.0))

	# 绘制底层暗牌 & 上层石雕守卫（更大更有分量感 + 动态呼吸）
	for r in range(ROWS):
		var rh := ROW_YS[r + 1] - ROW_YS[r]
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var cc := _cell_center(cell)
			if grid_traps.has(cell):
				var tr_data: Dictionary = grid_traps[cell]
				if float(tr_data.get("place_delay", 0.0)) <= 0.0:
					var tid: String = tr_data["id"]
					var tdata: Dictionary = CardData.CARDS[tid]
					var ch := clampf(rh * 0.84, 98.0, 132.0)
					var cw := ch * (256.0 / 384.0)
					var pt := float(tr_data.get("place_t", 0.0))
					var pmax := maxf(0.01, float(tr_data.get("place_max", 0.24)))
					var p_scale := 1.0
					if pt > 0.0:
						var pu := 1.0 - pt / pmax
						p_scale = 1.0 + sin(pu * PI) * 0.16 * (1.0 - pu)
					var sw := cw * p_scale
					var sh := ch * p_scale
					var tr_rect := Rect2(cc.x - sw * 0.5, cc.y - sh * 0.5, sw, sh)
					var pulse_t := 0.35 + sin(global_time * 4.2 + float(r + c)) * 0.28 + (0.45 if pt > 0.0 else 0.0)
					TarotRenderer.draw_card_back(self, tr_rect, pulse_t)
					if not grid_units.has(cell):
						var n_tag := Rect2(cc.x - 42.0, tr_rect.end.y - 24.0, 84.0, 22.0)
						draw_rect(n_tag, Color(0.06, 0.05, 0.05, 0.90), true)
						draw_rect(n_tag, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.75), false, 1.2)
						_txt_center(n_tag.get_center(), tdata["name"], 14, CardData.COL_GOLD_BRIGHT)

			if grid_units.has(cell):
				var u: Dictionary = grid_units[cell]
				var s_del := float(u.get("spawn_delay", 0.0))
				var showing_prev := (s_del > 0.0 and u.has("prev_id"))
				var draw_uid: String = str(u.get("prev_id", "")) if showing_prev else str(u["id"])
				if draw_uid != "":
					var u_star := 1 if showing_prev else _unit_star(u)
					var u_stats: Dictionary = CardData.CARDS[draw_uid] if showing_prev else _unit_stats(u)
					var tier: int = 2 if u_star >= 2 else int(CardData.CARDS[draw_uid]["tier"])
					var ac: Color = u_stats.get("accent", u_stats.get("color", CardData.COL_GOLD_FX))
					var orb_cols: Array = u_stats.get("orb_cols", [])
					var spr_sz := clampf(rh * (1.02 if u_star >= 3 else (0.97 if u_star >= 2 else 0.94)), 108.0, 148.0)
					if vfx != null and (s_del <= 0.0 or showing_prev):
						vfx.draw_unit_rune(self, cc + Vector2(0, 18.0), spr_sz * 0.40, tier, global_time, ac, u_star)
					var rec: Vector2 = u.get("recoil", Vector2.ZERO)
					var st := float(u.get("spawn_t", 0.0))
					var smax := maxf(0.01, float(u.get("spawn_max", 0.30)))
					if s_del <= 0.0 and st > 0.0:
						var su := clampf(1.0 - st / smax, 0.0, 1.0)
						var drop_y := -34.0 * pow(maxf(0.0, 1.0 - su * 2.4), 2.0)
						var sq_wave := sin(clampf((su - 0.18) / 0.82, 0.0, 1.0) * PI * 1.4) * exp(-su * 3.0)
						var sx := 1.0 + sq_wave * 0.22
						var sy := 1.0 - sq_wave * 0.18
						draw_set_transform(_frame_shake + cc + Vector2(0.0, 2.0 + drop_y), 0.0, Vector2(sx, sy))
						TarotRenderer.draw_guardian(self, Vector2.ZERO, draw_uid, tier, float(u["kick"]), float(u["flash"]), spr_sz, global_time, rec, ac, u_star, orb_cols)
						draw_set_transform(_frame_shake, 0.0, Vector2.ONE)
					else:
						TarotRenderer.draw_guardian(self, cc + Vector2(0, 2.0), draw_uid, tier, float(u["kick"]), float(u["flash"]), spr_sz, global_time, rec, ac, u_star, orb_cols)
					# 铭牌：融合体带暗红金边 + ★★/★★★ 星阶 + 彩色微缩特性徽章
					var uname := str(CardData.CARDS[draw_uid]["name"]) if showing_prev else _unit_display_name(u)
					var tag_w := 104.0 if u_star >= 2 else 88.0
					var u_tag := Rect2(cc.x - tag_w * 0.5, cc.y + rh * 0.31, tag_w, 22.0)
					draw_rect(u_tag, Color(0.18, 0.07, 0.06, 0.94) if u_star >= 2 else Color(0.06, 0.05, 0.04, 0.90), true)
					draw_rect(u_tag, CardData.COL_GOLD_BRIGHT if u_star >= 3 else (ac if u_star >= 2 else CardData.COL_BRASS_DARK), false, 1.8 if u_star >= 3 else (1.5 if u_star >= 2 else 1.3))
					if u_star >= 2:
						var star_x := u_tag.position.x + 8.0
						for sk in range(u_star):
							TarotRenderer.draw_icon_star(self, Vector2(star_x + float(sk) * 9.0, u_tag.get_center().y), 4.0, CardData.COL_GOLD_BRIGHT)
						_txt_center(u_tag.get_center() + Vector2(float(u_star) * 4.5 + 3.0, 0.0), uname, 13, CardData.COL_GOLD_BRIGHT)
						# 铭牌下方微缩特性徽章（如 [冰][雷]、[盾][震]、[毒][甲]）
						var badges: Array = u_stats.get("badges", [])
						if badges.size() > 0:
							var bw := 18.0
							var bgap := 3.0
							var b_total := float(badges.size()) * bw + float(badges.size() - 1) * bgap
							var bx0 := cc.x - b_total * 0.5
							var by0 := u_tag.end.y + 2.0
							for bi in range(mini(3, badges.size())):
								var bs := str(badges[bi])
								var bc: Color = CardData.BADGE_COLORS.get(bs, ac)
								var br := Rect2(bx0 + float(bi) * (bw + bgap), by0, bw, 15.0)
								draw_rect(br, Color(0.07, 0.06, 0.05, 0.94), true)
								draw_rect(br, bc, false, 1.1)
								_txt_center(br.get_center(), bs, 10, bc)
					else:
						_txt_center(u_tag.get_center(), uname, 15, CardData.COL_IVORY_LIGHT)

	# 选中连环引信悬停空格时，绘制四邻引爆金线预览
	if sel_cid == "chain_fuse" and hover_cell.x >= 0 and not grid_traps.has(hover_cell):
		var hc := _cell_center(hover_cell)
		var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for d: Vector2i in dirs:
			var nc := hover_cell + d
			if grid_traps.has(nc):
				var tc := _cell_center(nc)
				draw_line(hc, tc, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.95), 4.0)
				TarotRenderer.draw_diamond(self, hc, 7.5, CardData.COL_GOLD_BRIGHT)
				TarotRenderer.draw_diamond(self, tc, 7.5, CardData.COL_GOLD_BRIGHT)

	# 敌方妖物（按 Y 排序 + 更大透视缩放 + 状态环）
	enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["pos"].y) < float(b["pos"].y))
	for e: Dictionary in enemies:
		if not bool(e["dead"]):
			var ty := clampf((float(e["pos"].y) - ROW_YS[0]) / (ROW_YS[5] - ROW_YS[0]), 0.0, 1.0)
			var sc := lerpf(0.90, 1.15, ty) * float(e.get("scale_extra", 1.0))
			TarotRenderer.draw_enemy(
				self, e["pos"], e["kind"],
				float(e["hp"]) / float(e["max_hp"]),
				float(e["flash"]), float(e["wobble"]),
				float(e["freeze"]) > 0.0, sc,
				float(e["root"]) > 0.0, float(e["vuln"]) > 1.05
			)

	# 醒目的融合/升华雕花铭牌（任意双守卫皆可融合！）
	for ft: Dictionary in fuse_targets:
		var fc: Vector2i = ft["cell"]
		var res_name: String = str(ft["result_name"])
		var is_m := bool(ft.get("is_mythic", false))
		var is_asc := bool(ft.get("is_ascend", false))
		var f_ac: Color = ft.get("accent", CardData.COL_GOLD_BRIGHT)
		var frect := _cell_rect(fc)
		var pill := Rect2(frect.get_center().x - 78.0, frect.position.y + 4.0, 156.0, 28.0)
		var top_c := Color("4C1B17") if is_asc else (Color("4A3414") if is_m else Color("2E2417"))
		var bot_c := Color("220B09") if is_asc else (Color("261A0A") if is_m else Color("18120B"))
		TarotRenderer.draw_ornate_panel(self, pill, top_c, bot_c, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else f_ac, false)
		TarotRenderer.draw_icon_star(self, Vector2(pill.position.x + 14.0, pill.get_center().y), 5.8, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else f_ac)
		var p_label := "升华→★★★" if is_asc else (("神话→%s" if is_m else "融合→%s") % res_name)
		_txt_center(pill.get_center() + Vector2(6.0, 0.0), p_label, 14, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else CardData.COL_IVORY_LIGHT)

	# 出怪列提前 1.15s 醒目红金预警
	if phase == Phase.BATTLE and spawn_queue.size() > 0:
		var warn_rem: Dictionary = {}
		var warn_boss: Dictionary = {}
		for item: Dictionary in spawn_queue:
			var rem := float(item["delay"]) - wave_timer
			if rem > 0.0 and rem <= 1.15:
				var scol: int = int(item.get("col", 0))
				if not warn_rem.has(scol) or rem < float(warn_rem[scol]):
					warn_rem[scol] = rem
				if item["kind"] == "boss" or item["kind"] == "boss_final":
					warn_boss[scol] = true
		var top_b := _grid_x_bounds(ROW_YS[0])
		var top_cw := (top_b.y - top_b.x) / float(COLS)
		for scol: int in warn_rem.keys():
			var urgency := 1.0 - clampf(float(warn_rem[scol]) / 1.15, 0.0, 1.0)
			var pulse := 0.6 + 0.4 * sin(global_time * 16.0)
			var alpha := clampf((0.50 + 0.50 * urgency) * pulse, 0.30, 1.0)
			var cell_x := top_b.x + float(scol) * top_cw
			var cx := cell_x + top_cw * 0.5
			var is_boss := bool(warn_boss.get(scol, false))
			var wcol := Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha)
			draw_rect(Rect2(cell_x + 8.0, ROW_YS[0] - 4.0, top_cw - 16.0, 7.0), wcol, true)
			var bob := sin(global_time * 14.0) * 3.0
			var ay := ROW_YS[0] + 12.0 + bob
			var tri := PackedVector2Array([Vector2(cx - 14.0, ay - 7.0), Vector2(cx + 14.0, ay - 7.0), Vector2(cx, ay + 9.0)])
			draw_colored_polygon(tri, wcol)
			if is_boss:
				draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), 2.2)
				_txt_center(Vector2(cx, ay + 24.0), "妖王来袭", 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))

func _draw_action_bar() -> void:
	var can_draw := (mana >= DRAW_COST and hand.size() < MAX_HAND)
	TarotRenderer.draw_ornate_button(self, BTN_DRAW, font, "抽牌 (%d灵气)·余%d" % [DRAW_COST, draw_pile.size()], 16, "gold" if can_draw else "slate", can_draw, draw_btn_pulse * 0.95, "cards")
	if draw_btn_pulse > 0.02:
		var exp_r := 26.0 + (1.0 - draw_btn_pulse) * 26.0
		draw_arc(BTN_DRAW.get_center(), exp_r, 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, draw_btn_pulse * 0.55), 2.0)

	# 主按钮：备战时呼吸发光 + 矢量双剑图标
	if phase == Phase.PREP:
		var pulse := 0.55 + 0.45 * sin(global_time * 4.5)
		var should_glow := (grid_units.size() > 0 or mana < 2)
		TarotRenderer.draw_ornate_button(self, BTN_WAVE, font, "开启第 %d 波" % wave, 21, "crimson", true, pulse if should_glow else 0.0, "swords")
	else:
		var left_enemies := spawn_queue.size() + enemies.size()
		TarotRenderer.draw_ornate_button(self, BTN_WAVE, font, "战斗中 · 剩余 %d 敌" % left_enemies, 18, "slate", false)

	var fast := battle_speed > 1.5
	TarotRenderer.draw_ornate_button(self, BTN_SPEED, font, "2×快" if fast else "1×速", 16, "gold" if fast else "slate", true, 0.0, "bolt")

func _draw_button(rect: Rect2, label: String, enabled: bool, accent: Color, font_size: int = 17) -> void:
	var style := "gold" if accent == CardData.COL_GOLD_BRIGHT or accent == CardData.COL_GOLD_FX else "slate"
	TarotRenderer.draw_ornate_button(self, rect, font, label, font_size, style, enabled)

func _draw_hand() -> void:
	var order: Array[int] = []
	var top_idx := -1
	for i in range(hand.size()):
		if i == selected_hand_idx or (i == hover_hand_idx and not is_dragging):
			top_idx = i
		else:
			order.append(i)
	if top_idx >= 0:
		order.append(top_idx)

	for i: int in order:
		var a: Dictionary = hand_anim[i] if i < hand_anim.size() else {}
		if float(a.get("deal_delay", 0.0)) > 0.0:
			continue
		var cid: String = hand[i]
		var is_sel := (i == selected_hand_idx)
		var card_alpha := 0.28 if (is_dragging and i == drag_hand_idx) else 1.0
		var board_fuses := _get_board_fusion_targets(cid)
		var can_fuse_board := board_fuses.size() > 0
		var can_fuse_hand := (not can_fuse_board) and _has_hand_fusion_pair(i)
		var has_mythic_hand := (not can_fuse_board) and _has_hand_mythic_pair(i)
		var affordable := (mana >= int(CardData.CARDS[cid]["cost"]))
		var pos: Vector2 = a.get("pos", _hand_slot_target_center(i, hand.size()))
		var rot := float(a.get("rot", _hand_slot_fan_rot(i, hand.size())))
		var sc := float(a.get("scale", 1.0))
		var flip_t := float(a.get("flip_t", 1.0))
		var sheen_t := float(a.get("sheen_t", 0.0))
		_draw_card_transformed(cid, pos, rot, sc, flip_t, sheen_t, is_sel, card_alpha, false, can_fuse_board, can_fuse_hand, affordable, has_mythic_hand)

func _draw_card_transformed(cid: String, center: Vector2, rot: float, scale_val: float, flip_t: float, sheen_t: float, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool, can_fuse_hand: bool, affordable: bool, is_mythic_pair: bool = false, flash_col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	var cw := 130.0
	var ch := 194.0
	var half := Vector2(cw * 0.5, ch * 0.5)
	var flip_sin := sin(clampf(flip_t, 0.0, 1.0) * PI)
	var lift_y := -flip_sin * 22.0 if (flip_t > 0.01 and flip_t < 0.99) else 0.0
	var flip_sx := absf(cos(flip_t * PI))
	var draw_sx := maxf(0.05, flip_sx) * scale_val
	var draw_sy := scale_val * (1.0 + flip_sin * 0.08 if (flip_t > 0.01 and flip_t < 0.99) else 1.0)
	var local_rect := Rect2(-half, Vector2(cw, ch))
	var draw_center := center + Vector2(0.0, lift_y)
	draw_set_transform(_frame_shake + draw_center, rot, Vector2(draw_sx, draw_sy))
	if flip_t < 0.5:
		TarotRenderer.draw_card_back(self, local_rect, 0.60 + flip_sin * 0.35)
	else:
		_draw_card_visual(cid, local_rect, is_sel, alpha, compact, can_fuse_board, can_fuse_hand, affordable, is_mythic_pair)
		if sheen_t > 0.02:
			var sp := 1.0 - sheen_t
			var cx0 := lerpf(-half.x - 10.0, half.x + 10.0, sp)
			var w_band := 34.0
			var tilt := 24.0
			var x_tl := clampf(cx0, -half.x, half.x)
			var x_tr := clampf(cx0 + w_band, -half.x, half.x)
			var x_br := clampf(cx0 + w_band - tilt, -half.x, half.x)
			var x_bl := clampf(cx0 - tilt, -half.x, half.x)
			if x_tr > x_tl or x_br > x_bl:
				var sheen_poly := PackedVector2Array([
					Vector2(x_tl, -half.y),
					Vector2(x_tr, -half.y),
					Vector2(x_br, half.y),
					Vector2(x_bl, half.y),
				])
				draw_colored_polygon(sheen_poly, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.44 * sheen_t * alpha))
			draw_rect(local_rect, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * sheen_t * alpha), false, 3.0)
	draw_set_transform(_frame_shake, 0.0, Vector2.ONE)
	# 3D 反转过零点：鎏金厚卡边 + 破光十字剑芒
	if flip_t > 0.36 and flip_t < 0.64:
		var edge_a := (1.0 - absf(flip_t - 0.5) / 0.14) * alpha
		draw_rect(Rect2(draw_center.x - 3.0 * scale_val, draw_center.y - half.y * draw_sy, 6.0 * scale_val, ch * draw_sy), Color(flash_col.r, flash_col.g, flash_col.b, edge_a), true)
		TarotRenderer.draw_flip_flash(self, draw_center, ch * scale_val, edge_a, flash_col)

func _draw_play_fly_fx() -> void:
	for fx: Dictionary in play_fly_fx:
		var u := clampf(float(fx["t"]) / maxf(0.01, float(fx["dur"])), 0.0, 1.0)
		var cid: String = fx["id"]
		var mode: String = fx["mode"]
		var from_p: Vector2 = fx["from"]
		var to_p: Vector2 = fx["to"]
		if mode == "unit" or mode == "fusion":
			var e := 1.0 - pow(1.0 - u, 2.4)
			var mid_p := (from_p + to_p) * 0.5 + Vector2(0.0, -78.0 if mode == "fusion" else -58.0)
			var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
			var tail := from_p.lerp(mid_p, maxf(0.0, e - 0.24)).lerp(mid_p.lerp(to_p, maxf(0.0, e - 0.24)), maxf(0.0, e - 0.24))
			var trail_col := CardData.COL_GOLD_BRIGHT if mode == "fusion" else CardData.COL_IVORY_LIGHT
			draw_line(tail, cur, Color(trail_col.r, trail_col.g, trail_col.b, 0.36 * (1.0 - u * 0.4)), 18.0 if mode == "fusion" else 12.0)
			draw_line(tail, cur, Color(trail_col.r, trail_col.g, trail_col.b, 0.78 * (1.0 - u * 0.4)), 6.0 if mode == "fusion" else 4.0)
			var sc := lerpf(0.92, 0.36, e)
			var rot := lerpf(0.0, 0.52 if mode == "fusion" else 0.28, e)
			var alpha := 1.0 - clampf((u - 0.72) / 0.28, 0.0, 1.0)
			_draw_card_transformed(cid, cur, rot, sc, 1.0, 0.85 if mode == "fusion" else 0.35, true, alpha, true, mode == "fusion", false, true)
		elif mode == "trap":
			var e := 1.0 - pow(1.0 - u, 2.2)
			var mid_p := (from_p + to_p) * 0.5 + Vector2(0.0, -56.0)
			var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
			var sc := lerpf(0.90, 0.62, e)
			# 正面 -> 卡背 3D 横压扣牌翻转（flip_t 从 1.0 翻向 0.0）
			var flip_back := 1.0 - clampf((u - 0.16) / 0.52, 0.0, 1.0)
			var alpha := 1.0 - clampf((u - 0.82) / 0.18, 0.0, 1.0)
			_draw_card_transformed(cid, cur, lerpf(0.0, 0.14, sin(u * PI)), sc, flip_back, 0.0, false, alpha, true, false, false, true)
		elif mode == "spell":
			var enter := clampf(u / 0.34, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - enter, 3.0)
			var cur := from_p.lerp(to_p, e) + Vector2(0.0, -maxf(0.0, u - 0.55) * 40.0)
			var sc := lerpf(0.86, 1.18, e) * (1.0 + maxf(0.0, u - 0.55) * 0.32)
			var fade := 1.0 - clampf((u - 0.58) / 0.42, 0.0, 1.0)
			draw_arc(cur, 58.0 + u * 88.0, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65 * fade), 2.8)
			draw_arc(cur, 34.0 + u * 62.0, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.45 * fade), 1.8)
			_draw_card_transformed(cid, cur, 0.0, sc, 1.0, fade * 0.75, true, fade, false, false, false, true)

func _draw_deck_in_fx() -> void:
	for dx: Dictionary in deck_in_fx:
		var u := clampf(float(dx["t"]) / maxf(0.01, float(dx["dur"])), 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var from_p: Vector2 = dx["from"]
		var to_p: Vector2 = dx["to"]
		var mid_p := (from_p + to_p) * 0.5 + Vector2(-60.0, -90.0)
		var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
		var sc := lerpf(1.0, 0.28, e)
		var flip_back := 1.0 - clampf((u - 0.12) / 0.46, 0.0, 1.0)
		var alpha := 1.0 - clampf((u - 0.78) / 0.22, 0.0, 1.0)
		_draw_card_transformed(dx["id"], cur, lerpf(0.0, -0.45, e), sc, flip_back, 0.35 * (1.0 - u), true, alpha, true, false, false, true)

# 悬停/选中/拖拽可融合手牌时，仅在目标石板原位浮现优雅的旋转虚线星盘环（不再跨屏拉硬实线）
func _draw_fusion_tethers() -> void:
	if (phase != Phase.PREP and phase != Phase.BATTLE) or codex_open or inspect_card_id != "":
		return
	var idx := drag_hand_idx if is_dragging else (selected_hand_idx if selected_hand_idx >= 0 else hover_hand_idx)
	if idx < 0 or idx >= hand.size():
		return
	var cid := hand[idx]
	var targets := _get_board_fusion_targets(cid)
	if targets.is_empty():
		return
	var pulse := 0.55 + 0.45 * sin(global_time * 4.0)
	for t: Dictionary in targets:
		var tc := _cell_center(t["cell"])
		var ac: Color = t.get("accent", CardData.COL_GOLD_FX)
		var is_hi: bool = (hover_cell == Vector2i(t["cell"]))
		var rim_col := ac.lerp(CardData.COL_GOLD_BRIGHT, 0.55)
		var outer_r := 62.0 if is_hi else 57.0
		# 外层柔光晕
		draw_arc(tc, outer_r, 0.0, TAU, 36, Color(ac.r, ac.g, ac.b, (0.30 if is_hi else 0.16) * (0.72 + 0.28 * pulse)), 5.0)
		# 外圈缓慢顺时针旋转的 12 段虚线星盘环
		var rot_out := global_time * 0.55
		var segs := 12
		var seg_span := (TAU / float(segs)) * 0.56
		for s in range(segs):
			var a0 := rot_out + float(s) * (TAU / float(segs))
			draw_arc(tc, outer_r, a0, a0 + seg_span, 5, Color(rim_col.r, rim_col.g, rim_col.b, (0.90 if is_hi else 0.64) * (0.78 + 0.22 * pulse)), 2.5 if is_hi else 1.8)
		# 内圈逆向微转纤细虚线环
		var rot_in := -global_time * 0.36
		var in_segs := 8
		var in_span := (TAU / float(in_segs)) * 0.48
		for s in range(in_segs):
			var a0 := rot_in + float(s) * (TAU / float(in_segs))
			draw_arc(tc, outer_r - 11.0, a0, a0 + in_span, 4, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (0.58 if is_hi else 0.36) * (0.7 + 0.3 * pulse)), 1.2)
		# 4 枚环绕微星
		var star_r := outer_r + (3.0 if is_hi else 1.5)
		for m in range(4):
			var ang := rot_out * 1.25 + float(m) * (TAU * 0.25)
			var mp := tc + Vector2(cos(ang), sin(ang)) * star_r
			TarotRenderer.draw_diamond(self, mp, (4.0 if is_hi else 3.1) * (0.85 + 0.15 * pulse), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 if is_hi else 0.72))

func _is_hand_dealing(idx: int = -1) -> bool:
	if idx >= 0:
		if idx >= hand_anim.size():
			return false
		var a: Dictionary = hand_anim[idx]
		return float(a.get("deal_delay", 0.0)) > 0.0 or float(a.get("deal_t", 1.0)) < float(a.get("deal_dur", 0.36))
	for a: Dictionary in hand_anim:
		if float(a.get("deal_delay", 0.0)) > 0.0 or float(a.get("deal_t", 1.0)) < float(a.get("deal_dur", 0.36)):
			return true
	return false

func _hand_anim_rect(idx: int) -> Rect2:
	if idx >= 0 and idx < hand_anim.size() and hand_anim[idx].has("pos"):
		var p: Vector2 = hand_anim[idx]["pos"]
		return Rect2(p.x - 65.0, p.y - 97.0, 130.0, 194.0)
	return _hand_card_rect(idx)

func _get_tutorial_guide_info() -> Dictionary:
	if phase != Phase.PREP or wave != 1 or tutorial_step >= 3 or codex_open:
		return {}
	if tutorial_step == 0:
		var w_idx := hand.find("wolf")
		if w_idx < 0:
			tutorial_step = 3
			return {}
		var hr := _hand_anim_rect(w_idx)
		return {
			"tip": "指引 1/3：拖动【霜狼】放到中央石板（上层放守卫）",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(Vector2i(1, 2)),
			"rect": hr,
			"hand_idx": w_idx,
		}
	elif tutorial_step == 1:
		var e_idx := hand.find("eagle")
		if e_idx < 0 or not grid_units.has(tutorial_first_cell):
			tutorial_step = 2
			return {}
		var hr := _hand_anim_rect(e_idx)
		return {
			"tip": "指引 2/3：把【雷鹰】叠到霜狼身上 → 融合【风暴天鹰】！",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(tutorial_first_cell),
			"rect": hr,
			"hand_idx": e_idx,
		}
	elif tutorial_step == 2:
		var t_idx := hand.find("spike_trap")
		if t_idx >= 0 and grid_traps.is_empty():
			var hr := _hand_anim_rect(t_idx)
			return {
				"tip": "指引 3/3：把【尖刺阵】埋到棋盘下层，再点【开启第 1 波】",
				"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
				"to": _cell_center(Vector2i(1, 1)),
				"rect": hr,
				"hand_idx": t_idx,
			}
		return {
			"tip": "阵型已就绪！点击下方【开启第 1 波】迎战妖潮",
			"from": Vector2(BTN_WAVE.get_center().x, BTN_WAVE.position.y - 54.0),
			"to": Vector2(BTN_WAVE.get_center().x, BTN_WAVE.position.y - 6.0),
			"rect": BTN_WAVE,
			"hand_idx": -1,
		}
	return {}

func _draw_corner_brackets(r: Rect2, arm: float, alpha: float) -> void:
	var a_len := minf(arm, minf(r.size.x, r.size.y) * 0.28)
	var glow_c := Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.24 * alpha)
	var main_c := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 * alpha)
	var corners := [
		[r.position, Vector2(1.0, 0.0), Vector2(0.0, 1.0)],
		[Vector2(r.end.x, r.position.y), Vector2(-1.0, 0.0), Vector2(0.0, 1.0)],
		[Vector2(r.position.x, r.end.y), Vector2(1.0, 0.0), Vector2(0.0, -1.0)],
		[r.end, Vector2(-1.0, 0.0), Vector2(0.0, -1.0)],
	]
	for item: Array in corners:
		var pt: Vector2 = item[0]
		var dx: Vector2 = item[1]
		var dy: Vector2 = item[2]
		var p1 := pt + dx * a_len
		var p2 := pt + dy * a_len
		draw_line(pt, p1, glow_c, 5.2)
		draw_line(pt, p2, glow_c, 5.2)
		draw_line(pt, p1, main_c, 2.0)
		draw_line(pt, p2, main_c, 2.0)
		TarotRenderer.draw_diamond(self, pt - (dx + dy) * 1.2, 3.3, main_c)

func _draw_tutorial_guide() -> void:
	if guide_fade <= 0.01 or codex_open or inspect_card_id != "" or is_dragging:
		return
	var tut := _get_tutorial_guide_info()
	if tut.is_empty():
		return
	if _is_hand_dealing() or not play_fly_fx.is_empty():
		return
	var highlight_rect: Rect2 = tut["rect"]
	var arrow_from: Vector2 = tut["from"]
	var arrow_to: Vector2 = tut["to"]
	var h_idx := int(tut.get("hand_idx", -1))
	var breath := 0.72 + 0.28 * sin(global_time * 3.0)
	var a_base := guide_fade * breath

	# 1. 源卡牌 / 按钮四角 L 形鎏金雕花角饰（替代生硬整圈亮黄方框）
	if highlight_rect.size.x > 0.0:
		var cr := highlight_rect.grow(5.5 + 2.0 * sin(global_time * 2.8))
		_draw_corner_brackets(cr, 15.0, a_base)

	# 按钮引导阶段：仅做角饰 + 按钮上方悬浮星芒，不拉跨屏弧线
	if h_idx < 0:
		var star_p := Vector2(highlight_rect.get_center().x, highlight_rect.position.y - 18.0 + sin(global_time * 3.4) * 4.0)
		draw_circle(star_p, 13.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 * a_base))
		TarotRenderer.draw_icon_star(self, star_p, 9.5, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.94 * a_base))
		return

	# 2. 目标石板原位召唤星阵（旋转虚线金环 + 向内收缩召唤波纹 + 4 向微星）
	var rot_t := global_time * 0.45
	var segs := 10
	var seg_span := (TAU / float(segs)) * 0.50
	for s in range(segs):
		var ang := rot_t + float(s) * (TAU / float(segs))
		draw_arc(arrow_to, 52.0, ang, ang + seg_span, 4, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.58 * a_base), 1.6)
	var ring_k := fmod(global_time / 1.8, 1.0)
	var ring_r := lerpf(66.0, 20.0, ring_k)
	var ring_a := sin(ring_k * PI) * 0.48 * guide_fade
	draw_arc(arrow_to, ring_r, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ring_a), 1.5)
	for m in range(4):
		var ma := -rot_t * 0.6 + float(m) * PI * 0.5
		TarotRenderer.draw_diamond(self, arrow_to + Vector2(cos(ma), sin(ma)) * 52.0, 2.8 + 0.8 * sin(global_time * 3.6 + float(m)), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.78 * a_base))

	# 3. 无实线空灵高拱贝塞尔星尘弧 + 彗尾星芒光蝶
	if arrow_from.distance_to(arrow_to) <= 80.0:
		return
	var side := 72.0 if arrow_from.x <= arrow_to.x else -72.0
	var mid := (arrow_from + arrow_to) * 0.5 + Vector2(side, -52.0)

	# 9 颗两端自然淡出的悬浮小菱形星尘
	var dust_count := 9
	for k in range(dust_count):
		var u := (float(k) + 0.5) / float(dust_count)
		var env := sin(u * PI)
		var p := arrow_from.lerp(mid, u).lerp(mid.lerp(arrow_to, u), u)
		var p_next := arrow_from.lerp(mid, minf(1.0, u + 0.02)).lerp(mid.lerp(arrow_to, minf(1.0, u + 0.02)), minf(1.0, u + 0.02))
		var tan_v := (p_next - p).normalized()
		var perp := Vector2(-tan_v.y, tan_v.x)
		var mp := p + perp * sin(global_time * 1.9 + float(k) * 1.1) * 3.2
		var tw := 0.64 + 0.36 * sin(global_time * 3.8 + float(k) * 1.7)
		var da := env * tw * guide_fade
		draw_circle(mp, 6.2 * (0.75 + 0.25 * env), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14 * da))
		TarotRenderer.draw_diamond(self, mp, (2.2 + 1.5 * env) * (0.85 + 0.15 * tw), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.74 * da))

	# 1.9 秒周期：0 -> 0.80 缓动飞行 + 5 颗彗尾星屑，0.80 -> 1.0 落点轻涟漪
	var cycle := fmod(global_time / 1.9, 1.0)
	if cycle < 0.80:
		var raw_u := cycle / 0.80
		var wisp_a := clampf(minf(raw_u / 0.14, (1.0 - raw_u) / 0.12), 0.0, 1.0) * guide_fade
		# 5 颗逐级缩小淡化的彗尾星屑
		for j in range(5, 0, -1):
			var tu := raw_u - float(j) * 0.036
			if tu <= 0.0:
				continue
			var te := tu * tu * (3.0 - 2.0 * tu)
			var tp := arrow_from.lerp(mid, te).lerp(mid.lerp(arrow_to, te), te)
			var falloff := 1.0 - float(j) / 5.6
			var ta := wisp_a * falloff * 0.72
			draw_circle(tp, 7.0 * falloff, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ta * 0.28))
			TarotRenderer.draw_diamond(self, tp, 4.6 * falloff, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ta))
		var ease_u := raw_u * raw_u * (3.0 - 2.0 * raw_u)
		var wp := arrow_from.lerp(mid, ease_u).lerp(mid.lerp(arrow_to, ease_u), ease_u)
		draw_circle(wp, 16.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 * wisp_a))
		draw_circle(wp, 9.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.34 * wisp_a))
		TarotRenderer.draw_icon_star(self, wp, 10.8, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.96 * wisp_a))
		draw_circle(wp, 2.5, Color(1.0, 0.97, 0.88, 0.95 * wisp_a))
	else:
		var rk := (cycle - 0.80) / 0.20
		var ra := (1.0 - rk) * 0.78 * guide_fade
		draw_arc(arrow_to, lerpf(14.0, 58.0, rk), 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ra), 1.8)
		for d in range(4):
			var da := float(d) * PI * 0.5 + PI * 0.25
			var dp := arrow_to + Vector2(cos(da), sin(da)) * lerpf(12.0, 42.0, rk)
			TarotRenderer.draw_diamond(self, dp, lerpf(3.4, 1.4, rk), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ra))

func _draw_drag_ghost() -> void:
	if not is_dragging or drag_hand_idx < 0 or drag_hand_idx >= hand.size():
		return
	var cid := hand[drag_hand_idx]
	if hover_cell.x >= 0:
		var hc := _cell_center(hover_cell)
		var pulse := 0.5 + 0.5 * sin(global_time * 5.0)
		var rr := 44.0 + pulse * 3.0
		draw_arc(hc, rr + 8.0, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.22 + 0.08 * pulse), 4.0)
		draw_arc(hc, rr, 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.68 + 0.16 * pulse), 1.7)
		for m in range(4):
			var ang := float(m) * PI * 0.5
			TarotRenderer.draw_diamond(self, hc + Vector2(cos(ang), sin(ang)) * rr, 3.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85))
	var gw := 130.0 * 0.80
	var gh := 194.0 * 0.80
	var grect := Rect2(drag_pos.x - gw * 0.5, drag_pos.y - gh * 0.5, gw, gh)
	_draw_card_visual(cid, grect, true, 0.92, true, false, false, true)

func _draw_unit_inspector() -> void:
	if (phase != Phase.PREP and phase != Phase.BATTLE) or codex_open or is_dragging:
		return
	if hover_cell.x < 0 or not grid_units.has(hover_cell):
		return
	var u: Dictionary = grid_units[hover_cell]
	if float(u.get("spawn_delay", 0.0)) > 0.0:
		return
	var st := _unit_stats(u)
	var u_star := _unit_star(u)
	var traits_arr: Array = st.get("traits", [])
	var trait_rows := maxi(1, mini(traits_arr.size(), 4))
	var iw := 228.0
	var ih := (148.0 if u_star >= 2 else 132.0) + float(trait_rows) * 26.0
	var cc := _cell_center(hover_cell)
	var ix := (cc.x + 92.0) if hover_cell.x == 0 else (cc.x - 92.0 - iw)
	ix = clampf(ix, 18.0, VIEW_W - iw - 18.0)
	var iy := clampf(cc.y - ih * 0.5, 224.0, 916.0 - ih)
	var ac: Color = st.get("accent", st.get("color", CardData.COL_GOLD_FX))
	TarotRenderer.draw_fusion_inspector(self, font, Rect2(ix, iy, iw, ih), _unit_display_name(u), u_star, _unit_sources_text(u), st, ac, _unit_dmg_mult(u))

func _draw_card_visual(cid: String, rect: Rect2, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool = false, can_fuse_hand: bool = false, affordable: bool = true, is_mythic_pair: bool = false) -> void:
	var data: Dictionary = CardData.CARDS[cid]
	var ctype: int = int(data["type"])
	var sc := rect.size.x / 130.0
	var dim := 1.0 if affordable else 0.62

	var frame_path := "res://assets/ui/frame_unit.png"
	if ctype == CardData.CardType.TRAP:
		frame_path = "res://assets/ui/frame_trap.png"
	elif ctype == CardData.CardType.SPELL:
		frame_path = "res://assets/ui/frame_spell.png"
	var frame_tex := TarotRenderer.get_tex(frame_path)
	var card_tex: Texture2D = null
	if ctype != CardData.CardType.UNIT:
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % cid)

	if frame_tex != null:
		var frame_rect := rect.grow_individual(7.5 * sc, 10.0 * sc, 7.5 * sc, 7.5 * sc)
		# 选中 / 可融合柔和圣环光晕（贴合异形剪影，绝不画生硬方框）
		if (can_fuse_board or can_fuse_hand or is_sel) and not compact:
			var pulse := 0.58 + 0.42 * sin(global_time * 5.6)
			var gcol := CardData.COL_GOLD_BRIGHT if (can_fuse_board or is_sel) else CardData.COL_GOLD_FX
			var halo_a := (0.34 if (can_fuse_board or is_sel) else 0.19) * pulse * alpha
			draw_circle(rect.get_center(), rect.size.x * 0.62, Color(gcol.r, gcol.g, gcol.b, halo_a * 0.55))
			draw_circle(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.36), rect.size.x * 0.48, Color(gcol.r, gcol.g, gcol.b, halo_a * 0.68))

		# 异形剪影柔和投影
		var sh_rect := frame_rect
		sh_rect.position += Vector2(0.0, 5.5 * sc)
		draw_texture_rect(frame_tex, sh_rect, false, Color(0.0, 0.0, 0.0, 0.54 * alpha))

		# 异形鎏金塔罗牌框本体
		var tint_mul := dim * (1.10 if is_sel else 1.0)
		draw_texture_rect(frame_tex, frame_rect, false, Color(minf(tint_mul, 1.15), minf(tint_mul, 1.15), minf(tint_mul, 1.12), alpha))

		# 牌面中心主视觉
		if ctype == CardData.CardType.UNIT:
			# 英雄/守卫溢出牌面（动态呼吸微浮 + 圣殿尖拱破框）
			var phase_seed := float(abs(cid.hash()) % 19) * 0.33
			var bob := sin(global_time * 2.4 + phase_seed) * (1.8 if compact else 2.8) * sc
			var aura_c := CardData.COL_GOLD_BRIGHT if (int(data.get("tier", 1)) >= 2 or can_fuse_board) else CardData.COL_BRASS_LIGHT
			var hero_c := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.42 + bob)
			draw_circle(hero_c, (34.0 if compact else 44.0) * sc, Color(aura_c.r, aura_c.g, aura_c.b, (0.16 if is_sel else 0.09) * alpha))
			var hero_sz := (86.0 if compact else 102.0) * sc
			TarotRenderer.draw_guardian(self, hero_c, cid, int(data["tier"]), 0.0, 0.0, hero_sz, 0.0, Vector2.ZERO)
		elif card_tex != null:
			# 暗牌 / 术法内嵌星图彩绘插画
			var win_y := 0.155 if ctype == CardData.CardType.TRAP else 0.16
			var win_h := 0.545 if ctype == CardData.CardType.TRAP else 0.535
			var art_r := Rect2(rect.position.x + rect.size.x * 0.135, rect.position.y + rect.size.y * win_y, rect.size.x * 0.73, rect.size.y * win_h)
			draw_texture_rect(card_tex, art_r, false, Color(dim, dim, dim, alpha))
			var inner_rim := CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS_LIGHT
			draw_rect(art_r, Color(inner_rim.r, inner_rim.g, inner_rim.b, 0.72 * alpha), false, 1.3 * sc)

		# 底部鎏金名牌丝带 + 简短定位词
		var name_y := rect.position.y + rect.size.y * (0.83 if compact else 0.79)
		var banner_r := Rect2(rect.position.x + 12.0 * sc, name_y - 12.0 * sc, rect.size.x - 24.0 * sc, 23.0 * sc)
		draw_rect(banner_r, Color(0.08, 0.06, 0.045, 0.90 * alpha), true)
		var trim_c := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88 * alpha) if (can_fuse_board or is_sel) else Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.76 * alpha)
		draw_line(banner_r.position, Vector2(banner_r.end.x, banner_r.position.y), trim_c, 1.1)
		draw_line(Vector2(banner_r.position.x, banner_r.end.y), banner_r.end, trim_c, 1.1)
		var name_fg := CardData.COL_GOLD_BRIGHT if (can_fuse_board or is_sel) else CardData.COL_IVORY_LIGHT
		TarotRenderer.draw_text_outlined(self, font, Vector2(rect.get_center().x, name_y), data["name"], maxi(13, int(roundf(18.0 * sc))), Color(name_fg.r, name_fg.g, name_fg.b, alpha), Color(0.04, 0.03, 0.02, 0.95 * alpha), 1.4)
		if not compact:
			var tag_r := Rect2(rect.position.x + 13.0 * sc, rect.end.y - 25.0 * sc, rect.size.x - 26.0 * sc, 17.5 * sc)
			draw_rect(tag_r, Color(0.07, 0.055, 0.045, 0.86 * alpha), true)
			draw_rect(tag_r, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.62 * alpha), false, 1.0)
			var sub_txt := str(data["short"]) if ctype == CardData.CardType.UNIT else ("%s·%s" % ["暗牌" if ctype == CardData.CardType.TRAP else "术法", str(data["short"])])
			_txt_center(tag_r.get_center(), sub_txt, maxi(10, int(roundf(12.5 * sc))), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
	else:
		# 兼容回退：未加载异形框时的原版绘制
		if (can_fuse_board or can_fuse_hand) and not compact:
			var pulse := 0.55 + 0.45 * sin(global_time * 6.0)
			var gcol := CardData.COL_GOLD_BRIGHT if can_fuse_board else CardData.COL_GOLD_FX
			draw_rect(rect.grow(5.0 * sc), Color(gcol.r, gcol.g, gcol.b, (0.42 if can_fuse_board else 0.22) * pulse * alpha), true)
		var shadow_rect := rect.grow(2.5 * sc)
		shadow_rect.position += Vector2(0, 6.0 * sc)
		draw_rect(shadow_rect, Color(0, 0, 0, 0.58 * alpha), true)
		var bg_base := CardData.COL_IVORY_LIGHT if ctype == CardData.CardType.UNIT else (Color("241C1A") if ctype == CardData.CardType.TRAP else Color("1E2024"))
		draw_rect(rect, Color(bg_base.r * dim, bg_base.g * dim, bg_base.b * dim, alpha), true)
		if card_tex != null:
			draw_texture_rect(card_tex, rect.grow(-3.0 * sc), false, Color(dim, dim, dim, alpha))
		elif ctype == CardData.CardType.UNIT:
			TarotRenderer.draw_guardian(self, Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.43), cid, int(data["tier"]), 0.0, 0.0, 82.0 * sc, 0.0, Vector2.ZERO)
		var rim_base := CardData.COL_GOLD_BRIGHT if (is_sel or can_fuse_board) else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS_LIGHT)
		TarotRenderer.draw_brass_frame(self, rect, (3.4 if (is_sel or can_fuse_board) else 2.4) * sc, Color(rim_base.r, rim_base.g, rim_base.b, alpha), false)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - (22.0 if compact else 44.0) * sc), data["name"], maxi(13, int(roundf(18.0 * sc))), Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha))

	# 左上鎏金费用宝珠（灵气不足时变红提醒）
	var cost_c := rect.position + Vector2(18.0 * sc, 18.0 * sc)
	draw_circle(cost_c + Vector2(0, 1.5 * sc), 15.0 * sc, Color(0, 0, 0, 0.58 * alpha))
	draw_circle(cost_c, 14.5 * sc, Color(0.16, 0.12, 0.07, alpha) if affordable else Color(0.24, 0.07, 0.07, alpha))
	var cost_rim := CardData.COL_GOLD_BRIGHT if affordable else CardData.COL_WAX_LIGHT
	draw_arc(cost_c, 14.5 * sc, 0.0, TAU, 20, Color(cost_rim.r, cost_rim.g, cost_rim.b, alpha), 2.1 * sc)
	_txt_center(cost_c, str(data["cost"]), maxi(12, int(roundf(17.0 * sc))), Color(cost_rim.r, cost_rim.g, cost_rim.b, alpha))

	# 可融合徽标内嵌在卡牌顶部栏内（绝不伸出卡外遮挡抽牌按钮）
	if (can_fuse_board or can_fuse_hand) and not compact:
		var badge := Rect2(rect.position.x + 36.0 * sc, rect.position.y + 6.0 * sc, rect.size.x - 42.0 * sc, 21.0 * sc)
		draw_rect(badge, Color(0.20, 0.12, 0.03, 0.94 * alpha), true)
		draw_rect(badge, CardData.COL_GOLD_BRIGHT, false, 1.5)
		TarotRenderer.draw_icon_star(self, Vector2(badge.position.x + 10.5 * sc, badge.get_center().y), 5.4 * sc, CardData.COL_GOLD_BRIGHT)
		var b_lbl := "可融合" if can_fuse_board else ("原典" if is_mythic_pair else "可合")
		_txt_center(badge.get_center() + Vector2(5.0 * sc, 0.0), b_lbl, maxi(11, int(roundf(12.5 * sc))), CardData.COL_GOLD_BRIGHT)
	elif not compact and frame_tex == null:
		TarotRenderer.draw_wax_seal(self, Vector2(rect.end.x - 16.0 * sc, rect.position.y + 18.0 * sc), 8.2 * sc)

func _draw_fx() -> void:
	# 翻牌 3D 立体反转动画（八角法阵 + 鎏金厚卡边 + 破光十字剑芒 + 金属扫光）
	for fx: Dictionary in flip_fx:
		var prog := clampf(1.0 - float(fx["t"]) / float(fx["max_t"]), 0.0, 1.0)
		var fpos: Vector2 = fx["pos"]
		var chain_lv: int = int(fx.get("chain", 1))
		var fade := 1.0 - clampf((prog - 0.58) / 0.42, 0.0, 1.0)
		var flip_t := clampf((prog - 0.06) / 0.42, 0.0, 1.0)
		var flip_sin := sin(flip_t * PI)
		var base_w := 92.0 * (1.0 + mini(chain_lv - 1, 2) * 0.08)
		var base_h := 138.0 * (1.0 + mini(chain_lv - 1, 2) * 0.08)
		var lift := sin(minf(prog * 1.6, 1.0) * PI * 0.5) * 20.0 + flip_sin * 16.0
		var c_draw := fpos + Vector2(0, -lift)
		# 旋转八角暗金法阵
		var ring_r := 32.0 + prog * (118.0 + float(mini(chain_lv, 4)) * 16.0)
		var ring_a := (1.0 - prog) * 0.90
		draw_arc(fpos, ring_r, 0.0, TAU, 36, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ring_a * 0.85), 3.2 * (1.0 - prog * 0.5))
		draw_arc(fpos, ring_r * 0.65, 0.0, TAU, 28, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, ring_a * 0.78), 2.2)
		for rot_dir: float in [1.0, -0.82]:
			var oct := PackedVector2Array()
			var r_oct := ring_r * (0.78 if rot_dir > 0.0 else 0.54)
			for k in range(5):
				var ang := prog * PI * rot_dir + float(k) * (PI * 0.5)
				oct.append(fpos + Vector2(cos(ang), sin(ang)) * r_oct)
			draw_polyline(oct, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ring_a * 0.65), 1.5)
		var sx := maxf(0.05, absf(cos(flip_t * PI)))
		var w := base_w * sx
		var h := base_h * (1.0 + flip_sin * 0.10)
		var card_r := Rect2(c_draw.x - w * 0.5, c_draw.y - h * 0.5, w, h)
		if flip_t < 0.5:
			TarotRenderer.draw_card_back(self, card_r, 0.70 + flip_sin * 0.30)
		else:
			TarotRenderer.draw_trap_card_face(self, card_r, str(fx.get("id", "")), str(fx.get("roman", "")), str(fx.get("name", "")), font, fade, chain_lv)
			if prog < 0.72:
				var sp := clampf((prog - 0.27) / 0.45, 0.0, 1.0)
				var sa := (1.0 - sp) * 0.55 * fade
				var slx := lerpf(card_r.position.x, card_r.end.x - 10.0, sp)
				draw_line(Vector2(slx, card_r.position.y), Vector2(slx - 18.0 * sx, card_r.end.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, sa), 10.0 * sx + 2.0)
		if flip_t > 0.34 and flip_t < 0.66:
			var edge_a := 1.0 - absf(flip_t - 0.5) / 0.16
			draw_rect(Rect2(c_draw.x - 3.0, c_draw.y - h * 0.5, 6.0, h), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, edge_a), true)
			TarotRenderer.draw_flip_flash(self, c_draw, h * (1.0 + mini(chain_lv - 1, 2) * 0.14), edge_a, CardData.COL_GOLD_BRIGHT if chain_lv >= 2 else CardData.COL_WAX_LIGHT)

	# 高质感战斗特效层（光柱/震荡波/多层闪电/弹道/火花/闪屏/连锁印记/横幅）
	if vfx != null:
		vfx.draw_combat_fx(self, font, VIEW_W, VIEW_H)

	for f: Dictionary in floaters:
		var alpha := clampf(float(f["t"]) / 0.35, 0.0, 1.0)
		var col: Color = f["col"]
		_txt_center(f["pos"], f["text"], int(f["size"]), Color(col.r, col.g, col.b, alpha))

func _draw_title_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false)
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.05, 0.04, 0.03, 0.28), true)
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.07, 0.064, 0.055, 0.92), true)
		var frame := Rect2(34, 38, VIEW_W - 68, VIEW_H - 76)
		draw_rect(frame, Color(0.105, 0.094, 0.080, 0.92), true)
		TarotRenderer.draw_brass_frame(self, frame, 3.4, CardData.COL_BRASS, true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)

	var bob := sin(global_time * 1.8) * 7.0
	var emb_center := Vector2(VIEW_W * 0.5, 412.0 + bob)
	var glow_p := 0.55 + 0.45 * sin(global_time * 2.2)
	draw_circle(emb_center, 152.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.08 * glow_p))
	draw_arc(emb_center, 166.0 + sin(global_time * 2.2) * 4.0, 0.0, TAU, 48, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34), 2.4)
	var emb := TarotRenderer.get_tex("res://assets/ui/title_emblem.png")
	if emb != null:
		var esz := 326.0
		draw_texture_rect(emb, Rect2(emb_center.x - esz * 0.5, emb_center.y - esz * 0.5, esz, esz), false)
	else:
		TarotRenderer.draw_diamond(self, emb_center, 96.0, CardData.COL_WAX)

	_txt_center(Vector2(VIEW_W * 0.5, 646.0), "缄 默 牌 桌", 58, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 698.0), "SILENT TABLE", 18, CardData.COL_BRASS_LIGHT)
	draw_line(Vector2(168, 726), Vector2(VIEW_W - 168, 726), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.72), 1.6)
	TarotRenderer.draw_wax_seal(self, Vector2(164, 726), 7.0)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W - 164, 726), 7.0)
	_txt_center(Vector2(VIEW_W * 0.5, 762.0), "盖牌设伏 · 连锁破阵 · 献祭合体", 22, CardData.COL_IVORY_LIGHT)

	var btn_hover := BTN_TITLE_START.has_point(hover_pos)
	var bp := 0.55 + 0.45 * sin(global_time * 4.0)
	TarotRenderer.draw_ornate_button(self, BTN_TITLE_START, font, "入 座 开 局", 30, "crimson", true, bp if btn_hover else bp * 0.65)
	_txt_center(Vector2(VIEW_W * 0.5, 932.0), "点击或按 Enter 开局 · 10 波妖潮肉鸽试炼", 17, CardData.COL_IVORY_LIGHT)

func _draw_engraved_divider(x0: float, x1: float, y: float, alpha: float = 0.48, with_wax: bool = false) -> void:
	var mx := (x0 + x1) * 0.5
	var col := Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, alpha)
	draw_line(Vector2(x0, y), Vector2(mx - 16.0, y), col, 1.2)
	draw_line(Vector2(mx + 16.0, y), Vector2(x1, y), col, 1.2)
	if with_wax:
		TarotRenderer.draw_wax_seal(self, Vector2(mx, y), 6.2)
	else:
		TarotRenderer.draw_diamond(self, Vector2(mx, y), 4.5, col)

func _draw_modal_tablet(rect: Rect2) -> void:
	# 深色柔影托底 + 手工雕刻青石黄铜石碑底图（彻底告别 AI 线框套盒感）
	var sh := rect.grow(8.0)
	sh.position += Vector2(0.0, 10.0)
	draw_rect(sh, Color(0.0, 0.0, 0.0, 0.58), true)
	var mtex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if mtex != null:
		draw_texture_rect(mtex, rect, false)
	else:
		TarotRenderer.draw_ornate_panel(self, rect, Color("231E18"), Color("14110E"), CardData.COL_GOLD_FX, true)

func _draw_codex_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.84), true)
	_draw_modal_tablet(CODEX_RECT)

	# 严格对齐石碑内框安全区（避开左右卷草边框、顶部火漆印与底部花纹）
	var inner_l := CODEX_RECT.position.x + 106.0
	var inner_r := CODEX_RECT.end.x - 106.0
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 150.0), "缄 默 典 籍", 28, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 178.0), "上古融合配方与翻牌连锁律令", 13, CardData.COL_BRASS_LIGHT)
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, CODEX_RECT.position.y + 194.0, 0.52, false)

	var recipes := [
		{"a": "wolf", "b": "eagle", "res": "storm_eagle", "title": "霜狼 + 雷鹰 → 风暴天鹰", "desc": "寒霜减速 + 3 段连锁闪电"},
		{"a": "knight", "b": "knight", "res": "colossus", "title": "双骑 / 任意双1阶 → 圣殿巨像", "desc": "阻挡 4 敌 + 广域震击"},
		{"a": "owl", "b": "stag", "res": "prophet", "title": "夜枭 + 三眼鹿 → 星界先知", "desc": "每波 +2 灵气 + 翻牌射双箭"},
		{"a": "wolf", "b": "scorpion", "res": "plague_hydra", "title": "霜狼 + 毒蝎 → 蚀毒多头蛇", "desc": "冰毒双蚀 + 亡语剧毒传染"},
		{"a": "gargoyle", "b": "eagle", "res": "obsidian_seraph", "title": "石像鬼 + 雷鹰 → 黑曜炽天使", "desc": "重击破甲 + 2 段天雷连锁"},
	]
	var row_start_y := CODEX_RECT.position.y + 230.0
	var row_step := 66.0
	for idx in range(recipes.size()):
		var rec: Dictionary = recipes[idx]
		var cy := row_start_y + float(idx) * row_step
		var row_bg_r := Rect2(inner_l - 4.0, cy - 29.0, (inner_r - inner_l) + 8.0, 58.0)
		if idx == hover_codex_idx:
			draw_rect(row_bg_r, Color(0.92, 0.78, 0.44, 0.14), true)
			draw_line(row_bg_r.position, Vector2(row_bg_r.end.x, row_bg_r.position.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65), 1.1)
			draw_line(Vector2(row_bg_r.position.x, row_bg_r.end.y), row_bg_r.end, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65), 1.1)
			_txt_center(Vector2(inner_r - 20.0, cy), "鉴赏", 12, CardData.COL_GOLD_BRIGHT)
		elif idx % 2 == 1:
			draw_rect(row_bg_r, Color(0.84, 0.76, 0.62, 0.035), true)
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 26.0, cy + 3.0), rec["a"], 1, 0.0, 0.0, 42.0)
		_txt_center(Vector2(inner_l + 55.0, cy), "+", 16, CardData.COL_BRASS_LIGHT)
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 84.0, cy + 3.0), rec["b"], 1, 0.0, 0.0, 42.0)
		_txt_center(Vector2(inner_l + 113.0, cy), "→", 16, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 145.0, cy + 3.0), rec["res"], 2, 0.0, 0.0, 48.0)
		draw_string(font, Vector2(inner_l + 180.0, cy - 5.0), rec["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CardData.COL_GOLD_BRIGHT)
		draw_string(font, Vector2(inner_l + 180.0, cy + 16.0), rec["desc"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CardData.COL_IVORY)
		if idx < recipes.size() - 1:
			draw_line(Vector2(inner_l + 8.0, cy + 33.0), Vector2(inner_r - 8.0, cy + 33.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.26), 1.0)

	# 翻牌连锁倍率：居中对称 4 枚星轨圆章
	var sec_y := CODEX_RECT.position.y + 544.0
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, sec_y, 0.52, true)
	_txt_center(Vector2(VIEW_W * 0.5, sec_y + 26.0), "翻牌连锁倍率 · CHAIN", 17, CardData.COL_GOLD_BRIGHT)
	var ribbon_y := sec_y + 72.0
	var cx := VIEW_W * 0.5
	var node_xs := [cx - 156.0, cx - 52.0, cx + 52.0, cx + 156.0]
	var tiers := [["×1", "1.0倍"], ["×2", "1.5倍"], ["×3", "2.0倍"], ["×4+", "2.5倍+"]]
	draw_line(Vector2(node_xs[0], ribbon_y), Vector2(node_xs[3], ribbon_y), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 2.0)
	draw_line(Vector2(node_xs[1], ribbon_y), Vector2(node_xs[3], ribbon_y), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.65), 1.5)
	for k in range(tiers.size()):
		var nc := Vector2(node_xs[k], ribbon_y)
		var fill_c := Color("3A1311") if k >= 2 else (Color("2A1B12") if k == 1 else Color("1C1916"))
		var rim_c := CardData.COL_GOLD_BRIGHT if k >= 2 else CardData.COL_BRASS_LIGHT
		draw_circle(nc, 23.0, fill_c)
		draw_arc(nc, 23.0, 0.0, TAU, 28, rim_c, 2.2 if k >= 2 else 1.5)
		if k >= 2:
			draw_arc(nc, 27.0, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.35), 1.2)
		_txt_center(nc, tiers[k][0], 15, CardData.COL_GOLD_BRIGHT)
		_txt_center(nc + Vector2(0.0, 34.0), tiers[k][1], 13, CardData.COL_GOLD_FX if k >= 2 else CardData.COL_IVORY_LIGHT)

	_txt_center(Vector2(VIEW_W * 0.5, ribbon_y + 60.0), "万象融合：任意双1阶皆可继承双特性 · 2阶再融可升华★★★", 12, CardData.COL_GOLD_BRIGHT)

	# 底部牌库状态与操作提示（留足底部边距，彻底避开花纹下框）
	var total_deck := hand.size() + draw_pile.size() + discard_pile.size()
	_draw_engraved_divider(inner_l + 18.0, inner_r - 18.0, CODEX_RECT.end.y - 178.0, 0.38, false)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.end.y - 154.0), "总牌库 %d 张 · 抽牌堆 %d  |  手牌 %d  |  弃牌堆 %d" % [total_deck, draw_pile.size(), hand.size(), discard_pile.size()], 14, CardData.COL_GOLD_FX)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.end.y - 128.0), "点击任意配方可陀螺仪鉴赏 · 点击空白处或按 ESC 归卷", 12, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.78))

func _draw_card_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.86), true)
	_txt_center(Vector2(VIEW_W * 0.5, 344.0), "择 牌 入 库", 38, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(150.0, VIEW_W - 150.0, 378.0, 0.60, true)
	_txt_center(Vector2(VIEW_W * 0.5, 408.0), "选择 1 张加入牌库（下波优先抽到），或跳过 +1 灵气", 17, CardData.COL_IVORY_LIGHT)
	for i in range(card_choices.size()):
		var cid := card_choices[i]
		var rect := _pick_card_rect(i, card_choices.size())
		var anim: Dictionary = card_pick_anim[i] if i < card_pick_anim.size() else {"flip_t": 1.0, "sheen_t": 0.0}
		var ft := float(anim.get("flip_t", 1.0))
		var st := float(anim.get("sheen_t", 0.0))
		_draw_card_transformed(cid, rect.get_center(), 0.0, rect.size.x / 130.0, ft, st, i == hover_pick_idx, 1.0, false, false, false, true, false, CardData.COL_GOLD_BRIGHT)
		var base_rect := Rect2(rect.position.x, 464.0, rect.size.x, rect.size.y)
		if ft >= 0.5:
			var sub := ""
			match cid:
				"owl": sub = "+【三眼鹿】→星界先知"
				"wolf": sub = "+【雷鹰】/【毒蝎】融合"
				"eagle": sub = "+【霜狼】/【石像鬼】融合"
				"knight": sub = "+【重甲骑】→圣殿巨像"
				"stag": sub = "+【夜枭】→星界先知"
				"scorpion": sub = "剧毒蚀甲 · +霜狼→多头蛇"
				"gargoyle": sub = "重击破甲 · +雷鹰→炽天使"
				"spike_trap": sub = "定身2s + 易伤35%"
				"eclipse_mirror": sub = "半血击退并重伤"
				"chain_fuse": sub = "踩踏连爆四邻暗牌"
				"chalice_doom": sub = "击杀引爆周边区域"
				"blood_altar": sub = "伤敌并回 +150 道心"
				"time_snare": sub = "广域定身 2.6s + 易伤"
				"mirror_curse": sub = "按敌当前血量 22% 反噬"
				"fusion_pact": sub = "自动合体任意双守卫"
				"draw_tome": sub = "立刻抽 2 张卡牌"
				"overload": sub = "本波连锁再 +0.5 倍"
				"soul_harvest": sub = "全屏 85 伤·斩杀回灵"
				"trap_echo": sub = "2 空格自动埋下暗牌"
				_: sub = CardData.CARDS[cid]["short"]
			_txt_center(Vector2(base_rect.get_center().x, base_rect.end.y + 34.0), sub, 15, CardData.COL_GOLD_BRIGHT if i == hover_pick_idx else CardData.COL_IVORY_LIGHT)

	var skip_hover := BTN_CARD_SKIP.has_point(hover_pos)
	TarotRenderer.draw_ornate_button(self, BTN_CARD_SKIP, font, "跳过并 +1 灵气（当前 %d）" % mana, 19, "gold" if skip_hover else "slate", true)

func _draw_relic_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.86), true)
	_txt_center(Vector2(VIEW_W * 0.5, 366.0), "择 一 法 器", 38, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(168.0, VIEW_W - 168.0, 400.0, 0.62, true)
	_txt_center(Vector2(VIEW_W * 0.5, 428.0), "收归上古秘宝 · 永久改写牌局律令", 17, CardData.COL_IVORY_LIGHT)
	var rframe := TarotRenderer.get_tex("res://assets/ui/frame_relic.png")
	for i in range(relic_choices.size()):
		var rid := relic_choices[i]
		var rdata: Dictionary = CardData.RELICS[rid]
		var rect := _relic_card_rect(i, relic_choices.size())
		var is_hov := (i == hover_pick_idx)
		if is_hov:
			rect.position.y -= 12.0
		var bob := sin(global_time * 2.2 + float(i) * 1.1) * 3.0
		if rframe != null:
			var frect := rect.grow_individual(10.0, 12.0, 10.0, 10.0)
			if is_hov:
				draw_circle(rect.get_center(), rect.size.x * 0.64, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16))
			var sh := frect
			sh.position += Vector2(0.0, 8.0)
			draw_texture_rect(rframe, sh, false, Color(0.0, 0.0, 0.0, 0.55))
			draw_texture_rect(rframe, frect, false, Color(1.08, 1.06, 1.02, 1.0) if is_hov else Color.WHITE)
			var ic_pos := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.37 + bob)
			draw_circle(ic_pos, 56.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 if is_hov else 0.08))
			TarotRenderer.draw_relic_icon(self, ic_pos, 50.0, rdata["symbol"], true)
			_draw_engraved_divider(rect.position.x + 26.0, rect.end.x - 26.0, rect.end.y - 98.0, 0.52, false)
			TarotRenderer.draw_text_outlined(self, font, Vector2(rect.get_center().x, rect.end.y - 72.0), rdata["name"], 21, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_IVORY_LIGHT, Color(0.04, 0.03, 0.02, 0.95), 1.5)
			_txt_center(Vector2(rect.get_center().x, rect.end.y - 38.0), rdata["short"], 13, CardData.COL_GOLD_FX if is_hov else CardData.COL_IVORY)
		else:
			var sh := rect.grow(4.0)
			sh.position += Vector2(0.0, 8.0)
			draw_rect(sh, Color(0, 0, 0, 0.52), true)
			draw_rect(rect, Color("201B16") if is_hov else Color("181512"), true)
			draw_circle(Vector2(rect.get_center().x, rect.position.y + 92.0), 62.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14 if is_hov else 0.06))
			TarotRenderer.draw_brass_frame(self, rect, 2.6 if is_hov else 1.8, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_BRASS, is_hov)
			TarotRenderer.draw_relic_icon(self, Vector2(rect.get_center().x, rect.position.y + 92.0 + bob), 48.0, rdata["symbol"], true)
			_draw_engraved_divider(rect.position.x + 22.0, rect.end.x - 22.0, rect.end.y - 88.0, 0.45, false)
			_txt_center(Vector2(rect.get_center().x, rect.end.y - 62.0), rdata["name"], 21, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_IVORY_LIGHT)
			_txt_center(Vector2(rect.get_center().x, rect.end.y - 32.0), rdata["short"], 13, CardData.COL_IVORY)
	_txt_center(Vector2(VIEW_W * 0.5, 796.0), "点击收归法器 · 右键可陀螺仪鉴赏", 14, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.78))

func _draw_end_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80), true)
	var win := (phase == Phase.VICTORY)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 - 48), "牌桌已定 · 大胜" if win else "道心破碎 · 落败", 38, CardData.COL_GOLD_BRIGHT if win else CardData.COL_WAX_LIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 + 4), "抵达第 %d / %d 波 · 持有法器 %d 件" % [wave, MAX_WAVES, relics.size()], 20, CardData.COL_IVORY)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 + 38), "最高连锁 ×%d  ·  斩妖 %d  ·  融合 %d 次" % [max_chain, total_kills, total_fusions], 16, CardData.COL_BRASS_LIGHT)
	_draw_button(Rect2(VIEW_W * 0.5 - 110, VIEW_H * 0.5 + 80, 220, 64), "再来一局", true, CardData.COL_GOLD_FX)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var ascent := font.get_ascent(size)
	draw_string(font, Vector2(center.x - w * 0.5, center.y + ascent * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _open_card_inspector(item_id: String, is_relic: bool = false) -> void:
	if is_relic and not CardData.RELICS.has(item_id):
		return
	if not is_relic and not CardData.CARDS.has(item_id):
		return
	inspect_card_id = item_id
	inspect_is_relic = is_relic
	inspect_open_t = 0.0
	inspect_tilt = Vector2.ZERO
	inspect_tilt_target = Vector2.ZERO
	inspect_gyro_accum = Vector2.ZERO
	drag_hand_idx = -1
	is_dragging = false
	inspect_press_idx = -1
	inspect_press_t = 0.0
	if sfx != null:
		sfx.play_ui_click()

func _close_card_inspector() -> void:
	inspect_card_id = ""
	inspect_is_relic = false
	inspect_open_t = 0.0
	if sfx != null:
		sfx.play_ui_click()

func _update_inspector_motion(delta: float) -> void:
	# 移动端手牌长按 0.42 秒呼出 3D 陀螺仪鉴赏
	if inspect_card_id == "" and inspect_press_idx >= 0 and drag_hand_idx == inspect_press_idx and not is_dragging:
		if inspect_press_idx < hand.size():
			inspect_press_t += delta
			if inspect_press_t >= 0.42:
				var cid := hand[inspect_press_idx]
				_open_card_inspector(cid, false)
				return
		else:
			inspect_press_idx = -1
			inspect_press_t = 0.0

	if inspect_card_id == "":
		return

	inspect_open_t = minf(1.0, inspect_open_t + delta * 4.2)

	# 1) 手机重力感应 / 陀螺仪优先
	var grav := Input.get_gravity()
	var gyro := Input.get_gyroscope()
	var target := Vector2.ZERO
	if grav.length_squared() > 0.25:
		target.x = clampf(grav.x / 5.5, -1.0, 1.0)
		target.y = clampf((grav.y + 6.5) / 5.5, -1.0, 1.0)
	elif gyro.length_squared() > 0.002:
		inspect_gyro_accum.x = clampf(inspect_gyro_accum.x + gyro.y * delta * 1.4, -1.0, 1.0)
		inspect_gyro_accum.y = clampf(inspect_gyro_accum.y + gyro.x * delta * 1.4, -1.0, 1.0)
		inspect_gyro_accum = inspect_gyro_accum.lerp(Vector2.ZERO, minf(1.0, delta * 1.5))
		target = inspect_gyro_accum
	else:
		# 2) 桌面端鼠标相对屏幕中心视差 + 呼吸微晃
		var rel := Vector2((hover_pos.x - VIEW_W * 0.5) / (VIEW_W * 0.42), (hover_pos.y - 560.0) / 360.0)
		var idle := Vector2(sin(global_time * 1.35) * 0.16, cos(global_time * 1.05) * 0.12)
		target = Vector2(clampf(rel.x * 0.85 + idle.x, -1.0, 1.0), clampf(rel.y * 0.78 + idle.y, -1.0, 1.0))

	inspect_tilt_target = target
	inspect_tilt = inspect_tilt.lerp(inspect_tilt_target, minf(1.0, delta * 9.0))

func _draw_card_inspector_overlay() -> void:
	var t := inspect_open_t
	var open_a := clampf(t * 1.4, 0.0, 1.0)
	var inv := 1.0 - t
	var open_scale := 1.0 - inv * inv * 0.22 + sin(t * PI) * 0.04

	# 暗金虚空背景
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.015, 0.013, 0.011, 0.88 * open_a), true)
	var center := Vector2(VIEW_W * 0.5, 540.0)
	var tilt := inspect_tilt

	# 背后微光星轨
	draw_circle(center + tilt * 10.0, 238.0 * open_scale, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.09 * open_a))
	draw_arc(center - tilt * 6.0, 214.0 * open_scale, global_time * 0.3, global_time * 0.3 + TAU * 0.72, 48, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.26 * open_a), 1.4)

	var card_w := 320.0
	var card_h := 478.0
	var local_rect := Rect2(-card_w * 0.5, -card_h * 0.5, card_w, card_h)
	var frame_rect := local_rect.grow_individual(18.0, 24.0, 18.0, 18.0)

	var title_str := ""
	var subtitle_str := ""
	var detail_str := ""
	var stat_str := ""
	var frame_path := "res://assets/ui/frame_unit.png"
	var ctype := CardData.CardType.UNIT
	var card_tex: Texture2D = null
	var data: Dictionary = {}

	if inspect_is_relic:
		data = CardData.RELICS[inspect_card_id]
		frame_path = "res://assets/ui/frame_relic.png"
		title_str = str(data["name"])
		subtitle_str = "上古法器 · " + str(data["short"])
		detail_str = _get_relic_hint(inspect_card_id)
		stat_str = "被动秘宝 · 永久生效"
	else:
		data = CardData.CARDS[inspect_card_id]
		ctype = int(data["type"])
		title_str = str(data["name"])
		detail_str = _get_card_hint(inspect_card_id)
		if ctype == CardData.CardType.UNIT:
			frame_path = "res://assets/ui/frame_unit.png"
			var tier_txt := "二阶融合神兽" if int(data.get("tier", 1)) >= 2 else "一阶守卫"
			subtitle_str = "%s · %s" % [tier_txt, str(data["short"])]
			stat_str = "灵气 %d  |  攻 %d  |  射程 %d  |  阻挡 %d" % [int(data["cost"]), int(data.get("atk", 0)), int(data.get("range", 0)), int(data.get("block", 1))]
		elif ctype == CardData.CardType.TRAP:
			frame_path = "res://assets/ui/frame_trap.png"
			subtitle_str = "暗牌陷阱 · " + str(data["short"])
			stat_str = "灵气 %d  |  盖放于下层暗牌区触发连锁" % int(data["cost"])
			card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % inspect_card_id)
		else:
			frame_path = "res://assets/ui/frame_spell.png"
			subtitle_str = "星象术法 · " + str(data["short"])
			stat_str = "灵气 %d  |  立即施放" % int(data["cost"])
			card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % inspect_card_id)

	var frame_tex := TarotRenderer.get_tex(frame_path)
	var skew_x := 1.0 - absf(tilt.x) * 0.065
	var skew_y := 1.0 - absf(tilt.y) * 0.045
	var rot := tilt.x * 0.055

	# Layer 1: 动态偏移剪影投影（随倾斜反向移动）
	var sh_center := center - tilt * 22.0 + Vector2(0.0, 24.0)
	draw_set_transform(sh_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, frame_rect, false, Color(0.0, 0.0, 0.0, 0.56 * open_a))
	else:
		draw_rect(local_rect, Color(0.0, 0.0, 0.0, 0.56 * open_a), true)

	# Layer 2: 3D 透视异形牌框 + 内嵌卡图
	var card_center := center + tilt * 8.0
	draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, frame_rect, false, Color(1.0, 1.0, 1.0, open_a))
	else:
		draw_rect(local_rect, Color(0.12, 0.10, 0.09, open_a), true)
		TarotRenderer.draw_brass_frame(self, local_rect, 3.0, CardData.COL_GOLD_BRIGHT, true)

	if not inspect_is_relic and card_tex != null:
		var art_off := tilt * 6.0
		var win_y := 0.155 if ctype == CardData.CardType.TRAP else 0.16
		var win_h := 0.545 if ctype == CardData.CardType.TRAP else 0.535
		var art_r := Rect2(local_rect.position.x + card_w * 0.135 + art_off.x, local_rect.position.y + card_h * win_y + art_off.y, card_w * 0.73, card_h * win_h)
		draw_texture_rect(card_tex, art_r, false, Color(1.0, 1.0, 1.0, open_a))
		var inner_rim := CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS_LIGHT
		draw_rect(art_r, Color(inner_rim.r, inner_rim.g, inner_rim.b, 0.80 * open_a), false, 2.2)

	# 卡面名牌丝带
	var name_y := local_rect.position.y + card_h * 0.80
	var ban_r := Rect2(local_rect.position.x + 28.0, name_y - 24.0, card_w - 56.0, 46.0)
	draw_rect(ban_r, Color(0.08, 0.06, 0.045, 0.90 * open_a), true)
	draw_line(ban_r.position, Vector2(ban_r.end.x, ban_r.position.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85 * open_a), 1.6)
	draw_line(Vector2(ban_r.position.x, ban_r.end.y), ban_r.end, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85 * open_a), 1.6)
	TarotRenderer.draw_text_outlined(self, font, Vector2(0.0, name_y), title_str, 30, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a), Color(0.03, 0.02, 0.01, 0.95 * open_a), 2.0)

	if not inspect_is_relic:
		var cost_c := local_rect.position + Vector2(40.0, 42.0)
		draw_circle(cost_c, 26.0, Color(0.14, 0.10, 0.06, open_a))
		draw_arc(cost_c, 26.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a), 3.0)
		_txt_center(cost_c, str(data["cost"]), 26, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a))

	# Layer 3: 破框前景层（独立高位移视差，营造裸眼 3D 浮雕溢出感）
	var fg_center := center + tilt * 26.0
	draw_set_transform(fg_center, rot * 1.15, Vector2(skew_x, skew_y) * open_scale)
	var bob := sin(global_time * 2.4) * 5.0
	if inspect_is_relic:
		var rc := Vector2(0.0, -56.0 + bob)
		draw_circle(rc, 94.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.18 * open_a))
		TarotRenderer.draw_relic_icon(self, rc, 92.0, data["symbol"], true)
	elif ctype == CardData.CardType.UNIT:
		var hc := Vector2(0.0, -46.0 + bob)
		draw_circle(hc, 118.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16 * open_a))
		TarotRenderer.draw_guardian(self, hc, inspect_card_id, int(data.get("tier", 1)), 0.0, 0.0, 268.0, 0.0, Vector2.ZERO)
	else:
		var ring_c := Vector2(0.0, -34.0 + bob * 0.5)
		var ring_col := CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_GOLD_BRIGHT
		draw_arc(ring_c, 92.0, global_time * 0.9, global_time * 0.9 + PI * 1.35, 32, Color(ring_col.r, ring_col.g, ring_col.b, 0.24 * open_a), 1.8)

	# Layer 4: 全息鎏金扫光带（随倾斜角实时掠过卡面）
	draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	var glint_pos := (tilt.x * 0.65 + tilt.y * 0.35) * 180.0
	var g_a := (0.14 + 0.12 * clampf(tilt.length(), 0.0, 1.0)) * open_a
	var p1 := Vector2(glint_pos - 46.0, -card_h * 0.44)
	var p2 := Vector2(glint_pos + 22.0, -card_h * 0.44)
	var p3 := Vector2(glint_pos - 58.0, card_h * 0.44)
	var p4 := Vector2(glint_pos - 126.0, card_h * 0.44)
	draw_colored_polygon(PackedVector2Array([p1, p2, p3, p4]), Color(1.0, 0.93, 0.72, g_a))

	# 重置变换并绘制底部典籍铭文栏
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var panel_r := Rect2(76.0, 822.0, VIEW_W - 152.0, 184.0)
	draw_rect(panel_r, Color(0.09, 0.075, 0.06, 0.92 * open_a), true)
	TarotRenderer.draw_brass_frame(self, panel_r, 1.8, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, open_a), false)
	_txt_center(Vector2(VIEW_W * 0.5, panel_r.position.y + 34.0), subtitle_str, 18, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a))
	_draw_engraved_divider(panel_r.position.x + 42.0, panel_r.end.x - 42.0, panel_r.position.y + 56.0, 0.52 * open_a, false)
	_txt_center(Vector2(VIEW_W * 0.5, panel_r.position.y + 84.0), stat_str, 15, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, open_a))
	_txt_center(Vector2(VIEW_W * 0.5, panel_r.position.y + 124.0), detail_str, 15, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, open_a))
	_txt_center(Vector2(VIEW_W * 0.5, panel_r.end.y - 22.0), "晃动手机或移动鼠标体验 3D 视差 · 点击任意处 / ESC 关闭", 13, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.72 * open_a))
