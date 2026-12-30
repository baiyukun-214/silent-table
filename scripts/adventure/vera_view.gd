class_name VeraView
extends Node2D

## 《被划去的名字》原生 Godot 视图组件
## 按 docs/vera-ledger-reference/mobile.jpg 与 docs/vera-ledger.html 1:1 还原构图、材质、SVG 纹样与动效。
## 只负责绘制、动画、滚动与命中检测，通过 signal 上报动作 ID，绝不直接发奖或写盘。

signal action_triggered(action_id: String, payload: Dictionary)

const VeraStory = preload("res://scripts/adventure/vera_story.gd")
const VIEW_W := 720.0
const VIEW_H := 1280.0
const PRESS_CANCEL_PX := 14.0
const SCROLL_DRAG_THRESHOLD := 10.0

const COL_BG_DARK := Color("090a0e")
const COL_GOLD := Color("f2cc7b")
const COL_GOLD_BRIGHT := Color("ffedc5")
const COL_GOLD_DEEP := Color("d6a556")
const COL_PAPER := Color("f3ede2")
const COL_BODY := Color("dfd9ce")
const COL_QUOTE := Color("fff1d4")
const COL_FAINT := Color("d8cbb4")
const COL_LINE := Color(0.72, 0.59, 0.33, 0.45)
const COL_INK_DARK := Color("382318")
const COL_INK_RED := Color("702518")

const ROOM_BG_PATHS: Dictionary = {
	"library": "res://assets/ui/hub_silent_chamber_bg.png",
	"glass": "res://assets/ui/race_sanctum_bg.png",
	"gate": "res://assets/ui/title_bg.png",
	"stars": "res://assets/ui/race_track_bg.png",
	"tower": "res://assets/ui/title_bg_cinematic.png",
}

const ROOM_TINTS: Dictionary = {
	"library": Color(1.0, 0.72, 0.35, 1.0),
	"glass": Color(0.51, 1.0, 0.87, 1.0),
	"gate": Color(0.77, 0.81, 1.0, 1.0),
	"stars": Color(1.0, 0.84, 0.54, 1.0),
	"tower": Color(1.0, 0.73, 0.40, 1.0),
}

# 从 docs/vera-ledger.html 的 paths 数组转出的本地矢量点阵（48x48 视框）
var _sigil_polylines: Array = []

# 34 颗固定种子的提灯浮尘
var _dust_seeds: Array[Dictionary] = []
var _time: float = 0.0
var _reduced_motion: bool = false
var _screen_rect := Rect2(0, 0, VIEW_W, VIEW_H)
var _top_lift: float = 0.0
var _bottom_lift: float = 0.0

var _vm: Dictionary = {}
var _last_node: String = ""
var _last_person: String = ""
var _scene_enter_t: float = 1.0
var _person_enter_t: float = 1.0
var _reward_t: float = 1.0
var _reward_active: bool = false
var _write_error_text: String = ""
var _toast_text: String = ""
var _toast_t: float = 0.0

# 滚动与触控状态
var _scroll_y: float = 0.0
var _scroll_max: float = 0.0
var _content_clip_rect := Rect2()
var _hits: Array[Dictionary] = []
var _press_id: String = ""
var _press_payload: Dictionary = {}
var _press_rect := Rect2()
var _press_start := Vector2.ZERO
var _press_is_scroll: bool = false
var _hover_id: String = ""
var _pointer_pos := Vector2(-999, -999)

# 校勘弹层状态
var _proofread_open: bool = false
var _proofread_cards: Array[String] = []
var _proofread_hits: Array[Dictionary] = []
var _proofread_press_id: String = ""

# 字体缓存
var _f_title: Font
var _f_bold: Font
var _f_body: Font
var _f_latin: Font
var _f_ink: Font

# 子节点用于温室色偏房间图和立绘底部羽化遮罩（保证极高视觉还原度）
var _room_sprite: Sprite2D
var _room_mat: ShaderMaterial
var _art_sprite: Sprite2D
var _art_mat: ShaderMaterial
var _front_canvas: Node2D
var _scroll_canvas: Node2D
var _scroll_clip: Control
var _chrome_canvas: Node2D

func _ready() -> void:
	z_index = 18
	_sigil_polylines = [
		[ # 0 鹿角
			PackedVector2Array([Vector2(18, 39), Vector2(16, 28), Vector2(10, 20), Vector2(12, 15), Vector2(17, 17), Vector2(22, 25), Vector2(26, 25), Vector2(31, 17), Vector2(36, 15), Vector2(38, 20), Vector2(32, 28), Vector2(30, 39), Vector2(24, 43), Vector2(18, 39)]),
			PackedVector2Array([Vector2(19, 21), Vector2(12, 12), Vector2(12, 4)]),
			PackedVector2Array([Vector2(12, 12), Vector2(6, 8), Vector2(5, 4)]),
			PackedVector2Array([Vector2(12, 12), Vector2(18, 6)]),
			PackedVector2Array([Vector2(29, 21), Vector2(36, 12), Vector2(36, 4)]),
			PackedVector2Array([Vector2(36, 12), Vector2(42, 8), Vector2(43, 4)]),
			PackedVector2Array([Vector2(36, 12), Vector2(30, 6)]),
			PackedVector2Array([Vector2(18, 30), Vector2(20, 32)]),
			PackedVector2Array([Vector2(30, 30), Vector2(28, 32)]),
			PackedVector2Array([Vector2(22, 38), Vector2(26, 38)]),
		],
		[ # 1 提灯
			PackedVector2Array([Vector2(18, 11), Vector2(19, 4), Vector2(24, 3), Vector2(29, 4), Vector2(30, 11)]),
			PackedVector2Array([Vector2(14, 16), Vector2(19, 10), Vector2(29, 10), Vector2(34, 16)]),
			PackedVector2Array([Vector2(11, 17), Vector2(37, 17), Vector2(33, 36), Vector2(15, 36), Vector2(11, 17)]),
			PackedVector2Array([Vector2(17, 18), Vector2(19, 36)]),
			PackedVector2Array([Vector2(31, 18), Vector2(29, 36)]),
			PackedVector2Array([Vector2(12, 40), Vector2(36, 40)]),
			PackedVector2Array([Vector2(21, 32), Vector2(20, 27), Vector2(25, 21), Vector2(24, 25), Vector2(27, 28), Vector2(27, 32), Vector2(21, 32)]),
		],
		[ # 2 羽毛
			PackedVector2Array([Vector2(5, 43), Vector2(33, 14)]),
			PackedVector2Array([Vector2(13, 35), Vector2(10, 24), Vector2(16, 14), Vector2(29, 8), Vector2(38, 5), Vector2(43, 5), Vector2(40, 15), Vector2(33, 20), Vector2(39, 19), Vector2(35, 25), Vector2(28, 29), Vector2(32, 30), Vector2(22, 36), Vector2(13, 35)]),
			PackedVector2Array([Vector2(22, 26), Vector2(24, 17)]),
			PackedVector2Array([Vector2(18, 31), Vector2(26, 30)]),
		],
	]
	_f_title = TarotRenderer.font_display_black()
	_f_bold = TarotRenderer.font_display_bold()
	_f_body = TarotRenderer.font_body_serif()
	_f_latin = TarotRenderer.font_latin_caps()
	_f_ink = load("res://assets/fonts/LXGWWenKaiLite-Medium.ttf") as Font
	if _f_ink == null:
		_f_ink = _f_body
	for i in range(34):
		_dust_seeds.append({
			"x": float((i * 37) % 99) / 100.0,
			"y": float((i * 23) % 104) / 100.0,
			"size": float(i % 3 + 1) * 1.65,
			"dur": float(7 + i % 8),
			"phase": fmod(float(i) * 3.1, 11.0),
		})

	# 底层背景房间图（支持青绿温室色偏与底部羽化遮罩）
	var room_shader := Shader.new()
	room_shader.code = """
shader_type canvas_item;
uniform float hue_shift = 0.0;
uniform float sat_mult = 0.86;
uniform float bright_mult = 0.84;
uniform float fade_start = 0.56;
uniform float fade_end = 0.99;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0/3.0, 2.0/3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}
vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 hsv = rgb2hsv(tex.rgb);
	hsv.x = fract(hsv.x + hue_shift);
	hsv.y = clamp(hsv.y * sat_mult, 0.0, 1.0);
	hsv.z = clamp(hsv.z * bright_mult, 0.0, 1.0);
	float a = tex.a * (1.0 - smoothstep(fade_start, fade_end, UV.y));
	COLOR = vec4(hsv2rgb(hsv), a);
}
"""
	_room_mat = ShaderMaterial.new()
	_room_mat.shader = room_shader
	_room_sprite = Sprite2D.new()
	_room_sprite.centered = true
	_room_sprite.material = _room_mat
	_room_sprite.z_index = 1
	add_child(_room_sprite)

	# 人物立绘（底部平滑羽化融入黑底 + 可选右下角裁切避开背景多余小件）
	var art_shader := Shader.new()
	art_shader.code = """
shader_type canvas_item;
uniform float fade_start = 0.56;
uniform float fade_end = 0.84;
uniform float clip_br = 0.0;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float mask = 1.0 - smoothstep(fade_start, fade_end, UV.y);
	if (clip_br > 0.5 && UV.x > 0.78 && UV.y > 0.82) {
		mask = 0.0;
	}
	COLOR = vec4(tex.rgb, tex.a * mask);
}
"""
	_art_mat = ShaderMaterial.new()
	_art_mat.shader = art_shader
	_art_sprite = Sprite2D.new()
	_art_sprite.centered = true
	_art_sprite.material = _art_mat
	_art_sprite.z_index = 3
	add_child(_art_sprite)

	# 舞台装饰层（星盘、光晕、浮尘、红纸带、翻牌奖励）
	_front_canvas = Node2D.new()
	_front_canvas.z_index = 4
	_front_canvas.draw.connect(_draw_stage_decor)
	add_child(_front_canvas)

	# 中央可裁剪滚动正文区
	_scroll_clip = Control.new()
	_scroll_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_clip.clip_contents = true
	_scroll_clip.z_index = 5
	add_child(_scroll_clip)

	_scroll_canvas = Node2D.new()
	_scroll_canvas.draw.connect(_draw_scroll_content)
	_scroll_clip.add_child(_scroll_canvas)

	# 顶层框架层（金线角花、顶部栏、底部固定按钮、Toast）
	_chrome_canvas = Node2D.new()
	_chrome_canvas.z_index = 6
	_chrome_canvas.draw.connect(_draw_chrome)
	add_child(_chrome_canvas)

func set_layout_metrics(screen_rect: Rect2, top_lift: float, bottom_lift: float, reduced_motion: bool) -> void:
	_screen_rect = screen_rect
	_top_lift = top_lift
	_bottom_lift = bottom_lift
	_reduced_motion = reduced_motion
	_redraw_all()

func set_view_model(vm: Dictionary, keep_scroll_if_same_node: bool = false) -> void:
	var new_node := str(vm.get("node", "opening"))
	var new_person := str(vm.get("person", "owl"))
	var same_node := (new_node == _last_node and keep_scroll_if_same_node)
	_vm = vm.duplicate(true)
	if not same_node:
		_scroll_y = 0.0
		_scene_enter_t = 1.0 if _reduced_motion else 0.0
	if new_person != _last_person:
		_last_person = new_person
		_person_enter_t = 1.0 if _reduced_motion else 0.0
	if str(vm.get("reward_card", "")) != "" and not same_node:
		_reward_active = true
		_reward_t = 1.0 if _reduced_motion else 0.0
	elif str(vm.get("reward_card", "")) == "":
		_reward_active = false
		_reward_t = 1.0
	_last_node = new_node
	_redraw_all()

func set_write_error(err_msg: String) -> void:
	_write_error_text = err_msg
	_redraw_all()

func show_toast(msg: String) -> void:
	_toast_text = msg
	_toast_t = 2.0
	_redraw_all()

func snap_animations() -> void:
	_scene_enter_t = 1.0
	_person_enter_t = 1.0
	_reward_t = 1.0
	_press_id = ""
	_press_is_scroll = false
	_redraw_all()

func is_reward_flip_finished() -> bool:
	return not _reward_active or _reward_t >= 1.0

func get_hit_items() -> Array[Dictionary]:
	# 供自动化测试或布局校验检查所见即所点
	return _hits.duplicate(true)

func get_scroll_state() -> Dictionary:
	return {"scroll_y": _scroll_y, "scroll_max": _scroll_max, "clip_rect": _content_clip_rect}

func get_last_layout_snapshot() -> Dictionary:
	return {
		"node": _last_node,
		"stage_bottom": _compute_layout().get("stage_bottom", 0.0),
		"actions_top": _compute_layout().get("actions_top", 0.0),
		"scroll_max": _scroll_max,
		"hit_count": _hits.size(),
	}

func _process(delta: float) -> void:
	if not visible:
		return
	var dt := clampf(delta, 0.0, 0.05)
	_time += dt
	if _scene_enter_t < 1.0:
		_scene_enter_t = minf(1.0, _scene_enter_t + dt / 0.36)
	if _person_enter_t < 1.0:
		_person_enter_t = minf(1.0, _person_enter_t + dt / 0.50)
	if _reward_active and _reward_t < 1.0:
		_reward_t = minf(1.0, _reward_t + dt / 1.08)
	if _toast_t > 0.0:
		_toast_t = maxf(0.0, _toast_t - dt)
	_redraw_all()

func _redraw_all() -> void:
	_update_sprites_and_layout()
	queue_redraw()
	if _front_canvas != null:
		_front_canvas.queue_redraw()
	if _scroll_canvas != null:
		_scroll_canvas.queue_redraw()
	if _chrome_canvas != null:
		_chrome_canvas.queue_redraw()

# ── 输入处理（按下 / 滑动滚动防误触 / 移出取消 / 松开提交）──────────────────
func handle_pointer_down(pos: Vector2) -> bool:
	if not visible or _vm.is_empty():
		return false
	_pointer_pos = pos
	_press_id = ""
	_press_payload = {}
	_press_is_scroll = false
	_press_start = pos

	# 若正在播翻牌奖励且点击舞台，直接补齐终态（不跳过发奖）
	if _reward_active and _reward_t < 0.96 and pos.y < _compute_layout()["stage_bottom"]:
		_reward_t = 1.0
		_redraw_all()
		return true

	# 从后往前查命中列表（顶部固定栏和按钮优先于滚动区）
	for i in range(_hits.size() - 1, -1, -1):
		var h: Dictionary = _hits[i]
		var r: Rect2 = h["rect"]
		if r.has_point(pos):
			if bool(h.get("disabled", false)):
				return true
			if bool(h.get("in_scroll", false)) and not _content_clip_rect.has_point(pos):
				continue
			_press_id = str(h["id"])
			_press_payload = h.get("payload", {})
			_press_rect = r
			_redraw_all()
			return true

	# 在可滚动正文区域空白处按下，准备拖动滚动
	if _scroll_max > 0.5 and _content_clip_rect.has_point(pos):
		_press_is_scroll = true
		return true
	return true

func handle_pointer_move(pos: Vector2) -> void:
	if not visible:
		return
	_pointer_pos = pos
	if (_press_id != "" or _press_is_scroll) and _scroll_max > 0.5 and _content_clip_rect.has_point(_press_start):
		var dy := pos.y - _press_start.y
		if absf(dy) > SCROLL_DRAG_THRESHOLD:
			# 触发滑动后立即取消按压点击，松手不会误触发点击！
			_press_is_scroll = true
			_press_id = ""
			_scroll_y = clampf(_scroll_y - dy, 0.0, _scroll_max)
			_press_start = pos
			_redraw_all()
			return
	if _press_id != "":
		if not _press_rect.grow(PRESS_CANCEL_PX).has_point(pos):
			_press_id = ""
			_redraw_all()
	_hover_id = ""
	for i in range(_hits.size() - 1, -1, -1):
		var h: Dictionary = _hits[i]
		if (h["rect"] as Rect2).has_point(pos) and not bool(h.get("disabled", false)):
			if bool(h.get("in_scroll", false)) and not _content_clip_rect.has_point(pos):
				continue
			_hover_id = str(h["id"])
			break

func handle_pointer_up(pos: Vector2) -> bool:
	if not visible:
		return false
	_pointer_pos = pos
	if _press_is_scroll:
		_press_is_scroll = false
		_press_id = ""
		return true
	var fired_id := _press_id
	var fired_payload := _press_payload
	var fired_rect := _press_rect
	_press_id = ""
	_press_payload = {}
	if fired_id != "" and fired_rect.grow(PRESS_CANCEL_PX).has_point(pos):
		_redraw_all()
		action_triggered.emit(fired_id, fired_payload)
		return true
	_redraw_all()
	return false

func cancel_pointer() -> void:
	_press_id = ""
	_press_is_scroll = false
	_redraw_all()

# ── 布局计算（所有绘制与命中热区共用同一份结果）──────────────────────────────
func _measure_block_heights(blocks: Array) -> Dictionary:
	var heights: Array[float] = []
	var total := 0.0
	var max_text_w := VIEW_W - 88.0

	# 地点行 + 标题 + 分隔纹
	var title_str := str(_vm.get("title", ""))
	var title_h := 56.0
	if _f_title != null and _f_title.get_string_size(title_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x > VIEW_W - 92.0:
		title_h = 52.0
	var header_h := 32.0 + title_h + 38.0
	total += header_h

	for b_v in blocks:
		var b: Dictionary = b_v
		var btype := str(b.get("type", ""))
		var h := 0.0
		match btype:
			"quote":
				var ql := _wrap_lines(str(b.get("text", "")), _f_ink, 29, max_text_w - 16.0)
				h = float(ql.size()) * 42.0 + 18.0
			"para":
				var pl := _wrap_lines(str(b.get("text", "")), _f_ink, 27, max_text_w - 20.0)
				h = float(pl.size()) * 39.0 + 16.0
			"ledger":
				h = 240.0
			"paper":
				var p_lines: Array = b.get("lines", [])
				var wrapped_cnt := 0
				for ln in p_lines:
					wrapped_cnt += _wrap_lines(str(ln), _f_ink, 26, VIEW_W - 188.0).size()
				h = 62.0 + float(maxi(1, wrapped_cnt)) * 39.0 + 48.0
			"sigils":
				h = 188.0
			"row":
				h = 52.0
			"note":
				var nl := _wrap_lines(str(b.get("text", "")), _f_body, 22, max_text_w - 16.0)
				h = float(nl.size()) * 32.0 + 16.0
			"highlight":
				var hl := _wrap_lines(str(b.get("text", "")), _f_bold, 25, max_text_w - 16.0)
				h = float(hl.size()) * 36.0 + 20.0
			"rule":
				var sub_s := str(b.get("sub", ""))
				var sub_h := 0.0
				if sub_s != "":
					sub_h = float(_wrap_lines(sub_s, _f_body, 22, VIEW_W - 200.0).size()) * 30.0 + 4.0
				var title_lines := _wrap_lines(str(b.get("title", "")), _f_ink, 25, VIEW_W - 200.0).size()
				h = maxf(96.0, float(title_lines) * 34.0 + sub_h + 34.0) + 18.0
			"cards":
				h = 288.0
		heights.append(h)
		total += h

	return {"header_h": header_h, "block_heights": heights, "total_h": total}

func _measure_actions_height(actions: Array) -> float:
	if actions.is_empty():
		return 0.0
	var all_links := actions.size() > 1
	for a_v in actions:
		if str((a_v as Dictionary).get("style", "normal")) != "link":
			all_links = false
			break
	if all_links:
		return 64.0
	var h := 0.0
	for i in range(actions.size()):
		var st := str((actions[i] as Dictionary).get("style", "normal"))
		if st == "primary":
			h += 82.0
		elif st == "normal":
			h += 74.0
		else:
			h += 50.0
		if i < actions.size() - 1:
			h += 6.0
	return h

func _compute_layout() -> Dictionary:
	var vis_top := _screen_rect.position.y + _top_lift
	var vis_bot := _screen_rect.end.y - _bottom_lift
	var vis_h := maxf(480.0, vis_bot - vis_top)
	var header_bar_h := 74.0
	var actions: Array = _vm.get("actions", [])
	var blocks: Array = _vm.get("blocks", [])
	var measured := _measure_block_heights(blocks)
	var content_h := float(measured["total_h"])
	var actions_h := _measure_actions_height(actions)
	var err_h := 56.0 if _write_error_text != "" else 0.0
	var bot_pad := 28.0
	var actions_top := vis_bot - bot_pad - actions_h
	var err_top := actions_top - err_h

	var min_stage := clampf(vis_h * 0.25, 220.0, 340.0)
	var max_stage := clampf(vis_h * 0.44, 340.0, 520.0)
	if _reward_active:
		max_stage = clampf(vis_h * 0.46, 380.0, 540.0)
	var ideal_stage := err_top - vis_top - content_h - 14.0
	var stage_h := clampf(ideal_stage, min_stage, max_stage)
	var stage_bottom := vis_top + stage_h
	var clip_rect := Rect2(0.0, stage_bottom - 4.0, VIEW_W, maxf(80.0, err_top - (stage_bottom - 4.0) - 8.0))
	var max_scroll := maxf(0.0, content_h - clip_rect.size.y)

	return {
		"vis_top": vis_top,
		"vis_bot": vis_bot,
		"vis_h": vis_h,
		"header_bar_h": header_bar_h,
		"stage_top": vis_top,
		"stage_bottom": stage_bottom,
		"stage_h": stage_h,
		"clip_rect": clip_rect,
		"content_h": content_h,
		"max_scroll": max_scroll,
		"actions_top": actions_top,
		"actions_h": actions_h,
		"err_top": err_top,
		"err_h": err_h,
		"measured": measured,
	}

func _update_sprites_and_layout() -> void:
	if _vm.is_empty():
		return
	var lay := _compute_layout()
	var stage_h: float = float(lay["stage_h"])
	var stage_top: float = float(lay["stage_top"])
	var stage_bottom: float = float(lay["stage_bottom"])
	_content_clip_rect = lay["clip_rect"]
	_scroll_max = float(lay["max_scroll"])
	_scroll_y = clampf(_scroll_y, 0.0, _scroll_max)

	if _scroll_clip != null:
		_scroll_clip.position = _content_clip_rect.position
		_scroll_clip.size = _content_clip_rect.size

	# 1. 房间背景图
	var room := str(_vm.get("room", "library"))
	var room_tex := TarotRenderer.get_tex(str(ROOM_BG_PATHS.get(room, ROOM_BG_PATHS["library"])))
	if _room_sprite != null and room_tex != null:
		_room_sprite.texture = room_tex
		var tw := float(room_tex.get_width())
		var th := float(room_tex.get_height())
		var target_h := maxf(stage_h + 120.0, 520.0)
		var sc := maxf((VIEW_W + 40.0) / maxf(1.0, tw), target_h / maxf(1.0, th))
		_room_sprite.scale = Vector2(sc, sc)
		_room_sprite.position = Vector2(VIEW_W * 0.5, stage_top + target_h * 0.36)
		if _room_mat != null:
			if room == "glass":
				_room_mat.set_shader_parameter("hue_shift", -0.105) # ~-38deg 翡翠青绿
				_room_mat.set_shader_parameter("sat_mult", 1.18)
				_room_mat.set_shader_parameter("bright_mult", 0.62 if _reward_active else 0.88)
			else:
				_room_mat.set_shader_parameter("hue_shift", 0.0)
				_room_mat.set_shader_parameter("sat_mult", 0.92)
				_room_mat.set_shader_parameter("bright_mult", 0.95)
			_room_mat.set_shader_parameter("fade_start", 0.48)
			_room_mat.set_shader_parameter("fade_end", 0.92)

	# 2. 人物立绘（奖励翻牌期隐藏立绘）
	var person := str(_vm.get("person", "owl"))
	if _art_sprite != null:
		if _reward_active:
			_art_sprite.visible = false
		else:
			var ptex := TarotRenderer.get_tex("res://assets/units/%s.png" % person)
			_art_sprite.visible = ptex != null
			if ptex != null:
				_art_sprite.texture = ptex
				var pw := float(ptex.get_width())
				var ph := float(ptex.get_height())
				var desired_h := stage_h * 1.24
				if person == "stag" or person == "knight" or person == "storm_eagle" or person == "prophet":
					desired_h = stage_h * 1.08
				var psc := desired_h / maxf(1.0, ph)
				# 保持头/夜枭/提灯居中偏右完整露出，不压顶栏
				if psc * pw > VIEW_W * 0.98:
					psc = (VIEW_W * 0.98) / maxf(1.0, pw)
				_art_sprite.scale = Vector2(psc, psc)
				var enter_u := _ease_out_cubic(_person_enter_t)
				var offset_x := (1.0 - enter_u) * -18.0
				var cx := VIEW_W * (0.54 if person == "owl" else 0.52) + offset_x
				var cy := stage_top + stage_h * 0.55
				_art_sprite.position = Vector2(cx, cy)
				_art_sprite.modulate = Color(1.0, 1.0, 1.0, lerpf(0.15, 1.0, enter_u))
				if _art_mat != null:
					_art_mat.set_shader_parameter("fade_start", 0.52 if person == "owl" else 0.50)
					_art_mat.set_shader_parameter("fade_end", 0.80 if person == "owl" else 0.82)
					_art_mat.set_shader_parameter("clip_br", 1.0 if person == "owl" else 0.0)

# ── 主画布（暗黑渐变底 + 齿轮暗纹）───────────────────────────────────────────
func _draw() -> void:
	if _vm.is_empty():
		return
	var sr := _screen_rect.grow(16.0)
	draw_rect(sr, COL_BG_DARK, true)
	var room := str(_vm.get("room", "library"))
	var glow_tex := VfxTextures.soft_glow()
	if glow_tex != null:
		var bg_tint := Color(0.18, 0.25, 0.27, 0.72) if room == "glass" else (Color(0.20, 0.16, 0.24, 0.55) if room == "stars" else Color(0.22, 0.18, 0.21, 0.52))
		draw_texture_rect(glow_tex, Rect2(VIEW_W * 0.5 - 520.0, 100.0, 1040.0, 960.0), false, bg_tint)

	# 齿轮暗纹
	var gear_tex := TarotRenderer.get_tex("res://assets/ui/race_clockwork_bg.png")
	if gear_tex != null:
		var gh := maxf(VIEW_H * 0.76, _screen_rect.size.y * 0.72)
		var gw := gh * float(gear_tex.get_width()) / maxf(1.0, float(gear_tex.get_height()))
		draw_texture_rect(gear_tex, Rect2(VIEW_W * 0.5 - gw * 0.42, _screen_rect.end.y - gh * 0.88, gw, gh), false, Color(1.0, 1.0, 1.0, 0.12))

# ── 舞台装饰层（星盘、暖光、浮尘、红纸带铭牌、翻牌奖励）──────────────────────
func _draw_stage_decor() -> void:
	if _vm.is_empty():
		return
	var ci: CanvasItem = _front_canvas
	var lay := _compute_layout()
	var stage_top: float = float(lay["stage_top"])
	var stage_h: float = float(lay["stage_h"])
	var stage_bottom: float = float(lay["stage_bottom"])
	var room := str(_vm.get("room", "library"))
	var person := str(_vm.get("person", "owl"))
	var tint: Color = Color(1.0, 0.81, 0.49, 1.0) if _reward_active else ROOM_TINTS.get(room, ROOM_TINTS["library"])

	# 顶部暗幕渐隐，让顶部文字清晰
	var c0 := Color(0.02, 0.024, 0.035, 0.90)
	var c1 := Color(0.02, 0.024, 0.035, 0.0)
	ci.draw_polygon(
		PackedVector2Array([Vector2(_screen_rect.position.x, stage_top - 40.0), Vector2(_screen_rect.end.x, stage_top - 40.0), Vector2(_screen_rect.end.x, stage_top + 118.0), Vector2(_screen_rect.position.x, stage_top + 118.0)]),
		PackedColorArray([c0, c0, c1, c1])
	)

	# 星盘表盘（SVG #dial 矢量化还原）
	var dial_c := Vector2(VIEW_W * 0.50, stage_top + stage_h * (0.49 if _reward_active else 0.43))
	var dial_r := minf(VIEW_W * 0.36, stage_h * (0.44 if _reward_active else 0.42))
	_draw_astrolabe_dial(ci, dial_c, dial_r, Color(tint.r, tint.g, tint.b, 0.48))

	# 提灯暖光 + 浮尘
	var glow_tex := VfxTextures.soft_glow()
	if not _reward_active and glow_tex != null:
		var pulse := 1.0 if _reduced_motion else (0.94 + 0.08 * sin(_time * 2.1))
		if person == "owl":
			var lamp := Vector2(VIEW_W * 0.72, stage_top + stage_h * 0.43)
			var lr := stage_h * 0.78 * pulse
			ci.draw_texture_rect(glow_tex, Rect2(lamp - Vector2(lr, lr) * 0.5, Vector2(lr, lr)), false, Color(1.0, 0.78, 0.40, 0.68))
			var lr2 := stage_h * 0.36 * pulse
			ci.draw_texture_rect(glow_tex, Rect2(lamp - Vector2(lr2, lr2) * 0.5, Vector2(lr2, lr2)), false, Color(1.0, 0.93, 0.72, 0.55))
		elif person == "stag":
			var lamp_s := Vector2(VIEW_W * 0.48, stage_top + stage_h * 0.52)
			var lrs := stage_h * 0.50 * pulse
			ci.draw_texture_rect(glow_tex, Rect2(lamp_s - Vector2(lrs, lrs) * 0.5, Vector2(lrs, lrs)), false, Color(0.51, 1.0, 0.87, 0.38))
		elif person == "prophet":
			var lamp_p := Vector2(VIEW_W * 0.62, stage_top + stage_h * 0.58)
			var lrp := stage_h * 0.48 * pulse
			ci.draw_texture_rect(glow_tex, Rect2(lamp_p - Vector2(lrp, lrp) * 0.5, Vector2(lrp, lrp)), false, Color(1.0, 0.84, 0.52, 0.40))

	# 浮尘粒子（34 颗）
	for m in _dust_seeds:
		var progress := 0.5 if _reduced_motion else fposmod((_time + float(m["phase"])) / float(m["dur"]), 1.0)
		var mx := VIEW_W * float(m["x"]) + progress * 24.0
		var my := stage_top + stage_h * (0.12 + 0.78 * float(m["y"])) + lerpf(42.0, -78.0, progress)
		if my < stage_top + 14.0 or my > stage_bottom - 12.0:
			continue
		var ma := 0.45 if _reduced_motion else sin(progress * PI) * 0.72
		var mr := float(m["size"])
		ci.draw_circle(Vector2(mx, my), mr * 1.9, Color(tint.r, tint.g, tint.b, ma * 0.32))
		ci.draw_circle(Vector2(mx, my), mr * 0.85, Color(1.0, 0.96, 0.82, ma))

	# 舞台底部暗幕融边（避免立绘下边缘硬切）
	var f0 := Color(COL_BG_DARK.r, COL_BG_DARK.g, COL_BG_DARK.b, 0.0)
	var f1 := Color(COL_BG_DARK.r, COL_BG_DARK.g, COL_BG_DARK.b, 0.96)
	ci.draw_polygon(
		PackedVector2Array([Vector2(_screen_rect.position.x, stage_bottom - 88.0), Vector2(_screen_rect.end.x, stage_bottom - 88.0), Vector2(_screen_rect.end.x, stage_bottom + 24.0), Vector2(_screen_rect.position.x, stage_bottom + 24.0)]),
		PackedColorArray([f0, f0, f1, f1])
	)

	# 奖励翻牌演出：牌背 → 绕局部 Y 轴翻面 → 三眼鹿正面 + 斜向金光
	if _reward_active:
		_draw_reward_card_reveal(ci, Vector2(VIEW_W * 0.5, stage_top + stage_h * 0.53), stage_h * 0.76)
		return

	# 左下红纸带人物铭牌（旋转 -2°，避开脸与持物）
	var pinfo: Dictionary = VeraStory.PORTRAITS.get(person, VeraStory.PORTRAITS["owl"])
	var banner_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_red_ribbon_banner.png")
	var bw := 336.0
	var bh := 78.0
	var bc := Vector2(26.0 + bw * 0.5, stage_bottom - bh * 0.5 - 24.0)
	ci.draw_set_transform(bc, deg_to_rad(-2.2), Vector2.ONE)
	if banner_tex != null:
		ci.draw_texture_rect(banner_tex, Rect2(-bw * 0.5 + 3.0, -bh * 0.5 + 6.0, bw, bh), false, Color(0.0, 0.0, 0.0, 0.45))
		ci.draw_texture_rect(banner_tex, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false, Color(0.72, 0.66, 0.66, 0.98))
	else:
		ci.draw_rect(Rect2(-bw * 0.5, -bh * 0.5, bw, bh), Color(0.45, 0.10, 0.12, 0.95), true)
	TarotRenderer.draw_text_fit(ci, _f_latin, Vector2(0.0, -13.0), str(pinfo["en"]), bw - 36.0, 16, Color(1.0, 0.89, 0.67, 0.96), 12, 0.6)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, Vector2(0.0, 14.5), str(pinfo["label"]), bw - 28.0, 23, Color(0.26, 0.06, 0.04, 0.85), 17, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, Vector2(0.0, 13.0), str(pinfo["label"]), bw - 28.0, 23, Color(1.0, 0.95, 0.84, 1.0), 17, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_reward_card_reveal(ci: CanvasItem, center: Vector2, card_h: float) -> void:
	var card_w := card_h * (2.0 / 3.0)
	var u := 1.0 if _reduced_motion else clampf(_reward_t, 0.0, 1.0)

	# 放射金光
	var glow_tex := VfxTextures.soft_glow()
	var flare_a := 0.72 if _reduced_motion else (clampf(u / 0.5, 0.0, 1.0) * lerpf(1.0, 0.68, clampf((u - 0.5) / 0.5, 0.0, 1.0)))
	if glow_tex != null:
		var gs := card_h * 1.9
		ci.draw_texture_rect(glow_tex, Rect2(center - Vector2(gs, gs) * 0.5, Vector2(gs, gs)), false, Color(1.0, 0.79, 0.42, 0.62 * flare_a))
	for ri in range(18):
		var ang := float(ri) * TAU / 18.0 + (0.0 if _reduced_motion else _time * 0.08)
		var r0 := card_h * 0.16
		var r1 := card_h * 0.72
		var da := 0.055 if ri % 2 == 0 else 0.035
		ci.draw_colored_polygon(
			PackedVector2Array([
				center + Vector2(cos(ang - da), sin(ang - da)) * r0,
				center + Vector2(cos(ang - da * 1.8), sin(ang - da * 1.8)) * r1,
				center + Vector2(cos(ang + da * 1.8), sin(ang + da * 1.8)) * r1,
				center + Vector2(cos(ang + da), sin(ang + da)) * r0,
			]),
			Color(1.0, 0.85, 0.50, 0.11 * flare_a)
		)

	# 牌背 -> 局部 Y 轴翻到正面 -> 静止微倾 -3°
	var yaw_deg := 180.0
	var z_rot := deg_to_rad(-2.5)
	var scale_v := 1.0
	var alpha_v := 1.0
	if _reduced_motion:
		alpha_v = smoothstep(0.0, 1.0, clampf(_scene_enter_t * 2.0, 0.0, 1.0))
	else:
		var ease_u := 1.0 - pow(1.0 - u, 3.0)
		yaw_deg = smoothstep(0.08, 0.90, u) * 180.0
		z_rot = lerpf(deg_to_rad(-7.0), deg_to_rad(-2.5), ease_u)
		scale_v = lerpf(0.76, 1.0, ease_u)

	var proj := CardDealMotion.eval_yaw_projection(yaw_deg)
	var sx := float(proj["scale_x"]) * scale_v
	var face_up := bool(proj["face_up"])
	var edge_w := float(proj["edge_weight"])

	ci.draw_set_transform(center, z_rot, Vector2(sx, scale_v))
	var r := Rect2(-card_w * 0.5, -card_h * 0.5, card_w, card_h)
	ci.draw_rect(Rect2(r.position + Vector2(0.0, 10.0), r.size).grow(3.0), Color(0.0, 0.0, 0.0, 0.45 * alpha_v), true)
	if face_up:
		var base_t := TarotRenderer.get_tex("res://assets/ui/card_base_t1.png")
		var stag_t := TarotRenderer.get_tex("res://assets/units/stag.png")
		if base_t != null:
			ci.draw_texture_rect(base_t, r, false, Color(1.0, 1.0, 1.0, alpha_v))
		else:
			ci.draw_rect(r, Color("d8ccb4"), true)
		if stag_t != null:
			_draw_tex_contain(ci, stag_t, Rect2(r.position.x + 8.0, r.position.y + 8.0, r.size.x - 16.0, r.size.y * 0.85), Color(1.0, 1.0, 1.0, alpha_v))
		TarotRenderer.draw_text_heavy_fit(ci, _f_bold, Vector2(0.0, r.end.y - card_h * 0.06), "三眼鹿", card_w - 28.0, 26, Color(0.29, 0.16, 0.07, alpha_v), 18, 0.0)
		# 斜向金光扫过（0.48..0.96）
		if not _reduced_motion and u >= 0.46 and u <= 0.98:
			var gu := clampf((u - 0.46) / 0.52, 0.0, 1.0)
			var gx := lerpf(-card_w * 0.75, card_w * 0.75, gu)
			var half_band := card_w * 0.20
			var poly := PackedVector2Array([
				Vector2(clampf(gx - half_band, r.position.x, r.end.x), r.position.y),
				Vector2(clampf(gx + half_band, r.position.x, r.end.x), r.position.y),
				Vector2(clampf(gx + half_band - 34.0, r.position.x, r.end.x), r.end.y),
				Vector2(clampf(gx - half_band - 34.0, r.position.x, r.end.x), r.end.y),
			])
			ci.draw_colored_polygon(poly, Color(1.0, 0.97, 0.82, sin(gu * PI) * 0.58))
	else:
		var back_t := TarotRenderer.get_tex("res://assets/ui/card_back.png")
		if back_t != null:
			ci.draw_texture_rect(back_t, r, false, Color(1.0, 1.0, 1.0, alpha_v))
		else:
			ci.draw_rect(r, Color("1f1916"), true)
	ci.draw_rect(r, Color(0.91, 0.74, 0.46, alpha_v), false, 3.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if edge_w > 0.05:
		CardDealMotion.draw_thin_metallic_edge(ci, center, z_rot, card_h, scale_v, edge_w, COL_GOLD_BRIGHT, alpha_v)

# ── 中央滚动正文区 ────────────────────────────────────────────────────────────
func _draw_scroll_content() -> void:
	if _vm.is_empty():
		return
	var ci: CanvasItem = _scroll_canvas
	var lay := _compute_layout()
	var measured: Dictionary = lay["measured"]
	var block_heights: Array = measured["block_heights"]
	var clip_pos: Vector2 = _content_clip_rect.position
	var fade_a := 1.0 if _reduced_motion else lerpf(0.18, 1.0, _ease_out_cubic(_scene_enter_t))
	var slide_y := 0.0 if _reduced_motion else (1.0 - _ease_out_cubic(_scene_enter_t)) * 10.0
	ci.modulate = Color(1.0, 1.0, 1.0, fade_a)

	# 清除旧滚动命中项，准备重填
	var non_scroll_hits: Array[Dictionary] = []
	for h in _hits:
		if not bool(h.get("in_scroll", false)):
			non_scroll_hits.append(h)
	_hits = non_scroll_hits

	var y := -_scroll_y + slide_y + 4.0

	# 地点行
	var area := str(_vm.get("area", ""))
	var section := str(_vm.get("section", ""))
	var place_y := y + 14.0
	TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(VIEW_W * 0.5, place_y), "%s　✦　%s" % [area, section], VIEW_W - 220.0, 22, Color(0.83, 0.69, 0.47, 0.96), 18, 0.8)
	var pw := _f_bold.get_string_size("%s　✦　%s" % [area, section], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var lw_l := maxf(48.0, (VIEW_W * 0.5 - pw * 0.5 - 24.0) - 96.0)
	_draw_fade_line(ci, Vector2(VIEW_W * 0.5 - pw * 0.5 - 16.0 - lw_l, place_y), Vector2(VIEW_W * 0.5 - pw * 0.5 - 16.0, place_y), Color(0.76, 0.60, 0.35, 0.80), false)
	_draw_fade_line(ci, Vector2(VIEW_W * 0.5 + pw * 0.5 + 16.0, place_y), Vector2(VIEW_W * 0.5 + pw * 0.5 + 16.0 + lw_l, place_y), Color(0.76, 0.60, 0.35, 0.80), true)
	y += 34.0

	# 鎏金标题（46–54px）
	var title := str(_vm.get("title", ""))
	var title_y := y + 28.0
	TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, title_y + 2.5), title, VIEW_W - 84.0, 50, Color(0.05, 0.03, 0.01, 0.78), 38, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, title_y), title, VIEW_W - 84.0, 50, COL_GOLD, 38, 0.0)
	y += 56.0

	# 分隔纹（SVG #ornament）
	_draw_ornament_divider(ci, Vector2(VIEW_W * 0.5, y + 14.0), VIEW_W - 140.0, Color(0.80, 0.62, 0.34, 0.92))
	y += 36.0

	# 正文块
	var blocks: Array = _vm.get("blocks", [])
	for bi in range(blocks.size()):
		var b: Dictionary = blocks[bi]
		var bh := float(block_heights[bi])
		var btype := str(b.get("type", ""))
		match btype:
			"quote":
				var ql := _wrap_lines(str(b.get("text", "")), _f_ink, 29, VIEW_W - 104.0)
				for li in range(ql.size()):
					TarotRenderer.draw_text_outlined(ci, _f_ink, Vector2(VIEW_W * 0.5, y + 22.0 + float(li) * 42.0), ql[li], 29, COL_QUOTE, Color(0.02, 0.02, 0.04, 0.85), 1.6)
			"para":
				var pl := _wrap_lines(str(b.get("text", "")), _f_ink, 27, VIEW_W - 108.0)
				for li in range(pl.size()):
					TarotRenderer.draw_text_outlined(ci, _f_ink, Vector2(VIEW_W * 0.5, y + 20.0 + float(li) * 39.0), pl[li], 27, COL_BODY, Color(0.02, 0.02, 0.04, 0.82), 1.3)
			"ledger":
				_draw_ledger_paper(ci, Rect2(64.0, y + 10.0, VIEW_W - 128.0, 214.0), clip_pos, str(b.get("action", "to_ink")))
			"paper":
				_draw_note_paper(ci, Rect2(64.0, y + 10.0, VIEW_W - 128.0, bh - 24.0), str(b.get("heading", "")), b.get("lines", []))
			"sigils":
				_draw_sigils_row(ci, y + 8.0, b.get("selected", []), clip_pos)
			"row":
				var ly := y + 28.0
				var left_s := str(b.get("left", ""))
				var right_s := str(b.get("right", ""))
				_draw_left_text(ci, _f_bold, Vector2(64.0, ly), left_s, 23, COL_GOLD)
				var rw := _f_bold.get_string_size(right_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
				_draw_left_text(ci, _f_bold, Vector2(VIEW_W - 64.0 - rw, ly), right_s, 22, COL_FAINT)
			"note":
				var nl := _wrap_lines(str(b.get("text", "")), _f_body, 22, VIEW_W - 104.0)
				for li in range(nl.size()):
					TarotRenderer.draw_text_outlined(ci, _f_body, Vector2(VIEW_W * 0.5, y + 16.0 + float(li) * 32.0), nl[li], 22, COL_FAINT, Color(0.02, 0.02, 0.04, 0.78), 1.0)
			"highlight":
				var hl := _wrap_lines(str(b.get("text", "")), _f_bold, 25, VIEW_W - 104.0)
				var glow_tex := VfxTextures.soft_glow()
				if glow_tex != null:
					ci.draw_texture_rect(glow_tex, Rect2(VIEW_W * 0.5 - 260.0, y - 14.0, 520.0, bh + 28.0), false, Color(0.95, 0.76, 0.38, 0.16))
				for li in range(hl.size()):
					TarotRenderer.draw_text_outlined(ci, _f_bold, Vector2(VIEW_W * 0.5, y + 20.0 + float(li) * 36.0), hl[li], 25, COL_GOLD_BRIGHT, Color(0.04, 0.02, 0.01, 0.90), 1.4)
			"rule":
				_draw_rule_box(ci, Rect2(44.0, y + 8.0, VIEW_W - 88.0, bh - 16.0), str(b.get("icon", "hourglass")), str(b.get("title", "")), str(b.get("sub", "")))
			"cards":
				_draw_opening_cards_row(ci, y + 16.0, b.get("cards", []), bool(b.get("editable", false)), int(b.get("selected_slot", -1)), clip_pos)
		y += bh

func _draw_ledger_paper(ci: CanvasItem, r: Rect2, clip_pos: Vector2, action_id: String) -> void:
	var paper_tex := TarotRenderer.get_tex("res://assets/ui/ui_polaroid_photo_frame.png")
	var wax_tex := TarotRenderer.get_tex("res://assets/ui/ui_wax_seal_crimson.png")
	var c := r.get_center()

	# 后层叠纸（+3.2° 偏暗泛黄）
	ci.draw_set_transform(c + Vector2(2.0, 4.0), deg_to_rad(2.8), Vector2(0.99, 1.03))
	if paper_tex != null:
		ci.draw_texture_rect(paper_tex, Rect2(-r.size * 0.5 + Vector2(2.0, 7.0), r.size), false, Color(0.0, 0.0, 0.0, 0.45))
		ci.draw_texture_rect(paper_tex, Rect2(-r.size * 0.5, r.size), false, Color(0.72, 0.63, 0.50, 0.96))
	else:
		ci.draw_rect(Rect2(-r.size * 0.5, r.size), Color("b8a586"), true)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 前层账簿（-1.4°）
	var rot := deg_to_rad(-1.4)
	var paper_xf := Transform2D(rot, c)
	ci.draw_set_transform_matrix(paper_xf)
	var lr := Rect2(-r.size * 0.5, r.size)
	if paper_tex != null:
		ci.draw_texture_rect(paper_tex, lr, false, Color(0.98, 0.95, 0.89, 1.0))
	else:
		ci.draw_rect(lr, Color("efe2c6"), true)

	# 提灯烫出的圆印（右侧）
	var ring_c := Vector2(lr.end.x - 134.0, 18.0)
	var ring_r := 52.0
	ci.draw_arc(ring_c, ring_r, 0.0, TAU, 36, Color(0.57, 0.28, 0.06, 0.14), 7.5, true)
	ci.draw_arc(ring_c, ring_r + 1.0, 0.2, 2.3, 18, Color(0.50, 0.24, 0.05, 0.34), 2.5, true)
	ci.draw_arc(ring_c, ring_r - 1.0, 2.8, 5.9, 24, Color(0.50, 0.24, 0.05, 0.30), 2.2, true)
	ci.draw_arc(ring_c, ring_r - 5.0, 0.5, 4.9, 24, Color(0.57, 0.28, 0.06, 0.24), 1.4, true)

	var left_x := lr.position.x + 36.0
	var right_x := lr.end.x - 36.0
	# 红竖线 + 守门记录 + 霜月·十七日
	ci.draw_rect(Rect2(left_x, lr.position.y + 22.0, 5.0, 26.0), Color("922915"), true)
	_draw_left_text(ci, _f_bold, Vector2(left_x + 16.0, lr.position.y + 44.0), "守门记录", 27, COL_INK_RED)
	var date_s := "霜月 · 十七日"
	var dw := _f_body.get_string_size(date_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	_draw_left_text(ci, _f_body, Vector2(right_x - dw, lr.position.y + 43.0), date_s, 22, Color("624028"))

	# 三行文字与细横线
	var row_ys := [lr.position.y + 88.0, lr.position.y + 132.0, lr.position.y + 176.0]
	var lines := ["一　维拉", "二　希尔薇"]
	for i in range(2):
		_draw_left_text(ci, _f_ink, Vector2(left_x + 4.0, row_ys[i] - 8.0), lines[i], 28, COL_INK_DARK)
		ci.draw_line(Vector2(left_x, row_ys[i] + 4.0), Vector2(right_x, row_ys[i] + 4.0), Color(0.33, 0.21, 0.09, 0.34), 2.0)

	# 第三行：整行可触，厚重涂墨笔迹（多层无自交笔触，避免三角剖分报错）
	var hovered_ink := (_hover_id == "ledger_ink" or _press_id == "ledger_ink")
	var ink_col := Color("91261a") if hovered_ink else Color("1d1514")
	_draw_left_text(ci, _f_ink, Vector2(left_x + 4.0, row_ys[2] - 8.0), "三　", 28, ink_col if hovered_ink else COL_INK_DARK)
	var sc_x: float = left_x + 62.0
	var sc_y: float = float(row_ys[2]) - 28.0
	var ink_strokes := [
		[Vector2(2, 16), Vector2(124, 6), 9.5],
		[Vector2(18, 9), Vector2(146, 13), 8.5],
		[Vector2(0, 19), Vector2(96, 11), 7.5],
		[Vector2(42, 18), Vector2(158, 7), 7.0],
		[Vector2(6, 13), Vector2(138, 17), 5.5],
		[Vector2(26, 5), Vector2(108, 4), 4.0],
		[Vector2(14, 21), Vector2(128, 14), 3.6],
	]
	for st in ink_strokes:
		var p0: Vector2 = st[0]
		var p1: Vector2 = st[1]
		var w: float = float(st[2])
		ci.draw_line(Vector2(sc_x, sc_y) + p0, Vector2(sc_x, sc_y) + p1, ink_col, w, true)
		ci.draw_circle(Vector2(sc_x, sc_y) + p0, w * 0.42, ink_col)
		ci.draw_circle(Vector2(sc_x, sc_y) + p1, w * 0.42, ink_col)
	ci.draw_line(Vector2(left_x, row_ys[2] + 4.0), Vector2(right_x, row_ys[2] + 4.0), Color(0.33, 0.21, 0.09, 0.34), 2.0)

	# 右下角火漆（使用复合矩阵，严格锚定在账簿右下角！）
	if wax_tex != null:
		var wax_xf := paper_xf * Transform2D(deg_to_rad(16.0), Vector2(lr.end.x - 38.0, lr.end.y - 20.0))
		ci.draw_set_transform_matrix(wax_xf)
		ci.draw_texture_rect(wax_tex, Rect2(-52.0, -52.0, 108.0, 108.0), false, Color(0.0, 0.0, 0.0, 0.38))
		ci.draw_texture_rect(wax_tex, Rect2(-54.0, -54.0, 108.0, 108.0), false, Color.WHITE)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 整行第三行注册命中热区（转为舞台坐标，含 clip_pos 偏移）
	var hit_local := Rect2(r.position.x + 28.0, r.position.y + 140.0, r.size.x - 108.0, 56.0)
	_hits.append({
		"id": "ledger_ink",
		"rect": Rect2(hit_local.position + clip_pos, hit_local.size),
		"payload": {"action": action_id},
		"in_scroll": true,
	})

func _draw_note_paper(ci: CanvasItem, r: Rect2, heading: String, lines: Array) -> void:
	var paper_tex := TarotRenderer.get_tex("res://assets/ui/ui_polaroid_photo_frame.png")
	var c := r.get_center()
	ci.draw_set_transform(c + Vector2(2.0, 4.0), deg_to_rad(2.6), Vector2(0.99, 1.03))
	if paper_tex != null:
		ci.draw_texture_rect(paper_tex, Rect2(-r.size * 0.5 + Vector2(2.0, 6.0), r.size), false, Color(0.0, 0.0, 0.0, 0.42))
		ci.draw_texture_rect(paper_tex, Rect2(-r.size * 0.5, r.size), false, Color(0.70, 0.61, 0.48, 0.96))
	ci.draw_set_transform(c, deg_to_rad(-1.2), Vector2.ONE)
	var lr := Rect2(-r.size * 0.5, r.size)
	if paper_tex != null:
		ci.draw_texture_rect(paper_tex, lr, false, Color(0.98, 0.95, 0.89, 1.0))
	else:
		ci.draw_rect(lr, Color("efe2c6"), true)
	var lx := lr.position.x + 38.0
	var rx := lr.end.x - 38.0
	_draw_left_text(ci, _f_bold, Vector2(lx, lr.position.y + 42.0), heading, 26, COL_INK_RED)
	var ly := lr.position.y + 82.0
	for raw in lines:
		var wrapped := _wrap_lines(str(raw), _f_ink, 26, r.size.x - 84.0)
		for wl in wrapped:
			_draw_left_text(ci, _f_ink, Vector2(lx, ly), wl, 26, COL_INK_DARK)
			ci.draw_line(Vector2(lx, ly + 10.0), Vector2(rx, ly + 10.0), Color(0.33, 0.21, 0.09, 0.28), 1.3)
			ly += 39.0
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_sigils_row(ci: CanvasItem, top_y: float, selected: Array, clip_pos: Vector2) -> void:
	var med_tex := TarotRenderer.get_tex("res://assets/ui/ui_bronze_wax_medallion.png")
	var col_w := (VIEW_W - 120.0) / 3.0
	var start_x := 60.0
	for i in range(3):
		var is_used := selected.has(i)
		var is_press := (_press_id == "sigil_%d" % i)
		var is_hov := (_hover_id == "sigil_%d" % i)
		var cx := start_x + col_w * (float(i) + 0.5)
		var cy := top_y + 62.0
		var diam := 112.0 * (0.93 if is_used else (0.96 if is_press else 1.0))
		var med_r := Rect2(cx - diam * 0.5, cy - diam * 0.5, diam, diam)
		if med_tex != null:
			var tint := Color(0.68, 0.62, 0.52, 0.90) if is_used else (Color(1.22, 1.15, 1.02, 1.0) if is_hov else Color.WHITE)
			ci.draw_texture_rect(med_tex, Rect2(med_r.position + Vector2(1.0, 5.0), med_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
			ci.draw_texture_rect(med_tex, med_r, false, tint)
		else:
			ci.draw_circle(Vector2(cx, cy), diam * 0.48, Color("8b6b3a"), true)

		# 铜印内凹线描图案（鹿角 / 提灯 / 羽毛）
		var icon_sc := (diam * 0.56) / 48.0
		var icon_off := Vector2(cx - 24.0 * icon_sc, cy - 24.0 * icon_sc)
		var stroke_c := Color(0.20, 0.10, 0.04, 0.68 if is_used else 0.94)
		for pl_v in _sigil_polylines[i]:
			var src_pl: PackedVector2Array = pl_v
			var dst_pl := PackedVector2Array()
			for pt in src_pl:
				dst_pl.append(icon_off + pt * icon_sc)
			ci.draw_polyline(dst_pl, stroke_c, 3.0 if not is_used else 2.4, true)

		# 选中序号角标
		if is_used:
			var ord_idx := selected.find(i)
			if ord_idx >= 0:
				var bc := Vector2(cx + diam * 0.34, cy - diam * 0.34)
				ci.draw_circle(bc, 15.0, Color("821c24"), true)
				ci.draw_arc(bc, 15.0, 0.0, TAU, 20, COL_GOLD, 1.8, true)
				TarotRenderer.draw_text_heavy_fit(ci, _f_bold, bc, str(ord_idx + 1), 22.0, 18, Color("ffecac"), 14, 0.0)

		TarotRenderer.draw_text_outlined(ci, _f_bold, Vector2(cx, top_y + 140.0), VeraStory.MARKS[i], 24, Color("b79b68") if is_used else Color("f7d69d"), Color(0.02, 0.02, 0.04, 0.9), 1.1)

		var hit_local := Rect2(cx - 72.0, top_y, 144.0, 160.0)
		_hits.append({
			"id": "sigil_%d" % i,
			"rect": Rect2(hit_local.position + clip_pos, hit_local.size),
			"payload": {"action": "puzzle_mark", "index": i},
			"disabled": is_used,
			"in_scroll": true,
		})

func _draw_opening_cards_row(ci: CanvasItem, top_y: float, cards: Array, editable: bool, selected_slot: int, clip_pos: Vector2) -> void:
	var gap := 16.0
	var card_w := (VIEW_W - 88.0 - gap * 3.0) / 4.0
	var card_h := card_w * 1.5
	var base_tex := TarotRenderer.get_tex("res://assets/ui/card_base_t1.png")
	for i in range(mini(4, cards.size())):
		var cid := str(cards[i])
		var is_sel := (editable and i == selected_slot)
		var x := 44.0 + float(i) * (card_w + gap)
		var y := top_y + (-12.0 if is_sel else 0.0)
		var cr := Rect2(x, y, card_w, card_h)
		if is_sel:
			var glow_tex := VfxTextures.soft_glow()
			if glow_tex != null:
				ci.draw_texture_rect(glow_tex, cr.grow(28.0), false, Color(1.0, 0.78, 0.39, 0.55))
		ci.draw_rect(Rect2(cr.position + Vector2(0.0, 5.0), cr.size), Color(0.0, 0.0, 0.0, 0.50), true)
		if cid == "spike_trap":
			var trap_t := TarotRenderer.get_tex("res://assets/cards/spike_trap.png")
			if trap_t != null:
				_draw_tex_cover(ci, trap_t, cr, Color.WHITE)
		else:
			if base_tex != null:
				ci.draw_texture_rect(base_tex, cr, false, Color.WHITE)
			else:
				ci.draw_rect(cr, Color("d8ccb4"), true)
			var u_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % cid)
			if u_tex != null:
				_draw_tex_contain(ci, u_tex, Rect2(cr.position.x + 4.0, cr.position.y + 4.0, cr.size.x - 8.0, cr.size.y * 0.86), Color.WHITE)
		ci.draw_rect(cr, Color("ffdc89") if is_sel else Color("bd985c"), false, 3.0 if is_sel else 1.5)
		if is_sel:
			var bc := Vector2(cr.end.x - 6.0, cr.position.y + 6.0)
			ci.draw_circle(bc, 16.0, Color("821c24"), true)
			ci.draw_arc(bc, 16.0, 0.0, TAU, 20, Color("f4c26a"), 1.8, true)
			TarotRenderer.draw_text_heavy_fit(ci, _f_bold, bc, "✓", 24.0, 18, Color("ffecac"), 14, 0.0)
		var cname := str(VeraStory.CARD_NAMES.get(cid, cid))
		TarotRenderer.draw_text_outlined(ci, _f_bold, Vector2(cr.get_center().x, top_y + card_h + 24.0), cname, 23, Color("ffe29b") if is_sel else Color("efdeb7"), Color(0.02, 0.02, 0.04, 0.9), 1.0)
		if editable:
			var hit_local := Rect2(x - 4.0, top_y - 14.0, card_w + 8.0, card_h + 44.0)
			_hits.append({
				"id": "slot_%d" % i,
				"rect": Rect2(hit_local.position + clip_pos, hit_local.size),
				"payload": {"action": "select_slot", "slot": i},
				"in_scroll": true,
			})

func _draw_rule_box(ci: CanvasItem, r: Rect2, icon_name: String, title: String, sub: String) -> void:
	ci.draw_line(Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), COL_LINE, 1.4)
	ci.draw_line(Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), COL_LINE, 1.4)
	var icon_tex := TarotRenderer.get_tex("res://assets/relics/%s.png" % icon_name)
	var icon_sz := 76.0
	if icon_tex != null:
		ci.draw_texture_rect(icon_tex, Rect2(r.position.x + 12.0, r.get_center().y - icon_sz * 0.5, icon_sz, icon_sz), false, Color.WHITE)
	var tx := r.position.x + 106.0
	var tw := r.size.x - 118.0
	var t_lines := _wrap_lines(title, _f_ink, 25, tw)
	var s_lines := _wrap_lines(sub, _f_body, 22, tw) if sub != "" else PackedStringArray()
	var total_text_h := float(t_lines.size()) * 34.0 + (float(s_lines.size()) * 30.0 + 4.0 if s_lines.size() > 0 else 0.0)
	var ty := r.get_center().y - total_text_h * 0.5 + 24.0
	for tl in t_lines:
		_draw_left_text(ci, _f_ink, Vector2(tx, ty), tl, 25, COL_GOLD)
		ty += 34.0
	ty += 2.0
	for sl in s_lines:
		_draw_left_text(ci, _f_body, Vector2(tx, ty), sl, 22, COL_FAINT)
		ty += 30.0

# ── 顶层框线、角花、顶栏、固定底部按钮与提示条 ─────────────────────────────────
func _draw_chrome() -> void:
	if _vm.is_empty():
		return
	var ci: CanvasItem = _chrome_canvas
	var lay := _compute_layout()
	var vis_top: float = float(lay["vis_top"])
	var vis_bot: float = float(lay["vis_bot"])
	var actions_top: float = float(lay["actions_top"])

	# 重建非滚动命中项
	var scroll_hits: Array[Dictionary] = []
	for h in _hits:
		if bool(h.get("in_scroll", false)):
			scroll_hits.append(h)
	_hits = scroll_hits

	# 细金线外框 + 四角角花（SVG #corner）
	var rim := 12.0
	var edge_r := Rect2(rim, vis_top + rim, VIEW_W - rim * 2.0, (vis_bot - vis_top) - rim * 2.0)
	ci.draw_rect(edge_r, Color(0.73, 0.60, 0.33, 0.36), false, 1.5)
	ci.draw_rect(edge_r.grow(-4.0), Color(0.06, 0.06, 0.06, 0.40), false, 1.5)
	_draw_corner_flourish(ci, edge_r.position, 1.0, 1.0)
	_draw_corner_flourish(ci, Vector2(edge_r.end.x, edge_r.position.y), -1.0, 1.0)
	_draw_corner_flourish(ci, Vector2(edge_r.position.x, edge_r.end.y), 1.0, -1.0)
	_draw_corner_flourish(ci, edge_r.end, -1.0, -1.0)

	# 顶部栏：星芒徽章 + 灰雾之上 | 书本图标 + 状态 | 返回残章
	var hy := vis_top + 42.0
	_draw_brand_crest(ci, Vector2(54.0, hy), 20.0)
	_draw_left_text(ci, _f_title, Vector2(84.0, hy + 9.0), "灰雾之上", 26, Color("ffe5ae"))

	var back_r := Rect2(VIEW_W - 150.0, hy - 26.0, 122.0, 52.0)
	var back_hov := (_hover_id == "header_back" or _press_id == "header_back")
	# 返回箭头 + 返回残章
	var ic_c := Vector2(back_r.position.x + 12.0, hy)
	ci.draw_polyline(PackedVector2Array([ic_c + Vector2(6, -8), ic_c + Vector2(-4, 0), ic_c + Vector2(6, 8)]), COL_GOLD_BRIGHT if back_hov else COL_GOLD, 2.2, true)
	_draw_left_text(ci, _f_bold, Vector2(back_r.position.x + 25.0, hy + 8.0), "返回残章", 21, COL_GOLD_BRIGHT if back_hov else Color("e6d3b3"))
	_hits.append({
		"id": "header_back",
		"rect": back_r,
		"payload": {"action": "return_chronicle"},
		"in_scroll": false,
	})

	var sep_x := back_r.position.x - 10.0
	ci.draw_line(Vector2(sep_x, hy - 12.0), Vector2(sep_x, hy + 12.0), COL_LINE, 1.4)

	var st_txt := str(_vm.get("status_text", "线索 0 / 2"))
	var st_w := _f_bold.get_string_size(st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var st_x := sep_x - 10.0 - st_w
	_draw_book_icon(ci, Vector2(st_x - 16.0, hy), 10.0, COL_GOLD)
	_draw_left_text(ci, _f_bold, Vector2(st_x, hy + 8.0), st_txt, 21, Color("e7c88c"))

	# 极短屏滚动提示
	if _scroll_max > 1.0:
		var clip_bot := _content_clip_rect.end.y
		if _scroll_y < _scroll_max - 2.0:
			var sc_f0 := Color(COL_BG_DARK.r, COL_BG_DARK.g, COL_BG_DARK.b, 0.0)
			var sc_f1 := Color(COL_BG_DARK.r, COL_BG_DARK.g, COL_BG_DARK.b, 0.88)
			ci.draw_polygon(
				PackedVector2Array([Vector2(24, clip_bot - 36.0), Vector2(VIEW_W - 24, clip_bot - 36.0), Vector2(VIEW_W - 24, clip_bot), Vector2(24, clip_bot)]),
				PackedColorArray([sc_f0, sc_f0, sc_f1, sc_f1])
			)
			TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, clip_bot - 12.0), "↓ 向下滑动查看", 220.0, 18, Color(COL_GOLD, 0.82), 14, 0.5)

	# 写盘失败重试条
	if _write_error_text != "":
		var er := Rect2(36.0, float(lay["err_top"]), VIEW_W - 72.0, 48.0)
		ci.draw_rect(er, Color(0.32, 0.08, 0.08, 0.94), true)
		ci.draw_rect(er, Color(0.95, 0.58, 0.48, 0.88), false, 1.5)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(er.position.x + (er.size.x - 130.0) * 0.5 + 10.0, er.get_center().y), _write_error_text, er.size.x - 150.0, 20, Color("ffe2d4"), 15, 0.0)
		var retry_r := Rect2(er.end.x - 120.0, er.position.y + 6.0, 112.0, 36.0)
		ci.draw_rect(retry_r, Color("821c24"), true)
		ci.draw_rect(retry_r, COL_GOLD, false, 1.4)
		TarotRenderer.draw_text_fit(ci, _f_bold, retry_r.get_center(), "重试", 96.0, 20, Color("ffedc5"), 15, 0.0)
		_hits.append({
			"id": "retry_save",
			"rect": retry_r,
			"payload": {"action": "retry_save"},
			"in_scroll": false,
		})

	# 底部固定操作区
	var actions: Array = _vm.get("actions", [])
	var all_links := actions.size() > 1
	for a_v in actions:
		if str((a_v as Dictionary).get("style", "normal")) != "link":
			all_links = false
			break
	if all_links:
		ci.draw_line(Vector2(48.0, actions_top + 2.0), Vector2(VIEW_W - 48.0, actions_top + 2.0), COL_LINE, 1.4)
		var cell_w := (VIEW_W - 72.0) / float(actions.size())
		for i in range(actions.size()):
			var a: Dictionary = actions[i]
			var ar := Rect2(36.0 + float(i) * cell_w, actions_top + 6.0, cell_w, 56.0)
			var btn_key := "act_%s_%d" % [str(a["id"]), i]
			var is_p := (_press_id == btn_key)
			TarotRenderer.draw_text_fit(ci, _f_bold, ar.get_center() + Vector2(0.0, 2.0 if is_p else 0.0), str(a["label"]), cell_w - 16.0, 23, COL_GOLD_BRIGHT if is_p else Color("d8c7a9"), 18, 0.8)
			_hits.append({
				"id": btn_key,
				"rect": ar,
				"payload": {"action": str(a["id"])},
				"in_scroll": false,
			})
	else:
		var ay := actions_top
		var crimson_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_crimson.png")
		var brass_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
		for i in range(actions.size()):
			var a: Dictionary = actions[i]
			var st := str(a.get("style", "normal"))
			var btn_key := "act_%s_%d" % [str(a["id"]), i]
			var is_p := (_press_id == btn_key)
			var is_hov := (_hover_id == btn_key)
			var bw := 608.0
			var bh := 82.0 if st == "primary" else (74.0 if st == "normal" else 50.0)
			var br := Rect2((VIEW_W - bw) * 0.5, ay, bw, bh)
			if st == "primary" or st == "normal":
				var sc := 0.965 if is_p else 1.0
				ci.draw_set_transform(br.get_center(), 0.0, Vector2(sc, sc))
				var lr := Rect2(-br.size * 0.5, br.size)
				var tex := crimson_tex if st == "primary" else brass_tex
				if tex != null:
					ci.draw_texture_rect(tex, Rect2(lr.position + Vector2(0.0, 4.0), lr.size), false, Color(0.0, 0.0, 0.0, 0.50))
					var tint := Color(1.38, 1.16, 1.16, 1.0) if (st == "primary" and is_hov) else (Color(1.28, 1.06, 1.06, 1.0) if st == "primary" else (Color(1.20, 1.14, 1.04, 1.0) if is_hov else Color(1.06, 1.03, 1.0, 1.0)))
					ci.draw_texture_rect(tex, lr, false, tint)
				else:
					ci.draw_rect(lr, Color("721c22") if st == "primary" else Color("4a3a22"), true)
				var txt_c := Color("fff0cf") if st == "primary" else Color("f9dfb5")
				var fsz := 28 if st == "primary" else 26
				TarotRenderer.draw_text_heavy_fit(ci, _f_bold, Vector2(0.0, 1.5), str(a["label"]), bw - 130.0, fsz, Color(0.03, 0.02, 0.01, 0.82), 20, 0.0)
				TarotRenderer.draw_text_heavy_fit(ci, _f_bold, Vector2(0.0, 0.0), str(a["label"]), bw - 130.0, fsz, txt_c, 20, 0.0)
				ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				var lbl := str(a["label"])
				var lw := _f_bold.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
				var lr_txt_c := COL_GOLD_BRIGHT if (is_p or is_hov) else Color("d8c7a9")
				TarotRenderer.draw_text_outlined(ci, _f_bold, Vector2(VIEW_W * 0.5 - 8.0, br.get_center().y), lbl, 23, lr_txt_c, Color(0.02, 0.02, 0.04, 0.85), 0.9)
				var ax := VIEW_W * 0.5 + lw * 0.5 + 8.0
				var ac := Vector2(ax, br.get_center().y)
				ci.draw_polyline(PackedVector2Array([ac + Vector2(-4, -6), ac + Vector2(3, 0), ac + Vector2(-4, 6)]), Color("c7a46a"), 2.0, true)
			_hits.append({
				"id": btn_key,
				"rect": br,
				"payload": {"action": str(a["id"])},
				"in_scroll": false,
			})
			ay += bh + 6.0

	# 「重读本章」低干扰入口（位于非 opening 节点且不干扰底部主操作）
	if bool(_vm.get("show_reread", false)):
		var rr := Rect2(VIEW_W - 148.0, vis_top + 78.0, 118.0, 34.0)
		var r_hov := (_hover_id == "reread_btn" or _press_id == "reread_btn")
		ci.draw_rect(rr, Color(0.08, 0.07, 0.06, 0.64), true)
		ci.draw_rect(rr, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.60 if r_hov else 0.36), false, 1.2)
		TarotRenderer.draw_text_fit(ci, _f_bold, rr.get_center(), "重读本章", 104.0, 18, COL_GOLD_BRIGHT if r_hov else COL_FAINT, 15, 0.0)
		_hits.append({
			"id": "reread_btn",
			"rect": rr,
			"payload": {"action": "reread"},
			"in_scroll": false,
		})

	# 轻提示胶囊
	if _toast_t > 0.0 and _toast_text != "":
		var ta := clampf(_toast_t / 0.35, 0.0, 1.0)
		var tw := clampf(_f_bold.get_string_size(_toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 48.0, 220.0, VIEW_W - 64.0)
		var tr := Rect2((VIEW_W - tw) * 0.5, vis_top + 116.0, tw, 44.0)
		TarotRenderer.draw_sleek_pill(ci, tr, Color(0.09, 0.08, 0.07, 0.94), Color(COL_GOLD, 0.85), ta)
		TarotRenderer.draw_text_fit(ci, _f_bold, tr.get_center(), _toast_text, tw - 24.0, 22, Color(COL_GOLD_BRIGHT, ta), 16, 0.0)

# ── 校勘弹层绘制与交互（供 main.gd 在 Phase.PREP 中调用）──────────────────────
func _proofread_rects() -> Dictionary:
	var mr := Rect2(46.0, 260.0, VIEW_W - 92.0, 748.0)
	var keep_r := Rect2(mr.position.x + 36.0, mr.end.y - 178.0, mr.size.x - 72.0, 64.0)
	var swap_r := Rect2(mr.position.x + 36.0, mr.end.y - 104.0, (mr.size.x - 86.0) * 0.62, 68.0)
	var cancel_r := Rect2(swap_r.end.x + 14.0, mr.end.y - 104.0, (mr.size.x - 86.0) * 0.38, 68.0)
	return {"modal": mr, "keep": keep_r, "swap": swap_r, "cancel": cancel_r}

func open_proofread_modal(top_two: Array[String]) -> void:
	_proofread_open = true
	_proofread_cards = top_two.duplicate()
	_proofread_press_id = ""
	var rects := _proofread_rects()
	_proofread_hits = [
		{"id": "keep", "rect": rects["keep"]},
		{"id": "swap", "rect": rects["swap"]},
		{"id": "cancel", "rect": rects["cancel"]},
	]

func close_proofread_modal() -> void:
	_proofread_open = false
	_proofread_press_id = ""
	_proofread_hits.clear()

func is_proofread_modal_open() -> bool:
	return _proofread_open

func draw_proofread_modal(ci: CanvasItem) -> void:
	if not _proofread_open:
		return
	var rects := _proofread_rects()
	var mr: Rect2 = rects["modal"]
	_proofread_hits = [
		{"id": "keep", "rect": rects["keep"]},
		{"id": "swap", "rect": rects["swap"]},
		{"id": "cancel", "rect": rects["cancel"]},
	]
	ci.draw_rect(Rect2(-120, -120, VIEW_W + 240, VIEW_H + 240), Color(0.02, 0.02, 0.03, 0.78), true)
	ci.draw_rect(Rect2(mr.position + Vector2(0, 8), mr.size), Color(0, 0, 0, 0.62), true)
	ci.draw_rect(mr, Color(0.09, 0.08, 0.09, 0.97), true)
	ci.draw_rect(mr, COL_GOLD, false, 2.0)
	ci.draw_rect(mr.grow(-8.0), Color(COL_GOLD, 0.35), false, 1.0)
	_draw_corner_flourish(ci, mr.position, 0.7, 0.7)
	_draw_corner_flourish(ci, Vector2(mr.end.x, mr.position.y), -0.7, 0.7)

	TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, mr.position.y + 60.0), "羁绊 · 校勘", 420.0, 38, Color(0.05, 0.03, 0.01, 0.78), 28, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, mr.position.y + 58.0), "羁绊 · 校勘", 420.0, 38, COL_GOLD, 28, 0.0)
	TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, mr.position.y + 102.0), "牌库顶两张牌 · 每场门廊战仅限一次", 520.0, 22, COL_FAINT, 17, 0.0)
	_draw_ornament_divider(ci, Vector2(VIEW_W * 0.5, mr.position.y + 132.0), 480.0, Color(COL_GOLD, 0.85))

	var card_w := 210.0
	var card_h := 315.0
	var xs := [VIEW_W * 0.5 - card_w - 22.0, VIEW_W * 0.5 + 22.0]
	var labels := ["下一张", "下下张"]
	var base_tex := TarotRenderer.get_tex("res://assets/ui/card_base_t1.png")
	for i in range(mini(2, _proofread_cards.size())):
		var cid := _proofread_cards[i]
		var bid := CardData.base_card_id(cid)
		var def := CardData.get_card_def(cid)
		var cr := Rect2(xs[i], mr.position.y + 186.0, card_w, card_h)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(cr.get_center().x, cr.position.y - 22.0), labels[i], 180.0, 22, COL_GOLD_BRIGHT, 18, 0.6)
		if int(def.get("type", 0)) == CardData.CardType.TRAP:
			var t_tex := TarotRenderer.get_tex("res://assets/cards/%s.png" % bid)
			if t_tex != null:
				_draw_tex_cover(ci, t_tex, cr, Color.WHITE)
		elif int(def.get("type", 0)) == CardData.CardType.SPELL:
			var s_tex := TarotRenderer.get_tex("res://assets/cards/%s.png" % bid)
			if s_tex != null:
				_draw_tex_cover(ci, s_tex, cr, Color.WHITE)
			else:
				ci.draw_rect(cr, Color("201b24"), true)
		else:
			if base_tex != null:
				ci.draw_texture_rect(base_tex, cr, false, Color.WHITE)
			var u_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % bid)
			if u_tex != null:
				_draw_tex_contain(ci, u_tex, Rect2(cr.position.x + 8.0, cr.position.y + 8.0, cr.size.x - 16.0, cr.size.y * 0.85), Color.WHITE)
		ci.draw_rect(cr, COL_GOLD, false, 2.2)
		TarotRenderer.draw_text_outlined(ci, _f_bold, Vector2(cr.get_center().x, cr.end.y + 26.0), "%s · %s" % [str(def.get("name", cid)), str(def.get("short", ""))], 22, COL_QUOTE, Color(0, 0, 0, 0.9), 0.9)

	var keep_r: Rect2 = rects["keep"]
	var swap_r: Rect2 = rects["swap"]
	var cancel_r: Rect2 = rects["cancel"]
	var crimson_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_crimson.png")
	var brass_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
	if brass_tex != null:
		ci.draw_texture_rect(brass_tex, keep_r, false, Color.WHITE)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, keep_r.get_center() + Vector2(0.0, 1.5), "保持顺序（消耗本场次数）", keep_r.size.x - 40.0, 23, Color(0.03, 0.02, 0.01, 0.82), 18, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, keep_r.get_center(), "保持顺序（消耗本场次数）", keep_r.size.x - 40.0, 23, Color("f9dfb5"), 18, 0.0)
	if crimson_tex != null:
		ci.draw_texture_rect(crimson_tex, swap_r, false, Color(1.22, 1.04, 1.04, 1.0))
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, swap_r.get_center() + Vector2(0.0, 1.5), "交换顺序", swap_r.size.x - 24.0, 25, Color(0.03, 0.02, 0.01, 0.82), 18, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, swap_r.get_center(), "交换顺序", swap_r.size.x - 24.0, 25, Color("fff0cf"), 18, 0.0)
	ci.draw_rect(cancel_r, Color(0.16, 0.14, 0.14, 0.95), true)
	ci.draw_rect(cancel_r, COL_LINE, false, 1.5)
	TarotRenderer.draw_text_fit(ci, _f_bold, cancel_r.get_center(), "取消", cancel_r.size.x - 16.0, 23, COL_FAINT, 18, 0.0)

func handle_proofread_click(pos: Vector2) -> String:
	if not _proofread_open:
		return ""
	for h in _proofread_hits:
		if (h["rect"] as Rect2).has_point(pos):
			return str(h["id"])
	return "block"

# ── 矢量化纹样绘制（角花 / 分隔纹 / 星盘 / 徽章 / 书本）──────────────────────
func _draw_corner_flourish(ci: CanvasItem, origin: Vector2, sx: float, sy: float) -> void:
	var s := 0.80
	ci.draw_set_transform(origin, 0.0, Vector2(sx * s, sy * s))
	var col := Color(0.78, 0.62, 0.38, 0.92)
	ci.draw_polyline(PackedVector2Array([Vector2(2, 100), Vector2(2, 2), Vector2(100, 2)]), col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(7, 39), Vector2(7, 7), Vector2(39, 7)]), col, 1.6, true)
	ci.draw_polyline(PackedVector2Array([Vector2(7, 58), Vector2(11, 34), Vector2(20, 20), Vector2(34, 11), Vector2(58, 7)]), col, 1.4, true)
	ci.draw_polyline(PackedVector2Array([Vector2(7, 94), Vector2(7, 58), Vector2(16, 47), Vector2(26, 40), Vector2(24, 30), Vector2(18, 32)]), col, 1.3, true)
	ci.draw_polyline(PackedVector2Array([Vector2(94, 7), Vector2(58, 7), Vector2(47, 16), Vector2(40, 26), Vector2(30, 24), Vector2(32, 18)]), col, 1.3, true)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(2, 2), Vector2(20, 12), Vector2(13, 13), Vector2(12, 20)]), COL_GOLD_BRIGHT)
	TarotRenderer.draw_icon_star(ci, Vector2(18, 18), 7.5, COL_GOLD_BRIGHT)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_ornament_divider(ci: CanvasItem, center: Vector2, width: float, col: Color) -> void:
	var half := width * 0.5
	ci.draw_line(center + Vector2(-half, 0), center + Vector2(-18.0, 0), Color(col, 0.85), 1.4)
	ci.draw_line(center + Vector2(18.0, 0), center + Vector2(half, 0), Color(col, 0.85), 1.4)
	for side in [-1.0, 1.0]:
		var d := center + Vector2(side * 44.0, 0.0)
		ci.draw_colored_polygon(PackedVector2Array([d + Vector2(-10, 0), d + Vector2(0, -4.5), d + Vector2(10, 0), d + Vector2(0, 4.5)]), col)
		ci.draw_polyline(PackedVector2Array([center + Vector2(side * 24.0, -7.0), center + Vector2(side * 12.0, -10.0)]), Color(col, 0.72), 1.2, true)
		ci.draw_polyline(PackedVector2Array([center + Vector2(side * 24.0, 7.0), center + Vector2(side * 12.0, 10.0)]), Color(col, 0.72), 1.2, true)
	ci.draw_arc(center, 11.0, 0.0, TAU, 24, col, 1.3, true)
	TarotRenderer.draw_icon_star(ci, center, 13.0, COL_GOLD_BRIGHT)

func _draw_brand_crest(ci: CanvasItem, center: Vector2, r: float) -> void:
	ci.draw_arc(center, r * 0.72, 0.0, TAU, 24, COL_GOLD, 1.4, true)
	for k in range(8):
		var a := float(k) * TAU / 8.0
		var tip := center + Vector2(cos(a), sin(a)) * (r * (1.02 if k % 2 == 0 else 0.84))
		var left := center + Vector2(cos(a - 0.25), sin(a - 0.25)) * (r * 0.34)
		var right := center + Vector2(cos(a + 0.25), sin(a + 0.25)) * (r * 0.34)
		ci.draw_polyline(PackedVector2Array([left, tip, right]), COL_GOLD_BRIGHT, 1.3, true)
	ci.draw_circle(center, r * 0.42, Color("191418"), true)
	ci.draw_circle(center, r * 0.16, COL_GOLD_BRIGHT, true)

func _draw_book_icon(ci: CanvasItem, center: Vector2, s: float, col: Color) -> void:
	ci.draw_polyline(PackedVector2Array([
		center + Vector2(-s, -s * 0.65),
		center + Vector2(-s * 0.2, -s * 0.72),
		center + Vector2(0, -s * 0.45),
		center + Vector2(s * 0.2, -s * 0.72),
		center + Vector2(s, -s * 0.65),
		center + Vector2(s, s * 0.70),
		center + Vector2(0, s * 0.88),
		center + Vector2(-s, s * 0.70),
		center + Vector2(-s, -s * 0.65),
	]), col, 1.8, true)
	ci.draw_line(center + Vector2(0, -s * 0.45), center + Vector2(0, s * 0.88), col, 1.6)

func _draw_astrolabe_dial(ci: CanvasItem, center: Vector2, radius: float, col: Color) -> void:
	ci.draw_arc(center, radius, 0.0, TAU, 64, Color(col, 0.56), 1.4, true)
	ci.draw_arc(center, radius * 0.96, 0.0, TAU, 64, Color(col, 0.42), 1.0, true)
	ci.draw_arc(center, radius * 0.91, 0.0, TAU, 64, Color(col, 0.34), 1.0, true)
	for k in range(72):
		var a := float(k) * TAU / 72.0
		var r0 := radius * (0.91 if k % 3 == 0 else 0.935)
		ci.draw_line(center + Vector2(cos(a), sin(a)) * r0, center + Vector2(cos(a), sin(a)) * radius * 0.96, Color(col, 0.36), 1.0)
	for k in range(8):
		var a := float(k) * TAU / 8.0
		var dir := Vector2(cos(a), sin(a))
		var perp := Vector2(-dir.y, dir.x)
		var tip := center + dir * (radius * 1.05)
		var inner := center + dir * (radius * 0.86)
		var l_pt := center + dir * (radius * 0.94) - perp * (radius * 0.14)
		var r_pt := center + dir * (radius * 0.94) + perp * (radius * 0.14)
		ci.draw_polyline(PackedVector2Array([l_pt, tip, r_pt, inner, l_pt]), Color(col, 0.65), 1.2, true)
		TarotRenderer.draw_icon_star(ci, center + dir * (radius * 0.97), 7.5, Color(col, 0.72))

# ── 基础辅助 ──────────────────────────────────────────────────────────────────
func _wrap_lines(text: String, f: Font, font_sz: int, max_w: float) -> PackedStringArray:
	var out := PackedStringArray()
	if text == "":
		return out
	var parts := text.split("\n")
	for p in parts:
		if p == "":
			out.append("")
			continue
		var lines := TarotRenderer.wrap_cn_text(f, p, font_sz, max_w)
		for ln in lines:
			out.append(ln)
	return out

func _draw_left_text(ci: CanvasItem, f: Font, pos: Vector2, text: String, size: int, col: Color) -> void:
	ci.draw_string(f, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _draw_tex_contain(ci: CanvasItem, tex: Texture2D, dst: Rect2, tint: Color) -> void:
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 0.0 or th <= 0.0:
		return
	var sc := minf(dst.size.x / tw, dst.size.y / th)
	var sz := Vector2(tw, th) * sc
	ci.draw_texture_rect(tex, Rect2(dst.get_center() - sz * 0.5, sz), false, tint)

func _draw_tex_cover(ci: CanvasItem, tex: Texture2D, dst: Rect2, tint: Color) -> void:
	TarotRenderer.draw_tex_aspect_fill(ci, tex, dst, tint, 0.5, 1.0)

func _draw_fade_line(ci: CanvasItem, p0: Vector2, p1: Vector2, col: Color, fade_out_right: bool) -> void:
	var segs := 10
	for i in range(segs):
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var mid := (u0 + u1) * 0.5
		var a := (1.0 - mid) if fade_out_right else mid
		ci.draw_line(p0.lerp(p1, u0), p0.lerp(p1, u1), Color(col.r, col.g, col.b, col.a * a), 1.4, true)

func _ease_out_cubic(t: float) -> float:
	var u := clampf(t, 0.0, 1.0)
	var inv := 1.0 - u
	return 1.0 - inv * inv * inv
