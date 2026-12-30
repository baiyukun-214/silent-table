class_name AdventureDeck
extends RefCounted

## 独立冒险牌组规则模块（零剧情 / UI / Node 依赖）
## 负责默认牌组模板、合法性校验、交换、替换、差异预览、快捷换鹿与动态出战提示。
## 预览、保存、出战校验与门廊遭遇战统一复用本模块，方便后续关卡复用。

const DECK_SIZE := 16
const OPENING_SIZE := 4
const RESERVE_SIZE := 12
const MAX_COPIES_PER_CARD := 2
const DECK_IDS: Array[String] = ["A", "B"]

const DEFAULT_DECK_A: Array[String] = [
	"owl", "wolf", "eagle", "spike_trap",
	"owl", "wolf", "eagle", "knight",
	"knight", "spike_trap", "chain_fuse", "chain_fuse",
	"eclipse_mirror", "draw_tome", "draw_tome", "fusion_pact",
]

const DEFAULT_DECK_B: Array[String] = [
	"knight", "knight", "spike_trap", "chain_fuse",
	"owl", "owl", "wolf", "wolf",
	"eagle", "eagle", "spike_trap", "chain_fuse",
	"eclipse_mirror", "draw_tome", "draw_tome", "fusion_pact",
]

## 推荐「星轨回响」模板：A 第三格雷鹰改为三眼鹿，起手夜枭、霜狼、三眼鹿、尖刺阵（共 7 灵气）
const ECHO_TEMPLATE_DECK: Array[String] = [
	"owl", "wolf", "stag", "spike_trap",
	"owl", "wolf", "eagle", "knight",
	"knight", "spike_trap", "chain_fuse", "chain_fuse",
	"eclipse_mirror", "draw_tome", "draw_tome", "fusion_pact",
]

const ALLOWED_TYPES: Array[int] = [
	CardData.CardType.UNIT,
	CardData.CardType.TRAP,
	CardData.CardType.SPELL,
]

static func default_deck(deck_id: String) -> Array[String]:
	if deck_id == "B":
		return DEFAULT_DECK_B.duplicate()
	return DEFAULT_DECK_A.duplicate()

static func default_decks() -> Dictionary:
	return {
		"A": default_deck("A"),
		"B": default_deck("B"),
	}

static func echo_template() -> Array[String]:
	return ECHO_TEMPLATE_DECK.duplicate()

static func deck_id_valid(deck_id: String) -> bool:
	return DECK_IDS.has(deck_id)

static func other_deck_id(deck_id: String) -> String:
	return "B" if deck_id == "A" else "A"

static func card_name(cid: String) -> String:
	var bid := CardData.base_card_id(cid)
	if CardData.CARDS.has(bid):
		return str(CardData.CARDS[bid].get("name", bid))
	return cid

static func card_cost(cid: String) -> int:
	var bid := CardData.base_card_id(cid)
	if CardData.CARDS.has(bid):
		return int(CardData.CARDS[bid].get("cost", 0))
	return 0

static func is_base_allowed_card(cid: String) -> bool:
	if cid == "" or CardData.is_upgraded_id(cid):
		return false
	var bid := CardData.base_card_id(cid)
	if bid != cid or not CardData.CARDS.has(bid):
		return false
	var def: Dictionary = CardData.CARDS[bid]
	var ctype := int(def.get("type", -1))
	if not ALLOWED_TYPES.has(ctype):
		return false
	# 拒绝融合产物 / 二阶上位卡（必须基础 tier==1）
	if int(def.get("tier", 1)) != 1:
		return false
	return true

static func eligible_collection(owned_cards: Array) -> Array[String]:
	## 返回可放入冒险牌组的有效基础收藏（按守卫 → 暗牌 → 术法排序，去重）
	var units: Array[String] = []
	var traps: Array[String] = []
	var spells: Array[String] = []
	var seen: Dictionary = {}
	for raw in owned_cards:
		var cid := str(raw)
		if seen.has(cid) or not is_base_allowed_card(cid):
			continue
		seen[cid] = true
		var ctype := int(CardData.CARDS[cid].get("type", -1))
		if ctype == CardData.CardType.UNIT:
			units.append(cid)
		elif ctype == CardData.CardType.TRAP:
			traps.append(cid)
		elif ctype == CardData.CardType.SPELL:
			spells.append(cid)
	var out: Array[String] = []
	out.append_array(units)
	out.append_array(traps)
	out.append_array(spells)
	return out

static func copy_count(deck: Array, cid: String) -> int:
	var cnt := 0
	for item in deck:
		if str(item) == cid:
			cnt += 1
	return cnt

static func count_map(deck: Array) -> Dictionary:
	var counts: Dictionary = {}
	for item in deck:
		var cid := str(item)
		counts[cid] = int(counts.get(cid, 0)) + 1
	return counts

static func split_deck(deck: Array) -> Dictionary:
	var opening: Array[String] = []
	var reserve: Array[String] = []
	for i in range(deck.size()):
		if i < OPENING_SIZE:
			opening.append(str(deck[i]))
		else:
			reserve.append(str(deck[i]))
	return {"opening": opening, "reserve": reserve}

static func opening_cost_sum(deck: Array, _starting_mana: int = 8) -> int:
	var total := 0
	var lim := mini(OPENING_SIZE, deck.size())
	for i in range(lim):
		total += card_cost(str(deck[i]))
	return total

static func _to_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for item in raw:
			out.append(str(item))
	return out

static func validate_deck(deck_raw: Variant, owned_cards: Array, starting_mana: int = 8) -> Dictionary:
	## 校验单套 16 张冒险牌组。返回：
	## { "ok": bool, "deck": Array[String], "errors": Array[String], "counts": Dictionary, "opening_affordable_units": int }
	var errors: Array[String] = []
	if not (deck_raw is Array):
		return {
			"ok": false,
			"deck": [],
			"errors": ["牌组格式异常，无法识别为牌表。"],
			"counts": {},
			"opening_affordable_units": 0,
		}
	var deck := _to_string_array(deck_raw)
	if deck.size() != DECK_SIZE:
		errors.append("牌组须正好 %d 张（当前 %d 张）。" % [DECK_SIZE, deck.size()])

	var owned_set: Dictionary = {}
	for item in owned_cards:
		owned_set[str(item)] = true

	var counts: Dictionary = {}
	var affordable_units := 0
	var total_units_in_opening := 0
	var first_bad_card := ""
	for i in range(deck.size()):
		var cid := deck[i]
		if cid == "":
			errors.append("第 %d 格为空牌。" % (i + 1))
			continue
		if CardData.is_upgraded_id(cid):
			errors.append("「%s」为强化牌（带 +），冒险牌组仅可使用基础牌。" % cid)
			continue
		var bid := CardData.base_card_id(cid)
		if bid != cid or not CardData.CARDS.has(bid):
			errors.append("包含未知卡牌 ID：%s。" % cid)
			continue
		var def: Dictionary = CardData.CARDS[bid]
		var ctype := int(def.get("type", -1))
		if ctype == CardData.CardType.WEAPON:
			errors.append("「%s」为圣器/外借牌，不能放入冒险牌组。" % str(def.get("name", bid)))
			continue
		if not ALLOWED_TYPES.has(ctype):
			errors.append("「%s」类型不支持放入冒险牌组。" % str(def.get("name", bid)))
			continue
		if int(def.get("tier", 1)) != 1:
			errors.append("「%s」为融合产物或高阶神兽，不能直接编入牌组。" % str(def.get("name", bid)))
			continue
		if not owned_set.has(cid):
			if first_bad_card == "":
				first_bad_card = str(def.get("name", cid))
			errors.append("尚未拥有「%s」，无法编入牌组。" % str(def.get("name", cid)))
			continue
		var n := int(counts.get(cid, 0)) + 1
		counts[cid] = n
		if n > MAX_COPIES_PER_CARD:
			errors.append("「%s」超过上限（同种最多 %d 张）。" % [str(def.get("name", cid)), MAX_COPIES_PER_CARD])
		if i < OPENING_SIZE and ctype == CardData.CardType.UNIT:
			total_units_in_opening += 1
			if int(def.get("cost", 0)) <= starting_mana:
				affordable_units += 1

	if deck.size() >= OPENING_SIZE:
		if total_units_in_opening < 1:
			errors.append("前 %d 张起手至少需要 1 名守卫。" % OPENING_SIZE)
		elif affordable_units < 1:
			errors.append("起手守卫灵气过高，需至少 1 名开局付得起（≤%d 灵气）。" % starting_mana)

	# 去重报错，保持提示简洁清晰
	var uniq_errors: Array[String] = []
	for e in errors:
		if not uniq_errors.has(e):
			uniq_errors.append(e)

	return {
		"ok": uniq_errors.is_empty(),
		"deck": deck,
		"errors": uniq_errors,
		"counts": counts,
		"opening_affordable_units": affordable_units,
	}

static func can_replace_slot(deck: Array, slot_idx: int, new_cid: String, owned_cards: Array, starting_mana: int = 8) -> Dictionary:
	if slot_idx < 0 or slot_idx >= deck.size():
		return {"ok": false, "reason": "槽位超出范围。", "deck": deck.duplicate()}
	var old_cid := str(deck[slot_idx])
	if old_cid == new_cid:
		return {"ok": true, "reason": "", "deck": deck.duplicate(), "unchanged": true}
	if CardData.is_upgraded_id(new_cid):
		return {"ok": false, "reason": "不能放入带 + 的强化牌。", "deck": deck.duplicate()}
	if not CardData.CARDS.has(new_cid):
		return {"ok": false, "reason": "未知卡牌：%s" % new_cid, "deck": deck.duplicate()}
	var def: Dictionary = CardData.CARDS[new_cid]
	if int(def.get("tier", 1)) != 1:
		return {"ok": false, "reason": "融合产物不能直接编入牌组。", "deck": deck.duplicate()}
	if not ALLOWED_TYPES.has(int(def.get("type", -1))):
		return {"ok": false, "reason": "该类型卡牌不能编入冒险牌组。", "deck": deck.duplicate()}
	if not owned_cards.has(new_cid):
		if new_cid == "stag":
			return {"ok": false, "reason": "残章 · 被划去的名字", "deck": deck.duplicate()}
		return {"ok": false, "reason": "尚未拥有「%s」。" % str(def.get("name", new_cid)), "deck": deck.duplicate()}

	var candidate: Array[String] = _to_string_array(deck)
	candidate[slot_idx] = new_cid
	var vres := validate_deck(candidate, owned_cards, starting_mana)
	if not bool(vres["ok"]):
		var errs: Array = vres["errors"]
		return {"ok": false, "reason": str(errs[0]) if not errs.is_empty() else "替换后牌组不合法。", "deck": deck.duplicate()}
	return {"ok": true, "reason": "", "deck": candidate, "unchanged": false}

static func swap_slots(deck: Array, idx_a: int, idx_b: int, owned_cards: Array, starting_mana: int = 8) -> Dictionary:
	if idx_a < 0 or idx_a >= deck.size() or idx_b < 0 or idx_b >= deck.size():
		return {"ok": false, "reason": "槽位超出范围。", "deck": deck.duplicate()}
	if idx_a == idx_b:
		return {"ok": true, "reason": "", "deck": _to_string_array(deck), "unchanged": true}
	var candidate: Array[String] = _to_string_array(deck)
	var tmp := candidate[idx_a]
	candidate[idx_a] = candidate[idx_b]
	candidate[idx_b] = tmp
	var vres := validate_deck(candidate, owned_cards, starting_mana)
	if not bool(vres["ok"]):
		var errs: Array = vres["errors"]
		return {"ok": false, "reason": str(errs[0]) if not errs.is_empty() else "交换后起手不合法。", "deck": deck.duplicate()}
	return {"ok": true, "reason": "", "deck": candidate, "unchanged": false}

static func diff_decks(before_deck: Array, after_deck: Array) -> Array[Dictionary]:
	var diffs: Array[Dictionary] = []
	var n := maxi(before_deck.size(), after_deck.size())
	for i in range(n):
		var a := str(before_deck[i]) if i < before_deck.size() else ""
		var b := str(after_deck[i]) if i < after_deck.size() else ""
		if a != b:
			diffs.append({
				"slot": i,
				"is_opening": i < OPENING_SIZE,
				"from": a,
				"to": b,
				"from_name": card_name(a) if a != "" else "空",
				"to_name": card_name(b) if b != "" else "空",
			})
	return diffs

static func apply_quick_stag_slot(deck: Array, owned_cards: Array, target_slot: int, original_card_id: String = "") -> Dictionary:
	## 快捷换鹿：仅修改当前方案选中槽（0..3），不重置其他 15 张；
	## 若当前槽已是 stag 且提供 original_card_id，则撤销恢复原卡；遵守两张上限与守卫要求。
	if not owned_cards.has("stag"):
		return {"ok": false, "reason": "尚未拥有三眼鹿。", "deck": _to_string_array(deck), "changed": false, "reverted": false}
	if target_slot < 0 or target_slot >= OPENING_SIZE or deck.size() < OPENING_SIZE:
		return {"ok": false, "reason": "只能替换前 4 张起手槽位。", "deck": _to_string_array(deck), "changed": false, "reverted": false}
	var cur := str(deck[target_slot])
	if cur == "stag" and original_card_id != "" and original_card_id != "stag":
		var rev := can_replace_slot(deck, target_slot, original_card_id, owned_cards)
		if bool(rev["ok"]):
			return {"ok": true, "reason": "", "deck": rev["deck"], "changed": true, "reverted": true, "previous": cur}
		return {"ok": false, "reason": str(rev["reason"]), "deck": _to_string_array(deck), "changed": false, "reverted": false}
	var rep := can_replace_slot(deck, target_slot, "stag", owned_cards)
	if not bool(rep["ok"]):
		return {"ok": false, "reason": str(rep["reason"]), "deck": _to_string_array(deck), "changed": false, "reverted": false}
	return {"ok": true, "reason": "", "deck": rep["deck"], "changed": not bool(rep.get("unchanged", false)), "reverted": false, "previous": cur}

static func apply_echo_template(owned_cards: Array) -> Dictionary:
	if not owned_cards.has("stag"):
		return {"ok": false, "reason": "尚未获得三眼鹿，暂未开放星轨回响模板。", "deck": []}
	var tpl := echo_template()
	var vres := validate_deck(tpl, owned_cards)
	if not bool(vres["ok"]):
		var errs: Array = vres["errors"]
		return {"ok": false, "reason": str(errs[0]) if not errs.is_empty() else "模板校验未通过。", "deck": []}
	return {"ok": true, "reason": "", "deck": tpl}

static func migrate_v1_deck_a(owned_cards: Array, replace_slot: int) -> Array[String]:
	## 旧档 v1 迁入：复原原先 4 张起手（含合法的 vera.replace_slot）+ 12 张后备
	var deck := default_deck("A")
	if owned_cards.has("stag") and replace_slot >= 0 and replace_slot < OPENING_SIZE:
		deck[replace_slot] = "stag"
	return deck

static func repair_decks_in_save(save_data: Dictionary) -> Dictionary:
	## 检查并修复 A / B 两套牌组：只修复受影响的一套并收集警告，不动另一套和收藏。
	var owned: Array = save_data.get("owned_cards", [])
	var raw_decks: Variant = save_data.get("decks", {})
	var warnings: Array[String] = []
	var repaired_ids: Array[String] = []
	var out_decks: Dictionary = {}

	var src_dict: Dictionary = raw_decks if raw_decks is Dictionary else {}
	for did in DECK_IDS:
		if not src_dict.has(did):
			out_decks[did] = default_deck(did)
			if raw_decks is Dictionary and not (raw_decks as Dictionary).is_empty():
				warnings.append("牌组 %s 缺失，已恢复默认配置。" % did)
				repaired_ids.append(did)
			continue
		var vres := validate_deck(src_dict[did], owned)
		if bool(vres["ok"]):
			out_decks[did] = vres["deck"]
		else:
			out_decks[did] = default_deck(did)
			var errs: Array = vres["errors"]
			var why := str(errs[0]) if not errs.is_empty() else "数据异常"
			warnings.append("牌组 %s 已修复为默认配置（原因：%s）。" % [did, why])
			repaired_ids.append(did)

	var active := str(save_data.get("active_deck", "A"))
	if not deck_id_valid(active):
		active = "A"
		warnings.append("当前出战牌组标识异常，已切回 A。")

	return {
		"active_deck": active,
		"decks": out_decks,
		"warnings": warnings,
		"repaired_ids": repaired_ids,
	}

static func get_active_deck(save_data: Dictionary) -> Array[String]:
	var active := str(save_data.get("active_deck", "A"))
	if not deck_id_valid(active):
		active = "A"
	var decks: Variant = save_data.get("decks", {})
	if decks is Dictionary and (decks as Dictionary).has(active):
		return _to_string_array((decks as Dictionary)[active])
	return default_deck(active)

static func get_deck_by_id(save_data: Dictionary, deck_id: String) -> Array[String]:
	var did := deck_id if deck_id_valid(deck_id) else "A"
	var decks: Variant = save_data.get("decks", {})
	if decks is Dictionary and (decks as Dictionary).has(did):
		return _to_string_array((decks as Dictionary)[did])
	return default_deck(did)

static func analyze_deck_hints(deck: Array, save_data: Dictionary, proofread_used: bool = false) -> Dictionary:
	## 事实一致的出战提示分析：
	## - fusion_status: 按起手实际组合列出所有原典融合（区分 起手可合 / 后备有搭档 / 整副缺少）
	## - trap_count / opening_trap_count: 按卡型真实计算暗牌数量
	## - proofread: 按已解锁且整副含夜枭+三眼鹿判定（未获得羁绊不剧透）
	var owned: Array = save_data.get("owned_cards", [])
	var bonds: Array = save_data.get("bonds", [])
	var v: Dictionary = save_data.get("vera", {})
	var has_proofread_bond := bonds.has("proofread") or bool(v.get("echo_unlocked", false))

	var opening_counts: Dictionary = {}
	var reserve_counts: Dictionary = {}
	var total_counts: Dictionary = {}
	var opening_traps := 0
	var total_traps := 0
	var opening_cost := 0

	for i in range(deck.size()):
		var cid := str(deck[i])
		var bid := CardData.base_card_id(cid)
		if not CardData.CARDS.has(bid):
			continue
		var def: Dictionary = CardData.CARDS[bid]
		var ctype := int(def.get("type", -1))
		total_counts[bid] = int(total_counts.get(bid, 0)) + 1
		if i < OPENING_SIZE:
			opening_counts[bid] = int(opening_counts.get(bid, 0)) + 1
			opening_cost += int(def.get("cost", 0))
			if ctype == CardData.CardType.TRAP:
				opening_traps += 1
		else:
			reserve_counts[bid] = int(reserve_counts.get(bid, 0)) + 1
		if ctype == CardData.CardType.TRAP:
			total_traps += 1

	var ready_fusions: Array[Dictionary] = []
	var reserve_fusions: Array[Dictionary] = []
	var missing_fusions: Array[Dictionary] = []

	for f_raw in CardData.FUSIONS:
		var f: Dictionary = f_raw
		var a := str(f["a"])
		var b := str(f["b"])
		var res := str(f["result"])
		var res_name := card_name(res)
		var a_name := card_name(a)
		var b_name := card_name(b)
		var pair_cost := card_cost(a) + card_cost(b)
		var need_same := (a == b)
		var open_a := int(opening_counts.get(a, 0))
		var open_b := int(opening_counts.get(b, 0))
		var tot_a := int(total_counts.get(a, 0))
		var tot_b := int(total_counts.get(b, 0))
		var status := "missing"
		if need_same:
			if open_a >= 2:
				status = "ready"
			elif tot_a >= 2:
				status = "reserve"
		else:
			if open_a >= 1 and open_b >= 1:
				status = "ready"
			elif tot_a >= 1 and tot_b >= 1:
				status = "reserve"

		# 若未拥有三眼鹿，涉及 stag 的融合暂不剧透具体配方
		if (a == "stag" or b == "stag") and not owned.has("stag"):
			continue

		var entry := {
			"a": a,
			"b": b,
			"result": res,
			"label": "%s＋%s → %s（%d 灵气）" % [a_name, b_name, res_name, pair_cost],
			"short_label": "%s＋%s→%s" % [a_name, b_name, res_name],
			"cost": pair_cost,
			"status": status,
		}
		if status == "ready":
			ready_fusions.append(entry)
		elif status == "reserve":
			reserve_fusions.append(entry)
		else:
			missing_fusions.append(entry)

	var has_owl := int(total_counts.get("owl", 0)) > 0 and owned.has("owl")
	var has_stag := int(total_counts.get("stag", 0)) > 0 and owned.has("stag")
	var owl_in_opening := int(opening_counts.get("owl", 0)) > 0
	var stag_in_opening := int(opening_counts.get("stag", 0)) > 0
	var has_owl_and_stag := has_owl and has_stag

	var proofread_text := ""
	var proofread_state := "locked" # locked | disabled | ready | used
	if has_proofread_bond:
		if has_owl_and_stag:
			if proofread_used:
				proofread_state = "used"
				proofread_text = "校勘 · 本场已使用"
			elif owl_in_opening and stag_in_opening:
				proofread_state = "ready"
				proofread_text = "校勘 · 已就绪（夜枭与三眼鹿均在起手）"
			else:
				proofread_state = "ready"
				var where_parts: Array[String] = []
				if not owl_in_opening:
					where_parts.append("夜枭在后备")
				if not stag_in_opening:
					where_parts.append("三眼鹿在后备")
				proofread_text = "校勘 · 已启用（%s，整副已带齐）" % "，".join(PackedStringArray(where_parts))
		else:
			proofread_state = "disabled"
			var miss_p: Array[String] = []
			if not has_owl:
				miss_p.append("夜枭")
			if not has_stag:
				miss_p.append("三眼鹿")
			proofread_text = "校勘 · 已禁用（牌组缺少%s）" % "与".join(PackedStringArray(miss_p))

	var trap_text := ""
	if opening_traps > 0:
		trap_text = "起手含 %d 张暗牌 · 整副 %d 张暗牌" % [opening_traps, total_traps]
	elif total_traps > 0:
		trap_text = "起手无暗牌 · 后备 %d 张暗牌" % total_traps
	else:
		trap_text = "整副不含暗牌"

	return {
		"opening_cost": opening_cost,
		"opening_traps": opening_traps,
		"total_traps": total_traps,
		"trap_text": trap_text,
		"ready_fusions": ready_fusions,
		"reserve_fusions": reserve_fusions,
		"missing_fusions": missing_fusions,
		"has_owl_and_stag": has_owl_and_stag,
		"owl_in_opening": owl_in_opening,
		"stag_in_opening": stag_in_opening,
		"proofread_unlocked": has_proofread_bond,
		"proofread_state": proofread_state,
		"proofread_text": proofread_text,
	}

static func format_summary_lines(deck: Array, save_data: Dictionary, proofread_used: bool = false) -> PackedStringArray:
	var h := analyze_deck_hints(deck, save_data, proofread_used)
	var lines := PackedStringArray()
	var ready: Array = h["ready_fusions"]
	var reserve: Array = h["reserve_fusions"]
	if not ready.is_empty():
		var parts: Array[String] = []
		for item in ready:
			parts.append(str((item as Dictionary)["label"]))
		lines.append("起手可合：" + "；".join(PackedStringArray(parts)))
	else:
		lines.append("起手可合：暂无原典融合组合")
	if not reserve.is_empty():
		var rparts: Array[String] = []
		for item in reserve:
			rparts.append(str((item as Dictionary)["short_label"]))
		lines.append("后备有搭档：" + "、".join(PackedStringArray(rparts)))
	lines.append(str(h["trap_text"]))
	if bool(h["proofread_unlocked"]) and str(h["proofread_text"]) != "":
		lines.append(str(h["proofread_text"]))
	return lines
