class_name AshBridge
extends RefCounted

## M6「灰烬桥」核心规则、属性成长与两波遭遇战配置模块（零 UI / Node 依赖）
## 与主战斗循环共用棋盘、技能与伤害管线；仅读取存档快照计算固定入场属性。

const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")

const BATTLE_ID := "ash_bridge"
const MAX_WAVES := 2
const BASE_MAX_HP := 4000
const HP_PER_LEVEL := 40
const XP_PER_LEVEL := 100
const MAX_LEVEL := 3
const DMG_PER_RANK := 0.02
const MAX_BOX_RANK := 2
const REPAIR_MATERIAL_COST := 2
const STARTING_MANA := 8
const BASE_MANA_PER_WAVE := 6
const START_PROG_NORMAL := -0.22
const START_PROG_ARCH := 7.0
const ARCH_CELL := Vector2i(2, 5)

static func make_default_bridge() -> Dictionary:
	return {
		"clues": [],
		"solved": false,
		"won": false,
	}

static func stats(data: Dictionary) -> Dictionary:
	var xp := maxi(0, int(data.get("xp", 0)))
	var level := clampi(1 + int(xp / XP_PER_LEVEL), 1, MAX_LEVEL)
	var max_hp := BASE_MAX_HP + (level - 1) * HP_PER_LEVEL
	var box_rank := clampi(int(data.get("box_rank", 0)), 0, MAX_BOX_RANK)
	var damage_mult := 1.0 + float(box_rank) * DMG_PER_RANK
	var power := roundi(500.0 * (float(max_hp) / float(BASE_MAX_HP) + damage_mult))
	return {
		"level": level,
		"max_hp": max_hp,
		"damage_mult": damage_mult,
		"power": power,
		"box_rank": box_rank,
	}

static func is_solved(data: Dictionary) -> bool:
	var b: Variant = data.get("bridge", {})
	if b is Dictionary:
		return bool((b as Dictionary).get("solved", false))
	return false

static func is_won(data: Dictionary) -> bool:
	var claimed: Variant = data.get("claimed", [])
	if claimed is Array and (claimed as Array).has("bridge.first_win"):
		return true
	var b: Variant = data.get("bridge", {})
	if b is Dictionary:
		return bool((b as Dictionary).get("won", false))
	return false

static func resolve_entry_summary(save_data: Dictionary) -> Dictionary:
	var b_raw: Variant = save_data.get("bridge", {})
	var b: Dictionary = b_raw if b_raw is Dictionary else make_default_bridge()
	var bb: Variant = save_data.get("bridge_battle", null)
	var has_active := bb is Dictionary and not (bb as Dictionary).is_empty() and validate_active_battle(bb)
	var solved := is_solved(save_data)
	var won := is_won(save_data)
	var clues_raw: Variant = b.get("clues", [])
	var clue_count := (clues_raw as Array).size() if clues_raw is Array else 0
	if has_active:
		var ab_wave := clampi(int((bb as Dictionary).get("wave", 1)), 1, MAX_WAVES)
		return {
			"badge": "继续第 %d 波" % ab_wave,
			"detail": "灰烬桥 · 沿用上次出战牌组",
			"accent": "gold",
		}
	if won:
		return {
			"badge": "已通关",
			"detail": "时停沙网已入藏 · 可重战",
			"accent": "emerald",
		}
	if solved:
		return {
			"badge": "可出战",
			"detail": "桥阵已解 · 迎接两波守桥战",
			"accent": "gold",
		}
	if clue_count > 0:
		return {
			"badge": "线索 %d" % clue_count,
			"detail": "灰烬桥调查中",
			"accent": "gold",
		}
	return {
		"badge": "主线开启",
		"detail": "第二张地图 · 灰烬桥",
		"accent": "crimson",
	}

static func build_verified_deck(save_data: Dictionary) -> Dictionary:
	## 原样校验 A/B 当前出战牌组，绝不强制改写玩家配牌。
	var owned: Array = save_data.get("owned_cards", [])
	var active_id := str(save_data.get("active_deck", "A"))
	if not AdventureDeckScript.deck_id_valid(active_id):
		active_id = "A"
	var deck := AdventureDeckScript.get_active_deck(save_data)
	var vres := AdventureDeckScript.validate_deck(deck, owned, STARTING_MANA)
	var errors: Array[String] = []
	for e_v in vres["errors"]:
		errors.append(str(e_v))
	var parts := AdventureDeckScript.split_deck(deck)
	var opening: Array[String] = []
	for c_v in parts["opening"]:
		opening.append(str(c_v))
	var reserve: Array[String] = []
	for c_v in parts["reserve"]:
		reserve.append(str(c_v))
	return {
		"valid": bool(vres["ok"]),
		"deck_id": active_id,
		"deck": deck.duplicate(),
		"opening_hand": opening,
		"reserve": reserve,
		"errors": errors,
	}

static func _template_enemy(wave_num: int, kind: String) -> Dictionary:
	var src := CardData.get_wave_enemies(clampi(wave_num, 1, 2))
	for item in src:
		if str(item.get("kind", "")) == kind:
			return item.duplicate(true)
	# 回退取现有小鬼/猎犬基准数值
	if kind == "hound":
		var scale_h := 0.94 if wave_num >= 2 else 0.76
		return {
			"kind": "hound",
			"hp": roundf(52.0 * scale_h),
			"speed": 74.0 + float(wave_num - 1) * 1.5,
			"dmg": 160,
			"slow_immune": false,
		}
	var scale_f := 0.94 if wave_num >= 2 else 0.76
	return {
		"kind": "fiend",
		"hp": roundf(66.0 * scale_f),
		"speed": 52.0 + float(wave_num - 1) * 1.5,
		"dmg": 180,
		"slow_immune": false,
	}

static func get_bridge_wave_enemies(wave_num: int) -> Array[Dictionary]:
	## 灰烬桥两波真实路线出怪表（取现有小鬼 fiend 与猎犬 hound）：
	## - 第 1 波：10 只小鬼仅从左上路口 (road_prog = -0.22) 进入（漏怪 1800）
	## - 第 2 波：前 4 猎犬从桥拱中央 Vector2i(2,5) (road_prog = 7.0) 出发，
	##   中间 8 小鬼从左上路口 (-0.22) 出发，后 4 猎犬再从桥拱中央 (7.0) 出发（漏怪 2720，两波共 4520）
	var clamped_w := clampi(wave_num, 1, MAX_WAVES)
	var fiend_tpl := _template_enemy(clamped_w, "fiend")
	var hound_tpl := _template_enemy(clamped_w, "hound")
	var out: Array[Dictionary] = []

	if clamped_w == 1:
		var delays_w1: Array[float] = [0.30, 0.90, 1.50, 2.50, 3.10, 3.70, 4.70, 5.30, 5.90, 6.50]
		for i in range(delays_w1.size()):
			var entry := fiend_tpl.duplicate(true)
			entry["kind"] = "fiend"
			entry["road_prog"] = START_PROG_NORMAL
			entry["delay"] = delays_w1[i]
			entry["col"] = 0
			entry["volley_slot"] = i % 3
			out.append(entry)
		return out

	var plan_w2: Array = [
		# 先锋 4 猎犬：桥拱中央 Vector2i(2,5)
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 0.30, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 0.65, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 1.00, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 1.35, "col": 2},
		# 中间 8 小鬼：左上路口 (-0.22)
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 2.20, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 2.65, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 3.10, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 3.55, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 4.45, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 4.90, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 5.35, "col": 0},
		{"kind": "fiend", "road_prog": START_PROG_NORMAL, "delay": 5.80, "col": 0},
		# 收尾 4 猎犬：桥拱中央 Vector2i(2,5)
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 6.70, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 7.05, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 7.40, "col": 2},
		{"kind": "hound", "road_prog": START_PROG_ARCH, "delay": 7.75, "col": 2},
	]
	for i in range(plan_w2.size()):
		var spec: Dictionary = plan_w2[i]
		var is_hound := str(spec["kind"]) == "hound"
		var entry := (hound_tpl if is_hound else fiend_tpl).duplicate(true)
		entry["kind"] = str(spec["kind"])
		entry["road_prog"] = float(spec["road_prog"])
		entry["delay"] = float(spec["delay"])
		entry["col"] = int(spec["col"])
		entry["volley_slot"] = i % 3
		out.append(entry)
	return out

static func wave_preview_lanes(_wave_num: int) -> Array[int]:
	# 灰烬桥按真实 U 形路线入口预告，不共用其他模式的顶部列标
	return []

static func wave_preview_text(wave_num: int) -> String:
	if clampi(wave_num, 1, MAX_WAVES) == 1:
		return "左上裂隙 · 小鬼×10 依次来袭"
	return "桥拱猎犬×8（提前放陷阱）· 左上小鬼×8"

static func wave_banner_subtitle(wave_num: int) -> String:
	if clampi(wave_num, 1, MAX_WAVES) == 1:
		return "左上入口 · 10 只小鬼"
	return "桥拱中央猎犬突袭 · 建议提前放陷阱"

static func wave_spawn_points(wave_num: int) -> Array[Dictionary]:
	if clampi(wave_num, 1, MAX_WAVES) == 1:
		return [
			{"key": "rift", "road_prog": START_PROG_NORMAL, "label": "小鬼×10", "emphasize": false},
		]
	return [
		{"key": "arch", "road_prog": START_PROG_ARCH, "label": "桥拱猎犬×8 · 提前放陷阱", "emphasize": true},
		{"key": "rift", "road_prog": START_PROG_NORMAL, "label": "小鬼×8", "emphasize": false},
	]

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
