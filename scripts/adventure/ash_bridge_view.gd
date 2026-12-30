extends Node2D

## 灰烬桥调查、守桥备战与牌匣。战斗与结算由主场景调度。
signal action_triggered(action: String)

const Bridge = preload("res://scripts/adventure/ash_bridge.gd")
const Deck = preload("res://scripts/adventure/adventure_deck.gd")
const GOLD := Color("f2cc85")
const BRIGHT := Color("ffecc1")
const IVORY := Color("f5e9d2")
const FAINT := Color("d0bfa3")
const DARK := Color("100e13")
const RULE := Color("86613d")
const JADE := Color("a5dfca")
const SCENE := "res://assets/adventure/ash_bridge.png"
const KEYS := ["clock", "arch", "fire"]
const PLACES := ["断钟", "石拱", "桥灯"]
const NOTES := ["钟舌上有烟灰。灯先亮，钟才响。", "水面映着最后一道光。回声在此收尾。", "灯盏下刻着小字，第一缕火要由我点起。"]
const ORDER := ["fire", "clock", "arch"]
const POINTS := [Vector2(164, 306), Vector2(360, 410), Vector2(585, 329)]

var _store: RefCounted
var _page := "map"
var _order: Array[String] = []
var _msg := ""
var _modal := ""
var _press := ""
var _hits: Array[Dictionary] = []
var _screen := Rect2(0, 0, 720, 1280)
var _top := 0.0
var _bottom := 0.0
var _reduced := false
var _factor := 1.0
var _offset := Vector2.ZERO
var _time := 0.0
var _font: Font
var _bold: Font
var _title: Font

func _ready() -> void:
	z_index = 21
	_font = TarotRenderer.font_body_serif()
	_bold = TarotRenderer.font_display_bold()
	_title = TarotRenderer.font_display_black()

func set_layout_metrics(screen_rect: Rect2, top_lift: float, bottom_lift: float, reduced_motion: bool) -> void:
	if _screen == screen_rect and _top == top_lift and _bottom == bottom_lift and _reduced == reduced_motion:
		return
	_screen = screen_rect
	_top = top_lift
	_bottom = bottom_lift
	_reduced = reduced_motion
	var height := screen_rect.size.y - top_lift - bottom_lift
	_factor = minf(1.0, height / 1250.0)
	_offset = Vector2(360.0 * (1.0 - _factor), screen_rect.position.y + top_lift + (height - 1280.0 * _factor) * 0.5)
	cancel_pointer()
	queue_redraw()

func open_with_store(store: RefCounted, page: String = "map") -> void:
	_store = store
	_hits.clear()
	_order.clear()
	_modal = ""
	_msg = ""
	cancel_pointer()
	_page = page if Bridge.is_solved(store.data) else "map"
	if _page == "map" and Bridge.is_solved(store.data):
		_page = "prepare"
	queue_redraw()

func _process(delta: float) -> void:
	if visible and not _reduced and _page == "map":
		_time += delta
		queue_redraw()

func get_hit_items() -> Array[Dictionary]:
	return _hits.duplicate(true)

func handle_pointer_down(pos: Vector2) -> void:
	cancel_pointer()
	for hit in _hits:
		if hit.rect.has_point(pos):
			_press = hit.id
			queue_redraw()
			return

func handle_pointer_move(pos: Vector2) -> void:
	for hit in _hits:
		if hit.id == _press and not hit.rect.grow(10).has_point(pos):
			cancel_pointer()
			return

func handle_pointer_up(pos: Vector2) -> void:
	var id := _press
	cancel_pointer()
	for hit in _hits:
		if hit.id == id and hit.rect.has_point(pos):
			_hits.clear()
			_act(id)
			queue_redraw()
			return

func cancel_pointer() -> void:
	if _press != "":
		_press = ""
		queue_redraw()

func request_back() -> void:
	if _modal != "":
		_modal = ""
	elif _page == "puzzle":
		_page = "map"
		_order.clear()
	elif _page in ["victory", "replay"]:
		_page = "prepare"
	else:
		action_triggered.emit("back")
	_msg = ""
	queue_redraw()

func _act(id: String) -> void:
	_msg = ""
	if id == "back" or id == "cancel":
		request_back()
	elif id in KEYS:
		if _page == "map":
			var c: Dictionary = _store.snapshot()
			var clues: Array = c.bridge.clues
			if not clues.has(id):
				clues.append(id)
				if not _store.commit(c):
					_msg = "线索未保存，点原处重试"
		elif _page == "puzzle":
			if _order.has(id):
				_order.resize(_order.find(id))
			else:
				_order.append(id)
			if _order.size() == 3:
				if _order == ORDER:
					var c: Dictionary = _store.snapshot()
					c.bridge.solved = true
					if _store.commit(c):
						_page = "prepare"
						_msg = "桥锁落下了。石拱下，有爪子在刮石头。"
					else:
						_msg = "未能保存，重新按顺序点亮三处印记"
				else:
					_msg = "桥锁没有动。再看看灯盏下的小字。"
				_order.clear()
	elif id == "puzzle":
		_page = "puzzle"
		_order.clear()
	elif id in ["restart", "repair", "story"]:
		_modal = id
	elif id == "confirm":
		var choice := _modal
		_modal = ""
		if choice == "restart":
			action_triggered.emit("start")
		else:
			var before := Bridge.stats(_store.data)
			var result: Dictionary = _store.repair_box()
			if result.ok:
				_msg = "牌匣已修复   ·   战力 %d → %d   ·   下场生效" % [before.power, Bridge.stats(_store.data).power]
			else:
				_msg = "修复未保存，材料仍在。请重试。"
	else:
		action_triggered.emit(id)

func _hit(id: String, r: Rect2) -> void:
	_hits.append({"id": id, "rect": Rect2(_offset + r.position * _factor, r.size * _factor)})

func _label(at: Vector2, text: String, size: int, color: Color = IVORY, width: float = 628, bold: bool = false) -> void:
	TarotRenderer.draw_text_fit(self, _bold if bold else _font, at, text, width, size, color, 14, 0.65)

func _divider(y: float) -> void:
	for x in [46, 380]:
		draw_line(Vector2(x, y), Vector2(x + 294, y), RULE, 1.15, true)
	TarotRenderer.draw_diamond(self, Vector2(360, y), 6, GOLD)

func _button(id: String, label: String, rect: Rect2, primary: bool = false) -> void:
	_hit(id, rect)
	var r := rect.grow(-3.0) if _press == id else rect
	TarotRenderer.draw_ornate_button(self, r, _bold, label, 25 if primary else 22, "crimson" if primary else "gold", true, 0.5 if _press == id else 0.0)

func _draw() -> void:
	if _store == null:
		return
	_hits.clear()
	var stats := Bridge.stats(_store.data)
	draw_rect(_screen.grow(20), DARK)
	var tex := TarotRenderer.get_tex(SCENE)
	# 桥上方的晚霞、桥下方的河面铺至物理边缘，核心插画仍与调查点对齐。
	TarotRenderer.draw_tex_aspect_fill(self, tex, _screen, Color(0.74, 0.67, 0.62))
	var shade := Color(DARK, 0.70)
	var mid_y := _screen.get_center().y
	TarotRenderer.draw_vertical_fade(self, Rect2(_screen.position, _screen.size * Vector2(1, 0.5)), Color(DARK, 0.27), shade)
	TarotRenderer.draw_vertical_fade(self, Rect2(_screen.position.x, mid_y, _screen.size.x, _screen.size.y * 0.5), shade, Color(DARK, 0.12))
	draw_set_transform(_offset, 0, Vector2.ONE * _factor)
	draw_rect(Rect2(22, 23, 676, 1234), Color("100e12", 0.86))
	draw_rect(Rect2(22, 23, 676, 1234), RULE, false, 1.6)
	draw_rect(Rect2(27, 28, 666, 1224), Color(RULE, 0.5), false, 1.0)
	_hit("back", TarotRenderer.draw_page_back(self, _bold, 66, "返回", _press == "back"))
	TarotRenderer.draw_text_heavy_fit(self, _title, Vector2(360, 66), "主线 · 钟楼灰雾", 300, 27, GOLD, 20, 0.0)
	_label(Vector2(602, 66), "战力  %d" % stats.power, 22, GOLD, 154, true)
	TarotRenderer.draw_page_rule(self, 105)
	var landscape := Rect2(32, 119, 656, 361)
	if tex != null:
		TarotRenderer.draw_tex_aspect_fill(self, tex, landscape)
	draw_rect(landscape, RULE, false, 1.5)
	var ribbon := TarotRenderer.get_tex("res://assets/ui/ui_zine_red_ribbon_banner.png")
	if ribbon != null:
		draw_texture_rect(ribbon, Rect2(166, 432, 388, 91), false)
	TarotRenderer.draw_text_heavy_fit(self, _title, Vector2(360, 476), "灰 烬 桥", 280, 45, BRIGHT, 32, 1.2)
	if _page == "map" or _page == "puzzle":
		_draw_investigation()
	elif _page == "victory" or _page == "replay":
		_draw_reward()
	else:
		_draw_prepare()
	_draw_growth(stats)
	if _modal == "story":
		_draw_story()
	elif _modal != "":
		_draw_confirm(stats)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _draw_investigation() -> void:
	var clues: Array = _store.bridge().clues
	var puzzle := _page == "puzzle"
	var found := 0
	for i in range(3):
		var id: String = KEYS[i]
		var known := clues.has(id)
		found += 1 if known else 0
		var selected := _order.has(id) if puzzle else known
		var p: Vector2 = POINTS[i]
		var col := JADE if selected else GOLD
		var pulse := 0.0 if _reduced or selected else 3.0 * sin(_time * 3.2 + i)
		draw_circle(p, 18, Color("261413"))
		draw_arc(p, 22 + pulse, 0, TAU, 40, col, 1.8, true)
		if puzzle and selected:
			_label(p, str(_order.find(id) + 1), 21, JADE, 32, true)
		else:
			TarotRenderer.draw_diamond(self, p, 10 if _press == id else 7, col)
		var label_y := -47 if i == 1 else 47
		var center := p + Vector2(0, label_y)
		var tag := Rect2(center - Vector2(51, 19), Vector2(102, 38))
		draw_rect(tag, Color("131018", 0.94))
		draw_rect(tag, Color(col, 0.78), false, 1.2)
		_label(center, PLACES[i], 20, col, 96, true)
		_hit(id, Rect2(p.x - 64, minf(p.y, center.y) - 29, 128, 105))
		var y := 705.0 + i * 68.0
		_label(Vector2(112, y), PLACES[i], 23, GOLD, 100, true)
		TarotRenderer.draw_diamond(self, Vector2(179, y), 4, RULE)
		_label(Vector2(419, y), NOTES[i] if known else "尚未调查", 21, IVORY if known else FAINT, 458)
	_label(Vector2(360, 568), "重现那夜的顺序" if puzzle else "守桥人失踪了", 32, BRIGHT, 636, true)
	_label(Vector2(360, 616), "按线索依次点图中三处，再点已选处可撤销。" if puzzle else "桥头只剩我的通行证。背面的字迹，我认得。", 22)
	_divider(662)
	_divider(886)
	if puzzle:
		var names := PackedStringArray()
		for id in _order:
			names.append(PLACES[KEYS.find(id)])
		while names.size() < 3:
			names.append("？")
		_label(Vector2(360, 947), "    →    ".join(names), 29, GOLD, 600, true)
		_label(Vector2(360, 1004), _msg if _msg != "" else "“是我亲手封了这座桥。”", 21, FAINT)
	elif found == 3:
		_button("puzzle", "解开桥锁", Rect2(98, 926, 524, 86), true)
	else:
		_label(Vector2(360, 949), _msg if _msg != "" else "轻触桥上的金色印记    ·    线索  %d / 3" % found, 24, GOLD, 628, true)
		_label(Vector2(360, 1003), "首次守桥可获得暗牌「时停沙网」", 19, FAINT)

func _draw_prepare() -> void:
	var data: Dictionary = _store.data
	var has_save := Bridge.validate_active_battle(data.bridge_battle)
	var won := Bridge.is_won(data)
	var deck := Deck.get_active_deck(data)
	_label(Vector2(360, 558), "守住灰烬桥    ·    两波" if not won else "桥已通行    ·    重返灰烬桥", 29, BRIGHT, 630, true)
	_label(Vector2(360, 610), "首波守左上路口，第二波猎犬会从桥拱钻出。", 22)
	_label(Vector2(360, 651), "在棋盘底边正中埋伏暗牌，截住抄近路的猎犬。", 20, GOLD)
	_divider(694)
	_label(Vector2(360, 739), "方案 %s   ·   起手 %d 灵气" % [data.active_deck, Deck.opening_cost_sum(deck)], 23, FAINT)
	var names := PackedStringArray()
	for card in deck.slice(0, 4):
		names.append(Deck.card_name(card))
	_label(Vector2(360, 785), "   /   ".join(names), 25, IVORY, 620, true)
	var info := "首胜    时停沙网  ·  60 经验  ·  修复材料 ×1"
	if won:
		info = "首胜已领取   ·   可将时停沙网带往旧约门廊"
	if has_save:
		info = "继续沿用上次的方案 %s 和成长属性" % data.bridge_battle.get("active_deck", "A")
	if won and not has_save:
		info = "翻看「时停沙网」的来历  〉"
		_hit("story", Rect2(76, 810, 568, 62))
	_label(Vector2(360, 842), _msg if _msg != "" and not _msg.contains("修复") else info, 20, GOLD)
	if has_save:
		_button("resume", "继续第 %d 波" % int(data.bridge_battle.wave), Rect2(108, 878, 504, 76), true)
		_button("restart", "重新挑战", Rect2(44, 964, 304, 71))
	else:
		_button("start", "出战守桥", Rect2(108, 878, 504, 76), true)
		_button("vera", "找维拉", Rect2(44, 964, 304, 71))
	_button("edit", "编辑牌组", Rect2(372, 964, 304, 71))

func _draw_reward() -> void:
	var first := _page == "victory"
	var card := TarotRenderer.get_tex("res://assets/cards/time_snare.png")
	if card != null:
		TarotRenderer.draw_tex_aspect_fill(self, card, Rect2(78, 566, 160, 232))
	draw_rect(Rect2(78, 566, 160, 232), GOLD, false, 2.5)
	_label(Vector2(457, 580), "暗牌入藏  ·  时停沙网" if first else "故桥重游  ·  已守住", 28, GOLD, 388, true)
	_label(Vector2(457, 640), "2 灵气  ·  定身并使敌人易伤", 22, IVORY, 385)
	_label(Vector2(457, 700), "经验 +60    修复材料 +1" if first else "首胜奖励已领取", 22, JADE, 385, true)
	_label(Vector2(457, 756), "翻看牌背  ·  借来的三秒  〉", 21, GOLD, 388)
	_hit("story", Rect2(67, 549, 586, 260))
	_label(Vector2(360, 847), "维拉把账簿翻到空白的那页。纸上，浮出我的名字。", 21, BRIGHT)
	_button("edit", "把沙网编入牌组", Rect2(92, 884, 536, 74), true)
	_button("vera", "随维拉去查账簿", Rect2(114, 972, 492, 66))

func _draw_growth(stats: Dictionary) -> void:
	_divider(1071)
	var mats := int(_store.data.repair_materials)
	_label(Vector2(210, 1117), "执牌人 %d 级    ·    %d 经验" % [stats.level, int(_store.data.xp)], 21, BRIGHT, 324, true)
	_label(Vector2(210, 1163), "道心 %d    ·    牌匣 %d 阶" % [stats.max_hp, stats.box_rank], 21, FAINT, 324)
	if stats.box_rank < Bridge.MAX_BOX_RANK and mats >= Bridge.REPAIR_MATERIAL_COST:
		_button("repair", "修复牌匣  ·  2 份", Rect2(402, 1103, 260, 76))
	else:
		_label(Vector2(522, 1119), "修复材料   %d / 2" % mats if stats.box_rank < Bridge.MAX_BOX_RANK else "牌匣已满阶", 21, GOLD, 250)
		_label(Vector2(522, 1164), "守卫与暗牌  +%d%%" % (stats.box_rank * 2), 20, FAINT, 260)
	var note := "两地各有一份首胜材料    ·    每 100 经验升一级"
	if stats.box_rank > 0:
		note = "守卫与暗牌伤害 +%d%%    ·    仅冒险战生效" % (stats.box_rank * 2)
	if _msg.contains("修复"):
		note = _msg
	_label(Vector2(360, 1212), note, 18, JADE if _msg.contains("修复") else FAINT, 605)

func _draw_story() -> void:
	_hits.clear()
	draw_rect(Rect2(-400, -500, 1520, 2280), Color(0, 0, 0, 0.80))
	var panel := Rect2(63, 248, 594, 786)
	draw_rect(panel, DARK)
	var frame := TarotRenderer.get_tex("res://assets/ui/ui_obsidian_filigree_modal.png")
	if frame != null:
		draw_texture_rect(frame, panel, false)
	_label(Vector2(360, 374), "时 停 沙 网    /    牌 背", 22, GOLD)
	_label(Vector2(360, 458), "借来的三秒", 42, BRIGHT, 490, true)
	var lines := [
		"“钟停了多久？”我问。",
		"“三秒。”维拉抖了抖翅膀。",
		"“够最后一个孩子跑过桥了。”",
		"我翻过牌。细沙从网眼里漏下来，",
		"在我掌心写出一行字。",
		"“等我回来，记得还给我。”",
	]
	for i in range(lines.size()):
		_label(Vector2(360, 551 + 49 * i), lines[i], 24, GOLD if i == 5 else IVORY, 502)
	_button("cancel", "收起卡牌", Rect2(172, 876, 376, 74), true)

func _draw_confirm(stats: Dictionary) -> void:
	_hits.clear()
	draw_rect(Rect2(-400, -500, 1520, 2280), Color(0, 0, 0, 0.8))
	var r := Rect2(58, 420, 604, 432)
	draw_rect(r, DARK)
	draw_rect(r, GOLD, false, 2)
	var repair := _modal == "repair"
	_label(Vector2(360, 500), "修复牌匣" if repair else "放弃这次守桥进度？", 31, GOLD, 536, true)
	_label(Vector2(360, 576), "消耗 2 份材料，守卫与暗牌伤害增加 2%" if repair else "本次守桥的盘面与手牌将由新战替换。", 22, IVORY, 540)
	_label(Vector2(360, 624), "战力 %d → %d    ·    下场冒险战生效" % [stats.power, stats.power + 10] if repair else "旧约门廊的进度会保留。", 21, JADE, 540)
	_button("confirm", "确认修复" if repair else "用当前牌组重开", Rect2(114, 674, 492, 74), true)
	_button("cancel", "取消", Rect2(146, 765, 428, 60))
