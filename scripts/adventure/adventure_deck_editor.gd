class_name AdventureDeckEditor
extends Node2D

## 《我的冒险牌组》原生 Godot 编辑器（独立组件，零战斗循环依赖）
## 延续黑曜石、羊皮纸、鎏金、红蜡封视觉风格；复用现有字体与卡牌纹理。
## 所有编辑落在草稿中，明确点击「保存方案」才调用 AdventureStore 原子入档。
## 点按与长按严格互斥，滚动拖动与移出取消均不会误触发换牌。

signal close_requested()
signal inspect_requested(card_id: String)
signal state_changed()

const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")

const VIEW_W := 720.0
const VIEW_H := 1280.0
const PRESS_CANCEL_PX := 14.0
const SCROLL_DRAG_THRESHOLD := 10.0
const LONG_PRESS_SEC := 0.38

const COL_BG := Color("0b0b0f")
const COL_PANEL := Color("161312")
const COL_PANEL_ALT := Color("201a16")
const COL_GOLD := Color("f2cc7b")
const COL_GOLD_BRIGHT := Color("ffedc5")
const COL_PAPER := Color("efe5d0")
const COL_BODY := Color("dfd9ce")
const COL_FAINT := Color("c6b79c")
const COL_WAX := Color("8c2323")
const COL_WAX_LIGHT := Color("c9423a")
const COL_EMERALD := Color("62b494")
const COL_LINE := Color(0.76, 0.60, 0.34, 0.44)

var _store: RefCounted = null
var _screen_rect := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var _top_lift: float = 0.0
var _bottom_lift: float = 0.0
var _reduced_motion: bool = false

# 编辑器状态与草稿（A / B 各自独立草稿，保存才入档）
var _editing_deck_id: String = "A"
var _drafts: Dictionary = {"A": [], "B": []}
var _saved_snapshots: Dictionary = {"A": [], "B": []}
var _selected_slot: int = -1
var _drawer_open: bool = false
var _drawer_scroll_y: float = 0.0
var _scroll_y: float = 0.0
var _scroll_max: float = 0.0
var _content_clip_rect := Rect2()

# 反馈与子弹层
var _feedback_text: String = ""
var _feedback_is_error: bool = false
var _feedback_t: float = 0.0
var _save_error_text: String = ""
var _pending_retry_action: Dictionary = {}
var _modal_kind: String = "" # "" | "confirm_discard" | "confirm_copy" | "echo_preview"
var _echo_target_hint: String = ""
var _pending_switch_deck: String = ""

# 触控 / 长按 / 滚动状态（点按与长按严格互斥）
var _hits: Array[Dictionary] = []
var _modal_hits: Array[Dictionary] = []
var _press_id: String = ""
var _press_payload: Dictionary = {}
var _press_rect := Rect2()
var _press_start := Vector2.ZERO
var _press_is_scroll: bool = false
var _press_t: float = 0.0
var _long_press_fired: bool = false
var _hover_id: String = ""

# 字体与子节点画布
var _f_title: Font
var _f_bold: Font
var _f_body: Font
var _scroll_clip: Control
var _scroll_canvas: Node2D
var _chrome_canvas: Node2D

func _ready() -> void:
	z_index = 22
	_f_title = TarotRenderer.font_display_black()
	_f_bold = TarotRenderer.font_display_bold()
	_f_body = TarotRenderer.font_body_serif()
	if _f_title == null:
		_f_title = _f_bold
	if _f_body == null:
		_f_body = _f_bold

	_scroll_clip = Control.new()
	_scroll_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_clip.clip_contents = true
	_scroll_clip.z_index = 2
	add_child(_scroll_clip)

	_scroll_canvas = Node2D.new()
	_scroll_canvas.draw.connect(_draw_scroll_content)
	_scroll_clip.add_child(_scroll_canvas)

	_chrome_canvas = Node2D.new()
	_chrome_canvas.z_index = 4
	_chrome_canvas.draw.connect(_draw_chrome)
	add_child(_chrome_canvas)

func set_layout_metrics(screen_rect: Rect2, top_lift: float, bottom_lift: float, reduced_motion: bool) -> void:
	_screen_rect = screen_rect
	_top_lift = top_lift
	_bottom_lift = bottom_lift
	_reduced_motion = reduced_motion
	_redraw_all()

func open_with_store(store: RefCounted, open_echo_preview: bool = false) -> void:
	_store = store
	_modal_kind = ""
	_save_error_text = ""
	_pending_retry_action.clear()
	_feedback_text = ""
	_feedback_t = 0.0
	_selected_slot = -1
	_drawer_open = false
	_scroll_y = 0.0
	_drawer_scroll_y = 0.0
	_press_id = ""
	_long_press_fired = false
	_pending_switch_deck = ""

	_sync_from_store_all()
	_editing_deck_id = str(_store.call("active_deck_id"))
	if open_echo_preview and _has_stag():
		_modal_kind = "echo_preview"
	_redraw_all()

func _sync_from_store_all() -> void:
	if _store == null:
		return
	for did in AdventureDeckScript.DECK_IDS:
		var saved: Array = _store.call("get_deck", did)
		_saved_snapshots[did] = saved.duplicate()
		_drafts[did] = saved.duplicate()

func _has_stag() -> bool:
	if _store == null:
		return false
	return bool(_store.call("has_card", "stag"))

func _owned_cards() -> Array:
	if _store == null:
		return []
	var d: Dictionary = _store.get("data")
	return d.get("owned_cards", [])

func _active_deck_id() -> String:
	if _store == null:
		return "A"
	return str(_store.call("active_deck_id"))

func _is_dirty(deck_id: String = "") -> bool:
	var did := deck_id if deck_id != "" else _editing_deck_id
	var cur: Array = _drafts.get(did, [])
	var sav: Array = _saved_snapshots.get(did, [])
	if cur.size() != sav.size():
		return true
	for i in range(cur.size()):
		if str(cur[i]) != str(sav[i]):
			return true
	return false

func _any_dirty() -> bool:
	return _is_dirty("A") or _is_dirty("B")

func _set_feedback(msg: String, is_err: bool = false) -> void:
	_feedback_text = msg
	_feedback_is_error = is_err
	_feedback_t = 3.2 if is_err else 2.2
	_redraw_all()

func _process(delta: float) -> void:
	if not visible:
		return
	var dt := clampf(delta, 0.0, 0.05)
	if _feedback_t > 0.0:
		_feedback_t = maxf(0.0, _feedback_t - dt)
		if _feedback_t <= 0.0:
			_feedback_text = ""
			_redraw_all()
	if _press_id != "" and not _press_is_scroll and not _long_press_fired and _modal_kind == "":
		var inspect_cid := str(_press_payload.get("inspect_card", ""))
		if inspect_cid != "":
			_press_t += dt
			if _press_t >= LONG_PRESS_SEC:
				_long_press_fired = true
				_press_id = ""
				_press_payload = {}
				inspect_requested.emit(inspect_cid)
				_redraw_all()

# ── 公共操作接口（亦供自动化测试直接驱动验证）────────────────────────────────
func select_deck_tab(deck_id: String) -> void:
	if not AdventureDeckScript.deck_id_valid(deck_id):
		return
	if deck_id == _editing_deck_id:
		return
	_editing_deck_id = deck_id
	_selected_slot = -1
	_scroll_y = 0.0
	_save_error_text = ""
	_pending_retry_action.clear()
	_set_feedback("正在编辑方案 %s%s" % [deck_id, "（当前出战）" if deck_id == _active_deck_id() else ""], false)

func select_slot(slot_idx: int) -> void:
	var deck: Array = _drafts.get(_editing_deck_id, [])
	if slot_idx < 0 or slot_idx >= deck.size():
		return
	if _selected_slot == -1:
		_selected_slot = slot_idx
		_redraw_all()
		return
	if _selected_slot == slot_idx:
		_selected_slot = -1
		_redraw_all()
		return
	var sw := AdventureDeckScript.swap_slots(deck, _selected_slot, slot_idx, _owned_cards())
	if bool(sw["ok"]):
		_drafts[_editing_deck_id] = sw["deck"]
		_save_error_text = ""
		_pending_retry_action.clear()
		var from_name := AdventureDeckScript.card_name(str(deck[_selected_slot]))
		var to_name := AdventureDeckScript.card_name(str(deck[slot_idx]))
		_selected_slot = -1
		_set_feedback("已交换：%s ⇄ %s（未保存）" % [from_name, to_name], false)
	else:
		_set_feedback(str(sw["reason"]), true)

func try_replace_with_card(cid: String) -> Dictionary:
	if cid == "stag" and not _has_stag():
		_set_feedback("残章 · 被划去的名字", true)
		return {"ok": false, "reason": "残章 · 被划去的名字"}
	if _selected_slot < 0:
		_set_feedback("请先点选上方要替换的牌槽。", true)
		return {"ok": false, "reason": "请先点选上方要替换的牌槽。"}
	var deck: Array = _drafts.get(_editing_deck_id, [])
	var rep := AdventureDeckScript.can_replace_slot(deck, _selected_slot, cid, _owned_cards())
	if bool(rep["ok"]):
		if bool(rep.get("unchanged", false)):
			_selected_slot = -1
			_redraw_all()
			return {"ok": true, "reason": "", "unchanged": true}
		var old_name := AdventureDeckScript.card_name(str(deck[_selected_slot]))
		var new_name := AdventureDeckScript.card_name(cid)
		_drafts[_editing_deck_id] = rep["deck"]
		_save_error_text = ""
		_pending_retry_action.clear()
		_selected_slot = -1
		_set_feedback("已替换：%s → %s（未保存）" % [old_name, new_name], false)
		return {"ok": true, "reason": ""}
	_set_feedback(str(rep["reason"]), true)
	return {"ok": false, "reason": str(rep["reason"])}

func set_drawer_open(open: bool) -> void:
	_drawer_open = open
	_redraw_all()

func save_current_draft(set_as_active: bool = false, deck_id_override: String = "", cards_override: Array = []) -> bool:
	if _store == null:
		return false
	var target_id := deck_id_override if (deck_id_override != "" and AdventureDeckScript.deck_id_valid(deck_id_override)) else _editing_deck_id
	var deck: Array = cards_override.duplicate() if not cards_override.is_empty() else (_drafts.get(target_id, []) as Array).duplicate()
	var res: Dictionary = _store.call("save_deck", target_id, deck, set_as_active)
	if not bool(res.get("ok", false)):
		_pending_retry_action = {
			"kind": "save",
			"deck_id": target_id,
			"set_active": set_as_active,
			"cards": deck.duplicate(),
		}
		_save_error_text = str(res.get("error", "保存失败，草稿已保留，请重试。"))
		_set_feedback(_save_error_text, true)
		return false
	_pending_retry_action.clear()
	_save_error_text = ""
	var saved: Array = _store.call("get_deck", target_id)
	_saved_snapshots[target_id] = saved.duplicate()
	_drafts[target_id] = saved.duplicate()
	_set_feedback("方案 %s 已保存%s" % [target_id, "并设为当前出战" if set_as_active else ""], false)
	state_changed.emit()
	return true

func set_editing_as_active(deck_id_override: String = "") -> bool:
	if _store == null:
		return false
	var target_id := deck_id_override if (deck_id_override != "" and AdventureDeckScript.deck_id_valid(deck_id_override)) else _editing_deck_id
	if deck_id_override == "" and _is_dirty(target_id):
		return save_current_draft(true, target_id)
	var res: Dictionary = _store.call("set_active_deck", target_id)
	if not bool(res.get("ok", false)):
		_pending_retry_action = {
			"kind": "set_active",
			"deck_id": target_id,
		}
		_save_error_text = str(res.get("error", "切换出战方案失败。"))
		_set_feedback(_save_error_text, true)
		return false
	_pending_retry_action.clear()
	_save_error_text = ""
	_set_feedback("已切换当前出战为方案 %s" % target_id, false)
	state_changed.emit()
	return true

func request_copy_to_other() -> void:
	var other := AdventureDeckScript.other_deck_id(_editing_deck_id)
	var other_saved: Array = _saved_snapshots.get(other, [])
	var other_def := AdventureDeckScript.default_deck(other)
	var other_diff := AdventureDeckScript.diff_decks(other_saved, other_def)
	var other_dirty := _is_dirty(other)
	if other_dirty or not other_diff.is_empty():
		_modal_kind = "confirm_copy"
		_redraw_all()
	else:
		confirm_copy_to_other()

func confirm_copy_to_other() -> void:
	var other := AdventureDeckScript.other_deck_id(_editing_deck_id)
	var src: Array = (_drafts.get(_editing_deck_id, []) as Array).duplicate()
	_execute_copy_deck(_editing_deck_id, other, src)

func _execute_copy_deck(from_id: String, to_id: String, src: Array) -> bool:
	var vres := AdventureDeckScript.validate_deck(src, _owned_cards())
	if not bool(vres["ok"]):
		_modal_kind = ""
		var errs: Array = vres["errors"]
		_set_feedback(str(errs[0]) if not errs.is_empty() else "当前方案不合法，无法复制。", true)
		return false
	var res: Dictionary = _store.call("save_deck", to_id, src, false)
	_modal_kind = ""
	if not bool(res.get("ok", false)):
		_pending_retry_action = {
			"kind": "copy",
			"from_id": from_id,
			"to_id": to_id,
			"cards": src.duplicate(),
		}
		_save_error_text = str(res.get("error", "复制保存失败。"))
		_set_feedback(_save_error_text, true)
		return false
	_pending_retry_action.clear()
	_save_error_text = ""
	var saved_other: Array = _store.call("get_deck", to_id)
	_saved_snapshots[to_id] = saved_other.duplicate()
	_drafts[to_id] = saved_other.duplicate()
	_set_feedback("已将方案 %s 复制并保存到方案 %s" % [from_id, to_id], false)
	state_changed.emit()
	return true

func retry_pending_save() -> bool:
	if _store == null or _pending_retry_action.is_empty():
		_save_error_text = ""
		_redraw_all()
		return false
	var pending := _pending_retry_action.duplicate(true)
	var kind := str(pending.get("kind", ""))
	if kind == "copy":
		return _execute_copy_deck(
			str(pending.get("from_id", _editing_deck_id)),
			str(pending.get("to_id", AdventureDeckScript.other_deck_id(_editing_deck_id))),
			pending.get("cards", [])
		)
	elif kind == "set_active":
		return set_editing_as_active(str(pending.get("deck_id", _editing_deck_id)))
	elif kind == "save":
		return save_current_draft(
			bool(pending.get("set_active", false)),
			str(pending.get("deck_id", _editing_deck_id)),
			pending.get("cards", [])
		)
	_pending_retry_action.clear()
	_save_error_text = ""
	_redraw_all()
	return false

func open_echo_preview_modal() -> void:
	if not _has_stag():
		_set_feedback("残章 · 被划去的名字", true)
		return
	_modal_kind = "echo_preview"
	_redraw_all()

func apply_echo_to(target_deck_id: String) -> bool:
	if not AdventureDeckScript.deck_id_valid(target_deck_id):
		return false
	var tpl_res := AdventureDeckScript.apply_echo_template(_owned_cards())
	if not bool(tpl_res["ok"]):
		_set_feedback(str(tpl_res["reason"]), true)
		return false
	_drafts[target_deck_id] = (tpl_res["deck"] as Array).duplicate()
	_editing_deck_id = target_deck_id
	_selected_slot = -1
	_modal_kind = ""
	_save_error_text = ""
	_pending_retry_action.clear()
	_set_feedback("已将「星轨回响」填入方案 %s 草稿，请核对后保存。" % target_deck_id, false)
	return true

func request_back() -> void:
	if _modal_kind != "":
		_modal_kind = ""
		_redraw_all()
		return
	if _any_dirty():
		_modal_kind = "confirm_discard"
		_redraw_all()
		return
	close_requested.emit()

func confirm_discard_and_close() -> void:
	_modal_kind = ""
	_save_error_text = ""
	_pending_retry_action.clear()
	_sync_from_store_all()
	close_requested.emit()

func get_editor_state() -> Dictionary:
	return {
		"editing_deck_id": _editing_deck_id,
		"active_deck_id": _active_deck_id(),
		"draft": (_drafts.get(_editing_deck_id, []) as Array).duplicate(),
		"draft_a": (_drafts.get("A", []) as Array).duplicate(),
		"draft_b": (_drafts.get("B", []) as Array).duplicate(),
		"dirty": _any_dirty(),
		"dirty_current": _is_dirty(_editing_deck_id),
		"selected_slot": _selected_slot,
		"drawer_open": _drawer_open,
		"modal_kind": _modal_kind,
		"feedback_text": _feedback_text,
		"save_error_text": _save_error_text,
		"pending_retry_kind": str(_pending_retry_action.get("kind", "")),
	}

func get_hit_items() -> Array[Dictionary]:
	return _hits.duplicate(true)

func get_last_layout_snapshot() -> Dictionary:
	var lay := _compute_layout()
	return {
		"vis_top": float(lay["vis_top"]),
		"vis_bot": float(lay["vis_bot"]),
		"clip_rect": lay["clip_rect"],
		"footer_top": float(lay["footer_top"]),
		"scroll_max": _scroll_max,
		"hit_count": _hits.size(),
		"drawer_open": _drawer_open,
	}

# ── 输入处理 ──────────────────────────────────────────────────────────────────
func handle_pointer_down(pos: Vector2) -> bool:
	if not visible:
		return false
	_press_id = ""
	_press_payload = {}
	_press_is_scroll = false
	_press_start = pos
	_press_t = 0.0
	_long_press_fired = false

	if _modal_kind != "":
		for i in range(_modal_hits.size() - 1, -1, -1):
			var mh: Dictionary = _modal_hits[i]
			if (mh["rect"] as Rect2).has_point(pos):
				_press_id = str(mh["id"])
				_press_payload = mh.get("payload", {})
				_press_rect = mh["rect"]
				return true
		return true

	for i in range(_hits.size() - 1, -1, -1):
		var h: Dictionary = _hits[i]
		var r: Rect2 = h["rect"]
		if r.has_point(pos):
			if bool(h.get("in_scroll", false)) and not _content_clip_rect.has_point(pos):
				continue
			_press_id = str(h["id"])
			_press_payload = h.get("payload", {})
			_press_rect = r
			_redraw_all()
			return true

	if _scroll_max > 0.5 and _content_clip_rect.has_point(pos):
		_press_is_scroll = true
	return true

func handle_pointer_move(pos: Vector2) -> void:
	if not visible:
		return
	if _modal_kind != "":
		return
	if (_press_id != "" or _press_is_scroll) and _scroll_max > 0.5 and _content_clip_rect.has_point(_press_start):
		var dy := pos.y - _press_start.y
		if absf(dy) > SCROLL_DRAG_THRESHOLD:
			_press_is_scroll = true
			_press_id = ""
			_press_payload = {}
			_press_t = 0.0
			_scroll_y = clampf(_scroll_y - dy, 0.0, _scroll_max)
			_press_start = pos
			_redraw_all()
			return
	if _press_id != "" and not _press_rect.grow(PRESS_CANCEL_PX).has_point(pos):
		_press_id = ""
		_press_payload = {}
		_press_t = 0.0
		_redraw_all()

	_hover_id = ""
	for i in range(_hits.size() - 1, -1, -1):
		var h: Dictionary = _hits[i]
		if (h["rect"] as Rect2).has_point(pos):
			if bool(h.get("in_scroll", false)) and not _content_clip_rect.has_point(pos):
				continue
			_hover_id = str(h["id"])
			break

func handle_pointer_up(pos: Vector2) -> bool:
	if not visible:
		return false
	if _long_press_fired:
		_long_press_fired = false
		_press_id = ""
		_press_payload = {}
		return true
	if _press_is_scroll:
		_press_is_scroll = false
		_press_id = ""
		return true
	var fid := _press_id
	var fpayload := _press_payload
	var frect := _press_rect
	_press_id = ""
	_press_payload = {}
	_press_t = 0.0
	if fid != "" and frect.grow(PRESS_CANCEL_PX).has_point(pos):
		_dispatch_action(fid, fpayload)
		return true
	_redraw_all()
	return false

func cancel_pointer() -> void:
	_press_id = ""
	_press_payload = {}
	_press_is_scroll = false
	_press_t = 0.0
	_long_press_fired = false
	_redraw_all()

func _dispatch_action(act_id: String, payload: Dictionary) -> void:
	match act_id:
		"back":
			request_back()
		"tab_A":
			select_deck_tab("A")
		"tab_B":
			select_deck_tab("B")
		"set_active":
			set_editing_as_active()
		"copy_other":
			request_copy_to_other()
		"toggle_drawer":
			set_drawer_open(not _drawer_open)
		"save_draft":
			save_current_draft(false)
		"retry_save":
			retry_pending_save()
		"echo_btn":
			open_echo_preview_modal()
		"slot":
			select_slot(int(payload.get("slot", -1)))
		"pick_card":
			try_replace_with_card(str(payload.get("card_id", "")))
		"modal_cancel":
			_modal_kind = ""
			_redraw_all()
		"modal_discard":
			confirm_discard_and_close()
		"modal_confirm_copy":
			confirm_copy_to_other()
		"modal_echo_A":
			apply_echo_to("A")
		"modal_echo_B":
			apply_echo_to("B")

# ── 布局计算（绘制与命中共用）────────────────────────────────────────────────
func _compute_layout() -> Dictionary:
	var vis_top := _screen_rect.position.y + _top_lift
	var vis_bot := _screen_rect.end.y - _bottom_lift
	var header_h := 96.0
	var deck_bar_h := 68.0
	var top_end := vis_top + header_h + deck_bar_h

	var err_h := 48.0 if (_save_error_text != "" or _feedback_text != "") else 0.0
	var drawer_h := 248.0 if _drawer_open else 0.0
	var footer_h := 108.0
	var footer_top := vis_bot - footer_h - 10.0
	var drawer_top := footer_top - drawer_h
	var err_top := drawer_top - err_h
	var clip_rect := Rect2(0.0, top_end, VIEW_W, maxf(120.0, err_top - top_end - 6.0))

	var open_row_h := 222.0
	var reserve_row_h := 136.0
	var hints_lines := _summary_lines_for_current()
	var hints_h := 54.0 + float(maxi(2, hints_lines.size())) * 30.0
	var echo_h := 64.0 if _has_stag() else 0.0
	var content_h := 34.0 + open_row_h + 44.0 + reserve_row_h * 3.0 + 18.0 + hints_h + echo_h + 36.0
	var max_scroll := maxf(0.0, content_h - clip_rect.size.y)

	return {
		"vis_top": vis_top,
		"vis_bot": vis_bot,
		"header_h": header_h,
		"deck_bar_y": vis_top + header_h,
		"deck_bar_h": deck_bar_h,
		"clip_rect": clip_rect,
		"content_h": content_h,
		"max_scroll": max_scroll,
		"err_top": err_top,
		"err_h": err_h,
		"drawer_top": drawer_top,
		"drawer_h": drawer_h,
		"footer_top": footer_top,
		"footer_h": footer_h,
		"hints_lines": hints_lines,
	}

func _summary_lines_for_current() -> PackedStringArray:
	if _store == null:
		return PackedStringArray()
	var deck: Array = _drafts.get(_editing_deck_id, [])
	var save_d: Dictionary = _store.get("data")
	var ab: Variant = save_d.get("active_battle", null)
	var proof_used := false
	if ab is Dictionary and str((ab as Dictionary).get("active_deck", "")) == _editing_deck_id:
		proof_used = bool((ab as Dictionary).get("proofread_used", false))
	return AdventureDeckScript.format_summary_lines(deck, save_d, proof_used)

func _redraw_all() -> void:
	var lay := _compute_layout()
	_content_clip_rect = lay["clip_rect"]
	_scroll_max = float(lay["max_scroll"])
	_scroll_y = clampf(_scroll_y, 0.0, _scroll_max)
	if _scroll_clip != null:
		_scroll_clip.position = _content_clip_rect.position
		_scroll_clip.size = _content_clip_rect.size
	queue_redraw()
	if _scroll_canvas != null:
		_scroll_canvas.queue_redraw()
	if _chrome_canvas != null:
		_chrome_canvas.queue_redraw()

# ── 背景绘制 ──────────────────────────────────────────────────────────────────
func _draw() -> void:
	var sr := _screen_rect.grow(16.0)
	draw_rect(sr, COL_BG, true)
	var bg_tex := TarotRenderer.get_tex("res://assets/ui/hub_silent_chamber_bg.png")
	if bg_tex != null:
		TarotRenderer.draw_tex_aspect_fill(self, bg_tex, sr, Color(1.32, 1.18, 1.04))
	var lay := _compute_layout()
	var header_end := float(lay["deck_bar_y"])
	var footer_start := float(lay["footer_top"])
	var shade := Color("100e12", 0.86)
	TarotRenderer.draw_vertical_fade(self, Rect2(sr.position, Vector2(sr.size.x, header_end - sr.position.y)), Color(shade, 0.05), shade)
	draw_rect(Rect2(sr.position.x, header_end, sr.size.x, footer_start - header_end), shade)
	TarotRenderer.draw_vertical_fade(self, Rect2(sr.position.x, footer_start, sr.size.x, sr.end.y - footer_start), shade, Color(shade, 0.02))

# ── 中央可滚动区：起手 4 张 + 后备 12 张 + 出战提示 + 推荐模板 ────────────────
func _draw_scroll_content() -> void:
	if _store == null:
		return
	var ci: CanvasItem = _scroll_canvas
	var lay := _compute_layout()
	var clip_pos: Vector2 = _content_clip_rect.position
	var deck: Array = _drafts.get(_editing_deck_id, [])

	var kept: Array[Dictionary] = []
	for h in _hits:
		if not bool(h.get("in_scroll", false)):
			kept.append(h)
	_hits = kept

	var y := -_scroll_y + 12.0
	var open_cost := AdventureDeckScript.opening_cost_sum(deck)

	# 1. 起手 4 张标题
	_draw_left_text(ci, _f_bold, Vector2(36.0, y + 18.0), "起手 4 张（开局固定按序发牌）", 21, COL_GOLD)
	var cost_txt := "起手灵气 %d / 8" % open_cost
	var cw_t := _f_bold.get_string_size(cost_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	_draw_left_text(ci, _f_bold, Vector2(VIEW_W - 36.0 - cw_t, y + 18.0), cost_txt, 19, COL_GOLD_BRIGHT if open_cost <= 8 else COL_WAX_LIGHT)
	y += 32.0

	var gap_o := 14.0
	var card_w_o := (VIEW_W - 72.0 - gap_o * 3.0) / 4.0
	var card_h_o := 196.0
	for i in range(4):
		var cid := str(deck[i]) if i < deck.size() else ""
		var cr := Rect2(36.0 + float(i) * (card_w_o + gap_o), y + (0.0 if _selected_slot != i else -6.0), card_w_o, card_h_o)
		_draw_deck_slot(ci, cr, i, cid, true, clip_pos)
	y += card_h_o + 22.0

	# 2. 后备 12 张标题
	_draw_left_text(ci, _f_bold, Vector2(36.0, y + 18.0), "后备 12 张（出战时洗牌）", 20, COL_FAINT)
	var hint_op := "点两格交换 · 点一格再选收藏替换 · 长按看资料"
	var hw := _f_body.get_string_size(hint_op, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	_draw_left_text(ci, _f_body, Vector2(VIEW_W - 36.0 - hw, y + 17.0), hint_op, 15, Color(COL_FAINT, 0.78))
	y += 34.0

	var gap_r := 12.0
	var card_w_r := (VIEW_W - 72.0 - gap_r * 3.0) / 4.0
	var card_h_r := 122.0
	for row in range(3):
		for col in range(4):
			var s_idx := 4 + row * 4 + col
			var cid_r := str(deck[s_idx]) if s_idx < deck.size() else ""
			var rr := Rect2(36.0 + float(col) * (card_w_r + gap_r), y + float(row) * (card_h_r + 12.0), card_w_r, card_h_r)
			_draw_deck_slot(ci, rr, s_idx, cid_r, false, clip_pos)
	y += (card_h_r + 12.0) * 3.0 + 14.0

	# 3. 动态出战提示（与事实一致）
	var lines: PackedStringArray = lay["hints_lines"]
	var box_h := 46.0 + float(maxi(2, lines.size())) * 28.0
	var box_r := Rect2(32.0, y, VIEW_W - 64.0, box_h)
	ci.draw_rect(box_r, Color(0.11, 0.09, 0.08, 0.94), true)
	ci.draw_rect(box_r, COL_LINE, false, 1.4)
	_draw_left_text(ci, _f_bold, Vector2(box_r.position.x + 18.0, box_r.position.y + 26.0), "出战提示 · 方案 %s" % _editing_deck_id, 18, COL_GOLD)
	var ly := box_r.position.y + 54.0
	for ln in lines:
		var l_col := COL_GOLD_BRIGHT if ln.begins_with("起手可合：") else (COL_EMERALD if ln.begins_with("校勘 · 已") else COL_BODY)
		if ln.find("已禁用") >= 0:
			l_col = COL_WAX_LIGHT
		TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, ly - 6.0), ln, box_r.size.x - 32.0, 17, l_col, 13, 0.0)
		ly += 28.0
	y += box_h + 14.0

	# 4. 「试试星轨回响」（仅得鹿后显示）
	if _has_stag():
		var echo_r := Rect2(88.0, y, VIEW_W - 176.0, 50.0)
		var brass_t := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
		if brass_t != null:
			ci.draw_texture_rect(brass_t, echo_r, false, Color(1.08, 1.04, 0.96, 1.0))
		else:
			ci.draw_rect(echo_r, Color("44331d"), true)
			ci.draw_rect(echo_r, COL_GOLD, false, 1.4)
		TarotRenderer.draw_text_heavy_fit(ci, _f_bold, echo_r.get_center(), "试试「星轨回响」推荐搭配（先预览差异）", echo_r.size.x - 24.0, 19, COL_GOLD_BRIGHT, 14, 0.0)
		_hits.append({
			"id": "echo_btn",
			"rect": Rect2(echo_r.position + clip_pos, echo_r.size),
			"payload": {},
			"in_scroll": true,
		})

func _draw_deck_slot(ci: CanvasItem, r: Rect2, slot_idx: int, cid: String, is_opening: bool, clip_pos: Vector2) -> void:
	var is_sel := (_selected_slot == slot_idx)
	var is_press := (_press_id == "slot" and int(_press_payload.get("slot", -1)) == slot_idx)
	var def: Dictionary = CardData.CARDS.get(cid, {})
	var ctype := int(def.get("type", CardData.CardType.UNIT))
	var cname := AdventureDeckScript.card_name(cid)
	var ccost := AdventureDeckScript.card_cost(cid)

	if is_sel:
		ci.draw_rect(r.grow(4.0), Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.30), true)
	ci.draw_rect(Rect2(r.position + Vector2(0.0, 3.0), r.size), Color(0.0, 0.0, 0.0, 0.45), true)
	ci.draw_rect(r, Color(0.14, 0.12, 0.11, 0.98) if not is_press else Color(0.22, 0.18, 0.14, 1.0), true)

	if is_opening:
		var art_r := Rect2(r.position.x + 6.0, r.position.y + 6.0, r.size.x - 12.0, r.size.y - 44.0)
		_draw_card_art_thumb(ci, cid, ctype, art_r)
		ci.draw_rect(r, COL_GOLD_BRIGHT if is_sel else Color(0.74, 0.59, 0.35, 0.85), false, 2.8 if is_sel else 1.4)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(r.get_center().x, r.end.y - 20.0), cname, r.size.x - 10.0, 18, COL_GOLD_BRIGHT if is_sel else COL_PAPER, 13, 0.0)
	else:
		var art_r2 := Rect2(r.position.x + 6.0, r.position.y + 6.0, r.size.x - 12.0, r.size.y - 38.0)
		_draw_card_art_thumb(ci, cid, ctype, art_r2)
		ci.draw_rect(r, COL_GOLD_BRIGHT if is_sel else Color(0.58, 0.48, 0.30, 0.72), false, 2.6 if is_sel else 1.2)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(r.get_center().x, r.end.y - 16.0), cname, r.size.x - 8.0, 15, COL_GOLD_BRIGHT if is_sel else COL_BODY, 11, 0.0)

	# 左上费用圆徽
	var badge_c := r.position + Vector2(16.0, 16.0)
	ci.draw_circle(badge_c, 13.0, Color("1a1510"))
	ci.draw_arc(badge_c, 13.0, 0.0, TAU, 16, COL_GOLD, 1.4, true)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, badge_c, str(ccost), 20.0, 15, COL_GOLD_BRIGHT, 11, 0.0)

	# 右上起手序号
	if is_opening:
		var num_c := Vector2(r.end.x - 15.0, r.position.y + 15.0)
		ci.draw_circle(num_c, 11.0, COL_WAX if is_sel else Color(0.08, 0.07, 0.06, 0.85))
		ci.draw_arc(num_c, 11.0, 0.0, TAU, 14, COL_GOLD, 1.1, true)
		TarotRenderer.draw_text_fit(ci, _f_bold, num_c, str(slot_idx + 1), 16.0, 13, COL_GOLD_BRIGHT, 10, 0.0)

	_hits.append({
		"id": "slot",
		"rect": Rect2(r.position + clip_pos, r.size),
		"payload": {"slot": slot_idx, "inspect_card": cid},
		"in_scroll": true,
	})

func _draw_card_art_thumb(ci: CanvasItem, cid: String, ctype: int, dst: Rect2) -> void:
	if ctype == CardData.CardType.UNIT:
		var base_t := TarotRenderer.get_tex("res://assets/ui/card_base_t1.png")
		if base_t != null:
			ci.draw_texture_rect(base_t, dst, false, Color(0.92, 0.90, 0.86, 1.0))
		else:
			ci.draw_rect(dst, Color("2e2822"), true)
		var u_t := TarotRenderer.get_tex("res://assets/units/%s.png" % cid)
		if u_t != null:
			_draw_tex_contain(ci, u_t, dst.grow(-2.0), Color.WHITE)
	else:
		var c_t := TarotRenderer.get_tex("res://assets/cards/%s.png" % cid)
		if c_t != null:
			TarotRenderer.draw_tex_aspect_fill(ci, c_t, dst, Color.WHITE, 0.5, 1.0)
		else:
			ci.draw_rect(dst, Color("241e26"), true)

# ── 顶层框架：顶栏、A/B 切换栏、收藏抽屉、固定底栏、提示与弹层 ───────────────
func _draw_chrome() -> void:
	if _store == null:
		return
	var ci: CanvasItem = _chrome_canvas
	var lay := _compute_layout()
	var vis_top: float = float(lay["vis_top"])
	var deck_bar_y: float = float(lay["deck_bar_y"])
	var footer_top: float = float(lay["footer_top"])
	var active_id := _active_deck_id()

	var scroll_hits: Array[Dictionary] = []
	for h in _hits:
		if bool(h.get("in_scroll", false)):
			scroll_hits.append(h)
	_hits = scroll_hits
	_modal_hits.clear()

	# 1. 顶栏与底座延伸到屏幕边缘，按钮只占用安全区。
	var hy := vis_top + 55.0
	var back_r := TarotRenderer.draw_page_back(ci, _f_bold, hy, "返回", _press_id == "back")
	_hits.append({"id": "back", "rect": back_r, "payload": {}, "in_scroll": false})
	TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, hy), "我的冒险牌组", 320.0, 29, COL_GOLD, 22, 0.0)
	TarotRenderer.draw_page_rule(ci, deck_bar_y)
	var badge_txt := "出战：%s" % active_id
	var br := Rect2(VIEW_W - 152.0, hy - 20.0, 114.0, 40.0)
	ci.draw_rect(br, Color(0.28, 0.09, 0.09, 0.94), true)
	ci.draw_rect(br, COL_GOLD, false, 1.2)
	TarotRenderer.draw_text_fit(ci, _f_bold, br.get_center(), badge_txt, 100.0, 20, COL_GOLD_BRIGHT, 13, 0.0)

	# 2. A / B 切换栏 + 设为出战 + 复制到另一套
	var tab_a := Rect2(28.0, deck_bar_y + 10.0, 168.0, 48.0)
	var tab_b := Rect2(206.0, deck_bar_y + 10.0, 168.0, 48.0)
	_draw_deck_tab(ci, tab_a, "A", _editing_deck_id == "A", active_id == "A", _is_dirty("A"))
	_draw_deck_tab(ci, tab_b, "B", _editing_deck_id == "B", active_id == "B", _is_dirty("B"))
	_hits.append({"id": "tab_A", "rect": tab_a, "payload": {}, "in_scroll": false})
	_hits.append({"id": "tab_B", "rect": tab_b, "payload": {}, "in_scroll": false})

	var set_act_r := Rect2(388.0, deck_bar_y + 12.0, 148.0, 44.0)
	var is_cur_act := (_editing_deck_id == active_id)
	ci.draw_rect(set_act_r, Color(0.16, 0.24, 0.18, 0.92) if is_cur_act else Color(0.24, 0.18, 0.10, 0.94), true)
	ci.draw_rect(set_act_r, COL_EMERALD if is_cur_act else COL_GOLD, false, 1.3)
	TarotRenderer.draw_text_fit(ci, _f_bold, set_act_r.get_center(), "当前出战" if is_cur_act else "设为出战", 132.0, 17, COL_GOLD_BRIGHT if not is_cur_act else COL_EMERALD, 13, 0.0)
	if not is_cur_act:
		_hits.append({"id": "set_active", "rect": set_act_r, "payload": {}, "in_scroll": false})

	var other_id := AdventureDeckScript.other_deck_id(_editing_deck_id)
	var copy_r := Rect2(546.0, deck_bar_y + 12.0, 146.0, 44.0)
	ci.draw_rect(copy_r, Color(0.15, 0.13, 0.12, 0.95), true)
	ci.draw_rect(copy_r, COL_LINE, false, 1.3)
	TarotRenderer.draw_text_fit(ci, _f_bold, copy_r.get_center(), "复制到 %s" % other_id, 130.0, 17, COL_PAPER, 13, 0.0)
	_hits.append({"id": "copy_other", "rect": copy_r, "payload": {}, "in_scroll": false})

	# 3. 错误/提示条
	if _save_error_text != "" or _feedback_text != "":
		var er := Rect2(28.0, float(lay["err_top"]) + 4.0, VIEW_W - 56.0, 40.0)
		var is_err := (_save_error_text != "" or _feedback_is_error)
		var msg := _save_error_text if _save_error_text != "" else _feedback_text
		ci.draw_rect(er, Color(0.32, 0.08, 0.08, 0.95) if is_err else Color(0.11, 0.16, 0.13, 0.95), true)
		ci.draw_rect(er, COL_WAX_LIGHT if is_err else COL_EMERALD, false, 1.3)
		var txt_w := er.size.x - (110.0 if _save_error_text != "" else 24.0)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(er.position.x + txt_w * 0.5 + 10.0, er.get_center().y), msg, txt_w, 16, COL_GOLD_BRIGHT, 12, 0.0)
		if _save_error_text != "":
			var rr := Rect2(er.end.x - 92.0, er.position.y + 5.0, 82.0, 30.0)
			ci.draw_rect(rr, COL_WAX, true)
			ci.draw_rect(rr, COL_GOLD, false, 1.2)
			TarotRenderer.draw_text_fit(ci, _f_bold, rr.get_center(), "重试", 70.0, 16, COL_GOLD_BRIGHT, 12, 0.0)
			_hits.append({"id": "retry_save", "rect": rr, "payload": {}, "in_scroll": false})

	# 4. 可收起收藏抽屉
	if _drawer_open:
		_draw_collection_drawer(ci, Rect2(16.0, float(lay["drawer_top"]), VIEW_W - 32.0, float(lay["drawer_h"])))

	# 5. 底部固定操作栏
	TarotRenderer.draw_page_rule(ci, footer_top)

	var drawer_btn := Rect2(28.0, footer_top + 14.0, 224.0, 82.0)
	var brass_t := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
	if brass_t != null:
		ci.draw_texture_rect(brass_t, drawer_btn, false, Color(1.08, 1.04, 0.98, 1.0) if _drawer_open else Color(0.92, 0.90, 0.86, 1.0))
	else:
		ci.draw_rect(drawer_btn, Color("3c2f1f"), true)
		ci.draw_rect(drawer_btn, COL_GOLD, false, 1.3)
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, drawer_btn.get_center(), "收起收藏" if _drawer_open else "收藏抽屉", drawer_btn.size.x - 24.0, 22, COL_GOLD_BRIGHT, 16, 0.0)
	_hits.append({"id": "toggle_drawer", "rect": drawer_btn, "payload": {}, "in_scroll": false})

	var save_btn := Rect2(270.0, footer_top + 14.0, VIEW_W - 298.0, 82.0)
	var cur_dirty := _is_dirty(_editing_deck_id)
	var crimson_t := TarotRenderer.get_tex("res://assets/ui/ui_btn_crimson.png")
	if crimson_t != null:
		ci.draw_texture_rect(crimson_t, save_btn, false, Color(1.24, 1.06, 1.06, 1.0) if cur_dirty else Color(0.62, 0.58, 0.56, 0.90))
	else:
		ci.draw_rect(save_btn, COL_WAX if cur_dirty else Color("2b2625"), true)
		ci.draw_rect(save_btn, COL_GOLD if cur_dirty else COL_LINE, false, 1.4)
	var save_lbl := "保存方案 %s *" % _editing_deck_id if cur_dirty else "方案 %s 已保存" % _editing_deck_id
	TarotRenderer.draw_text_heavy_fit(ci, _f_bold, save_btn.get_center(), save_lbl, save_btn.size.x - 24.0, 24, COL_GOLD_BRIGHT if cur_dirty else COL_FAINT, 16, 0.0)
	_hits.append({"id": "save_draft", "rect": save_btn, "payload": {}, "in_scroll": false})

	# 6. 子弹层（放弃确认 / 复制覆盖确认 / 星轨回响预览）
	if _modal_kind != "":
		_draw_modal(ci)

func _draw_deck_tab(ci: CanvasItem, r: Rect2, did: String, selected: bool, is_active: bool, dirty: bool) -> void:
	ci.draw_rect(r, Color(0.24, 0.16, 0.10, 0.98) if selected else Color(0.11, 0.10, 0.10, 0.94), true)
	ci.draw_rect(r, COL_GOLD_BRIGHT if selected else COL_LINE, false, 2.2 if selected else 1.2)
	var lbl := "方案 %s%s%s" % [did, " · 出战" if is_active else "", " *" if dirty else ""]
	TarotRenderer.draw_text_fit(ci, _f_bold, r.get_center(), lbl, r.size.x - 16.0, 18, COL_GOLD_BRIGHT if selected else COL_FAINT, 13, 0.0)

func _draw_collection_drawer(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color(0.08, 0.07, 0.07, 0.97), true)
	ci.draw_rect(r, COL_GOLD, false, 1.6)
	var sel_hint := "已选第 %d 格 · 点收藏替换" % (_selected_slot + 1) if _selected_slot >= 0 else "先点上方牌槽，再点收藏替换（长按看资料）"
	_draw_left_text(ci, _f_bold, Vector2(r.position.x + 16.0, r.position.y + 24.0), sel_hint, 16, COL_GOLD if _selected_slot >= 0 else COL_FAINT)

	var col_cards := AdventureDeckScript.eligible_collection(_owned_cards())
	var has_stag := col_cards.has("stag")
	if not has_stag:
		col_cards.append("stag")
	var draft: Array = _drafts.get(_editing_deck_id, [])
	var counts := AdventureDeckScript.count_map(draft)

	# 鹿的线索位也占一格。拿到沙网后扩为两行六列，保持抽屉高度与底栏位置。
	var cols := 6 if col_cards.size() > 10 else 5
	var gap := 8.0
	var card_w := (r.size.x - 28.0 - gap * float(cols - 1)) / float(cols)
	var card_h := 94.0
	var start_y := r.position.y + 38.0
	for i in range(mini(cols * 2, col_cards.size())):
		var cid := str(col_cards[i])
		var locked := (cid == "stag" and not has_stag)
		var row := i / cols
		var col := i % cols
		var cr := Rect2(r.position.x + 14.0 + float(col) * (card_w + gap), start_y + float(row) * (card_h + 8.0), card_w, card_h)
		var cnt := int(counts.get(cid, 0))
		var full := (cnt >= AdventureDeckScript.MAX_COPIES_PER_CARD)
		ci.draw_rect(cr, Color(0.14, 0.12, 0.11, 0.96) if not locked else Color(0.09, 0.08, 0.09, 0.92), true)
		var ctype := int(CardData.CARDS.get(cid, {}).get("type", CardData.CardType.UNIT))
		if not locked:
			_draw_card_art_thumb(ci, cid, ctype, Rect2(cr.position.x + 4.0, cr.position.y + 4.0, cr.size.x - 8.0, cr.size.y - 30.0))
		else:
			var back_t := TarotRenderer.get_tex("res://assets/ui/card_back.png")
			if back_t != null:
				ci.draw_texture_rect(back_t, Rect2(cr.position.x + 6.0, cr.position.y + 4.0, cr.size.x - 12.0, cr.size.y - 30.0), false, Color(0.55, 0.50, 0.48, 0.80))
		ci.draw_rect(cr, Color(COL_WAX_LIGHT, 0.85) if (locked or full) else Color(COL_GOLD, 0.65), false, 1.4)
		var nm := "未解锁" if locked else AdventureDeckScript.card_name(cid)
		TarotRenderer.draw_text_fit(ci, _f_bold, Vector2(cr.get_center().x, cr.end.y - 14.0), nm, cr.size.x - 6.0, 14, COL_FAINT if locked else COL_PAPER, 10, 0.0)
		var badge_s := "锁" if locked else ("%d/2" % cnt)
		var bc := Vector2(cr.end.x - 16.0, cr.position.y + 12.0)
		ci.draw_rect(Rect2(bc.x - 14.0, bc.y - 9.0, 28.0, 18.0), Color(0.08, 0.06, 0.06, 0.92), true)
		TarotRenderer.draw_text_fit(ci, _f_bold, bc, badge_s, 26.0, 11, COL_WAX_LIGHT if (locked or full) else COL_GOLD_BRIGHT, 9, 0.0)
		var payload := {"card_id": cid}
		if not locked:
			payload["inspect_card"] = cid
		_hits.append({"id": "pick_card", "rect": cr, "payload": payload, "in_scroll": false})

func _draw_modal(ci: CanvasItem) -> void:
	ci.draw_rect(_screen_rect.grow(16.0), Color(0.02, 0.02, 0.03, 0.78), true)
	var mr := Rect2(54.0, 340.0, VIEW_W - 108.0, 480.0)
	ci.draw_rect(mr, Color(0.11, 0.09, 0.09, 0.98), true)
	ci.draw_rect(mr, COL_GOLD, false, 2.0)

	match _modal_kind:
		"confirm_discard":
			TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, mr.position.y + 68.0), "有未保存的改动", mr.size.x - 48.0, 32, COL_GOLD, 22, 0.0)
			TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, mr.position.y + 168.0), "离开将放弃当前草稿中的换牌与排序。\n已保存的牌组和进行中的战斗不受影响。", mr.size.x - 60.0, 20, COL_BODY, 14, 0.0)
			var b1 := Rect2(mr.position.x + 48.0, mr.end.y - 166.0, mr.size.x - 96.0, 62.0)
			var b2 := Rect2(mr.position.x + 48.0, mr.end.y - 90.0, mr.size.x - 96.0, 56.0)
			ci.draw_rect(b1, COL_WAX, true)
			ci.draw_rect(b1, COL_GOLD, false, 1.5)
			TarotRenderer.draw_text_fit(ci, _f_bold, b1.get_center(), "放弃改动并返回", b1.size.x - 20.0, 22, COL_GOLD_BRIGHT, 16, 0.0)
			ci.draw_rect(b2, Color(0.18, 0.16, 0.15, 0.96), true)
			ci.draw_rect(b2, COL_LINE, false, 1.3)
			TarotRenderer.draw_text_fit(ci, _f_bold, b2.get_center(), "继续编辑", b2.size.x - 20.0, 21, COL_PAPER, 16, 0.0)
			_modal_hits.append({"id": "modal_discard", "rect": b1, "payload": {}})
			_modal_hits.append({"id": "modal_cancel", "rect": b2, "payload": {}})

		"confirm_copy":
			var other := AdventureDeckScript.other_deck_id(_editing_deck_id)
			TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, mr.position.y + 68.0), "确认覆盖方案 %s？" % other, mr.size.x - 48.0, 31, COL_GOLD, 22, 0.0)
			TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, mr.position.y + 170.0), "方案 %s 已有自定义改动。\n覆盖后将立即写入磁盘，但不影响进行中的旧战斗。" % other, mr.size.x - 60.0, 19, COL_BODY, 14, 0.0)
			var c1 := Rect2(mr.position.x + 48.0, mr.end.y - 166.0, mr.size.x - 96.0, 62.0)
			var c2 := Rect2(mr.position.x + 48.0, mr.end.y - 90.0, mr.size.x - 96.0, 56.0)
			ci.draw_rect(c1, COL_WAX, true)
			ci.draw_rect(c1, COL_GOLD, false, 1.5)
			TarotRenderer.draw_text_fit(ci, _f_bold, c1.get_center(), "确认覆盖方案 %s" % other, c1.size.x - 20.0, 22, COL_GOLD_BRIGHT, 16, 0.0)
			ci.draw_rect(c2, Color(0.18, 0.16, 0.15, 0.96), true)
			ci.draw_rect(c2, COL_LINE, false, 1.3)
			TarotRenderer.draw_text_fit(ci, _f_bold, c2.get_center(), "取消", c2.size.x - 20.0, 21, COL_PAPER, 16, 0.0)
			_modal_hits.append({"id": "modal_confirm_copy", "rect": c1, "payload": {}})
			_modal_hits.append({"id": "modal_cancel", "rect": c2, "payload": {}})

		"echo_preview":
			var tpl := AdventureDeckScript.echo_template()
			var diff_cur := AdventureDeckScript.diff_decks(_drafts.get(_editing_deck_id, []), tpl)
			TarotRenderer.draw_text_heavy_fit(ci, _f_title, Vector2(VIEW_W * 0.5, mr.position.y + 56.0), "试试「星轨回响」", mr.size.x - 48.0, 31, COL_GOLD, 22, 0.0)
			TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, mr.position.y + 102.0), "固定起手：夜枭 · 霜狼 · 三眼鹿 · 尖刺阵（7 灵气）", mr.size.x - 48.0, 18, COL_GOLD_BRIGHT, 13, 0.0)
			var dy := mr.position.y + 148.0
			if diff_cur.is_empty():
				TarotRenderer.draw_text_fit(ci, _f_body, Vector2(VIEW_W * 0.5, dy + 20.0), "当前方案 %s 与推荐模板完全一致。" % _editing_deck_id, mr.size.x - 60.0, 19, COL_EMERALD, 14, 0.0)
			else:
				_draw_left_text(ci, _f_bold, Vector2(mr.position.x + 36.0, dy), "与当前方案 %s 的差异（共 %d 处）：" % [_editing_deck_id, diff_cur.size()], 17, COL_FAINT)
				dy += 30.0
				for k in range(mini(4, diff_cur.size())):
					var df: Dictionary = diff_cur[k]
					var tag := "起手" if bool(df["is_opening"]) else "后备"
					_draw_left_text(ci, _f_body, Vector2(mr.position.x + 42.0, dy), "%s #%d：%s → %s" % [tag, int(df["slot"]) + 1, str(df["from_name"]), str(df["to_name"])], 18, COL_PAPER)
					dy += 28.0
			var ea := Rect2(mr.position.x + 36.0, mr.end.y - 166.0, (mr.size.x - 86.0) * 0.5, 58.0)
			var eb := Rect2(ea.end.x + 14.0, mr.end.y - 166.0, (mr.size.x - 86.0) * 0.5, 58.0)
			var ec := Rect2(mr.position.x + 36.0, mr.end.y - 92.0, mr.size.x - 72.0, 52.0)
			ci.draw_rect(ea, COL_WAX, true)
			ci.draw_rect(ea, COL_GOLD, false, 1.5)
			TarotRenderer.draw_text_fit(ci, _f_bold, ea.get_center(), "应用到方案 A", ea.size.x - 16.0, 20, COL_GOLD_BRIGHT, 14, 0.0)
			ci.draw_rect(eb, Color(0.28, 0.21, 0.12, 0.96), true)
			ci.draw_rect(eb, COL_GOLD, false, 1.5)
			TarotRenderer.draw_text_fit(ci, _f_bold, eb.get_center(), "应用到方案 B", eb.size.x - 16.0, 20, COL_GOLD_BRIGHT, 14, 0.0)
			ci.draw_rect(ec, Color(0.18, 0.16, 0.15, 0.96), true)
			ci.draw_rect(ec, COL_LINE, false, 1.3)
			TarotRenderer.draw_text_fit(ci, _f_bold, ec.get_center(), "取消", ec.size.x - 20.0, 20, COL_PAPER, 15, 0.0)
			_modal_hits.append({"id": "modal_echo_A", "rect": ea, "payload": {}})
			_modal_hits.append({"id": "modal_echo_B", "rect": eb, "payload": {}})
			_modal_hits.append({"id": "modal_cancel", "rect": ec, "payload": {}})

func _draw_left_text(ci: CanvasItem, f: Font, pos: Vector2, text: String, sz: int, col: Color) -> void:
	ci.draw_string(f, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)

func _draw_tex_contain(ci: CanvasItem, tex: Texture2D, dst: Rect2, tint: Color) -> void:
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 0.0 or th <= 0.0:
		return
	var sc := minf(dst.size.x / tw, dst.size.y / th)
	var sz := Vector2(tw, th) * sc
	ci.draw_texture_rect(tex, Rect2(dst.get_center() - sz * 0.5, sz), false, tint)
