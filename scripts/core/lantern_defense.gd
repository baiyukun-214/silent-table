class_name LanternDefense
extends RefCounted

## M7「守灯」反偷袭玩法纯配置与规则辅助模块（零 UI / Node 依赖）
## 仅服务于经典十波与灰烬桥第 2 波，绝不影响旧约门廊、竞速或普通敌人。

# ── 统一标记字段键名（Enemies / Spawn Queue / Save Checkpoint 共用）──────────
const KEY_IS_RAIDER := "lantern_raider"         # bool: 是否为窃灯猎犬
const KEY_LANE := "lantern_lane"                # String: "left" | "gate"
const KEY_LANTERN_PROG := "lantern_prog"        # float: 该路金灯所在 road_prog
const KEY_LOSS_DMG := "lantern_loss_dmg"        # int: 越灯时造成的道心损失
const KEY_STEALTHED := "lantern_stealthed"      # bool: 是否仍在雾中（显形后永久 false）
const KEY_REVEALED_REASON := "lantern_reveal_reason" # String: "" | "guard" | "trap" | "spell"
const KEY_SETTLED := "lantern_settled"          # bool: 是否已完成拦下或越灯结算（防重复计数/扣伤）

# ── 路线与规则常量 ───────────────────────────────────────────────────────────
const LANE_LEFT := "left"
const LANE_GATE := "gate"

const SPAWN_PROG_LEFT := -0.22
const LANTERN_PROG_LEFT := 4.0      # U_ROAD_CELLS[4] = Vector2i(0, 4)
const LANTERN_CELL_LEFT := Vector2i(0, 4)

const SPAWN_PROG_GATE := 7.0        # U_ROAD_CELLS[7] = Vector2i(2, 5)
const LANTERN_PROG_GATE := 11.0     # U_ROAD_CELLS[11] = Vector2i(4, 3)
const LANTERN_CELL_GATE := Vector2i(4, 3)
const SPAWN_CELL_GATE := Vector2i(2, 5)

const FIRST_SPAWN_DELAY := 3.2
const SPAWN_INTERVAL := 0.65
const DUAL_LANE_STAGGER := 3.0
const REVEAL_RADIUS_CELLS := 1.65
const FULL_INTERCEPT_MANA_REWARD := 2

const SHORT_TIP := "守卫站金格，每格照一只 · 暗牌可破雾"
const BRIDGE_LOSS_PER_RAIDER := 160

# 预留给备战调防入口 / 换牌操作的顶部左右槽位（UI 不可遮挡）
const RESERVED_LEFT_RECT := Rect2(106.0, 250.0, 154.0, 60.0)
const RESERVED_RIGHT_RECT := Rect2(460.0, 250.0, 154.0, 60.0)

# 相邻内坛可站岗格（3×5 内坛范围 x∈[1..3], y∈[0..4]）
const GUARD_CELLS_LEFT: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3), Vector2i(1, 4),
]
const GUARD_CELLS_GATE: Array[Vector2i] = [
	Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 2),
]
const GUARD_FOCUS_LEFT: Array[Vector2i] = [
	Vector2i(1, 3), Vector2i(1, 4),
]
const GUARD_FOCUS_GATE: Array[Vector2i] = [
	Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 3),
]

# 经典十波守灯配置（2/3/4/5/7/8/10；其余 1/6/9 保留喘息）
const CLASSIC_WAVES: Dictionary = {
	2: {"left": 2, "gate": 0, "loss": 100, "teaching": true},
	3: {"left": 3, "gate": 0, "loss": 160, "teaching": false},
	4: {"left": 0, "gate": 2, "loss": 130, "teaching": false},
	5: {"left": 0, "gate": 4, "loss": 240, "teaching": false},
	7: {"left": 4, "gate": 0, "loss": 260, "teaching": false},
	8: {"left": 3, "gate": 3, "loss": 300, "teaching": false},
	10: {"left": 4, "gate": 4, "loss": 360, "teaching": false},
}

const BRIDGE_WAVE := 2
const BRIDGE_TAIL_RAIDER_COUNT := 4

static func has_wave(context: String, wave_num: int) -> bool:
	if context == "classic":
		return CLASSIC_WAVES.has(wave_num)
	if context == "ash_bridge":
		return wave_num == BRIDGE_WAVE
	return false

static func get_wave_config(context: String, wave_num: int) -> Dictionary:
	if context == "classic" and CLASSIC_WAVES.has(wave_num):
		var src: Dictionary = CLASSIC_WAVES[wave_num]
		return src.duplicate(true)
	if context == "ash_bridge" and wave_num == BRIDGE_WAVE:
		return {
			"left": 0,
			"gate": BRIDGE_TAIL_RAIDER_COUNT,
			"loss": BRIDGE_LOSS_PER_RAIDER,
			"teaching": false,
		}
	return {}

static func get_loss_damage(context: String, wave_num: int) -> int:
	var cfg: Dictionary = get_wave_config(context, wave_num)
	return int(cfg.get("loss", 0))

static func spawn_prog_for_lane(lane: String) -> float:
	return SPAWN_PROG_GATE if lane == LANE_GATE else SPAWN_PROG_LEFT

static func lantern_prog_for_lane(lane: String) -> float:
	return LANTERN_PROG_GATE if lane == LANE_GATE else LANTERN_PROG_LEFT

static func lantern_cell_for_lane(lane: String) -> Vector2i:
	return LANTERN_CELL_GATE if lane == LANE_GATE else LANTERN_CELL_LEFT

static func spawn_col_for_lane(lane: String) -> int:
	return 2 if lane == LANE_GATE else 0

static func lane_label(lane: String) -> String:
	return "雾门" if lane == LANE_GATE else "左路"

static func guard_cells_for_lane(lane: String) -> Array[Vector2i]:
	return GUARD_CELLS_GATE if lane == LANE_GATE else GUARD_CELLS_LEFT

static func is_focus_guard_cell(lane: String, cell: Vector2i) -> bool:
	var focus: Array[Vector2i] = GUARD_FOCUS_GATE if lane == LANE_GATE else GUARD_FOCUS_LEFT
	return focus.has(cell)

static func route_progs_for_lane(lane: String) -> Array[int]:
	if lane == LANE_GATE:
		return [7, 8, 9, 10, 11]
	return [0, 1, 2, 3, 4]

static func make_empty_state() -> Dictionary:
	return {
		"active": false,
		"context": "",
		"wave": 0,
		"total": 0,
		"intercepted": 0,
		"spent_posts": {},
		"breached": 0,
		"loss_per_raider": 0,
		"reward_mana": 0,
		"reward_granted": false,
		"reward_claimed_wave": -1,
		"lanes": {},
	}

static func make_wave_state(context: String, wave_num: int, has_next_wave: bool) -> Dictionary:
	var cfg: Dictionary = get_wave_config(context, wave_num)
	if cfg.is_empty():
		return make_empty_state()
	var left_cnt: int = int(cfg.get("left", 0))
	var gate_cnt: int = int(cfg.get("gate", 0))
	var total: int = left_cnt + gate_cnt
	if total <= 0:
		return make_empty_state()
	var loss_dmg: int = int(cfg.get("loss", 0))
	var lanes: Dictionary = {}
	if left_cnt > 0:
		lanes[LANE_LEFT] = {
			"lane": LANE_LEFT,
			"spawn_prog": SPAWN_PROG_LEFT,
			"lantern_prog": LANTERN_PROG_LEFT,
			"total": left_cnt,
			"intercepted": 0,
			"breached": 0,
			"first_delay": FIRST_SPAWN_DELAY,
		}
	if gate_cnt > 0:
		var gate_delay: float = FIRST_SPAWN_DELAY + (DUAL_LANE_STAGGER if left_cnt > 0 else 0.0)
		if context == "ash_bridge":
			gate_delay = 6.70
		lanes[LANE_GATE] = {
			"lane": LANE_GATE,
			"spawn_prog": SPAWN_PROG_GATE,
			"lantern_prog": LANTERN_PROG_GATE,
			"total": gate_cnt,
			"intercepted": 0,
			"breached": 0,
			"first_delay": gate_delay,
		}
	return {
		"active": true,
		"context": context,
		"wave": wave_num,
		"total": total,
		"intercepted": 0,
		"spent_posts": {},
		"breached": 0,
		"loss_per_raider": loss_dmg,
		"reward_mana": FULL_INTERCEPT_MANA_REWARD if has_next_wave else 0,
		"reward_granted": false,
		"reward_claimed_wave": -1,
		"lanes": lanes,
	}

static func normalize_loaded_state(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return make_empty_state()
	var d: Dictionary = raw
	if not bool(d.get("active", false)):
		return make_empty_state()
	var out: Dictionary = make_empty_state()
	out["active"] = true
	out["context"] = str(d.get("context", ""))
	out["wave"] = int(d.get("wave", 0))
	out["total"] = maxi(0, int(d.get("total", 0)))
	out["intercepted"] = maxi(0, int(d.get("intercepted", 0)))
	out["breached"] = maxi(0, int(d.get("breached", 0)))
	out["loss_per_raider"] = maxi(0, int(d.get("loss_per_raider", 0)))
	out["reward_mana"] = maxi(0, int(d.get("reward_mana", 0)))
	out["reward_granted"] = bool(d.get("reward_granted", false))
	out["reward_claimed_wave"] = int(d.get("reward_claimed_wave", -1))
	if d.get("spent_posts") is Dictionary:
		out["spent_posts"] = d["spent_posts"].duplicate()
	var raw_lanes: Variant = d.get("lanes", {})
	var clean_lanes: Dictionary = {}
	if raw_lanes is Dictionary:
		for k_v in (raw_lanes as Dictionary).keys():
			var k: String = str(k_v)
			var lv: Variant = (raw_lanes as Dictionary)[k_v]
			if lv is Dictionary:
				var ld: Dictionary = lv
				clean_lanes[k] = {
					"lane": str(ld.get("lane", k)),
					"spawn_prog": float(ld.get("spawn_prog", spawn_prog_for_lane(k))),
					"lantern_prog": float(ld.get("lantern_prog", lantern_prog_for_lane(k))),
					"total": maxi(0, int(ld.get("total", 0))),
					"intercepted": maxi(0, int(ld.get("intercepted", 0))),
					"breached": maxi(0, int(ld.get("breached", 0))),
					"first_delay": float(ld.get("first_delay", FIRST_SPAWN_DELAY)),
				}
	out["lanes"] = clean_lanes
	return out

static func mark_queue_item(item: Dictionary, lane: String, loss_dmg: int) -> void:
	item["kind"] = "hound"
	item["dmg"] = loss_dmg
	item["col"] = spawn_col_for_lane(lane)
	item["road_prog"] = spawn_prog_for_lane(lane)
	item[KEY_IS_RAIDER] = true
	item[KEY_LANE] = lane
	item[KEY_LANTERN_PROG] = lantern_prog_for_lane(lane)
	item[KEY_LOSS_DMG] = loss_dmg
	item[KEY_STEALTHED] = true
	item[KEY_REVEALED_REASON] = ""
	item[KEY_SETTLED] = false

static func apply_classic_wave_raiders(queue: Array[Dictionary], wave_num: int) -> Dictionary:
	var cfg: Dictionary = get_wave_config("classic", wave_num)
	if cfg.is_empty():
		return {"applied": false, "left": 0, "gate": 0, "loss": 0}
	var left_cnt: int = int(cfg.get("left", 0))
	var gate_cnt: int = int(cfg.get("gate", 0))
	var total_needed: int = left_cnt + gate_cnt
	var loss_dmg: int = int(cfg.get("loss", 0))

	# 仅替换原有小鬼/猎犬，保留总数与 Boss；优先挑选猎犬，不足时补小鬼
	var candidate_indices: Array[int] = []
	for i in range(queue.size()):
		if str(queue[i].get("kind", "")) == "hound":
			candidate_indices.append(i)
	for i in range(queue.size()):
		if candidate_indices.size() >= total_needed:
			break
		if str(queue[i].get("kind", "")) == "fiend":
			candidate_indices.append(i)

	var assigned_left: int = 0
	var assigned_gate: int = 0
	var pick_n: int = mini(total_needed, candidate_indices.size())
	for k in range(pick_n):
		var q_idx: int = candidate_indices[k]
		var item: Dictionary = queue[q_idx]
		var lane: String = LANE_LEFT if assigned_left < left_cnt else LANE_GATE
		var delay: float = FIRST_SPAWN_DELAY
		if lane == LANE_LEFT:
			delay = FIRST_SPAWN_DELAY + float(assigned_left) * SPAWN_INTERVAL
			assigned_left += 1
		else:
			var base_gate: float = FIRST_SPAWN_DELAY + (DUAL_LANE_STAGGER if left_cnt > 0 else 0.0)
			delay = base_gate + float(assigned_gate) * SPAWN_INTERVAL
			assigned_gate += 1
		mark_queue_item(item, lane, loss_dmg)
		item["delay"] = delay

	# 按 delay 升序重排，保证 _update_battle 的队列弹出顺序准确
	queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = float(a.get("delay", 0.0))
		var db: float = float(b.get("delay", 0.0))
		if absf(da - db) > 0.0001:
			return da < db
		var ra: int = 1 if bool(a.get(KEY_IS_RAIDER, false)) else 0
		var rb: int = 1 if bool(b.get(KEY_IS_RAIDER, false)) else 0
		return ra < rb
	)
	return {"applied": pick_n > 0, "left": assigned_left, "gate": assigned_gate, "loss": loss_dmg}

static func apply_ash_bridge_wave_raiders(queue: Array[Dictionary], wave_num: int) -> Dictionary:
	if wave_num != BRIDGE_WAVE:
		return {"applied": false, "left": 0, "gate": 0, "loss": 0}
	# 仅将现有后 4 只桥拱猎犬（road_prog >= 1.0）标为雾门窃灯猎犬；原位置、delay 与顺序不变
	var arch_indices: Array[int] = []
	for i in range(queue.size()):
		var it: Dictionary = queue[i]
		if str(it.get("kind", "")) == "hound" and float(it.get("road_prog", SPAWN_PROG_LEFT)) >= 1.0:
			arch_indices.append(i)
	var take_cnt: int = mini(BRIDGE_TAIL_RAIDER_COUNT, arch_indices.size())
	var start_k: int = arch_indices.size() - take_cnt
	for k in range(start_k, arch_indices.size()):
		var item: Dictionary = queue[arch_indices[k]]
		var orig_delay: float = float(item.get("delay", 0.0))
		var orig_prog: float = float(item.get("road_prog", SPAWN_PROG_GATE))
		var orig_col: int = int(item.get("col", 2))
		mark_queue_item(item, LANE_GATE, BRIDGE_LOSS_PER_RAIDER)
		item["delay"] = orig_delay
		item["road_prog"] = orig_prog
		item["col"] = orig_col
	return {"applied": take_cnt > 0, "left": 0, "gate": take_cnt, "loss": BRIDGE_LOSS_PER_RAIDER}

static func road_prog_to_grid_pos(road_cells: Array[Vector2i], prog: float) -> Vector2:
	if road_cells.is_empty():
		return Vector2.ZERO
	var max_idx: int = road_cells.size() - 1
	if prog <= 0.0:
		return Vector2(road_cells[0]) + Vector2(0.0, prog)
	if prog >= float(max_idx):
		return Vector2(road_cells[max_idx]) + Vector2(0.0, -(prog - float(max_idx)))
	var i0: int = clampi(int(floor(prog)), 0, max_idx - 1)
	var frac: float = prog - float(i0)
	return Vector2(road_cells[i0]).lerp(Vector2(road_cells[i0 + 1]), frac)

static func is_guard_in_reveal_range(guard_cell: Vector2i, road_cells: Array[Vector2i], enemy_prog: float) -> bool:
	var e_grid: Vector2 = road_prog_to_grid_pos(road_cells, enemy_prog)
	return Vector2(guard_cell).distance_to(e_grid) <= REVEAL_RADIUS_CELLS

static func is_enemy_raider(enemy: Dictionary) -> bool:
	return bool(enemy.get(KEY_IS_RAIDER, false))

static func is_enemy_stealthed(enemy: Dictionary) -> bool:
	return bool(enemy.get(KEY_IS_RAIDER, false)) and bool(enemy.get(KEY_STEALTHED, false))

static func is_enemy_revealed_raider(enemy: Dictionary) -> bool:
	return bool(enemy.get(KEY_IS_RAIDER, false)) and not bool(enemy.get(KEY_STEALTHED, false))

static func can_card_type_break_fog(card_type: int) -> bool:
	return card_type == CardData.CardType.TRAP or card_type == CardData.CardType.SPELL

static func lane_summary_text(state: Dictionary, guards: Dictionary) -> String:
	var lanes: Dictionary = state.get("lanes", {})
	var parts: Array[String] = []
	for lane in [LANE_LEFT, LANE_GATE]:
		if not lanes.has(lane):
			continue
		var occupied := 0
		for cell in guard_cells_for_lane(lane):
			if guards.has(cell):
				occupied += 1
		parts.append("%s %d岗/%d只" % [lane_label(lane), occupied, int(lanes[lane]["total"])])
	return " · ".join(PackedStringArray(parts))
