class_name VeraEncounter
extends RefCounted

## 旧约门廊双波遭遇战规则模块（与主战斗系统共用棋盘、技能与伤害管线）
## 负责验牌、独立牌表副本、第二波末三只猎犬调度、真实追射判定与「校勘」换序。

const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")
const AshBridgeScript = preload("res://scripts/adventure/ash_bridge.gd")
const VeraStory = preload("res://scripts/adventure/vera_story.gd")
const BATTLE_ID := "vera_gate"
const MAX_WAVES := 2
const STARTING_HP := 4000
const STARTING_MANA := 8
const BASE_MANA_PER_WAVE := 6

static func build_verified_deck(save_data: Dictionary) -> Dictionary:
	## 统一通过 AdventureDeck 构建并校验当前出战牌组（A/B）。
	## 若校验失败，保留 valid=false 与具体 errors 阻止非法方案直接出战。
	var owned: Array = save_data.get("owned_cards", [])
	var active_id := str(save_data.get("active_deck", "A"))
	if not AdventureDeckScript.deck_id_valid(active_id):
		active_id = "A"
	var deck := AdventureDeckScript.get_active_deck(save_data)
	var vres := AdventureDeckScript.validate_deck(deck, owned, STARTING_MANA)
	var warnings: Array[String] = []
	var errors: Array[String] = []
	for e_v in vres["errors"]:
		errors.append(str(e_v))
	var valid := bool(vres["ok"])
	if not valid:
		for e in errors:
			warnings.append(e)
	var parts := AdventureDeckScript.split_deck(deck)
	var opening: Array[String] = []
	for c_v in parts["opening"]:
		opening.append(str(c_v))
	var reserve: Array[String] = []
	for c_v in parts["reserve"]:
		reserve.append(str(c_v))
	var hints := AdventureDeckScript.analyze_deck_hints(deck, save_data, false)
	var stag_slot := -1
	for i in range(opening.size()):
		if opening[i] == "stag":
			stag_slot = i
			break
	return {
		"valid": valid,
		"deck_id": active_id,
		"deck": deck.duplicate(),
		"opening_hand": opening,
		"reserve": reserve,
		"replace_slot": stag_slot,
		"errors": errors,
		"warnings": warnings,
		"has_owl_and_stag": bool(hints["has_owl_and_stag"]),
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

static func entry_stats(save_data: Dictionary) -> Dictionary:
	return AshBridgeScript.stats(save_data)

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
