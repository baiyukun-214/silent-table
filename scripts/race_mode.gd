class_name StarTrackRaceMode
extends RefCounted

const UI = preload("res://scripts/ui/filigree_ui.gd")
const CardShowcase = preload("res://scripts/ui/card_showcase.gd")

## 《缄默牌桌》星轨飞升（高标准哥特塔罗美术对齐版）
## - 竖屏实时三轮田忌赛马 × 1~13 数字牌型 × 6 大塔罗秘仪油画混搭竞速
## - 全套接入正式精绘塔罗卡框、法术油画、黄铜法器圆章、青石红蜡石碑与专属天穹星轨原画

const VIEW_W := 720.0
const VIEW_H := 1280.0
const TRACK_DIST := 720.0
const PLAYER_Y := 582.0
const RULE_RIBBON := "res://assets/race/ui_rule_ribbon.png"
const STANDINGS := "res://assets/race/ui_standings_tablet.png"
const NICHE := "res://assets/race/ui_chest_niche_arch.png"
const ZINE_CALLOUT := "res://assets/race/ui_zine_callout_crimson.png"
const ZINE_BURST := "res://assets/race/ui_zine_burst_cream.png"
const ZINE_OVERFLOW := "res://assets/race/ui_zine_overflow_ribbon.png"
const ZINE_STAMP := "res://assets/race/ui_zine_rank_stamp.png"
const CHEST_RANK1_OPEN := "res://assets/race/chest_rank1_open.png"
const RACE_HAND_Y := 948.0
const SHIELD_TINT := Color("9aabec")
const SHIELD_ART_TINT := Color(0.85, 0.63, 1.0)
const PLATE_GOLD := Color("f2d99b")
const CHECKPOINTS: Array[float] = [180.0, 360.0, 540.0]
const CP_DRAW_COUNT := 3
const START_HAND_COUNT := 8
const TOTAL_ROUNDS := 3
const PICK_DURATION := 12.0
const PIXELS_PER_METER := 26.0
const RANK_POINTS: Array[int] = [5, 3, 2, 1]
const ROMAN_NUMS: Array[String] = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]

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
		"desc": "出牌CD-0.3s · 上限8",
	},
]

# 6 种《缄默牌桌》秘仪道具牌（一对一绑定赛马专属哥特油画原画 + 专属黄铜圆章图标）
const ITEMS: Dictionary = {
	"elixir": {
		"id": "elixir", "name": "星辉灵药", "tag": "药", "vtag": "灵\n药", "func_tag": "加速",
		"short": "自身获得 3.2 秒额外高速推进",
		"card_art": "res://assets/race/item_elixir.png",
		"relic_icon": "res://assets/race/icon_elixir.png",
		"color": CardData.COL_GOLD_BRIGHT,
	},
	"shackle": {
		"id": "shackle", "name": "锁链封印", "tag": "锁", "vtag": "锁\n链", "func_tag": "锁第1",
		"short": "使当前最快的对手短暂减速 2.8 秒",
		"card_art": "res://assets/race/item_shackle.png",
		"relic_icon": "res://assets/race/icon_shackle.png",
		"color": CardData.COL_WAX_LIGHT,
	},
	"thunder": {
		"id": "thunder", "name": "天罚雷云", "tag": "雷", "vtag": "天\n雷", "func_tag": "群雷",
		"short": "召唤雷云使其他所有对手短暂减速",
		"card_art": "res://assets/race/item_thunder.png",
		"relic_icon": "res://assets/race/icon_thunder.png",
		"color": Color(0.66, 0.88, 1.0, 1.0),
	},
	"aegis": {
		"id": "aegis", "name": "圣殿秘盾", "tag": "盾", "vtag": "秘\n盾", "func_tag": "护盾",
		"short": "获得一层抵挡减速效果的秘仪护盾",
		"card_art": "res://assets/race/item_aegis.png",
		"relic_icon": "res://assets/race/icon_aegis.png",
		"color": SHIELD_TINT,
		"tint": SHIELD_ART_TINT,
	},
	"tome": {
		"id": "tome", "name": "秘典抽牌", "tag": "典", "vtag": "秘\n典", "func_tag": "抽2牌",
		"short": "立刻额外抽取 2 张星轨牌（上限内）",
		"card_art": "res://assets/race/item_tome.png",
		"relic_icon": "res://assets/race/icon_tome.png",
		"color": Color(0.86, 0.74, 1.0, 1.0),
	},
	"star_blessing": {
		"id": "star_blessing", "name": "命运星佑", "tag": "佑", "vtag": "星\n佑", "func_tag": "+35%",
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
	{"name": "炼金魔女", "art": "res://assets/race/avatar_witch.png", "level": 24, "accent": Color("9c8bd2")},
]

# 按钮布局（左圆「重选」、中排「表情/引导/提示」铭牌、右大圆「出牌」带冷却进度弧）
const BTN_BACK := Rect2(20.0, 32.0, 52.0, 52.0)
const BTN_CONFIRM := Rect2(449, 1160, 246, 87)
const BTN_CLEAR_SEL := Rect2(18.0, 1142.0, 96.0, 96.0)
const BTN_EMOTE := Rect2(142.0, 1162.0, 120.0, 56.0)
const BTN_GUIDE := Rect2(280.0, 1162.0, 120.0, 56.0)
const BTN_HINT := Rect2(418.0, 1162.0, 120.0, 56.0)
const BTN_PLAY := Rect2(566.0, 1118.0, 134.0, 134.0)
const BTN_NEXT_ROUND := Rect2(166.0, 1094.0, 388.0, 74.0)
const BTN_FINAL_AGAIN := Rect2(52.0, 1127.0, 293.0, 96.0)
const BTN_FINAL_HUB := Rect2(374.0, 1135.0, 294.0, 80.0)
const PICK_HAND_Y := 946.0
const CHEST_OPEN_TOTAL := 1.50
const CHEST_WINDUP_DUR := 0.32
const CHEST_REWARDS: Array[String] = ["星尘 +120 · 冠位印记", "星尘 +80 · 圣血徽记", "星尘 +50 · 星盘残页", "星尘 +30 · 沙漏补给"]
const ORDINALS := ["1st", "2nd", "3rd", "4th"]
var pending_mount := 0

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
var fx_zine_tags: Array[Dictionary] = []
var stardust_motes: Array[Dictionary] = []
var sky_clouds: Array[Dictionary] = []
var wind_streaks: Array[Dictionary] = []
var warning_overflow_t: float = 0.0
var fx_gate_flash: float = 0.0
var cam_shake_t: float = 0.0
var cam_shake_amp: float = 0.0
var boost_vignette: float = 0.0
var boost_kick_t: float = 0.0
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
var _pressed_hand_i: int = -1
var _press_start_pos: Vector2 = Vector2.ZERO
var _drag_play_offset: float = 0.0
var _drag_play_armed: bool = false
var _suppress_hover_t: float = 0.0
var chest_opened: bool = false
var chest_open_t: float = 0.0
var chest_burst_done: bool = false
var chest_open_slot: int = -1
var career_stats: Dictionary = {"matches": 0, "wins": 0, "best_time": 0.0}
var pending_record: Dictionary = {}
var last_combo_banner: Dictionary = {}
var reduced_motion: bool = false
var _lobby_launch_active: bool = false
var _lobby_launch_t: float = 0.0
var _lobby_watch_step_done: bool = false
var _lobby_fibers: Array[Dictionary] = []
var _lobby_cta_down: bool = false
var _mount_deny_idx: int = -1
var _mount_deny_t: float = 0.0
var _cp_orb_fx: Array[Dictionary] = []
var _play_beam_t: float = 0.0
var _play_beam_to := Vector2.ZERO
var _cap_pulse_t: float = 0.0
var _wrong_chest_hint_t: float = 0.0
var _wrong_chest_from := Vector2.ZERO
var _guide_close_guard: bool = false
var _cd_deny_pulse: float = 0.0
var _chest_burst_particles_done: bool = false
var _result_stamp_1st_done: bool = false
var _result_burst_done: bool = false
var _result_row_stamp_done: Array[bool] = [false, false, false, false]
var rng := RandomNumberGenerator.new()

func on_focus_lost() -> void:
	_swipe_active = false
	_swipe_visited.clear()
	_pressed_hand_i = -1
	_drag_play_offset = 0.0
	_drag_play_armed = false
	_lobby_cta_down = false
	if _lobby_launch_active:
		_lobby_launch_active = false
		_lobby_launch_t = 0.0
		_lobby_fibers.clear()
		_start_new_match()
	if state == SubState.FINAL_RESULT:
		state_enter_t = maxf(state_enter_t, 1.05)
		if chest_opened and chest_open_t > 0.0:
			chest_open_t = 0.0
			chest_burst_done = true
			_chest_burst_particles_done = true
	for r_f: Dictionary in racers:
		r_f["cd_ready_pulse"] = 0.0
	_cd_deny_pulse = 0.0
	cam_shake_t = 0.0
	screen_flash_t = 0.0

# 竞速模式字体缓存：严格基于项目内置打包字体（禁止 SystemFont 多层嵌套，避免 Android/iOS 真机文字丢失）
var _font_ui: Font = UI.serif(700)
var _font_display: Font = UI.serif(900)
var _font_caps: Font = null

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
	_lobby_launch_active = false
	_lobby_launch_t = 0.0
	_lobby_watch_step_done = false
	_lobby_fibers.clear()
	_lobby_cta_down = false
	_wrong_chest_hint_t = 0.0
	_cp_orb_fx.clear()
	_play_beam_t = 0.0
	_cap_pulse_t = 0.0
	fx_particles.clear()
	fx_confetti.clear()
	fx_bursts.clear()
	screen_flash_t = 0.0
	cam_shake_t = 0.0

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
	fx_zine_tags.clear()
	_btn_pulse.clear()
	_hand_anim.clear()
	_swipe_active = false
	_swipe_visited.clear()
	_last_tap_uid = -1
	_hint_cursor = 0
	_pressed_hand_i = -1
	_press_start_pos = Vector2.ZERO
	_drag_play_offset = 0.0
	_drag_play_armed = false
	_suppress_hover_t = 0.0
	chest_opened = false
	chest_open_t = 0.0
	chest_burst_done = false
	chest_open_slot = -1
	pending_record.clear()
	fx_gate_flash = 0.0
	cam_shake_t = 0.0
	boost_vignette = 0.0
	boost_kick_t = 0.0
	play_btn_pulse = 0.0
	state_enter_t = 0.0
	transition_flash = 1.0
	launch_banner_t = 0.0
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	mount_lock_t = 0.0
	mount_lock_idx = -1
	_mount_deny_idx = -1
	_mount_deny_t = 0.0
	_cp_orb_fx.clear()
	_play_beam_t = 0.0
	_cap_pulse_t = 0.0
	_wrong_chest_hint_t = 0.0
	_cd_deny_pulse = 0.0
	_chest_burst_particles_done = false
	_result_stamp_1st_done = false
	_result_burst_done = false
	_result_row_stamp_done = [false, false, false, false]
	_lobby_launch_active = false
	_lobby_launch_t = 0.0
	_lobby_fibers.clear()
	_lobby_cta_down = false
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
		"prev_rank": idx + 1,
		"new_rank": idx + 1,
		"rank_delta": 0,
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
		"play_cd": 0.0,
		"play_cd_max": 1.0,
		"cd_ready_pulse": 0.0,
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
		"gait_phase": rng.randf() * TAU,
		"boost_surge": 0.0,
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
	fx_zine_tags.clear()
	_hand_anim.clear()
	_swipe_active = false
	_swipe_visited.clear()
	_last_tap_uid = -1
	_hint_cursor = 0
	_pressed_hand_i = -1
	_press_start_pos = Vector2.ZERO
	_drag_play_offset = 0.0
	_drag_play_armed = false
	_suppress_hover_t = 0.0
	chest_opened = false
	chest_open_t = 0.0
	chest_burst_done = false
	chest_open_slot = -1
	pending_record.clear()
	fx_gate_flash = 0.0
	cam_shake_t = 0.0
	boost_vignette = 0.0
	boost_kick_t = 0.0
	state_enter_t = 0.0
	transition_flash = 0.85
	launch_banner_t = 0.0
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	mount_lock_t = 0.0
	mount_lock_idx = -1
	_mount_deny_idx = -1
	_mount_deny_t = 0.0
	_cp_orb_fx.clear()
	_play_beam_t = 0.0
	_cap_pulse_t = 0.0
	_wrong_chest_hint_t = 0.0
	_cd_deny_pulse = 0.0
	_chest_burst_particles_done = false
	_result_stamp_1st_done = false
	_result_burst_done = false
	_result_row_stamp_done = [false, false, false, false]
	_lobby_launch_active = false
	_lobby_launch_t = 0.0
	_lobby_fibers.clear()
	_lobby_cta_down = false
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

	pending_mount = _available_mounts_for(racers[0])[0]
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
	# 开阔星空水平四槽位（玩家居左中主视角，避开左侧进度尺并给放大后坐骑充足留白）
	var visual_lanes: Array[float] = [278.0, 434.0, 578.0, 160.0]
	for r: Dictionary in racers:
		if not bool(r["picked"]):
			var chosen := _ai_choose_mount(r) if not bool(r["is_player"]) else pending_mount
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
		r["play_cd"] = 0.0
		r["play_cd_max"] = 1.0
		r["cd_ready_pulse"] = 0.0
		r["ai_cd"] = rng.randf_range(0.9, 1.8)
		r["last_played_count"] = 0
		r["last_played_t"] = 0.0
		r["lane_x"] = visual_lanes[int(r["idx"]) % visual_lanes.size()]

	state = SubState.RACING
	race_elapsed = 0.0
	state_enter_t = 0.0
	transition_flash = 0.90
	launch_banner_t = 1.65
	boost_kick_t = 0.0
	finish_celebrate_t = 0.0
	screen_flash_t = 0.0
	_prev_player_rank = 4
	_final_sprint_notified = false
	final_sprint_alpha = 0.0
	overtake_banner_t = 0.0
	mount_lock_t = 0.0
	_mount_deny_t = 0.0
	_mount_deny_idx = -1
	_cp_orb_fx.clear()
	_play_beam_t = 0.0
	_cap_pulse_t = 0.0
	for r_clr: Dictionary in racers:
		r_clr["play_tag"] = ""
		r_clr["play_tag_t"] = 0.0
	selected_indices.clear()
	hover_hand_i = -1
	_swipe_active = false
	_swipe_visited.clear()
	_pressed_hand_i = -1
	_press_start_pos = Vector2.ZERO
	_drag_play_offset = 0.0
	_drag_play_armed = false
	_suppress_hover_t = 0.0
	fx_bolts.clear()
	fx_bursts.clear()
	fx_toasts.clear()
	fx_played_cards.clear()
	fx_sonic_cones.clear()
	fx_spells.clear()
	fx_confetti.clear()
	fx_zine_tags.clear()
	_cd_deny_pulse = 0.0
	last_combo_banner.clear()
	# 起飞保留冲刺和星尘，不在起跑线留下固定的阵营光圈。
	for r: Dictionary in racers:
		r["surge_y"] = 76.0
		r["surge_vel"] = -320.0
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
		_spawn_burst_particles(to_p, SHIELD_TINT, 26, 235.0)
		_spawn_floater(to_p + Vector2(0.0, -48.0), "✦ 秘盾抵消", SHIELD_TINT, 17)
		fx_bursts.append({"pos": to_p, "col": SHIELD_TINT, "r0": 14.0, "r1": 78.0, "t": 0.44, "max_t": 0.44})
		fx_spells.append({"kind": "aegis_shatter", "r_idx": target_idx, "pos": to_p, "t": 0.56, "max_t": 0.56})
		if sfx_node != null and sfx_node.has_method("play_race_aegis"):
			sfx_node.play_race_aegis(true)
		if bool(t["is_player"]):
			_push_toast("圣殿秘盾抵消了减速秘仪！", SHIELD_TINT, 1.6)
		return
	t["slow_t"] = maxf(float(t["slow_t"]), duration)
	t["slow_amt"] = maxf(float(t["slow_amt"]), slow_amt)
	t["hit_shake"] = 0.48
	_spawn_burst_particles(to_p, fx_col, 16, 175.0)
	fx_bursts.append({"pos": to_p, "col": fx_col, "r0": 12.0, "r1": 68.0, "t": 0.36, "max_t": 0.36})
	if bool(t["is_player"]):
		_push_zine_tag("callout", "封 · 减速!", "", Vector2(576.0, 320.0), Color("c42c2a"), deg_to_rad(5.5), 1.35, 3.0)
		cam_shake_t = maxf(cam_shake_t, 0.24)
		cam_shake_amp = maxf(cam_shake_amp, 6.5)
		_push_toast("遭【%s】秘仪减速！" % str(racers[source_idx]["name"]), fx_col, 1.5)
		if sfx_node != null and sfx_node.has_method("play_core_hit"):
			sfx_node.play_core_hit()
	elif bool(racers[source_idx]["is_player"]):
		_push_zine_tag("callout", "封 · 减速!", "", Vector2(576.0, 320.0), Color("c42c2a"), deg_to_rad(5.0), 1.20, 2.2)

func _compute_play_cd(r: Dictionary, ev: Dictionary, has_item: bool) -> float:
	var kind := str(ev.get("kind", "single"))
	var base_cd := 1.2
	if kind == "single" and has_item:
		# 单张道具牌不触发长 CD，仅给 0.6s 短公共间隔防误触且不卡手
		return 0.6
	match kind:
		"single": base_cd = 1.2
		"pair": base_cd = 1.8
		"straight": base_cd = 2.4
		"triple_one", "full_house": base_cd = 2.8
		"triple", "double_seq": base_cd = 3.2
		"bomb": base_cd = 3.8
		_: base_cd = 1.2
	# 下品「灰烬霜狼」被动：出牌 CD -0.3s（最低不低于 0.7s）
	var m_idx := int(r.get("mount_idx", 1))
	if m_idx == 2:
		base_cd = maxf(0.7, base_cd - 0.3)
	return base_cd

func _push_zine_tag(kind: String, line1: String, line2: String, anchor: Vector2, accent_col: Color, target_rot: float, dur: float = 1.45, shake_amp: float = 2.6) -> void:
	# 同类型最多保留 1 个最新标签，防止快速出牌时上左/上右安全区叠压
	for i in range(fx_zine_tags.size() - 1, -1, -1):
		if str(fx_zine_tags[i].get("kind", "")) == kind:
			fx_zine_tags.remove_at(i)
	fx_zine_tags.append({
		"kind": kind,
		"line1": line1,
		"line2": line2,
		"pos": anchor,
		"col": accent_col,
		"rot": target_rot,
		"age": 0.0,
		"dur": dur,
		"impacted": false,
		"shake_amp": shake_amp,
		"seed": rng.randf() * TAU,
	})

func _spawn_paper_bits(origin: Vector2, count: int) -> void:
	if reduced_motion:
		return
	var cols: Array[Color] = [Color("f3ebd6"), Color("1f1916"), Color("c82829"), Color("f3d794")]
	var budget := maxi(0, 64 - fx_particles.size())
	for _i in range(mini(count, budget)):
		var ang := rng.randf() * TAU
		var spd := rng.randf_range(95.0, 210.0)
		var dur := rng.randf_range(0.28, 0.52)
		fx_particles.append({
			"pos": origin + Vector2(rng.randf_range(-28.0, 28.0), rng.randf_range(-16.0, 16.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"r": rng.randf_range(2.6, 5.2),
			"col": cols[rng.randi_range(0, cols.size() - 1)],
			"t": dur,
			"max_t": dur,
			"kind": "paper",
		})

func _play_cards_for(r_idx: int, indices: Array[int], sfx_node: Node = null) -> bool:
	if r_idx < 0 or r_idx >= racers.size():
		return false
	var r: Dictionary = racers[r_idx]
	if bool(r["finished"]):
		return false
	if float(r.get("play_cd", 0.0)) > 0.01:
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

	# 分级出牌冷却 CD（玩家与 AI 同步生效）
	var cd_val := _compute_play_cd(r, ev, not triggered_items.is_empty())
	r["play_cd"] = cd_val
	r["play_cd_max"] = maxf(0.1, cd_val)
	r["cd_ready_pulse"] = 0.0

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
				r["elixir_t"] = maxf(float(r["elixir_t"]), 3.4)
				r["speed"] = maxf(float(r["speed"]), float(r["base_speed"]) + 8.5)
				fx_spells.append({"kind": "elixir", "r_idx": r_idx, "t": 1.15, "max_t": 1.15})
				_spawn_burst_particles(r_pos_spell, CardData.COL_GOLD_BRIGHT, 26, 260.0)
				fx_sonic_cones.append({
					"r_idx": r_idx, "pos": r_pos_spell + Vector2(0.0, -22.0),
					"col": CardData.COL_GOLD_BRIGHT, "w": 84.0, "t": 0.56, "max_t": 0.56, "big": true,
				})
				if bool(r["is_player"]):
					boost_kick_t = 1.0
					screen_flash_t = maxf(screen_flash_t, 0.22)
					screen_flash_col = CardData.COL_GOLD_BRIGHT
					cam_shake_t = maxf(cam_shake_t, 0.26)
					cam_shake_amp = maxf(cam_shake_amp, 7.5)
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
				_spawn_burst_particles(r_pos_spell, SHIELD_TINT, 14, 165.0)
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
	# 瞬间推背速度注入 + 空气动力学前冲力 + 爆发星芒粒子 + 破音障气浪锥
	var instant_kick_spd := float(r["base_speed"]) + float(r["boost_speed"]) * 0.72 + (7.5 if float(r["elixir_t"]) > 0.0 else 0.0)
	r["speed"] = maxf(float(r["speed"]), lerpf(float(r["speed"]), instant_kick_spd, 0.65))
	r["surge_vel"] = -310.0 - float(ev["mult"]) * 48.0 - (95.0 if triggered_items.has("elixir") else 0.0)
	var burst_col: Color = CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 3.0 else r["accent"]
	_spawn_burst_particles(r_pos, burst_col, 16 + mini(26, cards.size() * 5), 205.0 + float(ev["mult"]) * 38.0)
	fx_bursts.append({
		"pos": r_pos,
		"col": burst_col,
		"r0": 16.0, "r1": 82.0 + float(cards.size()) * 13.0,
		"t": 0.46, "max_t": 0.46,
	})
	if float(ev["mult"]) >= 1.5:
		if float(ev["mult"]) >= 2.2:
			fx_bursts.append({
				"pos": r_pos,
				"col": Color(1.0, 0.96, 0.80, 1.0),
				"r0": 8.0, "r1": 134.0 + float(cards.size()) * 14.0,
				"t": 0.58, "max_t": 0.58,
			})
		# 破音障马赫锥气浪（中大牌均赋予肉眼可见的破风冲击波）
		var cone_cnt := 2 if float(ev["mult"]) >= 3.0 else 1
		for k_c in range(cone_cnt):
			fx_sonic_cones.append({
				"r_idx": r_idx,
				"pos": r_pos + Vector2(0.0, -18.0 + float(k_c) * 16.0),
				"col": CardData.COL_GOLD_BRIGHT if float(ev["mult"]) >= 2.2 else CardData.COL_STORM,
				"w": 58.0 + float(ev["mult"]) * 14.0 + float(k_c) * 22.0,
				"t": 0.50 + float(k_c) * 0.12,
				"max_t": 0.50 + float(k_c) * 0.12,
				"big": float(ev["mult"]) >= 2.5,
			})

	if bool(r["is_player"]):
		boost_kick_t = maxf(boost_kick_t, 1.0 if float(ev["mult"]) >= 2.2 else (0.72 if float(ev["mult"]) >= 1.5 else 0.45))
		_play_beam_t = 0.30
		_play_beam_to = r_pos
		if not reduced_motion:
			cam_shake_t = maxf(cam_shake_t, 0.30 if float(ev["mult"]) >= 3.0 else (0.24 if float(ev["mult"]) >= 2.2 else 0.16))
			cam_shake_amp = maxf(cam_shake_amp, clampf(4.2 + float(ev["mult"]) * 1.8, 4.2, 13.5))
		play_btn_pulse = 1.0
		if not reduced_motion:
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
		var short_cname := "顺子" if str(ev["kind"]) == "straight" else str(ev["name"])
		var excl := "!!" if float(ev["mult"]) >= 2.0 else "!"
		_push_zine_tag(
			"callout",
			short_cname,
			"×%.1f%s" % [float(ev["mult"]), excl],
			Vector2(576.0, 320.0),
			Color("c42c2a"),
			deg_to_rad(-4.5 if float(ev["mult"]) >= 2.2 else 4.5),
			1.55 if is_big_combo else 1.35,
			3.8 if is_big_combo else (2.6 if float(ev["mult"]) >= 1.8 else 0.0)
		)
		if float(ev["mult"]) >= 2.0 or triggered_items.has("elixir"):
			_push_zine_tag(
				"burst",
				"极速冲刺!",
				"",
				Vector2(198.0, 412.0),
				Color("1f1916"),
				deg_to_rad(-5.5),
				1.38,
				2.4
			)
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
		_spawn_burst_particles(p_pos, CardData.COL_STORM if drawn > 0 else CardData.COL_WAX_LIGHT, 16, 220.0)
		# 22 过门补牌：仅按实际空位发 55 ms 错峰蓝背牌入槽；满手零张不发牌背、只短压容量标记
		if drawn > 0:
			_cp_orb_fx.clear()
			for ki in range(new_uids.size()):
				var nu := new_uids[ki]
				if nu > 0:
					_hand_anim[nu] = {"x": 52.0, "y": 820.0, "scale": 0.45, "rot": -0.25, "enter_t": 1.0, "delay": 0.0 if reduced_motion else float(ki) * 0.055, "back_flip": not reduced_motion}
				if not reduced_motion:
					_cp_orb_fx.append({"from": Vector2(180.0 + float(ki) * 180.0, 620.0), "to": Vector2(640.0, 1138.0), "t": -float(ki) * 0.04, "dur": 0.26})
			_cap_pulse_t = 0.28
		if dropped > 0 and drawn == 0:
			_cap_pulse_t = 0.24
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
	# 帧预算硬限：赛道装饰粒子 <= 64；减弱动态不生成飞散碎片
	if reduced_motion:
		return
	var budget := maxi(0, 64 - fx_particles.size())
	for _i in range(mini(count, budget)):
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
	# 结算前记录上一轮总积分排名 prev_rank，供 0-900ms 换位滑移与盖章戳记使用
	var prev_order := _sorted_standings()
	for pi in range(prev_order.size()):
		racers[prev_order[pi]]["prev_rank"] = pi + 1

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

	var new_order := _sorted_standings()
	for ni in range(new_order.size()):
		var rn: Dictionary = racers[new_order[ni]]
		var new_rk := ni + 1
		var old_rk := int(rn.get("prev_rank", new_rk))
		rn["new_rank"] = new_rk
		rn["rank_delta"] = old_rk - new_rk

	round_result_timer = 0.0
	state_enter_t = 0.0
	transition_flash = 0.85
	boost_kick_t = 0.0
	_result_stamp_1st_done = false
	_result_burst_done = false
	_result_row_stamp_done = [false, false, false, false]
	selected_indices.clear()
	hover_hand_i = -1
	_swipe_active = false
	_swipe_visited.clear()
	_pressed_hand_i = -1
	_drag_play_offset = 0.0
	_drag_play_armed = false
	_suppress_hover_t = 0.0
	emote_drawer_open = false
	fx_particles.clear()
	fx_bursts.clear()
	fx_floaters.clear()
	fx_spells.clear()
	fx_sonic_cones.clear()
	fx_zine_tags.clear()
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
	# 帧预算硬限：礼花 <= 48；减弱动态不生成
	if reduced_motion:
		return
	var cols: Array[Color] = [CardData.COL_GOLD_BRIGHT, Color(1.0, 0.94, 0.72, 1.0), CardData.COL_STORM, CardData.COL_WAX_LIGHT]
	var budget := maxi(0, 48 - fx_confetti.size())
	for _i in range(mini(count, budget)):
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
	if _mount_deny_t > 0.0:
		_mount_deny_t = maxf(0.0, _mount_deny_t - dt)
	if _play_beam_t > 0.0:
		_play_beam_t = maxf(0.0, _play_beam_t - dt)
	if _cap_pulse_t > 0.0:
		_cap_pulse_t = maxf(0.0, _cap_pulse_t - dt)
	if _cd_deny_pulse > 0.0:
		_cd_deny_pulse = maxf(0.0, _cd_deny_pulse - dt)
	if _wrong_chest_hint_t > 0.0:
		_wrong_chest_hint_t = maxf(0.0, _wrong_chest_hint_t - dt)
	# 更新 Zine 盖章动效队列（跨过 0.11s 落点瞬间触发白闪 + 微震 + 纸屑飞溅）
	for zi in range(fx_zine_tags.size() - 1, -1, -1):
		var zt: Dictionary = fx_zine_tags[zi]
		zt["age"] = float(zt["age"]) + dt
		if not bool(zt["impacted"]) and float(zt["age"]) >= 0.11:
			zt["impacted"] = true
			if not reduced_motion:
				var sa := float(zt.get("shake_amp", 0.0))
				if sa > 0.1:
					cam_shake_t = maxf(cam_shake_t, 0.12)
					cam_shake_amp = maxf(cam_shake_amp, sa)
				screen_flash_t = maxf(screen_flash_t, 0.08)
				screen_flash_col = Color(1.0, 0.98, 0.94, 1.0)
				_spawn_paper_bits(zt["pos"], 5)
		if float(zt["age"]) >= float(zt["dur"]):
			fx_zine_tags.remove_at(zi)
	# 结算页 650-900ms 盖章落点纸屑与微震反馈
	if (state == SubState.ROUND_RESULT or state == SubState.FINAL_RESULT) and not racers.is_empty():
		var my_rk_r := _sorted_standings().find(0) + 1
		var my_delta_r := int(racers[0].get("rank_delta", 0))
		if state_enter_t >= 0.76 and not _result_stamp_1st_done and (my_rk_r == 1 or my_delta_r > 0):
			_result_stamp_1st_done = true
			if not reduced_motion:
				cam_shake_t = maxf(cam_shake_t, 0.12)
				cam_shake_amp = maxf(cam_shake_amp, 3.2)
				screen_flash_t = maxf(screen_flash_t, 0.08)
				screen_flash_col = Color(1.0, 0.97, 0.90, 1.0)
				_spawn_paper_bits(Vector2(118.0, 324.0), 5)
		if state_enter_t >= 0.80 and not _result_burst_done and (my_rk_r == 1 or my_delta_r > 0):
			_result_burst_done = true
			if not reduced_motion:
				_spawn_paper_bits(Vector2(598.0, 294.0), 5)
	for oi in range(_cp_orb_fx.size() - 1, -1, -1):
		_cp_orb_fx[oi]["t"] = float(_cp_orb_fx[oi]["t"]) + dt
		if float(_cp_orb_fx[oi]["t"]) >= float(_cp_orb_fx[oi]["dur"]):
			_cp_orb_fx.remove_at(oi)
	# 14 压秒开局（0–650 ms：90–240 怀表跨一格短响 / 240–440 三枚蜡印反光与 4 纸纤维 / 440–650 切入 21）
	if state == SubState.LOBBY and _lobby_launch_active:
		var prev_lt := _lobby_launch_t
		_lobby_launch_t += dt
		if not reduced_motion:
			if not _lobby_watch_step_done and prev_lt < 0.09 and _lobby_launch_t >= 0.09:
				_lobby_watch_step_done = true
				if sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(0)
			if prev_lt < 0.24 and _lobby_launch_t >= 0.24:
				_lobby_fibers.clear()
				for fi in range(4):
					_lobby_fibers.append({
						"pos": BTN_LOBBY_START.get_center() + Vector2(rng.randf_range(-80.0, 80.0), -20.0),
						"vel": Vector2(rng.randf_range(-90.0, -30.0), rng.randf_range(-80.0, -25.0)),
						"len": rng.randf_range(5.0, 9.0),
						"t": 0.26, "max_t": 0.26,
					})
		for lfi in range(_lobby_fibers.size() - 1, -1, -1):
			_lobby_fibers[lfi]["t"] = float(_lobby_fibers[lfi]["t"]) - dt
			if float(_lobby_fibers[lfi]["t"]) <= 0.0:
				_lobby_fibers.remove_at(lfi)
				continue
			_lobby_fibers[lfi]["pos"] = Vector2(_lobby_fibers[lfi]["pos"]) + Vector2(_lobby_fibers[lfi]["vel"]) * dt
		if _lobby_launch_t >= (0.12 if reduced_motion else 0.65):
			_lobby_launch_active = false
			_lobby_launch_t = 0.0
			_lobby_fibers.clear()
			_start_new_match()
			return
	if _suppress_hover_t > 0.0:
		_suppress_hover_t = maxf(0.0, _suppress_hover_t - dt)
	if boost_kick_t > 0.0:
		boost_kick_t = maxf(0.0, boost_kick_t - dt * 1.85)
	if overtake_banner_t > 0.0:
		overtake_banner_t = maxf(0.0, overtake_banner_t - dt)
	for bk in _btn_pulse.keys().duplicate():
		var bv := float(_btn_pulse[bk]) - dt * 6.0
		if bv <= 0.0:
			_btn_pulse.erase(bk)
		else:
			_btn_pulse[bk] = bv
	if chest_open_t > 0.0:
		var prev_elapsed := CHEST_OPEN_TOTAL - chest_open_t
		chest_open_t = maxf(0.0, chest_open_t - dt)
		var cur_elapsed := CHEST_OPEN_TOTAL - chest_open_t
		# 四段式开箱演出：0.00-0.32 蓄力抖动 -> 0.32 炸裂开盖切贴图 -> 0.44-1.10 圣光柱与金尘喷涌 -> 奖励盖章弹出
		if chest_opened and not chest_burst_done and prev_elapsed < CHEST_WINDUP_DUR and cur_elapsed >= CHEST_WINDUP_DUR:
			chest_burst_done = true
			var slot_i := maxi(0, chest_open_slot)
			var c_box := _final_chest_rect(slot_i, true, 0.0)
			var c_center := Vector2(c_box.get_center().x, c_box.position.y + c_box.size.y * 0.56)
			var c_col := CardData.COL_GOLD_BRIGHT if slot_i == 0 else (CardData.COL_WAX_LIGHT if slot_i == 1 else CardData.COL_STORM)
			fx_bursts.append({"pos": c_center, "col": Color(1.0, 0.96, 0.80, 1.0), "r0": 14.0, "r1": 156.0, "t": 0.42, "max_t": 0.42})
			fx_bursts.append({"pos": c_center, "col": c_col, "r0": 8.0, "r1": 112.0, "t": 0.56, "max_t": 0.56})
			cam_shake_t = maxf(cam_shake_t, 0.24)
			cam_shake_amp = maxf(cam_shake_amp, 6.2)
			screen_flash_t = 0.20
			screen_flash_col = Color(1.0, 0.94, 0.72, 1.0)
			if sfx_node != null:
				if sfx_node.has_method("play_race_chest"):
					sfx_node.play_race_chest(1)
				elif sfx_node.has_method("play_fusion"):
					sfx_node.play_fusion()
		if chest_opened and not _chest_burst_particles_done and prev_elapsed < 0.44 and cur_elapsed >= 0.44:
			_chest_burst_particles_done = true
			var slot_p := maxi(0, chest_open_slot)
			var cb_p := _final_chest_rect(slot_p, true, 0.0)
			var mouth_p := Vector2(cb_p.get_center().x, cb_p.position.y + cb_p.size.y * 0.50)
			if not reduced_motion:
				var p_cnt := 22
				for pi in range(p_cnt):
					var ang := lerpf(-PI * 0.82, -PI * 0.18, float(pi) / float(p_cnt - 1)) + rng.randf_range(-0.10, 0.10)
					var spd := rng.randf_range(160.0, 320.0)
					var dur := rng.randf_range(0.65, 1.05)
					var pcol := CardData.COL_GOLD_BRIGHT if pi % 3 != 0 else Color(1.0, 0.98, 0.84, 1.0)
					fx_particles.append({
						"pos": mouth_p + Vector2(rng.randf_range(-16.0, 16.0), rng.randf_range(-8.0, 8.0)),
						"vel": Vector2(cos(ang), sin(ang)) * spd,
						"r": rng.randf_range(3.0, 6.2),
						"col": pcol,
						"t": dur,
						"max_t": dur,
						"kind": "coin",
					})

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
		var pkind := str(pt.get("kind", "spark"))
		if pkind == "coin":
			v.y += 420.0 * dt
			v.x *= maxf(0.0, 1.0 - 0.55 * dt)
		elif pkind == "paper":
			v.y += 180.0 * dt
			v *= maxf(0.0, 1.0 - 2.0 * dt)
		else:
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
		var acc := -48.0 * sy - 9.5 * sv
		sv += acc * dt
		sy = clampf(sy + sv * dt, -56.0, 18.0)
		r["surge_y"] = sy
		r["surge_vel"] = sv

	# 手牌丝滑弹簧插值（择骑与竞速阶段均全程丝滑过渡）
	if not racers.is_empty() and (state == SubState.MOUNT_PICK or state == SubState.RACING):
		_update_hand_springs(dt, PICK_HAND_Y if state == SubState.MOUNT_PICK else RACE_HAND_Y)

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
		if float(r.get("cd_ready_pulse", 0.0)) > 0.0:
			r["cd_ready_pulse"] = maxf(0.0, float(r["cd_ready_pulse"]) - dt)
		var prev_pcd := float(r.get("play_cd", 0.0))
		if prev_pcd > 0.0:
			var next_pcd := maxf(0.0, prev_pcd - dt)
			r["play_cd"] = next_pcd
			if next_pcd <= 0.0:
				r["cd_ready_pulse"] = 0.18
				if bool(r["is_player"]) and sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(0)

		var target_spd := float(r["base_speed"])
		if float(r["boost_t"]) > 0.0:
			target_spd += float(r["boost_speed"]) * clampf(float(r["boost_t"]) / 0.85, 0.35, 1.0)
		if float(r["elixir_t"]) > 0.0:
			target_spd += 7.5
		if float(r["slow_t"]) > 0.0:
			target_spd = maxf(8.5, target_spd - float(r["slow_amt"]))

		var cur_spd := float(r["speed"])
		var accel_rate := 14.5 if target_spd > cur_spd else 4.5
		r["speed"] = lerpf(cur_spd, target_spd, minf(1.0, dt * accel_rate))
		r["dist"] = float(r["dist"]) + float(r["speed"]) * dt
		# 速度驱动的步频/振翅相位 + 持续冲刺前压量
		var boosting_g := float(r["boost_t"]) > 0.0 or float(r["elixir_t"]) > 0.0
		r["boost_surge"] = lerpf(float(r.get("boost_surge", 0.0)), 1.0 if boosting_g else 0.0, minf(1.0, dt * (9.5 if boosting_g else 4.2)))
		var m_idx_g := int(r["mount_idx"])
		var gait_scale := 0.36 if m_idx_g == 0 else (0.44 if m_idx_g == 1 else 0.56)
		var prev_gp := float(r.get("gait_phase", 0.0))
		var next_gp := prev_gp + dt * (float(r["speed"]) * gait_scale + 1.6)
		r["gait_phase"] = next_gp
		# 每完成一次振翅下扑 / 踏蹄 / 蹬地，在赛道上激发专属物理反馈！
		if floorf(prev_gp / TAU) != floorf(next_gp / TAU):
			var g_pos := _racer_screen_pos(int(r["idx"])) + Vector2(0.0, float(r["surge_y"]) - float(r["boost_surge"]) * 20.0)
			if g_pos.y >= 110.0 and g_pos.y <= 845.0:
				if m_idx_g == 0:
					# 天穹龙鹰：双翼下扑从翼尖甩出两道金色气流涡旋
					for side_w in [-1.0, 1.0]:
						fx_particles.append({
							"pos": g_pos + Vector2(side_w * 62.0, 14.0),
							"vel": Vector2(side_w * rng.randf_range(28.0, 52.0), float(r["speed"]) * 12.5),
							"r": 4.2 if boosting_g else 3.0,
							"col": CardData.COL_GOLD_BRIGHT,
							"t": 0.34, "max_t": 0.34, "kind": "trail",
						})
				elif m_idx_g == 1:
					# 星界幻鹿：每次跃步踏蹄在星轨上荡开一圈星蓝涟漪
					fx_bursts.append({
						"pos": g_pos + Vector2(0.0, 48.0),
						"col": CardData.COL_GOLD_BRIGHT if boosting_g else CardData.COL_STORM,
						"r0": 6.0, "r1": 34.0 if boosting_g else 24.0,
						"t": 0.28, "max_t": 0.28,
					})
				else:
					# 灰烬霜狼：疾奔蹬地交替踢出霜灰尘星
					var paw_s := 1.0 if int(floorf(next_gp / TAU)) % 2 == 0 else -1.0
					for _pk in range(3):
						fx_particles.append({
							"pos": g_pos + Vector2(paw_s * rng.randf_range(12.0, 28.0), 50.0),
							"vel": Vector2(paw_s * rng.randf_range(18.0, 58.0), float(r["speed"]) * rng.randf_range(10.0, 16.0)),
							"r": rng.randf_range(2.4, 4.4),
							"col": CardData.COL_GOLD_BRIGHT if boosting_g else CardData.COL_IVORY_LIGHT,
							"t": 0.30, "max_t": 0.30, "kind": "trail",
						})

		var cp_i := int(r["next_cp_idx"])
		while cp_i < CHECKPOINTS.size() and float(r["dist"]) >= CHECKPOINTS[cp_i]:
			cp_i += 1
			r["next_cp_idx"] = cp_i
			_trigger_checkpoint_draw(r, sfx_node)

		if not bool(r["is_player"]):
			r["ai_cd"] = float(r["ai_cd"]) - dt
			if float(r["ai_cd"]) <= 0.0 and float(r.get("play_cd", 0.0)) <= 0.0:
				var pick := _ai_select_play_indices(r)
				if not pick.is_empty():
					_play_cards_for(int(r["idx"]), pick, sfx_node)
				r["ai_cd"] = rng.randf_range(0.55, 1.35)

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
			_push_zine_tag("callout", "登顶 1st!", "", Vector2(576.0, 320.0), Color("c42c2a"), deg_to_rad(5.0), 1.50, 3.4)
			_push_zine_tag("burst", "逆转登顶!", "", Vector2(198.0, 412.0), Color("1f1916"), deg_to_rad(-6.0), 1.45, 2.8)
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
	var smooth := 1.0 - exp(-18.5 * dt)
	var sub_dt := dt * 0.5
	var stiffness := 380.0
	var damping := 26.0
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
		var is_pressed := (state == SubState.RACING) and (i == _pressed_hand_i) and _drag_play_offset <= 4.0
		var tgt_sc := 0.955 if is_pressed else (1.045 if is_sel else (1.03 if is_hov else 1.0))
		var mid := float(maxi(0, n - 1)) * 0.5
		var tgt_rot := 0.0 if (is_hov or is_sel) else clampf((float(i) - mid) * 0.044, -0.16, 0.16)
		if not _hand_anim.has(uid):
			_hand_anim[uid] = {"x": tgt.position.x, "y": tgt.position.y + 28.0, "vx": 0.0, "vy": 0.0, "scale": 0.92, "rot": tgt_rot, "enter_t": 0.45}
		var st: Dictionary = _hand_anim[uid]
		# 过门错峰蓝背牌 / 双击错峰抬升延迟
		var d_left := float(st.get("delay", 0.0))
		if d_left > 0.0:
			st["delay"] = maxf(0.0, d_left - dt)
			continue
		var cur_x := float(st["x"])
		var cur_y := float(st["y"])
		var vx := float(st.get("vx", 0.0))
		var vy := float(st.get("vy", 0.0))
		for _sub in range(2):
			var ax := (tgt.position.x - cur_x) * stiffness - vx * damping
			var ay := (tgt.position.y - cur_y) * stiffness - vy * damping
			vx += ax * sub_dt
			vy += ay * sub_dt
			cur_x += vx * sub_dt
			cur_y += vy * sub_dt
		st["x"] = cur_x
		st["y"] = cur_y
		st["vx"] = vx
		st["vy"] = vy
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
	return Rect2(28 + m_idx * 226, 474, 212, 378)

func _racer_screen_pos(r_idx: int) -> Vector2:
	if racers.is_empty() or r_idx < 0 or r_idx >= racers.size():
		return Vector2(VIEW_W * 0.5, PLAYER_Y)
	var p_dist := float(racers[0]["dist"])
	var r: Dictionary = racers[r_idx]
	var lx := float(r["lane_x"])
	if r_idx == 0:
		return Vector2(lx, PLAYER_Y)
	var dy := (float(r["dist"]) - p_dist) * PIXELS_PER_METER
	return Vector2(lx, PLAYER_Y - dy)

func _hand_card_rect(idx: int, total: int, base_y: float = 958.0, allow_parting: bool = true) -> Rect2:
	# 严格维持 2:3 经典塔罗画幅比例，彻底杜绝拉伸变形
	var cw := 108.0 if total >= 9 or state == SubState.RACING else 112.0
	var ch := roundf(cw * 1.5)
	var max_span := VIEW_W - 44.0
	var step := minf(cw * 0.68, (max_span - cw) / maxf(1.0, float(maxi(1, total - 1)))) if total > 1 else 0.0
	var span := step * float(maxi(0, total - 1)) + cw
	var sx := (VIEW_W - span) * 0.5
	var x := sx + float(idx) * step
	if allow_parting and hover_hand_i >= 0 and idx > hover_hand_i:
		x += 14.0
	x = clampf(x, 12.0, VIEW_W - cw - 12.0)
	var is_sel := selected_indices.has(idx) and allow_parting
	var is_hov := (idx == hover_hand_i and allow_parting)
	var mid := float(maxi(0, total - 1)) * 0.5
	var arch := absf(float(idx) - mid) * (2.4 if state == SubState.RACING else 4.0) if allow_parting else 0.0
	var y := base_y + arch - (16.0 if is_sel else (8.0 if is_hov else 0.0))
	if is_sel and _drag_play_offset > 0.0:
		y -= _drag_play_offset
	return Rect2(x, y, cw, ch)

func _hand_hit_rect(idx: int, total: int, base_y: float = 958.0) -> Rect2:
	# Keep the original slot hittable while the card rises. Include the fan's dip
	# at both ends, where a thumb can land below the straight baseline.
	var r := _hand_card_rect(idx, total, base_y, false)
	var visible := _hand_card_rect(idx, total, base_y)
	var edge := total >= 5 and (idx == 0 or idx == total - 1)
	var y0 := minf(r.position.y, visible.position.y) - 18.0
	var y1 := minf(1143.0, maxf(r.end.y, visible.end.y) + (22.0 if edge else 18.0))
	r.position.y = y0
	r.size.y = y1 - y0
	if edge:
		r.position.x -= 12.0
		r.size.x += 24.0
	return r

func _emote_option_rect(idx: int) -> Rect2:
	# 展开在左侧辅助按钮正上方空区，彻底不遮挡手牌
	return Rect2(132.0, 892.0 - float(EMOTE_LIST.size() - idx) * 52.0, 148.0, 46.0)

func _final_chest_rect(rank_slot: int, active: bool, top_safe_lift: float = 0.0) -> Rect2:
	var y := 796.0 + top_safe_lift * 0.16 - (6.0 if active else 0.0)
	return Rect2(44.0 + rank_slot * 160.0, y, 152.0, 294.0)

func _hit_hand_index(pos: Vector2, base_y: float) -> int:
	if racers.is_empty():
		return -1
	var ph: Array = racers[0]["hand"]
	var n := ph.size()
	if n == 0:
		return -1
	var r0 := _hand_card_rect(0, n, base_y, false)
	var y_min := base_y - 48.0
	var y_max := minf(1118.0, base_y + r0.size.y + 18.0)
	if pos.y < y_min or pos.y > y_max:
		return -1
	for i in range(n):
		var ri := _hand_card_rect(i, n, base_y, false)
		var x_left := (ri.position.x - 12.0) if i == 0 else ri.position.x
		var x_right := _hand_card_rect(i + 1, n, base_y, false).position.x if i < n - 1 else (ri.end.x + 12.0)
		if pos.x >= x_left and pos.x <= x_right:
			return i
	return -1

func handle_pointer_down(pos: Vector2, sfx_node: Node = null, top_safe_lift: float = 0.0, nav_bottom_y: float = VIEW_H) -> String:
	_swipe_active = false
	_swipe_visited.clear()
	_pressed_hand_i = -1
	_drag_play_offset = 0.0
	_drag_play_armed = false
	if not guide_open and state == SubState.RACING and not emote_drawer_open:
		if _guide_close_guard:
			_guide_close_guard = false
		var hit_i := _hit_hand_index(pos, RACE_HAND_Y)
		if hit_i >= 0:
			var ph: Array = racers[0]["hand"]
			var tap_uid := int(ph[hit_i].get("uid", hit_i))
			var tap_rk := int(ph[hit_i]["rank"])
			_pressed_hand_i = hit_i
			_press_start_pos = pos
			_suppress_hover_t = 0.16
			hover_hand_i = -1
			# 0.36s 内双击同一张手牌 -> 自动快速选中全部同点数对子/三张/炸弹（22 ms 错峰，总长 <= 110 ms）
			if tap_uid == _last_tap_uid and (anim_t - _last_tap_t) <= 0.36:
				var same_idx: Array[int] = []
				for si in range(ph.size()):
					if int(ph[si]["rank"]) == tap_rk:
						same_idx.append(si)
				if same_idx.size() >= 2:
					selected_indices.clear()
					for si_k in range(same_idx.size()):
						var si: int = same_idx[si_k]
						selected_indices.append(si)
						var s_uid := int(ph[si].get("uid", -1))
						if s_uid > 0 and _hand_anim.has(s_uid) and not reduced_motion:
							_hand_anim[s_uid]["delay"] = minf(0.11, float(si_k) * 0.022)
						_swipe_visited[s_uid] = true
					_last_tap_uid = -1
					_swipe_active = true
					_swipe_select_mode = true
					if sfx_node != null and sfx_node.has_method("play_card_tick"):
						sfx_node.play_card_tick(mini(same_idx.size() + 2, 7))
					return ""
			_last_tap_uid = tap_uid
			_last_tap_t = anim_t
			_swipe_active = true
			_swipe_select_mode = not selected_indices.has(hit_i)
			# 按卡牌 UID 存储已划过集合，过门补牌重排时指下换位绝不误选新牌或反复开关
			_swipe_visited[tap_uid] = true
			if _swipe_select_mode:
				selected_indices.append(hit_i)
			else:
				selected_indices.erase(hit_i)
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(hit_i)
			return ""
	return handle_click(pos, sfx_node, top_safe_lift, nav_bottom_y)

func handle_pointer_move(pos: Vector2, sfx_node: Node = null, _top_safe_lift: float = 0.0) -> void:
	if guide_open or emote_drawer_open or racers.is_empty():
		if not _swipe_active:
			hover_hand_i = -1
		return
	if not _swipe_active:
		if _suppress_hover_t <= 0.0:
			if state == SubState.RACING:
				hover_hand_i = _hit_hand_index(pos, RACE_HAND_Y)
			elif state == SubState.MOUNT_PICK:
				hover_hand_i = _hit_hand_index(pos, PICK_HAND_Y)
			else:
				hover_hand_i = -1
		return
	if state != SubState.RACING:
		return
	# 上滑直接出牌手势（当已选牌组成合法牌型且未处于 CD 中时）
	var drag_delta := pos - _press_start_pos
	if _drag_play_offset > 0.0 or (drag_delta.y <= -18.0 and absf(drag_delta.y) > absf(drag_delta.x) * 1.15):
		if not selected_indices.is_empty() and bool(evaluate_cards(_get_selected_cards())["valid"]):
			_drag_play_offset = clampf(_press_start_pos.y - pos.y, 0.0, 96.0)
			_drag_play_armed = _drag_play_offset >= 66.0
			return
		else:
			_drag_play_offset = 0.0
			_drag_play_armed = false
	var hit_i := _hit_hand_index(pos, RACE_HAND_Y)
	var ph_m: Array = racers[0]["hand"]
	if hit_i >= 0 and hit_i < ph_m.size():
		var hit_uid := int(ph_m[hit_i].get("uid", hit_i))
		if not _swipe_visited.has(hit_uid):
			_swipe_visited[hit_uid] = true
			var changed := false
			if _swipe_select_mode and not selected_indices.has(hit_i):
				selected_indices.append(hit_i)
				changed = true
			elif (not _swipe_select_mode) and selected_indices.has(hit_i):
				selected_indices.erase(hit_i)
				changed = true
			if changed and sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(hit_i)

func handle_pointer_up(_pos: Vector2, sfx_node: Node = null, _top_safe_lift: float = 0.0) -> void:
	var do_play := _drag_play_armed and state == SubState.RACING and not guide_open and not selected_indices.is_empty()
	_swipe_active = false
	_swipe_visited.clear()
	_pressed_hand_i = -1
	_drag_play_offset = 0.0
	_drag_play_armed = false
	if do_play:
		var combo := evaluate_cards(_get_selected_cards())
		if bool(combo["valid"]):
			if not racers.is_empty() and float(racers[0].get("play_cd", 0.0)) > 0.01:
				_cd_deny_pulse = 0.28
				_push_toast("出牌冷却中 · %.1fs（可提前预选）" % float(racers[0]["play_cd"]), Color(1.0, 0.72, 0.22, 1.0), 1.1)
				if sfx_node != null and sfx_node.has_method("play_deny"):
					sfx_node.play_deny()
			elif _play_cards_for(0, selected_indices, sfx_node):
				selected_indices.clear()

func handle_click(pos: Vector2, sfx_node: Node = null, top_safe_lift: float = 0.0, nav_bottom_y: float = VIEW_H) -> String:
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
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_y).has_point(pos):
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
			if not _lobby_launch_active:
				_lobby_launch_active = true
				_lobby_launch_t = 0.0
				_lobby_watch_step_done = false
				_lobby_fibers.clear()
				_trigger_btn_fx("lobby_start", BTN_LOBBY_START.get_center(), CardData.COL_GOLD_BRIGHT)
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

	if state == SubState.RACING and BTN_GUIDE.has_point(pos):
		guide_open = true
		emote_drawer_open = false
		# 引导打开立刻中止本笔划选，关闭后需新触点
		_swipe_active = false
		_swipe_visited.clear()
		_drag_play_armed = false
		_drag_play_offset = 0.0
		_guide_close_guard = true
		_trigger_btn_fx("book", BTN_GUIDE.get_center())
		if sfx_node != null and sfx_node.has_method("play_ui_click"):
			sfx_node.play_ui_click()
		return ""

	if state == SubState.RACING and BTN_EMOTE.has_point(pos):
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
		if bool(me.picked):
			return ""
		var available := _available_mounts_for(me)
		if BTN_CONFIRM.has_point(pos) and available.has(pending_mount):
			_lock_mount(me, pending_mount)
			mount_lock_idx = pending_mount
			mount_lock_t = 0.55
			var center := _mount_card_rect(pending_mount).get_center()
			_spawn_burst_particles(center, MOUNTS[pending_mount].accent, 24, 240.0)
			if sfx_node != null:
				sfx_node.play_unit_place()
			for opponent: Dictionary in racers:
				if not opponent.picked:
					opponent.ai_pick_delay = minf(opponent.ai_pick_delay, 0.45)
			return ""
		for i in range(MOUNTS.size()):
			if _mount_card_rect(i).has_point(pos):
				if available.has(i):
					pending_mount = i
					if sfx_node != null:
						sfx_node.play_ui_click()
				else:
					# 已用座驾短压斜封条拒绝，计时继续、其他牌不晃
					_mount_deny_idx = i
					_mount_deny_t = 0.24
					_push_toast("本局已出战", CardData.COL_WAX_LIGHT, 1.5)
					if sfx_node != null and sfx_node.has_method("play_deny"):
						sfx_node.play_deny()
				break
		return ""

	if state == SubState.RACING:
		if BTN_PLAY.has_point(pos):
			if selected_indices.is_empty():
				if sfx_node != null and sfx_node.has_method("play_deny"):
					sfx_node.play_deny()
				return ""
			if float(racers[0].get("play_cd", 0.0)) > 0.01:
				_cd_deny_pulse = 0.28
				_push_toast("冷却中 %.1fs · 已保留预选牌型" % float(racers[0]["play_cd"]), Color(1.0, 0.72, 0.22, 1.0), 1.1)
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

		if BTN_CLEAR_SEL.has_point(pos):
			_trigger_btn_fx("reset", BTN_CLEAR_SEL.get_center(), CardData.COL_IVORY_LIGHT)
			if not selected_indices.is_empty():
				selected_indices.clear()
				_hint_cursor = 0
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""

		var ph: Array = racers[0]["hand"]
		# 优先检测当前悬停置顶牌，再按从右至左叠放顺序命中
		if hover_hand_i >= 0 and hover_hand_i < ph.size() and _hand_hit_rect(hover_hand_i, ph.size(), RACE_HAND_Y).has_point(pos):
			if selected_indices.has(hover_hand_i):
				selected_indices.erase(hover_hand_i)
			else:
				selected_indices.append(hover_hand_i)
			if sfx_node != null and sfx_node.has_method("play_card_tick"):
				sfx_node.play_card_tick(hover_hand_i)
			return ""
		for i in range(ph.size() - 1, -1, -1):
			if _hand_hit_rect(i, ph.size(), RACE_HAND_Y).has_point(pos):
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
			var hit_slot := -1
			for si in range(4):
				if _final_chest_rect(si, si == my_slot, top_safe_lift).has_point(pos):
					hit_slot = si
					break
			if my_slot >= 0 and hit_slot == my_slot:
				chest_opened = true
				chest_open_slot = my_slot
				chest_open_t = CHEST_OPEN_TOTAL
				chest_burst_done = false
				_chest_burst_particles_done = false
				var c_center := _final_chest_rect(my_slot, true, top_safe_lift).get_center()
				var c_col := CardData.COL_GOLD_BRIGHT if my_slot == 0 else (CardData.COL_WAX_LIGHT if my_slot == 1 else CardData.COL_STORM)
				_spawn_burst_particles(c_center, c_col, 10, 120.0)
				if sfx_node != null:
					if sfx_node.has_method("play_race_chest"):
						sfx_node.play_race_chest(0)
					elif sfx_node.has_method("play_unit_place"):
						sfx_node.play_unit_place()
				return ""
			elif hit_slot >= 0 and my_slot >= 0:
				# 点错箱不开匣、不震错箱，只轻引回自己的槽位
				_wrong_chest_hint_t = 0.45
				_wrong_chest_from = _final_chest_rect(hit_slot, false, top_safe_lift).get_center()
				if sfx_node != null and sfx_node.has_method("play_card_tick"):
					sfx_node.play_card_tick(0)
				return ""
		if BTN_FINAL_AGAIN.has_point(pos):
			_start_new_match()
			if sfx_node != null and sfx_node.has_method("play_ui_click"):
				sfx_node.play_ui_click()
			return ""
		if BTN_FINAL_HUB.has_point(pos):
			fx_particles.clear()
			fx_confetti.clear()
			fx_bursts.clear()
			_wrong_chest_hint_t = 0.0
			return "back_hub"
	return ""

# ── 主渲染入口 ────────────────────────────────────────────────────────────────
func draw(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted = null, top_safe_lift: float = 0.0, nav_bottom_y: float = VIEW_H, screen_rect: Rect2 = Rect2(0.0, 0.0, VIEW_W, VIEW_H)) -> void:
	var f: Font = _font_ui if _font_ui != null else font
	if state == SubState.LOBBY:
		_draw_lobby(ci, f, hover_pos, vfx_node, top_safe_lift, nav_bottom_y, screen_rect)
		return
	elif state == SubState.RACING:
		_draw_racing(ci, f, hover_pos, vfx_node, top_safe_lift)
	elif state == SubState.MOUNT_PICK:
		_draw_mount_pick(ci, f, hover_pos, vfx_node, top_safe_lift)
	elif state == SubState.ROUND_RESULT:
		_draw_round_result(ci, f, hover_pos, vfx_node, top_safe_lift)
	else:
		_draw_final_result(ci, f, hover_pos, vfx_node, top_safe_lift)

	var back := _shifted_rect(BTN_BACK, top_safe_lift)
	UI.art(ci, UI.MEDAL, back.grow(5))
	var center := back.get_center()
	ci.draw_line(center + Vector2(13, 0), center - Vector2(13, 0), UI.GOLD, 3.0, true)
	for dy in [-12, 12]:
		ci.draw_line(center - Vector2(13, 0), center + Vector2(0, dy), UI.GOLD, 3.0, true)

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
		UI.glow(ci, Vector2(VIEW_W * 0.5, VIEW_H * 0.42), Vector2(620, 540), Color(PLATE_GOLD, tf * 0.12))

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

func _draw_lobby(ci: CanvasItem, font: Font, hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float, nav_bottom_y: float = VIEW_H, screen_rect: Rect2 = Rect2(0.0, 0.0, VIEW_W, VIEW_H)) -> void:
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

	# 1. 深渊曜石钟表星盘底图（全面屏边到边填充，避免真机上下留黑边）
	ci.draw_rect(screen_rect.grow(16.0), TarotRenderer.DS_OBSIDIAN, true)
	if tex_bg != null:
		if screen_rect.size.y > VIEW_H + 2.0:
			TarotRenderer.draw_tex_aspect_fill(ci, tex_bg, screen_rect.grow(4.0), Color(0.72, 0.70, 0.68, 1.0))
		ci.draw_texture_rect(tex_bg, Rect2(0.0, 0.0, VIEW_W, VIEW_H), false, Color(0.84, 0.82, 0.80, 1.0))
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

	# 4. 左上倾斜古旧邮票票根（高性能零凹多边形三角化：避免移动端 GL Compatibility 渲染卡顿）
	ci.draw_set_transform(Vector2(126.0, 228.0 + top), -0.155, Vector2.ONE)
	var tick_r := Rect2(-82.0, -41.0, 164.0, 82.0)
	ci.draw_rect(Rect2(tick_r.position + Vector2(3.5, 6.5), tick_r.size), Color(0.0, 0.0, 0.0, 0.52), true)
	ci.draw_rect(tick_r, Color(0.90, 0.85, 0.73, 0.99), true)
	ci.draw_rect(tick_r, Color(0.46, 0.36, 0.22, 0.90), false, 1.8)
	# 左右邮票半圆打孔齿口
	for py_i in range(4):
		var py := lerpf(tick_r.position.y + 12.0, tick_r.end.y - 12.0, float(py_i) / 3.0)
		ci.draw_circle(Vector2(tick_r.position.x, py), 3.4, Color(0.05, 0.045, 0.05, 0.95))
		ci.draw_circle(Vector2(tick_r.end.x, py), 3.4, Color(0.05, 0.045, 0.05, 0.95))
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
	# 14 移除写死假排名，仅展示真实生涯纪录
	var rank_txt := "尚无历史竞速纪录 · 等待启程" if cm <= 0 else "生涯纪录 · %d胜 / %d战" % [cw, cm]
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

	# 右侧骑缝高清绯红火漆印（14 压秒开局：按下/确认 0–90 ms 内陷 + 4 条纸纤维飞向左上）
	var seal_off := Vector2(0.0, 3.0) if (_lobby_launch_active and _lobby_launch_t < 0.16) else Vector2.ZERO
	TarotRenderer.draw_wax_seal(ci, Vector2(cta_draw.end.x - 10.0, cta_draw.get_center().y + 2.0) + seal_off, 36.0)
	if _lobby_launch_active and not reduced_motion:
		for oi_s in range(3):
			var st_u := clampf((_lobby_launch_t - (0.24 + float(oi_s) * 0.055)) / 0.14, 0.0, 1.0)
			if st_u > 0.0 and st_u < 1.0:
				var om_r := _lobby_omen_rect(oi_s, top)
				ci.draw_line(om_r.position + Vector2(20.0, om_r.size.y * 0.5), om_r.end - Vector2(20.0, om_r.size.y * 0.5), Color(CardData.COL_GOLD_BRIGHT, sin(st_u * PI) * 0.78), 3.0, true)
	for lf: Dictionary in _lobby_fibers:
		var la := clampf(float(lf["t"]) / maxf(0.01, float(lf["max_t"])), 0.0, 1.0)
		var lp: Vector2 = lf["pos"]
		ci.draw_line(lp, lp + Vector2(-float(lf["len"]), -float(lf["len"]) * 0.4), Color(0.92, 0.85, 0.70, la * 0.88), 1.8, true)

	# 9. 底部五槽主城导航栏（高亮第 4 槽「竞速」，与主城统一贴底边）
	TarotRenderer.draw_hub_nav_bar(ci, font, 3, VIEW_W, nav_bottom_y, anim_t, [], screen_rect.end.y)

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
	_draw_sanctum_backdrop(ci, vfx_node, 0.12)
	var title := Rect2(146, 33 + top_safe_lift, 428, 90)
	UI.art(ci, UI.STRIP, title)
	UI.label(ci, title.get_center(), "第 %s 轮 · 星轨择骑" % ROMAN_NUMS[round_idx + 1], 334, 34, UI.INK, 900)
	var timer := Vector2(360, 152 + top_safe_lift)
	UI.art(ci, "ui_btn_crimson" if pick_timer <= 3 else "ui_btn_brass", Rect2(timer - Vector2(80, 27), Vector2(160, 54)))
	_draw_icon_hourglass(ci, timer - Vector2(32, 0), 10, UI.GOLD)
	UI.label(ci, timer + Vector2(12, 0), "%ds" % ceili(pick_timer), 65, 24, UI.GOLD)
	UI.art(ci, RULE_RIBBON, Rect2(82, 338, 556, 86))
	UI.label(ci, Vector2(360, 381), "择一座驾，每骑仅可出战一轮", 413, 25, UI.GOLD)

	var me: Dictionary = racers[0]
	for i in range(MOUNTS.size()):
		var rect := _mount_card_rect(i)
		var chosen := pending_mount == i
		var used: bool = me.used_mounts.has(i) and not chosen
		var entering := 1.0 - clampf((state_enter_t - i * 0.075) / 0.36, 0, 1)
		rect.position.y += pow(entering, 3) * 42
		if chosen or (not used and rect.has_point(hover_pos)):
			rect.position.y -= 10
		if chosen and mount_lock_t > 0:
			rect.position.y -= sin(mount_lock_t / 0.55 * PI) * 12.0
		if used and _mount_deny_idx == i and _mount_deny_t > 0.0:
			rect.position.y += 4.0 * sin((_mount_deny_t / 0.24) * PI)
		_draw_mount_tarot_card(ci, rect, MOUNTS[i], used, chosen)
	for pt: Dictionary in fx_particles:
		var u := clampf(float(pt.t) / maxf(0.01, float(pt.max_t)), 0, 1)
		ci.draw_circle(pt.pos, pt.r * u, Color(pt.col, u))

	var hand: Array = me.hand
	if hover_hand_i >= hand.size():
		hover_hand_i = -1
	UI.rule(ci, Vector2(360, 908), 642)
	UI.brass(ci, Rect2(251, 883, 218, 50), "起手 %d 张" % hand.size(), 23)
	_draw_hand_row(ci, font, hand, PICK_HAND_Y, hover_pos, false)
	for i in range(racers.size()):
		var player := racers[i]
		var center := Vector2(76 + 104 * i, 1196)
		UI.art(ci, player.art, Rect2(center - Vector2(43, 43), Vector2(86, 86)))
		UI.label(ci, center + Vector2(0, 51), "玩家" if i == 0 else player.name, 100, 18, UI.GOLD)
	UI.primary(ci, BTN_CONFIRM, "已锁定" if me.picked else "确认出战", 28, not me.picked)
	_draw_toasts(ci, font, top_safe_lift)

func _draw_mount_tarot_card(ci: CanvasItem, box: Rect2, mount: Dictionary, used: bool, chosen: bool) -> void:
	var center := box.get_center()
	if chosen:
		UI.glow(ci, center, Vector2(368, 565), Color(1.0, 0.72, 0.22, 0.95))
	var tint := Color(0.44, 0.41, 0.44) if used else Color.WHITE
	TarotRenderer.draw_tex_aspect_fill(ci, TarotRenderer.get_tex(mount.art), box.grow(-6), tint, 0.5, 1.0)
	UI.art(ci, "res://assets/race/mount_frame_arch.png", box, Color(1.60, 1.44, 1.12) if chosen else tint)
	if chosen:
		_draw_chamfer_frame(ci, box.grow(1), 10, Color(UI.GOLD, 0.90), 3)
	var head := Rect2(box.position + Vector2(2, 8), Vector2(208, 55))
	var foot := Rect2(box.position + Vector2(2, 312), Vector2(208, 52))
	UI.art(ci, UI.STRIP, head)
	UI.art(ci, UI.STRIP, foot)
	UI.label(ci, head.get_center(), "%s · %s" % [mount.tier, mount.name], 166, 20, UI.INK, 900)
	UI.label(ci, foot.get_center(), mount.desc, 169, 17, UI.INK, 900)
	if used:
		UI.art(ci, "res://assets/race/ui_used_wax_seal.png", Rect2(center - Vector2(94, 94), Vector2(188, 188)))
		UI.label(ci, center + Vector2(0, 60), "已出战", 136, 22)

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
		var boost_zoom := 0.075 * boost_vignette + 0.045 * boost_kick_t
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

	# 1c-2. 径向极速隧道流线（加速瞬间从顶部焦点向两侧爆发） + 左右漫画斜向速度线
	var warp_i := clampf(boost_vignette * 0.85 + boost_kick_t * 1.1, 0.0, 1.35)
	if warp_i > 0.06:
		var vp := Vector2(VIEW_W * 0.5, 110.0)
		for wi in range(12):
			var side_w := -1.0 if wi % 2 == 0 else 1.0
			var ang_t := float(wi / 2) / 5.0
			var dir := Vector2(side_w * lerpf(0.32, 0.94, ang_t), lerpf(0.95, 0.36, ang_t)).normalized()
			var cycle := fmod(anim_t * (4.6 + speed_ratio * 2.8) + float(wi) * 0.37, 1.0)
			var d0 := lerpf(90.0, 620.0, cycle)
			var d1 := d0 + lerpf(55.0, 175.0, cycle) * clampf(warp_i, 0.4, 1.3)
			var p0 := vp + dir * d0
			var p1 := vp + dir * d1
			if p0.y < 868.0 and p1.y < 880.0:
				var w_a := sin(cycle * PI) * minf(0.52, warp_i * 0.38)
				var w_c := Color(1.0, 0.95, 0.72, w_a) if boost_kick_t > 0.25 else Color(1.0, 0.84, 0.40, w_a)
				ci.draw_line(p0, p1, w_c, 2.2 if boost_kick_t > 0.25 else 1.5)
	var comic_spd_i := clampf(speed_ratio * 0.75 + boost_vignette * 0.95 + boost_kick_t * 0.55, 0.0, 1.45)
	if comic_spd_i > 0.14:
		_draw_comic_speed_lines(ci, comic_spd_i, top_safe_lift)

	# 1d. 开阔星空：已移除实体赛道框线、金属分道栏杆与路肩横格，仅保留柔和星尘卷动
	for m: Dictionary in stardust_motes:
		var mp := Vector2(float(m["x"]), float(m["y"])) + shake_off * 0.4
		var mr := float(m["r"])
		var ma := (0.30 + 0.24 * sin(anim_t * 3.0 + float(m["phase"]))) * (1.45 if boosting_me else 1.0)
		ci.draw_circle(mp, mr * 1.9, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ma * 0.30))
		ci.draw_circle(mp, mr, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ma))
		var tail_l := (22.0 + speed_ratio * 46.0 + boost_vignette * 32.0) * float(m["spd"])
		ci.draw_line(mp - Vector2(0.0, minf(mp.y, tail_l)), mp, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ma * 0.55), 1.5)

	# 1e. 横向星尘光带 + 悬浮牌匾（补给星门 · +3牌 / 苍穹终点）；满手临近星门同步高频脉冲抖动
	var ph: Array = me["hand"]
	var max_h := int(me["max_hand"])
	var next_cp_dist := _next_checkpoint_dist(me)
	var gate_urgent := (ph.size() >= max_h) and next_cp_dist > 0.0 and next_cp_dist < 60.0
	for mark_m: float in CHECKPOINTS + [TRACK_DIST]:
		var my := PLAYER_Y - (mark_m - float(me.dist)) * PIXELS_PER_METER + shake_off.y
		if my < 150.0 + top_safe_lift or my > 800.0:
			continue
		var finish := is_equal_approx(mark_m, TRACK_DIST)
		var is_urgent_gate := (not finish) and gate_urgent and absf((mark_m - float(me.dist)) - next_cp_dist) < 1.0
		var g_jit := Vector2(sin(anim_t * 58.0) * 4.5, cos(anim_t * 46.0) * 1.8) if (is_urgent_gate and not reduced_motion) else Vector2.ZERO
		var gy_gate := my + g_jit.y
		var band_col := Color(1.0, 0.34, 0.28) if is_urgent_gate else (CardData.COL_GOLD_BRIGHT if finish else Color(0.84, 0.92, 1.0))
		var pulse_g := (0.72 + 0.28 * sin(anim_t * (16.0 if is_urgent_gate else 3.8)))
		# 横向柔光星尘光带（无金属边框压迫感）
		UI.glow(ci, Vector2(360.0 + g_jit.x, gy_gate), Vector2(820.0, 128.0 if finish else 92.0), Color(band_col, (0.34 if finish else 0.24) * pulse_g))
		ci.draw_line(Vector2(28.0, gy_gate), Vector2(692.0, gy_gate), Color(band_col.r, band_col.g, band_col.b, 0.42 * pulse_g), 5.0 if finish else 3.4)
		ci.draw_line(Vector2(68.0, gy_gate), Vector2(652.0, gy_gate), Color(1.0, 0.98, 0.90, 0.72 * pulse_g), 1.8)
		for si_g in range(10):
			var sx_g := lerpf(92.0, 628.0, float(si_g) / 9.0) + sin(anim_t * 2.2 + float(si_g)) * 10.0
			var sy_g := gy_gate + cos(anim_t * 3.1 + float(si_g) * 1.7) * 12.0
			ci.draw_circle(Vector2(sx_g, sy_g), 2.4 + (1.2 if si_g % 3 == 0 else 0.0), Color(1.0, 0.96, 0.80, 0.65 * pulse_g))
		if my > 204.0 + top_safe_lift:
			var g_title := "苍穹终点 · %dm" % int(mark_m) if finish else "补给星门 · +%d牌" % CP_DRAW_COUNT
			var plaque_r := Rect2(220.0 + g_jit.x, gy_gate - 28.0, 280.0, 56.0)
			var p_tint := Color(1.35, 0.82, 0.78) if is_urgent_gate else Color.WHITE
			UI.brass(ci, plaque_r, g_title, 22, p_tint, 0.82)
			TarotRenderer.draw_diamond(ci, Vector2(plaque_r.get_center().x, plaque_r.position.y - 6.0), 6.0, band_col)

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

	# 2. 按纵深绘制 4 位直上飞行的放大星轨坐骑（玩家置顶避免遮挡）
	var top_clip := 258.0 + top_safe_lift
	var bot_clip := 748.0
	var draw_order: Array[int] = [1, 2, 3, 0]
	draw_order.sort_custom(func(a: int, b: int) -> bool:
		if a == 0:
			return false
		if b == 0:
			return true
		return float(racers[a]["dist"]) > float(racers[b]["dist"])
	)
	for i: int in draw_order:
		var r: Dictionary = racers[i]
		var r_pos := _racer_screen_pos(i) + shake_off
		var rank_i := _live_rank_of(i)
		var rel_m := float(r["dist"]) - float(me["dist"])
		if i == 0 or (r_pos.y >= top_clip and r_pos.y <= bot_clip):
			_draw_racer_on_track(ci, font, r, r_pos, rank_i, rel_m)
		else:
			var edge_y := top_clip + 22.0 if r_pos.y < top_clip else minf(688.0, bot_clip - 24.0)
			var edge_pos := Vector2(clampf(r_pos.x, 146.0, VIEW_W - 68.0), edge_y)
			_draw_offscreen_badge(ci, font, r, edge_pos, rank_i, rel_m)

	# 3. 秘仪闪电、星光脉冲、破音障气浪锥、六大秘仪专属法术、穿越星门扫描波与速度跳字
	for b: Dictionary in fx_bolts:
		var a := clampf(float(b["t"]) / maxf(0.01, float(b["max_t"])), 0.0, 1.0)
		var col: Color = b["col"]
		TarotRenderer.draw_lightning(ci, (b["a"] as Vector2) + shake_off, (b["b"] as Vector2) + shake_off, Color(col.r, col.g, col.b, a), 4.0, int(anim_t * 32.0))
		TarotRenderer.draw_lightning(ci, (b["a"] as Vector2) + shake_off, (b["b"] as Vector2) + shake_off, Color(1.0, 0.98, 0.90, a * 0.85), 1.7, int(anim_t * 32.0))
	var burst_start := maxi(0, fx_bursts.size() - 2)
	for br_i in range(burst_start, fx_bursts.size()):
		var br: Dictionary = fx_bursts[br_i]
		var u := 1.0 - clampf(float(br["t"]) / maxf(0.01, float(br["max_t"])), 0.0, 1.0)
		var rad := lerpf(float(br["r0"]), float(br["r1"]), u)
		var col: Color = br["col"]
		UI.glow(ci, (br["pos"] as Vector2) + shake_off, Vector2(1.5, 2.0) * rad, Color(col, (1.0 - u) * 0.26))

	# 22 合法出牌窄光束：从倍率条中心直指玩家座驾脚下
	if _play_beam_t > 0.0 and not reduced_motion:
		var bu := clampf(_play_beam_t / 0.30, 0.0, 1.0)
		var beam_from := Vector2(VIEW_W * 0.5, 836.0)
		var beam_head := beam_from.lerp(_play_beam_to + shake_off, 1.0 - bu)
		ci.draw_line(beam_from, beam_head, Color(CardData.COL_GOLD_BRIGHT, bu * 0.92), 5.0 * bu, true)
		ci.draw_circle(beam_head, 8.0 * bu, CardData.COL_GOLD_BRIGHT)
	# 22 过门空位光点滑向手牌容量区
	for orb: Dictionary in _cp_orb_fx:
		var ot := float(orb["t"])
		if ot < 0.0:
			continue
		var ou := clampf(ot / maxf(0.01, float(orb["dur"])), 0.0, 1.0)
		var op: Vector2 = Vector2(orb["from"]).lerp(Vector2(orb["to"]), 1.0 - pow(1.0 - ou, 3.0))
		ci.draw_circle(op, 6.0, Color(CardData.COL_STORM, 1.0 - ou * 0.4))

	_draw_sonic_cones(ci, shake_off)
	_draw_spell_effects(ci, font, shake_off)

	if fx_gate_flash > 0.01:
		var gate_y := lerpf(620.0, 960.0, 1.0 - fx_gate_flash)
		ci.draw_rect(Rect2(0.0, gate_y - 26.0, VIEW_W, 52.0), Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, fx_gate_flash * 0.24), true)
		TarotRenderer.draw_fade_rule(ci, Vector2(VIEW_W * 0.5, gate_y), VIEW_W - 24.0, Color(0.84, 0.96, 1.0, fx_gate_flash * 0.9))

	var disp_f: Font = _font_display if _font_display != null else font
	for fl: Dictionary in fx_floaters:
		var fa := clampf(float(fl["t"]) / maxf(0.01, float(fl["max_t"])), 0.0, 1.0)
		var fc: Color = fl["col"]
		TarotRenderer.draw_text_outlined(ci, disp_f, (fl["pos"] as Vector2) + shake_off, str(fl["text"]), int(fl["fs"]), Color(fc.r, fc.g, fc.b, fa), Color(0.03, 0.01, 0.01, fa * 0.96), 2.2)

	# 3b. 起飞仪式横幅 & 冲线金辉庆祝横幅
	if launch_banner_t > 0.0:
		var lu := 1.0 - clampf(launch_banner_t / 1.65, 0.0, 1.0)
		var la := clampf(lu * 5.0, 0.0, 1.0) * clampf(launch_banner_t / 0.38, 0.0, 1.0)
		var l_sc := lerpf(1.32, 1.0, minf(1.0, lu * 4.5))
		var lc := Vector2(VIEW_W * 0.5, 298.0 + top_safe_lift)
		UI.glow(ci, lc, Vector2(340, 146) * l_sc, Color(PLATE_GOLD, la * 0.22))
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

	# 4. 左侧罗盘星轨进度尺 + 顶部星轨抬头（对齐 24_race_track_zine_v2.png 大字号）
	_draw_left_progress_rail(ci, font, top_safe_lift)

	var top_y := top_safe_lift
	UI.glow(ci, Vector2(360, 62 + top_y), Vector2(1160, 230), Color(0.018, 0.015, 0.044, 0.88))
	# 顶部居中典雅标题（加柔和暗衬避免背后齿轮抢字）
	var t_f: Font = _font_display if _font_display != null else font
	UI.glow(ci, Vector2(360.0, 42.0 + top_y), Vector2(340.0, 88.0), Color(0.02, 0.03, 0.06, 0.72))
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, 42.0 + top_y), 420.0, Color(UI.GOLD, 0.62))
	UI.label(ci, Vector2(360.0, 42.0 + top_y), "星轨竞速", 210.0, 24, UI.GOLD, 900)

	# 左上：轮次（大金字） + 撕纸距终点标签（避开左上 BTN_BACK）
	UI.label(ci, Vector2(174.0, 96.0 + top_y), "第 %d/%d 轮" % [round_idx + 1, TOTAL_ROUNDS], 172.0, 26, UI.GOLD, 900)
	var rem_top := maxi(0, int(roundf(TRACK_DIST - float(me["dist"]))))
	var dist_stamp := Rect2(84.0, 114.0 + top_y, 186.0, 42.0)
	_draw_zine_stamp(ci, dist_stamp.get_center(), dist_stamp.size, -0.04, Color(0.95, 0.90, 0.78, 0.98), "距终点 %dm" % rem_top, 20, UI.INK)

	# 右上：领跑名次（羽翼金标） + 加粗实时速度
	var rank_me_top := _live_rank_of(0)
	var lead_badge := Rect2(506.0, 74.0 + top_y, 198.0, 42.0)
	UI.brass(ci, lead_badge, "", 20)
	UI.label(ci, Vector2(lead_badge.get_center().x - 36.0, lead_badge.get_center().y), "领跑" if rank_me_top == 1 else "当前", 68.0, 20, UI.IVORY, 700)
	UI.label(ci, Vector2(lead_badge.get_center().x + 32.0, lead_badge.get_center().y - 1.0), ORDINALS[rank_me_top - 1], 88.0, 26, CardData.COL_GOLD_BRIGHT, 900)

	var spd_val := float(me["speed"])
	var spd_col := CardData.COL_GOLD_BRIGHT if boosting_me else Color(0.96, 0.94, 0.88, 1.0)
	var spd_y := 134.0 + top_y
	# 极简半弧速度表图标
	var ga_c := Vector2(520.0, spd_y + 2.0)
	ci.draw_arc(ga_c, 13.0, PI, TAU, 16, spd_col, 2.2, true)
	var needle_a := lerpf(PI + 0.35, TAU - 0.25, clampf((spd_val - 12.0) / 22.0, 0.0, 1.0))
	ci.draw_line(ga_c, ga_c + Vector2(cos(needle_a), sin(needle_a)) * 11.0, CardData.COL_GOLD_BRIGHT if boosting_me else spd_col, 2.4, true)
	ci.draw_circle(ga_c, 2.6, spd_col)
	var spd_num_txt := "%.1f" % spd_val
	_draw_right_text(ci, t_f, Vector2(640.0, spd_y), spd_num_txt, 26, spd_col)
	_draw_left_text(ci, font, Vector2(646.0, spd_y + 3.0), "m/s", 18, Color(UI.IVORY, 0.92))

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

	# 局内漫画 + 达达撕纸 Zine 标签（固定锚定在安全空区，绝不遮挡玩家坐骑与手牌）
	_draw_zine_tags(ci, shake_off)

	# 6. 底部黑金丝绒手牌台 + 两级手牌上限预警 + 横向 CD 充能条 + 圆形主按钮
	UI.glow(ci, Vector2(360, 1152), Vector2(1690, 680), Color(0.008, 0.012, 0.044, 0.94))

	if hover_hand_i >= ph.size():
		hover_hand_i = -1

	var cards := _get_selected_cards()
	var combo := evaluate_cards(cards)
	var warn_level := 2 if ph.size() >= max_h else (1 if ph.size() == max_h - 1 else 0)
	if warn_level > 0:
		_draw_overflow_warning_ribbon(ci, ph.size(), max_h, warn_level, gate_urgent)
		# 当预警横幅占位时，若玩家正在选牌或悬停，把牌型预览轻浮到横幅上方不盖字
		if not cards.is_empty():
			_draw_compact_combo_strip(ci, cards, combo, float(me.blessing_t) > 0, 766.0)
	else:
		_draw_combo_ribbon(ci, cards, combo, float(me.blessing_t) > 0)

	var play_cd := float(me.get("play_cd", 0.0))
	var play_cd_max := maxf(0.1, float(me.get("play_cd_max", 1.0)))
	var ready_pulse := float(me.get("cd_ready_pulse", 0.0))
	_draw_cd_charge_bar(ci, Rect2(138.0, 902.0, 444.0, 20.0), play_cd, play_cd_max, ready_pulse)

	# 手牌数量角标（未满手在充能条右侧清晰展示 22px；已满/将满在预警横幅右侧放大显示）
	if warn_level == 0:
		var cap_sc := 1.0 + (0.14 * sin((_cap_pulse_t / 0.24) * PI) if (_cap_pulse_t > 0.0 and not reduced_motion) else 0.0)
		var count_pos := Vector2(648.0, 912.0)
		ci.draw_set_transform(count_pos, 0.0, Vector2(cap_sc, cap_sc))
		UI.label(ci, Vector2.ZERO, "%d/%d" % [ph.size(), max_h], 92.0, 22, UI.GOLD, 900)
		ci.draw_set_transform(Vector2.ZERO)

	_draw_hand_row(ci, font, ph, RACE_HAND_Y, hover_pos, true)
	_draw_reselect_circle_btn(ci, BTN_CLEAR_SEL, not cards.is_empty(), BTN_CLEAR_SEL.has_point(hover_pos))
	UI.brass(ci, BTN_EMOTE, "表情", 21, Color(1.16, 1.06, 0.90) if emote_drawer_open else Color.WHITE, 0.80)
	UI.brass(ci, BTN_GUIDE, "引导", 21, Color(1.16, 1.06, 0.90) if guide_open else Color.WHITE, 0.80)
	UI.brass(ci, BTN_HINT, "提示", 21, Color(1.16, 1.06, 0.90) if BTN_HINT.has_point(hover_pos) else (Color(0.68, 0.66, 0.70) if ph.is_empty() else Color.WHITE), 0.80)
	_draw_play_circle_btn(ci, BTN_PLAY, combo.valid, play_cd, play_cd_max, ready_pulse, _cd_deny_pulse, BTN_PLAY.has_point(hover_pos))
	_draw_toasts(ci, font, top_safe_lift)

func _draw_combo_ribbon(ci: CanvasItem, cards: Array, combo: Dictionary, blessed: bool) -> void:
	# 实时道具说明浮条（悬停或选中任意道具牌时始终在牌型带上方清晰展示，不依赖是否成牌型）
	var tip_items: Array[String] = []
	if not racers.is_empty():
		var ph_tip: Array = racers[0]["hand"]
		if hover_hand_i >= 0 and hover_hand_i < ph_tip.size():
			var h_it := str(ph_tip[hover_hand_i].get("item", ""))
			if ITEMS.has(h_it):
				tip_items.append(h_it)
	if tip_items.is_empty():
		for card: Dictionary in cards:
			var c_it := str(card.get("item", ""))
			if ITEMS.has(c_it) and not tip_items.has(c_it):
				tip_items.append(c_it)
	if not tip_items.is_empty():
		var tip_rect := Rect2(74, 803, 572, 36)
		var lead_item: Dictionary = ITEMS[tip_items[0]]
		var rim_c: Color = lead_item["color"]
		TarotRenderer.draw_sleek_pill(ci, tip_rect, Color(0.05, 0.04, 0.03, 0.90), Color(rim_c.r, rim_c.g, rim_c.b, 0.84), 0.96)
		var tip_text := ""
		if tip_items.size() == 1:
			UI.art(ci, lead_item.relic_icon, Rect2(tip_rect.position.x + 12.0, tip_rect.position.y + 5.0, 26.0, 26.0), lead_item.get("tint", Color.WHITE))
			tip_text = "%s · %s" % [str(lead_item["name"]), str(lead_item["short"])]
			UI.label(ci, Vector2(tip_rect.get_center().x + 14.0, tip_rect.get_center().y), tip_text, tip_rect.size.x - 54.0, 17, CardData.COL_GOLD_BRIGHT)
		else:
			var parts: PackedStringArray = PackedStringArray()
			for it_k: String in tip_items:
				var d: Dictionary = ITEMS[it_k]
				parts.append("%s(%s)" % [str(d["name"]), str(d.get("func_tag", d["tag"]))])
			tip_text = "道具叠加 · " + " + ".join(parts)
			UI.label(ci, tip_rect.get_center(), tip_text, tip_rect.size.x - 28.0, 17, CardData.COL_GOLD_BRIGHT)

	UI.art(ci, RULE_RIBBON, Rect2(-51, 814, 822, 86))
	if _drag_play_armed and combo.valid:
		var cd_me := float(racers[0].get("play_cd", 0.0)) if not racers.is_empty() else 0.0
		var drag_msg := "冷却中 %.1fs · 稍候松手出牌" % cd_me if cd_me > 0.01 else ("↑ 松手立即出牌 · %s ×%.1f" % ["顺子" if combo.kind == "straight" else str(combo.name), combo.mult])
		UI.label(ci, Vector2(360, 857), drag_msg, 520, 26, Color(1.0, 0.72, 0.22) if cd_me > 0.01 else CardData.COL_GOLD_BRIGHT, 900)
		return
	if not combo.valid:
		var message := "选择手牌 · 预览牌型" if cards.is_empty() else "未成牌型 · 请重选"
		UI.label(ci, Vector2(360, 857), message, 470, 24, UI.GOLD)
		return
	var icons: Array[String] = []
	for card: Dictionary in cards:
		if ITEMS.has(card.item) and not icons.has(card.item):
			icons.append(card.item)
	var name := "顺子" if combo.kind == "straight" else str(combo.name)
	var base := "基础 +%d" % combo.base_score + (" ↑" if blessed else "")
	var texts := [name, "×%.1f" % combo.mult, base]
	var sizes := [32, 42, 23]
	var icons_w := minf(124, icons.size() * 46)
	var content_w := 588.0 - icons_w
	var left := 66.0
	for i in range(texts.size()):
		var width: float = content_w * [0.295, 0.32, 0.385][i]
		UI.label(ci, Vector2(left + width * 0.5, 857), texts[i], width - 20, sizes[i], UI.GOLD if i < 2 else UI.IVORY, 900 if i < 2 else 700)
		left += width
		if i < 2:
			var x := floorf(left) + 0.5
			ci.draw_line(Vector2(x, 838), Vector2(x, 876), Color(0.72, 0.54, 0.27, 0.45), 1.0)
	var diameter := icons_w / maxi(1, icons.size())
	for i in range(icons.size()):
		var x := left + i * diameter
		var item: Dictionary = ITEMS[icons[i]]
		UI.art(ci, item.relic_icon, Rect2(x, 857 - diameter * 0.5, diameter, diameter), item.get("tint", Color.WHITE))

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
	var any_sel := interactive_sel and not selected_indices.is_empty()
	var sel_ranks: Dictionary = {}
	if any_sel:
		for si: int in selected_indices:
			if si >= 0 and si < n:
				sel_ranks[int(ph[si]["rank"])] = true
	# 严格从左到右按序绘制，保证每张牌左上角点数、法器章与功能签永不被邻牌遮挡
	for i in range(n):
		var is_sel := interactive_sel and selected_indices.has(i)
		var is_hov := (i == hover_hand_i)
		var link_k := 0
		if not is_sel and not sel_ranks.is_empty():
			var rk_i := int(ph[i]["rank"])
			if sel_ranks.has(rk_i):
				link_k = 2
			elif sel_ranks.has(rk_i - 1) or sel_ranks.has(rk_i + 1):
				link_k = 1
		var show_full_footer := (i == n - 1)
		var cr := _animated_card_rect(ph[i], _hand_card_rect(i, n, base_y, true))
		var rot := _animated_card_rot(ph[i])
		var uid_c := int(ph[i].get("uid", -1))
		var show_back := false
		if uid_c > 0 and _hand_anim.has(uid_c):
			var ha: Dictionary = _hand_anim[uid_c]
			if bool(ha.get("back_flip", false)) and float(ha.get("enter_t", 0.0)) > 0.52:
				show_back = true
		var back_tex := TarotRenderer.get_tex("res://assets/race/card_back_race.png") if show_back else null
		if absf(rot) > 0.002:
			var piv := cr.get_center()
			ci.draw_set_transform(piv, rot, Vector2.ONE)
			if back_tex != null:
				ci.draw_texture_rect(back_tex, Rect2(-cr.size * 0.5, cr.size), false, Color.WHITE)
			else:
				_draw_race_card(ci, font, Rect2(-cr.size * 0.5, cr.size), ph[i], is_sel, is_hov, show_full_footer, hover_pos - piv, link_k, any_sel)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			if back_tex != null:
				ci.draw_texture_rect(back_tex, cr, false, Color.WHITE)
			else:
				_draw_race_card(ci, font, cr, ph[i], is_sel, is_hov, show_full_footer, hover_pos, link_k, any_sel)

# ── 高精度塔罗星轨数字牌 / 秘仪油画道具牌 ─────────────────────────────────────
func _draw_race_card(ci: CanvasItem, font: Font, rect: Rect2, card: Dictionary, is_sel: bool, is_hov: bool, show_footer: bool, hover_pos: Vector2, link_kind: int = 0, any_sel: bool = false) -> void:
	var rk := int(card["rank"])
	var it_id := str(card.get("item", ""))
	var is_item := it_id != "" and ITEMS.has(it_id)
	var sc := rect.size.x / 114.0
	var is_dimmed := any_sel and not is_sel and not is_hov
	var card_tint := Color(1.08, 1.06, 1.02, 1.0) if is_sel else (Color(0.62, 0.60, 0.66, 1.0) if is_dimmed else (Color(1.05, 1.04, 1.02, 1.0) if is_hov else Color.WHITE))

	# 1. 立体深投影与选中暖金光晕
	if is_sel:
		UI.glow(ci, rect.get_center(), rect.size * 1.48, Color(1.0, 0.84, 0.30, 0.30))
	var num_base := TarotRenderer.get_tex("res://assets/race/card_num_base.png")
	if num_base == null:
		num_base = TarotRenderer.get_tex("res://assets/ui/frame_spell.png")
	var item_frame := TarotRenderer.get_tex("res://assets/race/card_item_frame.png")
	var sh_rect := Rect2(rect.position + Vector2(2.5, (10.0 if is_sel else 7.0) * sc), rect.size)
	if num_base != null:
		ci.draw_texture_rect(num_base, sh_rect, false, Color(0.0, 0.0, 0.0, 0.68 if is_sel else 0.58))
	else:
		ci.draw_rect(sh_rect, Color(0.0, 0.0, 0.0, 0.55), true)

	if is_item:
		var it_def: Dictionary = ITEMS[it_id]
		var ic: Color = it_def["color"]
		var art_tex := TarotRenderer.get_tex(str(it_def["card_art"]))
		if art_tex != null:
			TarotRenderer.draw_tex_aspect_fill(ci, art_tex, rect.grow(-2.0), card_tint * it_def.get("tint", Color.WHITE), 0.48, 1.02)
		# 左侧深色半透明渐变底衬：压住繁复油画背景，让左栏点数、法器章与功能签一眼可读
		var l_strip := Rect2(rect.position.x + 2.0, rect.position.y + 3.0, 38.0 * sc, rect.size.y - 6.0)
		ci.draw_polygon(
			PackedVector2Array([l_strip.position, Vector2(l_strip.end.x, l_strip.position.y), l_strip.end, Vector2(l_strip.position.x, l_strip.end.y)]),
			PackedColorArray([Color(0.016, 0.048, 0.14, 0.78), Color(0.016, 0.048, 0.14, 0.0), Color(0.016, 0.048, 0.14, 0.0), Color(0.016, 0.048, 0.14, 0.78)])
		)
		if item_frame != null:
			ci.draw_texture_rect(item_frame, rect, false, card_tint)

		# 仅在悬停或选中时开启全息金箔流光，平时保持牌面清爽易读
		if is_hov or is_sel:
			var tilt_i := Vector2(clampf((hover_pos.x - rect.get_center().x) / 64.0, -1.0, 1.0), 0.0) if is_hov else Vector2.ZERO
			TarotRenderer.draw_card_holo_foil(ci, rect, tilt_i, anim_t + float(rk) * 0.37, true, true, 0.72)

		# 展开态/置顶态底部名称：若加载了自带手绘黑丝绒绶带的专属金卡框，直接精准嵌入绶带正中央；否则退回程序丝绒底栏
		if show_footer:
			var foot_col := CardData.COL_GOLD_BRIGHT * card_tint
			foot_col.a = 1.0
			if item_frame != null:
				var rib_y := rect.position.y + rect.size.y * 0.81
				UI.label(ci, Vector2(rect.get_center().x, rib_y), str(it_def["name"]), rect.size.x * 0.55, 12, foot_col)
			else:
				var foot := Rect2(rect.position.x + 3.0, rect.position.y + rect.size.y * 0.66, rect.size.x - 6.0, rect.size.y * 0.32)
				ci.draw_polygon(
					PackedVector2Array([foot.position, Vector2(foot.end.x, foot.position.y), foot.end, Vector2(foot.position.x, foot.end.y)]),
					PackedColorArray([Color(0.04, 0.03, 0.02, 0.0), Color(0.04, 0.03, 0.02, 0.0), Color(0.04, 0.025, 0.015, 0.96), Color(0.04, 0.025, 0.015, 0.96)])
				)
				TarotRenderer.draw_fade_rule(ci, Vector2(rect.get_center().x, rect.end.y - 30.0 * sc), rect.size.x - 20.0, Color(ic.r, ic.g, ic.b, 0.65))
				TarotRenderer.draw_text_fit(ci, font, Vector2(rect.get_center().x, rect.end.y - 15.0 * sc), str(it_def["name"]), rect.size.x - 14.0, clampi(roundi(13.0 * sc), 11, 15), foot_col, 10, 1.0)

	else:
		# 蓝色普通星轨数字牌：专属星轨数字牌基底（card_num_base.png）+ 中央黄铜浑天星盘
		if num_base != null:
			ci.draw_texture_rect(num_base, rect, false, card_tint)
		else:
			TarotRenderer.draw_ornate_panel(ci, rect, Color(0.09, 0.15, 0.24, 0.98) * card_tint, Color(0.04, 0.08, 0.14, 0.99) * card_tint, CardData.COL_BRASS_LIGHT, true)
		var frame_col := CardData.COL_GOLD_BRIGHT if is_sel else (Color(0.42, 0.54, 0.68, 0.55) if is_dimmed else Color(0.58, 0.78, 0.96, 0.72))
		TarotRenderer.draw_brass_frame(ci, rect, 1.6 * sc, frame_col, false)

		var cc := rect.get_center()
		var num_col := Color(UI.GOLD.r * card_tint.r, UI.GOLD.g * card_tint.g, UI.GOLD.b * card_tint.b, 1.0)
		UI.label(ci, cc - Vector2(7 * sc, 0), CardData.rank_label(rk), rect.size.x * 0.64, int(68 * sc), num_col, 900)

		if is_hov or is_sel:
			var tilt_n := Vector2(clampf((hover_pos.x - cc.x) / 64.0, -1.0, 1.0), 0.0) if is_hov else Vector2.ZERO
			TarotRenderer.draw_card_holo_foil(ci, rect, tilt_n, anim_t, rk >= 11, true, 0.78)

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
	var orb_txt_c := (CardData.COL_GOLD_BRIGHT if is_item else Color(0.96, 0.98, 1.0, 1.0)) * (Color(0.74, 0.72, 0.76, 1.0) if is_dimmed else Color.WHITE)
	orb_txt_c.a = 1.0
	TarotRenderer.draw_text_outlined(ci, orb_f, orb_c, CardData.rank_label(rk), rank_fs, orb_txt_c, Color(0.02, 0.01, 0.01, 0.98), 2.1)

	# 3. 秘仪牌左列专属精绘黄铜法器缩略章 + 直白功能短签（叠放时完整露出，一眼看懂作用）
	if is_item:
		var it_def2: Dictionary = ITEMS[it_id]
		var ic2: Color = it_def2["color"]
		var badge_c := orb_c + Vector2(0.0, orb_r * 2.55 + 4.0 * sc)
		var br := clampf(12.5 * sc, 11.0, 14.0)
		ci.draw_circle(badge_c + Vector2(0.0, 1.5), br + 1.0, Color(0.0, 0.0, 0.0, 0.62))
		ci.draw_circle(badge_c, br, Color(0.09, 0.06, 0.035, 0.97))
		var r_tex := TarotRenderer.get_tex(str(it_def2["relic_icon"]))
		if r_tex != null:
			ci.draw_texture_rect(r_tex, Rect2(badge_c - Vector2(br, br), Vector2(br * 2.0, br * 2.0)), false, card_tint * it_def2.get("tint", Color.WHITE))
		ci.draw_arc(badge_c, br, 0.0, TAU, 20, ic2 * (0.72 if is_dimmed else 1.0), 1.8)
		if state == SubState.MOUNT_PICK:
			# 左侧露出带专属竖排双字秘仪金签（叠放时 100% 完整露出，绝无横字裁切）
			var vparts := str(it_def2.get("vtag", it_def2["tag"])).split("\n")
			var v_fs := clampi(roundi(15.0 * sc), 12, 16)
			var step := v_fs + 4
			var top := badge_c.y + br + 6.0 * sc
			var label_center := Vector2(badge_c.x, top + step * vparts.size() * 0.5)
			UI.glow(ci, label_center, Vector2(44, 86) * sc, Color(0.016, 0.048, 0.14, 0.96))
			for vi in range(vparts.size()):
				UI.label(ci, Vector2(badge_c.x, top + (vi + 0.5) * step), vparts[vi], 19, v_fs)
		else:
			# 高对比功能胶囊（加速 / 锁第1 / 群雷 / 护盾 / 抽2牌 / +35%）
			var ftag := str(it_def2.get("func_tag", it_def2["tag"]))
			var pill_w := clampf(38.0 * sc, 34.0, 44.0)
			var pill_h := clampf(19.0 * sc, 17.0, 21.0)
			var pill_x := maxf(rect.position.x + 3.0 * sc, badge_c.x - pill_w * 0.44)
			var f_pill := Rect2(pill_x, badge_c.y + br + 4.0 * sc, pill_w, pill_h)
			TarotRenderer.draw_sleek_pill(ci, f_pill, Color(0.05, 0.04, 0.03, 0.94), Color(ic2.r, ic2.g, ic2.b, 0.88 if not is_dimmed else 0.48), 0.96)
			var ftag_col := Color(1.0, 0.97, 0.90, 1.0) if not is_dimmed else Color(0.72, 0.70, 0.74, 1.0)
			TarotRenderer.draw_text_fit(ci, font, f_pill.get_center(), ftag, pill_w - 6.0, clampi(roundi(11.5 * sc), 10, 13), ftag_col, 9, 1.0)

	# 4. 选中态八角切角双线哥特亮金符文框 + 顶部绯金 ✓ 勾选徽章
	if is_sel:
		var pulse_g := 0.78 + 0.22 * sin(anim_t * 5.5)
		var g_col := Color(1.0, 0.90, 0.48, pulse_g)
		var ch_sz := 9.0 * sc
		_draw_chamfer_frame(ci, rect.grow(1.4), ch_sz + 1.0, Color(1.0, 0.84, 0.32, 0.42 * pulse_g), 4.4)
		_draw_chamfer_frame(ci, rect, ch_sz, g_col, 2.2)
		# 顶部居中绯红鎏金勾选徽章（✓），选中状态零歧义
		var chk_c := Vector2(rect.get_center().x, rect.position.y + 1.5 * sc)
		var chk_r := clampf(10.5 * sc, 9.0, 12.0)
		ci.draw_circle(chk_c + Vector2(0.0, 1.5), chk_r + 1.0, Color(0.0, 0.0, 0.0, 0.60))
		ci.draw_circle(chk_c, chk_r, Color(0.62, 0.14, 0.12, 0.98))
		ci.draw_arc(chk_c, chk_r, 0.0, TAU, 20, Color(1.0, 0.90, 0.48, 0.98), 1.8)
		ci.draw_polyline(
			PackedVector2Array([
				chk_c + Vector2(-4.4 * sc, 0.2 * sc),
				chk_c + Vector2(-1.1 * sc, 3.6 * sc),
				chk_c + Vector2(4.8 * sc, -3.4 * sc),
			]),
			Color(1.0, 0.96, 0.82, 1.0),
			2.2 * sc,
			true
		)
		var bot_mid := Vector2(rect.get_center().x, rect.end.y)
		TarotRenderer.draw_diamond(ci, bot_mid, 3.2 * sc, Color(g_col.r, g_col.g, g_col.b, 0.82))
	elif link_kind > 0:
		# 同点凑对/三张/炸弹（亮金星钻）或相邻 ±1 凑顺子（冰蓝星钻），极速扫牌零思考成本
		var lp := 0.60 + 0.40 * sin(anim_t * 6.0 + float(rk))
		var l_col := Color(1.0, 0.88, 0.42, lp) if link_kind >= 2 else Color(0.56, 0.88, 1.0, lp * 0.90)
		ci.draw_line(rect.position + Vector2(6.0, 1.0), Vector2(rect.end.x - 6.0, rect.position.y + 1.0), Color(l_col.r, l_col.g, l_col.b, lp * 0.78), 2.2)
		TarotRenderer.draw_diamond(ci, Vector2(rect.get_center().x, rect.position.y), (4.2 if link_kind >= 2 else 3.4) * sc, l_col)

# ── 赛道骑手与罗盘进度尺高规格渲染 ────────────────────────────────────────────
func _draw_racer_on_track(ci: CanvasItem, font: Font, r: Dictionary, pos: Vector2, rank_i: int, _rel_m: float) -> void:
	var is_me := bool(r["is_player"])
	var m_idx := int(r["mount_idx"])
	var m_def: Dictionary = MOUNTS[m_idx]
	var boosting := float(r["boost_t"]) > 0.0 or float(r["elixir_t"]) > 0.0
	var slowed := float(r["slow_t"]) > 0.0
	var b_surge := float(r.get("boost_surge", 0.0))
	var shielded := int(r["shield"]) > 0
	var blessed := float(r["blessing_t"]) > 0.0
	# 4. 三大座驾专属物理步态/振翅动态（按实际速度推进 gait_phase + 压弯倾角 + 腾空投影分离 + 冲刺拉伸）
	var gp := float(r.get("gait_phase", anim_t * 6.0))
	var sway_ang := anim_t * 2.1 + float(r["sway_phase"])
	var sway_amp := 6.5 if boosting else 3.8
	var sway_x := sin(sway_ang) * sway_amp
	var sway_vel := cos(sway_ang) * sway_amp * 2.1
	var bank_rot := clampf(sway_vel * 0.0085, -0.14, 0.14)
	var hit_x := sin(anim_t * 62.0) * 5.5 * clampf(float(r["hit_shake"]) / 0.48, 0.0, 1.0) if float(r["hit_shake"]) > 0.0 else 0.0
	var scale_x := 1.0
	var scale_y := 1.0
	var alt_lift := 0.0
	var stride_y := 0.0
	var body_rot := bank_rot
	if m_idx == 0:
		# 天穹龙鹰：非对称有力振翅（缓提翼 + 迅猛下扑推升）+ 翼展呼应
		var beat := sin(gp) + 0.34 * sin(gp * 2.0 - 0.65)
		var beat_n := clampf(beat * 0.5 + 0.5, 0.0, 1.0)
		scale_x = 1.0 + beat * (0.145 if boosting else 0.10)
		scale_y = 1.0 - beat * (0.065 if boosting else 0.045)
		alt_lift = beat_n * (12.0 if boosting else 8.5)
		stride_y = -alt_lift
		body_rot = bank_rot + cos(gp) * 0.032
	elif m_idx == 1:
		# 星界幻鹿：优雅高弧跃步（腾空身躯拉长，落地轻微蓄力压缩）
		var leap_raw := absf(sin(gp * 0.5))
		var leap_arc := pow(leap_raw, 0.72)
		scale_y = 0.91 + leap_arc * (0.19 if boosting else 0.15)
		scale_x = 1.06 - leap_arc * (0.11 if boosting else 0.085)
		alt_lift = leap_arc * (15.0 if boosting else 11.0)
		stride_y = -alt_lift
		body_rot = bank_rot + sin(gp) * 0.055
	else:
		# 灰烬霜狼：贴地掠食四拍疾奔（高频前扑拉伸 + 交替肩部滚转）
		var stride := sin(gp)
		scale_y = 1.0 + stride * (0.13 if boosting else 0.095)
		scale_x = 1.0 - stride * (0.085 if boosting else 0.06)
		alt_lift = maxf(0.0, stride) * (6.5 if boosting else 4.5)
		stride_y = -alt_lift + stride * -3.5
		body_rot = bank_rot + cos(gp * 0.5) * (0.105 if boosting else 0.072)
	# 冲刺爆发前向拉伸（Jet Stretch）+ 持续前压位移 + 安全横向夹持避免大坐骑裁切
	scale_y += b_surge * 0.14
	scale_x -= b_surge * 0.065
	var c_pos := pos + Vector2(sway_x + hit_x, stride_y + float(r["surge_y"]) - b_surge * 20.0)
	c_pos.x = clampf(c_pos.x, 128.0 if is_me else 112.0, VIEW_W - (112.0 if is_me else 96.0))
	# 长条纵向柔和光轨尾迹 + 加速羽翼双光带（表达开阔星空里的纵深与极速！）
	var flame := Color("f0cf7b") if (m_idx == 0 or is_me or boosting) else (Color("67ccf4") if m_idx == 1 else Color("b4c2d8"))
	if slowed:
		flame = Color("c0354a")
	elif shielded:
		flame = SHIELD_TINT
	elif blessed:
		flame = PLATE_GOLD
	var trail_len := (235.0 if is_me else 190.0) + 120.0 * b_surge
	var trail_w := (64.0 if is_me else 48.0) + 22.0 * b_surge
	var trail_top := c_pos + Vector2(0.0, 26.0)
	var trail_bot := Vector2(c_pos.x, minf(840.0, c_pos.y + trail_len))
	if trail_bot.y > trail_top.y + 8.0:
		var t_a := (0.40 if boosting or slowed else 0.26)
		ci.draw_polygon(
			PackedVector2Array([
				trail_top + Vector2(-trail_w * 0.55, 0.0),
				trail_top + Vector2(trail_w * 0.55, 0.0),
				trail_bot + Vector2(trail_w * 0.14, 0.0),
				trail_bot + Vector2(-trail_w * 0.14, 0.0),
			]),
			PackedColorArray([
				Color(flame.r, flame.g, flame.b, t_a),
				Color(flame.r, flame.g, flame.b, t_a),
				Color(flame.r, flame.g, flame.b, 0.0),
				Color(flame.r, flame.g, flame.b, 0.0),
			])
		)
		# 核心白金高光光束 + 加速时两侧羽翼流光带
		ci.draw_line(trail_top, trail_bot, Color(1.0, 0.96, 0.84, t_a * 0.72), 6.0 if boosting else 3.6)
		if boosting or is_me:
			for ws_side: float in [-1.0, 1.0]:
				var wx0 := c_pos.x + ws_side * (56.0 if is_me else 42.0)
				var wy0 := c_pos.y + 18.0
				var wy1 := minf(838.0, wy0 + (165.0 + 75.0 * b_surge))
				ci.draw_line(Vector2(wx0, wy0), Vector2(wx0 + ws_side * 12.0, wy1), Color(flame.r, flame.g, flame.b, t_a * 0.65), 3.2 if boosting else 1.8)
	var plume := Vector2(126, 240 + 82 * b_surge) if boosting else Vector2(98, 178)
	UI.glow(ci, c_pos + Vector2(0, plume.y * 0.30), plume, Color(flame, 0.34 if boosting or slowed else 0.20))
	var sprite_tint := Color(0.76, 0.84, 1.0, 1.0) if slowed else (Color(1.16, 1.11, 1.0, 1.0) if boosting else Color.WHITE)
	var fly_tex := TarotRenderer.get_tex(str(m_def.get("fly_sprite", "")))
	if fly_tex != null:
		# 坐骑尺寸放大：玩家 170×255 -> 210×315，AI 150×225 -> 180×270
		var spr_w := (210.0 if is_me else 180.0) * scale_x
		var spr_h := (315.0 if is_me else 270.0) * scale_y
		# 冲刺态金色残影（Afterimage Ghosting，带同步倾角）
		var aft: Array = r.get("afterimages", [])
		for af: Dictionary in aft:
			var au := clampf(float(af["t"]) / maxf(0.01, float(af["max_t"])), 0.0, 1.0)
			var ap: Vector2 = af["pos"]
			ap.x = clampf(ap.x, 112.0, VIEW_W - 96.0)
			ci.draw_set_transform(ap, body_rot * 0.6, Vector2.ONE)
			ci.draw_texture_rect(fly_tex, Rect2(-spr_w * 0.5, -spr_h * 0.52, spr_w, spr_h), false, Color(1.0, 0.88, 0.48, au * 0.34))
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 增强底部动态投影分离
		var sh_sc := clampf(1.0 - alt_lift * 0.012, 0.80, 1.02)
		var sh_pos := c_pos + Vector2(8.0 + alt_lift * 0.85, 18.0 + alt_lift * 1.45)
		ci.draw_set_transform(sh_pos, body_rot, Vector2(sh_sc, sh_sc))
		ci.draw_texture_rect(fly_tex, Rect2(-spr_w * 0.5, -spr_h * 0.52, spr_w, spr_h), false, Color(0.0, 0.0, 0.0, clampf(0.54 - alt_lift * 0.012, 0.28, 0.54)))
		# 坐骑本体（带倾角、步态缩放与冲刺拉伸）
		ci.draw_set_transform(c_pos, body_rot, Vector2.ONE)
		ci.draw_texture_rect(fly_tex, Rect2(-spr_w * 0.5, -spr_h * 0.52, spr_w, spr_h), false, sprite_tint)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if shielded or blessed:
		var icon: String = ITEMS["aegis" if shielded else "star_blessing"].relic_icon
		UI.art(ci, icon, Rect2(c_pos + Vector2(28, 42), Vector2(32, 32)), SHIELD_ART_TINT if shielded else Color.WHITE)
	var top_off := 118.0 if is_me else 102.0
	var avatar := Vector2(c_pos.x, minf(762.0, c_pos.y + (98.0 if is_me else 84.0)))
	if not is_me:
		UI.art(ci, r.art, Rect2(avatar - Vector2(25, 25), Vector2(50, 50)))
		UI.label(ci, avatar + Vector2(0, 30), ORDINALS[rank_i - 1], 80, 20, UI.IVORY)
	else:
		# 玩家脚下精简徽章，保留放大坐骑羽尾完整视觉
		UI.art(ci, r.art, Rect2(avatar - Vector2(24, 24), Vector2(48, 48)))
		UI.label(ci, avatar + Vector2(0, 29), ORDINALS[rank_i - 1], 84, 22, UI.GOLD, 900)
	if slowed:
		UI.label(ci, c_pos - Vector2(0, top_off), "封 · 减速", 102, 16, CardData.COL_WAX_LIGHT)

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
	var pill := Rect2(pos.x - 42.0, pos.y + 22.0, 84.0, 25.0)
	TarotRenderer.draw_sleek_pill(ci, pill, Color(0.05, 0.04, 0.035, 0.94), r["accent"], 0.96)
	var f_b := _font_ui if _font_ui != null else font
	var tw := f_b.get_string_size(m_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var org := (pill.get_center() + Vector2(-tw * 0.5, 15.0 * 0.36)).round()
	ci.draw_string(f_b, org + Vector2(0.0, 1.0), m_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.0, 0.0, 0.0, 0.85))
	ci.draw_string(f_b, org, m_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.96, 0.88, 1.0))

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
	var ball_c := Vector2(46.0, 208.0 + top_safe_lift)
	var comp_tex := TarotRenderer.get_tex("res://assets/relics/compass.png")
	if comp_tex != null:
		ci.draw_texture_rect(comp_tex, Rect2(ball_c - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false, Color(0.92, 0.88, 0.80, 0.92))
	ci.draw_circle(ball_c, 21.0, Color(0.06, 0.05, 0.04, 0.90))
	ci.draw_arc(ball_c, 21.0, 0.0, TAU, 24, CardData.COL_GOLD_BRIGHT if rank_me == 1 else CardData.COL_STORM, 2.2)
	TarotRenderer.draw_text_outlined(ci, font, ball_c + Vector2(-5.0, 0.0), str(rank_me), 22, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.01, 0.98), 2.2)
	TarotRenderer.draw_text_outlined(ci, font, ball_c + Vector2(12.0, 4.0), "/4", 13, CardData.COL_IVORY_LIGHT, Color(0.03, 0.02, 0.01, 0.98), 1.4)

	var y_top := ball_c.y + 52.0
	var y_bot := 748.0
	ci.draw_line(Vector2(46.0, y_top), Vector2(46.0, y_bot), Color(0.04, 0.03, 0.025, 0.92), 11.0)
	ci.draw_line(Vector2(46.0, y_top), Vector2(46.0, y_bot), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.62), 2.6)

	var prog := clampf(float(me["dist"]) / TRACK_DIST, 0.0, 1.0)
	var cur_y := lerpf(y_bot, y_top, prog)
	ci.draw_line(Vector2(46.0, y_bot), Vector2(46.0, cur_y), CardData.COL_GOLD_BRIGHT, 4.8)

	# 3 处星门补牌节点（微缩卡背 / 已过门实心金印）
	var back_tex := TarotRenderer.get_tex("res://assets/race/card_back_race.png")
	if back_tex == null:
		back_tex = TarotRenderer.get_tex("res://assets/ui/card_back.png")
	for cp_i in range(CHECKPOINTS.size()):
		var cy := lerpf(y_bot, y_top, CHECKPOINTS[cp_i] / TRACK_DIST)
		var passed := float(me["dist"]) >= CHECKPOINTS[cp_i]
		if passed:
			var pc := Vector2(46.0, cy)
			ci.draw_circle(pc, 11.0, Color(0.10, 0.08, 0.055, 0.98))
			ci.draw_arc(pc, 11.0, 0.0, TAU, 18, CardData.COL_GOLD_BRIGHT, 1.8)
			TarotRenderer.draw_text_outlined(ci, font, pc, "✓", 12, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.4)
		else:
			var card_r := Rect2(33.0, cy - 19.5, 26.0, 39.0)
			ci.draw_rect(Rect2(card_r.position + Vector2(0, 2), card_r.size), Color(0, 0, 0, 0.55), true)
			if back_tex != null:
				ci.draw_texture_rect(back_tex, card_r, false, Color(1.08, 1.04, 0.98, 1.0))
			else:
				ci.draw_rect(card_r, Color(0.14, 0.24, 0.34, 0.96), true)
			ci.draw_rect(card_r, CardData.COL_GOLD_BRIGHT, false, 1.4)
			TarotRenderer.draw_text_outlined(ci, font, card_r.get_center(), "+3", 12, CardData.COL_GOLD_BRIGHT, Color(0.02, 0.01, 0.01, 0.98), 1.6)

	ci.draw_circle(Vector2(46.0, cur_y), 9.5, CardData.COL_GOLD_BRIGHT)
	ci.draw_arc(Vector2(46.0, cur_y), 9.5, 0.0, TAU, 18, Color(0.08, 0.04, 0.02, 0.96), 2.0)
	# 剩余距离文字放大：13px -> 18px
	var rem_m := maxi(0, int(roundf(TRACK_DIST - float(me["dist"]))))
	var m_pill := Rect2(6.0, y_top - 32.0, 82.0, 28.0)
	TarotRenderer.draw_sleek_pill(ci, m_pill, Color(0.08, 0.065, 0.05, 0.96), CardData.COL_GOLD_FX, 1.0)
	UI.label(ci, m_pill.get_center(), "%dm" % rem_m, 74.0, 18, CardData.COL_GOLD_BRIGHT, 900)

func _draw_side_helper_buttons(ci: CanvasItem, font: Font, hover_pos: Vector2) -> void:
	_draw_icon_medallion_btn(ci, font, BTN_EMOTE, "emote", emote_drawer_open, BTN_EMOTE.has_point(hover_pos))
	_draw_icon_medallion_btn(ci, font, BTN_GUIDE, "book", guide_open, BTN_GUIDE.has_point(hover_pos))

func _draw_icon_medallion_btn(ci: CanvasItem, font: Font, rect: Rect2, kind: String, active: bool, hovered: bool) -> void:
	var c := rect.get_center()
	var press_v := float(_btn_pulse.get(kind, 0.0))
	var press_sc := 1.0 - sin(press_v * PI) * 0.14
	var rad := minf(rect.size.x, rect.size.y) * 0.48 * press_sc
	var is_dim := ((kind == "reset" or kind == "hint") and not active)
	var tint := Color(0.59, 0.59, 0.62) if is_dim else Color.WHITE
	UI.art(ci, UI.MEDAL, Rect2(c - Vector2.ONE * rad, Vector2.ONE * rad * 2.0), tint)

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

	var caption: String = {"emote":"表情", "book":"引导", "hint":"提示", "reset":"清空"}[kind]
	UI.label(ci, c + Vector2(0, 45), caption, 67, 17, UI.GOLD)

func _draw_icon_hourglass(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var w := r * 0.78
	ci.draw_line(c + Vector2(-w, -r), c + Vector2(w, -r), col, 1.8)
	ci.draw_line(c + Vector2(-w, r), c + Vector2(w, r), col, 1.8)
	ci.draw_line(c + Vector2(-w * 0.85, -r), c + Vector2(w * 0.85, r), col, 1.5)
	ci.draw_line(c + Vector2(w * 0.85, -r), c + Vector2(-w * 0.85, r), col, 1.5)
	ci.draw_polygon(PackedVector2Array([c + Vector2(-w * 0.55, r - 1.0), c + Vector2(w * 0.55, r - 1.0), c + Vector2(0.0, r * 0.25)]), PackedColorArray([col, col, col]))



func _draw_toasts(ci: CanvasItem, font: Font, top_safe_lift: float) -> void:
	# 轻量提示胶囊紧贴顶部安全空区，避免遮挡中央坐骑与 Zine 标签
	var base_y := (204.0 if state == SubState.MOUNT_PICK else 166.0) + top_safe_lift
	for ti in range(fx_toasts.size()):
		var t_item: Dictionary = fx_toasts[ti]
		var a := clampf(float(t_item["t"]) / 0.35, 0.0, 1.0)
		var r := Rect2(VIEW_W * 0.5 - 150.0, base_y + float(ti) * 30.0, 300.0, 26.0)
		var col: Color = (t_item["col"] as Color).lerp(CardData.COL_UI_TEXT, 0.62)
		TarotRenderer.draw_sleek_pill(ci, r, Color(0.06, 0.048, 0.038, 0.86 * a), Color(col.r, col.g, col.b, 0.85 * a), 0.96)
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
	_draw_sanctum_backdrop(ci, vfx_node, 0.22)
	var top := top_safe_lift
	var standings := _sorted_standings()
	var my_rank := standings.find(0) + 1
	var my_delta := int(racers[0].get("rank_delta", 0))

	UI.art(ci, UI.STRIP, Rect2(86, 92 + top, 548, 114))
	UI.label(ci, Vector2(360, 148 + top), "第 %d 轮完赛 · 第 %d 名" % [round_idx + 1, my_rank], 446, 40, UI.INK, 900)
	var ribbon := Rect2(79, 218 + top * 0.6, 562, 72)
	UI.art(ci, RULE_RIBBON, ribbon)
	UI.label(ci, ribbon.get_center(), "积分制 5 / 3 / 2 / 1 · 准备下轮择骑", 420, 21, UI.GOLD)

	var tablet := _draw_animated_standings_tablet(ci, font, standings, 356.0 + top * 0.3, false)
	_draw_result_top_stamps(ci, tablet, my_rank, my_delta, false)
	_draw_crimson_wax_btn(ci, BTN_NEXT_ROUND, "进入第 %d 轮 · 择骑备战" % (round_idx + 2), 25)

func _draw_final_result(ci: CanvasItem, font: Font, _hover_pos: Vector2, vfx_node: RefCounted, top_safe_lift: float) -> void:
	_draw_sanctum_backdrop(ci, vfx_node, 0.22)
	var top := top_safe_lift
	var standings := _sorted_standings()
	var my_final_rank := standings.find(0) + 1
	var my_delta := int(racers[0].get("rank_delta", 0))
	var me: Dictionary = racers[0]

	var wins := 0
	for rk in (me["round_ranks"] as Array):
		if int(rk) == 1:
			wins += 1
	var comment := "三战全胜 · 统御星轨" if wins == 3 else ("运筹帷幄 · 田忌奇谋" if my_final_rank == 1 else ("三战一胜 · 逆天改命" if wins >= 1 else "蓄力再战 · 静候翻盘"))

	# 顶部标题与「终局裁定 / 第 N 名」（对齐 25_race_result_rank_anim_v2.png）
	UI.label(ci, Vector2(360, 48 + top), "星轨竞速 · FINAL SETTLEMENT", 460, 17, Color(UI.IVORY, 0.88), 700)
	UI.art(ci, UI.STRIP, Rect2(86, 76 + top, 548, 122))
	UI.seal(ci, Vector2(146, 137 + top), 82)
	UI.label(ci, Vector2(374, 137 + top), "终局裁定", 368, 52, UI.INK, 900)
	UI.label(ci, Vector2(360, 242 + top * 0.7), "第 %d 名" % my_final_rank, 360, 56, CardData.COL_GOLD_BRIGHT, 900)
	var total := int(me.total_time)
	var sub_r := Rect2(92, 286 + top * 0.5, 536, 46)
	UI.art(ci, RULE_RIBBON, sub_r)
	UI.label(ci, sub_r.get_center(), "%s · 总耗时 %02d:%02d" % [comment, total / 60, total % 60], 438, 20, UI.GOLD)

	var tablet := _draw_animated_standings_tablet(ci, font, standings, 344.0 + top * 0.25, true)
	_draw_result_top_stamps(ci, tablet, my_final_rank, my_delta, true)

	# 名次引向对应宝匣提示线
	if not reduced_motion and state_enter_t >= 0.90 and state_enter_t < 1.38:
		var my_slot_f := maxi(0, my_final_rank - 1)
		var row_y := tablet.position.y + 114.0 + float(my_slot_f) * 68.0
		var target_c := _final_chest_rect(my_slot_f, true, top).get_center() - Vector2(0.0, 96.0)
		var lu := clampf((state_enter_t - 0.90) / 0.42, 0.0, 1.0)
		var mid_p := Vector2(640.0, 762.0)
		var tip_p := Vector2(620.0, row_y + 20.0).lerp(mid_p, lu).lerp(mid_p.lerp(target_c, lu), lu)
		ci.draw_line(Vector2(620.0, row_y + 20.0), tip_p, Color(CardData.COL_GOLD_BRIGHT, 0.85 * (1.0 - maxf(0.0, lu - 0.6) / 0.4)), 2.4, true)
	if _wrong_chest_hint_t > 0.0:
		var my_slot_h := maxi(0, my_final_rank - 1)
		var dst_h := _final_chest_rect(my_slot_h, true, top).get_center()
		var wa := clampf(_wrong_chest_hint_t / 0.45, 0.0, 1.0)
		ci.draw_line(_wrong_chest_from, dst_h, Color(CardData.COL_GOLD_BRIGHT, wa * 0.88), 2.6, true)
		ci.draw_arc(dst_h, 48.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, wa), 2.4, true)

	for slot in range(4):
		var active := slot == my_final_rank - 1
		_draw_niche(ci, _final_chest_rect(slot, active, top), slot, active)

	for pt: Dictionary in fx_particles:
		var pp: Vector2 = pt["pos"]
		var u := clampf(float(pt["t"]) / maxf(0.01, float(pt["max_t"])), 0.0, 1.0)
		var pc: Color = pt["col"]
		var pk := str(pt.get("kind", "spark"))
		if pk == "coin":
			var twinkle := 0.72 + 0.28 * sin(anim_t * 24.0 + pp.x)
			ci.draw_circle(pp, float(pt["r"]) * 1.45, Color(pc.r, pc.g, pc.b, u * 0.28))
			ci.draw_circle(pp, float(pt["r"]) * (0.65 + 0.35 * u), Color(pc.r, pc.g, pc.b, u * twinkle))
		else:
			ci.draw_circle(pp, float(pt["r"]) * (0.5 + 0.5 * u), Color(pc.r, pc.g, pc.b, u * 0.92))
	var final_b_start := maxi(0, fx_bursts.size() - 2)
	for bi in range(final_b_start, fx_bursts.size()):
		var br: Dictionary = fx_bursts[bi]
		var bp: Vector2 = br["pos"]
		if bp.y < 720.0:
			continue
		var u := 1.0 - clampf(float(br["t"]) / maxf(0.01, float(br["max_t"])), 0.0, 1.0)
		var col: Color = br["col"]
		ci.draw_arc(bp, lerpf(float(br["r0"]), float(br["r1"]), u), 0.0, TAU, 36, Color(col.r, col.g, col.b, (1.0 - u) * 0.94), 3.6)

	# 底部「再来一局」（绯红蜡封撕纸主按钮）与「返回密室」（暗曜石黄铜匾）
	_draw_crimson_wax_btn(ci, BTN_FINAL_AGAIN, "再来一局", 34)
	UI.brass(ci, BTN_FINAL_HUB, "返回密室", 30, Color(0.95, 0.92, 0.88), 0.82)

func _draw_crimson_wax_btn(ci: CanvasItem, box: Rect2, content: String, size: int) -> void:
	var tex_rib := TarotRenderer.get_tex(ZINE_OVERFLOW)
	var paper := box.grow_individual(-26.0, 4.0, 8.0, 4.0)
	UI.glow(ci, paper.get_center() + Vector2(0.0, 6.0), Vector2(paper.size.x * 1.12, paper.size.y * 1.35), Color(0.0, 0.0, 0.0, 0.45))
	if tex_rib != null:
		ci.draw_texture_rect(tex_rib, paper, false, Color(1.06, 0.98, 0.96, 1.0))
	else:
		UI.art(ci, UI.PAPER, paper, Color("c4282b"))
	UI.seal(ci, Vector2(box.position.x + 36.0, box.get_center().y + 2.0), minf(box.size.y * 0.94, 88.0))
	var text_box := Rect2(box.position.x + 86.0, box.position.y, box.size.x - 102.0, box.size.y)
	UI.label(ci, text_box.get_center(), content, text_box.size.x, size, Color("fff3de"), 900)

func _draw_animated_standings_tablet(ci: CanvasItem, font: Font, standings: Array[int], top_y: float, is_final: bool) -> Rect2:
	var texture := TarotRenderer.get_tex(STANDINGS)
	var tablet_h := 412.0 if is_final else 452.0
	if texture != null and not is_final:
		tablet_h = maxf(446.0, roundf(652.0 * texture.get_height() / texture.get_width()) + 44.0)
	var tablet := Rect2(34.0, top_y, 652.0, tablet_h)
	ci.draw_rect(Rect2(tablet.position + Vector2(0.0, 8.0), tablet.size), Color(0.0, 0.0, 0.0, 0.56), true)
	if texture != null:
		ci.draw_texture_rect(texture, tablet, false)
	else:
		TarotRenderer.draw_ornate_panel(ci, tablet, Color(0.11, 0.12, 0.15, 0.97), Color(0.06, 0.07, 0.09, 0.99), UI.GOLD, true)

	# 表头（放大至 24px）
	var header_y := tablet.position.y + 52.0
	var cols_x := [100.0, 240.0, 396.0, 520.0]
	var headers := ["名次", "竞速者", "I · II · III", "总分"]
	for hi in range(headers.size()):
		UI.label(ci, Vector2(cols_x[hi], header_y), headers[hi], 148.0 if hi == 1 else 108.0, 24, UI.GOLD, 900)
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, header_y + 24.0), 592.0, Color(UI.GOLD, 0.65))

	# 0-900ms 三段式时序：0-250 滚动加分+得分小戳 -> 250-650 TRANS_BACK 换位滑移 -> 650-900 盖章变化戳
	var t_anim := 0.95 if reduced_motion else state_enter_t
	var score_u := clampf(t_anim / 0.25, 0.0, 1.0)
	var swap_raw := clampf((t_anim - 0.25) / 0.40, 0.0, 1.0)
	var swap_ease := _ease_out_back(swap_raw)
	var row_step := 74.0 if not is_final else 68.0
	var row_h := row_step - 8.0
	var base_row_y := header_y + 62.0

	# 绘制顺序：上升行与玩家行最后画，保证滑移穿越时压在上方更清晰！
	var draw_idx: Array[int] = standings.duplicate()
	draw_idx.sort_custom(func(a: int, b: int) -> bool:
		var pa := 100 if bool(racers[a]["is_player"]) else int(racers[a].get("rank_delta", 0))
		var pb := 100 if bool(racers[b]["is_player"]) else int(racers[b].get("rank_delta", 0))
		return pa < pb
	)

	var disp_f: Font = _font_display if _font_display != null else font
	for r_i: int in draw_idx:
		var r: Dictionary = racers[r_i]
		var prev_rk := clampi(int(r.get("prev_rank", standings.find(r_i) + 1)), 1, 4)
		var new_rk := standings.find(r_i) + 1
		var delta := prev_rk - new_rk
		var is_me := bool(r["is_player"])
		var y_from := base_row_y + float(prev_rk - 1) * row_step
		var y_to := base_row_y + float(new_rk - 1) * row_step
		var row_y := lerpf(y_from, y_to, swap_ease)
		var row_r := Rect2(56.0, row_y - row_h * 0.5, 608.0, row_h)

		# 上升行滑移期间尾随淡金光迹
		if delta > 0 and swap_raw > 0.01 and swap_raw < 0.99:
			var trail_y0 := minf(y_from, row_y)
			var trail_y1 := maxf(y_from, row_y)
			ci.draw_rect(Rect2(58.0, trail_y0, 604.0, maxf(4.0, trail_y1 - trail_y0)), Color(1.0, 0.84, 0.36, 0.16 * (1.0 - swap_raw)), true)

		# 行底色与边框（玩家行高亮发光金边，区分 2/3/4 名色调）
		var bg_col := Color(0.24, 0.18, 0.08, 0.82) if is_me else (Color(0.14, 0.17, 0.22, 0.72) if new_rk == 2 else (Color(0.18, 0.12, 0.08, 0.70) if new_rk == 3 else Color(0.08, 0.09, 0.11, 0.66)))
		var rim_col := CardData.COL_GOLD_BRIGHT if is_me else Color(UI.GOLD.r, UI.GOLD.g, UI.GOLD.b, 0.36)
		if is_me:
			UI.glow(ci, row_r.get_center(), Vector2(row_r.size.x + 36.0, row_r.size.y + 42.0), Color(1.0, 0.80, 0.28, 0.24))
		ci.draw_rect(row_r, bg_col, true)
		ci.draw_rect(row_r, rim_col, false, 2.4 if is_me else 1.2)

		# 名次（大字号 36px）
		var rk_show := new_rk if swap_raw >= 0.5 else prev_rk
		var rk_col := CardData.COL_GOLD_BRIGHT if (rk_show == 1 or is_me) else UI.IVORY
		UI.label(ci, Vector2(cols_x[0], row_y), str(rk_show), 64.0, 36, rk_col, 900)

		# 选手头像与名字（放大至 25px）
		UI.art(ci, str(r["art"]), Rect2(138.0, row_y - 23.0, 46.0, 46.0))
		var nm_txt := "你 · %s" % str(MOUNTS[maxi(0, int(r["mount_idx"]))]["name"]) if is_me else str(r["name"])
		if is_me:
			var you_pill := Rect2(190.0, row_y - 16.0, 38.0, 32.0)
			ci.draw_rect(you_pill, Color(0.92, 0.72, 0.28, 0.96), true)
			UI.label(ci, you_pill.get_center(), "你", 34.0, 21, UI.INK, 900)
			_draw_left_text(ci, disp_f, Vector2(236.0, row_y), str(MOUNTS[maxi(0, int(r["mount_idx"]))]["name"]), 25, CardData.COL_GOLD_BRIGHT)
		else:
			_draw_left_text(ci, disp_f, Vector2(194.0, row_y), nm_txt, 25, UI.IVORY)

		# 三轮得分序列（未进行轮次使用短横线 —，如 2 · 5 · —）
		var p_parts: PackedStringArray = PackedStringArray()
		for rd in range(TOTAL_ROUNDS):
			p_parts.append(str(int((r["round_pts"] as Array)[rd])) if rd <= round_idx else "—")
		UI.label(ci, Vector2(cols_x[2], row_y), " · ".join(p_parts), 132.0, 24, UI.IVORY, 700)

		# 总分数字滚动累加（放大至 38px）
		var delta_pt := int((r["round_pts"] as Array)[round_idx])
		var final_pts := int(r["total_pts"])
		var prev_pts := maxi(0, final_pts - delta_pt)
		var shown_pts := int(roundf(lerpf(float(prev_pts), float(final_pts), score_u)))
		_draw_right_text(ci, disp_f, Vector2(cols_x[3], row_y), "%d" % shown_pts, 38, CardData.COL_GOLD_BRIGHT if is_me or new_rk == 1 else UI.IVORY)
		_draw_left_text(ci, font, Vector2(cols_x[3] + 4.0, row_y + 5.0), "pt", 20, Color(UI.IVORY, 0.85))

		# 0-250ms 右侧本轮得分小戳（金色 ui_zine_rank_stamp，加宽并留足内边距）
		if t_anim >= 0.04 and t_anim < 0.82:
			var pt_age := t_anim - float(new_rk - 1) * 0.03
			if pt_age >= 0.0:
				var ps := _eval_slam_stamp(pt_age, 0.78, deg_to_rad(-4.5))
				if float(ps["alpha"]) > 0.02:
					var sp := Vector2(608.0, row_y) + Vector2(ps["offset"])
					_draw_zine_stamp(ci, sp, Vector2(86.0, 34.0) * float(ps["scale"]), float(ps["rot"]), Color(1.0, 0.86, 0.44, float(ps["alpha"])), "+%d分" % delta_pt, 15, Color(UI.INK.r, UI.INK.g, UI.INK.b, float(ps["alpha"])))

		# 650-900ms 逐行盖章排名变化戳（▲ +N 绿金 / ▼ -N 暗红 / — 冷灰，加宽并留足内边距）
		var st_age := t_anim - (0.65 + float(new_rk - 1) * 0.055)
		if st_age >= 0.0:
			var ss := _eval_slam_stamp(st_age, 99.0, deg_to_rad(-5.0 if delta > 0 else (4.0 if delta < 0 else -1.5)))
			var st_txt := "▲ +%d" % delta if delta > 0 else ("▼ %d" % delta if delta < 0 else "—")
			var st_tint := Color("53a35e") if delta > 0 else (Color("c24540") if delta < 0 else Color("858d99"))
			st_tint.a = float(ss["alpha"])
			var sc_pos := Vector2(608.0, row_y) + Vector2(ss["offset"])
			_draw_zine_stamp(ci, sc_pos, Vector2(88.0, 38.0) * float(ss["scale"]), float(ss["rot"]), st_tint, st_txt, 17, Color(1.0, 0.98, 0.92, float(ss["alpha"])))
			# 上升行右侧微光箭头提示
			if delta > 0 and is_me:
				ci.draw_line(sc_pos + Vector2(34.0, 20.0), sc_pos + Vector2(34.0, -22.0), Color(CardData.COL_GOLD_BRIGHT, 0.55 * float(ss["alpha"])), 2.6)

	return tablet

func _draw_result_top_stamps(ci: CanvasItem, tablet: Rect2, my_rank: int, my_delta: int, is_final: bool) -> void:
	if my_rank != 1 and my_delta <= 0:
		return
	var t_anim := 0.95 if reduced_motion else state_enter_t
	var stamp_age := t_anim - 0.65
	if stamp_age < 0.0:
		return
	# 左侧绯红 1st 戳记（上移避开结算表左上角金丝花边）
	var s1 := _eval_slam_stamp(stamp_age, 99.0, deg_to_rad(-8.5))
	var p1 := Vector2(tablet.position.x + 62.0, tablet.position.y - 14.0) + Vector2(s1["offset"])
	var c1 := Color("b82529")
	c1.a = float(s1["alpha"])
	_draw_zine_stamp(ci, p1, Vector2(132.0, 74.0) * float(s1["scale"]), float(s1["rot"]), c1, ORDINALS[my_rank - 1], 40, Color(1.0, 0.95, 0.84, float(s1["alpha"])))
	# 右侧漫画锯齿爆发贴纸：「逆转登顶!」或「终局冠军!」（稍微靠右上收窄，避免碰副标题横幅）
	var burst_age := t_anim - 0.72
	if burst_age >= 0.0:
		var bs := _eval_slam_stamp(burst_age, 99.0, deg_to_rad(6.0))
		var bp := Vector2(tablet.end.x - 62.0, tablet.position.y - 34.0) + Vector2(bs["offset"])
		var b_txt := "逆转登顶!" if (my_delta > 0 and my_rank == 1) else ("连升反超!" if my_delta > 0 else ("终局冠军!" if is_final else "本轮第一!"))
		_draw_zine_burst(ci, bp, Vector2(170.0, 130.0) * float(bs["scale"]), float(bs["rot"]), float(bs["alpha"]), b_txt, 22)

func _draw_niche(ci: CanvasItem, box: Rect2, slot: int, active: bool) -> void:
	var center := box.get_center()
	var tint := Color(1.24, 1.12, 0.94) if active else Color(0.80, 0.79, 0.84)
	var arch := TarotRenderer.get_tex(NICHE)
	if arch != null:
		ci.draw_texture_rect(arch, box, false, tint)
	if active:
		var strength := 0.62 + 0.12 * sin(anim_t * 3.8)
		UI.glow(ci, center - Vector2(0, 48), Vector2(204, 440), Color(1, 0.74, 0.24, strength))

	# 四段式开箱变换：0.00-0.32 蓄力抖动压缩 -> 0.32-0.44 炸裂开盖切开箱图 -> 0.44-1.10 圣光柱与粒子喷涌 -> 奖励盖章弹出
	var et := (CHEST_OPEN_TOTAL - chest_open_t) if (active and chest_opened) else -1.0
	var chest_sc := Vector2.ONE
	var chest_rot := 0.0
	var chest_dy := 0.0
	var use_open_tex := false
	if active and chest_opened:
		if et >= 0.0 and et < CHEST_WINDUP_DUR and chest_open_t > 0.0:
			var wu := clampf(et / CHEST_WINDUP_DUR, 0.0, 1.0)
			chest_dy = -6.0 * wu
			chest_rot = deg_to_rad(sin(anim_t * 78.0) * lerpf(2.0, 6.0, wu)) if not reduced_motion else 0.0
			chest_sc = Vector2(lerpf(1.0, 1.08, wu), lerpf(1.0, 0.90, wu))
			UI.glow(ci, center - Vector2(0, 40), Vector2(180, 220) * (1.0 + 0.25 * wu), Color(1.0, 0.88, 0.42, 0.55 * wu))
		else:
			use_open_tex = true
			if et >= CHEST_WINDUP_DUR and et < 0.48 and chest_open_t > 0.0:
				var bu := clampf((et - CHEST_WINDUP_DUR) / 0.16, 0.0, 1.0)
				chest_sc = Vector2(lerpf(0.92, 1.0, bu), lerpf(1.18, 1.0, bu))
				chest_dy = -8.0 * (1.0 - bu)

	var shelf := box.position.y + box.size.y * 0.72
	var chest_pivot := Vector2(center.x, shelf - 8.0 + chest_dy)
	var chest_tex_path := CHEST_RANK1_OPEN if (use_open_tex and slot == 0) else ("res://assets/race/chest_rank%d.png" % (slot + 1))
	var chest_tex := TarotRenderer.get_tex(chest_tex_path)
	if chest_tex != null:
		var cw_c := 132.0 if (use_open_tex and slot == 0) else 120.0
		var ch_c := cw_c * float(chest_tex.get_height()) / maxf(1.0, float(chest_tex.get_width()))
		ci.draw_set_transform(chest_pivot, chest_rot, chest_sc)
		ci.draw_texture_rect(chest_tex, Rect2(-cw_c * 0.5, -ch_c + 12.0, cw_c, ch_c), false, tint)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 阶段 3：开盖后升起锥形柔和金光柱（多层柔金梯形叠加 + 白炽芯脉动）
	if active and chest_opened and (et >= CHEST_WINDUP_DUR or chest_open_t <= 0.0):
		var beam_u := 1.0 if chest_open_t <= 0.0 else clampf((et - CHEST_WINDUP_DUR) / 0.22, 0.0, 1.0)
		var pulse_b := 0.80 + 0.20 * sin(anim_t * 5.2)
		var mouth := Vector2(center.x, shelf - 52.0)
		var top_beam_y := mouth.y - 208.0 * beam_u
		ci.draw_polygon(
			PackedVector2Array([mouth + Vector2(-38.0, 0.0), mouth + Vector2(38.0, 0.0), Vector2(mouth.x + 92.0, top_beam_y), Vector2(mouth.x - 92.0, top_beam_y)]),
			PackedColorArray([Color(1.0, 0.90, 0.44, 0.48 * pulse_b * beam_u), Color(1.0, 0.90, 0.44, 0.48 * pulse_b * beam_u), Color(1.0, 0.92, 0.56, 0.0), Color(1.0, 0.92, 0.56, 0.0)])
		)
		ci.draw_polygon(
			PackedVector2Array([mouth + Vector2(-20.0, 0.0), mouth + Vector2(20.0, 0.0), Vector2(mouth.x + 48.0, top_beam_y + 18.0), Vector2(mouth.x - 48.0, top_beam_y + 18.0)]),
			PackedColorArray([Color(1.0, 0.98, 0.84, 0.56 * pulse_b * beam_u), Color(1.0, 0.98, 0.84, 0.56 * pulse_b * beam_u), Color(1.0, 0.98, 0.84, 0.0), Color(1.0, 0.98, 0.84, 0.0)])
		)
		UI.glow(ci, mouth, Vector2(170.0, 128.0), Color(1.0, 0.92, 0.52, 0.58 * pulse_b * beam_u))

	# 阶段 4：奖励结算提示（盖章弹出）
	if active and chest_opened and (et >= 0.58 or chest_open_t <= 0.0):
		var rw_age := 0.99 if chest_open_t <= 0.0 else (et - 0.58)
		var rs := _eval_slam_stamp(rw_age, 99.0, deg_to_rad(-3.5))
		var rw_pos := Vector2(clampf(center.x, 126.0, VIEW_W - 126.0), box.position.y - 12.0) + Vector2(rs["offset"])
		var rw_col := Color(0.98, 0.88, 0.56, float(rs["alpha"]))
		_draw_zine_stamp(ci, rw_pos, Vector2(182.0, 52.0) * float(rs["scale"]), float(rs["rot"]), rw_col, CHEST_REWARDS[mini(slot, 3)], 17, Color(UI.INK.r, UI.INK.g, UI.INK.b, float(rs["alpha"])))
	elif active:
		UI.brass(ci, Rect2(center.x - 62.0, shelf + 4.0, 124.0, 34.0), "点击开启", 18)

	# 底部铭牌放大：17px -> 21px
	var plate := Rect2(center.x - 67.0, box.position.y + box.size.y * 0.892 - 17.0, 134.0, 34.0)
	if arch != null:
		ci.draw_texture_rect_region(arch, plate, Rect2(181, 950, 257, 68), Color.WHITE)
	var title: String = ["冠位圣匣", "圣血金匣", "星盘秘匣", "沙漏补给"][slot]
	UI.label(ci, plate.get_center(), title, 122.0, 21, PLATE_GOLD, 900)

# ── 新增：CD 规则 / 盖章冲击曲线 / 漫画速度线 / Zine 标签 / 预警红条 ─────────────
func _next_checkpoint_dist(me: Dictionary) -> float:
	var d := float(me.get("dist", 0.0))
	for cp: float in CHECKPOINTS:
		if cp > d:
			return cp - d
	return INF

func _ease_out_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(t - 1.0, 3.0) + c1 * pow(t - 1.0, 2.0)

func _eval_slam_stamp(age: float, dur: float, target_rot: float, wobble_seed: float = 0.0) -> Dictionary:
	if reduced_motion:
		var a_rm := 1.0 if age < dur - 0.16 else clampf((dur - age) / 0.16, 0.0, 1.0)
		return {"scale": 1.0, "alpha": a_rm, "rot": target_rot, "offset": Vector2.ZERO}
	var sc := 1.0
	var al := 1.0
	var rt := target_rot
	var off := Vector2.ZERO
	if age < 0.11:
		var u := clampf(age / 0.11, 0.0, 1.0)
		var e := pow(u, 1.8)
		sc = lerpf(1.85, 0.90, e)
		al = clampf(u * 1.45, 0.0, 1.0)
		rt = target_rot + lerpf(deg_to_rad(14.0), deg_to_rad(-3.0), e)
	elif age < 0.165:
		var u2 := (age - 0.11) / 0.055
		sc = lerpf(0.90, 1.05, u2)
		rt = target_rot + lerpf(deg_to_rad(-3.0), deg_to_rad(1.0), u2)
	elif age < 0.22:
		var u3 := (age - 0.165) / 0.055
		sc = lerpf(1.05, 1.0, u3)
		rt = target_rot + lerpf(deg_to_rad(1.0), 0.0, u3)
	else:
		rt = target_rot + sin(anim_t * 3.1 + wobble_seed) * deg_to_rad(1.2)
	if dur < 50.0 and age > dur - 0.20:
		var out_u := clampf((age - (dur - 0.20)) / 0.20, 0.0, 1.0)
		sc *= lerpf(1.0, 0.78, out_u)
		al *= (1.0 - out_u)
		off = Vector2(22.0, -28.0) * out_u
	return {"scale": sc, "alpha": al, "rot": rt, "offset": off}

func _draw_comic_speed_lines(ci: CanvasItem, intensity: float, top_safe_lift: float) -> void:
	var n_lines := clampi(roundi(8.0 + intensity * 12.0), 8, 22)
	var base_a := clampf(0.14 + intensity * 0.26, 0.14, 0.50)
	for li in range(n_lines):
		var side := -1.0 if li % 2 == 0 else 1.0
		var v_frac := float(li / 2) / maxf(1.0, float(n_lines / 2))
		var edge_y := lerpf(90.0 + top_safe_lift, 800.0, v_frac)
		var scroll_y := fmod(edge_y + anim_t * (160.0 + intensity * 180.0), 740.0) + 80.0 + top_safe_lift
		var outer := Vector2(-12.0 if side < 0.0 else VIEW_W + 12.0, scroll_y)
		var inner_len := lerpf(62.0, 142.0, clampf(intensity * 0.7 + fmod(float(li) * 0.37, 0.5), 0.0, 1.0))
		var dir := Vector2(-side, lerpf(-0.45, 0.25, v_frac)).normalized()
		var tip := outer + dir * inner_len
		var perp := Vector2(-dir.y, dir.x) * (4.5 if li % 3 == 0 else 2.6)
		var lcol := Color(0.06, 0.05, 0.04, base_a * 0.90) if li % 3 != 0 else Color(0.95, 0.80, 0.42, base_a * 0.58)
		ci.draw_polygon(PackedVector2Array([outer + perp, outer - perp, tip]), PackedColorArray([lcol, lcol, Color(lcol.r, lcol.g, lcol.b, 0.0)]))

func _draw_zine_tags(ci: CanvasItem, shake_off: Vector2) -> void:
	for zt: Dictionary in fx_zine_tags:
		var st := _eval_slam_stamp(float(zt["age"]), float(zt["dur"]), float(zt["rot"]), float(zt.get("seed", 0.0)))
		var al := float(st["alpha"])
		if al <= 0.02:
			continue
		var pos: Vector2 = Vector2(zt["pos"]) + Vector2(st["offset"]) + shake_off * 0.5
		var sc := float(st["scale"])
		var rt := float(st["rot"])
		if str(zt["kind"]) == "callout":
			_draw_zine_callout(ci, pos, Vector2(262.0, 182.0) * 0.92 * sc, rt, al, str(zt["line1"]), str(zt["line2"]), zt["col"])
		else:
			_draw_zine_burst(ci, pos, Vector2(206.0, 158.0) * sc, rt, al, str(zt["line1"]), 28)

func _draw_zine_callout(ci: CanvasItem, center: Vector2, size: Vector2, rot: float, alpha: float, line1: String, line2: String, accent_col: Color) -> void:
	var tex := TarotRenderer.get_tex(ZINE_CALLOUT)
	ci.draw_set_transform(center, rot, Vector2.ONE)
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(-size * 0.5, size), false, Color(1.0, 1.0, 1.0, alpha))
	else:
		ci.draw_rect(Rect2(-size * 0.42, size * 0.84), Color(0.95, 0.90, 0.78, alpha), true)
	var f_blk := _font_display if _font_display != null else UI.serif(900)
	var max_w := size.x * 0.58
	if line2 != "":
		UI.label(ci, Vector2(-size.x * 0.01, -size.y * 0.10), line1, max_w, int(size.y * 0.19), Color(UI.INK.r, UI.INK.g, UI.INK.b, alpha), 900)
		var l2_col := Color(accent_col.r, accent_col.g, accent_col.b, alpha)
		var fs2 := maxi(16, int(size.y * 0.19))
		var w2 := f_blk.get_string_size(line2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
		if w2 > max_w:
			fs2 = maxi(14, int(fs2 * max_w / w2))
			w2 = f_blk.get_string_size(line2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
		var org2 := Vector2(-w2 * 0.5 - size.x * 0.01, size.y * 0.13 + fs2 * 0.34).round()
		ci.draw_string_outline(f_blk, org2, line2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, 4, Color(0.08, 0.04, 0.04, alpha * 0.95))
		ci.draw_string(f_blk, org2, line2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, l2_col)
	else:
		UI.label(ci, Vector2(-size.x * 0.01, -size.y * 0.02), line1, max_w, int(size.y * 0.20), Color(accent_col.r, accent_col.g, accent_col.b, alpha), 900)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_zine_burst(ci: CanvasItem, center: Vector2, size: Vector2, rot: float, alpha: float, text: String, fs: int) -> void:
	var tex := TarotRenderer.get_tex(ZINE_BURST)
	ci.draw_set_transform(center, rot, Vector2.ONE)
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(-size * 0.5, size), false, Color(1.0, 1.0, 1.0, alpha))
	else:
		ci.draw_circle(Vector2.ZERO, minf(size.x, size.y) * 0.42, Color(0.96, 0.92, 0.82, alpha))
	UI.label(ci, Vector2(-size.x * 0.04, size.y * 0.03), text, size.x * 0.50, clampi(fs, 16, 36), Color(UI.INK.r, UI.INK.g, UI.INK.b, alpha), 900)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_zine_stamp(ci: CanvasItem, center: Vector2, size: Vector2, rot: float, tint: Color, text: String, fs: int, txt_col: Color) -> void:
	var tex := TarotRenderer.get_tex(ZINE_STAMP)
	ci.draw_set_transform(center, rot, Vector2.ONE)
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(-size * 0.5, size), false, tint)
	else:
		ci.draw_rect(Rect2(-size * 0.5, size), tint, true)
	UI.label(ci, Vector2.ZERO, text, size.x * 0.72, maxi(10, fs), txt_col, 900)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_overflow_warning_ribbon(ci: CanvasItem, hand_n: int, max_h: int, level: int, gate_urgent: bool) -> void:
	var is_full := level >= 2
	var jitter := Vector2(sin(anim_t * 62.0) * 4.0, cos(anim_t * 50.0) * 1.5) if (is_full and gate_urgent and not reduced_motion) else Vector2.ZERO
	var rib_r := Rect2(-8.0 + jitter.x, 804.0 + jitter.y, VIEW_W + 16.0, 92.0)
	var pulse := 0.78 + 0.22 * sin(anim_t * (14.0 if (is_full and gate_urgent) else 5.5))
	if is_full:
		# 呼吸红光边
		UI.glow(ci, rib_r.get_center(), Vector2(VIEW_W + 40.0, 118.0), Color(0.95, 0.16, 0.14, 0.42 * pulse))
	var tint := Color(1.0, 0.98, 0.96, 1.0) if is_full else Color(1.0, 0.72, 0.22, 0.96)
	var tex := TarotRenderer.get_tex(ZINE_OVERFLOW)
	if tex != null:
		ci.draw_texture_rect(tex, rib_r, false, tint)
	else:
		ci.draw_rect(rib_r, Color(0.76, 0.14, 0.14, 0.95) if is_full else tint, true)
	var msg := "手牌已满 · 即将溢牌！" if is_full else "手牌将满 · 过门将溢"
	var txt_col := Color(1.0, 0.96, 0.88, 1.0) if is_full else Color(1.0, 0.97, 0.84, 1.0)
	UI.label(ci, Vector2(304.0 + jitter.x, rib_r.get_center().y + 1.0), msg, 456.0, 26, txt_col, 900)
	# 右侧角标：将满 9/10 轻呼吸；已满红金双行 10/10 + MAX
	var badge_c := Vector2(636.0 + jitter.x, rib_r.get_center().y)
	var b_sc := 1.0 + (0.08 * sin(anim_t * (14.0 if gate_urgent else 5.0)) if not reduced_motion else 0.0)
	ci.draw_set_transform(badge_c, -0.05, Vector2(b_sc, b_sc))
	if is_full:
		UI.label(ci, Vector2(0.0, -10.0), "%d/%d" % [hand_n, max_h], 106.0, 24, CardData.COL_GOLD_BRIGHT, 900)
		UI.label(ci, Vector2(0.0, 14.0), "MAX", 92.0, 16, Color(1.0, 0.94, 0.84, 1.0), 900)
	else:
		UI.label(ci, Vector2.ZERO, "%d/%d" % [hand_n, max_h], 98.0, 24, Color(1.0, 0.95, 0.72, 0.88 + 0.12 * pulse), 900)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_compact_combo_strip(ci: CanvasItem, cards: Array, combo: Dictionary, blessed: bool, cy: float) -> void:
	var strip := Rect2(126.0, cy - 20.0, 468.0, 40.0)
	var rim := CardData.COL_GOLD_BRIGHT if combo.valid else Color(0.75, 0.56, 0.34, 0.85)
	TarotRenderer.draw_sleek_pill(ci, strip, Color(0.05, 0.04, 0.03, 0.90), rim, 0.95)
	var txt := "未成牌型 · 请重选"
	if combo.valid:
		var nm := "顺子" if combo.kind == "straight" else str(combo.name)
		txt = "%s ×%.1f · 基础 +%d%s" % [nm, float(combo.mult), int(combo.base_score), " ↑" if blessed else ""]
	elif cards.is_empty():
		return
	UI.label(ci, strip.get_center(), txt, strip.size.x - 24.0, 20, CardData.COL_GOLD_BRIGHT if combo.valid else UI.IVORY, 900)

func _draw_cd_charge_bar(ci: CanvasItem, rect: Rect2, play_cd: float, cd_max: float, ready_pulse: float) -> void:
	var on_cd := play_cd > 0.01
	var ratio := 1.0 - clampf(play_cd / maxf(0.1, cd_max), 0.0, 1.0) if on_cd else 1.0
	var inner := rect.grow(-3.0)
	ci.draw_rect(rect, Color(0.05, 0.035, 0.028, 0.92), true)
	var fill_w := inner.size.x * ratio
	if fill_w > 1.0:
		var fill_r := Rect2(inner.position, Vector2(fill_w, inner.size.y))
		if on_cd:
			var c_l := Color("b86f2c")
			var c_r := Color("d6332c")
			ci.draw_polygon(
				PackedVector2Array([fill_r.position, Vector2(fill_r.end.x, fill_r.position.y), fill_r.end, Vector2(fill_r.position.x, fill_r.end.y)]),
				PackedColorArray([c_l, c_r, c_r, c_l])
			)
			ci.draw_rect(Rect2(fill_r.end.x - 3.0, fill_r.position.y, 4.0, fill_r.size.y), Color(1.0, 0.92, 0.68, 0.92), true)
		else:
			var g_boost := 1.0 + (ready_pulse / 0.18) * 0.45 if ready_pulse > 0.0 else 1.0
			ci.draw_rect(fill_r, Color(0.84 * g_boost, 0.66 * g_boost, 0.30 * g_boost, 0.86), true)
	ci.draw_rect(rect, Color(UI.GOLD.r, UI.GOLD.g, UI.GOLD.b, 0.82), false, 1.8)
	TarotRenderer.draw_diamond(ci, Vector2(rect.position.x, rect.get_center().y), 5.0, UI.GOLD)
	TarotRenderer.draw_diamond(ci, Vector2(rect.end.x, rect.get_center().y), 5.0, UI.GOLD)

func _draw_reselect_circle_btn(ci: CanvasItem, rect: Rect2, has_sel: bool, hovered: bool) -> void:
	var c := rect.get_center()
	var pv := float(_btn_pulse.get("reset", 0.0))
	var sc := 1.0 - sin(pv * PI) * 0.10
	var rad := rect.size.x * 0.48 * sc
	UI.art(ci, UI.MEDAL, Rect2(c - Vector2.ONE * rad, Vector2.ONE * rad * 2.0), Color(1.12, 1.06, 0.94) if (has_sel or hovered) else Color(0.86, 0.82, 0.78))
	ci.draw_circle(c, rad * 0.72, Color(0.11, 0.09, 0.07, 0.92))
	ci.draw_arc(c, rad * 0.72, 0.0, TAU, 28, UI.GOLD if has_sel else Color(UI.GOLD, 0.52), 2.0)
	UI.label(ci, c, "重选", rad * 1.32, 22, UI.GOLD if has_sel else Color(UI.IVORY, 0.78), 900)

func _draw_play_circle_btn(ci: CanvasItem, rect: Rect2, combo_valid: bool, play_cd: float, cd_max: float, ready_pulse: float, deny_pulse: float, hovered: bool) -> void:
	var c := rect.get_center()
	var on_cd := play_cd > 0.01
	var sc := 1.0
	if ready_pulse > 0.0 and not reduced_motion:
		# CD 归零瞬间 0.18s 回弹：1.0 -> 1.12 -> 1.0
		var ru := 1.0 - clampf(ready_pulse / 0.18, 0.0, 1.0)
		sc = 1.0 + sin(ru * PI) * 0.12
	elif play_btn_pulse > 0.0:
		sc = 1.0 - sin(play_btn_pulse * PI) * 0.08
	elif hovered and not on_cd and combo_valid:
		sc = 1.04
	var rad := rect.size.x * 0.48 * sc
	var shake_x := sin(anim_t * 72.0) * 3.5 * (deny_pulse / 0.28) if (deny_pulse > 0.0 and not reduced_motion) else 0.0
	c.x += shake_x

	if ready_pulse > 0.0:
		var rp_u := 1.0 - clampf(ready_pulse / 0.18, 0.0, 1.0)
		UI.glow(ci, c, Vector2.ONE * rad * (3.2 + rp_u * 1.2), Color(1.0, 0.86, 0.36, 0.65 * (1.0 - rp_u)))
	elif combo_valid and not on_cd:
		UI.glow(ci, c, Vector2.ONE * rad * 2.8, Color(0.95, 0.36, 0.24, 0.36 + 0.14 * sin(anim_t * 5.0)))

	# 外铜圈 + 绯红漆面圆形按钮本体
	ci.draw_circle(c + Vector2(0, 4), rad + 3.0, Color(0.0, 0.0, 0.0, 0.56))
	ci.draw_circle(c, rad, Color(0.28, 0.19, 0.09, 0.98))
	var fill_col := Color("6e1616") if (combo_valid and not on_cd) else (Color("3a1616") if on_cd else Color("4a3222"))
	ci.draw_circle(c, rad - 6.0, fill_col)
	ci.draw_arc(c, rad - 1.5, 0.0, TAU, 40, CardData.COL_GOLD_BRIGHT if (combo_valid and not on_cd) else Color(UI.GOLD, 0.72), 3.6)

	if on_cd:
		# 冷却中：深暗扇形遮罩 + 环形黄铜/绯红倒计时进度弧
		var cd_frac := clampf(play_cd / maxf(0.1, cd_max), 0.0, 1.0)
		var start_a := -PI * 0.5
		var end_a := start_a + cd_frac * TAU
		var wedge := PackedVector2Array([c])
		var steps := 24
		for si in range(steps + 1):
			var a := lerpf(start_a, end_a, float(si) / float(steps))
			wedge.append(c + Vector2(cos(a), sin(a)) * (rad - 6.0))
		if wedge.size() >= 3:
			ci.draw_colored_polygon(wedge, Color(0.04, 0.02, 0.02, 0.56))
		ci.draw_arc(c, rad - 3.0, start_a, start_a + TAU, 40, Color(0.28, 0.18, 0.10, 0.72), 5.2)
		ci.draw_arc(c, rad - 3.0, start_a, end_a, 36, Color("e64838"), 5.6)
		ci.draw_arc(c, rad - 9.0, 0.0, TAU, 36, Color(UI.GOLD, 0.45), 1.4)
		UI.label(ci, c + Vector2(0.0, -14.0), "出牌", rad * 1.4, 26, Color(UI.IVORY, 0.88), 900)
		UI.label(ci, c + Vector2(0.0, 20.0), "CD %.1fs" % play_cd, rad * 1.5, 20, CardData.COL_GOLD_BRIGHT, 900)
	else:
		ci.draw_arc(c, rad - 9.0, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT, 0.72 if combo_valid else 0.35), 1.6)
		UI.label(ci, c, "出牌", rad * 1.42, 30, Color("fff4df") if combo_valid else Color(UI.IVORY, 0.72), 900)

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
				TarotRenderer.draw_tex_aspect_fill(ci, c_tex, art_r.grow(-1.0), it.get("tint", Color.WHITE), 0.48, 1.0)
			if item_frame_tex != null:
				ci.draw_texture_rect(item_frame_tex, art_r, false, Color.WHITE)
			var r_tex := TarotRenderer.get_tex(str(it["relic_icon"]))
			if r_tex != null:
				ci.draw_texture_rect(r_tex, Rect2(rr.position.x + 68.0, rr.position.y + 12.0, 28.0, 28.0), false, it.get("tint", Color.WHITE))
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
		UI.glow(ci, p + Vector2(0, h * 0.18), Vector2(w * 1.7, h), Color(col, a * 0.20))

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
				UI.glow(ci, p + Vector2(0, lerpf(28, -34, u)), Vector2(92, 138), Color(PLATE_GOLD, fade * 0.30))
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
				# 命中后收拢绯红光晕
				if head_u >= 0.85:
					var clamp_r := lerpf(64.0, 36.0, clampf((u - 0.32) / 0.68, 0.0, 1.0))
					UI.glow(ci, dst_p, Vector2(2, 3) * clamp_r, Color("a63550", fade * 0.42))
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
					UI.glow(ci, dp, Vector2(96, 130), Color(SHIELD_TINT, ca * 0.35))
			"aegis":
				var p := _racer_screen_pos(int(sp.get("r_idx", 0))) + shake_off
				if p.y < 110.0 or p.y > 860.0:
					continue
				UI.glow(ci, p, Vector2(112, 154), Color(SHIELD_TINT, fade * 0.38))
			"aegis_shatter":
				var p: Vector2 = (sp["pos"] as Vector2) + shake_off
				# 秘盾抵消减速时 6 块靛蓝碎片飞溅旋转消散
				for si in range(6):
					var ang := float(si) * (TAU / 6.0) + 0.3
					var dist := lerpf(24.0, 96.0, 1.0 - pow(1.0 - u, 2.0))
					var fp := p + Vector2(cos(ang), sin(ang)) * dist
					ci.draw_set_transform(fp, ang + u * 5.0, Vector2.ONE)
					ci.draw_polygon(
						PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0)]),
						PackedColorArray([Color(SHIELD_TINT, fade), Color(0.84, 0.88, 1.0, fade), Color(SHIELD_TINT, fade), Color(0.32, 0.31, 0.64, fade)])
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
				UI.glow(ci, p, Vector2.ONE * wheel_r * 2.0, Color(PLATE_GOLD, fade * 0.32))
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
