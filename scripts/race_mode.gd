class_name StarTrackRaceMode
extends RefCounted

## 《缄默牌桌》第二玩法：星轨竞速（皇室塔罗扑克 × 特色骑手 × 里程碑星门补牌）
## 商业级大画幅低文字视觉 + 扑克 2.5D 物理微倾退让 + 中场亮牌盖印 & 花色飞弹 & 星门飞牌演出。

const VIEW_W := 720.0
const VIEW_H := 1280.0

enum SubState { SETUP, RACING, FINISHED }

const RIDERS: Array[Dictionary] = [
	{
		"id": "falcon", "name": "蚀月猎鹰", "role": "先发领跑",
		"unit_art": "storm_eagle", "accent": CardData.COL_STORM, "emblem_suit": "diamond",
		"base_speed": 145, "max_hand": 4, "start_hand": 4,
		"trait_label": "短牌 +12%", "trait_val": 0.72,
		"short_bonus": 1.12, "suit_bonus": 1.0, "big_bonus": 1.0, "cp_extra_draw": 0,
	},
	{
		"id": "wolf", "name": "寒霜狼骑", "role": "花色策士",
		"unit_art": "wolf", "accent": CardData.COL_ICE, "emblem_suit": "spade",
		"base_speed": 118, "max_hand": 5, "start_hand": 5,
		"trait_label": "花色 +35%", "trait_val": 0.88,
		"short_bonus": 1.0, "suit_bonus": 1.35, "big_bonus": 1.08, "cp_extra_draw": 0,
	},
	{
		"id": "colossus", "name": "圣殿巨兽", "role": "厚积逆转",
		"unit_art": "colossus", "accent": CardData.COL_GOLD_BRIGHT, "emblem_suit": "club",
		"base_speed": 92, "max_hand": 6, "start_hand": 6,
		"trait_label": "大牌 ×1.45", "trait_val": 1.0,
		"short_bonus": 1.0, "suit_bonus": 1.0, "big_bonus": 1.45, "cp_extra_draw": 1,
	},
]

const DIST_OPTIONS: Array[int] = [1000, 1500, 2000]
const CP_OPTIONS: Array[int] = [250, 350, 500]
const AI_NAMES: Array[String] = ["苍穹星使", "暗影骑士", "炼金魔女"]
const AI_ARTS: Array[String] = ["prophet", "obsidian_seraph", "plague_hydra"]

const BTN_BACK := Rect2(34.0, 56.0, 96.0, 40.0)
const BTN_TOP_RIGHT := Rect2(586.0, 56.0, 100.0, 40.0)
const BTN_ARROW_L := Rect2(36.0, 354.0, 54.0, 74.0)
const BTN_ARROW_R := Rect2(630.0, 354.0, 54.0, 74.0)
const BTN_RULE_PILL := Rect2(118.0, 998.0, 484.0, 40.0)
const BTN_START_RACE := Rect2(168.0, 1066.0, 384.0, 68.0)
const BTN_MODAL_CLOSE := Rect2(226.0, 906.0, 268.0, 52.0)

const BTN_REST_DRAW := Rect2(48.0, 772.0, 296.0, 54.0)
const BTN_PLAY_CARDS := Rect2(376.0, 772.0, 296.0, 54.0)

const BTN_FINISH_AGAIN := Rect2(68.0, 990.0, 282.0, 58.0)
const BTN_FINISH_RULES := Rect2(370.0, 990.0, 282.0, 58.0)
const BTN_FINISH_HUB := Rect2(220.0, 1068.0, 280.0, 44.0)

var state: SubState = SubState.SETUP
var selected_rider_idx: int = 1
var dist_opt_idx: int = 1
var cp_opt_idx: int = 0
var four_player_mode: bool = true
var rule_suit_skills: bool = true
var rule_slipstream: bool = true
var rule_bomb_double: bool = true
var player_count: int = 4
var rules_modal_open: bool = false
var help_modal_open: bool = false

var total_distance: int = 1500
var checkpoint_step: int = 250
var round_num: int = 1
var deck: Array[Dictionary] = []
var racers: Array[Dictionary] = []
var selected_indices: Array[int] = []
var round_logs: Array[String] = []
var best_combo_name: String = "单张"
var best_combo_gain: int = 0
var banner_text: String = ""
var banner_timer: float = 0.0
var anim_t: float = 0.0
var hover_hand_i: int = -1

# 动态演出队列（中场亮牌火漆盖印 / 花色具象化飞弹 / 星门补牌飞卡）
var show_combo_fx: Dictionary = {}
var suit_bolts: Array[Dictionary] = []
var cp_fly_cards: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

func enter_setup() -> void:
	state = SubState.SETUP
	rules_modal_open = false
	help_modal_open = false
	selected_indices.clear()
	round_logs.clear()
	show_combo_fx.clear()
	suit_bolts.clear()
	cp_fly_cards.clear()
	banner_text = ""
	banner_timer = 0.0

func _build_52_deck() -> void:
	deck.clear()
	var suits: Array[String] = ["spade", "heart", "club", "diamond"]
	for s: String in suits:
		for r in range(1, 14):
			deck.append({"suit": s, "rank": r})
	for i in range(deck.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Dictionary = deck[i]
		deck[i] = deck[j]
		deck[j] = tmp

func _draw_poker_card() -> Dictionary:
	if deck.is_empty():
		_build_52_deck()
	return deck.pop_back()

func start_race() -> void:
	total_distance = DIST_OPTIONS[clampi(dist_opt_idx, 0, DIST_OPTIONS.size() - 1)]
	checkpoint_step = CP_OPTIONS[clampi(cp_opt_idx, 0, CP_OPTIONS.size() - 1)]
	round_num = 1
	selected_indices.clear()
	round_logs.clear()
	show_combo_fx.clear()
	suit_bolts.clear()
	cp_fly_cards.clear()
	best_combo_name = "蓄力起跑"
	best_combo_gain = 0
	_build_52_deck()
	racers.clear()

	var p_def: Dictionary = RIDERS[clampi(selected_rider_idx, 0, RIDERS.size() - 1)]
	racers.append(_make_racer("你 · %s" % str(p_def["name"]), p_def, true, str(p_def["unit_art"])))

	var use_four := four_player_mode if player_count != 2 else false
	var ai_count := 3 if use_four else 1
	for k in range(ai_count):
		var r_idx := (selected_rider_idx + k + 1) % RIDERS.size()
		var ai_def: Dictionary = RIDERS[r_idx]
		var ai_name := "%s (%s)" % [AI_NAMES[k % AI_NAMES.size()], str(ai_def["role"])]
		racers.append(_make_racer(ai_name, ai_def, false, AI_ARTS[k % AI_ARTS.size()]))

	for rc: Dictionary in racers:
		var start_n := int(rc["start_hand"])
		for _c in range(start_n):
			(rc["hand"] as Array).append(_draw_poker_card())
		_sort_hand(rc["hand"])
	state = SubState.RACING

func _make_racer(display_name: String, rider_def: Dictionary, is_player: bool, art_id: String) -> Dictionary:
	return {
		"name": display_name,
		"rider_id": str(rider_def["id"]),
		"role": str(rider_def["role"]),
		"art": art_id,
		"accent": rider_def["accent"],
		"is_player": is_player,
		"base_speed": int(rider_def["base_speed"]),
		"max_hand": int(rider_def["max_hand"]),
		"start_hand": int(rider_def["start_hand"]),
		"short_bonus": float(rider_def["short_bonus"]),
		"suit_bonus": float(rider_def["suit_bonus"]),
		"big_bonus": float(rider_def["big_bonus"]),
		"cp_extra_draw": int(rider_def["cp_extra_draw"]),
		"dist": 0.0,
		"display_dist": 0.0,
		"next_cp": checkpoint_step,
		"hand": [],
		"shield": false,
		"slow_penalty": 0,
		"boost_flame": 0.0,
		"last_play_text": "整装待发",
		"last_gain": 0,
	}

func _rank_value(rank: int) -> int:
	return 14 if rank == 1 else rank

func _sort_hand(h: Array) -> void:
	h.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := _rank_value(int(a["rank"]))
		var rb := _rank_value(int(b["rank"]))
		if ra != rb:
			return ra < rb
		return str(a["suit"]) < str(b["suit"])
	)

func evaluate_cards(cards: Array) -> Dictionary:
	if cards.is_empty():
		return {"valid": false, "name": "未选牌", "bonus_m": 0, "tier": 0, "main_suit": "", "shield": false, "bomb": false}
	var n := cards.size()
	var counts: Dictionary = {}
	var suit_counts: Dictionary = {}
	var vals: Array[int] = []
	for c_v in cards:
		var c: Dictionary = c_v
		var rv := _rank_value(int(c["rank"]))
		vals.append(rv)
		counts[rv] = int(counts.get(rv, 0)) + 1
		var s := str(c["suit"])
		suit_counts[s] = int(suit_counts.get(s, 0)) + 1
	vals.sort()

	var main_suit := "spade"
	var best_sc := -1
	for s in suit_counts.keys():
		if int(suit_counts[s]) > best_sc:
			best_sc = int(suit_counts[s])
			main_suit = str(s)

	var freq: Array[int] = []
	for k in counts.keys():
		freq.append(int(counts[k]))
	freq.sort()
	freq.reverse()

	var is_flush := (n == 5 and suit_counts.size() == 1)
	var is_straight := false
	if n == 5 and counts.size() == 5:
		if vals[4] - vals[0] == 4 or vals == [2, 3, 4, 5, 14]:
			is_straight = true

	var top_v := vals[vals.size() - 1]
	if is_straight and is_flush:
		return {"valid": true, "name": "同花顺", "bonus_m": 460, "tier": 2, "main_suit": main_suit, "shield": true, "bomb": true}
	if freq[0] == 4 and (n == 4 or n == 5):
		return {"valid": true, "name": "四条炸弹", "bonus_m": 385, "tier": 2, "main_suit": main_suit, "shield": true, "bomb": true}
	if n == 5 and freq == [3, 2]:
		return {"valid": true, "name": "葫芦", "bonus_m": 315, "tier": 2, "main_suit": main_suit, "shield": true, "bomb": false}
	if is_flush:
		return {"valid": true, "name": "同花", "bonus_m": 240, "tier": 2, "main_suit": main_suit, "shield": false, "bomb": false}
	if is_straight:
		return {"valid": true, "name": "顺子", "bonus_m": 255, "tier": 2, "main_suit": main_suit, "shield": false, "bomb": false}
	if n == 3 and freq[0] == 3:
		return {"valid": true, "name": "三条", "bonus_m": 195 + top_v * 2, "tier": 1, "main_suit": main_suit, "shield": false, "bomb": false}
	if n == 4 and freq == [2, 2]:
		return {"valid": true, "name": "两对", "bonus_m": 155 + top_v * 2, "tier": 1, "main_suit": main_suit, "shield": true, "bomb": false}
	if n == 2 and freq[0] == 2:
		return {"valid": true, "name": "对子", "bonus_m": 115 + top_v * 2, "tier": 0, "main_suit": main_suit, "shield": true, "bomb": false}
	if n == 1:
		return {"valid": true, "name": "单张 %s" % CardData.rank_label(int(cards[0]["rank"])), "bonus_m": 42 + top_v * 3, "tier": 0, "main_suit": main_suit, "shield": false, "bomb": false}
	return {"valid": false, "name": "非合法牌型", "bonus_m": 0, "tier": 0, "main_suit": main_suit, "shield": false, "bomb": false}

func _get_selected_cards() -> Array:
	if racers.is_empty():
		return []
	var h: Array = racers[0]["hand"]
	var out: Array = []
	for idx: int in selected_indices:
		if idx >= 0 and idx < h.size():
			out.append(h[idx])
	return out

func _lane_racer_pos(r_idx: int) -> Vector2:
	var r_cnt := maxi(1, racers.size())
	var lane_h := (548.0 - 68.0) / float(r_cnt)
	var ly := 122.0 + 50.0 + float(r_idx) * lane_h
	var cy := ly + lane_h * 0.56
	var ratio := clampf(float(racers[r_idx]["display_dist"]) / maxf(1.0, float(total_distance)), 0.0, 1.0)
	return Vector2(116.0 + ratio * (652.0 - 116.0), cy)

func _resolve_racer_turn(r_idx: int, played_cards: Array, is_rest: bool) -> String:
	var rc: Dictionary = racers[r_idx]
	var gain := float(rc["base_speed"])
	var combo_name := "蓄力摸牌"
	var suit_fx_txt := ""
	var h: Array = rc["hand"]

	if is_rest or played_cards.is_empty():
		gain *= 0.72
		for _d in range(2):
			if h.size() < int(rc["max_hand"]):
				h.append(_draw_poker_card())
		_sort_hand(h)
	else:
		var eval := evaluate_cards(played_cards)
		combo_name = str(eval["name"])
		var bonus := float(eval["bonus_m"])
		var tier := int(eval["tier"])
		if tier == 0:
			bonus *= float(rc["short_bonus"])
		elif tier >= 2:
			bonus *= float(rc["big_bonus"])
		if rule_bomb_double and bool(eval.get("bomb", false)):
			bonus *= 1.45
		if bool(eval.get("shield", false)):
			rc["shield"] = true

		if rule_suit_skills:
			var ms := str(eval.get("main_suit", ""))
			var sb := float(rc["suit_bonus"])
			match ms:
				"diamond":
					bonus *= (1.0 + 0.22 * sb)
					rc["boost_flame"] = 0.85
					suit_fx_txt = " ♦冲刺"
				"club":
					if h.size() < int(rc["max_hand"]):
						h.append(_draw_poker_card())
						_sort_hand(h)
					suit_fx_txt = " ♣快抽+1"
				"heart":
					rc["shield"] = true
					bonus += 24.0 * sb
					suit_fx_txt = " ♥圣盾"
				"spade":
					var target_i := _find_leader_excluding(r_idx)
					if target_i >= 0:
						var trc: Dictionary = racers[target_i]
						suit_bolts.append({
							"from": _lane_racer_pos(r_idx),
							"to": _lane_racer_pos(target_i),
							"col": Color("B57CFF"),
							"t": 0.48, "max_t": 0.48,
						})
						if bool(trc["shield"]):
							trc["shield"] = false
							suit_fx_txt = " ♠被盾挡"
						else:
							trc["slow_penalty"] = int(roundf(55.0 * sb))
							suit_fx_txt = " ♠绊马"
		gain += bonus

	var slow := int(rc["slow_penalty"])
	if slow > 0:
		gain = maxf(35.0, gain - float(slow))
		rc["slow_penalty"] = 0

	if rule_slipstream:
		var leader_d := _max_distance()
		if leader_d - float(rc["dist"]) >= 180.0:
			gain += 42.0
			rc["boost_flame"] = maxf(float(rc["boost_flame"]), 0.65)

	var final_gain := int(roundf(gain))
	rc["dist"] = float(rc["dist"]) + float(final_gain)
	rc["last_play_text"] = combo_name
	rc["last_gain"] = final_gain
	if bool(rc["is_player"]) and final_gain > best_combo_gain and not is_rest:
		best_combo_gain = final_gain
		best_combo_name = combo_name

	# 跨越里程碑星门检查点自动补新牌 + 抛出实体飞牌动画！
	var cp_drawn := 0
	while int(rc["next_cp"]) < total_distance and float(rc["dist"]) >= float(rc["next_cp"]):
		var crossed_m := int(rc["next_cp"])
		var draw_cnt := 1 + int(rc["cp_extra_draw"])
		for di in range(draw_cnt):
			if h.size() < int(rc["max_hand"]):
				h.append(_draw_poker_card())
				cp_drawn += 1
				if bool(rc["is_player"]):
					var gate_x := 116.0 + (float(crossed_m) / float(total_distance)) * (652.0 - 116.0)
					cp_fly_cards.append({
						"from": Vector2(gate_x, 185.0),
						"to": Vector2(VIEW_W * 0.5 + float(di) * 56.0, 995.0),
						"t": 0.0, "dur": 0.56 + float(di) * 0.10,
					})
		rc["next_cp"] = crossed_m + checkpoint_step
	if cp_drawn > 0:
		_sort_hand(h)

	var cp_txt := (" · 过点补%d牌!" % cp_drawn) if cp_drawn > 0 else ""
	return "%s: %s%s +%dm%s" % [str(rc["name"]), combo_name, suit_fx_txt, final_gain, cp_txt]

func _find_leader_excluding(skip_idx: int) -> int:
	var best_i := -1
	var best_d := -1.0
	for i in range(racers.size()):
		if i == skip_idx:
			continue
		if float(racers[i]["dist"]) > best_d:
			best_d = float(racers[i]["dist"])
			best_i = i
	return best_i

func _max_distance() -> float:
	var m := 0.0
	for rc: Dictionary in racers:
		m = maxf(m, float(rc["dist"]))
	return m

func _ai_pick_cards(hand_arr: Array) -> Array:
	if hand_arr.is_empty():
		return []
	var by_rank: Dictionary = {}
	for c_v in hand_arr:
		var c: Dictionary = c_v
		var rv := _rank_value(int(c["rank"]))
		if not by_rank.has(rv):
			by_rank[rv] = []
		(by_rank[rv] as Array).append(c)
	var best_group: Array = []
	for k in by_rank.keys():
		var g: Array = by_rank[k]
		if g.size() > best_group.size():
			best_group = g
	if best_group.size() >= 2:
		return best_group.slice(0, mini(4, best_group.size()))
	return [hand_arr[hand_arr.size() - 1]]

func play_player_turn(is_rest: bool, sfx_node: Node = null) -> bool:
	if state != SubState.RACING or racers.is_empty():
		return false
	var p_cards: Array = []
	if not is_rest:
		p_cards = _get_selected_cards()
		var ev := evaluate_cards(p_cards)
		if not bool(ev.get("valid", false)):
			banner_text = "请选择合法扑克牌型，或点左侧蓄力摸牌"
			banner_timer = 2.0
			if sfx_node != null and sfx_node.has_method("play_deny"):
				sfx_node.play_deny()
			return false
		# 触发中场华丽亮牌火漆盖印演出
		show_combo_fx = {
			"cards": p_cards.duplicate(true),
			"name": str(ev["name"]),
			"tier": int(ev["tier"]),
			"suit": str(ev["main_suit"]),
			"t": 0.78, "max_t": 0.78,
		}
		var ph: Array = racers[0]["hand"]
		var sorted_sel := selected_indices.duplicate()
		sorted_sel.sort()
		sorted_sel.reverse()
		for idx: int in sorted_sel:
			if idx >= 0 and idx < ph.size():
				ph.remove_at(idx)
	selected_indices.clear()
	round_logs.clear()

	var p_log := _resolve_racer_turn(0, p_cards, is_rest)
	round_logs.append(p_log)
	banner_text = p_log
	banner_timer = 2.4

	for i in range(1, racers.size()):
		var ai_h: Array = racers[i]["hand"]
		var do_rest := (ai_h.size() <= 1 and float(racers[i]["dist"]) < float(total_distance) * 0.78)
		var ai_pick: Array = []
		if not do_rest:
			ai_pick = _ai_pick_cards(ai_h)
			for c_used in ai_pick:
				ai_h.erase(c_used)
		round_logs.append(_resolve_racer_turn(i, ai_pick, do_rest))

	# 每轮保底摸 1 张维持流畅节奏
	for rc: Dictionary in racers:
		var rh: Array = rc["hand"]
		if rh.size() < int(rc["max_hand"]):
			rh.append(_draw_poker_card())
			_sort_hand(rh)

	if sfx_node != null:
		if not is_rest and p_cards.size() >= 2 and sfx_node.has_method("play_chain"):
			sfx_node.play_chain(mini(4, p_cards.size()))
		elif sfx_node.has_method("play_card_deal"):
			sfx_node.play_card_deal(round_num % 6)

	var someone_finished := false
	for rc: Dictionary in racers:
		if float(rc["dist"]) >= float(total_distance):
			someone_finished = true
			break
	if someone_finished:
		state = SubState.FINISHED
		if sfx_node != null and sfx_node.has_method("play_fusion"):
			sfx_node.play_fusion()
	else:
		round_num += 1
	return true

func update(delta: float) -> void:
	anim_t += delta
	if banner_timer > 0.0:
		banner_timer = maxf(0.0, banner_timer - delta)
	for rc: Dictionary in racers:
		rc["display_dist"] = lerpf(float(rc["display_dist"]), float(rc["dist"]), minf(1.0, delta * 6.5))
		rc["boost_flame"] = maxf(0.0, float(rc.get("boost_flame", 0.0)) - delta)
	if not show_combo_fx.is_empty():
		show_combo_fx["t"] = float(show_combo_fx["t"]) - delta
		if float(show_combo_fx["t"]) <= 0.0:
			show_combo_fx.clear()
	for i in range(suit_bolts.size() - 1, -1, -1):
		suit_bolts[i]["t"] = float(suit_bolts[i]["t"]) - delta
		if float(suit_bolts[i]["t"]) <= 0.0:
			suit_bolts.remove_at(i)
	for i in range(cp_fly_cards.size() - 1, -1, -1):
		cp_fly_cards[i]["t"] = float(cp_fly_cards[i]["t"]) + delta
		if float(cp_fly_cards[i]["t"]) >= float(cp_fly_cards[i]["dur"]):
			cp_fly_cards.remove_at(i)

# ── 布局与输入处理 ───────────────────────────────────────────────────────────
func _rider_badge_center(idx: int) -> Vector2:
	return Vector2(VIEW_W * 0.5 + (float(idx) - 1.0) * 148.0, 922.0)

func _seg_rect(row_y: float, idx: int, count: int) -> Rect2:
	var total_w := 312.0
	var gap := 8.0
	var sw := (total_w - gap * float(count - 1)) / float(count)
	return Rect2(316.0 + float(idx) * (sw + gap), row_y, sw, 40.0)

func _toggle_rect(row_y: float) -> Rect2:
	return Rect2(544.0, row_y + 4.0, 84.0, 34.0)

func _hand_card_rect(idx: int, total: int) -> Rect2:
	var cw := 136.0
	var ch := 198.0
	var step := minf(114.0, (VIEW_W - 160.0) / maxf(1.0, float(maxi(1, total - 1)))) if total > 1 else 0.0
	var span := step * float(maxi(0, total - 1)) + cw
	var sx := (VIEW_W - span) * 0.5
	var x := sx + float(idx) * step
	# 邻牌自动向两侧温柔推开退让
	if hover_hand_i >= 0 and idx != hover_hand_i:
		x += signf(float(idx - hover_hand_i)) * 22.0
	var mid := float(maxi(0, total - 1)) * 0.5
	var arch := absf(float(idx) - mid) * 7.5
	var is_sel := selected_indices.has(idx)
	var is_hov := (idx == hover_hand_i)
	var y := 922.0 + (0.0 if (is_sel or is_hov) else arch) - (36.0 if is_sel else (18.0 if is_hov else 0.0))
	return Rect2(x, y, cw, ch)

func _shifted_rect(r: Rect2, lift: float) -> Rect2:
	return Rect2(r.position.x, r.position.y + lift, r.size.x, r.size.y)

func handle_click(pos: Vector2, sfx_node: Node = null, top_safe_lift: float = 0.0) -> String:
	if rules_modal_open:
		var modal_r := Rect2(56.0, 268.0, 608.0, 718.0)
		if BTN_MODAL_CLOSE.has_point(pos) or not modal_r.has_point(pos):
			rules_modal_open = false
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		for i in range(3):
			if _seg_rect(376.0, i, 3).has_point(pos):
				dist_opt_idx = i
				if sfx_node != null and sfx_node.has_method("play_ui_click"):
					sfx_node.play_ui_click()
				return ""
			if _seg_rect(444.0, i, 3).has_point(pos):
				cp_opt_idx = i
				if sfx_node != null and sfx_node.has_method("play_ui_click"):
					sfx_node.play_ui_click()
				return ""
		for i in range(2):
			if _seg_rect(512.0, i, 2).has_point(pos):
				four_player_mode = (i == 1)
				player_count = 4 if four_player_mode else 2
				if sfx_node != null and sfx_node.has_method("play_ui_click"):
					sfx_node.play_ui_click()
				return ""
		if _toggle_rect(608.0).has_point(pos):
			rule_suit_skills = not rule_suit_skills
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if _toggle_rect(692.0).has_point(pos):
			rule_slipstream = not rule_slipstream
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if _toggle_rect(776.0).has_point(pos):
			rule_bomb_double = not rule_bomb_double
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		return ""

	if help_modal_open:
		help_modal_open = false
		if sfx_node != null and sfx_node.has_method("play_ui_click"):
			sfx_node.play_ui_click()
		return ""

	if _shifted_rect(BTN_BACK, top_safe_lift).has_point(pos):
		if sfx_node != null and sfx_node.has_method("play_ui_click"):
			sfx_node.play_ui_click()
		return "back_hub"

	if state == SubState.SETUP:
		if _shifted_rect(BTN_TOP_RIGHT, top_safe_lift).has_point(pos) or BTN_RULE_PILL.has_point(pos):
			rules_modal_open = true
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_ARROW_L.has_point(pos):
			selected_rider_idx = (selected_rider_idx + RIDERS.size() - 1) % RIDERS.size()
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(selected_rider_idx)
			return ""
		if BTN_ARROW_R.has_point(pos):
			selected_rider_idx = (selected_rider_idx + 1) % RIDERS.size()
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(selected_rider_idx)
			return ""
		for i in range(RIDERS.size()):
			if pos.distance_to(_rider_badge_center(i)) <= 46.0:
				selected_rider_idx = i
				if sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(i)
				return ""
		if BTN_START_RACE.has_point(pos):
			rules_modal_open = false
			help_modal_open = false
			start_race()
			if sfx_node != null and sfx_node.has_method("play_page_turn"):
				sfx_node.play_page_turn(1)
			return ""
		return ""

	if state == SubState.RACING:
		if _shifted_rect(BTN_TOP_RIGHT, top_safe_lift).has_point(pos):
			help_modal_open = true
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_REST_DRAW.has_point(pos):
			play_player_turn(true, sfx_node)
			return ""
		if BTN_PLAY_CARDS.has_point(pos):
			play_player_turn(false, sfx_node)
			return ""
		var ph: Array = racers[0]["hand"] if not racers.is_empty() else []
		for i in range(ph.size() - 1, -1, -1):
			if _hand_card_rect(i, ph.size()).has_point(pos):
				if selected_indices.has(i):
					selected_indices.erase(i)
				elif selected_indices.size() < 5:
					selected_indices.append(i)
				if sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(i % 6)
				return ""
		return ""

	if state == SubState.FINISHED:
		if BTN_FINISH_AGAIN.has_point(pos):
			start_race()
			if sfx_node != null and sfx_node.has_method("play_page_turn"):
				sfx_node.play_page_turn(1)
			return ""
		if BTN_FINISH_RULES.has_point(pos):
			enter_setup()
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_FINISH_HUB.has_point(pos):
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return "back_hub"
	return ""

# ── 商业级大画幅渲染与动态演出 ────────────────────────────────────────────────
func draw(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted = null, top_safe_lift: float = 0.0) -> void:
	var bg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg != null:
		ci.draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(1.08, 1.03, 0.96, 1.0))
	ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.015, 0.22 if state == SubState.SETUP else 0.34), true)
	if vfx_node != null and vfx_node.has_method("draw_background_fx"):
		vfx_node.draw_background_fx(ci, VIEW_W, VIEW_H, anim_t, 5)

	TarotRenderer.draw_ornate_button(ci, _shifted_rect(BTN_BACK, top_safe_lift), font, "返回", 15, "slate", true)
	if state == SubState.SETUP:
		TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 76.0 + top_safe_lift), "星 轨 竞 速", 28, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 2.0)
		TarotRenderer.draw_ornate_button(ci, _shifted_rect(BTN_TOP_RIGHT, top_safe_lift), font, "赛规", 15, "gold" if rules_modal_open else "slate", true)
		_draw_setup(ci, font, hover_pos)
	elif state == SubState.RACING:
		TarotRenderer.draw_sleek_pill(ci, Rect2(168.0, 58.0 + top_safe_lift, 384.0, 36.0), Color(0.08, 0.06, 0.042, 0.90), CardData.COL_GOLD_FX, 1.0)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 76.0 + top_safe_lift), "第 %d 轮  ·  %dm  ·  每 %dm 补牌" % [round_num, total_distance, checkpoint_step], 14, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		TarotRenderer.draw_ornate_button(ci, _shifted_rect(BTN_TOP_RIGHT, top_safe_lift), font, "花色 ?", 14, "gold" if help_modal_open else "slate", true)
		_draw_racing(ci, font, hover_pos)
	else:
		TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 76.0 + top_safe_lift), "星 轨 竞 速", 26, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 2.0)
		_draw_finished(ci, font, hover_pos)

	if rules_modal_open:
		_draw_rules_modal(ci, font, hover_pos)
	elif help_modal_open:
		_draw_help_modal(ci, font)

func _draw_stat_bar(ci: CanvasItem, font: Font, y: float, label: String, ratio: float, val_txt: String, col: Color) -> void:
	var bar_x := 178.0
	var bar_w := 316.0
	var bar_h := 11.0
	TarotRenderer.draw_text_outlined(ci, font, Vector2(130.0, y), label, 15, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
	var track := Rect2(bar_x, y - bar_h * 0.5, bar_w, bar_h)
	ci.draw_rect(track, Color(0.09, 0.072, 0.052, 0.92), true)
	ci.draw_rect(track, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.50), false, 1.0)
	var fill_w := clampf(ratio, 0.05, 1.0) * (bar_w - 4.0)
	ci.draw_rect(Rect2(bar_x + 2.0, y - bar_h * 0.5 + 2.0, fill_w, bar_h - 4.0), col, true)
	ci.draw_rect(Rect2(bar_x + 2.0, y - bar_h * 0.5 + 2.0, fill_w, 2.5), Color(1.0, 0.98, 0.88, 0.45), true)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(562.0, y), val_txt, 15, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)

func _draw_setup(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	var rd: Dictionary = RIDERS[selected_rider_idx]
	var ac: Color = rd["accent"]
	var stage_c := Vector2(VIEW_W * 0.5, 386.0)

	for hi in range(5):
		var hr := 252.0 - float(hi) * 36.0
		var ha := 0.04 + float(hi) * 0.028
		ci.draw_circle(stage_c, hr, Color(lerpf(ac.r, 1.0, 0.45), lerpf(ac.g, 0.88, 0.45), lerpf(ac.b, 0.62, 0.45), ha))
	ci.draw_arc(stage_c, 224.0, anim_t * 0.25, anim_t * 0.25 + TAU * 0.78, 56, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.38), 1.7)
	ci.draw_arc(stage_c, 198.0, -anim_t * 0.32, -anim_t * 0.32 + TAU * 0.62, 48, Color(ac.r, ac.g, ac.b, 0.50), 2.0)
	var bg_sym := CardData.suit_symbol(str(rd.get("emblem_suit", "spade")))
	TarotRenderer.draw_text_outlined(ci, font, stage_c + Vector2(0.0, 8.0), bg_sym, 220, Color(ac.r, ac.g, ac.b, 0.09), Color(0, 0, 0, 0.0), 0.0)

	var tex := TarotRenderer.get_tex("res://assets/units/%s.png" % str(rd["unit_art"]))
	if tex != null:
		var aspect := float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
		var hh := 482.0
		var ww := hh * aspect
		var bob := sin(anim_t * 1.9) * 6.0
		ci.draw_texture_rect(tex, Rect2(stage_c.x - ww * 0.5, stage_c.y - hh * 0.51 + bob, ww, hh), false)

	for gi in range(8):
		var fy := 536.0 + float(gi) * 14.0
		ci.draw_rect(Rect2(0.0, fy, VIEW_W, 24.0), Color(0.025, 0.018, 0.014, 0.06 + float(gi) * 0.075), true)
	ci.draw_rect(Rect2(0.0, 634.0, VIEW_W, 646.0), Color(0.025, 0.018, 0.014, 0.56), true)

	for side in [-1, 1]:
		var ar: Rect2 = BTN_ARROW_L if side < 0 else BTN_ARROW_R
		var hov := ar.has_point(hover_pos)
		TarotRenderer.draw_sleek_pill(ci, ar, Color(0.11, 0.082, 0.055, 0.78 if hov else 0.50), CardData.COL_GOLD_BRIGHT if hov else CardData.COL_BRASS, 1.0)
		TarotRenderer.draw_text_outlined(ci, font, ar.get_center(), "‹" if side < 0 else "›", 34, CardData.COL_GOLD_BRIGHT if hov else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.6)

	var role_r := Rect2(VIEW_W * 0.5 - 66.0, 622.0, 132.0, 26.0)
	TarotRenderer.draw_sleek_pill(ci, role_r, Color(0.07, 0.052, 0.04, 0.90), ac, 1.0)
	TarotRenderer.draw_text_outlined(ci, font, role_r.get_center(), str(rd["role"]), 14, ac, Color(0.03, 0.02, 0.01, 0.95), 1.3)

	TarotRenderer.draw_gradient_ribbon(ci, Rect2(146.0, 658.0, 428.0, 42.0), Color(0.08, 0.06, 0.044, 0.88), CardData.COL_GOLD_FX, 1.0)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 679.0), str(rd["name"]), 28, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 2.0)

	_draw_stat_bar(ci, font, 738.0, "基 速", clampf(float(rd["base_speed"]) / 160.0, 0.2, 1.0), "%dm/轮" % int(rd["base_speed"]), ac)
	_draw_stat_bar(ci, font, 778.0, "手 牌", clampf(float(rd["max_hand"]) / 6.0, 0.2, 1.0), "上限 %d 张" % int(rd["max_hand"]), CardData.COL_GOLD_FX)
	_draw_stat_bar(ci, font, 818.0, "专 精", float(rd.get("trait_val", 0.8)), str(rd.get("trait_label", "")), CardData.COL_GOLD_BRIGHT)

	for i in range(RIDERS.size()):
		var r_i: Dictionary = RIDERS[i]
		var bc := _rider_badge_center(i)
		var is_sel := (i == selected_rider_idx)
		var is_h := hover_pos.distance_to(bc) <= 44.0
		var rad := 38.0 if is_sel else (34.0 if is_h else 31.0)
		var r_ac: Color = r_i["accent"]
		if is_sel:
			ci.draw_circle(bc, rad + 10.0, Color(r_ac.r, r_ac.g, r_ac.b, 0.20))
			ci.draw_arc(bc, rad + 6.0, anim_t * 0.8, anim_t * 0.8 + TAU * 0.8, 32, CardData.COL_GOLD_BRIGHT, 1.8)
		ci.draw_circle(bc, rad, Color(0.09, 0.07, 0.05, 0.96))
		var t_i := TarotRenderer.get_tex("res://assets/units/%s.png" % str(r_i["unit_art"]))
		if t_i != null:
			# 圆形肖像等比头部聚焦裁切，绝不溢出圆章外！
			var c_pts := PackedVector2Array()
			var c_uvs := PackedVector2Array()
			var c_cols := PackedColorArray()
			var col_mod := Color.WHITE if is_sel else Color(0.75, 0.72, 0.68, 0.90)
			for k in range(20):
				var a := float(k) * TAU / 20.0
				c_pts.append(bc + Vector2(cos(a), sin(a)) * (rad - 2.0))
				c_uvs.append(Vector2(0.5 + cos(a) * 0.34, 0.26 + sin(a) * 0.22))
				c_cols.append(col_mod)
			ci.draw_polygon(c_pts, c_cols, c_uvs, t_i)
		ci.draw_arc(bc, rad, 0.0, TAU, 32, CardData.COL_GOLD_BRIGHT if is_sel else Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65), 2.8 if is_sel else 1.5)
		TarotRenderer.draw_text_outlined(ci, font, bc + Vector2(0.0, rad + 16.0), str(r_i["name"]), 13, CardData.COL_GOLD_BRIGHT if is_sel else CardData.COL_IVORY, Color(0.03, 0.02, 0.01, 0.95), 1.3)

	var rule_hov := BTN_RULE_PILL.has_point(hover_pos)
	TarotRenderer.draw_sleek_pill(ci, BTN_RULE_PILL, Color(0.11, 0.084, 0.056, 0.92 if rule_hov else 0.80), CardData.COL_GOLD_BRIGHT if rule_hov else CardData.COL_BRASS, 1.0)
	var mode_tag := "4人混战" if four_player_mode else "1v1 单挑"
	var skill_tag := "花色异能" if rule_suit_skills else "纯牌型"
	var summary := "%dm  ·  每%dm补牌  ·  %s  ·  %s  ›" % [DIST_OPTIONS[dist_opt_idx], CP_OPTIONS[cp_opt_idx], mode_tag, skill_tag]
	TarotRenderer.draw_text_outlined(ci, font, BTN_RULE_PILL.get_center(), summary, 14, CardData.COL_GOLD_BRIGHT if rule_hov else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)

	TarotRenderer.draw_ornate_button(ci, BTN_START_RACE, font, "鸣 钟 开 赛", 24, "crimson", true, 0.55 + 0.35 * sin(anim_t * 3.8))

func _draw_rules_modal(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.01, 0.008, 0.006, 0.78), true)
	var mr := Rect2(56.0, 268.0, 608.0, 718.0)
	TarotRenderer.draw_ornate_panel(ci, mr, Color(0.145, 0.108, 0.072, 0.98), Color(0.048, 0.036, 0.026, 0.99), CardData.COL_GOLD_BRIGHT, true)
	TarotRenderer.draw_wax_seal(ci, Vector2(VIEW_W * 0.5, mr.position.y), 14.0)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 322.0), "赛 局 规 则", 26, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.8)

	var seg_rows: Array[Dictionary] = [
		{"y": 376.0, "lbl": "赛程里程", "opts": ["1000m", "1500m", "2000m"], "sel": dist_opt_idx},
		{"y": 444.0, "lbl": "补牌间隔", "opts": ["250m", "350m", "500m"], "sel": cp_opt_idx},
		{"y": 512.0, "lbl": "赛局人数", "opts": ["1v1 单挑", "4人混战"], "sel": 1 if four_player_mode else 0},
	]
	for sr: Dictionary in seg_rows:
		var ry := float(sr["y"])
		TarotRenderer.draw_text_outlined(ci, font, Vector2(180.0, ry + 20.0), str(sr["lbl"]), 16, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		var opts: Array = sr["opts"]
		var sel_i := int(sr["sel"])
		for oi in range(opts.size()):
			var r := _seg_rect(ry, oi, opts.size())
			var active := (oi == sel_i)
			var hov := r.has_point(hover_pos)
			TarotRenderer.draw_sleek_pill(ci, r, Color(0.24, 0.16, 0.07, 0.96) if active else Color(0.08, 0.062, 0.045, 0.88), CardData.COL_GOLD_BRIGHT if (active or hov) else CardData.COL_BRASS, 1.0)
			TarotRenderer.draw_text_outlined(ci, font, r.get_center(), str(opts[oi]), 14, CardData.COL_GOLD_BRIGHT if active else CardData.COL_IVORY, Color(0.03, 0.02, 0.01, 0.95), 1.3)

	ci.draw_line(Vector2(96.0, 578.0), Vector2(VIEW_W - 96.0, 578.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.45), 1.2)

	var tog_rows: Array[Dictionary] = [
		{"y": 608.0, "t": "四花色异能", "s": "♠绊马  ♥护盾  ♣快抽  ♦冲刺", "on": rule_suit_skills},
		{"y": 692.0, "t": "尾流追赶", "s": "落后头马 180m+ 自动获得追击助推", "on": rule_slipstream},
		{"y": 776.0, "t": "炸弹加倍", "s": "打出四条炸弹或同花顺推进翻倍", "on": rule_bomb_double},
	]
	for tr: Dictionary in tog_rows:
		var ty := float(tr["y"])
		var is_on := bool(tr["on"])
		TarotRenderer.draw_text_outlined(ci, font, Vector2(270.0, ty + 14.0), str(tr["t"]), 17, CardData.COL_GOLD_BRIGHT if is_on else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(270.0, ty + 38.0), str(tr["s"]), 12, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.2)
		var sw := _toggle_rect(ty)
		TarotRenderer.draw_sleek_pill(ci, sw, Color(0.28, 0.18, 0.075, 0.98) if is_on else Color(0.09, 0.075, 0.06, 0.92), CardData.COL_GOLD_BRIGHT if is_on else CardData.COL_BRASS, 1.0)
		var knob_x := sw.end.x - 18.0 if is_on else sw.position.x + 18.0
		ci.draw_circle(Vector2(knob_x, sw.get_center().y), 12.0, CardData.COL_GOLD_BRIGHT if is_on else CardData.COL_BRASS_LIGHT)

	TarotRenderer.draw_ornate_button(ci, BTN_MODAL_CLOSE, font, "确 认 规 则", 18, "gold", true)

func _draw_help_modal(ci: CanvasItem, font: Font) -> void:
	ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.01, 0.008, 0.006, 0.76), true)
	var hr := Rect2(84.0, 380.0, VIEW_W - 168.0, 446.0)
	TarotRenderer.draw_ornate_panel(ci, hr, Color(0.145, 0.108, 0.072, 0.98), Color(0.048, 0.036, 0.026, 0.99), CardData.COL_GOLD_BRIGHT, true)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 426.0), "花 色 异 能 速 查", 22, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.6)
	var items: Array[Array] = [
		["♠ 黑 桃", "绊马减速", "令头名对手下轮推进 -55m", CardData.COL_GOLD_BRIGHT],
		["♥ 红 桃", "净速护盾", "展开护盾，抵挡一次黑桃绊马", Color("FF7C74")],
		["♣ 梅 花", "快抽补牌", "出牌后立即额外摸 1 张新牌", CardData.COL_GOLD_BRIGHT],
		["♦ 方 块", "冲刺爆发", "本轮牌型推进额外 +22%", Color("FF7C74")],
	]
	for idx in range(items.size()):
		var it: Array = items[idx]
		var iy := 488.0 + float(idx) * 74.0
		var col: Color = it[3]
		TarotRenderer.draw_sleek_pill(ci, Rect2(120.0, iy - 22.0, 128.0, 38.0), Color(0.08, 0.06, 0.045, 0.92), col, 1.0)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(184.0, iy - 3.0), str(it[0]), 16, col, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(422.0, iy - 12.0), str(it[1]), 16, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(422.0, iy + 12.0), str(it[2]), 13, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.2)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 796.0), "点击任意位置关闭", 13, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.2)

func _draw_racing(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	var track_box := Rect2(28.0, 122.0, VIEW_W - 56.0, 548.0)
	TarotRenderer.draw_ornate_panel(ci, track_box, Color(0.125, 0.095, 0.065, 0.96), Color(0.038, 0.030, 0.022, 0.98), CardData.COL_GOLD_FX, true)

	var lane_left := 116.0
	var lane_right := 652.0
	var lane_span := lane_right - lane_left

	var cp_m := checkpoint_step
	while cp_m < total_distance:
		var cx := lane_left + (float(cp_m) / float(total_distance)) * lane_span
		ci.draw_line(Vector2(cx, track_box.position.y + 42.0), Vector2(cx, track_box.end.y - 18.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.30), 1.6)
		TarotRenderer.draw_diamond(ci, Vector2(cx, track_box.position.y + 34.0), 5.5, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(cx, track_box.position.y + 18.0), "%dm" % cp_m, 12, CardData.COL_GOLD_FX, Color(0.03, 0.02, 0.01, 0.95), 1.2)
		cp_m += checkpoint_step
	ci.draw_line(Vector2(lane_right, track_box.position.y + 38.0), Vector2(lane_right, track_box.end.y - 16.0), CardData.COL_WAX_LIGHT, 3.6)
	ci.draw_line(Vector2(lane_right + 4.5, track_box.position.y + 38.0), Vector2(lane_right + 4.5, track_box.end.y - 16.0), CardData.COL_GOLD_BRIGHT, 1.8)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(lane_right, track_box.position.y + 18.0), "终 点", 12, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.95), 1.2)

	var r_cnt := racers.size()
	var lane_h := (track_box.size.y - 68.0) / float(maxi(1, r_cnt))
	for i in range(r_cnt):
		var rc: Dictionary = racers[i]
		var ly := track_box.position.y + 50.0 + float(i) * lane_h
		var cy := ly + lane_h * 0.56
		var lane_r := Rect2(44.0, ly + 6.0, VIEW_W - 88.0, lane_h - 12.0)
		var is_p := bool(rc["is_player"])
		var ac: Color = rc["accent"]
		ci.draw_rect(lane_r, Color(0.18, 0.13, 0.075, 0.44) if is_p else Color(0.055, 0.045, 0.036, 0.46), true)
		ci.draw_rect(lane_r, Color(ac.r, ac.g, ac.b, 0.58 if is_p else 0.22), false, 1.6 if is_p else 1.0)
		ci.draw_line(Vector2(lane_left, cy), Vector2(lane_right, cy), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.38), 2.4)

		var ratio := clampf(float(rc["display_dist"]) / maxf(1.0, float(total_distance)), 0.0, 1.0)
		var rx := lane_left + ratio * lane_span
		var flame_t := float(rc.get("boost_flame", 0.0))
		if ratio > 0.01:
			ci.draw_line(Vector2(lane_left, cy), Vector2(rx, cy), Color(1.0, 0.56, 0.18, 0.42) if flame_t > 0.05 else Color(ac.r, ac.g, ac.b, 0.24), 15.0 if flame_t > 0.05 else 11.0)
			ci.draw_line(Vector2(lane_left, cy), Vector2(rx, cy), CardData.COL_GOLD_BRIGHT if flame_t > 0.05 else Color(ac.r, ac.g, ac.b, 0.88), 5.6 if flame_t > 0.05 else 4.6)

		TarotRenderer.draw_text_outlined(ci, font, Vector2(80.0, cy - 22.0), "你" if is_p else "AI %d" % i, 15, CardData.COL_GOLD_BRIGHT if is_p else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(80.0, cy + 4.0), "%dm" % int(roundf(float(rc["dist"]))), 15, ac, Color(0.03, 0.02, 0.01, 0.95), 1.3)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(80.0, cy + 26.0), "♠ %d" % (rc["hand"] as Array).size(), 12, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.2)

		var bob := sin(anim_t * 5.0 + float(i) * 1.4) * 2.2
		var p_c := Vector2(rx, cy + bob)
		ci.draw_circle(p_c, 28.0, Color(0.08, 0.06, 0.045, 0.96))
		var tex := TarotRenderer.get_tex("res://assets/units/%s.png" % str(rc["art"]))
		if tex != null:
			# 圆形肖像无拉伸头部裁切，绝不戳出圆形头像框！
			var m_pts := PackedVector2Array()
			var m_uvs := PackedVector2Array()
			var m_cols := PackedColorArray()
			for k in range(18):
				var a := float(k) * TAU / 18.0
				m_pts.append(p_c + Vector2(cos(a), sin(a)) * 26.0)
				m_uvs.append(Vector2(0.5 + cos(a) * 0.34, 0.25 + sin(a) * 0.22))
				m_cols.append(Color.WHITE)
			ci.draw_polygon(m_pts, m_cols, m_uvs, tex)
		ci.draw_arc(p_c, 28.0, 0.0, TAU, 30, CardData.COL_GOLD_BRIGHT if is_p else ac, 2.8 if is_p else 2.0)
		if bool(rc["shield"]):
			ci.draw_arc(p_c, 33.5, anim_t * 1.6, anim_t * 1.6 + TAU * 0.85, 26, CardData.COL_ICE, 2.4)
		if int(rc["slow_penalty"]) > 0:
			TarotRenderer.draw_diamond(ci, p_c + Vector2(32.0, 0.0), 6.0, CardData.COL_WAX_LIGHT)

		if str(rc["last_play_text"]) != "":
			var lbl := "%s  +%dm" % [str(rc["last_play_text"]), int(rc["last_gain"])] if int(rc["last_gain"]) > 0 else str(rc["last_play_text"])
			var lx := clampf(rx, 206.0, 578.0)
			var tag_r := Rect2(lx - 74.0, ly + 10.0, 148.0, 22.0)
			TarotRenderer.draw_sleek_pill(ci, tag_r, Color(0.09, 0.065, 0.042, 0.90) if is_p else Color(0.05, 0.04, 0.032, 0.84), CardData.COL_GOLD_FX if is_p else Color(ac.r, ac.g, ac.b, 0.45), 1.0)
			TarotRenderer.draw_text_outlined(ci, font, tag_r.get_center(), lbl, 12, CardData.COL_GOLD_BRIGHT if is_p else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.2)

	# 花色绊马闪电飞弹动画
	for sb: Dictionary in suit_bolts:
		var u := 1.0 - clampf(float(sb["t"]) / maxf(0.01, float(sb["max_t"])), 0.0, 1.0)
		var fp: Vector2 = sb["from"]
		var tp: Vector2 = sb["to"]
		var cur := fp.lerp(tp, u)
		ci.draw_line(fp, cur, Color(0.75, 0.45, 1.0, 0.72 * (1.0 - u)), 4.0)
		ci.draw_circle(cur, 9.0, Color(0.92, 0.72, 1.0, 0.92))

	# 跨越里程碑星门飞出新扑克卡入库动画
	for fc: Dictionary in cp_fly_cards:
		var u := clampf(float(fc["t"]) / maxf(0.01, float(fc["dur"])), 0.0, 1.0)
		var e := 1.0 - pow(1.0 - u, 2.5)
		var fp: Vector2 = fc["from"]
		var tp: Vector2 = fc["to"]
		var mid := (fp + tp) * 0.5 + Vector2(-70.0, -90.0)
		var cur := fp.lerp(mid, e).lerp(mid.lerp(tp, e), e)
		var sc := lerpf(0.35, 0.75, sin(u * PI) * 0.5 + 0.5)
		TarotRenderer.draw_card_back(ci, Rect2(cur.x - 36.0 * sc, cur.y - 54.0 * sc, 72.0 * sc, 108.0 * sc), 0.85)

	# 中场亮牌火漆盖印演出
	if not show_combo_fx.is_empty():
		var rem := float(show_combo_fx["t"])
		var max_t := float(show_combo_fx["max_t"])
		var prog := 1.0 - clampf(rem / max_t, 0.0, 1.0)
		var alpha := clampf(minf(prog / 0.14, (1.0 - prog) / 0.28), 0.0, 1.0)
		var stamp_c := Vector2(VIEW_W * 0.5, 405.0)
		var stamp_sc := lerpf(1.45, 1.0, clampf(prog / 0.18, 0.0, 1.0))
		var sr := Rect2(stamp_c.x - 142.0 * stamp_sc, stamp_c.y - 32.0 * stamp_sc, 284.0 * stamp_sc, 64.0 * stamp_sc)
		TarotRenderer.draw_sleek_pill(ci, sr, Color(0.22, 0.08, 0.05, 0.92), CardData.COL_GOLD_BRIGHT, alpha)
		TarotRenderer.draw_text_outlined(ci, font, stamp_c, "✦  %s  ✦" % str(show_combo_fx["name"]), int(26.0 * stamp_sc), Color(1.0, 0.92, 0.58, alpha), Color(0.04, 0.015, 0.01, 0.96 * alpha), 2.2)

	var sel_cards := _get_selected_cards()
	var ev := evaluate_cards(sel_cards)
	var valid_play := bool(ev.get("valid", false))
	var preview_txt := "轻触下方扑克牌组合出击"
	if not sel_cards.is_empty():
		if valid_play:
			var p_base := int(racers[0]["base_speed"])
			var est := p_base + int(ev["bonus_m"])
			var s_sym := CardData.suit_symbol(str(ev["main_suit"]))
			preview_txt = "【%s】 %s · 预计 +%dm" % [str(ev["name"]), s_sym, est]
		else:
			preview_txt = "未成牌型 · 可出单张 / 对子 / 顺子 / 同花 / 炸弹"
	elif banner_timer > 0.0 and banner_text != "":
		preview_txt = banner_text

	var prev_r := Rect2(48.0, 700.0, VIEW_W - 96.0, 46.0)
	TarotRenderer.draw_sleek_pill(ci, prev_r, Color(0.18, 0.11, 0.045, 0.95) if valid_play else Color(0.085, 0.065, 0.046, 0.90), CardData.COL_GOLD_BRIGHT if valid_play else CardData.COL_BRASS, 1.0)
	TarotRenderer.draw_text_outlined(ci, font, prev_r.get_center(), preview_txt, 16, CardData.COL_GOLD_BRIGHT if valid_play else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.5)

	TarotRenderer.draw_ornate_button(ci, BTN_REST_DRAW, font, "蓄力 · 摸 2 牌", 18, "slate", true)
	TarotRenderer.draw_ornate_button(ci, BTN_PLAY_CARDS, font, "策马出牌 (%d)" % sel_cards.size() if valid_play else "选 择 牌 型", 19, "crimson" if valid_play else "slate", valid_play, 0.65 if valid_play else 0.0)

	# 皇室塔罗典藏扑克手牌（带悬停邻牌退让 + 2.5D 光标微倾流光）
	var ph: Array = racers[0]["hand"] if not racers.is_empty() else []
	hover_hand_i = -1
	for hi in range(ph.size() - 1, -1, -1):
		if _hand_card_rect(hi, ph.size()).has_point(hover_pos):
			hover_hand_i = hi
			break
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 864.0), "手牌 %d / %d  ·  下个补牌点 %dm" % [ph.size(), int(racers[0]["max_hand"]), int(racers[0]["next_cp"])], 14, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.3)
	for i in range(ph.size()):
		if i == hover_hand_i:
			continue
		var c: Dictionary = ph[i]
		var cr := _hand_card_rect(i, ph.size())
		_render_poker_card(ci, font, cr, str(c["suit"]), int(c["rank"]), selected_indices.has(i), false, hover_pos)
	if hover_hand_i >= 0 and hover_hand_i < ph.size():
		var hc: Dictionary = ph[hover_hand_i]
		var hcr := _hand_card_rect(hover_hand_i, ph.size())
		_render_poker_card(ci, font, hcr, str(hc["suit"]), int(hc["rank"]), selected_indices.has(hover_hand_i), true, hover_pos)

func _render_poker_card(ci: CanvasItem, font: Font, rect: Rect2, suit: String, rank: int, selected: bool, hovered: bool, hover_pos: Vector2) -> void:
	var is_red := CardData.is_red_suit(suit)
	var sym := CardData.suit_symbol(suit)
	var rlbl := CardData.rank_label(rank)
	var is_royal := (rank == 1 or rank >= 11)
	var top_c := Color(0.26, 0.10, 0.095, 0.99) if is_red else Color(0.16, 0.135, 0.10, 0.99)
	var bot_c := Color(0.10, 0.038, 0.040, 0.99) if is_red else Color(0.058, 0.048, 0.038, 0.99)
	var rim := CardData.COL_GOLD_BRIGHT if (selected or hovered) else (Color("D85A52") if is_red else CardData.COL_BRASS_LIGHT)
	if selected:
		ci.draw_rect(rect.grow(5.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.30), false, 4.5)
	TarotRenderer.draw_ornate_panel(ci, rect, top_c, bot_c, rim, true)
	# 哥特内拱暗纹压花框
	var inner := rect.grow(-10.0)
	ci.draw_rect(inner, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.24), false, 1.0)
	var fg := Color("FF847C") if is_red else CardData.COL_GOLD_BRIGHT
	# 左上 + 右下经典双头对称点数花色
	TarotRenderer.draw_text_outlined(ci, font, rect.position + Vector2(23.0, 25.0), rlbl, 24, fg, Color(0.03, 0.02, 0.01, 0.96), 1.6)
	TarotRenderer.draw_text_outlined(ci, font, rect.position + Vector2(23.0, 49.0), sym, 19, fg, Color(0.03, 0.02, 0.01, 0.96), 1.4)
	TarotRenderer.draw_text_outlined(ci, font, rect.end - Vector2(22.0, 46.0), sym, 16, Color(fg.r, fg.g, fg.b, 0.72), Color(0.03, 0.02, 0.01, 0.92), 1.2)
	TarotRenderer.draw_text_outlined(ci, font, rect.end - Vector2(22.0, 24.0), rlbl, 19, Color(fg.r, fg.g, fg.b, 0.78), Color(0.03, 0.02, 0.01, 0.92), 1.3)

	# 中央皇室塔罗星盘纹章
	var cc := rect.get_center() + Vector2(0.0, -2.0)
	ci.draw_circle(cc, 38.0, Color(fg.r, fg.g, fg.b, 0.12))
	ci.draw_arc(cc, 38.0, 0.0, TAU, 32, Color(rim.r, rim.g, rim.b, 0.62), 1.6)
	ci.draw_arc(cc, 31.0, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.35), 1.0)
	if is_royal:
		# A / J / Q / K 皇室星芒外冠
		for k in range(8):
			var ka := float(k) * TAU / 8.0
			ci.draw_line(cc + Vector2(cos(ka), sin(ka)) * 32.0, cc + Vector2(cos(ka), sin(ka)) * 43.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.45), 1.4)
		TarotRenderer.draw_icon_star(ci, cc + Vector2(0.0, -39.0), 5.5, CardData.COL_GOLD_BRIGHT)
	TarotRenderer.draw_text_outlined(ci, font, cc, sym, 48, fg, Color(0.03, 0.02, 0.01, 0.96), 2.0)

	# 底部精致异能铭牌胶囊
	var stag := "绊马" if suit == "spade" else ("护盾" if suit == "heart" else ("快抽" if suit == "club" else "冲刺"))
	var pill_r := Rect2(cc.x - 26.0, rect.end.y - 31.0, 52.0, 18.0)
	TarotRenderer.draw_sleek_pill(ci, pill_r, Color(0.06, 0.045, 0.035, 0.88), Color(rim.r, rim.g, rim.b, 0.55), 1.0)
	TarotRenderer.draw_text_outlined(ci, font, pill_r.get_center(), stag, 11, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.1)

	if hovered or selected:
		var tilt := Vector2(clampf((hover_pos.x - cc.x) / 68.0, -1.0, 1.0), 0.0) if hovered else Vector2.ZERO
		TarotRenderer.draw_card_holo_foil(ci, rect, tilt, anim_t, is_royal, true, 1.0)

func _draw_finished(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	var ranked := racers.duplicate()
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["dist"]) > float(b["dist"])
	)
	var player_won := not ranked.is_empty() and bool(ranked[0]["is_player"])
	var champ: Dictionary = ranked[0] if not ranked.is_empty() else {}

	var stage_c := Vector2(VIEW_W * 0.5, 310.0)
	for hi in range(5):
		var hr := 184.0 - float(hi) * 26.0
		ci.draw_circle(stage_c, hr, Color(1.0, 0.86, 0.56, 0.045 + float(hi) * 0.032))
	ci.draw_arc(stage_c, 162.0, anim_t * 0.4, anim_t * 0.4 + TAU * 0.82, 48, CardData.COL_GOLD_BRIGHT, 2.2)
	var c_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % str(champ.get("art", "wolf")))
	if c_tex != null:
		var asp := float(c_tex.get_width()) / maxf(1.0, float(c_tex.get_height()))
		var hh := 310.0
		var ww := hh * asp
		ci.draw_texture_rect(c_tex, Rect2(stage_c.x - ww * 0.5, stage_c.y - hh * 0.50 + sin(anim_t * 2.0) * 4.0, ww, hh), false)

	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 492.0), "星 轨 夺 冠" if player_won else "惜 败 终 点", 34, CardData.COL_GOLD_BRIGHT if player_won else CardData.COL_WAX_LIGHT, Color(0.04, 0.02, 0.01, 0.96), 2.2)
	TarotRenderer.draw_sleek_pill(ci, Rect2(164.0, 526.0, 392.0, 32.0), Color(0.09, 0.065, 0.042, 0.90), CardData.COL_GOLD_FX, 1.0)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 542.0), "%d 轮完赛  ·  最佳【%s】+%dm" % [round_num, best_combo_name, best_combo_gain], 14, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)

	var board := Rect2(48.0, 582.0, VIEW_W - 96.0, 374.0)
	TarotRenderer.draw_ornate_panel(ci, board, Color(0.125, 0.092, 0.062, 0.96), Color(0.044, 0.033, 0.024, 0.98), CardData.COL_BRASS_LIGHT, false)
	var medals: Array[String] = ["I", "II", "III", "IV"]
	for i in range(ranked.size()):
		var rc: Dictionary = ranked[i]
		var ry := 612.0 + float(i) * 86.0
		var is_p := bool(rc["is_player"])
		var rac: Color = CardData.COL_GOLD_BRIGHT if i == 0 else rc["accent"]
		var row_r := Rect2(70.0, ry, VIEW_W - 140.0, 70.0)
		ci.draw_rect(row_r, Color(0.20, 0.145, 0.08, 0.45) if is_p else Color(0.06, 0.048, 0.038, 0.45), true)
		ci.draw_rect(row_r, Color(rac.r, rac.g, rac.b, 0.65 if is_p else 0.28), false, 1.4)
		var mc := Vector2(106.0, ry + 35.0)
		ci.draw_circle(mc, 18.0, Color(0.12, 0.088, 0.055, 0.96))
		ci.draw_arc(mc, 18.0, 0.0, TAU, 24, rac, 2.0)
		TarotRenderer.draw_text_outlined(ci, font, mc, medals[mini(i, 3)], 15, rac, Color(0.03, 0.02, 0.01, 0.95), 1.3)
		var n_str := str(rc["name"])
		var n_w := font.get_string_size(n_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		TarotRenderer.draw_text_outlined(ci, font, Vector2(148.0 + n_w * 0.5, ry + 23.0), n_str, 16, CardData.COL_GOLD_BRIGHT if is_p else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.4)
		var bar_r := Rect2(148.0, ry + 42.0, 376.0, 10.0)
		ci.draw_rect(bar_r, Color(0.07, 0.055, 0.04, 0.92), true)
		var fill_ratio := clampf(float(rc["dist"]) / maxf(1.0, float(total_distance)), 0.05, 1.0)
		ci.draw_rect(Rect2(bar_r.position.x + 1.0, bar_r.position.y + 1.0, (bar_r.size.x - 2.0) * fill_ratio, bar_r.size.y - 2.0), rac, true)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(586.0, ry + 36.0), "%dm" % int(roundf(float(rc["dist"]))), 18, rac, Color(0.03, 0.02, 0.01, 0.95), 1.5)

	TarotRenderer.draw_ornate_button(ci, BTN_FINISH_AGAIN, font, "再来一局", 19, "crimson", true, 0.55 if BTN_FINISH_AGAIN.has_point(hover_pos) else 0.25)
	TarotRenderer.draw_ornate_button(ci, BTN_FINISH_RULES, font, "更换骑手", 18, "gold", true)
	TarotRenderer.draw_ornate_button(ci, BTN_FINISH_HUB, font, "返回钟楼圣殿", 15, "slate", true)
