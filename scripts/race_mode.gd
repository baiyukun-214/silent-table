class_name StarTrackRaceMode
extends RefCounted

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

## 《缄默牌桌》星轨飞升（高标准哥特塔罗美术对齐版）
## - 竖屏实时三轮田忌赛马 × 1~13 数字牌型 × 6 大塔罗秘仪油画混搭竞速
## - 全套接入正式精绘塔罗卡框、法术油画、黄铜法器圆章、青石红蜡石碑与专属天穹星轨原画

const VIEW_W := 720.0
const VIEW_H := 1280.0
const TRACK_DIST := 720.0
const CHECKPOINTS: Array[float] = [180.0, 360.0, 540.0]
const CP_DRAW_COUNT := 3
const START_HAND_COUNT := 8
const TOTAL_ROUNDS := 3
const PICK_DURATION := 12.0
const PIXELS_PER_METER := 26.0
const RANK_POINTS: Array[int] = [5, 3, 2, 1]
const ROMAN_NUMS: Array[String] = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]

# 1~13 普通星轨牌专属哥特塔罗圆镜插画与古典星名（一牌一图，绝无光板纯数字牌，且与 6 张鎏金秘仪道具卡完全区隔）
const RANK_TAROT_ART: Array[String] = [
	"",
	"res://assets/cards/weapon_fang.png",
	"res://assets/cards/time_snare.png",
	"res://assets/cards/spike_trap.png",
	"res://assets/cards/weapon_halberd.png",
	"res://assets/cards/eclipse_mirror.png",
	"res://assets/cards/weapon_prism.png",
	"res://assets/cards/weapon_lens.png",
	"res://assets/cards/weapon_hammer.png",
	"res://assets/cards/trap_echo.png",
	"res://assets/cards/mirror_curse.png",
	"res://assets/cards/chalice_doom.png",
	"res://assets/cards/soul_harvest.png",
	"res://assets/cards/blood_altar.png",
]
const RANK_TAROT_NAMES: Array[String] = [
	"", "霜牙", "时漏", "荆阵", "圣戟", "蚀镜", "星棱", "天镜", "圣锤", "古钟", "影镜", "圣爵", "魂火", "古坛"
]

enum SubState { LOBBY, MOUNT_PICK, RACING, ROUND_RESULT, FINAL_RESULT }
const BTN_LOBBY_START := Rect2(130.0, 960.0, 460.0, 100.0)

# 三档田忌赛马座驾（接入专属满画幅塔罗油画立绘 + 90度正俯视飞行精灵）
const MOUNTS: Array[Dictionary] = [
	{
		"id": "upper", "tier": "上品", "name": "天穹龙鹰", "short": "上品龙鹰",
		"art": "res://assets/race/mount_upper_card.png",
		"fly_sprite": "res://assets/race/mount_upper_fly.png",
		"card_base": "res://assets/ui/card_base_t2.png",
		"base_speed": 17.2, "max_hand": 10,
		"accent": CardData.COL_GOLD_BRIGHT,
		"desc": "极速巡航 · 手牌上限 10",
	},
	{
		"id": "middle", "tier": "中品", "name": "星界幻鹿", "short": "中品幻鹿",
		"art": "res://assets/race/mount_mid_card.png",
		"fly_sprite": "res://assets/race/mount_mid_fly.png",
		"card_base": "res://assets/ui/frame_unit.png",
		"base_speed": 16.3, "max_hand": 9,
		"accent": CardData.COL_STORM,
		"desc": "均衡稳健 · 手牌上限 9",
	},
	{
		"id": "lower", "tier": "下品", "name": "灰烬霜狼", "short": "下品霜狼",
		"art": "res://assets/race/mount_lower_card.png",
		"fly_sprite": "res://assets/race/mount_lower_fly.png",
		"card_base": "res://assets/ui/card_base_t1.png",
		"base_speed": 15.4, "max_hand": 8,
		"accent": CardData.COL_IVORY_LIGHT,
		"desc": "蓄势避锋 · 手牌上限 8",
	},
]

# 6 种《缄默牌桌》秘仪道具牌（一对一绑定赛马专属哥特油画原画 + 专属黄铜圆章图标）
const ITEMS: Dictionary = {
	"elixir": {
		"id": "elixir", "name": "星辉灵药", "tag": "药", "vtag": "灵\n药",
		"short": "自身获得 3.2 秒额外高速推进",
		"card_art": "res://assets/race/item_elixir.png",
		"relic_icon": "res://assets/race/icon_elixir.png",
		"color": CardData.COL_GOLD_BRIGHT,
	},
	"shackle": {
		"id": "shackle", "name": "锁链封印", "tag": "锁", "vtag": "锁\n链",
		"short": "使当前最快的对手短暂减速 2.8 秒",
		"card_art": "res://assets/race/item_shackle.png",
		"relic_icon": "res://assets/race/icon_shackle.png",
		"color": CardData.COL_WAX_LIGHT,
	},
	"thunder": {
		"id": "thunder", "name": "天罚雷云", "tag": "雷", "vtag": "天\n雷",
		"short": "召唤雷云使其他所有对手短暂减速",
		"card_art": "res://assets/race/item_thunder.png",
		"relic_icon": "res://assets/race/icon_thunder.png",
		"color": Color(0.66, 0.88, 1.0, 1.0),
	},
	"aegis": {
		"id": "aegis", "name": "圣殿秘盾", "tag": "盾", "vtag": "秘\n盾",
		"short": "获得一层抵挡减速效果的秘仪护盾",
		"card_art": "res://assets/race/item_aegis.png",
		"relic_icon": "res://assets/race/icon_aegis.png",
		"color": Color(0.56, 0.96, 0.76, 1.0),
	},
	"tome": {
		"id": "tome", "name": "秘典抽牌", "tag": "典", "vtag": "秘\n典",
		"short": "立刻额外抽取 2 张星轨牌（上限内）",
		"card_art": "res://assets/race/item_tome.png",
		"relic_icon": "res://assets/race/icon_tome.png",
		"color": Color(0.86, 0.74, 1.0, 1.0),
	},
	"star_blessing": {
		"id": "star_blessing", "name": "命运星佑", "tag": "佑", "vtag": "星\n佑",
		"short": "4.5 秒内出牌冲刺 +35%，过门必得道具",
		"card_art": "res://assets/race/item_blessing.png",
		"relic_icon": "res://assets/race/icon_blessing.png",
		"color": Color(1.0, 0.80, 0.38, 1.0),
	},
}
const ITEM_KEYS: Array[String] = ["elixir", "shackle", "thunder", "aegis", "tome", "star_blessing"]
const EMOTE_LIST: Array[String] = ["稳操胜券", "天雷伺候", "借道先行", "大牌在手"]

const AI_PROFILES: Array[Dictionary] = [
	{"name": "苍穹星使", "art": "res://assets/race/avatar_envoy.png", "level": 18, "accent": CardData.COL_STORM},
	{"name": "蚀日裁判", "art": "res://assets/race/avatar_judge.png", "level": 32, "accent": CardData.COL_WAX_LIGHT},
	{"name": "炼金魔女", "art": "res://assets/race/avatar_witch.png", "level": 24, "accent": Color(0.52, 0.90, 0.62, 1.0)},
]

# 按钮布局（主按钮采用绯红/青铜雕花金属板，辅助功能采用精致圆形黄铜图标徽章）
const BTN_BACK := Rect2(28.0, 52.0, 56.0, 56.0)
const BTN_EMOTE := Rect2(22.0, 1176.0, 54.0, 54.0)
const BTN_GUIDE := Rect2(86.0, 1176.0, 54.0, 54.0)
const BTN_PLAY := Rect2(204.0, 1172.0, 286.0, 62.0)
const BTN_HINT := Rect2(502.0, 1176.0, 52.0, 52.0)
const BTN_CLEAR_SEL := Rect2(560.0, 1176.0, 52.0, 52.0)
const BTN_NEXT_ROUND := Rect2(186.0, 1088.0, 348.0, 64.0)
const BTN_FINAL_AGAIN := Rect2(72.0, 1114.0, 276.0, 60.0)
const BTN_FINAL_HUB := Rect2(372.0, 1114.0, 276.0, 60.0)
const GUIDE_TABLET_RECT := Rect2(22.0, 112.0, 676.0, 1046.0)
const BTN_GUIDE_CLOSE := Rect2(236.0, 956.0, 248.0, 52.0)
const BTN_GUIDE_TAB_COMBO := Rect2(124.0, 314.0, 228.0, 48.0)
const BTN_GUIDE_TAB_ITEM := Rect2(368.0, 314.0, 228.0, 48.0)

var state: SubState = SubState.LOBBY
var lobby_omen_idx: int = 2
var round_idx: int = 0
var pick_timer: float = PICK_DURATION
var race_elapsed: float = 0.0
var round_result_timer: float = 0.0
var anim_t: float = 0.0
var scroll_dist: float = 0.0

var racers: Array[Dictionary] = []
var deck: Array[Dictionary] = []
var selected_indices: Array[int] = []
var hover_hand_i: int = -1
var guide_open: bool = false
var guide_tab: int = 0
var emote_drawer_open: bool = false

var fx_bolts: Array[Dictionary] = []
var fx_bursts: Array[Dictionary] = []
var fx_toasts: Array[Dictionary] = []
var fx_played_cards: Array[Dictionary] = []
var fx_particles: Array[Dictionary] = []
var fx_floaters: Array[Dictionary] = []
var fx_sonic_cones: Array[Dictionary] = []
var fx_spells: Array[Dictionary] = []
var fx_confetti: Array[Dictionary] = []
var fx_btn_ripples: Array[Dictionary] = []
var stardust_motes: Array[Dictionary] = []
var sky_clouds: Array[Dictionary] = []
var wind_streaks: Array[Dictionary] = []
var warning_overflow_t: float = 0.0
var fx_gate_flash: float = 0.0
var cam_shake_t: float = 0.0
var cam_shake_amp: float = 0.0
var boost_vignette: float = 0.0
var play_btn_pulse: float = 0.0
var state_enter_t: float = 0.0
var transition_flash: float = 0.0
var launch_banner_t: float = 0.0
var finish_celebrate_t: float = 0.0
var finish_celebrate_rank: int = 1
var screen_flash_t: float = 0.0
var screen_flash_col: Color = CardData.COL_GOLD_BRIGHT
var mount_lock_t: float = 0.0
var mount_lock_idx: int = -1
var _prev_player_rank: int = 4
var _final_sprint_notified: bool = false
var final_sprint_alpha: float = 0.0
var overtake_banner_t: float = 0.0
var _btn_pulse: Dictionary = {}
var _card_uid_seq: int = 1
var _hand_anim: Dictionary = {}
var _swipe_active: bool = false
var _swipe_select_mode: bool = true
var _swipe_visited: Dictionary = {}
var _last_tap_uid: int = -1
var _last_tap_t: float = -10.0
var _hint_cursor: int = 0
var chest_opened: bool = false
var chest_open_t: float = 0.0
var chest_burst_done: bool = false
var chest_open_slot: int = -1
var career_stats: Dictionary = {"matches": 0, "wins": 0, "best_time": 0.0}
var pending_record: Dictionary = {}
var last_combo_banner: Dictionary = {}
var rng := RandomNumberGenerator.new()

# 竞速模式字体缓存：严格基于项目内置打包字体（禁止 SystemFont 多层嵌套，避免 Android/iOS 真机文字丢失）
const RACE_BUNDLED_FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"
var _font_ui: Font = null
var _font_display: Font = null

func _ensure_fonts(fallback_font: Font) -> void:
	if _font_ui != null and _font_display != null:
		return
	var base_font: Font = fallback_font
	if base_font == null and ResourceLoader.exists(RACE_BUNDLED_FONT_PATH):
		base_font = load(RACE_BUNDLED_FONT_PATH) as Font
	if base_font == null:
		base_font = ThemeDB.fallback_font
	# UI 正文直接复用打包 FontFile，与主界面共享字形图集，真机零丢失且小字最锐利
	_font_ui = base_font
	# 标题/牌面数字基于同一打包 FontFile 做单层微粗变体，不依赖任何系统字体
	var disp_var := FontVariation.new()
	disp_var.base_font = base_font
	disp_var.variation_embolden = 0.14
	disp_var.spacing_glyph = 1
	_font_display = disp_var if not disp_var.get_rids().is_empty() else base_font

func _init() -> void:
	rng.randomize()
	_init_stardust()

func _init_stardust() -> void:
	stardust_motes.clear()
	for _i in range(36):
		stardust_motes.append({
			"x": rng.randf_range(74.0, VIEW_W - 24.0),
			"y": rng.randf_range(0.0, 870.0),
			"spd": rng.randf_range(0.75, 1.95),
			"r": rng.randf_range(1.4, 3.0),
			"phase": rng.randf() * TAU,
		})
	sky_clouds.clear()
	for ci in range(14):
		var layer := ci % 3
		var spd := 0.58 if layer == 0 else (1.05 if layer == 1 else 1.72)
		var is_edge := (ci % 2 == 0)
		var cx := rng.randf_range(18.0, 180.0) if (is_edge and ci % 4 == 0) else (rng.randf_range(VIEW_W - 180.0, VIEW_W - 18.0) if is_edge else rng.randf_range(110.0, VIEW_W - 110.0))
		sky_clouds.append({
			"x": cx,
			"y": rng.randf_range(-120.0, 920.0),
			"rx": rng.randf_range(68.0, 138.0) * (0.85 + float(layer) * 0.22),
			"ry": rng.randf_range(34.0, 68.0) * (0.85 + float(layer) * 0.22),
			"spd": spd,
			"alpha": 0.08 + float(layer) * 0.045,
			"warm": (ci % 5 == 0),
		})
	wind_streaks.clear()
	for wi in range(28):
		var on_edge := (wi < 12)
		var wx := rng.randf_range(14.0, 108.0) if (on_edge and wi % 2 == 0) else (rng.randf_range(VIEW_W - 108.0, VIEW_W - 14.0) if on_edge else rng.randf_range(118.0, VIEW_W - 118.0))
		wind_streaks.append({
			"x": wx,
			"y": rng.randf_range(-80.0, 880.0),
			"len": rng.randf_range(26.0, 74.0),
			"spd": rng.randf_range(1.4, 2.9),
			"edge": on_edge,
			"gold": (wi % 3 == 0),
		})

func enter_setup() -> void:
	state = SubState.LOBBY
	state_enter_t = 0.0
	guide_open = false
	emote_drawer_open = false

func _start_new_match() -> void:
	round_idx = 0
	guide_open = false
	guide_tab = 0
	emote_drawer_open = false
	fx_bolts.clear()
	fx_bursts.clear()
	fx_toasts.clear()
	fx_played_cards.clear()
	fx_particles.clear()
	fx_floaters.clear()
	fx_sonic_cones.clear()
	fx_spells.clear()
	fx_confetti.clear()
	fx_btn_ripples.clear()
	_btn_pulse.clear()
	_hand_anim.clear()
	_swipe_active = false
	_swipe_visited.clear()
	_last_tap_uid = -1
	_hint_cursor = 0
	chest_opened = false
	chest_open_t = 0.0
	chest_burst_done = false
	chest_open_slot = -1
	pending_record.clear()
	fx_gate_flash = 0.0
	cam_shake_t = 0.0
	boost_vignette = 0.0
	play_btn_pulse = 0.0
	state_enter_t = 0.0
	transition_flash = 1.0
	launch_banner_t = 0.0
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	mount_lock_t = 0.0
	mount_lock_idx = -1
	last_combo_banner.clear()
	racers.clear()

	racers.append(_create_racer(0, "执牌人", "res://assets/race/avatar_player.png", 23, true, CardData.COL_GOLD_BRIGHT))
	for i in range(AI_PROFILES.size()):
		var p: Dictionary = AI_PROFILES[i]
		racers.append(_create_racer(i + 1, str(p["name"]), str(p["art"]), int(p["level"]), false, p["accent"]))

	_begin_mount_pick()

func _create_racer(idx: int, nm: String, art: String, lv: int, is_player: bool, accent: Color) -> Dictionary:
	return {
		"idx": idx,
		"name": nm,
		"art": art,
		"level": lv,
		"is_player": is_player,
		"accent": accent,
		"used_mounts": [],
		"mount_idx": -1,
		"picked": false,
		"ai_pick_delay": 0.0,
		"round_mounts": [-1, -1, -1],
		"round_times": [0.0, 0.0, 0.0],
		"round_ranks": [0, 0, 0],
		"round_pts": [0, 0, 0],
		"total_pts": 0,
		"total_time": 0.0,
		"hand": [],
		"max_hand": 9,
		"base_speed": 16.0,
		"speed": 16.0,
		"dist": 0.0,
		"finish_time": 0.0,
		"finished": false,
		"next_cp_idx": 0,
		"boost_speed": 0.0,
		"boost_t": 0.0,
		"elixir_t": 0.0,
		"slow_t": 0.0,
		"slow_amt": 0.0,
		"shield": 0,
		"blessing_t": 0.0,
		"ai_cd": 1.6,
		"emote": "",
		"emote_t": 0.0,
		"play_tag": "",
		"play_tag_t": 0.0,
		"play_tag_col": CardData.COL_GOLD_BRIGHT,
		"lane_x": 180.0 + float(idx) * 120.0,
		"last_played_count": 0,
		"last_played_t": 0.0,
		"surge_y": 0.0,
		"surge_vel": 0.0,
		"hit_shake": 0.0,
		"sway_phase": rng.randf() * TAU,
		"trail_acc": 0.0,
		"afterimages": [],
	}

func _build_number_deck() -> void:
	deck.clear()
	for r in range(1, 14):
		for _copy_i in range(4):
			var is_item := rng.randf() < 0.36
			var item_id := ITEM_KEYS[rng.randi_range(0, ITEM_KEYS.size() - 1)] if is_item else ""
			_card_uid_seq += 1
			deck.append({"rank": r, "item": item_id, "uid": _card_uid_seq})
	for i in range(deck.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Dictionary = deck[i]
		deck[i] = deck[j]
		deck[j] = tmp

func _draw_one_card(force_item: bool = false) -> Dictionary:
	if deck.is_empty():
		_build_number_deck()
	var card: Dictionary = deck.pop_back()
	if not card.has("uid"):
		_card_uid_seq += 1
		card["uid"] = _card_uid_seq
	if force_item and str(card.get("item", "")) == "":
		card["item"] = ITEM_KEYS[rng.randi_range(0, ITEM_KEYS.size() - 1)]
	return card

func _sort_hand(h: Array) -> void:
	for c: Dictionary in h:
		if not c.has("uid"):
			_card_uid_seq += 1
			c["uid"] = _card_uid_seq
	h.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := int(a["rank"])
		var rb := int(b["rank"])
		if ra != rb:
			return ra < rb
		var ia := 0 if str(a.get("item", "")) != "" else 1
		var ib := 0 if str(b.get("item", "")) != "" else 1
		return ia < ib
	)

func _sort_hand_keep_selection(r: Dictionary) -> void:
	var h: Array = r["hand"]
	var is_p := bool(r["is_player"])
	var sel_uids: Dictionary = {}
	if is_p and not selected_indices.is_empty():
		for idx: int in selected_indices:
			if idx >= 0 and idx < h.size():
				var c: Dictionary = h[idx]
				if not c.has("uid"):
					_card_uid_seq += 1
					c["uid"] = _card_uid_seq
				sel_uids[int(c["uid"])] = true
	_sort_hand(h)
	if is_p and not sel_uids.is_empty():
		selected_indices.clear()
		for i in range(h.size()):
			if sel_uids.has(int(h[i].get("uid", -1))):
				selected_indices.append(i)

func _begin_mount_pick() -> void:
	state = SubState.MOUNT_PICK
	pick_timer = PICK_DURATION
	selected_indices.clear()
	hover_hand_i = -1
	emote_drawer_open = false
	fx_bolts.clear()
	fx_bursts.clear()
	fx_toasts.clear()
	fx_played_cards.clear()
	fx_particles.clear()
	fx_floaters.clear()
	fx_sonic_cones.clear()
	fx_spells.clear()
	fx_confetti.clear()
	_hand_anim.clear()
	_swipe_active = false
	_swipe_visited.clear()
	_last_tap_uid = -1
	_hint_cursor = 0
	chest_opened = false
	chest_open_t = 0.0
	chest_burst_done = false
	chest_open_slot = -1
	pending_record.clear()
	fx_gate_flash = 0.0
	cam_shake_t = 0.0
	boost_vignette = 0.0
	state_enter_t = 0.0
	transition_flash = 0.85
	launch_banner_t = 0.0
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	mount_lock_t = 0.0
	mount_lock_idx = -1
	last_combo_banner.clear()
	_build_number_deck()

	for r: Dictionary in racers:
		r["mount_idx"] = -1
		r["picked"] = false
		r["hand"] = []
		for _k in range(START_HAND_COUNT):
			r["hand"].append(_draw_one_card())
		_sort_hand(r["hand"])
		if not bool(r["is_player"]):
			r["ai_pick_delay"] = rng.randf_range(0.9, 3.6)

	if round_idx == TOTAL_ROUNDS - 1:
		# 第 3 轮仅余最后一档座驾，缩短倒计时至 3.5 秒，点一下立即开飞
		pick_timer = 3.5

func _available_mounts_for(r: Dictionary) -> Array[int]:
	var out: Array[int] = []
	var used: Array = r["used_mounts"]
	for m_i in range(MOUNTS.size()):
		if not used.has(m_i):
			out.append(m_i)
	return out

func _evaluate_hand_strength(h: Array) -> float:
	var counts: Dictionary = {}
	var item_n := 0
	var rank_sum := 0.0
	for c: Dictionary in h:
		var rk := int(c["rank"])
		counts[rk] = int(counts.get(rk, 0)) + 1
		rank_sum += float(rk)
		if str(c.get("item", "")) != "":
			item_n += 1
	var score := rank_sum * 0.4 + float(item_n) * 3.5
	var pairs := 0
	for rk in counts.keys():
		var cnt := int(counts[rk])
		if cnt >= 4:
			score += 28.0
		elif cnt == 3:
			score += 14.0
		elif cnt == 2:
			pairs += 1
			score += 5.5
	if pairs >= 2:
		score += 8.0
	var best_run := 0
	var cur_run := 0
	for rk in range(1, 14):
		if counts.has(rk):
			cur_run += 1
			best_run = maxi(best_run, cur_run)
		else:
			cur_run = 0
	if best_run >= 4:
		score += float(best_run) * 3.5
	return score

func _ai_choose_mount(r: Dictionary) -> int:
	var avail := _available_mounts_for(r)
	if avail.is_empty():
		return 0
	if avail.size() == 1:
		return avail[0]
	var strength := _evaluate_hand_strength(r["hand"]) + rng.randf_range(-6.0, 6.0)
	avail.sort()
	if strength >= 46.0:
		return avail[0]
	elif strength <= 32.0:
		return avail[avail.size() - 1]
	return avail[avail.size() / 2]

func _lock_mount(r: Dictionary, mount_idx: int) -> void:
	if bool(r["picked"]):
		return
	var avail := _available_mounts_for(r)
	if not avail.has(mount_idx):
		mount_idx = avail[0] if not avail.is_empty() else 0
	r["mount_idx"] = mount_idx
	r["picked"] = true
	if not (r["used_mounts"] as Array).has(mount_idx):
		(r["used_mounts"] as Array).append(mount_idx)
	(r["round_mounts"] as Array)[round_idx] = mount_idx

func _start_race_round(sfx_node: Node = null) -> void:
	# 对齐 race_track_bg.png 四条黄金星轨的视觉中心（玩家居左中主视角）
	var visual_lanes: Array[float] = [308.0, 178.0, 438.0, 566.0]
	for r: Dictionary in racers:
		if not bool(r["picked"]):
			var chosen := _ai_choose_mount(r) if not bool(r["is_player"]) else (_available_mounts_for(r)[0] if not _available_mounts_for(r).is_empty() else 0)
			_lock_mount(r, chosen)
		var m_def: Dictionary = MOUNTS[int(r["mount_idx"])]
		r["max_hand"] = int(m_def["max_hand"])
		r["base_speed"] = float(m_def["base_speed"])
		r["speed"] = float(m_def["base_speed"])
		r["dist"] = 0.0
		r["finish_time"] = 0.0
		r["finished"] = false
		r["next_cp_idx"] = 0
		r["boost_speed"] = 0.0
		r["boost_t"] = 0.0
		r["elixir_t"] = 0.0
		r["slow_t"] = 0.0
		r["slow_amt"] = 0.0
		r["shield"] = 0
		r["blessing_t"] = 0.0
		r["ai_cd"] = rng.randf_range(1.4, 2.8)
		r["last_played_count"] = 0
		r["last_played_t"] = 0.0
		r["lane_x"] = visual_lanes[int(r["idx"]) % visual_lanes.size()]

	state = SubState.RACING
	race_elapsed = 0.0
	state_enter_t = 0.0
	transition_flash = 0.90
	launch_banner_t = 1.65
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	_prev_player_rank = 4
	_final_sprint_notified = false
	final_sprint_alpha = 0.0
	overtake_banner_t = 0.0
	for r_clr: Dictionary in racers:
		r_clr["play_tag"] = ""
		r_clr["play_tag_t"] = 0.0
	selected_indices.clear()
	hover_hand_i = -1
	fx_bolts.clear()
	fx_bursts.clear()
	fx_toasts.clear()
	fx_played_cards.clear()
	fx_sonic_cones.clear()
	fx_spells.clear()
	fx_confetti.clear()
	last_combo_banner.clear()
	# 起飞冲入阵位：四骑从下方呼啸跃升至起跑线，并伴随启程金环爆发
	for r: Dictionary in racers:
		r["surge_y"] = 76.0
		r["surge_vel"] = -320.0
		var rp := Vector2(float(r["lane_x"]), 616.0)
		fx_bursts.append({
			"pos": rp,
			"col": CardData.COL_GOLD_BRIGHT if bool(r["is_player"]) else r["accent"],
			"r0": 14.0, "r1": 88.0 if bool(r["is_player"]) else 62.0,
			"t": 0.52, "max_t": 0.52,
		})
	_spawn_burst_particles(Vector2(float(racers[0]["lane_x"]), 616.0), CardData.COL_GOLD_BRIGHT, 22, 230.0)
	_push_toast("第 %d 轮起飞" % (round_idx + 1), CardData.COL_GOLD_BRIGHT, 2.0)
	if sfx_node != null and sfx_node.has_method("play_wave_clear"):
		sfx_node.play_wave_clear()

# ── 1~13 牌型评估器 ──────────────────────────────────────────────────────────
func evaluate_cards(cards: Array) -> Dictionary:
	var n := cards.size()
	if n <= 0:
		return {"valid": false, "name": "", "mult": 0.0, "base_score": 0, "total_score": 0, "kind": "none"}

	var ranks: Array[int] = []
	var counts: Dictionary = {}
	var base_score := 0
	for c: Dictionary in cards:
		var rk := int(c["rank"])
		ranks.append(rk)
		counts[rk] = int(counts.get(rk, 0)) + 1
		base_score += 60 + rk * 25
	ranks.sort()

	var unique_ranks: Array[int] = []
	for k in counts.keys():
		unique_ranks.append(int(k))
	unique_ranks.sort()

	var freq: Array[int] = []
	for rk: int in unique_ranks:
		freq.append(int(counts[rk]))
	freq.sort()

	var is_consecutive := func(arr: Array[int]) -> bool:
		if arr.size() < 2:
			return false
		for i in range(1, arr.size()):
			if arr[i] != arr[i - 1] + 1:
				return false
		return true

	var combo_name := ""
	var mult := 0.0
	var kind := "invalid"

	if n == 1:
		combo_name = "单张"
		mult = 1.0
		kind = "single"
	elif n == 2 and freq == [2]:
		combo_name = "对子"
		mult = 1.5
		kind = "pair"
	elif n == 3 and freq == [3]:
		combo_name = "三张"
		mult = 3.0
		kind = "triple"
	elif n == 4 and freq == [4]:
		combo_name = "炸弹"
		mult = 6.0
		kind = "bomb"
	elif n == 4 and freq == [1, 3]:
		combo_name = "三带一"
		mult = 2.6
		kind = "triple_one"
	elif n == 5 and freq == [2, 3]:
		combo_name = "三带二"
		mult = 3.6
		kind = "full_house"
	elif n >= 4 and n % 2 == 0 and unique_ranks.size() == n / 2 and freq[0] == 2 and freq[freq.size() - 1] == 2 and is_consecutive.call(unique_ranks):
		var pair_cnt := n / 2
		combo_name = "%d连对" % pair_cnt if pair_cnt >= 3 else "连对"
		mult = 3.1 if pair_cnt == 2 else (4.4 if pair_cnt == 3 else 5.5)
		kind = "double_seq"
	elif n >= 4 and unique_ranks.size() == n and is_consecutive.call(unique_ranks):
		combo_name = "%d张顺子" % n
		match n:
			4: mult = 1.4
			5: mult = 2.2
			6: mult = 3.4
			7: mult = 4.8
			_: mult = 6.2
		kind = "straight"

	if kind == "invalid":
		return {"valid": false, "name": "非合法牌型", "mult": 0.0, "base_score": base_score, "total_score": 0, "kind": "invalid"}

	var total_score := int(roundf(float(base_score) * mult))
	return {
		"valid": true,
		"name": combo_name,
		"mult": mult,
		"base_score": base_score,
		"total_score": total_score,
		"kind": kind,
	}

func _get_selected_cards() -> Array:
	var out: Array = []
	if racers.is_empty():
		return out
	var ph: Array = racers[0]["hand"]
	for idx: int in selected_indices:
		if idx >= 0 and idx < ph.size():
			out.append(ph[idx])
	return out

func _find_fastest_opponent(skip_idx: int) -> int:
	var best_i := -1
	var best_d := -1.0
	for i in range(racers.size()):
		if i == skip_idx or bool(racers[i]["finished"]):
			continue
		var d := float(racers[i]["dist"])
		if d > best_d:
			best_d = d
			best_i = i
	return best_i

func _apply_slow_to(target_idx: int, duration: float, slow_amt: float, source_idx: int, fx_col: Color, sfx_node: Node = null) -> void:
	if target_idx < 0 or target_idx >= racers.size():
		return
	var t: Dictionary = racers[target_idx]
	if bool(t["finished"]):
		return
	var from_p := _racer_screen_pos(source_idx)
	var to_p := _racer_screen_pos(target_idx)
	from_p.y = clampf(from_p.y, 132.0, 828.0)
	to_p.y = clampf(to_p.y, 132.0, 828.0)
	fx_bolts.append({
		"a": from_p, "b": to_p, "col": fx_col, "t": 0.42, "max_t": 0.42,
	})
	if int(t["shield"]) > 0:
		t["shield"] = int(t["shield"]) - 1
		_spawn_burst_particles(to_p, Color(0.56, 0.96, 0.76, 1.0), 26, 235.0)
		_spawn_floater(to_p + Vector2(0.0, -48.0), "✦ 秘盾抵消", Color(0.56, 0.96, 0.76, 1.0), 17)
		fx_bursts.append({"pos": to_p, "col": Color(0.56, 0.96, 0.76, 1.0), "r0": 14.0, "r1": 78.0, "t": 0.44, "max_t": 0.44})
		fx_spells.append({"kind": "aegis_shatter", "r_idx": target_idx, "pos": to_p, "t": 0.56, "max_t": 0.56})
		if sfx_node != null and sfx_node.has_method("play_race_aegis"):
			sfx_node.play_race_aegis(true)
		if bool(t["is_player"]):
			_push_toast("圣殿秘盾抵消了减速秘仪！", Color(0.56, 0.96, 0.76, 1.0), 1.6)
		return
	t["slow_t"] = maxf(float(t["slow_t"]), duration)
	t["slow_amt"] = maxf(float(t["slow_amt"]), slow_amt)
	t["hit_shake"] = 0.48
	_spawn_burst_particles(to_p, fx_col, 16, 175.0)
	_spawn_floater(to_p + Vector2(0.0, -46.0), "封 · 减速", fx_col, 16)
	fx_bursts.append({"pos": to_p, "col": fx_col, "r0": 12.0, "r1": 68.0, "t": 0.36, "max_t": 0.36})
	if bool(t["is_player"]):
		cam_shake_t = maxf(cam_shake_t, 0.24)
		cam_shake_amp = maxf(cam_shake_amp, 6.5)
		_push_toast("遭【%s】秘仪减速！" % str(racers[source_idx]["name"]), fx_col, 1.5)
		if sfx_node != null and sfx_node.has_method("play_core_hit"):
			sfx_node.play_core_hit()

func _play_cards_for(r_idx: int, indices: Array[int], sfx_node: Node = null) -> bool:
	if r_idx < 0 or r_idx >= racers.size():
		return false
	var r: Dictionary = racers[r_idx]
	if bool(r["finished"]):
		return false
	var h: Array = r["hand"]
	var cards: Array = []
	for idx: int in indices:
		if idx >= 0 and idx < h.size():
			cards.append(h[idx])
	var ev := evaluate_cards(cards)
	if not bool(ev["valid"]):
		return false

	var sorted_idx := indices.duplicate()
	sorted_idx.sort()
	for k in range(sorted_idx.size() - 1, -1, -1):
		h.remove_at(int(sorted_idx[k]))

	var triggered_items: Array[String] = []
	for c: Dictionary in cards:
		var it := str(c.get("item", ""))
		if it != "":
			triggered_items.append(it)
			if it == "star_blessing":
				r["blessing_t"] = maxf(float(r["blessing_t"]), 4.5)

	var bless_mult := 1.35 if float(r["blessing_t"]) > 0.0 else 1.0
	var total_score := int(roundf(float(ev["total_score"]) * bless_mult))
	# 新版平滑递增加速曲线：放宽上限至 24.5 m/s，使三张/连对/三带二/炸弹/星佑拉开震撼档差！
	var extra_spd := clampf(pow(float(total_score), 0.56) * 0.165, 2.2, 24.5)
	var boost_dur := clampf(1.30 + float(ev["mult"]) * 0.24 + float(cards.size()) * 0.10, 1.35, 3.2)
	# 连发叠加不吞加速：保留原剩余加速时间的 65% 并微幅叠加极速
	var prev_t := float(r["boost_t"])
	var prev_spd := float(r["boost_speed"])
	if prev_t > 0.05:
		r["boost_speed"] = minf(26.5, maxf(prev_spd, extra_spd) + minf(prev_spd, extra_spd) * 0.22)
		r["boost_t"] = minf(4.6, prev_t * 0.65 + boost_dur)
	else:
		r["boost_speed"] = extra_spd
		r["boost_t"] = boost_dur
	# 大牌（>= 2.2 倍：五顺/三带/三张/连对/炸弹）额外赋予瞬间前冲位移，实现一牌超车翻盘！
	var dash_m := 0.0
	if float(ev["mult"]) >= 2.2:
		dash_m = clampf((float(ev["mult"]) - 1.5) * 2.8 * bless_mult, 1.5, 18.0)
		r["dist"] = minf(TRACK_DIST - 0.5, float(r["dist"]) + dash_m)
	r["last_played_count"] = cards.size()
	r["last_played_t"] = 1.6

	var r_pos_spell := _racer_screen_pos(r_idx)
	r_pos_spell.y = clampf(r_pos_spell.y, 140.0, 820.0)
	for it_id: String in triggered_items:
		match it_id:
			"elixir":
				r["elixir_t"] = maxf(float(r["elixir_t"]), 3.2)
				fx_spells.append({"kind": "elixir", "r_idx": r_idx, "t": 1.05, "max_t": 1.05})
				_spawn_burst_particles(r_pos_spell, CardData.COL_GOLD_BRIGHT, 16, 195.0)
			"shackle":
				var target_i := _find_fastest_opponent(r_idx)
				if target_i >= 0:
					fx_spells.append({"kind": "shackle", "src_idx": r_idx, "dst_idx": target_i, "t": 0.78, "max_t": 0.78})
				if sfx_node != null and (bool(r["is_player"]) or target_i == 0) and sfx_node.has_method("play_race_shackle"):
					sfx_node.play_race_shackle()
				_apply_slow_to(target_i, 2.8, 3.6, r_idx, CardData.COL_WAX_LIGHT, sfx_node)
			"thunder":
				if sfx_node != null and sfx_node.has_method("play_race_thunder"):
					sfx_node.play_race_thunder()
				for oi in range(racers.size()):
					if oi != r_idx:
						fx_spells.append({"kind": "thunder", "dst_idx": oi, "t": 0.76, "max_t": 0.76, "seed": rng.randi_range(1, 999)})
						_apply_slow_to(oi, 2.4, 2.8, r_idx, Color(0.66, 0.88, 1.0, 1.0), sfx_node)
			"aegis":
				r["shield"] = mini(2, int(r["shield"]) + 1)
				fx_spells.append({"kind": "aegis", "r_idx": r_idx, "t": 0.75, "max_t": 0.75})
				_spawn_burst_particles(r_pos_spell, Color(0.56, 0.96, 0.76, 1.0), 14, 165.0)
				if sfx_node != null and bool(r["is_player"]) and sfx_node.has_method("play_race_aegis"):
					sfx_node.play_race_aegis(false)
			"tome":
				var max_h := int(r["max_hand"])
				var drawn_tome := 0
				for _d in range(2):
					if h.size() < max_h:
						var nc := _draw_one_card(float(r["blessing_t"]) > 0.0)
						h.append(nc)
						drawn_tome += 1
						if bool(r["is_player"]):
							_hand_anim[int(nc.get("uid", 0))] = {"x": r_pos_spell.x - 54.0, "y": r_pos_spell.y - 40.0, "scale": 0.42, "rot": -0.25, "enter_t": 1.0}
				_sort_hand_keep_selection(r)
				fx_spells.append({"kind": "tome", "r_idx": r_idx, "is_player": bool(r["is_player"]), "count": maxi(1, drawn_tome), "t": 0.78, "max_t": 0.78})
			"star_blessing":
				fx_spells.append({"kind": "star_blessing", "r_idx": r_idx, "t": 1.15, "max_t": 1.15})
				_spawn_burst_particles(r_pos_spell, Color(1.0, 0.86, 0.42, 1.0), 22, 220.0)

	var r_pos := _racer_screen_pos(r_idx)
	r_pos.y = clampf(r_pos.y, 140.0, 820.0)
	# 给施法骑手注入空气动力学前冲力 + 爆发星芒粒子 + 大牌破音障气浪锥
	r["surge_vel"] = -235.0 - float(ev["mult"]) * 38.0
	var burst_col: Color = CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 3.0 else r["accent"]
	_spawn_burst_particles(r_pos, burst_col, 16 + mini(26, cards.size() * 5), 205.0 + float(ev["mult"]) * 38.0)
	fx_bursts.append({
		"pos": r_pos,
		"col": burst_col,
		"r0": 16.0, "r1": 82.0 + float(cards.size()) * 13.0,
		"t": 0.46, "max_t": 0.46,
	})
	if float(ev["mult"]) >= 2.2:
		fx_bursts.append({
			"pos": r_pos,
			"col": Color(1.0, 0.96, 0.80, 1.0),
			"r0": 8.0, "r1": 128.0 + float(cards.size()) * 12.0,
			"t": 0.58, "max_t": 0.58,
		})
		# 破音障马赫锥气浪（大牌专属超车爆发冲击波）
		var cone_cnt := 2 if float(ev["mult"]) >= 3.0 else 1
		for k_c in range(cone_cnt):
			fx_sonic_cones.append({
				"r_idx": r_idx,
				"pos": r_pos + Vector2(0.0, -18.0 + float(k_c) * 14.0),
				"col": CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 3.0 else CardData.COL_STORM,
				"w": 56.0 + float(ev["mult"]) * 12.0 + float(k_c) * 20.0,
				"t": 0.48 + float(k_c) * 0.12,
				"max_t": 0.48 + float(k_c) * 0.12,
				"big": float(ev["mult"]) >= 3.0,
			})

	if bool(r["is_player"]):
		cam_shake_t = 0.28 if float(ev["mult"]) >= 3.0 else (0.22 if float(ev["mult"]) >= 2.2 else 0.14)
		cam_shake_amp = clampf(3.5 + float(ev["mult"]) * 1.55, 3.5, 12.0)
		play_btn_pulse = 1.0
		if float(ev["mult"]) >= 3.0:
			screen_flash_t = 0.28
			screen_flash_col = CardData.COL_GOLD_BRIGHT
		elif float(ev["mult"]) >= 2.2:
			screen_flash_t = 0.18
			screen_flash_col = CardData.COL_STORM
		_hint_cursor = 0
		var boost_txt := "+%.1f m/s · 瞬冲+%.0fm" % [extra_spd, dash_m] if dash_m >= 2.0 else ("+%.1f m/s!" % extra_spd)
		_spawn_floater(r_pos + Vector2(0.0, -54.0), boost_txt, CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 2.5 else CardData.COL_STORM, 21 if float(ev["mult"]) >= 2.5 else 17)
		var item_names: PackedStringArray = []
		for it_id: String in triggered_items:
			item_names.append(str(ITEMS[it_id]["name"]))
		var sub := "秘仪生效：" + " · ".join(item_names) if item_names.size() > 0 else ("推进速度 +%.1f m/s" % extra_spd)
		var is_big_combo := float(ev["mult"]) >= 3.0
		var keep_big := (not last_combo_banner.is_empty()) and bool(last_combo_banner.get("big", false)) and float(last_combo_banner.get("t", 0.0)) > 0.35 and float(ev["mult"]) < 2.2
		if not keep_big:
			last_combo_banner = {
				"title": "%s  ×%.1f" % [str(ev["name"]), float(ev["mult"])],
				"score": "%d 分" % total_score,
				"sub": sub,
				"col": CardData.COL_GOLD_BRIGHT if is_big_combo else CardData.COL_STORM,
				"big": is_big_combo,
				"t": 1.65 if is_big_combo else 1.45,
				"max_t": 1.65 if is_big_combo else 1.45,
			}
		for ci in range(cards.size()):
			var off_x := (float(ci) - float(cards.size() - 1) * 0.5) * 48.0
			var from_p := Vector2(VIEW_W * 0.5 + off_x, 956.0)
			var to_p := r_pos + Vector2(off_x * 0.24, -22.0)
			var ctrl_p := Vector2(VIEW_W * 0.5 + off_x * 2.1, 780.0 - float(ci % 2) * 34.0)
			fx_played_cards.append({
				"card": cards[ci].duplicate(),
				"from": from_p,
				"ctrl": ctrl_p,
				"to": to_p,
				"t": -float(ci) * 0.032,
				"dur": 0.38,
				"rot0": clampf(off_x * 0.004, -0.35, 0.35),
			})
		if sfx_node != null:
			if float(ev["mult"]) >= 2.2 and sfx_node.has_method("play_race_sonic"):
				sfx_node.play_race_sonic(float(ev["mult"]) >= 3.0)
			elif float(ev["mult"]) >= 3.0 and sfx_node.has_method("play_fusion"):
				sfx_node.play_fusion()
			elif sfx_node.has_method("play_chain"):
				sfx_node.play_chain(clampi(int(roundf(float(ev["mult"]) * 1.5)), 1, 6))
	else:
		# AI 赛道透明出牌微播报（展示大牌型或秘仪名称，增强田忌赛马对抗信息可读性）
		var tag_txt := ""
		var tag_col := CardData.COL_IVORY_LIGHT
		if float(ev["mult"]) >= 2.2:
			tag_txt = "%s ×%.1f" % [str(ev["name"]), float(ev["mult"])]
			tag_col = CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 3.0 else CardData.COL_STORM
		elif not triggered_items.is_empty():
			var it_first: Dictionary = ITEMS[triggered_items[0]]
			tag_txt = str(it_first["name"])
			tag_col = it_first["color"]
		elif float(ev["mult"]) >= 1.4:
			tag_txt = "%s ×%.1f" % [str(ev["name"]), float(ev["mult"])]
			tag_col = CardData.COL_STORM
		if tag_txt != "":
			r["play_tag"] = tag_txt
			r["play_tag_t"] = 1.45
			r["play_tag_col"] = tag_col
	return true

func _ai_select_play_indices(r: Dictionary) -> Array[int]:
	var h: Array = r["hand"]
	if h.is_empty():
		return []
	var by_rank: Dictionary = {}
	for i in range(h.size()):
		var rk := int(h[i]["rank"])
		if not by_rank.has(rk):
			by_rank[rk] = []
		(by_rank[rk] as Array).append(i)

	var candidates: Array[Array] = []
	var unique_ranks: Array[int] = []
	for k in by_rank.keys():
		unique_ranks.append(int(k))
	unique_ranks.sort()

	var triples: Array[Array] = []
	var pairs: Array[Array] = []
	for rk: int in unique_ranks:
		var arr: Array = by_rank[rk]
		if arr.size() >= 4:
			candidates.append([arr[0], arr[1], arr[2], arr[3]])
		if arr.size() >= 3:
			var t3 := [arr[0], arr[1], arr[2]]
			triples.append(t3)
			candidates.append(t3)
		if arr.size() >= 2:
			var p2 := [arr[0], arr[1]]
			pairs.append(p2)
			candidates.append(p2)

	for t3: Array in triples:
		var t_rk := int(h[int(t3[0])]["rank"])
		for p2: Array in pairs:
			if int(h[int(p2[0])]["rank"]) != t_rk:
				candidates.append([t3[0], t3[1], t3[2], p2[0], p2[1]])
				break
		for i in range(h.size()):
			if int(h[i]["rank"]) != t_rk:
				candidates.append([t3[0], t3[1], t3[2], i])
				break

	for i in range(unique_ranks.size()):
		var seq_pairs: Array[int] = []
		var cur_rk := unique_ranks[i]
		while by_rank.has(cur_rk) and (by_rank[cur_rk] as Array).size() >= 2:
			var arr: Array = by_rank[cur_rk]
			seq_pairs.append(int(arr[0]))
			seq_pairs.append(int(arr[1]))
			if seq_pairs.size() >= 4:
				candidates.append(seq_pairs.duplicate())
			cur_rk += 1

	for i in range(unique_ranks.size()):
		var seq: Array[int] = []
		var cur_rk := unique_ranks[i]
		while by_rank.has(cur_rk):
			seq.append(int((by_rank[cur_rk] as Array)[0]))
			if seq.size() >= 4:
				candidates.append(seq.duplicate())
			cur_rk += 1

	for i in range(h.size()):
		candidates.append([i])

	var near_cap := h.size() >= int(r["max_hand"]) - 1
	var near_finish := float(r["dist"]) >= TRACK_DIST - 160.0
	var best_idx: Array[int] = []
	var best_val := -1.0
	for cand: Array in candidates:
		var cards: Array = []
		var item_bonus := 0.0
		for ci in cand:
			var c: Dictionary = h[int(ci)]
			cards.append(c)
			if str(c.get("item", "")) != "":
				item_bonus += 160.0
		var ev := evaluate_cards(cards)
		if not bool(ev["valid"]):
			continue
		var val := float(ev["total_score"]) + item_bonus
		if cand.size() == 1 and not near_cap and not near_finish:
			val *= 0.28
		if near_cap:
			val += float(cand.size()) * 90.0
		if val > best_val:
			best_val = val
			best_idx.clear()
			for ci in cand:
				best_idx.append(int(ci))
	return best_idx

func _push_toast(txt: String, col: Color = CardData.COL_GOLD_BRIGHT, dur: float = 1.8) -> void:
	fx_toasts.append({"text": txt, "col": col, "t": dur, "max_t": dur})
	if fx_toasts.size() > 2:
		fx_toasts.pop_front()

func _trigger_checkpoint_draw(r: Dictionary, sfx_node: Node = null) -> void:
	var h: Array = r["hand"]
	var max_h := int(r["max_hand"])
	var blessed := float(r["blessing_t"]) > 0.0
	var drawn := 0
	var dropped := 0
	var new_uids: Array[int] = []
	for k in range(CP_DRAW_COUNT):
		if h.size() < max_h:
			var nc := _draw_one_card(blessed and k == 0)
			h.append(nc)
			new_uids.append(int(nc.get("uid", 0)))
			drawn += 1
		else:
			dropped += 1
	_sort_hand_keep_selection(r)
	if bool(r["is_player"]):
		fx_gate_flash = 1.0
		var p_pos := _racer_screen_pos(0)
		_spawn_burst_particles(p_pos, CardData.COL_STORM if drawn > 0 else CardData.COL_WAX_LIGHT, 20, 220.0)
		for nu in new_uids:
			if nu > 0:
				_hand_anim[nu] = {"x": 52.0, "y": 820.0, "scale": 0.45, "rot": -0.25, "enter_t": 1.0}
		if dropped > 0 and drawn == 0:
			_push_toast("星门补牌 · 手牌已满（%d/%d），未补牌" % [h.size(), max_h], CardData.COL_WAX_LIGHT, 1.8)
			_spawn_floater(p_pos + Vector2(0.0, -48.0), "手牌已满", CardData.COL_WAX_LIGHT, 16)
			warning_overflow_t = 1.6
		elif dropped > 0:
			_push_toast("星门补牌 +%d（已达上限 %d）" % [drawn, max_h], CardData.COL_GOLD_FX, 1.6)
			_spawn_floater(p_pos + Vector2(0.0, -48.0), "星门 +%d 牌" % drawn, CardData.COL_GOLD_BRIGHT, 17)
		else:
			_push_toast("穿越星门 · 补入 +%d 张星轨牌！" % drawn, CardData.COL_STORM, 1.5)
			_spawn_floater(p_pos + Vector2(0.0, -48.0), "星门 +%d 牌" % drawn, CardData.COL_STORM, 18)
		if sfx_node != null:
			if sfx_node.has_method("play_race_gate"):
				sfx_node.play_race_gate()
			elif sfx_node.has_method("play_card_deal"):
				sfx_node.play_card_deal(drawn)

func _spawn_burst_particles(origin: Vector2, col: Color, count: int, max_spd: float) -> void:
	for _i in range(count):
		var ang := rng.randf() * TAU
		var spd := rng.randf_range(max_spd * 0.28, max_spd)
		var dur := rng.randf_range(0.32, 0.72)
		fx_particles.append({
			"pos": origin + Vector2(rng.randf_range(-8.0, 8.0), rng.randf_range(-8.0, 8.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"r": rng.randf_range(2.2, 5.2),
			"col": col,
			"t": dur,
			"max_t": dur,
			"kind": "spark",
		})
	if fx_particles.size() > 180:
		fx_particles = fx_particles.slice(fx_particles.size() - 180)

func _spawn_floater(pos: Vector2, txt: String, col: Color, fs: int = 17) -> void:
	var p := pos
	for _try in range(6):
		var clash := false
		for ex: Dictionary in fx_floaters:
			var ep: Vector2 = ex["pos"]
			if absf(ep.x - p.x) < 168.0 and absf(ep.y - p.y) < 34.0:
				clash = true
				break
		if not clash:
			break
		p.y -= 34.0
	fx_floaters.append({"pos": p, "text": txt, "col": col, "fs": fs, "t": 0.95, "max_t": 0.95})
	if fx_floaters.size() > 10:
		fx_floaters.pop_front()

# 枚举当前手牌全部合法高分推荐组合（供玩家「星辰荐牌」循环一键高亮使用）
func _enumerate_hint_combos(h: Array) -> Array[Array]:
	var out: Array[Array] = []
	if h.is_empty():
		return out
	var by_rank: Dictionary = {}
	for i in range(h.size()):
		var rk := int(h[i]["rank"])
		if not by_rank.has(rk):
			by_rank[rk] = []
		(by_rank[rk] as Array).append(i)
	var unique_ranks: Array[int] = []
	for k in by_rank.keys():
		unique_ranks.append(int(k))
	unique_ranks.sort()
	var cands: Array[Array] = []
	var triples: Array[Array] = []
	var pairs: Array[Array] = []
	for rk: int in unique_ranks:
		var arr: Array = by_rank[rk]
		if arr.size() >= 4:
			cands.append([arr[0], arr[1], arr[2], arr[3]])
		if arr.size() >= 3:
			var t3 := [arr[0], arr[1], arr[2]]
			triples.append(t3)
			cands.append(t3)
		if arr.size() >= 2:
			var p2 := [arr[0], arr[1]]
			pairs.append(p2)
			cands.append(p2)
	for t3: Array in triples:
		var t_rk := int(h[int(t3[0])]["rank"])
		for p2: Array in pairs:
			if int(h[int(p2[0])]["rank"]) != t_rk:
				cands.append([t3[0], t3[1], t3[2], p2[0], p2[1]])
		for i in range(h.size()):
			if int(h[i]["rank"]) != t_rk:
				cands.append([t3[0], t3[1], t3[2], i])
				break
	for i in range(unique_ranks.size()):
		var sp: Array[int] = []
		var crk := unique_ranks[i]
		while by_rank.has(crk) and (by_rank[crk] as Array).size() >= 2:
			var arr: Array = by_rank[crk]
			sp.append(int(arr[0]))
			sp.append(int(arr[1]))
			if sp.size() >= 4:
				cands.append(sp.duplicate())
			crk += 1
	for i in range(unique_ranks.size()):
		var sq: Array[int] = []
		var crk := unique_ranks[i]
		while by_rank.has(crk):
			sq.append(int((by_rank[crk] as Array)[0]))
			if sq.size() >= 4:
				cands.append(sq.duplicate())
			crk += 1
	# 单张道具牌或最高点数单张保底
	for i in range(h.size()):
		if str(h[i].get("item", "")) != "":
			cands.append([i])
	if not h.is_empty():
		cands.append([h.size() - 1])

	var scored: Array[Dictionary] = []
	var seen: Dictionary = {}
	for cand: Array in cands:
		var s_idx: Array[int] = []
		for ci in cand:
			s_idx.append(int(ci))
		s_idx.sort()
		var key := str(s_idx)
		if seen.has(key):
			continue
		seen[key] = true
		var cards: Array = []
		var item_b := 0.0
		for ci in s_idx:
			var cc: Dictionary = h[ci]
			cards.append(cc)
			if str(cc.get("item", "")) != "":
				item_b += 180.0
		var ev := evaluate_cards(cards)
		if bool(ev["valid"]):
			scored.append({"idx": s_idx, "val": float(ev["total_score"]) + item_b})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["val"]) > float(b["val"])
	)
	for item: Dictionary in scored:
		out.append(item["idx"])
		if out.size() >= 6:
			break
	return out

func _apply_next_hint(sfx_node: Node = null) -> bool:
	if racers.is_empty():
		return false
	var hints := _enumerate_hint_combos(racers[0]["hand"])
	if hints.is_empty():
		return false
	var pick: Array = hints[_hint_cursor % hints.size()]
	_hint_cursor += 1
	selected_indices.clear()
	for ci in pick:
		selected_indices.append(int(ci))
	if sfx_node != null and sfx_node.has_method("play_card_tick"):
		sfx_node.play_card_tick(mini(selected_indices.size(), 7))
	return true

func _finish_round(sfx_node: Node = null) -> void:
	var order: Array[int] = []
	for i in range(racers.size()):
		order.append(i)
		if not bool(racers[i]["finished"]):
			var rem := maxf(0.0, TRACK_DIST - float(racers[i]["dist"]))
			racers[i]["finish_time"] = race_elapsed + rem / maxf(10.0, float(racers[i]["base_speed"]))
			racers[i]["finished"] = true

	order.sort_custom(func(a: int, b: int) -> bool:
		return float(racers[a]["finish_time"]) < float(racers[b]["finish_time"])
	)
	for rank_i in range(order.size()):
		var r: Dictionary = racers[order[rank_i]]
		var pts := RANK_POINTS[mini(rank_i, RANK_POINTS.size() - 1)]
		(r["round_times"] as Array)[round_idx] = float(r["finish_time"])
		(r["round_ranks"] as Array)[round_idx] = rank_i + 1
		(r["round_pts"] as Array)[round_idx] = pts
		r["total_pts"] = int(r["total_pts"]) + pts
		r["total_time"] = float(r["total_time"]) + float(r["finish_time"])

	round_result_timer = 0.0
	state_enter_t = 0.0
	transition_flash = 0.85
	selected_indices.clear()
	emote_drawer_open = false
	fx_particles.clear()
	fx_bursts.clear()
	fx_floaters.clear()
	fx_spells.clear()
	fx_sonic_cones.clear()
	if round_idx >= TOTAL_ROUNDS - 1:
		state = SubState.FINAL_RESULT
		chest_opened = false
		chest_open_t = 0.0
		chest_burst_done = false
		chest_open_slot = -1
		var st := _sorted_standings()
		var my_rk := st.find(0) + 1
		pending_record = {
			"rank": my_rk,
			"total_time": float(racers[0]["total_time"]),
			"total_pts": int(racers[0]["total_pts"]),
		}
		if my_rk == 1:
			_spawn_confetti(44)
	else:
		state = SubState.ROUND_RESULT
		if int((racers[0]["round_ranks"] as Array)[round_idx]) == 1:
			_spawn_confetti(28)
	if sfx_node != null and sfx_node.has_method("play_wave_clear"):
		sfx_node.play_wave_clear()

func _spawn_confetti(count: int) -> void:
	var cols: Array[Color] = [CardData.COL_GOLD_BRIGHT, Color(1.0, 0.94, 0.72, 1.0), CardData.COL_STORM, CardData.COL_WAX_LIGHT]
	for _i in range(count):
		var dur := rng.randf_range(1.4, 2.8)
		fx_confetti.append({
			"pos": Vector2(rng.randf_range(40.0, VIEW_W - 40.0), rng.randf_range(-60.0, 120.0)),
			"vel": Vector2(rng.randf_range(-75.0, 75.0), rng.randf_range(115.0, 260.0)),
			"w": rng.randf_range(6.0, 11.0),
			"h": rng.randf_range(3.5, 6.5),
			"rot": rng.randf() * TAU,
			"vrot": rng.randf_range(-7.0, 7.0),
			"phase": rng.randf() * TAU,
			"col": cols[rng.randi_range(0, cols.size() - 1)],
			"t": dur,
			"max_t": dur,
		})
	if fx_confetti.size() > 80:
		fx_confetti = fx_confetti.slice(fx_confetti.size() - 80)

func _trigger_btn_fx(key: String, center: Vector2, col: Color = CardData.COL_GOLD_BRIGHT) -> void:
	_btn_pulse[key] = 1.0
	fx_btn_ripples.append({"pos": center, "col": col, "r0": 18.0, "r1": 46.0, "t": 0.28, "max_t": 0.28})

func _sorted_standings() -> Array[int]:
	var order: Array[int] = []
	for i in range(racers.size()):
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		var pa := int(racers[a]["total_pts"])
		var pb := int(racers[b]["total_pts"])
		if pa != pb:
			return pa > pb
		return float(racers[a]["total_time"]) < float(racers[b]["total_time"])
	)
	return order

func _live_rank_of(r_idx: int) -> int:
	var my_d := float(racers[r_idx]["dist"])
	var my_ft := float(racers[r_idx]["finish_time"])
	var my_fin := bool(racers[r_idx]["finished"])
	var rank := 1
	for i in range(racers.size()):
		if i == r_idx:
			continue
		var o: Dictionary = racers[i]
		if my_fin and bool(o["finished"]):
			if float(o["finish_time"]) < my_ft:
				rank += 1
		elif bool(o["finished"]) and not my_fin:
			rank += 1
		elif not my_fin and float(o["dist"]) > my_d:
			rank += 1
	return rank

# ── 主更新循环 ────────────────────────────────────────────────────────────────
func update(delta: float, sfx_node: Node = null) -> void:
	var dt := minf(delta, 0.05)
	anim_t += dt
	state_enter_t += dt

	if warning_overflow_t > 0.0:
		warning_overflow_t = maxf(0.0, warning_overflow_t - dt)
	if fx_gate_flash > 0.0:
		fx_gate_flash = maxf(0.0, fx_gate_flash - dt * 1.85)
	if cam_shake_t > 0.0:
		cam_shake_t = maxf(0.0, cam_shake_t - dt)
	if play_btn_pulse > 0.0:
		play_btn_pulse = maxf(0.0, play_btn_pulse - dt * 4.5)
	if transition_flash > 0.0:
		transition_flash = maxf(0.0, transition_flash - dt * 2.4)
	if launch_banner_t > 0.0:
		launch_banner_t = maxf(0.0, launch_banner_t - dt)
	if finish_celebrate_t > 0.0:
		finish_celebrate_t = maxf(0.0, finish_celebrate_t - dt)
	if screen_flash_t > 0.0:
		screen_flash_t = maxf(0.0, screen_flash_t - dt)
	if mount_lock_t > 0.0:
		mount_lock_t = maxf(0.0, mount_lock_t - dt)
	if overtake_banner_t > 0.0:
		overtake_banner_t = maxf(0.0, overtake_banner_t - dt)
	for bk in _btn_pulse.keys().duplicate():
		var bv := float(_btn_pulse[bk]) - dt * 6.0
		if bv <= 0.0:
			_btn_pulse.erase(bk)
		else:
			_btn_pulse[bk] = bv
	if chest_open_t > 0.0:
		var prev_ct := chest_open_t
		chest_open_t = maxf(0.0, chest_open_t - dt)
		# 两段式开匣仪式：前 0.34s 剧烈震颤蓄力 -> 跨过 0.96s 阈值瞬间炸裂喷涌星辉光柱与 46 颗金蓝礼花！
		if chest_opened and not chest_burst_done and prev_ct > 0.96 and chest_open_t <= 0.96:
			chest_burst_done = true
			var slot_i := maxi(0, chest_open_slot)
			var c_center := _final_chest_rect(slot_i, true, 0.0).get_center()
			var c_col := CardData.COL_GOLD_BRIGHT if slot_i == 0 else (CardData.COL_WAX_LIGHT if slot_i == 1 else CardData.COL_STORM)
			_spawn_burst_particles(c_center, c_col, 42, 310.0)
			_spawn_burst_particles(c_center, CardData.COL_GOLD_BRIGHT, 22, 240.0)
			_spawn_confetti(26)
			fx_bursts.append({"pos": c_center, "col": c_col, "r0": 16.0, "r1": 152.0, "t": 0.68, "max_t": 0.68})
			fx_bursts.append({"pos": c_center, "col": CardData.COL_GOLD_BRIGHT, "r0": 8.0, "r1": 106.0, "t": 0.52, "max_t": 0.52})
			cam_shake_t = maxf(cam_shake_t, 0.22)
			cam_shake_amp = maxf(cam_shake_amp, 6.0)
			screen_flash_t = 0.22
			screen_flash_col = c_col
			_spawn_floater(Vector2(clampf(c_center.x, 150.0, VIEW_W - 150.0), c_center.y - 82.0), "✦ 圣匣已启 · 收入档案 ✦", CardData.COL_GOLD_BRIGHT, 18)
			if sfx_node != null:
				if sfx_node.has_method("play_race_chest"):
					sfx_node.play_race_chest(1)
				elif sfx_node.has_method("play_fusion"):
					sfx_node.play_fusion()

	if not last_combo_banner.is_empty():
		last_combo_banner["t"] = float(last_combo_banner["t"]) - dt
		if float(last_combo_banner["t"]) <= 0.0:
			last_combo_banner.clear()

	for i in range(fx_bolts.size() - 1, -1, -1):
		fx_bolts[i]["t"] = float(fx_bolts[i]["t"]) - dt
		if float(fx_bolts[i]["t"]) <= 0.0:
			fx_bolts.remove_at(i)
	for i in range(fx_bursts.size() - 1, -1, -1):
		fx_bursts[i]["t"] = float(fx_bursts[i]["t"]) - dt
		if float(fx_bursts[i]["t"]) <= 0.0:
			fx_bursts.remove_at(i)
	for i in range(fx_btn_ripples.size() - 1, -1, -1):
		fx_btn_ripples[i]["t"] = float(fx_btn_ripples[i]["t"]) - dt
		if float(fx_btn_ripples[i]["t"]) <= 0.0:
			fx_btn_ripples.remove_at(i)
	for i in range(fx_sonic_cones.size() - 1, -1, -1):
		var sc_fx: Dictionary = fx_sonic_cones[i]
		sc_fx["t"] = float(sc_fx["t"]) - dt
		var r_i := int(sc_fx.get("r_idx", 0))
		var spd_c := float(racers[r_i]["speed"]) if (r_i >= 0 and r_i < racers.size()) else 18.0
		sc_fx["pos"] = (sc_fx["pos"] as Vector2) + Vector2(0.0, spd_c * 7.5 * dt)
		if float(sc_fx["t"]) <= 0.0:
			fx_sonic_cones.remove_at(i)
	for i in range(fx_spells.size() - 1, -1, -1):
		fx_spells[i]["t"] = float(fx_spells[i]["t"]) - dt
		if float(fx_spells[i]["t"]) <= 0.0:
			fx_spells.remove_at(i)
	for i in range(fx_confetti.size() - 1, -1, -1):
		var cf: Dictionary = fx_confetti[i]
		cf["t"] = float(cf["t"]) - dt
		if float(cf["t"]) <= 0.0:
			fx_confetti.remove_at(i)
			continue
		var v: Vector2 = cf["vel"]
		v.y += 140.0 * dt
		v.x += sin(anim_t * 5.0 + float(cf["phase"])) * 42.0 * dt
		v *= maxf(0.0, 1.0 - 0.8 * dt)
		cf["vel"] = v
		cf["pos"] = (cf["pos"] as Vector2) + v * dt
		cf["rot"] = float(cf["rot"]) + float(cf["vrot"]) * dt
	for i in range(fx_toasts.size() - 1, -1, -1):
		fx_toasts[i]["t"] = float(fx_toasts[i]["t"]) - dt
		if float(fx_toasts[i]["t"]) <= 0.0:
			fx_toasts.remove_at(i)
	for i in range(fx_played_cards.size() - 1, -1, -1):
		fx_played_cards[i]["t"] = float(fx_played_cards[i]["t"]) + dt
		if float(fx_played_cards[i]["t"]) >= float(fx_played_cards[i]["dur"]):
			fx_played_cards.remove_at(i)
	for i in range(fx_floaters.size() - 1, -1, -1):
		fx_floaters[i]["t"] = float(fx_floaters[i]["t"]) - dt
		fx_floaters[i]["pos"] = (fx_floaters[i]["pos"] as Vector2) + Vector2(0.0, -48.0 * dt)
		if float(fx_floaters[i]["t"]) <= 0.0:
			fx_floaters.remove_at(i)

	var air_drag_y := (float(racers[0]["speed"]) * 14.0) if (state == SubState.RACING and not racers.is_empty()) else 40.0
	for i in range(fx_particles.size() - 1, -1, -1):
		var pt: Dictionary = fx_particles[i]
		pt["t"] = float(pt["t"]) - dt
		if float(pt["t"]) <= 0.0:
			fx_particles.remove_at(i)
			continue
		var v: Vector2 = pt["vel"]
		v.y += air_drag_y * dt
		v *= maxf(0.0, 1.0 - 2.6 * dt)
		pt["vel"] = v
		pt["pos"] = (pt["pos"] as Vector2) + v * dt

	for r: Dictionary in racers:
		if float(r["emote_t"]) > 0.0:
			r["emote_t"] = maxf(0.0, float(r["emote_t"]) - dt)
		if float(r.get("play_tag_t", 0.0)) > 0.0:
			r["play_tag_t"] = maxf(0.0, float(r["play_tag_t"]) - dt)
		if float(r["last_played_t"]) > 0.0:
			r["last_played_t"] = maxf(0.0, float(r["last_played_t"]) - dt)
		if float(r["hit_shake"]) > 0.0:
			r["hit_shake"] = maxf(0.0, float(r["hit_shake"]) - dt)
		# 冲刺前冲弹簧回弹（二阶阻尼振子，前蹿极具爆发力！）
		var sy := float(r["surge_y"])
		var sv := float(r["surge_vel"])
		var acc := -42.0 * sy - 9.2 * sv
		sv += acc * dt
		sy = clampf(sy + sv * dt, -38.0, 16.0)
		r["surge_y"] = sy
		r["surge_vel"] = sv

	# 手牌丝滑弹簧插值（择骑与竞速阶段均全程丝滑过渡）
	if not racers.is_empty() and (state == SubState.MOUNT_PICK or state == SubState.RACING):
		_update_hand_springs(dt, 756.0 if state == SubState.MOUNT_PICK else 964.0)

	if guide_open:
		return

	if state == SubState.MOUNT_PICK:
		pick_timer = maxf(0.0, pick_timer - dt)
		var all_picked := true
		for r: Dictionary in racers:
			if not bool(r["is_player"]) and not bool(r["picked"]):
				r["ai_pick_delay"] = float(r["ai_pick_delay"]) - dt
				if float(r["ai_pick_delay"]) <= 0.0:
					_lock_mount(r, _ai_choose_mount(r))
			if not bool(r["picked"]):
				all_picked = false
		if all_picked and pick_timer > 0.85:
			pick_timer = 0.85
		if pick_timer <= 0.0:
			_start_race_round(sfx_node)
		return

	if state == SubState.ROUND_RESULT:
		round_result_timer += dt
		return

	if state != SubState.RACING:
		return

	race_elapsed += dt
	var finished_cnt := 0
	var player_finished := false

	for r: Dictionary in racers:
		if bool(r["finished"]):
			finished_cnt += 1
			if bool(r["is_player"]):
				player_finished = true
			continue

		if float(r["boost_t"]) > 0.0:
			r["boost_t"] = maxf(0.0, float(r["boost_t"]) - dt)
			if float(r["boost_t"]) <= 0.0:
				r["boost_speed"] = 0.0
		if float(r["elixir_t"]) > 0.0:
			r["elixir_t"] = maxf(0.0, float(r["elixir_t"]) - dt)
		if float(r["slow_t"]) > 0.0:
			r["slow_t"] = maxf(0.0, float(r["slow_t"]) - dt)
			if float(r["slow_t"]) <= 0.0:
				r["slow_amt"] = 0.0
		if float(r["blessing_t"]) > 0.0:
			r["blessing_t"] = maxf(0.0, float(r["blessing_t"]) - dt)

		var target_spd := float(r["base_speed"])
		if float(r["boost_t"]) > 0.0:
			target_spd += float(r["boost_speed"]) * clampf(float(r["boost_t"]) / 0.85, 0.35, 1.0)
		if float(r["elixir_t"]) > 0.0:
			target_spd += 4.2
		if float(r["slow_t"]) > 0.0:
			target_spd = maxf(8.5, target_spd - float(r["slow_amt"]))

		r["speed"] = lerpf(float(r["speed"]), target_spd, minf(1.0, dt * 6.5))
		r["dist"] = float(r["dist"]) + float(r["speed"]) * dt

		var cp_i := int(r["next_cp_idx"])
		while cp_i < CHECKPOINTS.size() and float(r["dist"]) >= CHECKPOINTS[cp_i]:
			cp_i += 1
			r["next_cp_idx"] = cp_i
			_trigger_checkpoint_draw(r, sfx_node)

		if not bool(r["is_player"]):
			r["ai_cd"] = float(r["ai_cd"]) - dt
			if float(r["ai_cd"]) <= 0.0:
				var pick := _ai_select_play_indices(r)
				if not pick.is_empty():
					_play_cards_for(int(r["idx"]), pick, sfx_node)
				r["ai_cd"] = rng.randf_range(2.2, 4.1)

		# 神兽专属尾迹粒子 & 冲刺残影生成
		var r_pos := _racer_screen_pos(int(r["idx"]))
		var boosting_r := float(r["boost_t"]) > 0.0 or float(r["elixir_t"]) > 0.0
		var aft: Array = r["afterimages"]
		for ai in range(aft.size() - 1, -1, -1):
			aft[ai]["t"] = float(aft[ai]["t"]) - dt
			aft[ai]["pos"] = (aft[ai]["pos"] as Vector2) + Vector2(0.0, float(r["speed"]) * 14.0 * dt)
			if float(aft[ai]["t"]) <= 0.0:
				aft.remove_at(ai)
		if r_pos.y >= 110.0 and r_pos.y <= 850.0:
			var emit_rate := 0.028 if boosting_r else 0.085
			r["trail_acc"] = float(r["trail_acc"]) + dt
			if float(r["trail_acc"]) >= emit_rate:
				r["trail_acc"] = 0.0
				var m_idx_r := int(r["mount_idx"])
				var p_col := CardData.COL_GOLD_BRIGHT if (m_idx_r == 0 or boosting_r) else (CardData.COL_STORM if m_idx_r == 1 else CardData.COL_IVORY_LIGHT)
				fx_particles.append({
					"pos": r_pos + Vector2(rng.randf_range(-16.0, 16.0), 22.0 + float(r["surge_y"])),
					"vel": Vector2(rng.randf_range(-24.0, 24.0), float(r["speed"]) * rng.randf_range(9.5, 16.0)),
					"r": rng.randf_range(2.2, 4.8 if boosting_r else 3.4),
					"col": p_col,
					"t": 0.42 if boosting_r else 0.34,
					"max_t": 0.42 if boosting_r else 0.34,
					"kind": "trail",
				})
				if boosting_r and aft.size() < 4:
					aft.append({"pos": r_pos + Vector2(0.0, float(r["surge_y"])), "t": 0.19, "max_t": 0.19})

		if float(r["dist"]) >= TRACK_DIST:
			r["dist"] = TRACK_DIST
			r["finished"] = true
			r["finish_time"] = race_elapsed
			finished_cnt += 1
			if bool(r["is_player"]):
				player_finished = true
				finish_celebrate_t = 1.15
				finish_celebrate_rank = _live_rank_of(0)
				var p_fin := _racer_screen_pos(0)
				_spawn_burst_particles(p_fin, CardData.COL_GOLD_BRIGHT, 34, 280.0)
				_spawn_confetti(40)
				fx_bursts.append({"pos": p_fin, "col": CardData.COL_GOLD_BRIGHT, "r0": 18.0, "r1": 168.0, "t": 0.65, "max_t": 0.65})
				fx_bursts.append({"pos": p_fin, "col": CardData.COL_STORM, "r0": 10.0, "r1": 116.0, "t": 0.50, "max_t": 0.50})
				screen_flash_t = 0.26
				screen_flash_col = CardData.COL_GOLD_BRIGHT
				cam_shake_t = maxf(cam_shake_t, 0.20)
				cam_shake_amp = maxf(cam_shake_amp, 5.5)
				if sfx_node != null and sfx_node.has_method("play_race_finish"):
					sfx_node.play_race_finish(finish_celebrate_rank)

	var cur_me_spd := float(racers[0]["speed"]) if not racers.is_empty() else 16.0
	var me_boosting := (not racers.is_empty()) and (float(racers[0]["boost_t"]) > 0.0 or float(racers[0]["elixir_t"]) > 0.0)
	boost_vignette = lerpf(boost_vignette, 1.0 if me_boosting else 0.0, minf(1.0, dt * 6.5))
	scroll_dist = float(racers[0]["dist"]) if not racers.is_empty() else 0.0
	# 检测玩家登顶领跑 & 最后 120m 终局冲刺情绪高潮
	if not racers.is_empty() and not player_finished:
		var cur_rk := _live_rank_of(0)
		if cur_rk == 1 and _prev_player_rank > 1 and race_elapsed >= 2.2:
			overtake_banner_t = 1.45
			var me_p := _racer_screen_pos(0)
			fx_bursts.append({"pos": me_p, "col": CardData.COL_GOLD_BRIGHT, "r0": 14.0, "r1": 86.0, "t": 0.45, "max_t": 0.45})
			if sfx_node != null and sfx_node.has_method("play_race_gate"):
				sfx_node.play_race_gate()
		_prev_player_rank = cur_rk
		var rem_fin := TRACK_DIST - float(racers[0]["dist"])
		var in_sprint := rem_fin <= 120.0 and rem_fin > 0.0
		final_sprint_alpha = lerpf(final_sprint_alpha, 1.0 if in_sprint else 0.0, minf(1.0, dt * 4.5))
		if in_sprint and not _final_sprint_notified:
			_final_sprint_notified = true
			_push_toast("✦ 最后 120m · 终局冲刺 ✦", CardData.COL_WAX_LIGHT, 2.0)
			if sfx_node != null and sfx_node.has_method("play_race_gate"):
				sfx_node.play_race_gate()
	else:
		final_sprint_alpha = lerpf(final_sprint_alpha, 0.0, minf(1.0, dt * 5.0))

	# 1. 星尘微粒飞驰
	for m: Dictionary in stardust_motes:
		m["y"] = float(m["y"]) + cur_me_spd * float(m["spd"]) * 14.5 * dt
		if float(m["y"]) > 872.0:
			m["y"] = rng.randf_range(-24.0, 16.0)
			m["x"] = rng.randf_range(74.0, VIEW_W - 24.0)
	# 2. 三层穿云视差雾带高速掠过
	for cl: Dictionary in sky_clouds:
		cl["y"] = float(cl["y"]) + cur_me_spd * float(cl["spd"]) * 16.0 * dt
		if float(cl["y"]) - float(cl["ry"]) > 888.0:
			cl["y"] = -float(cl["ry"]) - rng.randf_range(10.0, 90.0)
			cl["x"] = rng.randf_range(24.0, VIEW_W - 24.0)
	# 3. 破风流线与冲刺极速线
	var wind_mult := 1.85 if me_boosting else 1.0
	for ws: Dictionary in wind_streaks:
		ws["y"] = float(ws["y"]) + cur_me_spd * float(ws["spd"]) * 34.0 * wind_mult * dt
		if float(ws["y"]) - float(ws["len"]) > 880.0:
			ws["y"] = -rng.randf_range(20.0, 110.0)
			var is_e := bool(ws["edge"])
			ws["x"] = (rng.randf_range(14.0, 112.0) if rng.randf() < 0.5 else rng.randf_range(VIEW_W - 112.0, VIEW_W - 14.0)) if is_e else rng.randf_range(118.0, VIEW_W - 118.0)

	if finished_cnt >= racers.size() or (player_finished and race_elapsed - float(racers[0]["finish_time"]) >= 1.1):
		_finish_round(sfx_node)

func _update_hand_springs(dt: float, base_y: float) -> void:
	var ph: Array = racers[0]["hand"]
	var n := ph.size()
	var smooth := 1.0 - exp(-16.5 * dt)
	var alive: Dictionary = {}
	for i in range(n):
		var c: Dictionary = ph[i]
		if not c.has("uid"):
			_card_uid_seq += 1
			c["uid"] = _card_uid_seq
		var uid := int(c["uid"])
		alive[uid] = true
		var tgt := _hand_card_rect(i, n, base_y, true)
		var is_sel := (state == SubState.RACING) and selected_indices.has(i)
		var is_hov := (i == hover_hand_i)
		var tgt_sc := 1.055 if is_hov else (1.03 if is_sel else 1.0)
		var mid := float(maxi(0, n - 1)) * 0.5
		var tgt_rot := 0.0 if (is_hov or is_sel) else clampf((float(i) - mid) * 0.016, -0.08, 0.08)
		if not _hand_anim.has(uid):
			_hand_anim[uid] = {"x": tgt.position.x, "y": tgt.position.y + 28.0, "scale": 0.92, "rot": tgt_rot, "enter_t": 0.45}
		var st: Dictionary = _hand_anim[uid]
		st["x"] = lerpf(float(st["x"]), tgt.position.x, smooth)
		st["y"] = lerpf(float(st["y"]), tgt.position.y, smooth)
		st["scale"] = lerpf(float(st["scale"]), tgt_sc, smooth)
		st["rot"] = lerpf(float(st["rot"]), tgt_rot, smooth)
		st["enter_t"] = maxf(0.0, float(st["enter_t"]) - dt * 2.2)
	for k in _hand_anim.keys().duplicate():
		if not alive.has(k):
			_hand_anim.erase(k)

# ── 布局几何与邻牌温柔退让（Neighbor Parting）────────────────────────────────
func _shifted_rect(r: Rect2, lift: float) -> Rect2:
	return Rect2(r.position.x, r.position.y + lift, r.size.x, r.size.y)

func _mount_card_rect(m_idx: int) -> Rect2:
	# 严格 2:3 比例（208 × 312），确保座驾油画立绘零拉伸
	var cw := 208.0
	var ch := 312.0
	var gap := 16.0
	var sx := (VIEW_W - (cw * 3.0 + gap * 2.0)) * 0.5
	return Rect2(sx + float(m_idx) * (cw + gap), 388.0, cw, ch)

func _racer_screen_pos(r_idx: int) -> Vector2:
	if racers.is_empty() or r_idx < 0 or r_idx >= racers.size():
		return Vector2(VIEW_W * 0.5, 616.0)
	var p_dist := float(racers[0]["dist"])
	var r: Dictionary = racers[r_idx]
	var lx := float(r["lane_x"])
	if r_idx == 0:
		return Vector2(lx, 616.0)
	var dy := (float(r["dist"]) - p_dist) * PIXELS_PER_METER
	return Vector2(lx, 616.0 - dy)

func _hand_card_rect(idx: int, total: int, base_y: float = 958.0, allow_parting: bool = true) -> Rect2:
	# 严格维持 2:3 经典塔罗画幅比例，彻底杜绝拉伸变形
	var cw := 108.0 if total >= 9 else (114.0 if total >= 7 else 122.0)
	var ch := roundf(cw * 1.5)
	var max_span := VIEW_W - 44.0
	var step := minf(cw * 0.68, (max_span - cw) / maxf(1.0, float(maxi(1, total - 1)))) if total > 1 else 0.0
	var span := step * float(maxi(0, total - 1)) + cw
	var sx := (VIEW_W - span) * 0.5
	var x := sx + float(idx) * step
	if allow_parting and hover_hand_i >= 0 and idx != hover_hand_i:
		x += signf(float(idx - hover_hand_i)) * 22.0
	x = clampf(x, 12.0, VIEW_W - cw - 12.0)
	var is_sel := selected_indices.has(idx) and allow_parting
	var is_hov := (idx == hover_hand_i and allow_parting)
	var mid := float(maxi(0, total - 1)) * 0.5
	var arch := absf(float(idx) - mid) * 3.2 if allow_parting else 0.0
	var y := base_y + (0.0 if (is_sel or is_hov) else arch) - (34.0 if is_sel else (16.0 if is_hov else 0.0))
	return Rect2(x, y, cw, ch)

func _hand_hit_rect(idx: int, total: int, base_y: float = 958.0) -> Rect2:
	# Keep the original slot hittable while the card rises. Include the fan's dip
	# at both ends, where a thumb can land below the straight baseline.
	var r := _hand_card_rect(idx, total, base_y, false)
	var visible := _hand_card_rect(idx, total, base_y)
	var edge := total >= 5 and (idx == 0 or idx == total - 1)
	var y0 := minf(r.position.y, visible.position.y) - 18.0
	var y1 := maxf(r.end.y, visible.end.y) + (22.0 if edge else 18.0)
	r.position.y = y0
	r.size.y = y1 - y0
	if edge:
		r.position.x -= 12.0
		r.size.x += 24.0
	return r

func _emote_option_rect(idx: int) -> Rect2:
	# 展开在手牌区正上方空区，彻底不遮挡最左侧两张手牌
	return Rect2(22.0, 694.0 + float(idx) * 52.0, 138.0, 48.0)

func _final_chest_rect(rank_slot: int, active: bool, top_safe_lift: float = 0.0) -> Rect2:
	var chest_y := 852.0 + top_safe_lift * 0.45
	var cw := 158.0
	var ch := 178.0
	var gap := 12.0
	var sx := (VIEW_W - (cw * 4.0 + gap * 3.0)) * 0.5
	return Rect2(sx + float(rank_slot) * (cw + gap), chest_y - (8.0 if active else 0.0), cw, ch)

# ── 交互处理（支持点击 + 手牌区按住横向划选多张手牌）───────────────────────────
func _hit_hand_index(pos: Vector2, base_y: float) -> int:
	if racers.is_empty():
		return -1
	var ph: Array = racers[0]["hand"]
	if hover_hand_i >= 0 and hover_hand_i < ph.size() and _hand_hit_rect(hover_hand_i, ph.size(), base_y).has_point(pos):
		return hover_hand_i
	for i in range(ph.size() - 1, -1, -1):
		if _hand_hit_rect(i, ph.size(), base_y).has_point(pos):
			return i
	return -1

func handle_pointer_down(pos: Vector2, sfx_node: Node = null, top_safe_lift: float = 0.0) -> String:
	_swipe_active = false
	_swipe_visited.clear()
	if not guide_open and state == SubState.RACING and not emote_drawer_open:
		var hit_i := _hit_hand_index(pos, 964.0)
		if hit_i >= 0:
			var ph: Array = racers[0]["hand"]
			var tap_uid := int(ph[hit_i].get("uid", hit_i))
			var tap_rk := int(ph[hit_i]["rank"])
			# 0.36s 内双击同一张手牌 -> 自动快速选中全部同点数对子/三张/炸弹！
			if tap_uid == _last_tap_uid and (anim_t - _last_tap_t) <= 0.36:
				var same_idx: Array[int] = []
				for si in range(ph.size()):
					if int(ph[si]["rank"]) == tap_rk:
						same_idx.append(si)
				if same_idx.size() >= 2:
					selected_indices.clear()
					for si in same_idx:
						selected_indices.append(si)
					_last_tap_uid = -1
					if sfx_node != null and sfx_node.has_method("play_card_tick"):
						sfx_node.play_card_tick(mini(same_idx.size() + 2, 7))
					return ""
			_last_tap_uid = tap_uid
			_last_tap_t = anim_t
			_swipe_active = true
			_swipe_select_mode = not selected_indices.has(hit_i)
			_swipe_visited[hit_i] = true
			if _swipe_select_mode:
				selected_indices.append(hit_i)
			else:
				selected_indices.erase(hit_i)
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(hit_i)
			return ""
	return handle_click(pos, sfx_node, top_safe_lift)

func handle_pointer_move(pos: Vector2, sfx_node: Node = null, _top_safe_lift: float = 0.0) -> void:
	if not _swipe_active or state != SubState.RACING or guide_open or racers.is_empty():
		return
	var ph: Array = racers[0]["hand"]
	var hit_i := -1
	for i in range(ph.size() - 1, -1, -1):
		if _hand_card_rect(i, ph.size(), 964.0, false).grow(6.0).has_point(pos):
			hit_i = i
			break
	if hit_i >= 0 and not _swipe_visited.has(hit_i):
		_swipe_visited[hit_i] = true
		var changed := false
		if _swipe_select_mode and not selected_indices.has(hit_i):
			selected_indices.append(hit_i)
			changed = true
		elif (not _swipe_select_mode) and selected_indices.has(hit_i):
			selected_indices.erase(hit_i)
			changed = true
		if changed and sfx_node != null and sfx_node.has_method("play_card_tick"):
			sfx_node.play_card_tick(hit_i)

func handle_pointer_up(_pos: Vector2, _sfx_node: Node = null, _top_safe_lift: float = 0.0) -> void:
	_swipe_active = false
	_swipe_visited.clear()

func handle_click(pos: Vector2, sfx_node: Node = null, top_safe_lift: float = 0.0) -> String:
	if guide_open:
		if BTN_GUIDE_TAB_COMBO.has_point(pos):
			guide_tab = 0
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_GUIDE_TAB_ITEM.has_point(pos):
			guide_tab = 1
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_GUIDE_CLOSE.has_point(pos) or not GUIDE_TABLET_RECT.has_point(pos):
			guide_open = false
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
		return ""

	if state == SubState.LOBBY:
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, VIEW_H).has_point(pos):
				if ni != 3:
					return "nav_%d" % ni
				return ""
		for oi in range(3):
			if _lobby_omen_rect(oi, top_safe_lift).has_point(pos):
				lobby_omen_idx = oi
				_trigger_btn_fx("lobby_omen_%d" % oi, _lobby_omen_rect(oi, top_safe_lift).get_center(), CardData.COL_GOLD_BRIGHT)
				if sfx_node != null and sfx_node.has_method("play_ui_click"):
					sfx_node.play_ui_click()
				return ""
		if BTN_LOBBY_START.has_point(pos):
			_trigger_btn_fx("lobby_start", BTN_LOBBY_START.get_center(), CardData.COL_GOLD_BRIGHT)
			_start_new_match()
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if _shifted_rect(BTN_BACK, top_safe_lift).has_point(pos):
			return "back_hub"
		return ""

	if _shifted_rect(BTN_BACK, top_safe_lift).has_point(pos):
		if state == SubState.MOUNT_PICK:
			state = SubState.LOBBY
			state_enter_t = 0.0
			return ""
		return "back_hub"

	if (state == SubState.MOUNT_PICK or state == SubState.RACING) and BTN_GUIDE.has_point(pos):
		guide_open = true
		emote_drawer_open = false
		_trigger_btn_fx("book", BTN_GUIDE.get_center())
		if sfx_node != null and sfx_node.has_method("play_ui_click"):
			sfx_node.play_ui_click()
		return ""

	if (state == SubState.MOUNT_PICK or state == SubState.RACING) and BTN_EMOTE.has_point(pos):
		emote_drawer_open = not emote_drawer_open
		_trigger_btn_fx("emote", BTN_EMOTE.get_center())
		if sfx_node != null and sfx_node.has_method("play_ui_click"):
			sfx_node.play_ui_click()
		return ""

	if emote_drawer_open:
		for ei in range(EMOTE_LIST.size()):
			if _emote_option_rect(ei).has_point(pos):
				racers[0]["emote"] = EMOTE_LIST[ei]
				racers[0]["emote_t"] = 2.4
				emote_drawer_open = false
				if sfx_node != null and sfx_node.has_method("play_ui_click"):
					sfx_node.play_ui_click()
				return ""
		emote_drawer_open = false

	if state == SubState.MOUNT_PICK:
		var me: Dictionary = racers[0]
		if not bool(me["picked"]):
			var avail := _available_mounts_for(me)
			for m_i in range(MOUNTS.size()):
				if _mount_card_rect(m_i).has_point(pos):
					if avail.has(m_i):
						_lock_mount(me, m_i)
						mount_lock_idx = m_i
						mount_lock_t = 0.55
						var mc := _mount_card_rect(m_i).get_center()
						var m_ac: Color = MOUNTS[m_i]["accent"]
						_spawn_burst_particles(mc, m_ac, 24, 240.0)
						fx_bursts.append({"pos": mc, "col": m_ac, "r0": 24.0, "r1": 146.0, "t": 0.48, "max_t": 0.48})
						fx_bursts.append({"pos": mc, "col": CardData.COL_GOLD_BRIGHT, "r0": 12.0, "r1": 96.0, "t": 0.36, "max_t": 0.36})
						cam_shake_t = 0.16
						cam_shake_amp = 4.5
						if sfx_node != null and sfx_node.has_method("play_unit_place"):
							sfx_node.play_unit_place()
						for r: Dictionary in racers:
							if not bool(r["is_player"]) and not bool(r["picked"]):
								r["ai_pick_delay"] = minf(float(r["ai_pick_delay"]), 0.45)
					else:
						_push_toast("该座驾已在本局出战过，请择其余座驾", CardData.COL_WAX_LIGHT, 1.5)
						if sfx_node != null and sfx_node.has_method("play_deny"):
							sfx_node.play_deny()
					return ""
		return ""

	if state == SubState.RACING:
		if BTN_PLAY.has_point(pos):
			if selected_indices.is_empty():
				if sfx_node != null and sfx_node.has_method("play_deny"):
					sfx_node.play_deny()
				return ""
			if _play_cards_for(0, selected_indices, sfx_node):
				selected_indices.clear()
			else:
				_push_toast("请重新组合手牌", CardData.COL_WAX_LIGHT, 1.6)
				if sfx_node != null and sfx_node.has_method("play_deny"):
					sfx_node.play_deny()
			return ""

		if BTN_HINT.has_point(pos):
			_trigger_btn_fx("hint", BTN_HINT.get_center(), CardData.COL_GOLD_BRIGHT)
			if not _apply_next_hint(sfx_node) and sfx_node != null and sfx_node.has_method("play_deny"):
				sfx_node.play_deny()
			return ""

		if not selected_indices.is_empty() and BTN_CLEAR_SEL.has_point(pos):
			_trigger_btn_fx("reset", BTN_CLEAR_SEL.get_center(), CardData.COL_IVORY_LIGHT)
			selected_indices.clear()
			_hint_cursor = 0
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""

		var ph: Array = racers[0]["hand"]
		# 优先检测当前悬停置顶牌，再按从右至左叠放顺序命中
		if hover_hand_i >= 0 and hover_hand_i < ph.size() and _hand_hit_rect(hover_hand_i, ph.size(), 964.0).has_point(pos):
			if selected_indices.has(hover_hand_i):
				selected_indices.erase(hover_hand_i)
			else:
				selected_indices.append(hover_hand_i)
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(hover_hand_i)
			return ""
		for i in range(ph.size() - 1, -1, -1):
			if _hand_hit_rect(i, ph.size(), 964.0).has_point(pos):
				if selected_indices.has(i):
					selected_indices.erase(i)
				else:
					selected_indices.append(i)
				if sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(i)
				return ""
		return ""

	if state == SubState.ROUND_RESULT:
		if BTN_NEXT_ROUND.has_point(pos):
			round_idx += 1
			_begin_mount_pick()
			if sfx_node != null and sfx_node.has_method("play_page_turn"):
				sfx_node.play_page_turn(1)
		return ""

	if state == SubState.FINAL_RESULT:
		if not chest_opened:
			var st := _sorted_standings()
			var my_slot := st.find(0)
			if my_slot >= 0 and _final_chest_rect(my_slot, true, top_safe_lift).has_point(pos):
				chest_opened = true
				chest_open_slot = my_slot
				chest_open_t = 1.30
				chest_burst_done = false
				var c_center := _final_chest_rect(my_slot, true, top_safe_lift).get_center()
				var c_col := CardData.COL_GOLD_BRIGHT if my_slot == 0 else (CardData.COL_WAX_LIGHT if my_slot == 1 else CardData.COL_STORM)
				# 即刻进入蓄力震颤前奏，0.34s 后在 update() 触发爆裂喷泉大开匣！
				_spawn_burst_particles(c_center, c_col, 14, 140.0)
				fx_bursts.append({"pos": c_center, "col": c_col, "r0": 14.0, "r1": 74.0, "t": 0.34, "max_t": 0.34})
				if sfx_node != null:
					if sfx_node.has_method("play_race_chest"):
						sfx_node.play_race_chest(0)
					elif sfx_node.has_method("play_unit_place"):
						sfx_node.play_unit_place()
				return ""
		if BTN_FINAL_AGAIN.has_point(pos):
			_start_new_match()
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_FINAL_HUB.has_point(pos):
			return "back_hub"
	return ""

# ── 主渲染入口 ────────────────────────────────────────────────────────────────
func draw(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted = null, top_safe_lift: float = 0.0) -> void:
	_ensure_fonts(font)
	var f: Font = _font_ui if _font_ui != null else font
	if state == SubState.LOBBY:
		_draw_lobby(ci, f, hover_pos, vfx_node, top_safe_lift)
		return
	elif state == SubState.RACING:
		_draw_racing(ci, f, hover_pos, vfx_node, top_safe_lift)
	elif state == SubState.MOUNT_PICK:
		_draw_mount_pick(ci, f, hover_pos, vfx_node, top_safe_lift)
	elif state == SubState.ROUND_RESULT:
		_draw_round_result(ci, f, hover_pos, vfx_node, top_safe_lift)
	else:
		_draw_final_result(ci, f, hover_pos, vfx_node, top_safe_lift)

	# 左上角黄铜圆章返回钮（底托 + 返回箭头，质感饱满不单薄）
	var back_r := _shifted_rect(BTN_BACK, top_safe_lift)
	var back_c := back_r.get_center()
	ci.draw_circle(back_c + Vector2(0.0, 2.0), 25.0, Color(0.0, 0.0, 0.0, 0.52))
	ci.draw_circle(back_c, 24.0, Color(0.08, 0.062, 0.045, 0.92))
	ci.draw_arc(back_c, 24.0, 0.0, TAU, 28, CardData.COL_GOLD_BRIGHT if back_r.has_point(hover_pos) else CardData.COL_BRASS_LIGHT, 2.0)
	ci.draw_arc(back_c, 20.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.35), 1.0)
	TarotRenderer.draw_ornate_button(ci, Rect2(back_c - Vector2(22.0, 20.0), Vector2(44.0, 40.0)), f, "返回", 15, "bronze", true)

	if emote_drawer_open and (state == SubState.MOUNT_PICK or state == SubState.RACING):
		for ei in range(EMOTE_LIST.size()):
			var er := _emote_option_rect(ei)
			TarotRenderer.draw_ornate_button(ci, er, f, EMOTE_LIST[ei], 15, "crimson" if er.has_point(hover_pos) else "bronze", true)

	if guide_open:
		_draw_guide_modal(ci, f)

	# 按钮按压涟漪波纹
	for rp: Dictionary in fx_btn_ripples:
		var u := 1.0 - clampf(float(rp["t"]) / maxf(0.01, float(rp["max_t"])), 0.0, 1.0)
		var col: Color = rp["col"]
		ci.draw_arc(rp["pos"], lerpf(float(rp["r0"]), float(rp["r1"]), u), 0.0, TAU, 26, Color(col.r, col.g, col.b, (1.0 - u) * 0.72), 2.2)

	# 飘落金箔星屑礼花（冲线 / 夺冠 / 开匣共用）
	for cf: Dictionary in fx_confetti:
		var ca := clampf(float(cf["t"]) / 0.45, 0.0, 1.0)
		var col: Color = cf["col"]
		var cpos: Vector2 = cf["pos"]
		var cw_c := float(cf["w"])
		var ch_c := float(cf["h"]) * maxf(0.25, absf(cos(float(cf["rot"]) * 1.4)))
		ci.draw_set_transform(cpos, float(cf["rot"]), Vector2.ONE)
		ci.draw_rect(Rect2(-cw_c * 0.5, -ch_c * 0.5, cw_c, ch_c), Color(col.r, col.g, col.b, ca * 0.94), true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 大牌 / 开匣 / 冲线全屏柔和边缘星辉闪光（炫而不刺眼）
	if screen_flash_t > 0.0:
		var sf := clampf(screen_flash_t / 0.28, 0.0, 1.0)
		var sc_col := screen_flash_col
		ci.draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), Color(sc_col.r, sc_col.g, sc_col.b, sf * 0.14), true)

	# 阶段切换柔和暗金星幕淡出（告别一帧硬切）
	if transition_flash > 0.01:
		var tf := clampf(transition_flash, 0.0, 1.0)
		ci.draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), Color(0.025, 0.02, 0.016, tf * tf * 0.55), true)
		var ring_r := lerpf(380.0, 60.0, tf)
		ci.draw_arc(Vector2(VIEW_W * 0.5, VIEW_H * 0.42), ring_r, 0.0, TAU, 48, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, tf * 0.35), 2.0)

func _lobby_omen_rect(oi: int, top_safe_lift: float) -> Rect2:
	var oy := 356.0 + top_safe_lift + float(oi) * 140.0
	return Rect2(54.0, oy, VIEW_W - 108.0, 114.0)

func _draw_clockwork_gear(ci: CanvasItem, center: Vector2, outer_r: float, inner_r: float, teeth: int, rot: float, col: Color, stroke_w: float = 1.6) -> void:
	var pts := PackedVector2Array()
	var step := TAU / float(maxi(teeth, 4))
	for i in range(teeth):
		var a0 := rot + float(i) * step
		var a1 := a0 + step * 0.18
		var a2 := a0 + step * 0.42
		var a3 := a0 + step * 0.60
		pts.append(center + Vector2(cos(a0), sin(a0)) * inner_r)
		pts.append(center + Vector2(cos(a1), sin(a1)) * outer_r)
		pts.append(center + Vector2(cos(a2), sin(a2)) * outer_r)
		pts.append(center + Vector2(cos(a3), sin(a3)) * inner_r)
	if not pts.is_empty():
		pts.append(pts[0])
		ci.draw_polyline(pts, col, stroke_w, true)
	ci.draw_arc(center, inner_r * 0.74, 0.0, TAU, 32, Color(col.r, col.g, col.b, col.a * 0.80), stroke_w * 0.85, true)
	ci.draw_arc(center, inner_r * 0.28, 0.0, TAU, 20, Color(col.r, col.g, col.b, col.a * 0.90), stroke_w * 0.85, true)
	for sp in range(4):
		var sa := rot + float(sp) * PI * 0.5
		ci.draw_line(
			center + Vector2(cos(sa), sin(sa)) * (inner_r * 0.28),
			center + Vector2(cos(sa), sin(sa)) * (inner_r * 0.74),
			Color(col.r, col.g, col.b, col.a * 0.72),
			stroke_w * 0.85,
			true
		)

func _build_perforated_ticket_poly(r: Rect2, teeth_x: int = 11, teeth_y: int = 5, notch_r: float = 3.6) -> PackedVector2Array:
	var pts := PackedVector2Array()
	# 上边（从左到右）
	pts.append(r.position)
	for i in range(teeth_x):
		var t0 := (float(i) + 0.22) / float(teeth_x)
		var tm := (float(i) + 0.50) / float(teeth_x)
		var t1 := (float(i) + 0.78) / float(teeth_x)
		pts.append(Vector2(lerpf(r.position.x, r.end.x, t0), r.position.y))
		pts.append(Vector2(lerpf(r.position.x, r.end.x, tm), r.position.y + notch_r))
		pts.append(Vector2(lerpf(r.position.x, r.end.x, t1), r.position.y))
	pts.append(Vector2(r.end.x, r.position.y))
	# 右边（从上到下）
	for i in range(teeth_y):
		var t0 := (float(i) + 0.22) / float(teeth_y)
		var tm := (float(i) + 0.50) / float(teeth_y)
		var t1 := (float(i) + 0.78) / float(teeth_y)
		pts.append(Vector2(r.end.x, lerpf(r.position.y, r.end.y, t0)))
		pts.append(Vector2(r.end.x - notch_r, lerpf(r.position.y, r.end.y, tm)))
		pts.append(Vector2(r.end.x, lerpf(r.position.y, r.end.y, t1)))
	pts.append(r.end)
	# 下边（从右到左）
	for i in range(teeth_x - 1, -1, -1):
		var t1 := (float(i) + 0.78) / float(teeth_x)
		var tm := (float(i) + 0.50) / float(teeth_x)
		var t0 := (float(i) + 0.22) / float(teeth_x)
		pts.append(Vector2(lerpf(r.position.x, r.end.x, t1), r.end.y))
		pts.append(Vector2(lerpf(r.position.x, r.end.x, tm), r.end.y - notch_r))
		pts.append(Vector2(lerpf(r.position.x, r.end.x, t0), r.end.y))
	pts.append(Vector2(r.position.x, r.end.y))
	# 左边（从下到上）
	for i in range(teeth_y - 1, -1, -1):
		var t1 := (float(i) + 0.78) / float(teeth_y)
		var tm := (float(i) + 0.50) / float(teeth_y)
		var t0 := (float(i) + 0.22) / float(teeth_y)
		pts.append(Vector2(r.position.x, lerpf(r.position.y, r.end.y, t1)))
		pts.append(Vector2(r.position.x + notch_r, lerpf(r.position.y, r.end.y, tm)))
		pts.append(Vector2(r.position.x, lerpf(r.position.y, r.end.y, t0)))
	return pts

func _draw_omen_emblem(ci: CanvasItem, center: Vector2, kind: String, col: Color, hi_col: Color) -> void:
	if kind == "eye":
		# 放射太阳光芒 + 全视之眼
		for ri in range(12):
			var ang := float(ri) * TAU / 12.0
			var r0 := 15.0 if ri % 2 == 0 else 13.5
			var r1 := 24.0 if ri % 2 == 0 else 19.5
			ci.draw_line(center + Vector2(cos(ang), sin(ang)) * r0, center + Vector2(cos(ang), sin(ang)) * r1, Color(col.r, col.g, col.b, col.a * 0.85), 1.5 if ri % 2 == 0 else 1.1, true)
		var top_arc := PackedVector2Array()
		var bot_arc := PackedVector2Array()
		for s in range(15):
			var u := -1.0 + 2.0 * float(s) / 14.0
			var x := u * 21.0
			var y := (1.0 - u * u) * 11.0
			top_arc.append(center + Vector2(x, -y))
			bot_arc.append(center + Vector2(x, y))
		ci.draw_polyline(top_arc, col, 2.2, true)
		ci.draw_polyline(bot_arc, col, 2.2, true)
		ci.draw_arc(center, 7.2, 0.0, TAU, 20, col, 1.8, true)
		ci.draw_circle(center, 3.8, col)
		ci.draw_circle(center + Vector2(-1.6, -1.6), 1.3, hi_col)
	elif kind == "moon":
		# 日蚀弯月与十二光芒（严格非自交几何双弧，零三角化报错）
		for ri in range(12):
			var ang := float(ri) * TAU / 12.0
			var r0 := 15.8
			var r1 := 24.0 if ri % 2 == 0 else 19.6
			ci.draw_line(center + Vector2(cos(ang), sin(ang)) * r0, center + Vector2(cos(ang), sin(ang)) * r1, Color(col.r, col.g, col.b, col.a * 0.85), 1.5 if ri % 2 == 0 else 1.1, true)
		ci.draw_arc(center, 14.0, 0.0, TAU, 28, Color(col.r, col.g, col.b, col.a * 0.45), 1.3, true)
		# 外圆圆心 (0,0) 半径 R1=13.2；内圆圆心 (d=5.4, 0) 半径 R2=10.6，精确求两圆交点避免自交
		var r1_m := 13.2
		var r2_m := 10.6
		var d_m := 5.4
		var ix := (r1_m * r1_m - r2_m * r2_m + d_m * d_m) / (2.0 * d_m)
		var iy := sqrt(maxf(0.01, r1_m * r1_m - ix * ix))
		var a1_top := atan2(-iy, ix)
		var a1_bot := atan2(iy, ix)
		var a2_top := atan2(-iy, ix - d_m)
		var a2_bot := atan2(iy, ix - d_m)
		# 外弧走左侧大弧：从 a1_bot 逆时针增至 a1_top + TAU
		var cres := PackedVector2Array()
		var steps := 18
		for i in range(steps + 1):
			var a := lerpf(a1_bot, a1_top + TAU, float(i) / float(steps))
			cres.append(center + Vector2(cos(a) * r1_m, sin(a) * r1_m))
		# 内弧走左侧弧回到底部交点：从 a2_top + TAU 顺时针回到 a2_bot（跳过端点避免重合）
		for i in range(1, steps):
			var a := lerpf(a2_top + TAU, a2_bot, float(i) / float(steps))
			cres.append(center + Vector2(d_m + cos(a) * r2_m, sin(a) * r2_m))
		ci.draw_colored_polygon(cres, col)
		var cres_outline := PackedVector2Array(cres)
		cres_outline.append(cres[0])
		ci.draw_polyline(cres_outline, hi_col, 1.1, true)
	else:
		# 哥特沙漏 × 命运天平
		# 沙漏框架
		ci.draw_line(center + Vector2(-11.0, -17.0), center + Vector2(11.0, -17.0), col, 2.4, true)
		ci.draw_line(center + Vector2(-11.0, 17.0), center + Vector2(11.0, 17.0), col, 2.4, true)
		var upper_glass := PackedVector2Array([
			center + Vector2(-9.0, -15.5),
			center + Vector2(9.0, -15.5),
			center + Vector2(1.4, -1.0),
			center + Vector2(-1.4, -1.0),
		])
		var lower_glass := PackedVector2Array([
			center + Vector2(-1.4, 1.0),
			center + Vector2(1.4, 1.0),
			center + Vector2(9.0, 15.5),
			center + Vector2(-9.0, 15.5),
		])
		ci.draw_colored_polygon(upper_glass, Color(col.r, col.g, col.b, 0.24))
		ci.draw_colored_polygon(lower_glass, Color(col.r, col.g, col.b, 0.34))
		var ug_line := PackedVector2Array(upper_glass)
		ug_line.append(upper_glass[0])
		var lg_line := PackedVector2Array(lower_glass)
		lg_line.append(lower_glass[0])
		ci.draw_polyline(ug_line, col, 1.7, true)
		ci.draw_polyline(lg_line, col, 1.7, true)
		# 天平横梁与两侧托盘
		ci.draw_line(center + Vector2(-21.0, -11.5), center + Vector2(21.0, -11.5), col, 1.8, true)
		for side: float in [-1.0, 1.0]:
			var bx := center.x + side * 18.0
			var by := center.y - 11.5
			ci.draw_line(Vector2(bx, by), Vector2(bx - 5.5, by + 13.5), Color(col.r, col.g, col.b, 0.85), 1.2, true)
			ci.draw_line(Vector2(bx, by), Vector2(bx + 5.5, by + 13.5), Color(col.r, col.g, col.b, 0.85), 1.2, true)
			ci.draw_arc(Vector2(bx, by + 13.0), 6.2, 0.15, PI - 0.15, 12, col, 1.8, true)

func _draw_lobby_pocket_watch(ci: CanvasItem, f_body: Font, f_black: Font, wc: Vector2, rad: float, best_str: String, parchment_tex: Texture2D) -> void:
	# 右上方延展至顶缘的双股古铜怀表链条
	var crown_ang := -PI * 0.42
	var crown_dir := Vector2(cos(crown_ang), sin(crown_ang))
	var crown_base := wc + crown_dir * (rad + 4.0)
	var bow_center := wc + crown_dir * (rad + 18.0)

	# 链条 1：从吊环顶缘优雅斜上延伸至顶框右上方
	var chain_start := bow_center + crown_dir * 12.0
	var chain_col := Color(0.78, 0.64, 0.37, 0.94)
	var chain_hi := Color(0.98, 0.87, 0.60, 0.78)
	var chain_sh := Color(0.05, 0.03, 0.02, 0.78)
	for i in range(10):
		var t := float(i) / 9.0
		var p := chain_start.lerp(Vector2(wc.x + 42.0, 10.0), t) + Vector2(sin(t * PI) * 9.0, 0.0)
		ci.draw_set_transform(p, -0.24 + float(i % 2) * 0.34, Vector2(1.0, 0.68))
		ci.draw_arc(Vector2(1.0, 2.0), 5.8, 0.0, TAU, 12, chain_sh, 2.5, true)
		ci.draw_arc(Vector2.ZERO, 5.5, 0.0, TAU, 12, chain_col, 2.1, true)
		ci.draw_arc(Vector2(-1.0, -1.0), 3.6, -2.2, -0.5, 8, chain_hi, 1.2, true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 链条 2：从吊环右缘向右边界垂落的副链
	var chain2_start := bow_center + Vector2(11.0, 5.0)
	for i in range(8):
		var t := float(i) / 7.0
		var p := chain2_start.lerp(Vector2(VIEW_W + 8.0, wc.y - 16.0), t) + Vector2(0.0, sin(t * PI) * 16.0)
		ci.draw_set_transform(p, 0.56 + float(i % 2) * 0.30, Vector2(1.0, 0.68))
		ci.draw_arc(Vector2(1.0, 2.0), 5.4, 0.0, TAU, 12, chain_sh, 2.3, true)
		ci.draw_arc(Vector2.ZERO, 5.1, 0.0, TAU, 12, chain_col, 1.9, true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 顶部表冠与吊环
	ci.draw_arc(bow_center + Vector2(1.5, 3.0), 14.0, 0.0, TAU, 24, Color(0.0, 0.0, 0.0, 0.48), 4.0, true)
	ci.draw_arc(bow_center, 13.5, 0.0, TAU, 24, Color(0.68, 0.54, 0.30, 1.0), 3.6, true)
	ci.draw_arc(bow_center, 13.5, -2.5, -0.4, 16, Color(0.95, 0.84, 0.56, 0.85), 1.6, true)
	ci.draw_set_transform(crown_base, crown_ang + PI * 0.5, Vector2.ONE)
	ci.draw_rect(Rect2(-9.5, -6.5, 19.0, 13.0), Color(0.56, 0.43, 0.22, 1.0), true)
	ci.draw_rect(Rect2(-9.5, -6.5, 19.0, 13.0), Color(0.88, 0.74, 0.46, 0.90), false, 1.4)
	for ki in range(-6, 7, 3):
		ci.draw_line(Vector2(float(ki), -6.0), Vector2(float(ki), 6.0), Color(0.24, 0.17, 0.08, 0.70), 1.1)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 怀表主体多重投影与古铜金属壳体
	ci.draw_circle(wc + Vector2(4.0, 9.0), rad + 4.0, Color(0.0, 0.0, 0.0, 0.58))
	ci.draw_circle(wc + Vector2(2.0, 5.0), rad + 1.0, Color(0.0, 0.0, 0.0, 0.42))
	ci.draw_circle(wc, rad, Color(0.32, 0.24, 0.13, 1.0))
	ci.draw_arc(wc, rad - 1.5, 0.0, TAU, 48, Color(0.74, 0.59, 0.34, 0.95), 4.2, true)
	ci.draw_arc(wc, rad - 1.5, -2.6, -0.5, 24, Color(0.98, 0.88, 0.62, 0.85), 2.4, true)
	ci.draw_circle(wc, rad - 6.0, Color(0.56, 0.44, 0.24, 1.0))
	ci.draw_arc(wc, rad - 7.5, 0.0, TAU, 48, Color(0.24, 0.17, 0.09, 0.92), 2.2, true)

	# 表盘底面（使用羊皮贴图纹理多边形贴圆盘，零纯色扁平感）
	var face_r := rad - 9.5
	var poly := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	for i in range(40):
		var a := float(i) * TAU / 40.0
		var d := Vector2(cos(a), sin(a))
		poly.append(wc + d * face_r)
		uvs.append(Vector2(0.50 + d.x * 0.22, 0.50 + d.y * 0.24))
		cols.append(Color(0.95, 0.91, 0.82, 0.99))
	if parchment_tex != null:
		ci.draw_polygon(poly, cols, uvs, parchment_tex)
	else:
		ci.draw_circle(wc, face_r, Color(0.90, 0.85, 0.74, 0.99))

	# 表镜内凹阴影圈 + 精细轨道圈
	ci.draw_arc(wc, face_r - 1.5, 0.0, TAU, 40, Color(0.20, 0.14, 0.08, 0.36), 4.0, true)
	ci.draw_arc(wc, face_r - 4.5, 0.0, TAU, 40, Color(0.32, 0.24, 0.14, 0.72), 1.3, true)
	ci.draw_arc(wc, face_r - 12.5, 0.0, TAU, 36, Color(0.46, 0.36, 0.22, 0.38), 0.9, true)

	# 60 精细刻度 + 12 主刻度
	for mi in range(48):
		var ang := float(mi) * TAU / 48.0 - PI * 0.5
		var major := (mi % 4 == 0)
		var r0 := face_r - (12.5 if major else 8.2)
		var r1 := face_r - 4.8
		ci.draw_line(
			wc + Vector2(cos(ang), sin(ang)) * r0,
			wc + Vector2(cos(ang), sin(ang)) * r1,
			Color(0.20, 0.15, 0.09, 0.88 if major else 0.45),
			2.0 if major else 1.0,
			true
		)

	# 暗纹指针（极低透明不影响数字阅读，强化仪表盘质感）
	var min_ang := -0.72 + anim_t * 0.06
	var hr_ang := 2.38 + anim_t * 0.008
	ci.draw_line(wc, wc + Vector2(cos(hr_ang), sin(hr_ang)) * (face_r * 0.46), Color(0.34, 0.25, 0.14, 0.14), 2.8, true)
	ci.draw_line(wc, wc + Vector2(cos(min_ang), sin(min_ang)) * (face_r * 0.68), Color(0.34, 0.25, 0.14, 0.13), 1.8, true)
	ci.draw_circle(wc, 2.6, Color(0.46, 0.34, 0.18, 0.22))

	# 表盘文字（微倾 +0.16 rad 呼应设计稿与左侧票根形成动势呼应）
	ci.draw_set_transform(wc, 0.14, Vector2.ONE)
	TarotRenderer.draw_text_heavy_fit(ci, f_body, Vector2(0.0, -16.0), "最佳纪录", 104.0, 14, Color(0.26, 0.19, 0.12, 0.95), 11, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 11.0), best_str, 118.0, 20, Color(0.11, 0.08, 0.05, 1.0), 13, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 顶部曲面玻璃微弱斜高光弧
	ci.draw_arc(wc + Vector2(-4.0, -4.0), face_r - 7.0, -2.55, -1.15, 20, Color(1.0, 0.97, 0.88, 0.24), 2.2, true)

func _draw_lobby(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float) -> void:
	# 14_race_mode_and_calamity_ladder.png — 灾厄竞速与天梯试炼（1:1 商业级贴图精修对齐版）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = _font_display if _font_display != null else font
	if f_bold == null:
		f_bold = _font_display if _font_display != null else font
	if f_body == null:
		f_body = font
	if f_caps == null:
		f_caps = font

	var top := top_safe_lift
	var tex_bg := TarotRenderer.get_tex("res://assets/ui/race_clockwork_bg.png")
	if tex_bg == null:
		tex_bg = TarotRenderer.get_tex("res://assets/ui/race_sanctum_bg.png")
	var tex_title := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
	var tex_wager_norm := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_normal.png")
	var tex_wager_crim := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_crimson.png")
	var tex_wager_gold := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_golden_selected.png")
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var tex_cta := TarotRenderer.get_tex("res://assets/ui/ui_torn_parchment_cta.png")

	# 1. 深渊曜石钟表星盘底图 + 暗室聚光灯压黑层次（底层明度 ≤ 18%）
	if tex_bg != null:
		ci.draw_texture_rect(tex_bg, Rect2(0.0, 0.0, VIEW_W, VIEW_H), false, Color(0.84, 0.82, 0.80, 1.0))
	else:
		ci.draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), TarotRenderer.DS_OBSIDIAN, true)
	# 上下四角聚光灯压暗，聚焦中央灾厄阶梯与顶底核心元素
	ci.draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(VIEW_W, 0), Vector2(VIEW_W, 320), Vector2(0, 320)]),
		PackedColorArray([Color(0.03, 0.032, 0.04, 0.56), Color(0.03, 0.032, 0.04, 0.56), Color(0.03, 0.032, 0.04, 0.14), Color(0.03, 0.032, 0.04, 0.14)])
	)
	ci.draw_polygon(
		PackedVector2Array([Vector2(0, 320), Vector2(VIEW_W, 320), Vector2(VIEW_W, VIEW_H), Vector2(0, VIEW_H)]),
		PackedColorArray([Color(0.03, 0.032, 0.04, 0.16), Color(0.03, 0.032, 0.04, 0.16), Color(0.02, 0.022, 0.03, 0.54), Color(0.02, 0.022, 0.03, 0.54)])
	)

	# 2. 克制古铜齿轮 & 仪表盘星盘刻度装饰细节（不抢前景，强化维多利亚钟表仪轨感）
	var dial_c := Vector2(VIEW_W * 0.5, 578.0 + top * 0.35)
	var dial_col := Color(0.76, 0.63, 0.38, 0.14)
	ci.draw_arc(dial_c, 314.0, 0.0, TAU, 72, dial_col, 1.4, true)
	ci.draw_arc(dial_c, 294.0, 0.0, TAU, 64, Color(dial_col.r, dial_col.g, dial_col.b, 0.09), 1.0, true)
	for ti in range(36):
		var a := float(ti) * TAU / 36.0 + anim_t * 0.015
		var is_major := (ti % 3 == 0)
		var r0 := 294.0 if is_major else 303.0
		ci.draw_line(
			dial_c + Vector2(cos(a), sin(a)) * r0,
			dial_c + Vector2(cos(a), sin(a)) * 314.0,
			Color(dial_col.r, dial_col.g, dial_col.b, 0.18 if is_major else 0.09),
			1.5 if is_major else 1.0,
			true
		)
	_draw_clockwork_gear(ci, Vector2(616.0, 298.0 + top), 62.0, 52.0, 18, anim_t * 0.14, Color(0.78, 0.64, 0.38, 0.16), 1.4)
	_draw_clockwork_gear(ci, Vector2(96.0, 886.0), 74.0, 62.0, 20, -anim_t * 0.10, Color(0.78, 0.64, 0.38, 0.15), 1.4)
	# 左右纵边中央古金菱形定位饰（还原设计稿外框中腰菱形）
	for side_x: float in [21.0, VIEW_W - 21.0]:
		TarotRenderer.draw_diamond(ci, Vector2(side_x, 608.0), 8.0, Color(0.78, 0.64, 0.38, 0.65))
		TarotRenderer.draw_diamond(ci, Vector2(side_x, 608.0), 3.6, Color(0.10, 0.09, 0.08, 0.95))

	if vfx_node != null and vfx_node.has_method("draw_background_fx"):
		vfx_node.draw_background_fx(ci, VIEW_W, VIEW_H, anim_t, 5, 14)

	# 3. 顶部哥特雕花标题牌匾（ui_gothic_title_plaque.png · 顶冠与左右卷草完整无裁切）
	var title_r := Rect2(56.0, 20.0 + top, 608.0, 224.0)
	if tex_title != null:
		ci.draw_texture_rect(tex_title, Rect2(title_r.position + Vector2(0.0, 7.0), title_r.size), false, Color(0.0, 0.0, 0.0, 0.56))
		ci.draw_texture_rect(tex_title, title_r, false, Color(1.04, 1.0, 0.95, 1.0))
	else:
		TarotRenderer.draw_ornate_panel(ci, Rect2(76.0, 62.0 + top, 568.0, 118.0), Color(0.18, 0.06, 0.065, 0.95), Color(0.10, 0.04, 0.045, 0.96), TarotRenderer.DS_GILDED)

	var title_cy := title_r.position.y + title_r.size.y * 0.555
	# 标题两侧对称星芒细线
	var deco_col := Color(0.88, 0.74, 0.46, 0.84)
	for side: float in [-1.0, 1.0]:
		var sx0 := VIEW_W * 0.5 + side * 116.0
		var sx1 := VIEW_W * 0.5 + side * 168.0
		ci.draw_line(Vector2(sx0, title_cy - 6.0), Vector2(sx1, title_cy - 6.0), deco_col, 1.5, true)
		TarotRenderer.draw_diamond(ci, Vector2(sx0 - side * 5.0, title_cy - 6.0), 4.6, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_outlined(ci, f_black, Vector2(VIEW_W * 0.5, title_cy - 8.0), "灾厄竞速", 40, Color(0.98, 0.89, 0.66, 1.0), Color(0.06, 0.02, 0.015, 0.96), 2.8)
	TarotRenderer.draw_text_outlined(ci, f_caps, Vector2(VIEW_W * 0.5, title_cy + 27.0), "CALAMITY RACE", 15, Color(0.90, 0.78, 0.52, 0.98), Color(0.05, 0.02, 0.015, 0.92), 1.4)

	# 4. 左上倾斜古旧邮票锯齿票根（SEASON 01 / 限时试炼 · 真实羊皮纸纹 + 打孔齿边 + 复古虚线框）
	ci.draw_set_transform(Vector2(126.0, 228.0 + top), -0.155, Vector2.ONE)
	var tick_r := Rect2(-82.0, -41.0, 164.0, 82.0)
	var tick_poly := _build_perforated_ticket_poly(tick_r, 11, 5, 3.6)
	var tick_sh := PackedVector2Array()
	var tick_uvs := PackedVector2Array()
	var tick_cols := PackedColorArray()
	for p in tick_poly:
		tick_sh.append(p + Vector2(3.5, 6.5))
		var ux := lerpf(0.24, 0.76, (p.x - tick_r.position.x) / tick_r.size.x)
		var uy := lerpf(0.26, 0.74, (p.y - tick_r.position.y) / tick_r.size.y)
		tick_uvs.append(Vector2(ux, uy))
		tick_cols.append(Color(0.98, 0.94, 0.85, 0.99))
	ci.draw_colored_polygon(tick_sh, Color(0.0, 0.0, 0.0, 0.54))
	if tex_cta != null:
		ci.draw_polygon(tick_poly, tick_cols, tick_uvs, tex_cta)
	else:
		ci.draw_colored_polygon(tick_poly, Color(0.89, 0.84, 0.72, 0.98))
	var tick_closed := PackedVector2Array(tick_poly)
	tick_closed.append(tick_poly[0])
	ci.draw_polyline(tick_closed, Color(0.46, 0.36, 0.22, 0.88), 1.4, true)
	# 票根内部真正短虚线框
	var in_r := tick_r.grow(-8.5)
	var dash_col := Color(0.40, 0.30, 0.17, 0.54)
	for dx_i in range(12):
		var t0 := float(dx_i) / 12.0
		var t1 := (float(dx_i) + 0.55) / 12.0
		ci.draw_line(Vector2(lerpf(in_r.position.x, in_r.end.x, t0), in_r.position.y), Vector2(lerpf(in_r.position.x, in_r.end.x, t1), in_r.position.y), dash_col, 1.1)
		ci.draw_line(Vector2(lerpf(in_r.position.x, in_r.end.x, t0), in_r.end.y), Vector2(lerpf(in_r.position.x, in_r.end.x, t1), in_r.end.y), dash_col, 1.1)
	for dy_i in range(5):
		var t0 := float(dy_i) / 5.0
		var t1 := (float(dy_i) + 0.55) / 5.0
		ci.draw_line(Vector2(in_r.position.x, lerpf(in_r.position.y, in_r.end.y, t0)), Vector2(in_r.position.x, lerpf(in_r.position.y, in_r.end.y, t1)), dash_col, 1.1)
		ci.draw_line(Vector2(in_r.end.x, lerpf(in_r.position.y, in_r.end.y, t0)), Vector2(in_r.end.x, lerpf(in_r.position.y, in_r.end.y, t1)), dash_col, 1.1)
	TarotRenderer.draw_text_heavy_fit(ci, f_caps, Vector2(0.0, -14.0), "SEASON 01", 136.0, 15, Color(0.20, 0.15, 0.10, 1.0), 11, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 14.0), "限时试炼", 136.0, 22, Color(0.13, 0.09, 0.06, 1.0), 14, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 5. 右上古铜怀表（带链条、表冠、刻度盘与最佳纪录）
	var best_sec := float(career_stats.get("best_time", 0.0))
	var best_txt := "03:42 · S+"
	if best_sec > 1.0:
		var bm := int(best_sec) / 60
		var bs := int(best_sec) % 60
		best_txt = "%02d:%02d · S+" % [bm, bs]
	_draw_lobby_pocket_watch(ci, f_bold, f_black, Vector2(598.0, 242.0 + top), 74.0, best_txt, tex_cta)

	# 6. 三条灾厄阶梯条目（复用 ui_wager_bar_normal / crimson / golden_selected 高清底板）
	var omens: Array[Dictionary] = [
		{
			"tier": "厄兆 I",
			"title": "敌军移速 +35%",
			"badge": "速度试炼 · I阶",
			"icon": "eye",
			"tag_bg": Color(0.18, 0.17, 0.16, 0.92),
			"tag_rim": Color(0.62, 0.52, 0.34, 0.82),
			"tag_txt": Color(0.92, 0.87, 0.76, 0.98),
		},
		{
			"tier": "厄兆 II",
			"title": "全暗牌狂潮",
			"badge": "盲牌迷局 · II阶",
			"icon": "moon",
			"tag_bg": Color(0.30, 0.12, 0.12, 0.94),
			"tag_rim": Color(0.76, 0.46, 0.36, 0.85),
			"tag_txt": Color(0.96, 0.87, 0.74, 0.98),
		},
		{
			"tier": "厄兆 III",
			"title": "奖励倍率 2.5×",
			"badge": "终阶赏金 · 2.5×",
			"icon": "scale",
			"tag_bg": Color(0.28, 0.20, 0.10, 0.94),
			"tag_rim": Color(0.86, 0.66, 0.32, 0.92),
			"tag_txt": Color(0.98, 0.90, 0.68, 1.0),
		},
	]
	for oi in range(omens.size()):
		var om: Dictionary = omens[oi]
		var row := _lobby_omen_rect(oi, top)
		var is_sel := (oi == lobby_omen_idx)
		var is_hov := row.has_point(hover_pos)
		var draw_r := row.grow(3.0) if (is_hov and not is_sel) else row

		# 卡片深投影
		ci.draw_rect(Rect2(draw_r.position + Vector2(0.0, 6.0), draw_r.size), Color(0.0, 0.0, 0.0, 0.42), true)

		# 高清阶梯底板贴图：选中态金色火焰 / II 阶暗红 / I 阶黑曜
		if is_sel and tex_wager_gold != null:
			var glow_p := 0.74 + 0.26 * sin(anim_t * 3.8)
			var gold_r := draw_r.grow_individual(24.0, 22.0, 24.0, 22.0)
			ci.draw_texture_rect(tex_wager_gold, gold_r, false, Color(1.0 + 0.05 * glow_p, 1.0 + 0.03 * glow_p, 0.96, 1.0))
		elif oi == 1 and tex_wager_crim != null:
			var crim_r := draw_r.grow_individual(8.0, 9.0, 8.0, 9.0)
			ci.draw_texture_rect(tex_wager_crim, crim_r, false, Color(1.04, 1.02, 1.0, 1.0) if is_hov else Color.WHITE)
		elif tex_wager_norm != null:
			var norm_r := draw_r.grow_individual(8.0, 5.0, 8.0, 5.0)
			var n_tint := Color(1.05, 1.02, 0.97, 1.0) if is_hov else (Color(1.03, 0.98, 0.90, 1.0) if oi == 2 else Color.WHITE)
			ci.draw_texture_rect(tex_wager_norm, norm_r, false, n_tint)
		else:
			TarotRenderer.draw_ornate_panel(ci, draw_r, Color(0.12, 0.12, 0.14, 0.95), Color(0.08, 0.08, 0.10, 0.96), TarotRenderer.DS_GILDED)

		# 左侧暗区（0%~31%）：左缘封印火漆印 + 阶梯名（厄兆 I / II / III）
		var seal_c := Vector2(draw_r.position.x + 22.0, draw_r.get_center().y)
		if is_sel:
			ci.draw_circle(seal_c, 24.0, Color(0.98, 0.78, 0.32, 0.30))
		TarotRenderer.draw_wax_seal(ci, seal_c, 21.0 if is_sel else 18.0)

		var left_txt_c := Vector2(draw_r.position.x + draw_r.size.x * 0.198, draw_r.get_center().y)
		if is_sel:
			# 选中态左区鎏金较亮，叠一层柔和深棕暗影托底确保文字极高对比度
			ci.draw_set_transform(left_txt_c, 0.0, Vector2(1.0, 0.42))
			ci.draw_circle(Vector2.ZERO, 66.0, Color(0.09, 0.045, 0.015, 0.46))
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var left_col := Color(1.0, 0.95, 0.78, 1.0) if is_sel else Color(0.95, 0.90, 0.80, 1.0)
		TarotRenderer.draw_text_outlined(ci, f_black, left_txt_c, str(om["tier"]), 24, left_col, Color(0.05, 0.025, 0.01, 0.98), 2.8 if is_sel else 2.2)

		# 右侧羊皮纸主区（33%~97%）：深渊墨高对比度文案 + 复古小铭牌 + 古铜密徽
		var right_x := draw_r.position.x + draw_r.size.x * 0.355
		var emblem_c := Vector2(draw_r.end.x - 58.0, draw_r.get_center().y)
		var max_tw := (emblem_c.x - 36.0) - right_x
		var title_str := str(om["title"])
		var title_sz := f_black.get_string_size(title_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
		var title_cx := right_x + minf(title_sz.x * 0.5, max_tw * 0.5)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(title_cx, draw_r.position.y + draw_r.size.y * 0.36), title_str, max_tw, 24, Color(0.11, 0.08, 0.05, 1.0), 15, 0.0)

		# 紧凑复古暗底小铭牌（高对比度衬托阶梯效果）
		var badge_str := str(om["badge"])
		var badge_w := clampf(f_bold.get_string_size(badge_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 28.0, 118.0, 178.0)
		var badge_r := Rect2(right_x, draw_r.position.y + draw_r.size.y * 0.57, badge_w, 25.0)
		TarotRenderer.draw_bordered_pill(ci, badge_r, om["tag_bg"], om["tag_rim"], 1.3, 1.0)
		TarotRenderer.draw_diamond(ci, Vector2(badge_r.position.x + 12.0, badge_r.get_center().y), 3.6, om["tag_rim"])
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(badge_r.get_center().x + 6.0, badge_r.get_center().y), badge_str, badge_r.size.x - 24.0, 13, om["tag_txt"], 10, 0.0)

		# 右侧精细古铜密徽（在羊皮纸上采用深铜墨色 + 暖金提亮，清晰度极高）
		var emb_col := Color(0.38, 0.25, 0.11, 0.94) if is_sel else Color(0.32, 0.24, 0.15, 0.88)
		var emb_hi := Color(0.88, 0.68, 0.32, 0.92) if is_sel else Color(0.68, 0.55, 0.34, 0.72)
		ci.draw_arc(emblem_c, 28.0, 0.0, TAU, 28, Color(emb_col.r, emb_col.g, emb_col.b, 0.24), 1.1, true)
		_draw_omen_emblem(ci, emblem_c, str(om["icon"]), emb_col, emb_hi)

		# 选中态右上角复古鎏金标签（SELECTED · 已选中）
		if is_sel:
			var sel_tag := Rect2(draw_r.end.x - 146.0, draw_r.position.y - 16.0, 134.0, 23.0)
			TarotRenderer.draw_torn_paper_rect(ci, sel_tag, Color(0.96, 0.89, 0.72, 0.99), Color(0.72, 0.52, 0.22, 0.96), 41 + oi * 7, 1.8, Vector2(1.0, 3.0), 1.0, true)
			TarotRenderer.draw_text_heavy_fit(ci, f_bold, sel_tag.get_center(), "SELECTED · 已选中", sel_tag.size.x - 10.0, 10, Color(0.14, 0.09, 0.05, 1.0), 8, 0.0)

	# 7. 全服排名哥特雕花铭牌（ui_gothic_tag_plaque.png）
	var rank_r := Rect2(124.0, 804.0 + top, 472.0, 114.0)
	if tex_tag != null:
		ci.draw_texture_rect(tex_tag, Rect2(rank_r.position + Vector2(0.0, 5.0), rank_r.size), false, Color(0.0, 0.0, 0.0, 0.52))
		ci.draw_texture_rect(tex_tag, rank_r, false, Color(1.02, 0.98, 0.92, 1.0))
	else:
		TarotRenderer.draw_bordered_pill(ci, Rect2(154.0, 822.0 + top, VIEW_W - 308.0, 58.0), Color(0.10, 0.105, 0.12, 0.94), TarotRenderer.DS_GILDED, 1.8, 1.0)
	var cw := int(career_stats.get("wins", 0))
	var cm := int(career_stats.get("matches", 0))
	var rank_txt := "全服排名 #128 · 前 5%" if cm <= 0 else "全服排名 #128 · 生涯 %d胜/%d战" % [cw, cm]
	var rank_c := rank_r.get_center()
	TarotRenderer.draw_diamond(ci, rank_c + Vector2(-132.0, 0.0), 3.8, Color(0.86, 0.72, 0.44, 0.85))
	TarotRenderer.draw_diamond(ci, rank_c + Vector2(132.0, 0.0), 3.8, Color(0.86, 0.72, 0.44, 0.85))
	TarotRenderer.draw_text_outlined(ci, f_bold, rank_c, rank_txt, 20, Color(0.95, 0.86, 0.64, 1.0), Color(0.04, 0.03, 0.02, 0.96), 1.8)

	# 8. 底部撕裂羊皮主按钮 + 右侧高清绯红火漆印（ui_torn_parchment_cta.png + ui_wax_seal_crimson.png）
	var cta_r := BTN_LOBBY_START
	var cta_h := cta_r.has_point(hover_pos)
	var cta_draw := cta_r.grow(3.0) if cta_h else cta_r
	var cta_tex_r := cta_draw.grow_individual(34.0, 26.0, 34.0, 26.0)
	if tex_cta != null:
		ci.draw_texture_rect(tex_cta, Rect2(cta_tex_r.position + Vector2(0.0, 8.0), cta_tex_r.size), false, Color(0.0, 0.0, 0.0, 0.50))
		ci.draw_texture_rect(tex_cta, cta_tex_r, false, Color(1.06, 1.03, 0.98, 1.0) if cta_h else Color(0.99, 0.97, 0.93, 1.0))
	else:
		TarotRenderer.draw_torn_paper_rect(ci, cta_draw, Color(0.90, 0.85, 0.73, 0.98), Color(0.46, 0.36, 0.20, 0.85), 73, 4.2)

	# 左侧立体黄铜铆钉（1:1 呼应设计稿左侧铆钉细节）
	var rivet_c := Vector2(cta_draw.position.x + 28.0, cta_draw.get_center().y)
	ci.draw_circle(rivet_c + Vector2(1.0, 2.0), 6.2, Color(0.0, 0.0, 0.0, 0.38))
	ci.draw_circle(rivet_c, 5.8, Color(0.54, 0.41, 0.21, 1.0))
	ci.draw_arc(rivet_c, 5.8, 0.0, TAU, 16, Color(0.30, 0.22, 0.11, 0.92), 1.2, true)
	ci.draw_circle(rivet_c + Vector2(-1.6, -1.6), 2.0, Color(0.95, 0.86, 0.62, 0.82))

	# 主 CTA 文字（高对比度深渊墨色 + 副标题拉丁铭文）
	TarotRenderer.draw_text_heavy_fit(ci, f_black, cta_draw.get_center() + Vector2(-14.0, -7.0), "压秒开局 · 发起竞速", cta_draw.size.x - 108.0, 28, Color(0.11, 0.08, 0.05, 1.0), 18, 0.0)
	TarotRenderer.draw_text_fit(ci, f_caps, cta_draw.get_center() + Vector2(-14.0, 20.0), "INSTANT START · CALAMITY RACE", cta_draw.size.x - 124.0, 11, Color(0.32, 0.22, 0.13, 0.90), 9, 0.0)

	# 右侧骑缝高清绯红火漆印
	TarotRenderer.draw_wax_seal(ci, Vector2(cta_draw.end.x - 10.0, cta_draw.get_center().y + 2.0), 36.0)

	# 9. 底部五槽主城导航栏（高亮第 4 槽「竞速」）+ 柔和顶线金辉
	TarotRenderer.draw_hub_nav_bar(ci, font, 3, VIEW_W, VIEW_H, anim_t)
	var nav_sr := TarotRenderer.hub_nav_slot_rect(3, VIEW_W, VIEW_H)
	var glow_pulse := 0.78 + 0.22 * sin(anim_t * 3.0)
	ci.draw_set_transform(Vector2(nav_sr.get_center().x, nav_sr.position.y + 2.0), 0.0, Vector2(1.0, 0.24))
	ci.draw_circle(Vector2.ZERO, 62.0, Color(0.95, 0.78, 0.40, 0.14 * glow_pulse))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_sanctum_backdrop(ci: CanvasItem, vfx_node: RefCounted, dim_alpha: float) -> void:
	var bg := TarotRenderer.get_tex("res://assets/race/bg_sanctum.png")
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/race_sanctum_bg.png")
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg != null:
		TarotRenderer.draw_tex_aspect_fill(ci, bg, Rect2(0, 0, VIEW_W, VIEW_H), Color(1.06, 1.03, 0.98, 1.0), 0.45, 1.0)
	ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.016, 0.014, dim_alpha), true)
	if vfx_node != null and vfx_node.has_method("draw_background_fx"):
		vfx_node.draw_background_fx(ci, VIEW_W, VIEW_H, anim_t, 5, 24)

# ── 1. 田忌赛马选座驾界面（破框精绘塔罗大卡）────────────────────────────────────
func _draw_mount_pick(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float) -> void:
	_draw_sanctum_backdrop(ci, vfx_node, 0.16)
	var top := top_safe_lift

	# 顶部星盘标题与图标化黄铜沙漏倒计时铭牌
	var disp_f: Font = _font_display if _font_display != null else font
	var r_roman := ROMAN_NUMS[clampi(round_idx + 1, 1, 3)]
	TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(VIEW_W * 0.5, 84.0 + top), "第 %s 轮 · 星轨择骑" % r_roman, 32, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 2.8)
	var cd_sec := maxi(0, int(ceilf(pick_timer)))
	var cd_urgent := cd_sec <= 3
	# 严格贴合 ui_btn_brass 4.9:1 比例（196×40），杜绝按钮压扁变形
	var cd_box := Rect2(VIEW_W * 0.5 - 98.0, 118.0 + top, 196.0, 40.0)
	TarotRenderer.draw_ornate_button(ci, cd_box, disp_f, "", 20, "crimson" if cd_urgent else "bronze", true, 0.45 if cd_urgent else 0.15)
	_draw_icon_hourglass(ci, Vector2(cd_box.get_center().x - 24.0, cd_box.get_center().y), 8.5, CardData.COL_GOLD_BRIGHT if not cd_urgent else Color(1.0, 0.72, 0.68, 1.0))
	TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(cd_box.get_center().x + 14.0, cd_box.get_center().y), "%ds" % cd_sec, 21, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 2.0)

	# 鎏金雕花卷轴提示带（展示规则或星轨生涯胜场纪录）
	var scroll_bar := Rect2(36.0, 322.0, VIEW_W - 72.0, 46.0)
	TarotRenderer.draw_inscription_banner(ci, scroll_bar, Color(1.08, 1.02, 0.92, 1.0), 0.98)
	var career_m := int(career_stats.get("matches", 0))
	var career_w := int(career_stats.get("wins", 0))
	var tip_line := "仅余终战座驾 · 点击即刻启程" if round_idx == TOTAL_ROUNDS - 1 else (
		"择一座驾 · 生涯 %d 胜 / %d 战" % [career_w, career_m] if career_m > 0 else "择一座驾，每骑仅可出战一轮"
	)
	TarotRenderer.draw_text_fit(ci, font, scroll_bar.get_center(), tip_line, scroll_bar.size.x - 56.0, 18, CardData.COL_GOLD_BRIGHT, 11, 0.8)

	# 三档破框精绘塔罗座驾大卡（错峰弹性上浮入场 + 锁定回弹震动）
	var me: Dictionary = racers[0]
	var used: Array = me["used_mounts"]
	for m_i in range(MOUNTS.size()):
		var m: Dictionary = MOUNTS[m_i]
		var r := _mount_card_rect(m_i)
		var is_chosen := int(me["mount_idx"]) == m_i
		# 锁定座驾时已写入 used_mounts。本轮仍需保持原画明度，下一轮才盖封印。
		var is_used := used.has(m_i) and not is_chosen
		var is_hov := (not is_used and not bool(me["picked"]) and r.has_point(hover_pos))
		var ent := clampf((state_enter_t - float(m_i) * 0.075) / 0.36, 0.0, 1.0)
		var ease_ent := 1.0 - pow(1.0 - ent, 3.0)
		var slide_y := (1.0 - ease_ent) * 42.0
		var lock_pop := 0.0
		if mount_lock_t > 0.0 and mount_lock_idx == m_i:
			var lu := 1.0 - clampf(mount_lock_t / 0.55, 0.0, 1.0)
			lock_pop = sin(lu * PI) * 10.0
		if is_hov or is_chosen:
			r.position.y -= 12.0
		r.position.y += slide_y - lock_pop
		_draw_mount_tarot_card(ci, font, r, m, is_used, is_chosen, is_hov, hover_pos)

	# 锁骑爆发星芒与双层冲击波
	for pt: Dictionary in fx_particles:
		var u := clampf(float(pt["t"]) / maxf(0.01, float(pt["max_t"])), 0.0, 1.0)
		var pc: Color = pt["col"]
		ci.draw_circle(pt["pos"], float(pt["r"]) * (0.45 + 0.55 * u), Color(pc.r, pc.g, pc.b, u * 0.94))
	for br: Dictionary in fx_bursts:
		var u := 1.0 - clampf(float(br["t"]) / maxf(0.01, float(br["max_t"])), 0.0, 1.0)
		var col: Color = br["col"]
		ci.draw_arc(br["pos"], lerpf(float(br["r0"]), float(br["r1"]), u), 0.0, TAU, 32, Color(col.r, col.g, col.b, (1.0 - u) * 0.90), 3.2)

	# 起手 8 张星轨手牌预览（带悬停邻牌退让，可悬停看清每张道具卡完整油画与全名！）
	var ph: Array = me["hand"]
	hover_hand_i = -1
	for hi in range(ph.size() - 1, -1, -1):
		if _hand_hit_rect(hi, ph.size(), 756.0).has_point(hover_pos):
			hover_hand_i = hi
			break

	TarotRenderer.draw_text_outlined(ci, font, Vector2(360, 730), "起手  %d  张" % ph.size(), 18, CardData.COL_UI_TEXT, CardData.COL_INK, 2)

	_draw_hand_row(ci, font, ph, 756.0, hover_pos, false)
	_draw_pick_roster_strip(ci, font)
	_draw_side_helper_buttons(ci, font, hover_pos)
	_draw_toasts(ci, font, top_safe_lift)

func _draw_mount_tarot_card(ci: CanvasItem, font: Font, r: Rect2, m: Dictionary, is_used: bool, is_chosen: bool, is_hov: bool, hover_pos: Vector2) -> void:
	var ac: Color = m["accent"]
	var art_str := str(m["art"])
	var full_art_tex := TarotRenderer.get_tex(art_str) if art_str.begins_with("res://") else null
	var arch_frame := TarotRenderer.get_tex("res://assets/race/mount_frame_arch.png")
	var card_tint := CardData.COL_UI_TEXT.darkened(0.26) if is_used else Color.WHITE
	# 立体深柔影与选中/悬停哥特弧光背晕
	if is_chosen or is_hov:
		ci.draw_circle(r.get_center(), r.size.x * 0.64, Color(ac.r, ac.g, ac.b, 0.24 if is_chosen else 0.14))
	var sh := Rect2(r.position + Vector2(0.0, 9.0), r.size)
	if arch_frame != null:
		ci.draw_texture_rect(arch_frame, sh, false, Color(0.0, 0.0, 0.0, 0.56))
	else:
		ci.draw_rect(sh, Color(0.0, 0.0, 0.0, 0.54), true)

	# 1. 神兽立绘收入哥特花窗内腔（微缩 5px 贴合外框轮廓，绝不漏出方角！）
	var art_rect := r.grow(-5.0) if arch_frame != null else r
	if full_art_tex != null:
		TarotRenderer.draw_tex_aspect_fill(ci, full_art_tex, art_rect, card_tint, 0.44, 1.0)
	else:
		var base_tex := TarotRenderer.get_tex(str(m["card_base"]))
		if base_tex != null:
			ci.draw_texture_rect(base_tex, art_rect, false, card_tint)

	# 2. 底部柔和墨色丝绒渐变暗化带（收在内框以内，自然承托卡名与双指标）
	var foot := Rect2(art_rect.position.x + 2.0, r.position.y + r.size.y * 0.58, art_rect.size.x - 4.0, r.size.y * 0.32)
	var c_clear := Color(0.03, 0.024, 0.02, 0.0)
	var c_mid := Color(0.03, 0.024, 0.02, 0.84)
	var c_dark := Color(0.025, 0.02, 0.016, 0.96)
	var mid_y := foot.position.y + foot.size.y * 0.36
	ci.draw_polygon(
		PackedVector2Array([foot.position, Vector2(foot.end.x, foot.position.y), Vector2(foot.end.x, mid_y), Vector2(foot.position.x, mid_y)]),
		PackedColorArray([c_clear, c_clear, c_mid, c_mid])
	)
	ci.draw_rect(Rect2(foot.position.x, mid_y, foot.size.x, foot.end.y - mid_y), c_dark, true)

	# 3. 覆盖真正的哥特三叶尖拱浑天仪手绘花窗框（三档品阶各自区分暖鎏金/星夜蓝金/霜银古铜色调！）
	if arch_frame != null:
		var frame_tint := Color(1.10, 1.03, 0.88, 1.0) if m["id"] == "upper" else (Color(0.92, 1.04, 1.16, 1.0) if m["id"] == "middle" else Color(0.95, 0.97, 1.04, 1.0))
		if is_used:
			frame_tint = frame_tint.darkened(0.32)
		elif is_chosen or is_hov:
			frame_tint = frame_tint.lightened(0.10)
		ci.draw_texture_rect(arch_frame, r, false, frame_tint)
	else:
		_draw_chamfer_frame(ci, r, 10.0, ac if not is_used else CardData.COL_BRASS, 2.2)

	# 4. 顶部中轴专属哥特六角菱盾品阶徽章（跨骑在顶部四叶花窗中轴，取代生硬左上黑块！）
	var disp_f: Font = _font_display if _font_display != null else font
	var tier_label := "出战" if is_chosen else str(m["tier"])
	var crest_c := Vector2(r.get_center().x, r.position.y + 18.0)
	var crest_fill := Color(0.46, 0.10, 0.08, 0.98) if is_chosen else (Color(0.24, 0.16, 0.06, 0.96) if m["id"] == "upper" else (Color(0.08, 0.16, 0.24, 0.96) if m["id"] == "middle" else Color(0.14, 0.14, 0.16, 0.96)))
	var crest_rim := CardData.COL_GOLD_BRIGHT if (is_chosen or m["id"] == "upper") else (ac if not is_used else CardData.COL_BRASS)
	_draw_gothic_crest_pill(ci, crest_c, 36.0, 13.5, crest_fill.darkened(0.28 if is_used else 0.0), crest_rim)
	TarotRenderer.draw_text_outlined(ci, disp_f, crest_c, tier_label, 14, CardData.COL_GOLD_BRIGHT if not is_used else CardData.COL_UI_MUTED, Color(0.03, 0.015, 0.01, 0.98), 1.6)

	# 5. 底部内窗典雅粗宋真名 + 对称细金饰线 + 图标化双指标（安放在下框金线正上方，绝不压底部星盘！）
	var name_y := r.end.y - 76.0
	TarotRenderer.draw_fade_rule(ci, Vector2(r.get_center().x, name_y - 16.0), r.size.x * 0.56, Color(ac.r, ac.g, ac.b, 0.52 if not is_used else 0.20))
	TarotRenderer.draw_diamond(ci, Vector2(r.get_center().x, name_y - 16.0), 3.0, Color(ac.r, ac.g, ac.b, 0.78 if not is_used else 0.28))
	TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(r.get_center().x, name_y), str(m["name"]), 21, CardData.COL_GOLD_BRIGHT if not is_used else CardData.COL_UI_MUTED, Color(0.03, 0.02, 0.01, 0.98), 2.2)

	var stat_y := r.end.y - 50.0
	var stat_col := CardData.COL_IVORY_LIGHT if not is_used else CardData.COL_UI_MUTED
	var ico_col := ac if not is_used else CardData.COL_UI_MUTED
	_draw_icon_wing(ci, Vector2(r.get_center().x - 52.0, stat_y), 7.2, ico_col)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(r.get_center().x - 24.0, stat_y), "%.1f" % float(m["base_speed"]), 16, stat_col, Color(0.02, 0.01, 0.01, 0.98), 1.6)
	ci.draw_circle(Vector2(r.get_center().x + 5.0, stat_y), 1.8, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.65))
	_draw_icon_cards_mini(ci, Vector2(r.get_center().x + 24.0, stat_y), 6.8, ico_col)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(r.get_center().x + 47.0, stat_y), "%d" % int(m["max_hand"]), 16, stat_col, Color(0.02, 0.01, 0.01, 0.98), 1.6)

	# 6. 悬停/选中全息流光 + 柔和切角鎏金呼吸冠饰（告别直方白框！）
	if not is_used and (is_hov or is_chosen):
		var tilt := Vector2(clampf((hover_pos.x - r.get_center().x) / 90.0, -1.0, 1.0), 0.0)
		TarotRenderer.draw_card_holo_foil(ci, art_rect, tilt, anim_t, m["id"] == "upper", true, 0.88)
	if is_chosen or is_hov:
		var gp := (0.72 + 0.28 * sin(anim_t * 4.8)) if is_chosen else 0.55
		_draw_chamfer_frame(ci, r.grow(1.5), 14.0, Color(ac.r, ac.g, ac.b, 0.36 * gp), 4.5)
		_draw_chamfer_frame(ci, r.grow(0.5), 13.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, gp), 1.8)
	elif is_used:
		ci.draw_rect(art_rect, Color(CardData.COL_INK, 0.44))
		var seal_c := r.get_center() + Vector2(0.0, -12.0)
		var wax_tex := TarotRenderer.get_tex("res://assets/race/ui_used_wax_seal.png")
		# 次轮入场火漆封印砸落盖章弹性动画（前 0.36s 由 1.38x 砸落至 1.0x）
		var stamp_u := clampf((state_enter_t - 0.14) / 0.28, 0.0, 1.0)
		var stamp_sc := lerpf(1.38, 1.0, 1.0 - pow(1.0 - stamp_u, 3.0))
		var stamp_a := clampf(stamp_u * 2.4, 0.0, 1.0)
		if wax_tex != null:
			var seal_sz := 156.0 * stamp_sc
			var seal_r := Rect2(seal_c - Vector2(seal_sz * 0.5, seal_sz * 0.5), Vector2(seal_sz, seal_sz))
			ci.draw_texture_rect(wax_tex, seal_r, false, Color(1.0, 1.0, 1.0, stamp_a))
			# 直接将“已出战”精准嵌入原画自带的手绘暗红金边丝绒飘带正中（y=70.8%），删掉多余程序红胶囊！
			TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(seal_c.x, seal_r.position.y + seal_sz * 0.708), "已 出 战", clampi(roundi(14.5 * stamp_sc), 12, 20), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, stamp_a), Color(0.04, 0.01, 0.01, 0.98 * stamp_a), 1.8)
		else:
			ci.draw_circle(seal_c + Vector2(0.0, 3.0), 31.0 * stamp_sc, Color(0.0, 0.0, 0.0, 0.62 * stamp_a))
			TarotRenderer.draw_wax_seal(ci, seal_c, 29.0 * stamp_sc)
			TarotRenderer.draw_text_outlined(ci, disp_f, seal_c + Vector2(0.0, 42.0), "已 出 战", 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, stamp_a), Color(0.04, 0.01, 0.01, 0.98 * stamp_a), 1.8)

func _draw_pick_roster_strip(ci: CanvasItem, font: Font) -> void:
	var row_y := 966.0
	var bw := 152.0
	var gap := 16.0
	var sx := (VIEW_W - (bw * 4.0 + gap * 3.0)) * 0.5
	for i in range(racers.size()):
		var r: Dictionary = racers[i]
		var box := Rect2(sx + float(i) * (bw + gap), row_y, bw, 110.0)
		var is_ready := bool(r["picked"])
		var av := Vector2(box.get_center().x, box.position.y + 32.0)
		_draw_racer_avatar(ci, font, av, 30.0, r, 0)
		var ink := CardData.COL_UI_PRIMARY if bool(r["is_player"]) else CardData.COL_UI_TEXT
		TarotRenderer.draw_text_outlined(ci, font, av + Vector2(0, 52), str(r["name"]), 18, ink, CardData.COL_INK, 2)
		var status := "已锁定" if is_ready else "择骑中"
		if round_idx > 0:
			status += " · %d 分" % int(r["total_pts"])
		TarotRenderer.draw_text_outlined(ci, font, av + Vector2(0, 78), status, 15, CardData.COL_UI_PRIMARY if is_ready else CardData.COL_UI_TEXT, CardData.COL_INK, 2)

# ── 2. 竖屏实时飞行竞速（穿云视差 + 极速风线 + 活体神兽尾迹 + 丝滑弹簧手牌）─────
func _draw_racing(ci: CanvasItem, font: Font, hover_pos: Vector2, _vfx_node: RefCounted, top_safe_lift: float) -> void:
	var me: Dictionary = racers[0]
	var prog := clampf(float(me["dist"]) / TRACK_DIST, 0.0, 1.0)
	var speed_ratio := clampf((float(me["speed"]) - 14.5) / 14.0, 0.0, 1.35)
	var boosting_me := float(me["boost_t"]) > 0.0 or float(me["elixir_t"]) > 0.0
	var shake_off := Vector2.ZERO
	if cam_shake_t > 0.0:
		var sk := cam_shake_amp * clampf(cam_shake_t / 0.24, 0.0, 1.0)
		shake_off = Vector2(sin(anim_t * 68.0) * sk, cos(anim_t * 53.0) * sk * 0.75)

	# 1. 高清《星轨穿云天穹》严格等比 9:16 零畸变长卷推进（顶部浑天仪绝对正圆！）
	var track_bg := TarotRenderer.get_tex("res://assets/race/bg_track.png")
	if track_bg == null:
		track_bg = TarotRenderer.get_tex("res://assets/ui/race_track_bg.png")
	if track_bg != null:
		var tw := float(track_bg.get_width())
		var th := float(track_bg.get_height())
		var target_asp := VIEW_W / VIEW_H
		var boost_zoom := 0.030 * boost_vignette
		var win_h := th * (0.80 - boost_zoom)
		var win_w := minf(tw, win_h * target_asp)
		win_h = win_w / target_asp
		var src_x := (tw - win_w) * 0.5
		var src_y := lerpf(th - win_h, 0.0, prog)
		ci.draw_texture_rect_region(track_bg, Rect2(shake_off, Vector2(VIEW_W, VIEW_H)), Rect2(src_x, src_y, win_w, win_h), Color(1.06, 1.04, 1.0, 1.0))
	else:
		ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.06, 0.09, 0.13, 1.0), true)

	# 1b. 三层近景高速穿云雾带（制造强烈高空破云俯冲视差！）
	for cl: Dictionary in sky_clouds:
		var cp := Vector2(float(cl["x"]), float(cl["y"])) + shake_off * 0.6
		var rx := float(cl["rx"])
		var ry := float(cl["ry"])
		var ca := float(cl["alpha"]) * (1.25 if boosting_me else 1.0)
		var c_col := Color(0.74, 0.68, 0.56, ca) if bool(cl["warm"]) else Color(0.28, 0.42, 0.62, ca)
		if cp.y + ry >= 0.0 and cp.y - ry <= 875.0:
			ci.draw_set_transform(cp, 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
			ci.draw_circle(Vector2.ZERO, rx, Color(c_col.r, c_col.g, c_col.b, ca * 0.45))
			ci.draw_circle(Vector2(rx * 0.22, -rx * 0.10), rx * 0.68, Color(c_col.r, c_col.g, c_col.b, ca * 0.65))
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 1c. 破风速度流线 + 冲刺态边缘极速光带（Warp Speed Lines）
	for ws: Dictionary in wind_streaks:
		var wp := Vector2(float(ws["x"]), float(ws["y"])) + shake_off * 0.4
		var is_e := bool(ws["edge"])
		if wp.y > 872.0:
			continue
		var wl := float(ws["len"]) * (0.95 + speed_ratio * 0.85 + boost_vignette * 1.15)
		var y0 := maxf(0.0, wp.y - wl)
		var y1 := minf(870.0, wp.y)
		if y1 <= y0 + 2.0:
			continue
		var wa := (0.14 + speed_ratio * 0.16 + boost_vignette * (0.34 if is_e else 0.14))
		var wcol := CardData.COL_GOLD_BRIGHT if (bool(ws["gold"]) and boost_vignette > 0.15) else Color(0.72, 0.88, 1.0, 1.0)
		ci.draw_line(Vector2(wp.x, y0), Vector2(wp.x, y1), Color(wcol.r, wcol.g, wcol.b, wa), 2.2 if (is_e and boost_vignette > 0.2) else 1.2)

	if boost_vignette > 0.02:
		# 冲刺态左右边缘炽金速度光晕
		var bv := boost_vignette * (0.20 + 0.06 * sin(anim_t * 14.0))
		ci.draw_polygon(
			PackedVector2Array([Vector2(0, 0), Vector2(64, 0), Vector2(64, 870), Vector2(0, 870)]),
			PackedColorArray([Color(1.0, 0.82, 0.36, bv), Color(1.0, 0.82, 0.36, 0.0), Color(1.0, 0.82, 0.36, 0.0), Color(1.0, 0.82, 0.36, bv)])
		)
		ci.draw_polygon(
			PackedVector2Array([Vector2(VIEW_W, 0), Vector2(VIEW_W - 64, 0), Vector2(VIEW_W - 64, 870), Vector2(VIEW_W, 870)]),
			PackedColorArray([Color(1.0, 0.82, 0.36, bv), Color(1.0, 0.82, 0.36, 0.0), Color(1.0, 0.82, 0.36, 0.0), Color(1.0, 0.82, 0.36, bv)])
		)
	if final_sprint_alpha > 0.02:
		# 最后 120m 终局冲刺红金心跳氛围流光
		var sv := final_sprint_alpha * (0.16 + 0.09 * sin(anim_t * 10.5))
		var sc_sp := Color(0.95, 0.28, 0.20, sv)
		ci.draw_polygon(
			PackedVector2Array([Vector2(0, 0), Vector2(72, 0), Vector2(72, 870), Vector2(0, 870)]),
			PackedColorArray([sc_sp, Color(sc_sp.r, sc_sp.g, sc_sp.b, 0.0), Color(sc_sp.r, sc_sp.g, sc_sp.b, 0.0), sc_sp])
		)
		ci.draw_polygon(
			PackedVector2Array([Vector2(VIEW_W, 0), Vector2(VIEW_W - 72, 0), Vector2(VIEW_W - 72, 870), Vector2(VIEW_W, 870)]),
			PackedColorArray([sc_sp, Color(sc_sp.r, sc_sp.g, sc_sp.b, 0.0), Color(sc_sp.r, sc_sp.g, sc_sp.b, 0.0), sc_sp])
		)

	# 1d. 四条纵向微光星轨脉冲丝线（严格对齐 4 位骑手的实际 lane_x：[178, 308, 438, 566]，绝不偏移穿翼！）
	for li in range(racers.size()):
		var lx := float(racers[li]["lane_x"]) + shake_off.x * 0.5
		var la := 0.10 + (0.09 if li == 0 else 0.0) + boost_vignette * 0.10
		ci.draw_line(Vector2(lx, 110.0 + top_safe_lift), Vector2(lx, 862.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, la), 1.3)
		var pulse_y := fmod(scroll_dist * PIXELS_PER_METER + float(li) * 185.0, 740.0) + 118.0
		if pulse_y < 855.0:
			ci.draw_line(Vector2(lx, maxf(114.0, pulse_y - 44.0)), Vector2(lx, pulse_y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.38 + boost_vignette * 0.3), 2.0)

	for m: Dictionary in stardust_motes:
		var mp := Vector2(float(m["x"]), float(m["y"])) + shake_off * 0.4
		var mr := float(m["r"])
		var ma := (0.30 + 0.22 * sin(anim_t * 3.0 + float(m["phase"]))) * (1.45 if boosting_me else 1.0)
		ci.draw_circle(mp, mr * 1.8, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ma * 0.32))
		ci.draw_circle(mp, mr, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ma))
		var tail_l := (20.0 + speed_ratio * 42.0 + boost_vignette * 28.0) * float(m["spd"])
		ci.draw_line(mp - Vector2(0.0, minf(mp.y, tail_l)), mp, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ma * 0.52), 1.4)

	# 1e. 25m 飞掠距离路标菱钻 + 严格等比零畸变的 250m/500m/750m 星门与 1000m 终点拱门
	var gate_sup_tex := TarotRenderer.get_tex("res://assets/race/gate_supply.png")
	var gate_fin_tex := TarotRenderer.get_tex("res://assets/race/gate_finish.png")
	var first_mark := floorf((float(me["dist"]) - 18.0) / 25.0) * 25.0
	var mark_m := maxf(25.0, first_mark)
	while mark_m <= float(me["dist"]) + 38.0 and mark_m <= TRACK_DIST:
		var my := 616.0 - (mark_m - float(me["dist"])) * PIXELS_PER_METER + shake_off.y
		if my >= 116.0 + top_safe_lift and my <= 858.0:
			var is_cp := CHECKPOINTS.has(mark_m)
			var is_fin := is_equal_approx(mark_m, TRACK_DIST)
			if is_fin:
				if gate_fin_tex != null:
					var gw := 600.0
					var gh := gw / (float(gate_fin_tex.get_width()) / maxf(1.0, float(gate_fin_tex.get_height())))
					ci.draw_texture_rect(gate_fin_tex, Rect2(392.0 - gw * 0.5, my - gh * 0.5, gw, gh), false, Color(1.06, 1.04, 1.0, 0.96))
				else:
					TarotRenderer.draw_fade_rule(ci, Vector2(392.0, my), 540.0, CardData.COL_GOLD_BRIGHT)
				var fin_pill := Rect2(252.0, my - 34.0, 280.0, 28.0)
				TarotRenderer.draw_sleek_pill(ci, fin_pill, Color(0.22, 0.07, 0.06, 0.94), CardData.COL_GOLD_BRIGHT, 1.0)
				TarotRenderer.draw_text_outlined(ci, font, fin_pill.get_center(), "✦  苍穹终点 · %dm  ✦" % int(TRACK_DIST), 15, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.01, 0.01, 0.98), 1.8)
			elif is_cp:
				if gate_sup_tex != null:
					var gw2 := 588.0
					var gh2 := gw2 / (float(gate_sup_tex.get_width()) / maxf(1.0, float(gate_sup_tex.get_height())))
					ci.draw_texture_rect(gate_sup_tex, Rect2(392.0 - gw2 * 0.5, my - gh2 * 0.5, gw2, gh2), false, Color(1.04, 1.04, 1.08, 0.94))
				else:
					TarotRenderer.draw_fade_rule(ci, Vector2(392.0, my), 520.0, CardData.COL_STORM)
				var cp_pill := Rect2(506.0, my - 28.0, 174.0, 24.0)
				TarotRenderer.draw_sleek_pill(ci, cp_pill, Color(0.07, 0.14, 0.22, 0.92), CardData.COL_STORM, 0.96)
				TarotRenderer.draw_text_outlined(ci, font, cp_pill.get_center(), "✦ 星门 +3 (%dm)" % int(mark_m), 13, CardData.COL_IVORY_LIGHT, Color(0.02, 0.04, 0.08, 0.96), 1.4)
			elif int(mark_m) % 50 == 0:
				TarotRenderer.draw_fade_rule(ci, Vector2(392.0, my), 440.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.22))
				TarotRenderer.draw_diamond(ci, Vector2(116.0, my), 4.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65))
				TarotRenderer.draw_diamond(ci, Vector2(674.0, my), 4.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65))
			else:
				TarotRenderer.draw_diamond(ci, Vector2(116.0, my), 2.5, Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.45))
				TarotRenderer.draw_diamond(ci, Vector2(674.0, my), 2.5, Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.45))
		mark_m += 25.0

	# 1f. 神兽尾迹与爆发星芒粒子（在骑手下层铺出耀眼星轨拖尾！）
	for pt: Dictionary in fx_particles:
		var u := clampf(float(pt["t"]) / maxf(0.01, float(pt["max_t"])), 0.0, 1.0)
		var pp: Vector2 = (pt["pos"] as Vector2) + shake_off
		if pp.y > 872.0:
			continue
		var pr := float(pt["r"]) * (0.45 + 0.55 * u)
		var pc: Color = pt["col"]
		if str(pt.get("kind", "")) == "trail":
			var pv: Vector2 = pt["vel"]
			ci.draw_line(pp, pp - pv * 0.045, Color(pc.r, pc.g, pc.b, u * 0.55), pr * 0.9)
		ci.draw_circle(pp, pr * 1.9, Color(pc.r, pc.g, pc.b, u * 0.24))
		ci.draw_circle(pp, pr, Color(pc.r, pc.g, pc.b, u * 0.92))

	# 2. 绘制 4 位活体星轨骑手
	var top_clip := 124.0 + top_safe_lift
	var bot_clip := 806.0
	for i in range(racers.size()):
		var r: Dictionary = racers[i]
		var r_pos := _racer_screen_pos(i) + shake_off
		var rank_i := _live_rank_of(i)
		var rel_m := float(r["dist"]) - float(me["dist"])
		if i == 0 or (r_pos.y >= top_clip and r_pos.y <= bot_clip):
			_draw_racer_on_track(ci, font, r, r_pos, rank_i, rel_m)
		else:
			var edge_y := top_clip + 26.0 if r_pos.y < top_clip else bot_clip - 22.0
			var edge_pos := Vector2(clampf(r_pos.x, 146.0, VIEW_W - 68.0), edge_y)
			_draw_offscreen_badge(ci, font, r, edge_pos, rank_i, rel_m)

	# 3. 秘仪闪电、星环冲击波、破音障气浪锥、六大秘仪专属法术、穿越星门扫描波与速度跳字
	for b: Dictionary in fx_bolts:
		var a := clampf(float(b["t"]) / maxf(0.01, float(b["max_t"])), 0.0, 1.0)
		var col: Color = b["col"]
		TarotRenderer.draw_lightning(ci, (b["a"] as Vector2) + shake_off, (b["b"] as Vector2) + shake_off, Color(col.r, col.g, col.b, a), 4.0, int(anim_t * 32.0))
		TarotRenderer.draw_lightning(ci, (b["a"] as Vector2) + shake_off, (b["b"] as Vector2) + shake_off, Color(1.0, 0.98, 0.90, a * 0.85), 1.7, int(anim_t * 32.0))
	for br: Dictionary in fx_bursts:
		var u := 1.0 - clampf(float(br["t"]) / maxf(0.01, float(br["max_t"])), 0.0, 1.0)
		var rad := lerpf(float(br["r0"]), float(br["r1"]), u)
		var col: Color = br["col"]
		ci.draw_arc((br["pos"] as Vector2) + shake_off, rad, 0.0, TAU, 36, Color(col.r, col.g, col.b, (1.0 - u) * 0.94), 3.6 * (1.0 - u * 0.5))

	_draw_sonic_cones(ci, shake_off)
	_draw_spell_effects(ci, font, shake_off)

	if fx_gate_flash > 0.01:
		var gy := lerpf(620.0, 960.0, 1.0 - fx_gate_flash)
		ci.draw_rect(Rect2(0.0, gy - 26.0, VIEW_W, 52.0), Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, fx_gate_flash * 0.24), true)
		TarotRenderer.draw_fade_rule(ci, Vector2(VIEW_W * 0.5, gy), VIEW_W - 24.0, Color(0.84, 0.96, 1.0, fx_gate_flash * 0.9))

	var disp_f: Font = _font_display if _font_display != null else font
	for fl: Dictionary in fx_floaters:
		var fa := clampf(float(fl["t"]) / maxf(0.01, float(fl["max_t"])), 0.0, 1.0)
		var fc: Color = fl["col"]
		TarotRenderer.draw_text_outlined(ci, disp_f, (fl["pos"] as Vector2) + shake_off, str(fl["text"]), int(fl["fs"]), Color(fc.r, fc.g, fc.b, fa), Color(0.03, 0.01, 0.01, fa * 0.96), 2.2)

	# 3b. 起飞星环仪式横幅 & 冲线金辉庆祝横幅
	if launch_banner_t > 0.0:
		var lu := 1.0 - clampf(launch_banner_t / 1.65, 0.0, 1.0)
		var la := clampf(lu * 5.0, 0.0, 1.0) * clampf(launch_banner_t / 0.38, 0.0, 1.0)
		var l_sc := lerpf(1.32, 1.0, minf(1.0, lu * 4.5))
		var lc := Vector2(VIEW_W * 0.5, 298.0 + top_safe_lift)
		ci.draw_arc(lc, 74.0 * l_sc, -anim_t * 2.2, -anim_t * 2.2 + PI * 1.5, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, la * 0.55), 2.2)
		ci.draw_arc(lc, 54.0 * l_sc, anim_t * 3.0, anim_t * 3.0 + PI * 1.35, 30, Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, la * 0.65), 1.8)
		TarotRenderer.draw_fade_rule(ci, lc + Vector2(0.0, 26.0), 420.0 * la, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, la * 0.78))
		var r_rom_l := ROMAN_NUMS[clampi(round_idx + 1, 1, 3)]
		TarotRenderer.draw_text_outlined(ci, disp_f, lc, "第 %s 轮 · 星 轨 启 程" % r_rom_l, clampi(roundi(30.0 * l_sc), 24, 42), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, la), Color(0.04, 0.02, 0.01, la * 0.96), 2.8)
	if finish_celebrate_t > 0.0:
		var fu := 1.0 - clampf(finish_celebrate_t / 1.15, 0.0, 1.0)
		var fa := clampf(fu * 6.0, 0.0, 1.0)
		var f_sc := 1.0 + sin(minf(1.0, fu * 3.2) * PI) * 0.18
		var fc_pos := Vector2(VIEW_W * 0.5, 310.0 + top_safe_lift)
		var f_pill := Rect2(fc_pos.x - 186.0 * f_sc, fc_pos.y - 28.0 * f_sc, 372.0 * f_sc, 56.0 * f_sc)
		TarotRenderer.draw_sleek_pill(ci, f_pill, Color(0.22, 0.07, 0.05, 0.90 * fa), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fa), fa)
		TarotRenderer.draw_text_outlined(ci, disp_f, fc_pos, "✦  第 %d 名 · 冲 线 ！  ✦" % finish_celebrate_rank, clampi(roundi(26.0 * f_sc), 22, 34), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fa), Color(0.05, 0.01, 0.01, fa), 2.6)
	elif overtake_banner_t > 0.0 and launch_banner_t <= 0.0:
		var ou := clampf(overtake_banner_t / 1.45, 0.0, 1.0)
		var oa := clampf(ou * 3.2, 0.0, 1.0) * clampf((1.0 - ou) * 6.5, 0.0, 1.0)
		var op := Vector2(VIEW_W * 0.5, 198.0 + top_safe_lift - (1.0 - ou) * 14.0)
		var o_pill := Rect2(op.x - 104.0, op.y - 16.0, 208.0, 32.0)
		TarotRenderer.draw_sleek_pill(ci, o_pill, Color(0.20, 0.12, 0.04, 0.88 * oa), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, oa), oa)
		TarotRenderer.draw_text_outlined(ci, disp_f, op, "✦  登 顶 领 跑  ✦", 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, oa), Color(0.04, 0.02, 0.01, oa), 1.8)
	if final_sprint_alpha > 0.15 and finish_celebrate_t <= 0.0:
		var sp_pulse := 0.72 + 0.28 * sin(anim_t * 9.0)
		var sp_pill := Rect2(VIEW_W - 146.0, 114.0 + top_safe_lift, 128.0, 26.0)
		TarotRenderer.draw_sleek_pill(ci, sp_pill, Color(0.28, 0.06, 0.05, 0.88 * final_sprint_alpha), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, sp_pulse * final_sprint_alpha), final_sprint_alpha)
		TarotRenderer.draw_text_outlined(ci, font, sp_pill.get_center(), "✦ 终局冲刺", 13, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, sp_pulse * final_sprint_alpha), Color(0.04, 0.01, 0.01, final_sprint_alpha), 1.4)

	# 4. 左侧罗盘星轨进度尺 + 顶部图标化星盘仪表（严格贴合 8.28:1 卷轴比例 414×50）
	_draw_left_progress_rail(ci, font, top_safe_lift)

	var hdr := Rect2(153.0, 52.0 + top_safe_lift, 414.0, 50.0)
	TarotRenderer.draw_inscription_banner(ci, hdr, Color(1.06, 1.0, 0.92, 1.0), 0.96)
	var hy := hdr.get_center().y
	var r_rom := ROMAN_NUMS[clampi(round_idx + 1, 1, 3)]
	TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(hdr.position.x + 84.0, hy), "%s / III" % r_rom, 19, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.98), 1.8)
	ci.draw_line(Vector2(hdr.position.x + 132.0, hy - 9.0), Vector2(hdr.position.x + 132.0, hy + 9.0), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.45), 1.2)
	_draw_icon_hourglass(ci, Vector2(hdr.position.x + 156.0, hy), 7.5, CardData.COL_BRASS_LIGHT)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(hdr.position.x + 198.0, hy), "%.1fs" % race_elapsed, 19, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.98), 1.6)
	ci.draw_line(Vector2(hdr.position.x + 246.0, hy - 9.0), Vector2(hdr.position.x + 246.0, hy + 9.0), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.45), 1.2)
	_draw_icon_wing(ci, Vector2(hdr.position.x + 272.0, hy), 8.5, CardData.COL_GOLD_BRIGHT if boosting_me else CardData.COL_STORM)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(hdr.position.x + 320.0, hy), "%.1f" % float(me["speed"]), 20, CardData.COL_GOLD_BRIGHT if boosting_me else CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.98), 1.8)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(hdr.position.x + 354.0, hy + 3.0), "m/s", 11, CardData.COL_BRASS_LIGHT, Color(0.03, 0.02, 0.01, 0.95), 1.2)

	# 5. 二次贝塞尔弧线飞卡入阵（沿切线顺势旋转 + 三级星光尾迹）与弹性牌型捷报
	for fc: Dictionary in fx_played_cards:
		var ft := float(fc["t"])
		if ft < 0.0:
			continue
		var u := clampf(ft / maxf(0.01, float(fc["dur"])), 0.0, 1.0)
		var e := 1.0 - pow(1.0 - u, 2.4)
		var p0: Vector2 = fc["from"]
		var pc_ctrl: Vector2 = fc.get("ctrl", p0.lerp(fc["to"], 0.5))
		var p2: Vector2 = fc["to"]
		var inv := 1.0 - e
		var p := inv * inv * p0 + 2.0 * inv * e * pc_ctrl + e * e * p2
		# 计算贝塞尔切线倾角 + 顺势微旋
		var deriv := 2.0 * inv * (pc_ctrl - p0) + 2.0 * e * (p2 - pc_ctrl)
		var fly_rot := clampf(atan2(deriv.x, -deriv.y) * 0.65, -0.85, 0.85) + float(fc.get("rot0", 0.0)) * (1.0 - e)
		var sc := lerpf(0.88, 0.32, e)
		# 三段衰减星光拖尾
		for tr_i in range(1, 4):
			var te := maxf(0.0, e - float(tr_i) * 0.055)
			var tinv := 1.0 - te
			var tp := tinv * tinv * p0 + 2.0 * tinv * te * pc_ctrl + te * te * p2
			var ta := (1.0 - u) * (0.42 - float(tr_i) * 0.10)
			ci.draw_circle(tp, (22.0 - float(tr_i) * 4.5) * sc, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ta))
		var cw_f := 108.0 * sc
		var ch_f := 162.0 * sc
		ci.draw_set_transform(p, fly_rot, Vector2.ONE)
		_draw_race_card(ci, font, Rect2(-cw_f * 0.5, -ch_f * 0.5, cw_f, ch_f), fc["card"], true, false, false, hover_pos)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if not last_combo_banner.is_empty():
		var max_bt := maxf(0.01, float(last_combo_banner["max_t"]))
		var u := clampf(float(last_combo_banner["t"]) / max_bt, 0.0, 1.0)
		var age := 1.0 - u
		var alpha := clampf(u * 2.8, 0.0, 1.0)
		var is_big := bool(last_combo_banner.get("big", false))
		var pop_sc := 1.0
		if age < 0.20:
			var pu := age / 0.20
			pop_sc = lerpf(1.42 if is_big else 1.18, 1.0, 1.0 - pow(1.0 - pu, 3.0))
		var bw_b := (416.0 if is_big else 388.0) * pop_sc
		var bh_b := (56.0 if is_big else 48.0) * pop_sc
		var bc_pos := Vector2(VIEW_W * 0.5, 240.0 + top_safe_lift - age * 14.0)
		var b_rect := Rect2(bc_pos.x - bw_b * 0.5, bc_pos.y - bh_b * 0.5, bw_b, bh_b)
		if is_big:
			# 大牌型（>=3x）背后放射星芒光束 + 绯红鎏金印章底托
			for ray_i in range(10):
				var ra := anim_t * 1.4 + float(ray_i) * (TAU / 10.0)
				ci.draw_line(bc_pos, bc_pos + Vector2(cos(ra) * 145.0, sin(ra) * 44.0) * pop_sc, Color(1.0, 0.86, 0.38, 0.24 * alpha), 2.2)
			TarotRenderer.draw_sleek_pill(ci, b_rect, Color(0.20, 0.06, 0.04, 0.88 * alpha), Color(1.0, 0.88, 0.44, 0.96 * alpha), alpha)
		else:
			TarotRenderer.draw_sleek_pill(ci, b_rect, Color(0.06, 0.045, 0.032, 0.78 * alpha), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85 * alpha), alpha)
		var title_fs := clampi(roundi((22.0 if is_big else 18.0) * pop_sc), 16, 30)
		TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(bc_pos.x, b_rect.position.y + bh_b * 0.38), "✦ %s · %s ✦" % [str(last_combo_banner["title"]), str(last_combo_banner["score"])], title_fs, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), Color(0.04, 0.02, 0.01, alpha), 2.2)
		TarotRenderer.draw_text_fit(ci, font, Vector2(bc_pos.x, b_rect.end.y - 12.0 * pop_sc), str(last_combo_banner["sub"]), b_rect.size.x - 36.0, 12, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha), 10, 0.8)

	# 6. 底部黑金丝绒手牌台（柔和暗化渐变 + 雕花黄铜界线，拒绝生硬纯黑块！）
	var tray_top := 852.0
	ci.draw_polygon(
		PackedVector2Array([Vector2(0, tray_top), Vector2(VIEW_W, tray_top), Vector2(VIEW_W, tray_top + 64.0), Vector2(0, tray_top + 64.0)]),
		PackedColorArray([Color(0.03, 0.022, 0.018, 0.0), Color(0.03, 0.022, 0.018, 0.0), Color(0.035, 0.026, 0.02, 0.88), Color(0.035, 0.026, 0.02, 0.88)])
	)
	ci.draw_rect(Rect2(0.0, tray_top + 64.0, VIEW_W, VIEW_H - tray_top - 64.0), Color(0.035, 0.026, 0.02, 0.92), true)
	TarotRenderer.draw_fade_rule(ci, Vector2(VIEW_W * 0.5, 868.0), VIEW_W - 48.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.62))
	TarotRenderer.draw_diamond(ci, Vector2(VIEW_W * 0.5, 868.0), 4.8, CardData.COL_GOLD_BRIGHT)

	var ph: Array = me["hand"]
	hover_hand_i = -1
	for hi in range(ph.size() - 1, -1, -1):
		if _hand_hit_rect(hi, ph.size(), 964.0).has_point(hover_pos):
			hover_hand_i = hi
			break

	# 选中牌型倍率雕花卷轴预览（视觉层级拉开：大号粗宋牌型名 + 超大铜版倍率 ×3.1 + 发光秘仪法器图标直显，彻底告别流水账小字！）
	var sel_cards := _get_selected_cards()
	var sel_ev := evaluate_cards(sel_cards)
	if not sel_cards.is_empty():
		var sel_item_ids: Array[String] = []
		for sc_card: Dictionary in sel_cards:
			var sid := str(sc_card.get("item", ""))
			if sid != "" and ITEMS.has(sid) and not sel_item_ids.has(sid):
				sel_item_ids.append(sid)
		var preview_r := Rect2(92.0, 868.0, VIEW_W - 184.0, 52.0)
		var valid := bool(sel_ev["valid"])
		TarotRenderer.draw_inscription_banner(ci, preview_r, Color(1.14, 1.02, 0.86, 1.0) if valid else Color(1.18, 0.72, 0.68, 1.0), 0.98)
		if valid:
			var py := preview_r.get_center().y
			var ic_n := sel_item_ids.size()
			var content_shift := -float(ic_n) * 16.0
			var cx_main := preview_r.get_center().x + content_shift
			# 左侧：牌型大号粗宋
			TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(cx_main - 72.0, py), str(sel_ev["name"]), 22, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.98), 2.2)
			# 中央：霸气铜版衬线大倍率 ×3.1
			var mult_str := "×%.1f" % float(sel_ev["mult"])
			TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(cx_main + 6.0, py - 1.0), mult_str, 27, Color(1.0, 0.92, 0.56, 1.0), Color(0.10, 0.03, 0.01, 0.98), 2.6)
			# 右侧柔和基础分
			var score_txt := "%d" % int(sel_ev["base_score"])
			if float(me["blessing_t"]) > 0.0:
				score_txt += " ↑"
			TarotRenderer.draw_text_outlined(ci, font, Vector2(cx_main + 68.0, py + 1.0), score_txt, 16, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.6)
			# 紧随其后的发光圆形秘仪法器徽章（用图标代替“混搭秘仪：xxx”文字！）
			var ic_start_x := cx_main + 108.0
			for ii in range(ic_n):
				var it_def: Dictionary = ITEMS[sel_item_ids[ii]]
				var ic_col: Color = it_def["color"]
				var ic_c := Vector2(ic_start_x + float(ii) * 34.0, py)
				ci.draw_circle(ic_c, 16.0, Color(ic_col.r, ic_col.g, ic_col.b, 0.22))
				ci.draw_circle(ic_c, 13.5, Color(0.08, 0.06, 0.04, 0.96))
				var r_tex := TarotRenderer.get_tex(str(it_def["relic_icon"]))
				if r_tex != null:
					ci.draw_texture_rect(r_tex, Rect2(ic_c - Vector2(12.5, 12.5), Vector2(25.0, 25.0)), false, Color(1.10, 1.06, 1.0, 1.0))
				ci.draw_arc(ic_c, 14.0, 0.0, TAU, 20, ic_col, 1.8)
			# 触屏友好秘仪即看简述（选中含道具牌时在倍率条正上方轻巧浮显，零悬停也能秒懂！）
			if ic_n > 0:
				var tip_str := ""
				if ic_n == 1:
					var d0: Dictionary = ITEMS[sel_item_ids[0]]
					tip_str = "%s：%s" % [str(d0["name"]), str(d0["short"])]
				else:
					var parts_i: PackedStringArray = []
					for sid_i: String in sel_item_ids:
						parts_i.append(str(ITEMS[sid_i]["name"]))
					tip_str = "混搭秘仪：" + " + ".join(parts_i)
				var itip_r := Rect2(138.0, 840.0, VIEW_W - 276.0, 24.0)
				TarotRenderer.draw_sleek_pill(ci, itip_r, Color(0.06, 0.045, 0.032, 0.90), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.72), 0.96)
				TarotRenderer.draw_text_fit(ci, font, itip_r.get_center(), tip_str, itip_r.size.x - 20.0, 12, CardData.COL_GOLD_BRIGHT, 10, 0.8)
		else:
			TarotRenderer.draw_text_fit(ci, disp_f, preview_r.get_center(), "未成牌型 · 请重选", preview_r.size.x - 52.0, 18, CardData.COL_WAX_LIGHT, 12, 0.8)

	# 精绘塔罗手牌列（悬停牌最后置顶渲染，邻牌自动退让，100% 零切字）
	_draw_hand_row(ci, font, ph, 964.0, hover_pos, true)

	# 全金属雕花主出牌钮（带按压弹性回弹）+ 星辰智能荐牌徽章 + 回撤重选徽章
	var can_play := bool(sel_ev["valid"])
	var play_label := "出   牌" if can_play else ("%d 张" % sel_cards.size() if not sel_cards.is_empty() else "选   牌")
	var btn_r := BTN_PLAY.grow(-play_btn_pulse * 4.5)
	TarotRenderer.draw_ornate_button(ci, btn_r, disp_f, play_label, 25 if can_play else 20, "crimson" if can_play else "bronze", can_play, 0.65 + 0.35 * sin(anim_t * 5.0) if can_play else 0.0, "")
	_draw_icon_medallion_btn(ci, font, BTN_HINT, "hint", not ph.is_empty(), BTN_HINT.has_point(hover_pos))
	_draw_icon_medallion_btn(ci, font, BTN_CLEAR_SEL, "reset", not sel_cards.is_empty(), BTN_CLEAR_SEL.has_point(hover_pos))

	_draw_side_helper_buttons(ci, font, hover_pos)
	_draw_hand_cap_indicator(ci, font, ph.size(), int(me["max_hand"]))
	_draw_toasts(ci, font, top_safe_lift)

func _animated_card_rect(card: Dictionary, fallback_rect: Rect2) -> Rect2:
	var uid := int(card.get("uid", 0))
	if uid > 0 and _hand_anim.has(uid):
		var st: Dictionary = _hand_anim[uid]
		var sc := float(st["scale"])
		var sz := fallback_rect.size * sc
		var c := Vector2(float(st["x"]), float(st["y"])) + fallback_rect.size * 0.5
		return Rect2(c - sz * 0.5, sz)
	return fallback_rect

func _animated_card_rot(card: Dictionary) -> float:
	var uid := int(card.get("uid", 0))
	if uid > 0 and _hand_anim.has(uid):
		return float((_hand_anim[uid] as Dictionary).get("rot", 0.0))
	return 0.0

# 手牌行统一高标准绘制：真扇形倾角旋转 + 弹簧插值 + 智能关联牌微高亮提示
func _draw_hand_row(ci: CanvasItem, font: Font, ph: Array, base_y: float, hover_pos: Vector2, interactive_sel: bool) -> void:
	var n := ph.size()
	var sel_ranks: Dictionary = {}
	if interactive_sel and not selected_indices.is_empty():
		for si: int in selected_indices:
			if si >= 0 and si < n:
				sel_ranks[int(ph[si]["rank"])] = true
	for i in range(n):
		if i == hover_hand_i:
			continue
		var is_sel := interactive_sel and selected_indices.has(i)
		var link_k := 0
		if not is_sel and not sel_ranks.is_empty():
			var rk_i := int(ph[i]["rank"])
			if sel_ranks.has(rk_i):
				link_k = 2
			elif sel_ranks.has(rk_i - 1) or sel_ranks.has(rk_i + 1):
				link_k = 1
		var show_full_footer := (i == n - 1) and (hover_hand_i != n - 2)
		var cr := _animated_card_rect(ph[i], _hand_card_rect(i, n, base_y, true))
		var rot := _animated_card_rot(ph[i])
		if absf(rot) > 0.002:
			var piv := cr.get_center()
			ci.draw_set_transform(piv, rot, Vector2.ONE)
			_draw_race_card(ci, font, Rect2(-cr.size * 0.5, cr.size), ph[i], is_sel, false, show_full_footer, hover_pos - piv, link_k)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_draw_race_card(ci, font, cr, ph[i], is_sel, false, show_full_footer, hover_pos, link_k)
	if hover_hand_i >= 0 and hover_hand_i < n:
		var is_sel_h := interactive_sel and selected_indices.has(hover_hand_i)
		var link_h := 0
		if not is_sel_h and not sel_ranks.is_empty():
			var rk_h := int(ph[hover_hand_i]["rank"])
			if sel_ranks.has(rk_h):
				link_h = 2
			elif sel_ranks.has(rk_h - 1) or sel_ranks.has(rk_h + 1):
				link_h = 1
		var hcr := _animated_card_rect(ph[hover_hand_i], _hand_card_rect(hover_hand_i, n, base_y, true))
		var hrot := _animated_card_rot(ph[hover_hand_i])
		if absf(hrot) > 0.002:
			var hpiv := hcr.get_center()
			ci.draw_set_transform(hpiv, hrot, Vector2.ONE)
			_draw_race_card(ci, font, Rect2(-hcr.size * 0.5, hcr.size), ph[hover_hand_i], is_sel_h, true, true, hover_pos - hpiv, link_h)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_draw_race_card(ci, font, hcr, ph[hover_hand_i], is_sel_h, true, true, hover_pos, link_h)

# ── 高精度塔罗星轨数字牌 / 秘仪油画道具牌 ─────────────────────────────────────
func _draw_race_card(ci: CanvasItem, font: Font, rect: Rect2, card: Dictionary, is_sel: bool, is_hov: bool, show_footer: bool, hover_pos: Vector2, link_kind: int = 0) -> void:
	var rk := int(card["rank"])
	var it_id := str(card.get("item", ""))
	var is_item := it_id != "" and ITEMS.has(it_id)
	var sc := rect.size.x / 114.0

	# 1. 立体深投影与选中暖金光晕
	var num_base := TarotRenderer.get_tex("res://assets/race/card_num_base.png")
	if num_base == null:
		num_base = TarotRenderer.get_tex("res://assets/ui/frame_spell.png")
	var item_frame := TarotRenderer.get_tex("res://assets/race/card_item_frame.png")
	var sh_rect := Rect2(rect.position + Vector2(2.5, 7.0 * sc), rect.size)
	if num_base != null:
		ci.draw_texture_rect(num_base, sh_rect, false, Color(0.0, 0.0, 0.0, 0.62))
	else:
		ci.draw_rect(sh_rect, Color(0.0, 0.0, 0.0, 0.55), true)

	if is_item:
		var it_def: Dictionary = ITEMS[it_id]
		var ic: Color = it_def["color"]
		var art_tex := TarotRenderer.get_tex(str(it_def["card_art"]))
		if art_tex != null:
			TarotRenderer.draw_tex_aspect_fill(ci, art_tex, rect.grow(-2.0), Color.WHITE, 0.48, 1.02)
		if item_frame != null:
			ci.draw_texture_rect(item_frame, rect, false, Color.WHITE)

		# 展开态/置顶态底部名称：若加载了自带手绘黑丝绒绶带的专属金卡框，直接精准嵌入绶带正中央；否则退回程序丝绒底栏
		if show_footer:
			if item_frame != null:
				var rib_y := rect.position.y + rect.size.y * 0.818
				TarotRenderer.draw_text_fit(ci, font, Vector2(rect.get_center().x, rib_y), str(it_def["name"]), rect.size.x * 0.62, clampi(roundi(12.5 * sc), 10, 14), CardData.COL_GOLD_BRIGHT, 9, 1.0)
			else:
				var foot := Rect2(rect.position.x + 3.0, rect.position.y + rect.size.y * 0.66, rect.size.x - 6.0, rect.size.y * 0.32)
				ci.draw_polygon(
					PackedVector2Array([foot.position, Vector2(foot.end.x, foot.position.y), foot.end, Vector2(foot.position.x, foot.end.y)]),
					PackedColorArray([Color(0.04, 0.03, 0.02, 0.0), Color(0.04, 0.03, 0.02, 0.0), Color(0.04, 0.025, 0.015, 0.96), Color(0.04, 0.025, 0.015, 0.96)])
				)
				TarotRenderer.draw_fade_rule(ci, Vector2(rect.get_center().x, rect.end.y - 30.0 * sc), rect.size.x - 20.0, Color(ic.r, ic.g, ic.b, 0.65))
				TarotRenderer.draw_text_fit(ci, font, Vector2(rect.get_center().x, rect.end.y - 15.0 * sc), str(it_def["name"]), rect.size.x - 14.0, clampi(roundi(13.0 * sc), 11, 15), CardData.COL_GOLD_BRIGHT, 10, 1.0)

		# 道具金卡自带呼吸全息金箔流光
		var tilt_i := Vector2(clampf((hover_pos.x - rect.get_center().x) / 64.0, -1.0, 1.0), 0.0) if is_hov else Vector2.ZERO
		TarotRenderer.draw_card_holo_foil(ci, rect, tilt_i, anim_t + float(rk) * 0.37, true, is_hov or is_sel, 0.85)
	else:
		# 蓝色普通星轨数字牌：专属星轨数字牌基底（card_num_base.png）+ 中央黄铜浑天星盘
		if num_base != null:
			var s_tint := Color(1.12, 1.10, 1.06, 1.0) if (is_sel or is_hov) else Color.WHITE
			ci.draw_texture_rect(num_base, rect, false, s_tint)
		else:
			TarotRenderer.draw_ornate_panel(ci, rect, Color(0.09, 0.15, 0.24, 0.98), Color(0.04, 0.08, 0.14, 0.99), CardData.COL_BRASS_LIGHT, true)
		TarotRenderer.draw_brass_frame(ci, rect, 1.6 * sc, Color(0.58, 0.78, 0.96, 0.72) if not is_sel else CardData.COL_GOLD_BRIGHT, false)

		# 中央浑天星盘圆窗：以星夜冷蓝金辉色调嵌入 1~13 专属塔罗油画圆镜（一牌一图、零拉伸，彻底告别纯数字光板牌！）
		var cc := rect.get_center()
		var ring_r := rect.size.x * 0.292
		ci.draw_circle(cc, ring_r + 1.5, Color(0.03, 0.06, 0.12, 0.92))
		var art_path := RANK_TAROT_ART[rk] if (rk >= 1 and rk < RANK_TAROT_ART.size()) else ""
		var rk_tex := TarotRenderer.get_tex(art_path) if art_path != "" else null
		if rk_tex != null:
			var t_pts := PackedVector2Array()
			var t_uvs := PackedVector2Array()
			var t_cols := PackedColorArray()
			var t_asp := float(rk_tex.get_width()) / maxf(1.0, float(rk_tex.get_height()))
			var uv_rx := 0.42
			var uv_ry := uv_rx * t_asp
			# 冷蓝鎏金星象滤镜：让蓝卡油画既细节丰富又一眼与暖金秘仪道具卡形成冷/暖视觉区分
			var mirror_tint := Color(0.84, 0.96, 1.14, 0.98) if (is_sel or is_hov) else Color(0.76, 0.88, 1.08, 0.95)
			for k in range(28):
				var a := float(k) * TAU / 28.0
				t_pts.append(cc + Vector2(cos(a), sin(a)) * (ring_r - 0.8))
				t_uvs.append(Vector2(0.5 + cos(a) * uv_rx, 0.46 + sin(a) * uv_ry))
				t_cols.append(mirror_tint)
			ci.draw_polygon(t_pts, t_cols, t_uvs, rk_tex)
		# 外周双层星盘亮金刻度环与四向星钻
		ci.draw_arc(cc, ring_r, 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.86 if (is_sel or is_hov) else 0.68), 1.8 * sc)
		ci.draw_arc(cc, ring_r + 3.2 * sc, anim_t * 0.35 + float(rk), anim_t * 0.35 + float(rk) + PI * 1.35, 22, Color(0.68, 0.88, 1.0, 0.52), 1.0 * sc)
		for k in range(4):
			var ka := float(k) * PI * 0.5
			TarotRenderer.draw_diamond(ci, cc + Vector2(cos(ka), sin(ka)) * ring_r, 2.8 * sc, CardData.COL_GOLD_BRIGHT)

		if show_footer and rk >= 1 and rk < ROMAN_NUMS.size():
			var r_nm := RANK_TAROT_NAMES[rk] if rk < RANK_TAROT_NAMES.size() else ""
			var foot_lbl := "%s · %s" % [ROMAN_NUMS[rk], r_nm] if r_nm != "" else ROMAN_NUMS[rk]
			TarotRenderer.draw_text_outlined(ci, font, Vector2(cc.x, rect.end.y - 20.0 * sc), foot_lbl, clampi(roundi(11.5 * sc), 10, 13), CardData.COL_GOLD_BRIGHT if (is_sel or is_hov) else CardData.COL_BRASS_LIGHT, Color(0.02, 0.03, 0.06, 0.96), 1.4)

		if is_hov or is_sel:
			var tilt_n := Vector2(clampf((hover_pos.x - cc.x) / 64.0, -1.0, 1.0), 0.0) if is_hov else Vector2.ZERO
			TarotRenderer.draw_card_holo_foil(ci, rect, tilt_n, anim_t, rk >= 11, true, 0.82)

	# 2. 左上角点数数字严格嵌入专属卡框自带的黄铜/太阳圆座内（x=16.35%, y=11.32%，零双圈错位！）
	var has_custom_socket := (item_frame != null) if is_item else (num_base != null)
	var orb_r := rect.size.x * (0.104 if is_item else 0.092) if has_custom_socket else clampf(14.5 * sc, 13.0, 16.5)
	var orb_c := rect.position + Vector2(rect.size.x * 0.1635, rect.size.y * 0.1132) if has_custom_socket else (rect.position + Vector2(orb_r + 5.0 * sc, orb_r + 5.0 * sc))
	if has_custom_socket:
		# 保留原画手绘太阳锯齿与黄铜珠边，仅在圆座内腔垫深色底托并增强对比度，方便极速扫牌
		ci.draw_circle(orb_c, orb_r - 0.6, Color(0.08, 0.048, 0.024, 0.96) if is_item else Color(0.03, 0.055, 0.11, 0.95))
		ci.draw_arc(orb_c, orb_r - 0.6, 0.0, TAU, 20, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72) if is_item else Color(0.72, 0.88, 1.0, 0.62), 1.1)
	else:
		ci.draw_circle(orb_c + Vector2(0.0, 2.0), orb_r + 1.0, Color(0.0, 0.0, 0.0, 0.62))
		ci.draw_circle(orb_c, orb_r, Color(0.32, 0.21, 0.06, 0.98) if is_item else Color(0.08, 0.13, 0.22, 0.98))
		ci.draw_circle(orb_c, orb_r - 2.0, Color(0.14, 0.09, 0.04, 0.98) if is_item else Color(0.05, 0.08, 0.14, 0.98))
		var orb_rim := CardData.COL_GOLD_BRIGHT if is_item else Color(0.76, 0.88, 1.0, 0.95)
		ci.draw_arc(orb_c, orb_r - 0.8, 0.0, TAU, 22, orb_rim, 1.8)
	var rank_fs := clampi(roundi(orb_r * (1.72 if rk < 10 else 1.46)), 15, 22)
	var orb_f: Font = _font_display if _font_display != null else font
	TarotRenderer.draw_text_outlined(ci, orb_f, orb_c, str(rk), rank_fs, CardData.COL_GOLD_BRIGHT if is_item else Color(0.96, 0.98, 1.0, 1.0), Color(0.02, 0.01, 0.01, 0.98), 2.1)

	# 3. 秘仪牌左列专属精绘黄铜法器缩略章（位于太阳圆座正下方，叠放时完整可见不切字！）
	if is_item:
		var it_def2: Dictionary = ITEMS[it_id]
		var ic2: Color = it_def2["color"]
		var badge_c := orb_c + Vector2(0.0, orb_r * 2.55 + 4.0 * sc)
		var br := clampf(12.5 * sc, 11.0, 14.0)
		ci.draw_circle(badge_c + Vector2(0.0, 1.5), br + 1.0, Color(0.0, 0.0, 0.0, 0.58))
		ci.draw_circle(badge_c, br, Color(0.10, 0.07, 0.04, 0.96))
		var r_tex := TarotRenderer.get_tex(str(it_def2["relic_icon"]))
		if r_tex != null:
			ci.draw_texture_rect(r_tex, Rect2(badge_c - Vector2(br, br), Vector2(br * 2.0, br * 2.0)), false, Color(1.08, 1.04, 0.98, 1.0))
		ci.draw_arc(badge_c, br, 0.0, TAU, 20, ic2, 1.7)
		# 左侧露出带专属竖排双字秘仪金签（叠放时 100% 完整露出，绝无横字裁切）
		var vparts := str(it_def2.get("vtag", it_def2["tag"])).split("\n")
		var v_fs := clampi(roundi(14.5 * sc), 12, 16)
		var pill_h := float(vparts.size()) * (float(v_fs) + 3.0) + 6.0
		var v_pill := Rect2(badge_c.x - 10.5 * sc, badge_c.y + br + 3.5 * sc, 21.0 * sc, pill_h)
		TarotRenderer.draw_sleek_pill(ci, v_pill, Color(0.06, 0.045, 0.032, 0.90), Color(ic2.r, ic2.g, ic2.b, 0.68), 0.95)
		for vi in range(vparts.size()):
			var vy := v_pill.position.y + 4.0 + (float(vi) + 0.5) * (float(v_fs) + 2.5)
			TarotRenderer.draw_text_outlined(ci, font, Vector2(badge_c.x, vy), vparts[vi], v_fs, CardData.COL_UI_TEXT, Color(0.02, 0.01, 0.01, 0.98), 1.6)

	# 4. 选中态八角切角双线哥特亮金符文框（贴合塔罗卡弧角，彻底告别死板直方框！）
	if is_sel:
		var pulse_g := 0.74 + 0.26 * sin(anim_t * 5.5)
		var g_col := Color(1.0, 0.90, 0.48, pulse_g)
		var ch_sz := 9.0 * sc
		_draw_chamfer_frame(ci, rect.grow(1.2), ch_sz + 1.0, Color(1.0, 0.84, 0.32, 0.36 * pulse_g), 4.2)
		_draw_chamfer_frame(ci, rect, ch_sz, g_col, 2.0)
		# 顶底中点精巧星冠饰件
		var top_mid := Vector2(rect.get_center().x, rect.position.y)
		var bot_mid := Vector2(rect.get_center().x, rect.end.y)
		TarotRenderer.draw_diamond(ci, top_mid, 4.4 * sc, g_col)
		TarotRenderer.draw_diamond(ci, top_mid + Vector2(-9.5 * sc, 0.0), 2.0 * sc, Color(g_col.r, g_col.g, g_col.b, 0.78))
		TarotRenderer.draw_diamond(ci, top_mid + Vector2(9.5 * sc, 0.0), 2.0 * sc, Color(g_col.r, g_col.g, g_col.b, 0.78))
		TarotRenderer.draw_diamond(ci, bot_mid, 3.2 * sc, Color(g_col.r, g_col.g, g_col.b, 0.82))
	elif link_kind > 0:
		# 同点凑对/三张/炸弹（亮金星钻）或相邻 ±1 凑顺子（冰蓝星钻），极速扫牌零思考成本
		var lp := 0.60 + 0.40 * sin(anim_t * 6.0 + float(rk))
		var l_col := Color(1.0, 0.88, 0.42, lp) if link_kind >= 2 else Color(0.56, 0.88, 1.0, lp * 0.90)
		ci.draw_line(rect.position + Vector2(6.0, 1.0), Vector2(rect.end.x - 6.0, rect.position.y + 1.0), Color(l_col.r, l_col.g, l_col.b, lp * 0.78), 2.2)
		TarotRenderer.draw_diamond(ci, Vector2(rect.get_center().x, rect.position.y), (4.2 if link_kind >= 2 else 3.4) * sc, l_col)

# ── 赛道骑手与罗盘进度尺高规格渲染 ────────────────────────────────────────────
func _draw_racer_on_track(ci: CanvasItem, font: Font, r: Dictionary, pos: Vector2, rank_i: int, rel_m: float) -> void:
	var is_me := bool(r["is_player"])
	var m_idx := int(r["mount_idx"])
	var m_def: Dictionary = MOUNTS[m_idx]
	var m_ac: Color = m_def["accent"]
	var r_ac: Color = CardData.COL_GOLD_BRIGHT if is_me else r["accent"]
	var boosting := float(r["boost_t"]) > 0.0 or float(r["elixir_t"]) > 0.0
	var slowed := float(r["slow_t"]) > 0.0
	var rad := 39.0 if is_me else 31.0

	# 1. 按座驾品阶区分的多层流光星焰尾羽（上品璀璨金翼 / 中品星蓝罗盘 / 下品霜银流光）
	var tail_len := (142.0 if is_me else 108.0) if boosting else (72.0 if is_me else 52.0)
	var tail_w := (32.0 if is_me else 24.0) if boosting else (18.0 if is_me else 13.0)
	var tail_col := CardData.COL_GOLD_BRIGHT if (boosting or m_idx == 0) else m_ac
	ci.draw_polygon(
		PackedVector2Array([pos + Vector2(-tail_w * 0.5, 14.0), pos + Vector2(tail_w * 0.5, 14.0), pos + Vector2(0.0, 14.0 + tail_len)]),
		PackedColorArray([Color(tail_col.r, tail_col.g, tail_col.b, 0.58 if boosting else 0.32), Color(tail_col.r, tail_col.g, tail_col.b, 0.58 if boosting else 0.32), Color(tail_col.r, tail_col.g, tail_col.b, 0.0)])
	)
	if m_idx == 0 or boosting:
		# 上品天穹龙鹰 / 冲刺态两侧展开鎏金光翼流线
		for side in [-1.0, 1.0]:
			ci.draw_polygon(
				PackedVector2Array([pos + Vector2(side * (rad * 0.5), 4.0), pos + Vector2(side * (rad + 14.0), -10.0), pos + Vector2(side * (rad * 0.7), 24.0)]),
				PackedColorArray([Color(1.0, 0.88, 0.45, 0.46), Color(1.0, 0.94, 0.68, 0.08), Color(1.0, 0.80, 0.32, 0.0)])
			)

	# 仅在加速时让两侧星轨亮起，避免圆环持续旋转干扰骑手辨识。
	if boosting:
		for side: float in [0.0, PI]:
			ci.draw_arc(pos, rad + 8, side - 0.68, side + 0.68, 18, Color(m_ac, 0.76), 2.0, true)

	# 3. 圣殿秘盾（六芒翠金结界）& 命运星佑（旋转星盘金环）& 灵药（双螺旋炽焰）
	if int(r["shield"]) > 0:
		var s_r := rad + 18.0
		var hex_pts := PackedVector2Array()
		var hex_rot := anim_t * 0.9
		for hi in range(6):
			var ha := hex_rot + float(hi) * (TAU / 6.0)
			hex_pts.append(pos + Vector2(cos(ha), sin(ha)) * s_r)
		ci.draw_polygon(hex_pts, PackedColorArray([
			Color(0.42, 0.94, 0.76, 0.14), Color(0.42, 0.94, 0.76, 0.14), Color(0.42, 0.94, 0.76, 0.14),
			Color(0.42, 0.94, 0.76, 0.14), Color(0.42, 0.94, 0.76, 0.14), Color(0.42, 0.94, 0.76, 0.14),
		]))
		ci.draw_polyline(hex_pts + PackedVector2Array([hex_pts[0]]), Color(0.56, 0.98, 0.80, 0.92), 2.4)
		for hp: Vector2 in hex_pts:
			TarotRenderer.draw_diamond(ci, hp, 3.0, Color(0.76, 1.0, 0.90, 0.95))
	if float(r["blessing_t"]) > 0.0:
		var b_r := rad + 23.0
		ci.draw_arc(pos, b_r, -anim_t * 2.0, -anim_t * 2.0 + PI * 1.65, 28, Color(1.0, 0.84, 0.36, 0.88), 2.2)
		for bi in range(4):
			var ba := anim_t * 1.6 + float(bi) * PI * 0.5
			TarotRenderer.draw_diamond(ci, pos + Vector2(cos(ba), sin(ba)) * b_r, 3.6, CardData.COL_GOLD_BRIGHT)
	if float(r["elixir_t"]) > 0.0:
		# 灵药持续期间双螺旋炽金焰丝缠绕上升
		for side_h in [-1.0, 1.0]:
			var h_pts := PackedVector2Array()
			for k_h in range(9):
				var t_h := float(k_h) / 8.0
				var hx := sin(anim_t * 12.0 + t_h * 4.5 + (0.0 if side_h > 0.0 else PI)) * (rad * 0.72)
				var hy := lerpf(42.0, -34.0, t_h)
				h_pts.append(pos + Vector2(hx, hy))
			ci.draw_polyline(h_pts, Color(1.0, 0.84, 0.36, 0.62), 2.4)

	# 4. 赛道正俯视向上飞行座驾精灵（带冲刺前蹿 surge_y、自然御风横摆、受击震颤、冲刺残影与动感振翅！）
	var spd_r := float(r["speed"])
	var phase := anim_t * (10.5 if boosting else 5.8) + float(r["idx"]) * 1.3
	var bob := sin(phase) * (3.4 if boosting else 2.2)
	var sway_x := sin(anim_t * 2.1 + float(r["sway_phase"])) * (5.2 if boosting else 3.2)
	var hit_x := sin(anim_t * 62.0) * 5.5 * clampf(float(r["hit_shake"]) / 0.48, 0.0, 1.0) if float(r["hit_shake"]) > 0.0 else 0.0
	var c_pos := pos + Vector2(sway_x + hit_x, bob + float(r["surge_y"]))
	var sprite_tint := Color(0.76, 0.84, 1.0, 1.0) if slowed else (Color(1.14, 1.09, 1.0, 1.0) if boosting else Color.WHITE)
	var fly_tex := TarotRenderer.get_tex(str(m_def.get("fly_sprite", "")))
	if fly_tex != null:
		var flap := sin(phase * 1.45)
		var wing_x := 1.0 + flap * (0.085 if boosting else 0.045)
		var wing_y := 1.0 - flap * (0.032 if boosting else 0.018) + (0.04 if boosting else 0.0)
		var spr_w := (98.0 if is_me else 82.0) * wing_x
		var spr_h := (147.0 if is_me else 123.0) * wing_y
		# 冲刺态金色残影（Afterimage Ghosting）
		var aft: Array = r.get("afterimages", [])
		for af: Dictionary in aft:
			var au := clampf(float(af["t"]) / maxf(0.01, float(af["max_t"])), 0.0, 1.0)
			var ap: Vector2 = af["pos"]
			var ar := Rect2(ap - Vector2(spr_w * 0.5, spr_h * 0.52), Vector2(spr_w, spr_h))
			ci.draw_texture_rect(fly_tex, ar, false, Color(1.0, 0.88, 0.48, au * 0.32))
		var spr_r := Rect2(c_pos - Vector2(spr_w * 0.5, spr_h * 0.52), Vector2(spr_w, spr_h))
		ci.draw_texture_rect(fly_tex, Rect2(spr_r.position + Vector2(4.0, 9.0), spr_r.size), false, Color(0.0, 0.0, 0.0, 0.44))
		ci.draw_texture_rect(fly_tex, spr_r, false, sprite_tint)
		# 受减速禁锢时叠加旋转暗红荆棘锁链环
		if slowed:
			var rot_s := anim_t * 3.8
			ci.draw_arc(c_pos, rad + 6.0, rot_s, rot_s + PI * 1.2, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.88), 2.4)
			ci.draw_arc(c_pos, rad + 12.0, -rot_s, -rot_s + PI * 1.1, 24, Color(0.95, 0.36, 0.28, 0.65), 1.6)
		# 左下角镶嵌执牌人专属头像圆章，右上角镶嵌实时名次圆章
		var av_badge_c := c_pos + Vector2(-rad * 0.88, rad * 0.82)
		_draw_circular_portrait(ci, av_badge_c, 16.0 if is_me else 13.5, str(r["art"]), r_ac, 2.0, sprite_tint)
	else:
		_draw_circular_portrait(ci, c_pos, rad, str(r["art"]), r_ac, 3.2 if is_me else 2.4, sprite_tint)
		var m_badge_c := c_pos + Vector2(-rad * 0.74, rad * 0.68)
		var m_badge_r := 13.0 if is_me else 11.0
		_draw_circular_portrait(ci, m_badge_c, m_badge_r, str(m_def["art"]), m_ac, 1.8)

	var rk_c := c_pos + Vector2(rad * 0.82, -rad * 0.82)
	var rk_col := CardData.COL_UI_PRIMARY if rank_i == 1 else CardData.COL_UI_TEXT
	ci.draw_circle(rk_c, 11.5, Color(0.08, 0.06, 0.05, 0.98))
	ci.draw_arc(rk_c, 11.5, 0.0, TAU, 18, rk_col, 1.8)
	TarotRenderer.draw_text_outlined(ci, font, rk_c, str(rank_i), 12, rk_col, Color(0.03, 0.02, 0.01, 0.96), 1.5)

	# 6. 正上方独立铭牌（玩家）与正下方距离/座驾胶囊（与左下/右上角标彻底错开）
	var top_off := rad + (14.0 if fly_tex != null else 0.0)
	var bot_off := rad + (14.0 if fly_tex != null else 0.0)
	if is_me:
		var me_pill := Rect2(c_pos.x - 36.0, c_pos.y - top_off - 32.0, 72.0, 21.0)
		TarotRenderer.draw_sleek_pill(ci, me_pill, Color(0.24, 0.14, 0.05, 0.96), CardData.COL_GOLD_BRIGHT, 1.0)
		TarotRenderer.draw_text_outlined(ci, font, me_pill.get_center(), "执牌人", 14, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.98), 1.4)
		var my_m_pill := Rect2(c_pos.x - 38.0, c_pos.y + bot_off + 12.0, 76.0, 20.0)
		TarotRenderer.draw_sleek_pill(ci, my_m_pill, Color(0.05, 0.04, 0.035, 0.90), Color(m_ac.r, m_ac.g, m_ac.b, 0.72), 0.95)
		TarotRenderer.draw_text_fit(ci, font, my_m_pill.get_center(), str(m_def["short"]), 68.0, 11, m_ac, 9, 0.6)
	else:
		var nm_y := c_pos.y - top_off - 15.0
		TarotRenderer.draw_text_outlined(ci, font, Vector2(c_pos.x - 4.0, nm_y), str(r["name"]), 15, r_ac.lerp(CardData.COL_UI_TEXT, 0.62), Color(0.02, 0.01, 0.01, 0.96), 1.5)
		var m_txt := "+%.1fm" % rel_m if rel_m >= 0.0 else "%.1fm" % rel_m
		var m_col := CardData.COL_UI_PRIMARY if rel_m > 0.0 else CardData.COL_UI_TEXT
		var d_pill := Rect2(c_pos.x - 36.0, c_pos.y + bot_off + 12.0, 74.0, 22.0)
		TarotRenderer.draw_sleek_pill(ci, d_pill, Color(0.05, 0.04, 0.035, 0.88), Color(m_col.r, m_col.g, m_col.b, 0.65), 0.95)
		TarotRenderer.draw_text_outlined(ci, font, d_pill.get_center(), m_txt, 14, m_col, Color(0.02, 0.01, 0.01, 0.98), 1.5)

	if slowed:
		var slow_y := c_pos.y + bot_off + 42.0
		TarotRenderer.draw_text_outlined(ci, font, Vector2(c_pos.x, slow_y), "封 · 减速", 12, CardData.COL_WAX_LIGHT, Color(0.04, 0.01, 0.01, 0.96), 1.6)

	if float(r["emote_t"]) > 0.0 and str(r["emote"]) != "":
		var ep := Rect2(c_pos.x - 54.0, c_pos.y - top_off - 66.0, 108.0, 28.0)
		TarotRenderer.draw_sleek_pill(ci, ep, Color(0.10, 0.08, 0.06, 0.96), CardData.COL_GOLD_BRIGHT, 1.0)
		TarotRenderer.draw_text_fit(ci, font, ep.get_center(), str(r["emote"]), 96.0, 13, CardData.COL_GOLD_BRIGHT, 10, 0.5)
	elif not is_me and float(r.get("play_tag_t", 0.0)) > 0.0 and str(r.get("play_tag", "")) != "":
		var ptt := float(r["play_tag_t"])
		var pta := clampf(ptt / 0.35, 0.0, 1.0)
		var ptc: Color = r.get("play_tag_col", CardData.COL_GOLD_BRIGHT)
		var rise := (1.45 - ptt) * 8.0
		var pt_r := Rect2(c_pos.x - 54.0, c_pos.y - top_off - 54.0 - rise, 108.0, 24.0)
		TarotRenderer.draw_sleek_pill(ci, pt_r, Color(0.06, 0.045, 0.036, 0.88 * pta), Color(ptc.r, ptc.g, ptc.b, 0.85 * pta), pta)
		TarotRenderer.draw_text_fit(ci, font, pt_r.get_center(), str(r["play_tag"]), 96.0, 12, Color(ptc.r, ptc.g, ptc.b, pta), 10, 0.6)

func _draw_circular_portrait(ci: CanvasItem, center: Vector2, rad: float, art_id: String, rim_col: Color, rim_w: float, tint: Color = Color.WHITE) -> void:
	ci.draw_circle(center + Vector2(0.0, 3.0), rad + 2.0, Color(0.0, 0.0, 0.0, 0.56))
	ci.draw_circle(center, rad + 1.5, Color(0.06, 0.048, 0.038, 0.96))
	if art_id.begins_with("res://"):
		var direct_tex := TarotRenderer.get_tex(art_id)
		if direct_tex != null:
			if art_id.find("avatar_") != -1:
				var d := (rad + 3.0) * 2.0
				ci.draw_texture_rect(direct_tex, Rect2(center - Vector2(rad + 3.0, rad + 3.0), Vector2(d, d)), false, tint)
				ci.draw_arc(center, rad + 1.5, 0.0, TAU, 28, rim_col, rim_w * 0.7)
				return
			var m_pts_d := PackedVector2Array()
			var m_uvs_d := PackedVector2Array()
			var m_cols_d := PackedColorArray()
			var asp_d := float(direct_tex.get_width()) / maxf(1.0, float(direct_tex.get_height()))
			var rx := 0.44
			var ry := rx * asp_d
			for k in range(20):
				var a := float(k) * TAU / 20.0
				m_pts_d.append(center + Vector2(cos(a), sin(a)) * (rad - 1.0))
				m_uvs_d.append(Vector2(0.5, 0.44) + Vector2(cos(a) * rx, sin(a) * ry))
				m_cols_d.append(tint)
			ci.draw_polygon(m_pts_d, m_cols_d, m_uvs_d, direct_tex)
			ci.draw_arc(center, rad + 1.5, 0.0, TAU, 28, rim_col, rim_w)
			return
	var tex := TarotRenderer.unit_texture(art_id)
	if tex != null:
		var m_pts := PackedVector2Array()
		var m_uvs := PackedVector2Array()
		var m_cols := PackedColorArray()
		var focus := CardShowcase.portrait_focus(art_id, tex)
		var radius := Vector2(focus.z, focus.z * tex.get_width() / float(tex.get_height()))
		for k in range(20):
			var a := float(k) * TAU / 20.0
			m_pts.append(center + Vector2(cos(a), sin(a)) * (rad - 1.0))
			m_uvs.append(Vector2(focus.x, focus.y) + Vector2(cos(a), sin(a)) * radius)
			m_cols.append(tint)
		ci.draw_polygon(m_pts, m_cols, m_uvs, tex)
	ci.draw_arc(center, rad + 1.5, 0.0, TAU, 28, rim_col, rim_w)

func _draw_offscreen_badge(ci: CanvasItem, font: Font, r: Dictionary, pos: Vector2, rank_i: int, rel_m: float) -> void:
	_draw_racer_avatar(ci, font, pos, 21.0, r, rank_i)
	var m_txt := "+%.1fm" % rel_m if rel_m >= 0.0 else "%.1fm" % rel_m
	var pill := Rect2(pos.x - 36.0, pos.y + 22.0, 72.0, 21.0)
	TarotRenderer.draw_sleek_pill(ci, pill, Color(0.05, 0.04, 0.035, 0.92), r["accent"], 0.95)
	TarotRenderer.draw_text_outlined(ci, font, pill.get_center(), m_txt, 13, CardData.COL_IVORY_LIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.5)

func _draw_racer_avatar(ci: CanvasItem, font: Font, center: Vector2, rad: float, r: Dictionary, rank_i: int) -> void:
	var rim: Color = CardData.COL_GOLD_BRIGHT if bool(r["is_player"]) else r["accent"]
	_draw_circular_portrait(ci, center, rad, str(r["art"]), rim, 2.2)
	if rank_i > 0:
		var bc := center + Vector2(rad * 0.82, -rad * 0.76)
		var r_col := CardData.COL_GOLD_BRIGHT if rank_i == 1 else (Color(0.82, 0.88, 0.96, 1.0) if rank_i == 2 else (Color(0.84, 0.58, 0.36, 1.0) if rank_i == 3 else Color(0.60, 0.56, 0.54, 1.0)))
		ci.draw_circle(bc, 10.5, Color(0.08, 0.06, 0.05, 0.98))
		ci.draw_arc(bc, 10.5, 0.0, TAU, 16, r_col, 1.8)
		TarotRenderer.draw_text_outlined(ci, font, bc, str(rank_i), 12, r_col, Color(0.03, 0.02, 0.01, 0.96), 1.4)

func _draw_left_progress_rail(ci: CanvasItem, font: Font, top_safe_lift: float) -> void:
	var me: Dictionary = racers[0]
	var rank_me := _live_rank_of(0)
	var ball_c := Vector2(50.0, 148.0 + top_safe_lift)
	var comp_tex := TarotRenderer.get_tex("res://assets/relics/compass.png")
	if comp_tex != null:
		ci.draw_texture_rect(comp_tex, Rect2(ball_c - Vector2(33.0, 33.0), Vector2(66.0, 66.0)), false, Color(0.92, 0.88, 0.80, 0.95))
	ci.draw_circle(ball_c, 22.0, Color(0.06, 0.05, 0.04, 0.88))
	ci.draw_arc(ball_c, 22.0, 0.0, TAU, 24, CardData.COL_GOLD_BRIGHT if rank_me == 1 else CardData.COL_STORM, 2.2)
	TarotRenderer.draw_text_outlined(ci, font, ball_c + Vector2(-5.0, 0.0), str(rank_me), 22, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.98), 2.2)
	TarotRenderer.draw_text_outlined(ci, font, ball_c + Vector2(11.0, 5.0), "/4", 12, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.98), 1.4)

	var y_top := ball_c.y + 48.0
	var y_bot := 760.0
	ci.draw_line(Vector2(50.0, y_top), Vector2(50.0, y_bot), Color(0.04, 0.03, 0.025, 0.92), 10.0)
	ci.draw_line(Vector2(50.0, y_top), Vector2(50.0, y_bot), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.58), 2.4)

	var prog := clampf(float(me["dist"]) / TRACK_DIST, 0.0, 1.0)
	var cur_y := lerpf(y_bot, y_top, prog)
	ci.draw_line(Vector2(50.0, y_bot), Vector2(50.0, cur_y), CardData.COL_GOLD_BRIGHT, 4.2)

	# 3 处星门补牌节点（未过门显示微缩塔罗卡背 +3，已过门化为实心黑金星印圆章，绝不与进度金线糊叠）
	var back_tex := TarotRenderer.get_tex("res://assets/race/card_back_race.png")
	if back_tex == null:
		back_tex = TarotRenderer.get_tex("res://assets/ui/card_back.png")
	for cp_i in range(CHECKPOINTS.size()):
		var cy := lerpf(y_bot, y_top, CHECKPOINTS[cp_i] / TRACK_DIST)
		var passed := float(me["dist"]) >= CHECKPOINTS[cp_i]
		if passed:
			var pc := Vector2(50.0, cy)
			ci.draw_circle(pc, 11.0, Color(0.10, 0.08, 0.055, 0.98))
			ci.draw_arc(pc, 11.0, 0.0, TAU, 18, CardData.COL_GOLD_BRIGHT, 1.8)
			TarotRenderer.draw_text_outlined(ci, font, pc, "✓", 11, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.4)
		else:
			# 严格 2:3 比例微缩塔罗卡背（26 × 39），零拉伸变形
			var card_r := Rect2(37.0, cy - 19.5, 26.0, 39.0)
			ci.draw_rect(Rect2(card_r.position + Vector2(0, 2), card_r.size), Color(0, 0, 0, 0.55), true)
			if back_tex != null:
				ci.draw_texture_rect(back_tex, card_r, false, Color(1.08, 1.04, 0.98, 1.0))
			else:
				ci.draw_rect(card_r, Color(0.14, 0.24, 0.34, 0.96), true)
			ci.draw_rect(card_r, CardData.COL_GOLD_BRIGHT, false, 1.4)
			TarotRenderer.draw_text_outlined(ci, font, card_r.get_center(), "+3", 11, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.6)

	ci.draw_circle(Vector2(50.0, cur_y), 9.5, CardData.COL_GOLD_BRIGHT)
	ci.draw_arc(Vector2(50.0, cur_y), 9.5, 0.0, TAU, 18, Color(0.08, 0.04, 0.02, 0.96), 2.0)
	var rem_m := maxi(0, int(roundf(TRACK_DIST - float(me["dist"]))))
	var m_pill := Rect2(14.0, cur_y + 14.0, 72.0, 23.0)
	TarotRenderer.draw_sleek_pill(ci, m_pill, Color(0.08, 0.065, 0.05, 0.96), CardData.COL_GOLD_FX, 1.0)
	TarotRenderer.draw_text_outlined(ci, font, m_pill.get_center(), "%dm" % rem_m, 13, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.96), 1.4)

func _draw_side_helper_buttons(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	_draw_icon_medallion_btn(ci, font, BTN_EMOTE, "emote", emote_drawer_open, BTN_EMOTE.has_point(hover_pos))
	_draw_icon_medallion_btn(ci, font, BTN_GUIDE, "book", guide_open, BTN_GUIDE.has_point(hover_pos))

func _draw_icon_medallion_btn(ci: CanvasItem, font: Font, rect: Rect2, kind: String, active: bool, hovered: bool) -> void:
	var c := rect.get_center()
	var press_v := float(_btn_pulse.get(kind, 0.0))
	var press_sc := 1.0 - sin(press_v * PI) * 0.14
	var rad := minf(rect.size.x, rect.size.y) * 0.48 * press_sc
	var is_dim := ((kind == "reset" or kind == "hint") and not active)
	# 立体深阴影 + 黑曜石/绯红珐琅底 + 双环古董黄铜雕花边
	ci.draw_circle(c + Vector2(0.0, 3.0), rad + 1.5, Color(0.0, 0.0, 0.0, 0.56))
	var fill_col := Color(0.26, 0.07, 0.06, 0.96) if (active and kind != "reset" and kind != "hint") else (Color(0.11, 0.085, 0.062, 0.95) if not is_dim else Color(0.06, 0.05, 0.04, 0.72))
	var rim_col := CardData.COL_GOLD_BRIGHT if (active or hovered) else (CardData.COL_BRASS_LIGHT if not is_dim else Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.42))
	ci.draw_circle(c, rad, fill_col)
	ci.draw_arc(c, rad, 0.0, TAU, 28, rim_col, 2.2 if (active or hovered) else 1.7)
	ci.draw_arc(c, rad - 4.0, 0.0, TAU, 24, Color(rim_col.r, rim_col.g, rim_col.b, 0.36), 1.0)
	for k in range(4):
		var a := float(k) * PI * 0.5
		TarotRenderer.draw_diamond(ci, c + Vector2(cos(a), sin(a)) * rad, 2.5, rim_col)

	var ic_col := CardData.COL_GOLD_BRIGHT if (active or hovered) else (CardData.COL_IVORY_LIGHT if not is_dim else Color(0.55, 0.50, 0.44, 0.52))
	if kind == "emote":
		ci.draw_arc(c + Vector2(0.0, -2.0), 11.0, -PI * 0.85, PI * 0.65, 22, ic_col, 2.0)
		ci.draw_line(c + Vector2(-9.0, 4.5), c + Vector2(-12.0, 10.5), ic_col, 2.0)
		ci.draw_line(c + Vector2(-12.0, 10.5), c + Vector2(-3.0, 8.0), ic_col, 2.0)
		for dx in [-5.2, 0.0, 5.2]:
			ci.draw_circle(c + Vector2(dx, -2.0), 1.8, ic_col)
	elif kind == "book":
		var l_page := PackedVector2Array([c + Vector2(-12.0, -7.2), c + Vector2(-1.4, -4.8), c + Vector2(-1.4, 9.0), c + Vector2(-12.0, 6.6)])
		var r_page := PackedVector2Array([c + Vector2(12.0, -7.2), c + Vector2(1.4, -4.8), c + Vector2(1.4, 9.0), c + Vector2(12.0, 6.6)])
		ci.draw_polyline(l_page + PackedVector2Array([l_page[0]]), ic_col, 1.8)
		ci.draw_polyline(r_page + PackedVector2Array([r_page[0]]), ic_col, 1.8)
		ci.draw_line(c + Vector2(-9.0, -2.0), c + Vector2(-3.8, -0.8), Color(ic_col.r, ic_col.g, ic_col.b, 0.72), 1.3)
		ci.draw_line(c + Vector2(-9.0, 2.5), c + Vector2(-3.8, 3.7), Color(ic_col.r, ic_col.g, ic_col.b, 0.72), 1.3)
		ci.draw_line(c + Vector2(3.8, -0.8), c + Vector2(9.0, -2.0), Color(ic_col.r, ic_col.g, ic_col.b, 0.72), 1.3)
		ci.draw_line(c + Vector2(3.8, 3.7), c + Vector2(9.0, 2.5), Color(ic_col.r, ic_col.g, ic_col.b, 0.72), 1.3)
		TarotRenderer.draw_diamond(ci, c + Vector2(0.0, -9.2), 2.8, CardData.COL_GOLD_BRIGHT)
	elif kind == "hint":
		# 璀璨四角启明星（一键智能荐牌图标）
		var r_out := 12.0
		var r_in := 3.6
		var star_pts := PackedVector2Array()
		for si in range(8):
			var sa := float(si) * PI * 0.25 - PI * 0.5
			var sr := r_out if si % 2 == 0 else r_in
			star_pts.append(c + Vector2(cos(sa), sin(sa)) * sr)
		ci.draw_polygon(star_pts, PackedColorArray([ic_col, ic_col, ic_col, ic_col, ic_col, ic_col, ic_col, ic_col]))
		ci.draw_circle(c + Vector2(8.0, -8.0), 1.8, CardData.COL_GOLD_BRIGHT)
		ci.draw_circle(c + Vector2(-8.5, 7.5), 1.4, CardData.COL_GOLD_BRIGHT)
	elif kind == "reset":
		ci.draw_arc(c, 10.0, -PI * 0.68, PI * 0.92, 22, ic_col, 2.2)
		var tip := c + Vector2(cos(-PI * 0.68), sin(-PI * 0.68)) * 10.0
		ci.draw_line(tip, tip + Vector2(6.2, -1.5), ic_col, 2.2)
		ci.draw_line(tip, tip + Vector2(2.0, 6.0), ic_col, 2.2)

	# 悬停微标签 Tooltip（兼顾高级圆章感与零学习成本）
	if hovered:
		var tip_txt := "表情" if kind == "emote" else ("秘典" if kind == "book" else ("荐牌" if kind == "hint" else "重选"))
		var tip_r := Rect2(c.x - 24.0, rect.position.y - 26.0, 48.0, 21.0)
		TarotRenderer.draw_sleek_pill(ci, tip_r, Color(0.06, 0.048, 0.036, 0.96), CardData.COL_GOLD_BRIGHT, 0.98)
		TarotRenderer.draw_text_outlined(ci, font, tip_r.get_center(), tip_txt, 12, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.4)

func _draw_icon_hourglass(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var w := r * 0.78
	ci.draw_line(c + Vector2(-w, -r), c + Vector2(w, -r), col, 1.8)
	ci.draw_line(c + Vector2(-w, r), c + Vector2(w, r), col, 1.8)
	ci.draw_line(c + Vector2(-w * 0.85, -r), c + Vector2(w * 0.85, r), col, 1.5)
	ci.draw_line(c + Vector2(w * 0.85, -r), c + Vector2(-w * 0.85, r), col, 1.5)
	ci.draw_polygon(PackedVector2Array([c + Vector2(-w * 0.55, r - 1.0), c + Vector2(w * 0.55, r - 1.0), c + Vector2(0.0, r * 0.25)]), PackedColorArray([col, col, col]))

func _draw_icon_wing(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	# 精致三翎疾风羽翼速度符号
	ci.draw_polyline(PackedVector2Array([c + Vector2(-r, r * 0.35), c + Vector2(r * 0.2, -r * 0.65), c + Vector2(r, -r * 0.15)]), col, 2.0)
	ci.draw_line(c + Vector2(-r * 0.7, r * 0.65), c + Vector2(r * 0.6, -r * 0.05), Color(col.r, col.g, col.b, 0.82), 1.6)
	ci.draw_line(c + Vector2(-r * 0.3, r * 0.85), c + Vector2(r * 0.45, r * 0.42), Color(col.r, col.g, col.b, 0.62), 1.4)

func _draw_icon_cards_mini(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	# 迷你双叠塔罗牌图标（代表手牌上限）
	var r1 := Rect2(c + Vector2(-r * 0.85, -r * 0.95), Vector2(r * 1.15, r * 1.6))
	var r2 := Rect2(c + Vector2(-r * 0.25, -r * 0.65), Vector2(r * 1.15, r * 1.6))
	ci.draw_rect(r1, Color(0.08, 0.11, 0.17, 0.92), true)
	ci.draw_rect(r1, Color(col.r, col.g, col.b, 0.72), false, 1.3)
	ci.draw_rect(r2, Color(0.11, 0.14, 0.21, 0.96), true)
	ci.draw_rect(r2, col, false, 1.5)

func _draw_hand_cap_indicator(ci: CanvasItem, font: Font, hand_cnt: int, max_hand: int) -> void:
	# 迷你塔罗叠牌扇图标 + 醒目衬线分式数字 8/9（彻底删掉死板的“手牌”两字！）
	var near_full := hand_cnt >= max_hand - 1
	var c := Vector2(VIEW_W - 64.0, 1202.0)
	var rim := CardData.COL_WAX_LIGHT if hand_cnt >= max_hand else (CardData.COL_GOLD_BRIGHT if near_full else CardData.COL_BRASS_LIGHT)
	var back_tex := TarotRenderer.get_tex("res://assets/race/card_back_race.png")
	if back_tex == null:
		back_tex = TarotRenderer.get_tex("res://assets/ui/card_back.png")
	# 后层微偏叠牌 + 前层主牌卡背
	var b1 := Rect2(c + Vector2(-28.0, -25.0), Vector2(34.0, 50.0))
	var b2 := Rect2(c + Vector2(-14.0, -28.0), Vector2(36.0, 54.0))
	if back_tex != null:
		ci.draw_texture_rect(back_tex, b1, false, Color(0.68, 0.64, 0.60, 0.85))
		ci.draw_rect(b1, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65), false, 1.2)
		ci.draw_texture_rect(back_tex, b2, false, Color(0.96, 0.92, 0.88, 0.96))
		ci.draw_rect(b2, rim, false, 1.6)
	# 中央黑金胶囊衬托大号衬线数字 8/9
	var num_pill := Rect2(c + Vector2(-24.0, -10.0), Vector2(56.0, 26.0))
	TarotRenderer.draw_sleek_pill(ci, num_pill, Color(0.05, 0.04, 0.032, 0.94), rim, 1.0)
	var disp_f: Font = _font_display if _font_display != null else font
	TarotRenderer.draw_text_outlined(ci, disp_f, Vector2(num_pill.get_center().x - 10.0, num_pill.get_center().y), str(hand_cnt), 19, rim, Color(0.02, 0.01, 0.01, 0.98), 2.0)
	TarotRenderer.draw_text_outlined(ci, font, Vector2(num_pill.get_center().x + 11.0, num_pill.get_center().y + 2.0), "/%d" % max_hand, 13, CardData.COL_IVORY_LIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.4)
	# 检测星门临近爆牌预警（距下一座星门 <= 65m 且手牌已达 max_hand - 2 以上）
	var gate_warn_dist := -1.0
	if state == SubState.RACING and not racers.is_empty():
		var me_d := float(racers[0]["dist"])
		var cp_i := int(racers[0]["next_cp_idx"])
		if cp_i < CHECKPOINTS.size():
			var d_to_cp := CHECKPOINTS[cp_i] - me_d
			if d_to_cp > 0.0 and d_to_cp <= 65.0 and hand_cnt >= max_hand - 2:
				gate_warn_dist = d_to_cp
	if near_full or warning_overflow_t > 0.0 or gate_warn_dist > 0.0:
		var pulse := 0.78 + 0.22 * sin(anim_t * 6.5)
		var warn_w := 118.0 if gate_warn_dist > 0.0 else 92.0
		var warn_r := Rect2(VIEW_W - warn_w - 14.0, 1142.0, warn_w, 24.0)
		TarotRenderer.draw_sleek_pill(ci, warn_r, Color(0.28, 0.07, 0.06, 0.96 * pulse), CardData.COL_GOLD_BRIGHT if (near_full or gate_warn_dist > 0.0) else CardData.COL_WAX_LIGHT, 1.0)
		var w_txt := "✦ 已满" if hand_cnt >= max_hand else (
			"✦ %dm 防爆牌" % int(ceilf(gate_warn_dist)) if gate_warn_dist > 0.0 else "✦ 余 %d" % (max_hand - hand_cnt)
		)
		TarotRenderer.draw_text_outlined(ci, font, warn_r.get_center(), w_txt, 12, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.01, 0.01, 0.98), 1.4)

func _draw_toasts(ci: CanvasItem, font: Font, top_safe_lift: float) -> void:
	# 瘦身轻量化提示胶囊，避免大黑块横压顶部浑天仪日蚀核心
	var base_y := (172.0 if state == SubState.MOUNT_PICK else 112.0) + top_safe_lift
	for ti in range(fx_toasts.size()):
		var t_item: Dictionary = fx_toasts[ti]
		var a := clampf(float(t_item["t"]) / 0.35, 0.0, 1.0)
		var r := Rect2(VIEW_W * 0.5 - 156.0, base_y + float(ti) * 30.0, 312.0, 26.0)
		var col: Color = (t_item["col"] as Color).lerp(CardData.COL_UI_TEXT, 0.62)
		TarotRenderer.draw_sleek_pill(ci, r, Color(0.06, 0.048, 0.038, 0.84 * a), Color(col.r, col.g, col.b, 0.85 * a), 0.96)
		TarotRenderer.draw_text_fit(ci, font, r.get_center(), str(t_item["text"]), r.size.x - 20.0, 14, Color(col.r, col.g, col.b, a), 10, 0.8)

# ── 3 & 4. 3-Slice 零变形青石红蜡雕刻石碑结算榜与等比四圣物宝箱 ────────────────
func _draw_modal_tablet(ci: CanvasItem, rect: Rect2) -> void:
	var sh := rect.grow(8.0)
	sh.position += Vector2(0.0, 10.0)
	ci.draw_rect(sh, Color(0.0, 0.0, 0.0, 0.62), true)
	var mtex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if mtex != null:
		# 3-Slice 竖向等比切片绘制（原图 664×884）：
		# 顶盖(0..196)与底盖(724..884)严格按横宽缩放 s 等比渲染 -> 红蜡印与四角日月 100% 正圆零压扁！
		var tw := float(mtex.get_width())
		var th := float(mtex.get_height())
		var s := rect.size.x / maxf(1.0, tw)
		var src_top_h := 196.0
		var src_bot_h := 160.0
		var src_mid_h := th - src_top_h - src_bot_h
		var dst_top_h := src_top_h * s
		var dst_bot_h := src_bot_h * s
		var dst_mid_h := maxf(0.0, rect.size.y - dst_top_h - dst_bot_h)
		# 1) 顶盖（正圆火漆红蜡印 + 双太阳角饰）
		ci.draw_texture_rect_region(mtex, Rect2(rect.position.x, rect.position.y, rect.size.x, dst_top_h), Rect2(0.0, 0.0, tw, src_top_h))
		# 2) 中段（等比截取或两片无缝衔接，左右藤蔓粗细零畸变）
		var mid_y := rect.position.y + dst_top_h
		var max_one_h := src_mid_h * s
		if dst_mid_h <= max_one_h:
			var cut_h := dst_mid_h / s
			var cut_y := src_top_h + (src_mid_h - cut_h) * 0.5
			ci.draw_texture_rect_region(mtex, Rect2(rect.position.x, mid_y, rect.size.x, dst_mid_h), Rect2(0.0, cut_y, tw, cut_h))
		else:
			var half_dst := dst_mid_h * 0.5
			var half_src := minf(src_mid_h, half_dst / s)
			ci.draw_texture_rect_region(mtex, Rect2(rect.position.x, mid_y, rect.size.x, half_dst), Rect2(0.0, src_top_h, tw, half_src))
			ci.draw_texture_rect_region(mtex, Rect2(rect.position.x, mid_y + half_dst, rect.size.x, dst_mid_h - half_dst), Rect2(0.0, th - src_bot_h - half_src, tw, half_src))
		# 3) 底盖（双月牙角饰 + 底部雕花）
		ci.draw_texture_rect_region(mtex, Rect2(rect.position.x, rect.end.y - dst_bot_h, rect.size.x, dst_bot_h), Rect2(0.0, th - src_bot_h, tw, src_bot_h))
	else:
		TarotRenderer.draw_ornate_panel(ci, rect, Color(0.14, 0.11, 0.09, 0.98), Color(0.06, 0.05, 0.04, 0.99), CardData.COL_GOLD_FX, true)

func _draw_round_result(ci: CanvasItem, font: Font, _hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float) -> void:
	_draw_sanctum_backdrop(ci, vfx_node, 0.24)
	var top := top_safe_lift
	var my_rank := int((racers[0]["round_ranks"] as Array)[round_idx])
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 92.0 + top), "第 %d 轮完赛 · 第 %d 名" % [round_idx + 1, my_rank], 34, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.98), 2.8)
	var ban := Rect2(84.0, 124.0 + top, VIEW_W - 168.0, 40.0)
	TarotRenderer.draw_inscription_banner(ci, ban, Color(1.08, 1.0, 0.90, 1.0), 0.96)
	TarotRenderer.draw_text_fit(ci, font, ban.get_center(), "三轮积分赛（+5 / +3 / +2 / +1）· 即将进入下一轮择骑", ban.size.x - 56.0, 14, CardData.COL_IVORY_LIGHT, 11, 0.8)

	var tab_ent := clampf(state_enter_t / 0.34, 0.0, 1.0)
	var tab_dy := (1.0 - pow(tab_ent, 2.2)) * 24.0
	var tablet := Rect2(20.0, 174.0 + top + tab_dy, 680.0, 742.0)
	_draw_modal_tablet(ci, tablet)
	_draw_standings_table(ci, font, tablet)
	TarotRenderer.draw_ornate_button(ci, BTN_NEXT_ROUND, font, "进入第 %d 轮 · 择骑备战" % (round_idx + 2), 20, "crimson", true, 0.55 + 0.35 * sin(anim_t * 4.2))

func _draw_standings_table(ci: CanvasItem, font: Font, tablet: Rect2) -> void:
	# 配合 3-Slice 零畸变石碑，严格锚定在正圆红蜡火漆印正下方与黑曜石内腔之内
	var s := tablet.size.x / 664.0
	var in_l := tablet.position.x + roundf(97.0 * s)
	var in_r := tablet.end.x - roundf(97.0 * s)
	var head_y := tablet.position.y + roundf(152.0 * s)
	var bot_safe := tablet.end.y - roundf(104.0 * s)
	var avail_h := bot_safe - (head_y + 22.0)
	var row_step := floorf(avail_h / 4.0)
	var row_h := row_step - 8.0

	var cols_x: Array[float] = [in_l + 26.0, in_l + 88.0, in_l + 178.0, in_l + 268.0, in_l + 358.0, in_r - 36.0]
	var headers: Array[String] = ["名次", "执牌者", "第一轮", "第二轮", "第三轮", "总积分"]
	for ci_i in range(headers.size()):
		TarotRenderer.draw_text_outlined(ci, font, Vector2(cols_x[ci_i], head_y), headers[ci_i], 16, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.96), 1.5)
	TarotRenderer.draw_fade_rule(ci, Vector2(tablet.get_center().x, head_y + 16.0), in_r - in_l, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.55))

	var medals: Array[String] = ["I", "II", "III", "IV"]
	var standings := _sorted_standings()
	var score_roll := clampf((state_enter_t - 0.16) / 0.58, 0.0, 1.0)
	var score_ease := 1.0 - pow(1.0 - score_roll, 2.5)
	for row_i in range(standings.size()):
		var r: Dictionary = racers[standings[row_i]]
		var row_ent := clampf((state_enter_t - 0.05 - float(row_i) * 0.075) / 0.28, 0.0, 1.0)
		var row_dx := (1.0 - (1.0 - pow(1.0 - row_ent, 3.0))) * -32.0
		var row_r := Rect2(in_l + row_dx, head_y + 26.0 + float(row_i) * row_step, in_r - in_l, row_h)
		var is_me := bool(r["is_player"])
		var row_fill := Color(0.26, 0.18, 0.08, 0.64 * row_ent) if is_me else Color(0.07, 0.058, 0.048, 0.58 * row_ent)
		if is_me:
			TarotRenderer.draw_gradient_ribbon(ci, row_r, row_fill, CardData.COL_BRASS_LIGHT)
		else:
			TarotRenderer.draw_fade_rule(ci, Vector2(row_r.get_center().x, row_r.end.y), row_r.size.x, Color(CardData.COL_BRASS, 0.60 * row_ent))

		var cy := row_r.get_center().y
		var m_col := CardData.COL_GOLD_BRIGHT if row_i == 0 else CardData.COL_IVORY_LIGHT
		ci.draw_circle(Vector2(cols_x[0] + row_dx, cy), 15.5, Color(0.11, 0.08, 0.055, 0.96 * row_ent))
		ci.draw_arc(Vector2(cols_x[0] + row_dx, cy), 15.5, 0.0, TAU, 22, Color(m_col.r, m_col.g, m_col.b, row_ent), 1.8)
		TarotRenderer.draw_text_outlined(ci, font, Vector2(cols_x[0] + row_dx, cy), medals[mini(row_i, 3)], 14, Color(m_col.r, m_col.g, m_col.b, row_ent), Color(0.03, 0.02, 0.01, 0.96 * row_ent), 1.4)

		_draw_racer_avatar(ci, font, Vector2(cols_x[1] + row_dx, cy - 11.0), 18.5, r, 0)
		TarotRenderer.draw_text_fit(ci, font, Vector2(cols_x[1] + row_dx, cy + 23.0), str(r["name"]), 76.0, 14, CardData.COL_GOLD_BRIGHT if is_me else CardData.COL_IVORY_LIGHT, 10, 0.8)

		for rd in range(TOTAL_ROUNDS):
			var mx := cols_x[2 + rd] + row_dx
			var m_id := int((r["round_mounts"] as Array)[rd])
			if m_id >= 0 and rd <= round_idx:
				var m_def: Dictionary = MOUNTS[m_id]
				var t_val := float((r["round_times"] as Array)[rd])
				var r_rk := int((r["round_ranks"] as Array)[rd])
				TarotRenderer.draw_text_fit(ci, font, Vector2(mx, cy - 11.0), str(m_def["short"]), 82.0, 14, CardData.COL_UI_PRIMARY, 12, 0.8)
				TarotRenderer.draw_text_fit(ci, font, Vector2(mx, cy + 13.0), _fmt_time(t_val), 84.0, 14, CardData.COL_UI_TEXT, 12, 0.8)
				if r_rk == 1:
					var win_pulse := 1.0 + (0.08 * sin(anim_t * 5.0 + float(rd)) if rd == round_idx else 0.0)
					var win_r := Rect2(mx + 22.0, cy - 32.0, 20.0 * win_pulse, 16.0 * win_pulse)
					ci.draw_rect(win_r, Color(0.68, 0.14, 0.10, 0.96), true)
					ci.draw_rect(win_r, CardData.COL_GOLD_BRIGHT, false, 1.0)
					TarotRenderer.draw_text_outlined(ci, font, win_r.get_center(), "胜", 10, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.01, 0.01, 0.96), 1.2)
			else:
				TarotRenderer.draw_text_outlined(ci, font, Vector2(mx, cy), "—", 16, CardData.COL_UI_MUTED, Color(0.03, 0.02, 0.01, 0.9), 1.2)

		var delta_pt := int((r["round_pts"] as Array)[round_idx])
		var final_pts := int(r["total_pts"])
		var prev_pts := maxi(0, final_pts - delta_pt)
		var shown_pts := int(roundf(lerpf(float(prev_pts), float(final_pts), score_ease)))
		TarotRenderer.draw_text_outlined(ci, font, Vector2(cols_x[5] + row_dx, cy - 9.0), "%d" % shown_pts, 22, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.98), 2.2)
		TarotRenderer.draw_text_fit(ci, font, Vector2(cols_x[5] + row_dx, cy + 17.0), "+%d分" % delta_pt, 64.0, 11, Color(0.56, 0.96, 0.72, row_ent), 9, 0.8)

func _fmt_time(sec: float) -> String:
	var whole := int(floorf(sec))
	var ms := int(roundf((sec - float(whole)) * 1000.0)) % 1000
	return "%d秒%03d" % [whole, ms]

func _draw_final_result(ci: CanvasItem, font: Font, _hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float) -> void:
	_draw_sanctum_backdrop(ci, vfx_node, 0.24)
	var top := top_safe_lift
	var standings := _sorted_standings()
	var my_final_rank := standings.find(0) + 1
	var me: Dictionary = racers[0]

	var wins := 0
	for rk in (me["round_ranks"] as Array):
		if int(rk) == 1:
			wins += 1
	var comment := "三战全胜 · 统御星轨" if wins == 3 else ("运筹帷幄 · 田忌奇谋" if my_final_rank == 1 else ("三战一胜 · 逆天改命" if wins >= 1 else "蓄力再战 · 静候翻盘"))

	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 76.0 + top), "终局裁定 · 第 %d 名" % my_final_rank, 34, CardData.COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.98), 2.8)
	var ban := Rect2(66.0, 106.0 + top, VIEW_W - 132.0, 38.0)
	TarotRenderer.draw_inscription_banner(ci, ban, Color(1.08, 1.0, 0.90, 1.0), 0.96)
	TarotRenderer.draw_text_fit(ci, font, ban.get_center(), "%s  ·  三轮总耗时 %s" % [comment, _fmt_time(float(me["total_time"]))], ban.size.x - 56.0, 14, CardData.COL_GOLD_BRIGHT, 11, 0.8)

	var f_shake := Vector2.ZERO
	if cam_shake_t > 0.0:
		var skf := cam_shake_amp * clampf(cam_shake_t / 0.22, 0.0, 1.0)
		f_shake = Vector2(sin(anim_t * 64.0) * skf, cos(anim_t * 52.0) * skf * 0.65)
	var tab_ent_f := clampf(state_enter_t / 0.34, 0.0, 1.0)
	var tab_dy_f := (1.0 - pow(tab_ent_f, 2.2)) * 22.0
	var tablet := Rect2(20.0 + f_shake.x, 146.0 + top + tab_dy_f + f_shake.y, 680.0, 668.0)
	_draw_modal_tablet(ci, tablet)
	_draw_standings_table(ci, font, tablet)

	# 四档圣物秘仪奖匣（两段式蓄力震颤 → 弹跳通天金柱开匣仪式！）
	var chest_y := 852.0 + top * 0.45
	var chest_names: Array[String] = ["冠位圣匣", "圣血金匣", "星盘秘匣", "沙漏补给"]
	var chest_relics: Array[String] = ["crown", "chalice", "compass", "hourglass"]
	var chest_cols: Array[Color] = [CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, CardData.COL_STORM, CardData.COL_IVORY_LIGHT]
	var cw := 158.0
	var ch := 178.0
	var gap := 12.0
	var sx := (VIEW_W - (cw * 4.0 + gap * 3.0)) * 0.5
	for i in range(4):
		var active := (i == my_final_rank - 1)
		var hover_bob := sin(anim_t * 3.0) * 4.0 if active else 0.0
		var c_ent := clampf((state_enter_t - 0.14 - float(i) * 0.055) / 0.30, 0.0, 1.0)
		var c_slide := (1.0 - (1.0 - pow(1.0 - c_ent, 3.0))) * 26.0
		var cr := Rect2(sx + float(i) * (cw + gap) + f_shake.x * 0.5, chest_y - (8.0 if active else 0.0) + c_slide + f_shake.y * 0.5, cw, ch)
		var cc: Color = chest_cols[i]
		var cx := cr.get_center().x
		var ic_c := Vector2(cx, cr.position.y + 84.0 + hover_bob)

		# 开匣两段形变：蓄力阶段剧烈左右摇晃压扁 -> 爆裂阶段向上弹跳拉伸 + 通天圣光光柱
		var box_sx := 1.0
		var box_sy := 1.0
		var box_rot := 0.0
		var beam_a := 0.0
		if active and chest_opened:
			if chest_open_t > 0.96:
				# 阶段 1：蓄力剧烈震颤
				var chg := 1.0 - (chest_open_t - 0.96) / 0.34
				box_rot = sin(anim_t * 58.0) * (0.08 + chg * 0.14)
				box_sx = 1.0 + chg * 0.10
				box_sy = 1.0 - chg * 0.09
				ic_c.y += chg * 5.0
				beam_a = chg * 0.45
			elif chest_open_t > 0.0:
				# 阶段 2：弹跳绽放通天圣光
				var bu := 1.0 - chest_open_t / 0.96
				var pop := sin(minf(1.0, bu * 2.2) * PI)
				box_sx = 1.0 - pop * 0.08
				box_sy = 1.0 + pop * 0.16
				ic_c.y -= pop * 18.0
				beam_a = (1.0 - bu * 0.72) * 0.85
			else:
				# 已开启常驻圣光呼吸
				beam_a = 0.24 + 0.08 * sin(anim_t * 3.5)

		# 哥特尖拱穹顶圣龛展台（彻底告别死板方盒子：顶部优雅尖拱光龛 + 纤细渐隐柱线 + 弧形月牙底座，零夹挤！）
		_draw_gothic_niche_pedestal(ci, cr, cc, active, chest_opened)
		if active:
			if beam_a > 0.01:
				var bw_top := 36.0 + beam_a * 28.0
				var bw_bot := 24.0 + beam_a * 14.0
				var beam_top_y := cr.position.y - 46.0
				ci.draw_polygon(
					PackedVector2Array([Vector2(cx - bw_top, beam_top_y), Vector2(cx + bw_top, beam_top_y), Vector2(cx + bw_bot, ic_c.y + 18.0), Vector2(cx - bw_bot, ic_c.y + 18.0)]),
					PackedColorArray([Color(cc.r, cc.g, cc.b, 0.0), Color(cc.r, cc.g, cc.b, 0.0), Color(1.0, 0.94, 0.72, beam_a * 0.48), Color(1.0, 0.94, 0.72, beam_a * 0.48)])
				)
			for gl_i in range(4):
				var gr := 74.0 - float(gl_i) * 14.0
				var ga := (0.045 + float(gl_i) * 0.035) * (1.45 if chest_opened else 1.0)
				ci.draw_circle(ic_c, gr, Color(cc.r, cc.g, cc.b, ga))
			for ray in range(8):
				var ra := anim_t * (1.1 if chest_opened else 0.5) + float(ray) * (TAU / 8.0)
				ci.draw_line(ic_c + Vector2(cos(ra), sin(ra)) * 22.0, ic_c + Vector2(cos(ra), sin(ra)) * (78.0 if chest_opened else 68.0), Color(cc.r, cc.g, cc.b, 0.28 if chest_opened else 0.18), 2.0)

		# 宝箱底座椭圆柔影（贴地承托，立体感自然）
		var ped_y := cr.position.y + 132.0
		ci.draw_set_transform(Vector2(cx, ped_y), 0.0, Vector2(1.0, 0.24))
		ci.draw_circle(Vector2.ZERO, 48.0, Color(0.0, 0.0, 0.0, 0.58 if active else 0.42))
		ci.draw_arc(Vector2.ZERO, 52.0, 0.0, TAU, 28, Color(cc.r, cc.g, cc.b, 0.42 if active else 0.16), 2.4)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 宝箱主体（严格 1:1 等比居中 + 蓄力摇晃与开匣弹跳形变！）
		var r_tex := TarotRenderer.get_tex("res://assets/race/chest_rank%d.png" % (i + 1))
		if r_tex == null:
			r_tex = TarotRenderer.get_tex("res://assets/relics/%s.png" % chest_relics[i])
		if r_tex != null:
			var box_sz := 112.0 if active else 100.0
			ci.draw_set_transform(ic_c, box_rot, Vector2(box_sx, box_sy))
			var box_tint := Color(1.18, 1.12, 1.0, 1.0) if (active and chest_opened) else (Color(1.06, 1.03, 0.98, 1.0) if active else Color(0.76, 0.74, 0.72, 0.80))
			ci.draw_texture_rect(r_tex, Rect2(Vector2(-box_sz * 0.5, -box_sz * 0.5), Vector2(box_sz, box_sz)), false, box_tint)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var disp_f: Font = _font_display if _font_display != null else font
		TarotRenderer.draw_text_outlined(ci, font, Vector2(cx, cr.position.y + 19.0), "第 %s 名" % ROMAN_NUMS[i + 1], 14, cc if active else CardData.COL_UI_MUTED, Color(0.03, 0.02, 0.01, 0.96), 1.4)
		var sub_nm := ("✦ 已启封" if chest_opened else "点击启封") if active else chest_names[i]
		TarotRenderer.draw_text_outlined(ci, disp_f if active else font, Vector2(cx, cr.end.y - 20.0), chest_names[i] if not active else ("%s · %s" % [chest_names[i], "已启" if chest_opened else "轻点"]), 14 if active else 14, CardData.COL_GOLD_BRIGHT if active else CardData.COL_UI_MUTED, Color(0.03, 0.02, 0.01, 0.96), 1.6)

	# 终局开匣粒子、冲击波与浮字渲染
	for pt: Dictionary in fx_particles:
		var u := clampf(float(pt["t"]) / maxf(0.01, float(pt["max_t"])), 0.0, 1.0)
		var pc: Color = pt["col"]
		ci.draw_circle(pt["pos"], float(pt["r"]) * (0.5 + 0.5 * u), Color(pc.r, pc.g, pc.b, u * 0.95))
	for br: Dictionary in fx_bursts:
		var u := 1.0 - clampf(float(br["t"]) / maxf(0.01, float(br["max_t"])), 0.0, 1.0)
		var col: Color = br["col"]
		ci.draw_arc(br["pos"], lerpf(float(br["r0"]), float(br["r1"]), u), 0.0, TAU, 36, Color(col.r, col.g, col.b, (1.0 - u) * 0.94), 3.4)
	var disp_fl: Font = _font_display if _font_display != null else font
	for fl: Dictionary in fx_floaters:
		var fa := clampf(float(fl["t"]) / maxf(0.01, float(fl["max_t"])), 0.0, 1.0)
		var fc: Color = fl["col"]
		TarotRenderer.draw_text_outlined(ci, disp_fl, fl["pos"], str(fl["text"]), int(fl["fs"]), Color(fc.r, fc.g, fc.b, fa), Color(0.03, 0.01, 0.01, fa * 0.96), 2.2)

	TarotRenderer.draw_ornate_button(ci, BTN_FINAL_AGAIN, font, "再来一局", 20, "crimson", true, 0.55 + 0.35 * sin(anim_t * 4.0))
	TarotRenderer.draw_ornate_button(ci, BTN_FINAL_HUB, font, "返回主厅", 18, "bronze", true)

# ── 5. 青石红蜡石碑版《出牌说明》（严格避让顶部红蜡火漆印与四周雕花金框）────────
func _draw_guide_modal(ci: CanvasItem, font: Font) -> void:
	ci.draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.015, 0.012, 0.01, 0.84), true)
	_draw_modal_tablet(ci, GUIDE_TABLET_RECT)
	# 标题位于石碑顶部红蜡火漆印（底端 y≈264）正下方，庄重不压印
	TarotRenderer.draw_text_outlined(ci, font, Vector2(VIEW_W * 0.5, 290.0), "星 轨 秘 典", 28, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.98), 2.4)

	TarotRenderer.draw_ornate_button(ci, BTN_GUIDE_TAB_COMBO, font, "牌型倍率", 18, "crimson" if guide_tab == 0 else "gold", true)
	TarotRenderer.draw_ornate_button(ci, BTN_GUIDE_TAB_ITEM, font, "秘仪道具", 18, "crimson" if guide_tab == 1 else "gold", true)

	var in_l := GUIDE_TABLET_RECT.position.x + 100.0
	var in_w := GUIDE_TABLET_RECT.size.x - 200.0
	if guide_tab == 0:
		var rows: Array[Array] = [
			["对子", "×1.5"],
			["三张", "×3.0"],
			["炸弹（四张同点）", "×6.0"],
			["三带一 / 三带二", "×2.6 / ×3.6"],
			["连对（2 / 3 / 4 连）", "×3.1 / ×4.4 / ×5.5"],
			["四张顺子", "×1.4"],
			["五张顺子", "×2.2"],
			["六 / 七 / 八张顺子", "×3.4 / ×4.8 / ×6.2"],
		]
		for i in range(rows.size()):
			var rr := Rect2(in_l, 374.0 + float(i) * 70.0, in_w, 60.0)
			TarotRenderer.draw_fade_rule(ci, Vector2(rr.get_center().x, rr.end.y), in_w, Color(CardData.COL_BRASS, 0.56))
			_draw_left_text(ci, font, Vector2(rr.position.x + 18.0, rr.get_center().y), str(rows[i][0]), 20, CardData.COL_UI_TEXT)
			_draw_right_text(ci, font, Vector2(rr.end.x - 18.0, rr.get_center().y), str(rows[i][1]), 20, CardData.COL_UI_PRIMARY)
	else:
		var item_frame_tex := TarotRenderer.get_tex("res://assets/race/card_item_frame.png")
		for i in range(ITEM_KEYS.size()):
			var it: Dictionary = ITEMS[ITEM_KEYS[i]]
			var rr := Rect2(in_l, 374.0 + float(i) * 94.0, in_w, 84.0)
			TarotRenderer.draw_fade_rule(ci, Vector2(rr.get_center().x, rr.end.y + 4), in_w, Color(CardData.COL_BRASS, 0.56))
			var art_r := Rect2(rr.position.x + 10.0, rr.position.y + 7.0, 46.0, 69.0)
			var c_tex := TarotRenderer.get_tex(str(it["card_art"]))
			if c_tex != null:
				TarotRenderer.draw_tex_aspect_fill(ci, c_tex, art_r.grow(-1.0), Color.WHITE, 0.48, 1.0)
			if item_frame_tex != null:
				ci.draw_texture_rect(item_frame_tex, art_r, false, Color.WHITE)
			var r_tex := TarotRenderer.get_tex(str(it["relic_icon"]))
			if r_tex != null:
				ci.draw_texture_rect(r_tex, Rect2(rr.position.x + 68.0, rr.position.y + 12.0, 28.0, 28.0), false)
			_draw_left_text(ci, font, Vector2(rr.position.x + 104.0, rr.position.y + 26.0), str(it["name"]), 19, CardData.COL_UI_PRIMARY)
			_draw_left_text(ci, font, Vector2(rr.position.x + 68.0, rr.end.y - 22.0), str(it["short"]), 17, CardData.COL_UI_TEXT)

	TarotRenderer.draw_ornate_button(ci, BTN_GUIDE_CLOSE, font, "收 起 秘 典", 18, "crimson", true)

func _draw_left_text(ci: CanvasItem, font: Font, pos: Vector2, txt: String, fs: int, col: Color) -> void:
	if font == null or txt == "":
		return
	var ascent := font.get_ascent(fs)
	var base := Vector2(pos.x, pos.y + ascent * 0.35)
	var ocol := Color(0.02, 0.015, 0.01, 0.94 * col.a)
	ci.draw_string(font, base + Vector2(-1.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(1.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(0.0, -1.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(0.0, 1.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(1.1, 1.4), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _draw_right_text(ci: CanvasItem, font: Font, pos: Vector2, txt: String, fs: int, col: Color) -> void:
	if font == null or txt == "":
		return
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ascent := font.get_ascent(fs)
	var base := Vector2(pos.x - w, pos.y + ascent * 0.35)
	var ocol := Color(0.02, 0.015, 0.01, 0.94 * col.a)
	ci.draw_string(font, base + Vector2(-1.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(1.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(0.0, -1.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(0.0, 1.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base + Vector2(1.1, 1.4), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ocol)
	ci.draw_string(font, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

# ── 6. 破音障气浪锥 & 六大秘仪专属法术渲染 ────────────────────────────────────
func _draw_sonic_cones(ci: CanvasItem, shake_off: Vector2) -> void:
	for sc_fx: Dictionary in fx_sonic_cones:
		var max_t := maxf(0.01, float(sc_fx["max_t"]))
		var u := 1.0 - clampf(float(sc_fx["t"]) / max_t, 0.0, 1.0)
		var a := (1.0 - u) * clampf(u * 6.0, 0.25, 1.0)
		var p: Vector2 = (sc_fx["pos"] as Vector2) + shake_off
		if p.y < 100.0 or p.y > 875.0:
			continue
		var col: Color = sc_fx["col"]
		var w := float(sc_fx["w"]) * (0.65 + u * 1.15)
		var h := w * 0.85
		# V 形破风马赫锥（外层光带 + 内芯白炽线）
		var tip := p + Vector2(0.0, -h * 0.55)
		var wing_l := p + Vector2(-w, h * 0.65)
		var wing_r := p + Vector2(w, h * 0.65)
		var inner_l := p + Vector2(-w * 0.62, h * 0.72)
		var inner_r := p + Vector2(w * 0.62, h * 0.72)
		ci.draw_polygon(
			PackedVector2Array([tip, wing_l, inner_l, p + Vector2(0.0, -h * 0.16), inner_r, wing_r]),
			PackedColorArray([
				Color(1.0, 0.98, 0.90, a * 0.72),
				Color(col.r, col.g, col.b, 0.0),
				Color(col.r, col.g, col.b, a * 0.22),
				Color(1.0, 0.96, 0.82, a * 0.45),
				Color(col.r, col.g, col.b, a * 0.22),
				Color(col.r, col.g, col.b, 0.0),
			])
		)
		ci.draw_polyline(PackedVector2Array([wing_l, tip, wing_r]), Color(col.r, col.g, col.b, a * 0.92), 3.2 if bool(sc_fx.get("big", false)) else 2.2)
		ci.draw_polyline(PackedVector2Array([wing_l.lerp(tip, 0.25), tip, wing_r.lerp(tip, 0.25)]), Color(1.0, 0.98, 0.92, a * 0.88), 1.6)
		# 横向椭圆冲击气环
		ci.draw_set_transform(p + Vector2(0.0, h * 0.18), 0.0, Vector2(1.0, 0.34))
		ci.draw_arc(Vector2.ZERO, w * 0.78, 0.0, TAU, 32, Color(col.r, col.g, col.b, a * 0.78), 2.8)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_spell_effects(ci: CanvasItem, _font: Font, shake_off: Vector2) -> void:
	for sp: Dictionary in fx_spells:
		var kind := str(sp.get("kind", ""))
		var max_t := maxf(0.01, float(sp["max_t"]))
		var u := 1.0 - clampf(float(sp["t"]) / max_t, 0.0, 1.0)
		var fade := 1.0 - u
		match kind:
			"elixir":
				var ri := int(sp.get("r_idx", 0))
				var p := _racer_screen_pos(ri) + shake_off
				if p.y < 110.0 or p.y > 860.0:
					continue
				# 炽金灵药升腾光环与金辉泡泡
				var rad := lerpf(24.0, 72.0, u)
				ci.draw_set_transform(p + Vector2(0.0, lerpf(28.0, -34.0, u)), 0.0, Vector2(1.0, 0.38))
				ci.draw_arc(Vector2.ZERO, rad, 0.0, TAU, 28, Color(1.0, 0.86, 0.36, fade * 0.90), 3.0)
				ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				for bi in range(6):
					var ang := float(bi) * (TAU / 6.0) + u * 4.5
					var bp := p + Vector2(cos(ang) * (24.0 + u * 18.0), lerpf(32.0, -56.0, fmod(u + float(bi) * 0.17, 1.0)))
					ci.draw_circle(bp, 3.6 * fade, Color(1.0, 0.92, 0.52, fade * 0.85))
			"shackle":
				var src_p := _racer_screen_pos(int(sp.get("src_idx", 0))) + shake_off
				var dst_p := _racer_screen_pos(int(sp.get("dst_idx", 0))) + shake_off
				src_p.y = clampf(src_p.y, 128.0, 835.0)
				dst_p.y = clampf(dst_p.y, 128.0, 835.0)
				var head_u := minf(1.0, u * 2.6)
				var tip_p := src_p.lerp(dst_p, head_u)
				# 暗红黄铜锁链节逐节拉出
				var segs := 10
				for si in range(segs):
					var t0 := float(si) / float(segs)
					var t1 := float(si + 1) / float(segs)
					var p0 := src_p.lerp(tip_p, t0)
					var p1 := src_p.lerp(tip_p, t1)
					var col_l := CardData.COL_WAX_LIGHT if si % 2 == 0 else CardData.COL_GOLD_BRIGHT
					ci.draw_line(p0, p1, Color(col_l.r, col_l.g, col_l.b, fade * 0.92), 3.6)
					ci.draw_circle(p0.lerp(p1, 0.5), 3.2, Color(0.98, 0.42, 0.34, fade * 0.90))
				# 命中目标后收紧暗红双环符文枷锁
				if head_u >= 0.85:
					var clamp_r := lerpf(64.0, 36.0, clampf((u - 0.32) / 0.68, 0.0, 1.0))
					ci.draw_arc(dst_p, clamp_r, u * 5.0, u * 5.0 + PI * 1.5, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, fade * 0.96), 3.2)
					ci.draw_arc(dst_p, clamp_r - 8.0, -u * 6.0, -u * 6.0 + PI * 1.4, 24, Color(1.0, 0.72, 0.46, fade * 0.85), 2.0)
			"thunder":
				var dp := _racer_screen_pos(int(sp.get("dst_idx", 0))) + shake_off
				dp.y = clampf(dp.y, 130.0, 830.0)
				var cloud_p := dp + Vector2(0.0, -74.0)
				var ca := clampf(u * 5.0, 0.0, 1.0) * fade
				# 头顶翻滚墨蓝雷云
				ci.draw_circle(cloud_p + Vector2(-22.0, 4.0), 20.0, Color(0.14, 0.22, 0.36, ca * 0.90))
				ci.draw_circle(cloud_p + Vector2(20.0, 5.0), 19.0, Color(0.16, 0.26, 0.42, ca * 0.90))
				ci.draw_circle(cloud_p + Vector2(0.0, -5.0), 25.0, Color(0.20, 0.34, 0.52, ca * 0.94))
				ci.draw_circle(cloud_p + Vector2(0.0, 2.0), 14.0, Color(0.72, 0.92, 1.0, ca * 0.55))
				# 云底直劈而下的高能银蓝落雷
				if u >= 0.14 and u <= 0.82:
					var sd := int(sp.get("seed", 7)) + int(anim_t * 28.0)
					TarotRenderer.draw_lightning(ci, cloud_p + Vector2(0.0, 14.0), dp, Color(0.55, 0.86, 1.0, ca * 1.1), 4.6, sd)
					TarotRenderer.draw_lightning(ci, cloud_p + Vector2(0.0, 14.0), dp, Color(1.0, 1.0, 1.0, ca), 2.0, sd)
					ci.draw_arc(dp, lerpf(16.0, 62.0, u), 0.0, TAU, 24, Color(0.66, 0.90, 1.0, ca * 0.85), 2.4)
			"aegis":
				var p := _racer_screen_pos(int(sp.get("r_idx", 0))) + shake_off
				if p.y < 110.0 or p.y > 860.0:
					continue
				# 正六边形翠金符文护罩弹开展开
				var pop_r := lerpf(22.0, 66.0, 1.0 - pow(1.0 - minf(1.0, u * 1.6), 3.0))
				var hex := PackedVector2Array()
				for hi in range(6):
					var ha := u * 1.4 + float(hi) * (TAU / 6.0)
					hex.append(p + Vector2(cos(ha), sin(ha)) * pop_r)
				ci.draw_polyline(hex + PackedVector2Array([hex[0]]), Color(0.56, 0.98, 0.80, fade * 0.96), 3.4)
				for hp: Vector2 in hex:
					TarotRenderer.draw_diamond(ci, hp, 4.5 * fade, Color(0.84, 1.0, 0.92, fade))
			"aegis_shatter":
				var p: Vector2 = (sp["pos"] as Vector2) + shake_off
				# 秘盾抵消减速时 6 块翠金六角碎片飞溅旋转消散
				for si in range(6):
					var ang := float(si) * (TAU / 6.0) + 0.3
					var dist := lerpf(24.0, 96.0, 1.0 - pow(1.0 - u, 2.0))
					var fp := p + Vector2(cos(ang), sin(ang)) * dist
					ci.draw_set_transform(fp, ang + u * 5.0, Vector2.ONE)
					ci.draw_polygon(
						PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0)]),
						PackedColorArray([Color(0.56, 0.98, 0.80, fade), Color(0.84, 1.0, 0.94, fade), Color(0.56, 0.98, 0.80, fade), Color(0.32, 0.82, 0.64, fade)])
					)
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"tome":
				var p := _racer_screen_pos(int(sp.get("r_idx", 0))) + shake_off
				var book_p := p + Vector2(0.0, -54.0 - u * 18.0)
				# 展开的发光秘典金书虚影 + 飞向手牌区的紫金星页
				var b_sc := 1.0 + sin(minf(1.0, u * 2.5) * PI) * 0.25
				var l_pg := PackedVector2Array([book_p + Vector2(-24.0 * b_sc, -10.0), book_p + Vector2(-2.0, -6.0), book_p + Vector2(-2.0, 14.0), book_p + Vector2(-24.0 * b_sc, 10.0)])
				var r_pg := PackedVector2Array([book_p + Vector2(24.0 * b_sc, -10.0), book_p + Vector2(2.0, -6.0), book_p + Vector2(2.0, 14.0), book_p + Vector2(24.0 * b_sc, 10.0)])
				ci.draw_polyline(l_pg + PackedVector2Array([l_pg[0]]), Color(0.88, 0.76, 1.0, fade * 0.95), 2.4)
				ci.draw_polyline(r_pg + PackedVector2Array([r_pg[0]]), Color(0.88, 0.76, 1.0, fade * 0.95), 2.4)
				ci.draw_circle(book_p, 16.0 * b_sc, Color(0.86, 0.72, 1.0, fade * 0.24))
				if bool(sp.get("is_player", false)):
					var cnt := int(sp.get("count", 2))
					for k_p in range(cnt):
						var pu := clampf((u - float(k_p) * 0.14) / 0.76, 0.0, 1.0)
						var dst_hand := Vector2(VIEW_W * 0.5 + (float(k_p) - 0.5) * 90.0, 1010.0)
						var ctrl := Vector2(book_p.x + (140.0 if k_p % 2 == 0 else -140.0), 790.0)
						var inv := 1.0 - pu
						var fp := inv * inv * book_p + 2.0 * inv * pu * ctrl + pu * pu * dst_hand
						ci.draw_circle(fp, 12.0 * (1.0 - pu * 0.4), Color(0.86, 0.74, 1.0, (1.0 - pu) * 0.55))
						TarotRenderer.draw_diamond(ci, fp, 7.5 * (1.0 - pu * 0.3), CardData.COL_GOLD_BRIGHT)
			"star_blessing":
				var p := _racer_screen_pos(int(sp.get("r_idx", 0))) + shake_off
				# 通天鎏金星盘光柱降临 + 十二刻度旋转星轮
				var beam_w := lerpf(16.0, 58.0, sin(minf(1.0, u * 1.4) * PI))
				ci.draw_polygon(
					PackedVector2Array([Vector2(p.x - beam_w * 0.75, 96.0), Vector2(p.x + beam_w * 0.75, 96.0), Vector2(p.x + beam_w, p.y + 38.0), Vector2(p.x - beam_w, p.y + 38.0)]),
					PackedColorArray([Color(1.0, 0.86, 0.42, 0.0), Color(1.0, 0.86, 0.42, 0.0), Color(1.0, 0.90, 0.50, fade * 0.42), Color(1.0, 0.90, 0.50, fade * 0.42)])
				)
				ci.draw_line(Vector2(p.x, 96.0), p + Vector2(0.0, 26.0), Color(1.0, 0.96, 0.78, fade * 0.75), 3.0)
				var wheel_r := 54.0 + u * 22.0
				ci.draw_arc(p, wheel_r, anim_t * 2.4, anim_t * 2.4 + TAU, 36, Color(1.0, 0.86, 0.40, fade * 0.90), 2.2)
				for ti in range(8):
					var ta := anim_t * 2.4 + float(ti) * (TAU / 8.0)
					ci.draw_line(p + Vector2(cos(ta), sin(ta)) * (wheel_r - 8.0), p + Vector2(cos(ta), sin(ta)) * (wheel_r + 6.0), Color(1.0, 0.92, 0.58, fade * 0.86), 1.8)

# ── 7. 哥特建筑风切角框、尖尾菱盾与尖拱圣龛辅助渲染 ────────────────────────────
func _draw_chamfer_frame(ci: CanvasItem, r: Rect2, ch: float, col: Color, w: float = 2.0) -> void:
	var c := minf(ch, minf(r.size.x, r.size.y) * 0.25)
	var pts := PackedVector2Array([
		Vector2(r.position.x + c, r.position.y),
		Vector2(r.end.x - c, r.position.y),
		Vector2(r.end.x, r.position.y + c),
		Vector2(r.end.x, r.end.y - c),
		Vector2(r.end.x - c, r.end.y),
		Vector2(r.position.x + c, r.end.y),
		Vector2(r.position.x, r.end.y - c),
		Vector2(r.position.x, r.position.y + c),
		Vector2(r.position.x + c, r.position.y),
	])
	ci.draw_polyline(pts, col, w, true)

func _draw_gothic_crest_pill(ci: CanvasItem, center: Vector2, hw: float, hh: float, fill_col: Color, rim_col: Color) -> void:
	var tip := hh * 0.85
	var pts := PackedVector2Array([
		center + Vector2(-hw, 0.0),
		center + Vector2(-hw + tip, -hh),
		center + Vector2(hw - tip, -hh),
		center + Vector2(hw, 0.0),
		center + Vector2(hw - tip, hh),
		center + Vector2(-hw + tip, hh),
	])
	var cols := PackedColorArray([fill_col, fill_col, fill_col, fill_col, fill_col, fill_col])
	# 柔和底层阴影
	var sh_pts := PackedVector2Array()
	for p: Vector2 in pts:
		sh_pts.append(p + Vector2(0.0, 2.5))
	ci.draw_polygon(sh_pts, PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55)]))
	ci.draw_polygon(pts, cols)
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), rim_col, 1.8, true)
	# 左右菱尖星钻点缀
	TarotRenderer.draw_diamond(ci, center + Vector2(-hw, 0.0), 2.8, rim_col)
	TarotRenderer.draw_diamond(ci, center + Vector2(hw, 0.0), 2.8, rim_col)

func _draw_gothic_niche_pedestal(ci: CanvasItem, cr: Rect2, accent: Color, active: bool, opened: bool) -> void:
	var cx := cr.get_center().x
	var lx := cr.position.x + 6.0
	var rx := cr.end.x - 6.0
	var top_y := cr.position.y - 6.0
	var shoulder_y := cr.position.y + 42.0
	var bot_y := cr.end.y - 4.0
	# 构建大教堂尖拱穹顶多边形（上方哥特尖拱 + 底部微收切角，无生硬方盒子！）
	var arch_pts := PackedVector2Array()
	var steps := 10
	# 左侧尖拱上升弧（从左肩至正顶尖心）
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var inv := 1.0 - t
		var p0 := Vector2(lx, shoulder_y)
		var pc := Vector2(lx + 4.0, top_y + 10.0)
		var p2 := Vector2(cx, top_y)
		arch_pts.append(inv * inv * p0 + 2.0 * inv * t * pc + t * t * p2)
	# 右侧尖拱下降弧（从正顶尖心至右肩）
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var inv := 1.0 - t
		var p0 := Vector2(cx, top_y)
		var pc := Vector2(rx - 4.0, top_y + 10.0)
		var p2 := Vector2(rx, shoulder_y)
		arch_pts.append(inv * inv * p0 + 2.0 * inv * t * pc + t * t * p2)
	var poly := arch_pts.duplicate()
	poly.append(Vector2(rx, bot_y - 10.0))
	poly.append(Vector2(rx - 10.0, bot_y))
	poly.append(Vector2(lx + 10.0, bot_y))
	poly.append(Vector2(lx, bot_y - 10.0))
	var bg_col := Color(0.11, 0.085, 0.055, 0.72 if opened else 0.64) if active else Color(0.055, 0.048, 0.042, 0.52)
	var bg_cols := PackedColorArray()
	bg_cols.resize(poly.size())
	for k in range(poly.size()):
		bg_cols[k] = bg_col
	ci.draw_polygon(poly, bg_cols)

	# 外层与内层双线哥特尖拱金线
	var pulse := (0.76 + 0.24 * sin(anim_t * 4.2)) if active else 0.42
	var rim := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, pulse) if active else Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, pulse)
	var rim_soft := Color(accent.r, accent.g, accent.b, pulse * 0.48)
	var outline := poly + PackedVector2Array([poly[0]])
	if active:
		ci.draw_polyline(outline, Color(accent.r, accent.g, accent.b, 0.26 * pulse), 5.0, true)
	ci.draw_polyline(outline, rim, 2.0 if active else 1.3, true)
	# 内层微缩尖拱细线
	var inner_arch := PackedVector2Array()
	for p: Vector2 in arch_pts:
		inner_arch.append(p.lerp(Vector2(cx, shoulder_y + 18.0), 0.09))
	ci.draw_polyline(inner_arch, rim_soft, 1.1, true)
	# 拱顶哥特尖塔星钻 + 两侧肩部星钉 + 底部铭文饰线
	TarotRenderer.draw_diamond(ci, Vector2(cx, top_y), 5.2 if active else 3.4, rim)
	TarotRenderer.draw_diamond(ci, Vector2(lx, shoulder_y), 2.8 if active else 2.0, rim_soft)
	TarotRenderer.draw_diamond(ci, Vector2(rx, shoulder_y), 2.8 if active else 2.0, rim_soft)
	TarotRenderer.draw_fade_rule(ci, Vector2(cx, cr.end.y - 34.0), cr.size.x * 0.72, Color(rim.r, rim.g, rim.b, 0.52))
