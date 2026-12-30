class_name VeraEncounter
extends RefCounted

## 旧约门廊双波遭遇战规则模块（与主战斗系统共用棋盘、技能与伤害管线）
## 负责验牌、独立牌表副本、第二波末三只猎犬调度、真实追射判定与「校勘」换序。

const VeraStory = preload("res://scripts/adventure/vera_story.gd")
const BATTLE_ID := "vera_gate"
const MAX_WAVES := 2
const STARTING_HP := 4000
const STARTING_MANA := 8
const BASE_MANA_PER_WAVE := 6

static func build_verified_deck(save_data: Dictionary) -> Dictionary:
	var owned: Array = save_data.get("owned_cards", [])
	var v: Dictionary = save_data.get("vera", {})
	var raw_slot := int(v.get("replace_slot", -1))
	var warnings: Array[String] = []
	var slot := raw_slot

	if slot < -1 or slot > 3:
		warnings.append("起手替换槽位异常，已回退默认起手。")
		slot = -1
	if slot >= 0 and not owned.has("stag"):
		warnings.append("尚未拥有三眼鹿，已回退默认起手。")
		slot = -1

	var opening: Array[String] = VeraStory.DEFAULT_HAND.duplicate()
	if slot >= 0:
		opening[slot] = "stag"

	var reserve: Array[String] = VeraStory.RESERVE_DECK.duplicate()

	# 校验：全部为已拥有基础 ID、每种最多两张、起手 4 + 后备 12、起手至少一个守卫
	var counts: Dictionary = {}
	var unit_in_hand := 0
	var valid := (opening.size() == 4 and reserve.size() == 12)
	for cid in opening:
		var bid := CardData.base_card_id(cid)
		if bid != cid or not owned.has(bid) or not CardData.CARDS.has(bid):
			valid = false
			break
		counts[bid] = int(counts.get(bid, 0)) + 1
		if int(counts[bid]) > 2:
			valid = false
			break
		if int(CardData.CARDS[bid].get("type", -1)) == CardData.CardType.UNIT:
			unit_in_hand += 1
	if valid and unit_in_hand < 1:
		valid = false
	if valid:
		for cid in reserve:
			var bid := CardData.base_card_id(cid)
			if bid != cid or not owned.has(bid) or not CardData.CARDS.has(bid):
				valid = false
				break
			counts[bid] = int(counts.get(bid, 0)) + 1
			if int(counts[bid]) > 2:
				valid = false
				break

	if not valid:
		warnings.append("编队校验失败，已安全回退默认起手。")
		opening = VeraStory.DEFAULT_HAND.duplicate()
		reserve = VeraStory.RESERVE_DECK.duplicate()
		slot = -1

	var has_owl_and_stag := owned.has("stag") and owned.has("owl") and (opening.has("owl") or reserve.has("owl")) and (opening.has("stag") or reserve.has("stag"))
	return {
		"opening_hand": opening,
		"reserve": reserve,
		"replace_slot": slot,
		"warnings": warnings,
		"has_owl_and_stag": has_owl_and_stag,
	}

static func get_gate_wave_enemies(wave_num: int) -> Array[Dictionary]:
	# 复制十波第 1 / 2 波数组，绝不修改 CardData 原数据
	var clamped_w := clampi(wave_num, 1, MAX_WAVES)
	var src := CardData.get_wave_enemies(clamped_w)
	var out: Array[Dictionary] = []
	for item in src:
		out.append(item.duplicate(true))
	if clamped_w == 2 and out.size() >= 16:
		# 第二波取索引 1、4、7 的猎犬，分别与索引 13、14、15 交换怪物属性，保留各位置 delay 与 volley_slot
		var swap_pairs: Array = [[1, 13], [4, 14], [7, 15]]
		const ATTR_KEYS: Array[String] = ["kind", "hp", "speed", "dmg", "slow_immune"]
		for pair in swap_pairs:
			var a: int = pair[0]
			var b: int = pair[1]
			for k in ATTR_KEYS:
				var tmp: Variant = out[a].get(k)
				out[a][k] = out[b].get(k)
				out[b][k] = tmp
	return out

static func wave_preview_text(wave_num: int) -> String:
	if wave_num == 2:
		return "最后一拨有三头黑墨猎犬"
	return "旧约门廊 · 灰雾前哨"

static func is_valid_prophet_echo_hit(
	battle_context: String,
	phase_is_battle: bool,
	has_owl_and_stag: bool,
	shooter_unit: Dictionary,
	hit_landed: bool
) -> bool:
	if battle_context != BATTLE_ID:
		return false
	if not phase_is_battle or not has_owl_and_stag or not hit_landed:
		return false
	var fusion: Variant = shooter_unit.get("fusion", {})
	if not (fusion is Dictionary) or (fusion as Dictionary).is_empty():
		return false
	var fd: Dictionary = fusion
	if not bool(fd.get("is_mythic", false)):
		return false
	if str(fd.get("id", "")) != "prophet":
		return false
	var sources: Variant = fd.get("sources", [])
	if not (sources is Array) or (sources as Array).size() < 2:
		return false
	var s0 := CardData.base_card_id(str((sources as Array)[0]))
	var s1 := CardData.base_card_id(str((sources as Array)[1]))
	return (s0 == "owl" and s1 == "stag") or (s0 == "stag" and s1 == "owl")

static func is_proofread_equipped(save_data: Dictionary, has_owl_and_stag: bool) -> bool:
	var bonds: Array = save_data.get("bonds", [])
	var v: Dictionary = save_data.get("vera", {})
	return (bonds.has("proofread") or bool(v.get("echo_unlocked", false))) and has_owl_and_stag

static func can_use_proofread(
	save_data: Dictionary,
	has_owl_and_stag: bool,
	proofread_used: bool,
	draw_pile_size: int
) -> Dictionary:
	if not is_proofread_equipped(save_data, has_owl_and_stag):
		return {"ok": false, "reason": "未满足校勘条件"}
	if proofread_used:
		return {"ok": false, "reason": "本场已使用"}
	if draw_pile_size < 2:
		return {"ok": false, "reason": "牌库不足两张"}
	return {"ok": true, "reason": ""}

static func peek_top_two(draw_pile: Array) -> Array[String]:
	var n := draw_pile.size()
	if n < 2:
		return []
	# _draw_cards 使用 pop_back()：末项是下一张，倒数第二项是下下张
	return [str(draw_pile[n - 1]), str(draw_pile[n - 2])]

static func apply_proofread(draw_pile: Array, swap: bool) -> bool:
	var n := draw_pile.size()
	if n < 2:
		return false
	if swap:
		var tmp: Variant = draw_pile[n - 1]
		draw_pile[n - 1] = draw_pile[n - 2]
		draw_pile[n - 2] = tmp
	return true

static func validate_active_battle(ab: Variant) -> bool:
	if not (ab is Dictionary):
		return false
	var d: Dictionary = ab
	if str(d.get("battle_id", "")) != BATTLE_ID:
		return false
	var w := int(d.get("wave", 0))
	if w < 1 or w > MAX_WAVES:
		return false
	if not (d.get("hand", null) is Array) or not (d.get("draw_pile", null) is Array) or not (d.get("discard_pile", null) is Array):
		return false
	return true
