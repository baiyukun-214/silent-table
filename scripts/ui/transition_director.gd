class_name TransitionDirector
extends Node2D

## 商业级全屏暗金电影转场幕布：
## - 支持显式 `transition_to(title, subtitle, on_midpoint)`：先平滑闭幕 -> 幕心静默切页（零闪屏硬切）-> 鎏金题铭呼吸停留 -> 缓缓揭幕
## - 兼顾被动跨阶段兜底检测；牌桌内 PREP ↔ BATTLE / CARD_PICK / RELIC_PICK 保持无缝连贯

const VIEW_W := 720.0
const VIEW_H := 1280.0
const CLOSE_SECONDS := 0.28
const HOLD_SECONDS := 0.22
const OPEN_SECONDS := 0.38
const AUTO_CURTAIN_SECONDS := 0.16
const GOLD := Color(0.84, 0.68, 0.36, 1.0)
const GOLD_BRIGHT := Color(0.98, 0.89, 0.64, 1.0)
const IVORY := Color(0.92, 0.88, 0.80, 1.0)
const INK := Color(0.015, 0.011, 0.009, 1.0)
const FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"

# 兜底映射（与 main.gd 的 Phase 枚举 0..17 保持一致；运行时优先从父脚本 Phase 枚举动态同步）
const FALLBACK_PHASE_IDS := {
	"TITLE": 0,
	"PROLOGUE": 1,
	"PACT_PICK": 2,
	"ARCHIVE": 3,
	"CHAPTER_CARD": 4,
	"EVENT_NODE": 5,
	"WORKSHOP": 6,
	"PREP": 7,
	"BOSS_WAGER": 8,
	"BATTLE": 9,
	"CARD_PICK": 10,
	"RELIC_PICK": 11,
	"TRUE_ENDING": 12,
	"VICTORY": 13,
	"DEFEAT": 14,
	"WORLD_HUB": 15,
	"CHRONICLE": 16,
	"RACE_MODE": 17,
	"VERA_STORY": 18,
}
const SEAMLESS_TABLE_PHASE_NAMES: Array[String] = [
	"PREP",
	"BOSS_WAGER",
	"BATTLE",
	"CARD_PICK",
	"RELIC_PICK",
]
const PHASE_LABELS := {
	"TITLE": "缄 默 牌 桌",
	"PROLOGUE": "烛 火 序 章",
	"PACT_PICK": "初 始 契 约",
	"ARCHIVE": "缄 默 法 典",
	"CHAPTER_CARD": "主 线 启 幕",
	"EVENT_NODE": "庄 家 奇 遇",
	"WORKSHOP": "星 屑 工 坊",
	"PREP": "牌 桌 备 战",
	"BOSS_WAGER": "第 零 筹 码",
	"BATTLE": "妖 潮 来 袭",
	"CARD_PICK": "择 牌 入 库",
	"RELIC_PICK": "契 约 赐 福",
	"TRUE_ENDING": "终 局 启 示",
	"VICTORY": "长 夜 破 晓",
	"DEFEAT": "道 心 破 碎",
	"WORLD_HUB": "钟 楼 圣 殿",
	"CHRONICLE": "钟 楼 纪 事",
	"RACE_MODE": "星 轨 竞 速",
	"VERA_STORY": "被 划 去 的 名 字",
}

enum CurtainState { OPEN, CLOSING, HOLDING, OPENING }

var _state: CurtainState = CurtainState.OPEN
var _phase_seen: int = -1
var _clock: float = 0.0
var _close_dur: float = CLOSE_SECONDS
var _hold_dur: float = HOLD_SECONDS
var _open_dur: float = OPEN_SECONDS
var _phase_label: String = ""
var _sub_label: String = ""
var _pending_midpoint: Callable = Callable()
var _rot_t: float = 0.0
var _font: Font = null
var _seamless_table_phases: Dictionary = {}
var _phase_names_by_id: Dictionary = {}

func _ready() -> void:
	set_process(true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 120
	position = Vector2(VIEW_W * 0.5, VIEW_H * 0.5)
	_font = load(FONT_PATH) as Font
	_sync_phase_map()
	_phase_seen = _read_parent_phase()
	queue_redraw()

func is_busy() -> bool:
	return _state == CurtainState.CLOSING or _state == CurtainState.HOLDING

func is_curtain_opaque() -> bool:
	return _state == CurtainState.CLOSING or _state == CurtainState.HOLDING

func transition_to(label: String, subtitle: String, on_midpoint: Callable) -> void:
	_phase_label = label
	_sub_label = subtitle
	_pending_midpoint = on_midpoint
	_close_dur = CLOSE_SECONDS
	_hold_dur = HOLD_SECONDS
	_open_dur = OPEN_SECONDS
	_state = CurtainState.CLOSING
	_clock = 0.0
	queue_redraw()

func _sync_phase_map() -> void:
	var phase_ids: Dictionary = FALLBACK_PHASE_IDS
	var owner_node := get_parent()
	if owner_node != null:
		var owner_script := owner_node.get_script() as Script
		if owner_script != null:
			var constants := owner_script.get_script_constant_map()
			var phase_enum: Variant = constants.get("Phase")
			if phase_enum is Dictionary and not (phase_enum as Dictionary).is_empty():
				phase_ids = phase_enum as Dictionary
	_seamless_table_phases.clear()
	for phase_name in SEAMLESS_TABLE_PHASE_NAMES:
		if phase_ids.has(phase_name):
			_seamless_table_phases[int(phase_ids[phase_name])] = true
	_phase_names_by_id.clear()
	for phase_name in phase_ids.keys():
		var key := String(phase_name)
		if PHASE_LABELS.has(key):
			_phase_names_by_id[int(phase_ids[phase_name])] = String(PHASE_LABELS[key])

func _read_parent_phase() -> int:
	var owner_node := get_parent()
	if owner_node == null:
		return -1
	var value: Variant = owner_node.get("phase")
	return int(value) if value != null else -1

func _is_seamless_table_transition(prev_phase: int, next_phase: int) -> bool:
	if _seamless_table_phases.is_empty():
		_sync_phase_map()
	return _seamless_table_phases.has(prev_phase) and _seamless_table_phases.has(next_phase)

func _process(delta: float) -> void:
	var real_delta := clampf(delta / maxf(Engine.time_scale, 0.01), 0.0, 0.05)
	_rot_t += real_delta
	var prev_state := _state
	var current := _read_parent_phase()
	if current != _phase_seen and _state == CurtainState.OPEN:
		var prev := _phase_seen
		_phase_seen = current
		if prev >= 0 and not _is_seamless_table_transition(prev, current):
			_phase_label = _phase_name(current)
			_sub_label = ""
			_pending_midpoint = Callable()
			_close_dur = AUTO_CURTAIN_SECONDS
			_hold_dur = 0.05
			_open_dur = AUTO_CURTAIN_SECONDS + 0.08
			_state = CurtainState.CLOSING
			_clock = 0.0
	match _state:
		CurtainState.CLOSING:
			_clock += real_delta
			if _clock >= _close_dur:
				_clock = 0.0
				if _pending_midpoint.is_valid():
					var cb := _pending_midpoint
					_pending_midpoint = Callable()
					cb.call()
				_phase_seen = _read_parent_phase()
				_state = CurtainState.HOLDING if _hold_dur > 0.01 else CurtainState.OPENING
		CurtainState.HOLDING:
			_clock += real_delta
			if _clock >= _hold_dur:
				_clock = 0.0
				_state = CurtainState.OPENING
		CurtainState.OPENING:
			_clock += real_delta
			if _clock >= _open_dur:
				_clock = _open_dur
				_state = CurtainState.OPEN
	if prev_state != CurtainState.OPEN or _state != CurtainState.OPEN:
		queue_redraw()

func _phase_name(value: int) -> String:
	if _phase_names_by_id.is_empty():
		_sync_phase_map()
	return String(_phase_names_by_id.get(value, "缄 默 牌 桌"))

func _draw() -> void:
	var alpha := 0.0
	match _state:
		CurtainState.CLOSING:
			var u := clampf(_clock / maxf(0.01, _close_dur), 0.0, 1.0)
			alpha = 1.0 - pow(1.0 - u, 3.0)
		CurtainState.HOLDING:
			alpha = 1.0
		CurtainState.OPENING:
			var u := clampf(_clock / maxf(0.01, _open_dur), 0.0, 1.0)
			alpha = pow(1.0 - u, 2.4)
		CurtainState.OPEN:
			return
	if alpha <= 0.001:
		return
	var vp_size := get_viewport_rect().size
	var cover_w := maxf(VIEW_W, vp_size.x) + 64.0
	var cover_h := maxf(VIEW_H, vp_size.y) + 64.0
	draw_rect(Rect2(-cover_w * 0.5, -cover_h * 0.5, cover_w, cover_h), Color(INK, 0.96 * alpha), true)
	# 上下鎏金细线与中心缓慢旋转黄铜星盘环
	var seam_alpha := 0.34 * alpha
	var half_h := maxf(VIEW_H, vp_size.y) * 0.5
	draw_line(Vector2(-VIEW_W * 0.5 + 48.0, -half_h + 28.0), Vector2(VIEW_W * 0.5 - 48.0, -half_h + 28.0), Color(GOLD, seam_alpha), 1.6)
	draw_line(Vector2(-VIEW_W * 0.5 + 48.0, half_h - 28.0), Vector2(VIEW_W * 0.5 - 48.0, half_h - 28.0), Color(GOLD, seam_alpha), 1.6)
	var ring_a := 0.24 * alpha
	draw_arc(Vector2.ZERO, 96.0, _rot_t * 0.8, _rot_t * 0.8 + PI * 1.45, 40, Color(GOLD, ring_a), 1.5, true)
	draw_arc(Vector2.ZERO, 114.0, -_rot_t * 0.5, -_rot_t * 0.5 + PI * 1.25, 40, Color(GOLD_BRIGHT, ring_a * 0.72), 1.0, true)

	if alpha > 0.20 and _phase_label != "":
		var use_font := _font if _font != null else ThemeDB.fallback_font
		var line_w := 164.0 * alpha
		draw_line(Vector2(-line_w, -34.0), Vector2(line_w, -34.0), Color(GOLD, 0.48 * alpha), 1.3)
		draw_line(Vector2(-line_w, 34.0), Vector2(line_w, 34.0), Color(GOLD, 0.48 * alpha), 1.3)
		var dia := PackedVector2Array([Vector2(0, -39.5), Vector2(5.5, -34.0), Vector2(0, -28.5), Vector2(-5.5, -34.0)])
		draw_colored_polygon(dia, Color(GOLD_BRIGHT, 0.82 * alpha))
		if use_font != null:
			var fsz := 26
			var tw := use_font.get_string_size(_phase_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var ascent := use_font.get_ascent(fsz)
			draw_string(use_font, Vector2(-tw * 0.5, ascent * 0.32), _phase_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(GOLD_BRIGHT, 0.94 * alpha))
			if _sub_label != "":
				var s_fsz := 15
				var stw := use_font.get_string_size(_sub_label, HORIZONTAL_ALIGNMENT_LEFT, -1, s_fsz).x
				draw_string(use_font, Vector2(-stw * 0.5, 62.0), _sub_label, HORIZONTAL_ALIGNMENT_LEFT, -1, s_fsz, Color(IVORY, 0.80 * alpha))
