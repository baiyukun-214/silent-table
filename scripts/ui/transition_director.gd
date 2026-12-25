class_name TransitionDirector
extends Node2D

## 商业级全屏暗金转场幕布：
## - 仅在真正跨场景切换（主界面/主厅/序章/法典/契约/章节/奇遇/工坊/结算）时触发
## - 牌桌内 PREP ↔ BATTLE / CARD_PICK / RELIC_PICK 保持连贯流畅，不黑屏打断战斗节奏
## - 使用内置古典中文字体绘制鎏金题铭与黄铜星饰

const VIEW_W := 720.0
const VIEW_H := 1280.0
const CURTAIN_SECONDS := 0.20
const GOLD := Color(0.84, 0.68, 0.36, 1.0)
const GOLD_BRIGHT := Color(0.98, 0.89, 0.64, 1.0)
const INK := Color(0.015, 0.011, 0.009, 1.0)
const FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"

# 与 main.gd 的 Phase 枚举编号保持一致（仅用于判断是否为牌桌内无缝切换）
const PHASE_PREP := 7
const PHASE_BATTLE := 8
const PHASE_CARD_PICK := 9
const PHASE_RELIC_PICK := 10

enum CurtainState { OPEN, CLOSING, OPENING }

var _state: CurtainState = CurtainState.OPEN
var _phase_seen: int = -1
var _clock: float = CURTAIN_SECONDS
var _phase_label: String = ""
var _font: Font = null

func _ready() -> void:
	set_process(true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 120
	position = Vector2(VIEW_W * 0.5, VIEW_H * 0.5)
	_font = load(FONT_PATH) as Font
	_phase_seen = _read_parent_phase()
	queue_redraw()

func _read_parent_phase() -> int:
	var owner_node := get_parent()
	if owner_node == null:
		return -1
	var value: Variant = owner_node.get("phase")
	return int(value) if value != null else -1

func _is_seamless_table_transition(prev_phase: int, next_phase: int) -> bool:
	var table_phases := [PHASE_PREP, PHASE_BATTLE, PHASE_CARD_PICK, PHASE_RELIC_PICK]
	return table_phases.has(prev_phase) and table_phases.has(next_phase)

func _process(delta: float) -> void:
	var prev_state := _state
	var current := _read_parent_phase()
	if current != _phase_seen:
		var prev := _phase_seen
		_phase_seen = current
		if prev >= 0 and not _is_seamless_table_transition(prev, current):
			_phase_label = _phase_name(current)
			_state = CurtainState.CLOSING
			_clock = 0.0
	match _state:
		CurtainState.CLOSING:
			_clock += delta
			if _clock >= CURTAIN_SECONDS:
				_clock = 0.0
				_state = CurtainState.OPENING
		CurtainState.OPENING:
			_clock += delta
			if _clock >= CURTAIN_SECONDS:
				_clock = CURTAIN_SECONDS
				_state = CurtainState.OPEN
	if prev_state != CurtainState.OPEN or _state != CurtainState.OPEN:
		queue_redraw()

func _phase_name(value: int) -> String:
	var labels: Array[String] = [
		"缄 默 牌 桌",
		"烛 火 序 章",
		"初 始 契 约",
		"缄 默 法 典",
		"主 线 启 幕",
		"庄 家 奇 遇",
		"星 屑 工 坊",
		"牌 桌 备 战",
		"妖 潮 来 袭",
		"择 牌 入 库",
		"收 归 法 器",
		"终 局 启 示",
		"长 夜 破 晓",
		"道 心 破 碎",
		"钟 楼 圣 殿",
		"钟 楼 纪 事",
		"星 轨 竞 速",
	]
	return labels[value] if value >= 0 and value < labels.size() else "缄 默 牌 桌"

func _draw() -> void:
	var alpha := 0.0
	var zoom := 1.0
	match _state:
		CurtainState.CLOSING:
			var u := clampf(_clock / CURTAIN_SECONDS, 0.0, 1.0)
			alpha = u * u * (3.0 - 2.0 * u)
			zoom = 1.0 + 0.025 * alpha
		CurtainState.OPENING:
			var u := clampf(_clock / CURTAIN_SECONDS, 0.0, 1.0)
			alpha = 1.0 - u * u * (3.0 - 2.0 * u)
			zoom = 1.0 + 0.025 * alpha
		CurtainState.OPEN:
			return
	if alpha <= 0.001:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(zoom, zoom))
	draw_rect(Rect2(-VIEW_W * 0.5 - 16.0, -VIEW_H * 0.5 - 16.0, VIEW_W + 32.0, VIEW_H + 32.0), Color(INK, 0.94 * alpha), true)
	# 上下鎏金细线与中心菱形星饰，强化复古塔罗仪式感
	var seam_alpha := 0.30 * alpha
	draw_line(Vector2(-VIEW_W * 0.5 + 48.0, -VIEW_H * 0.5 + 24.0), Vector2(VIEW_W * 0.5 - 48.0, -VIEW_H * 0.5 + 24.0), Color(GOLD, seam_alpha), 1.6)
	draw_line(Vector2(-VIEW_W * 0.5 + 48.0, VIEW_H * 0.5 - 24.0), Vector2(VIEW_W * 0.5 - 48.0, VIEW_H * 0.5 - 24.0), Color(GOLD, seam_alpha), 1.6)
	if alpha > 0.25 and _phase_label != "":
		var use_font := _font if _font != null else ThemeDB.fallback_font
		var line_w := 148.0 * alpha
		draw_line(Vector2(-line_w, -28.0), Vector2(line_w, -28.0), Color(GOLD, 0.42 * alpha), 1.2)
		draw_line(Vector2(-line_w, 28.0), Vector2(line_w, 28.0), Color(GOLD, 0.42 * alpha), 1.2)
		var dia := PackedVector2Array([Vector2(0, -33.0), Vector2(5.0, -28.0), Vector2(0, -23.0), Vector2(-5.0, -28.0)])
		draw_colored_polygon(dia, Color(GOLD_BRIGHT, 0.72 * alpha))
		if use_font != null:
			var fsz := 24
			var tw := use_font.get_string_size(_phase_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var ascent := use_font.get_ascent(fsz)
			draw_string(use_font, Vector2(-tw * 0.5, ascent * 0.35), _phase_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(GOLD_BRIGHT, 0.88 * alpha))
