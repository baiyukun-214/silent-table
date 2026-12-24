extends Node2D

# ── Layout Constants (720 x 1280 Portrait) ───────────────────────────────────
const VIEW_W := 720.0
const VIEW_H := 1280.0
const COLS := 3
const ROWS := 5
const GRID_RECT := Rect2(73.0, 233.0, 574.0, 690.0)
const ROW_YS: Array[float] = [233.0, 349.0, 474.0, 610.0, 758.0, 923.0]
const GRID_TOP_LEFT_X := 135.0
const GRID_TOP_RIGHT_X := 585.0
const GRID_BOT_LEFT_X := 73.0
const GRID_BOT_RIGHT_X := 647.0
const CELL_W := 180.0
const CELL_H := 138.0
const MAX_HAND := 5
const MAX_WAVES := 10
const MAX_HP := 4000
const DRAW_COST := 2

const BTN_DRAW := Rect2(70.0, 958.0, 134.0, 46.0)
const BTN_WAVE := Rect2(212.0, 958.0, 178.0, 46.0)
const BTN_SPEED := Rect2(398.0, 958.0, 74.0, 46.0)
const BTN_RESET := Rect2(480.0, 958.0, 86.0, 46.0)
const BTN_MUTE := Rect2(574.0, 958.0, 76.0, 46.0)

const BTN_TITLE_START := Rect2(232.0, 816.0, 256.0, 66.0)
const BTN_CODEX := Rect2(548.0, 150.0, 116.0, 28.0)
const BTN_CARD_SKIP := Rect2(235.0, 838.0, 250.0, 50.0)
const CODEX_RECT := Rect2(52.0, 218.0, VIEW_W - 104.0, 690.0)

enum Phase { TITLE, PREP, BATTLE, CARD_PICK, RELIC_PICK, VICTORY, DEFEAT }

# ── Fonts & State ────────────────────────────────────────────────────────────
var font: SystemFont
var sfx: TarotSfx
var phase: Phase = Phase.TITLE
var wave: int = 1
var hp: int = MAX_HP
var mana: int = 7
var max_mana_per_wave: int = 6

var hand: Array[String] = []
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []
var card_choices: Array[String] = []
var pending_card_pick_after_relic: bool = false
var codex_open: bool = false
var hover_pick_idx: int = -1

var selected_hand_idx: int = -1
var drag_hand_idx: int = -1
var is_dragging: bool = false
var drag_start_pos := Vector2.ZERO
var drag_pos := Vector2.ZERO
var hover_cell := Vector2i(-1, -1)
var hover_pos := Vector2(-999.0, -999.0)
var hover_hand_idx: int = -1
var hover_relic_idx: int = -1

var grid_units: Dictionary = {}   # Vector2i -> Dictionary
var grid_traps: Dictionary = {}   # Vector2i -> Dictionary
var enemies: Array[Dictionary] = []
var spawn_queue: Array[Dictionary] = []
var wave_timer: float = 0.0

var relics: Array[String] = []
var relic_choices: Array[String] = []
var bell_used: bool = false
var hourglass_used_this_wave: bool = false

var chain_count: int = 0
var chain_decay_timer: float = 0.0
var chain_bonus_mult: float = 0.5 # 每层连锁 +50% 伤害
var battle_speed: float = 1.0
var wave_preview_text: String = ""
var wave_preview_is_boss: bool = false
var max_chain: int = 0
var total_kills: int = 0
var total_fusions: int = 0

var hitstop_timer: float = 0.0
var shake_timer: float = 0.0
var shake_strength: float = 0.0
var global_time: float = 0.0
var toast_text: String = ""
var toast_timer: float = 0.0

var flip_fx: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var floaters: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	font = SystemFont.new()
	font.font_names = PackedStringArray([
		"PingFang SC", "STHeiti", "Hiragino Sans GB",
		"Noto Sans CJK SC", "Microsoft YaHei", "sans-serif"
	])
	sfx = TarotSfx.new()
	add_child(sfx)
	_start_new_game()
	phase = Phase.TITLE

func _start_new_game() -> void:
	phase = Phase.PREP
	wave = 1
	hp = MAX_HP
	mana = 8
	hand.clear()
	draw_pile.clear()
	discard_pile.clear()
	card_choices.clear()
	pending_card_pick_after_relic = false
	codex_open = false
	hover_pick_idx = -1
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	hover_cell = Vector2i(-1, -1)
	hover_pos = Vector2(-999.0, -999.0)
	hover_hand_idx = -1
	hover_relic_idx = -1
	grid_units.clear()
	grid_traps.clear()
	enemies.clear()
	spawn_queue.clear()
	relics.clear()
	relic_choices.clear()
	bell_used = false
	hourglass_used_this_wave = false
	chain_count = 0
	chain_decay_timer = 0.0
	chain_bonus_mult = 0.5
	battle_speed = 1.0
	max_chain = 0
	total_kills = 0
	total_fusions = 0
	flip_fx.clear()
	bolts.clear()
	particles.clear()
	floaters.clear()
	wave_timer = 0.0

	# 起手赠送 1 件开局法器 & 4 张均衡手牌 + 12 张随机洗好抽牌堆（共 16 张）
	relics.append("eye")
	hand = ["wolf", "eagle", "spike_trap", "chain_fuse"]
	draw_pile.assign(CardData.STARTER_DRAW_PILE)
	_shuffle_strings(draw_pile)
	_refresh_wave_preview()
	_show_toast("点击或拖拽手牌落位棋盘，第 1 波可随时开启")
	queue_redraw()

func _process(delta: float) -> void:
	global_time += delta
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - delta)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		queue_redraw()
		return

	var sim_delta := delta * (battle_speed if phase == Phase.BATTLE else 1.0)
	if chain_decay_timer > 0.0:
		chain_decay_timer -= sim_delta
		if chain_decay_timer <= 0.0:
			chain_count = 0

	# 动画衰减
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["kick"] = maxf(0.0, float(u["kick"]) - sim_delta * 4.5)
		u["flash"] = maxf(0.0, float(u["flash"]) - sim_delta * 5.0)

	_update_fx(sim_delta)

	if phase == Phase.BATTLE:
		_update_battle(sim_delta)

	queue_redraw()

func _update_battle(delta: float) -> void:
	wave_timer += delta

	# 刷怪（沿微透视列中心进入）
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", rng.randi_range(0, COLS - 1)))
		var spawn_y := ROW_YS[0] - 18.0
		var pos := Vector2(_lane_x(col, spawn_y), spawn_y)
		enemies.append({
			"kind": item["kind"],
			"col": col,
			"pos": pos,
			"hp": float(item["hp"]),
			"max_hp": float(item["hp"]),
			"speed": float(item["speed"]),
			"dmg": int(item["dmg"]),
			"flash": 0.0,
			"freeze": 0.0,
			"root": 0.0,
			"vuln": 1.0,
			"wobble": rng.randf() * TAU,
			"dead": false,
		})

	# 重置骑士阻挡计数
	var blocked_by: Dictionary = {}
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var block_cap: int = int(CardData.CARDS[u["id"]].get("block", 0))
		if block_cap > 0:
			blocked_by[key] = block_cap

	# 敌人移动 & 触发盖卡
	for e: Dictionary in enemies:
		if bool(e["dead"]):
			continue
		e["wobble"] = float(e["wobble"]) + delta * 6.5
		e["flash"] = maxf(0.0, float(e["flash"]) - delta * 5.5)
		e["freeze"] = maxf(0.0, float(e["freeze"]) - delta)
		e["root"] = maxf(0.0, float(e["root"]) - delta)

		var cell := _pos_to_cell(e["pos"])
		var is_blocked := false
		if cell.x >= 0 and blocked_by.has(cell) and int(blocked_by[cell]) > 0:
			is_blocked = true
			blocked_by[cell] = int(blocked_by[cell]) - 1
			var knight: Dictionary = grid_units[cell]
			if rng.randf() < delta * 1.4:
				_damage_enemy(e, 14.0 * _unit_dmg_mult(knight), false)
			if bool(e["dead"]):
				continue

		if float(e["root"]) <= 0.0 and not is_blocked:
			var spd := float(e["speed"]) * (0.52 if float(e["freeze"]) > 0.0 else 1.0)
			var ny := float(e["pos"].y) + spd * delta
			e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)

		# 检查踩到盖卡
		cell = _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tr: Dictionary = grid_traps[cell]
			var tid: String = tr["id"]
			var trigger: String = CardData.CARDS[tid]["trigger"]
			if trigger == "step":
				_trigger_trap(cell, e)
			elif trigger == "low_hp" and float(e["hp"]) <= float(e["max_hp"]) * 0.55:
				_trigger_trap(cell, e)

		# 抵达底线扣道心
		if float(e["pos"].y) >= ROW_YS[5] + 6.0 and not bool(e["dead"]):
			e["dead"] = true
			_take_core_damage(int(e["dmg"]))

	# 我方石雕守卫攻击
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["cd"] = float(u["cd"]) - delta
		if float(u["cd"]) > 0.0:
			continue
		var data: Dictionary = CardData.CARDS[u["id"]]
		var range_px := float(data["range"]) * CELL_H
		var u_pos := _cell_center(key)
		var target: Dictionary = _find_target(u_pos, range_px)
		if target.is_empty():
			continue
		u["cd"] = float(data["rate"])
		u["kick"] = 1.0
		var dmg := float(data["dmg"]) * _unit_dmg_mult(u)
		var col: Color = data.get("color", CardData.COL_GOLD_FX)
		_damage_enemy(target, dmg, false)
		if sfx != null:
			sfx.play_attack()
		bolts.append({"a": u_pos + Vector2(0, -14), "b": target["pos"], "col": col, "t": 0.16, "max_t": 0.16, "seed": rng.randi()})

		if float(data.get("slow", 0.0)) > 0.0:
			target["freeze"] = maxf(float(target["freeze"]), 2.2)

		var chain_hits: int = int(data.get("chain_hits", 0))
		if chain_hits > 0:
			var prev_pos: Vector2 = target["pos"]
			var hit_list: Array = [target]
			for _h in range(chain_hits):
				var nxt := _find_nearest_excluding(prev_pos, 260.0, hit_list)
				if nxt.is_empty():
					break
				hit_list.append(nxt)
				_damage_enemy(nxt, dmg * 0.72, false)
				bolts.append({"a": prev_pos, "b": nxt["pos"], "col": CardData.COL_GOLD_FX, "t": 0.18, "max_t": 0.18, "seed": rng.randi()})
				prev_pos = nxt["pos"]

		var aoe: float = float(data.get("aoe", 0.0))
		if aoe > 0.0:
			for other: Dictionary in enemies:
				if other != target and not bool(other["dead"]) and other["pos"].distance_to(target["pos"]) <= aoe * CELL_W:
					_damage_enemy(other, dmg * 0.65, false)

	# 清理死亡敌人
	for i in range(enemies.size() - 1, -1, -1):
		if bool(enemies[i]["dead"]):
			enemies.remove_at(i)

	# 波次结束判定
	if phase == Phase.BATTLE and spawn_queue.is_empty() and enemies.is_empty():
		_finish_wave()

func _trigger_trap(cell: Vector2i, trigger_enemy: Dictionary) -> void:
	if not grid_traps.has(cell):
		return
	var tr: Dictionary = grid_traps[cell]
	var tid: String = tr["id"]
	grid_traps.erase(cell)

	chain_count += 1
	max_chain = maxi(max_chain, chain_count)
	var trigger_chain := chain_count
	chain_decay_timer = 2.8
	var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
	var data: Dictionary = CardData.CARDS[tid]
	var base_dmg := float(data["dmg"])
	var c_pos := _cell_center(cell)
	# 清理同格残留的「已盖牌」提示浮字，避免翻牌正面出现叠字
	for fi in range(floaters.size() - 1, -1, -1):
		if str(floaters[fi]["text"]) == "已盖牌" and floaters[fi]["pos"].distance_to(c_pos) < 80.0:
			floaters.remove_at(fi)

	# 翻牌视觉演出（卡背压扁翻开 + 旋转暗金法阵）& 递增顿帧震屏 & 音效
	flip_fx.append({
		"pos": c_pos, "t": 0.58, "max_t": 0.58,
		"id": tid, "name": data["name"], "roman": data.get("roman", ""), "chain": trigger_chain,
	})
	hitstop_timer = maxf(hitstop_timer, minf(0.035 + float(trigger_chain) * 0.022, 0.11))
	_add_shake(0.18 + float(trigger_chain) * 0.05, 5.5 + float(trigger_chain) * 3.2)
	_spawn_burst(c_pos, CardData.COL_GOLD_FX, 12 + mini(trigger_chain * 5, 20))
	if trigger_chain >= 2:
		_spawn_burst(c_pos, CardData.COL_GOLD_BRIGHT, 8)
	if sfx != null:
		sfx.play_chain(trigger_chain)

	var label := "CHAIN ×%d  %.1f倍!" % [chain_count, mult] if chain_count >= 2 else "翻牌 · %s!" % data["name"]
	_add_floater(c_pos + Vector2(0, -34), label, CardData.COL_GOLD_BRIGHT, 22 if chain_count >= 2 else 18)

	# 法器：全知之眼 翻牌+1灵气
	if relics.has("eye"):
		mana += 1

	# 星界先知被动：翻牌射出双金箭
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var extra_bolts: int = int(CardData.CARDS[u["id"]].get("on_flip_bolts", 0))
		if extra_bolts > 0:
			u["kick"] = 1.0
			for _b in range(extra_bolts):
				var tgt := _find_target(_cell_center(key), 999.0)
				if not tgt.is_empty():
					_damage_enemy(tgt, 52.0 * mult, true)
					bolts.append({"a": _cell_center(key) + Vector2(0, -20), "b": tgt["pos"], "col": CardData.COL_GOLD_BRIGHT, "t": 0.22, "max_t": 0.22, "seed": rng.randi()})

	# 执行触发效果（秘银沙漏：首张盖卡双发）
	var times := 1
	if relics.has("hourglass") and not hourglass_used_this_wave:
		hourglass_used_this_wave = true
		times = 2
		_add_floater(c_pos + Vector2(0, -60), "秘银沙漏 · 双发!", CardData.COL_BRASS_LIGHT, 16)

	for _r in range(times):
		match tid:
			"spike_trap":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 0.95:
						e["root"] = 2.0
						e["vuln"] = 1.35
						_damage_enemy(e, base_dmg * mult, true)
			"eclipse_mirror":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.4:
						var ny := maxf(ROW_YS[0] + 10.0, float(e["pos"].y) - 210.0)
						e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)
						_damage_enemy(e, base_dmg * mult, true)
						bolts.append({"a": c_pos, "b": e["pos"], "col": CardData.COL_WAX_LIGHT, "t": 0.25, "max_t": 0.25, "seed": rng.randi()})
			"chain_fuse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.1:
						_damage_enemy(e, base_dmg * mult, true)
				# 自动引爆上下左右相邻盖卡！
				var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
				for d: Vector2i in dirs:
					var nc := cell + d
					if grid_traps.has(nc):
						bolts.append({"a": c_pos, "b": _cell_center(nc), "col": CardData.COL_GOLD_FX, "t": 0.28, "max_t": 0.28, "seed": rng.randi()})
						_trigger_trap(nc, trigger_enemy)
			"chalice_doom":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * 1.45:
						_damage_enemy(e, base_dmg * mult, true)

	# 法器：双匙印 连锁>=3 全屏落雷
	if relics.has("keys") and trigger_chain >= 3:
		_add_floater(GRID_RECT.get_center(), "双匙印 · 全屏落雷!", CardData.COL_GOLD_BRIGHT, 26)
		for e: Dictionary in enemies:
			if not bool(e["dead"]):
				_damage_enemy(e, 95.0 * mult, true)
				bolts.append({"a": Vector2(e["pos"].x, GRID_RECT.position.y), "b": e["pos"], "col": CardData.COL_GOLD_BRIGHT, "t": 0.28, "max_t": 0.28, "seed": rng.randi()})

func _damage_enemy(e: Dictionary, raw_dmg: float, from_trap: bool) -> void:
	if bool(e["dead"]):
		return
	var dmg := raw_dmg * float(e["vuln"])
	e["hp"] = float(e["hp"]) - dmg
	e["flash"] = 1.0
	if from_trap:
		_add_floater(e["pos"] + Vector2(rng.randf_range(-14, 14), -18), str(int(roundf(dmg))), CardData.COL_GOLD_FX, 16)
	if float(e["hp"]) <= 0.0:
		e["dead"] = true
		total_kills += 1
		if sfx != null:
			sfx.play_enemy_kill()
		_spawn_burst(e["pos"], CardData.COL_INK_EDGE, 8)
		var cell := _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tid: String = grid_traps[cell]["id"]
			if CardData.CARDS[tid]["trigger"] == "death":
				_trigger_trap(cell, e)

func _take_core_damage(amount: int) -> void:
	hp -= amount
	_add_shake(0.26, 9.0)
	if sfx != null:
		sfx.play_core_hit()
	_add_floater(Vector2(VIEW_W * 0.5, ROW_YS[5] - 12.0), "-%d 道心" % amount, CardData.COL_WAX_LIGHT, 22)
	if hp <= 0:
		if relics.has("bell") and not bell_used:
			bell_used = true
			hp = 1200
			for e: Dictionary in enemies:
				e["dead"] = true
				_spawn_burst(e["pos"], CardData.COL_GOLD_FX, 10)
			_show_toast("黑金金钟发动！免死并震退全屏妖物")
		else:
			hp = 0
			phase = Phase.DEFEAT

func _finish_wave() -> void:
	if wave >= MAX_WAVES:
		phase = Phase.VICTORY
		if sfx != null:
			sfx.play_fusion()
		return
	# 三眼鹿 / 先知 产出灵气
	var bonus_mana := 0
	for key: Vector2i in grid_units.keys():
		bonus_mana += int(CardData.CARDS[grid_units[key]["id"]].get("mana_gen", 0))
	mana += max_mana_per_wave + bonus_mana
	chain_bonus_mult = 0.5
	chain_count = 0
	hourglass_used_this_wave = false
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	codex_open = false

	# 第 3 / 5 / 8 波击败守关妖王 → 先择法器，再衔接战后三选一抽卡
	if wave == 3 or wave == 5 or wave == 8:
		var pool: Array[String] = []
		for r_id: String in CardData.RELICS.keys():
			if not relics.has(r_id):
				pool.append(r_id)
		_shuffle_strings(pool)
		relic_choices = pool.slice(0, mini(3, pool.size()))
		if relic_choices.size() > 0:
			pending_card_pick_after_relic = true
			phase = Phase.RELIC_PICK
			_show_toast("击败守关妖王！请先选择 1 件法器")
			return

	_enter_card_pick("第 %d 波捷报 · 灵气 +%d，请择 1 张牌入库" % [wave, max_mana_per_wave + bonus_mana])

func _enter_card_pick(msg: String) -> void:
	_prepare_card_choices()
	phase = Phase.CARD_PICK
	hover_pick_idx = -1
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	_show_toast(msg)

func _prepare_card_choices() -> void:
	card_choices.clear()
	var unit_pool: Array[String] = []
	var non_unit_pool: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if int(CardData.CARDS[cid]["type"]) == CardData.CardType.UNIT:
			unit_pool.append(cid)
		else:
			non_unit_pool.append(cid)
	_shuffle_strings(unit_pool)
	_shuffle_strings(non_unit_pool)
	if unit_pool.size() > 0:
		card_choices.append(unit_pool[0])
	if non_unit_pool.size() > 0:
		card_choices.append(non_unit_pool[0])
	var rest: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if not card_choices.has(cid):
			rest.append(cid)
	_shuffle_strings(rest)
	while card_choices.size() < 3 and rest.size() > 0:
		card_choices.append(rest.pop_back())
	_shuffle_strings(card_choices)

func _advance_to_next_wave(msg: String) -> void:
	wave += 1
	phase = Phase.PREP
	hover_pick_idx = -1
	_refresh_wave_preview()
	_draw_cards(2)
	_show_toast(msg)

func _refresh_wave_preview() -> void:
	var list := CardData.get_wave_enemies(wave)
	wave_preview_is_boss = CardData.BOSS_WAVES.has(wave)
	if wave_preview_is_boss:
		wave_preview_text = "第 %d 波预告：共 %d 敌 · 含守关妖王！请提前设伏" % [wave, list.size()]
	else:
		wave_preview_text = "第 %d 波预告：共 %d 敌 · 拖拽或点击手牌布阵" % [wave, list.size()]

func _shuffle_strings(arr: Array[String]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

func _start_wave() -> void:
	if phase != Phase.PREP:
		return
	codex_open = false
	phase = Phase.BATTLE
	selected_hand_idx = -1
	wave_timer = 0.0
	spawn_queue = CardData.get_wave_enemies(wave)
	for item: Dictionary in spawn_queue:
		item["col"] = rng.randi_range(0, COLS - 1)
	_show_toast("第 %d 波开始！盖卡将在触发时自动翻开" % wave)

func _draw_cards(count: int) -> int:
	var drawn := 0
	for _i in range(count):
		if hand.size() >= MAX_HAND:
			break
		if draw_pile.is_empty():
			if not discard_pile.is_empty():
				draw_pile.assign(discard_pile)
				discard_pile.clear()
				_shuffle_strings(draw_pile)
				_show_toast("牌库已重洗（%d 张）" % draw_pile.size())
			else:
				# 极端兜底：抽弃皆空时从标准卡池补抽防死锁
				var fallback: String = CardData.DRAW_POOL[rng.randi_range(0, CardData.DRAW_POOL.size() - 1)]
				draw_pile.append(fallback)
		var cid: String = draw_pile.pop_back()
		hand.append(cid)
		drawn += 1
	return drawn

func _try_play_card(idx: int, cell: Vector2i) -> void:
	if idx < 0 or idx >= hand.size():
		return
	var cid: String = hand[idx]
	var data: Dictionary = CardData.CARDS[cid]
	var cost: int = int(data["cost"])
	if mana < cost:
		_show_toast("灵气不足（需要 %d）" % cost)
		return

	var ctype: int = int(data["type"])
	if ctype == CardData.CardType.UNIT:
		if not grid_units.has(cell):
			# 放置到空格
			mana -= cost
			grid_units[cell] = {"id": cid, "cd": 0.25, "kick": 1.0, "flash": 0.8}
			hand.remove_at(idx)
			discard_pile.append(cid)
			selected_hand_idx = -1
			_spawn_burst(_cell_center(cell), CardData.COL_IVORY, 8)
			if sfx != null:
				sfx.play_unit_place()
		else:
			# 献祭 / 融合到已有石雕！
			var existing: Dictionary = grid_units[cell]
			var fused := CardData.find_fusion(existing["id"], cid)
			if fused != "":
				mana -= cost
				total_fusions += 1
				grid_units[cell] = {"id": fused, "cd": 0.2, "kick": 1.2, "flash": 1.0}
				hand.remove_at(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_spawn_burst(_cell_center(cell), CardData.COL_GOLD_BRIGHT, 18)
				_add_shake(0.22, 8.0)
				_add_floater(_cell_center(cell) + Vector2(0, -54), "融合 · %s!" % CardData.CARDS[fused]["name"], CardData.COL_GOLD_BRIGHT, 22)
				if sfx != null:
					sfx.play_fusion()
				if relics.has("serpent"):
					_draw_cards(2)
			elif int(CardData.CARDS[existing["id"]]["tier"]) == 1:
				# 普通双卡献祭强化为上位圣殿巨像
				mana -= cost
				total_fusions += 1
				grid_units[cell] = {"id": "colossus", "cd": 0.2, "kick": 1.2, "flash": 1.0}
				hand.remove_at(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_spawn_burst(_cell_center(cell), CardData.COL_BRASS_LIGHT, 16)
				_add_floater(_cell_center(cell) + Vector2(0, -54), "献祭召唤 · 圣殿巨像!", CardData.COL_GOLD_FX, 20)
				if sfx != null:
					sfx.play_fusion()
				if relics.has("serpent"):
					_draw_cards(2)
			else:
				_show_toast("此处已是上位神兽")

	elif ctype == CardData.CardType.TRAP:
		if grid_traps.has(cell):
			_show_toast("此格已埋有暗牌")
			return
		mana -= cost
		grid_traps[cell] = {"id": cid}
		hand.remove_at(idx)
		discard_pile.append(cid)
		selected_hand_idx = -1
		_spawn_burst(_cell_center(cell), CardData.COL_WAX_LIGHT, 7)
		_add_floater(_cell_center(cell), "已盖牌", CardData.COL_IVORY, 16)
		if sfx != null:
			sfx.play_trap_place()

	elif ctype == CardData.CardType.SPELL:
		match cid:
			"fusion_pact":
				if _auto_fuse_on_board():
					mana -= cost
					total_fusions += 1
					hand.remove_at(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					if sfx != null:
						sfx.play_fusion()
					if relics.has("serpent"):
						_draw_cards(2)
				else:
					_show_toast("场上暂无可融合的一对灵兽")
			"draw_tome":
				mana -= cost
				hand.remove_at(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_draw_cards(2)
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("秘典抽牌：抽取 2 张")
			"overload":
				mana -= cost
				hand.remove_at(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				chain_bonus_mult += 0.5
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("黑金超载：本波连锁每层 +50% 伤害")

func _auto_fuse_on_board() -> bool:
	var keys := grid_units.keys()
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var ka: Vector2i = keys[i]
			var kb: Vector2i = keys[j]
			var fused := CardData.find_fusion(grid_units[ka]["id"], grid_units[kb]["id"])
			if fused != "":
				var pa := _cell_center(ka)
				var pb := _cell_center(kb)
				grid_units.erase(kb)
				grid_units[ka] = {"id": fused, "cd": 0.15, "kick": 1.2, "flash": 1.0}
				bolts.append({"a": pb, "b": pa, "col": CardData.COL_GOLD_BRIGHT, "t": 0.35, "max_t": 0.35, "seed": rng.randi()})
				_spawn_burst(pa, CardData.COL_GOLD_BRIGHT, 22)
				_add_shake(0.24, 9.0)
				_add_floater(pa + Vector2(0, -54), "融合 · %s!" % CardData.CARDS[fused]["name"], CardData.COL_GOLD_BRIGHT, 23)
				return true
	return false

# ── Input (支持拖拽布阵 + 兼容点击与数字键 1-5 + 浮层拦截) ─────────────────────
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover(event.position)
		if not codex_open and drag_hand_idx >= 0 and drag_hand_idx < hand.size():
			drag_pos = event.position
			if not is_dragging and drag_pos.distance_to(drag_start_pos) >= 12.0:
				is_dragging = true
				selected_hand_idx = drag_hand_idx
	elif event is InputEventKey and event.pressed and not event.echo:
		if codex_open and event.keycode == KEY_ESCAPE:
			codex_open = false
			if sfx != null:
				sfx.play_ui_click()
			return
		if phase == Phase.TITLE and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_KP_ENTER):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
			return
		if not codex_open and (phase == Phase.PREP or phase == Phase.BATTLE):
			if event.keycode >= KEY_1 and event.keycode <= KEY_5:
				var idx: int = event.keycode - KEY_1
				if idx < hand.size():
					selected_hand_idx = -1 if selected_hand_idx == idx else idx
					if sfx != null:
						sfx.play_ui_click()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if codex_open:
				if BTN_CODEX.has_point(event.position) or not CODEX_RECT.has_point(event.position):
					codex_open = false
					if sfx != null:
						sfx.play_ui_click()
				return
			if phase == Phase.PREP or phase == Phase.BATTLE:
				for i in range(hand.size()):
					if _hand_card_rect(i).has_point(event.position):
						drag_hand_idx = i
						drag_start_pos = event.position
						drag_pos = event.position
						is_dragging = false
						return
			_handle_click(event.position)
		else:
			if drag_hand_idx >= 0:
				var idx := drag_hand_idx
				var was_drag := is_dragging
				drag_hand_idx = -1
				is_dragging = false
				if idx < hand.size():
					var is_spell := int(CardData.CARDS[hand[idx]]["type"]) == CardData.CardType.SPELL
					if was_drag:
						var cell := _pos_to_cell(event.position)
						if cell.x >= 0:
							_try_play_card(idx, cell)
						elif is_spell and event.position.y < 960.0:
							_try_play_card(idx, Vector2i(1, 2))
						else:
							selected_hand_idx = -1
					else:
						if is_spell and selected_hand_idx == idx:
							_try_play_card(idx, Vector2i(1, 2))
						else:
							selected_hand_idx = -1 if selected_hand_idx == idx else idx
							if sfx != null:
								sfx.play_ui_click()

func _update_hover(pos: Vector2) -> void:
	hover_pos = pos
	hover_pick_idx = -1
	if phase == Phase.CARD_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(card_choices.size()):
			if _pick_card_rect(i, card_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if phase == Phase.RELIC_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(relic_choices.size()):
			if _relic_card_rect(i, relic_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if codex_open or (phase != Phase.PREP and phase != Phase.BATTLE):
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		return
	hover_cell = _pos_to_cell(pos)
	hover_hand_idx = -1
	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			hover_hand_idx = i
			break
	hover_relic_idx = -1
	for i in range(5):
		if pos.distance_to(_relic_slot_center(i)) <= 36.0:
			hover_relic_idx = i
			break

func _handle_click(pos: Vector2) -> void:
	if phase == Phase.TITLE:
		if BTN_TITLE_START.has_point(pos):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
		return

	if phase == Phase.RELIC_PICK:
		for i in range(relic_choices.size()):
			var r := _relic_card_rect(i, relic_choices.size())
			if r.has_point(pos):
				relics.append(relic_choices[i])
				var rname: String = CardData.RELICS[relic_choices[i]]["name"]
				relic_choices.clear()
				hover_pick_idx = -1
				if sfx != null:
					sfx.play_ui_click()
				if pending_card_pick_after_relic:
					pending_card_pick_after_relic = false
					_enter_card_pick("获得法器【%s】，请择 1 张牌入库" % rname)
				else:
					_advance_to_next_wave("获得法器【%s】，进入第 %d 波" % [rname, wave + 1])
				return
		return

	if phase == Phase.CARD_PICK:
		for i in range(card_choices.size()):
			var cr := _pick_card_rect(i, card_choices.size())
			if cr.has_point(pos):
				var chosen: String = card_choices[i]
				var cname: String = CardData.CARDS[chosen]["name"]
				draw_pile.append(chosen)
				card_choices.clear()
				if sfx != null:
					sfx.play_ui_click()
				_advance_to_next_wave("【%s】已入牌库 · 进入第 %d 波" % [cname, wave + 1])
				return
		if BTN_CARD_SKIP.has_point(pos):
			mana += 1
			card_choices.clear()
			if sfx != null:
				sfx.play_ui_click()
			_advance_to_next_wave("跳过择牌 · 灵气 +1，进入第 %d 波" % (wave + 1))
		return

	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		var retry := Rect2(VIEW_W * 0.5 - 110, VIEW_H * 0.5 + 80, 220, 64)
		if retry.has_point(pos):
			_start_new_game()
			if sfx != null:
				sfx.play_ui_click()
		return

	# 右上角典籍/配方按钮
	if BTN_CODEX.has_point(pos):
		codex_open = not codex_open
		selected_hand_idx = -1
		if sfx != null:
			sfx.play_ui_click()
		return

	# 操作栏按钮
	if BTN_SPEED.has_point(pos):
		battle_speed = 2.0 if battle_speed < 1.5 else 1.0
		if sfx != null:
			sfx.play_ui_click()
		_show_toast("已切换至 2× 战斗倍速" if battle_speed > 1.5 else "已恢复 1× 常速")
		return
	if BTN_MUTE.has_point(pos):
		if sfx != null:
			var now_muted := sfx.toggle_mute()
			if not now_muted:
				sfx.play_ui_click()
			_show_toast("已开启音效" if not now_muted else "已静音")
		return
	if BTN_RESET.has_point(pos):
		_start_new_game()
		if sfx != null:
			sfx.play_ui_click()
		return
	if BTN_DRAW.has_point(pos):
		if hand.size() >= MAX_HAND:
			_show_toast("手牌已满（上限 5 张）")
		elif mana < DRAW_COST:
			_show_toast("灵气不足（抽牌需要 %d）" % DRAW_COST)
		else:
			mana -= DRAW_COST
			_draw_cards(1)
			if sfx != null:
				sfx.play_ui_click()
		return
	if BTN_WAVE.has_point(pos) and phase == Phase.PREP:
		_start_wave()
		if sfx != null:
			sfx.play_ui_click()
		return

	# 手牌点击（兜底）
	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			selected_hand_idx = -1 if selected_hand_idx == i else i
			if sfx != null:
				sfx.play_ui_click()
			return

	# 棋盘落位
	if selected_hand_idx >= 0:
		var cell := _pos_to_cell(pos)
		if cell.x >= 0:
			_try_play_card(selected_hand_idx, cell)
			return

	selected_hand_idx = -1

# ── Helpers (含 board_bg.png 微透视 3×5 几何映射) ───────────────────────────
func _unit_dmg_mult(u: Dictionary) -> float:
	var tier: int = int(CardData.CARDS[u["id"]]["tier"])
	return 1.4 if (tier >= 2 and relics.has("crown")) else 1.0

func _find_target(origin: Vector2, range_px: float) -> Dictionary:
	var best: Dictionary = {}
	var best_y := -9999.0
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and e["pos"].distance_to(origin) <= range_px:
			if float(e["pos"].y) > best_y:
				best_y = float(e["pos"].y)
				best = e
	return best

func _find_nearest_excluding(origin: Vector2, max_dist: float, exclude: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for e: Dictionary in enemies:
		if bool(e["dead"]) or exclude.has(e):
			continue
		var d := origin.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best

func _has_bg() -> bool:
	return TarotRenderer.get_tex("res://assets/ui/board_bg.png") != null

func _relic_slot_center(i: int) -> Vector2:
	if _has_bg():
		return Vector2(148.0 + float(i) * 105.9, 80.0)
	return Vector2(124.0 + float(i) * 118.0, 82.0)

func _grid_x_bounds(y: float) -> Vector2:
	var t := clampf((y - ROW_YS[0]) / (ROW_YS[5] - ROW_YS[0]), 0.0, 1.0)
	return Vector2(lerpf(GRID_TOP_LEFT_X, GRID_BOT_LEFT_X, t), lerpf(GRID_TOP_RIGHT_X, GRID_BOT_RIGHT_X, t))

func _lane_x(col: int, y: float) -> float:
	var b := _grid_x_bounds(y)
	return lerpf(b.x, b.y, (float(col) + 0.5) / float(COLS))

func _cell_quad(cell: Vector2i, inset: float = 0.0) -> PackedVector2Array:
	var y0 := ROW_YS[cell.y] + inset
	var y1 := ROW_YS[cell.y + 1] - inset
	var b0 := _grid_x_bounds(y0)
	var b1 := _grid_x_bounds(y1)
	var w0 := (b0.y - b0.x) / float(COLS)
	var w1 := (b1.y - b1.x) / float(COLS)
	return PackedVector2Array([
		Vector2(b0.x + float(cell.x) * w0 + inset, y0),
		Vector2(b0.x + float(cell.x + 1) * w0 - inset, y0),
		Vector2(b1.x + float(cell.x + 1) * w1 - inset, y1),
		Vector2(b1.x + float(cell.x) * w1 + inset, y1),
	])

func _cell_rect(cell: Vector2i) -> Rect2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	var bm := _grid_x_bounds(ym)
	var wm := (bm.y - bm.x) / float(COLS)
	return Rect2(bm.x + float(cell.x) * wm, y0, wm, y1 - y0)

func _cell_center(cell: Vector2i) -> Vector2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	return Vector2(_lane_x(cell.x, ym), ym)

func _pos_to_cell(pos: Vector2) -> Vector2i:
	if pos.y < ROW_YS[0] or pos.y > ROW_YS[5]:
		return Vector2i(-1, -1)
	var ry := -1
	for r in range(ROWS):
		if pos.y >= ROW_YS[r] and pos.y <= ROW_YS[r + 1]:
			ry = r
			break
	if ry < 0:
		return Vector2i(-1, -1)
	var bx := _grid_x_bounds(pos.y)
	if pos.x < bx.x or pos.x > bx.y:
		return Vector2i(-1, -1)
	var cx := clampi(int((pos.x - bx.x) / ((bx.y - bx.x) / float(COLS))), 0, COLS - 1)
	return Vector2i(cx, ry)

func _hand_card_rect(idx: int) -> Rect2:
	var count := hand.size()
	var cw := 124.0
	var ch := 182.0
	var gap := 10.0 if count >= 5 else 16.0
	var total_w := float(count) * cw + float(maxi(0, count - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 1044.0 - (24.0 if idx == selected_hand_idx else 0.0)
	return Rect2(start_x + float(idx) * (cw + gap), y, cw, ch)

func _relic_card_rect(idx: int, total: int) -> Rect2:
	var cw := 180.0
	var ch := 228.0
	var gap := 24.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	return Rect2(start_x + float(idx) * (cw + gap), 470.0, cw, ch)

func _add_shake(duration: float, strength: float) -> void:
	shake_timer = maxf(shake_timer, duration)
	shake_strength = maxf(shake_strength, strength)

func _show_toast(msg: String) -> void:
	toast_text = msg
	toast_timer = 2.6

func _add_floater(pos: Vector2, text: String, col: Color, size: int) -> void:
	floaters.append({"pos": pos, "text": text, "col": col, "size": size, "t": 0.95, "max_t": 0.95})

func _spawn_burst(pos: Vector2, col: Color, count: int) -> void:
	for _i in range(count):
		var a := rng.randf() * TAU
		var s := rng.randf_range(50.0, 175.0)
		particles.append({"pos": pos, "vel": Vector2(cos(a), sin(a)) * s, "col": col, "t": rng.randf_range(0.25, 0.52), "r": rng.randf_range(2.5, 5.5)})

func _update_fx(delta: float) -> void:
	for i in range(flip_fx.size() - 1, -1, -1):
		flip_fx[i]["t"] = float(flip_fx[i]["t"]) - delta
		if float(flip_fx[i]["t"]) <= 0.0:
			flip_fx.remove_at(i)
	for i in range(bolts.size() - 1, -1, -1):
		bolts[i]["t"] = float(bolts[i]["t"]) - delta
		if float(bolts[i]["t"]) <= 0.0:
			bolts.remove_at(i)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["t"] = float(p["t"]) - delta
		p["pos"] = p["pos"] + p["vel"] * delta
		p["vel"] = p["vel"] * 0.92
		if float(p["t"]) <= 0.0:
			particles.remove_at(i)
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
		f["t"] = float(f["t"]) - delta
		f["pos"] = Vector2(f["pos"].x, float(f["pos"].y) - 34.0 * delta)
		if float(f["t"]) <= 0.0:
			floaters.remove_at(i)

# ── Rendering ────────────────────────────────────────────────────────────────
func _draw() -> void:
	var shake_off := Vector2.ZERO
	if shake_timer > 0.0:
		shake_off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake_strength
	draw_set_transform(shake_off, 0.0, Vector2.ONE)

	# 背景炭灰石桌（board_bg.png 三段 1:1 区域排布，确保零拉伸、零重框、零压字）
	draw_rect(Rect2(-20, -20, VIEW_W + 40, VIEW_H + 40), CardData.COL_BG, true)
	var bg_tex := TarotRenderer.get_tex("res://assets/ui/board_bg.png")
	if bg_tex != null:
		# 暗木过渡带（状态条/铭文栏背景与操作栏背景）
		draw_texture_rect_region(bg_tex, Rect2(0, 152, VIEW_W, 58), Rect2(0, 180, VIEW_W, 34), Color(0.68, 0.66, 0.64, 1.0))
		draw_texture_rect_region(bg_tex, Rect2(0, 954, VIEW_W, 122), Rect2(0, 960, VIEW_W, 110), Color(0.75, 0.73, 0.71, 1.0))
		# 中段棋盘（微上移 4px）
		draw_texture_rect_region(bg_tex, Rect2(0, 210, VIEW_W, 744), Rect2(0, 214, VIEW_W, 744), Color(0.86, 0.84, 0.81, 1.0))
		# 上段 5 法器槽（微上移 30px）
		draw_texture_rect_region(bg_tex, Rect2(0, 4, VIEW_W, 148), Rect2(0, 34, VIEW_W, 148), Color(0.90, 0.88, 0.85, 1.0))
		# 下段手牌托盘（1:1 贴齐）
		draw_texture_rect_region(bg_tex, Rect2(0, 1076, VIEW_W, 184), Rect2(0, 1072, VIEW_W, 184), Color(0.88, 0.86, 0.84, 1.0))
		# 用托盘左侧同色绒布纹理无缝覆盖右下角灰白星标水印
		draw_texture_rect_region(bg_tex, Rect2(578, 1142, 56, 86), Rect2(95, 1138, 56, 86), Color(0.88, 0.86, 0.84, 1.0))
	else:
		draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	_draw_relic_bar()
	_draw_status_strip()
	_draw_grid()
	_draw_action_bar()
	_draw_hand()
	_draw_fx()
	_draw_info_banner()
	_draw_drag_ghost()

	if phase == Phase.TITLE:
		_draw_title_overlay()
	elif phase == Phase.RELIC_PICK:
		_draw_relic_pick_overlay()
	elif phase == Phase.CARD_PICK:
		_draw_card_pick_overlay()
	elif phase == Phase.VICTORY or phase == Phase.DEFEAT:
		_draw_end_overlay()
	elif codex_open:
		_draw_codex_overlay()

func _draw_info_banner() -> void:
	var bar := Rect2(56, 182, VIEW_W - 112, 28)
	if chain_count >= 2:
		draw_rect(bar, Color(0.14, 0.05, 0.04, 1.0), true)
		draw_rect(bar, CardData.COL_GOLD_FX, false, 1.8)
		TarotRenderer.draw_diamond(self, Vector2(bar.position.x + 18, bar.get_center().y), 5.0, CardData.COL_GOLD_FX)
		TarotRenderer.draw_diamond(self, Vector2(bar.end.x - 18, bar.get_center().y), 5.0, CardData.COL_GOLD_FX)
		var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
		_txt_center(bar.get_center(), "CHAIN ×%d  ·  %.1f倍伤害" % [chain_count, mult], 16, CardData.COL_GOLD_BRIGHT)
		return

	if toast_timer > 0.0 and toast_text != "":
		var alpha := clampf(toast_timer / 0.5, 0.0, 1.0)
		draw_rect(bar, Color(0.08, 0.07, 0.06, 1.0), true)
		draw_rect(bar, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.35 * alpha), false, 1.0)
		_txt_center(bar.get_center(), toast_text, 14, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
		return

	if phase != Phase.PREP and phase != Phase.BATTLE:
		return

	var hint := ""
	var hint_col := CardData.COL_IVORY
	if hover_relic_idx >= 0:
		if hover_relic_idx < relics.size():
			hint = _get_relic_hint(relics[hover_relic_idx])
			hint_col = CardData.COL_GOLD_BRIGHT
		else:
			hint = "空法器槽 · 击败第 3 / 5 / 8 波妖王后三选一解锁"
			hint_col = CardData.COL_BRASS_LIGHT
	elif hover_hand_idx >= 0 and hover_hand_idx < hand.size():
		hint = _get_card_hint(hand[hover_hand_idx])
		hint_col = CardData.COL_IVORY_LIGHT
	elif selected_hand_idx >= 0 and selected_hand_idx < hand.size():
		hint = _get_card_hint(hand[selected_hand_idx])
		hint_col = CardData.COL_GOLD_BRIGHT
	elif hover_cell.x >= 0:
		var has_u := grid_units.has(hover_cell)
		var has_t := grid_traps.has(hover_cell)
		if has_u and has_t:
			var un: String = CardData.CARDS[grid_units[hover_cell]["id"]]["name"]
			var tn: String = CardData.CARDS[grid_traps[hover_cell]["id"]]["name"]
			hint = "守卫【%s】 + 暗牌【%s】" % [un, tn]
			hint_col = CardData.COL_IVORY_LIGHT
		elif has_u:
			hint = _get_card_hint(grid_units[hover_cell]["id"])
			hint_col = CardData.COL_IVORY_LIGHT
		elif has_t:
			hint = _get_card_hint(grid_traps[hover_cell]["id"])
			hint_col = CardData.COL_BRASS_LIGHT

	if hint == "" and phase == Phase.PREP and wave_preview_text != "":
		hint = wave_preview_text
		hint_col = CardData.COL_GOLD_BRIGHT if wave_preview_is_boss else CardData.COL_BRASS_LIGHT

	if hint != "":
		var is_boss_bar := (hint == wave_preview_text and wave_preview_is_boss)
		draw_rect(bar, Color(0.14, 0.06, 0.05, 1.0) if is_boss_bar else Color(0.08, 0.07, 0.06, 1.0), true)
		var bcol := CardData.COL_WAX_LIGHT if is_boss_bar else Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55)
		draw_rect(bar, bcol, false, 1.3 if is_boss_bar else 1.0)
		_txt_center(bar.get_center(), hint, 13, hint_col)

func _get_relic_hint(rid: String) -> String:
	match rid:
		"eye": return "法器【全知之眼】· 每次翻牌回复 +1 灵气"
		"hourglass": return "法器【秘银沙漏】· 每波首张盖卡触发双倍效果"
		"serpent": return "法器【衔尾蛇】· 每次献祭或融合额外抽 2 张牌"
		"crown": return "法器【骸骨王冠】· 上位神兽伤害提升 +40%"
		"keys": return "法器【双匙印】· 单次连锁≥3 时降下全屏落雷"
		"bell": return "法器【黑金金钟】· 致命伤免死 1 次并清屏"
	var r: Dictionary = CardData.RELICS.get(rid, {})
	return "法器【%s】· %s" % [r.get("name", rid), r.get("short", "")]

func _get_card_hint(cid: String) -> String:
	match cid:
		"owl": return "夜枭 · 远程快射 | +【三眼鹿】叠放融合 → 星界先知"
		"wolf": return "霜狼 · 寒霜减速 | +【雷鹰】叠放融合 → 风暴天鹰"
		"eagle": return "雷鹰 · 连锁闪电 | +【霜狼】叠放融合 → 风暴天鹰"
		"knight": return "重甲骑 · 阻挡反伤 | +【重甲骑】融合 → 圣殿巨像"
		"stag": return "三眼鹿 · 每波+2灵气 | +【夜枭】融合 → 星界先知"
		"storm_eagle": return "风暴天鹰（上位）· 冰雷群击（减速+3段连锁）"
		"colossus": return "圣殿巨像（上位）· 阻挡4敌 + 广域震击"
		"prophet": return "星界先知（上位）· 每波+2灵气 + 翻牌射双箭"
		"spike_trap": return "尖刺阵（踩踏）· 定身2秒 + 易伤35%"
		"eclipse_mirror": return "日蚀镜（半血）· 击退并造成重伤"
		"chain_fuse": return "连环引信（踩踏）· 自动引爆上下左右相邻暗牌"
		"chalice_doom": return "亡语圣杯（击杀）· 敌死于此格时引爆周边"
		"fusion_pact": return "融合契约（术法）· 自动合体场上可融合灵兽"
		"draw_tome": return "秘典抽牌（术法）· 立刻抽取 2 张卡牌"
		"overload": return "黑金超载（术法）· 本波每层连锁伤害 +50%"
	var d: Dictionary = CardData.CARDS.get(cid, {})
	return "%s · %s" % [d.get("name", cid), d.get("short", "")]

func _draw_relic_bar() -> void:
	var has_bg := _has_bg()
	if not has_bg:
		var bar_rect := Rect2(56, 36, VIEW_W - 112, 92)
		draw_rect(bar_rect, Color(0.09, 0.08, 0.07, 0.84), true)
		TarotRenderer.draw_brass_frame(self, bar_rect, 2.2, CardData.COL_BRASS, true)
	for i in range(5):
		var rc := _relic_slot_center(i)
		if i < relics.size():
			var sym: String = CardData.RELICS[relics[i]]["symbol"]
			TarotRenderer.draw_relic_icon(self, rc, 36.5 if has_bg else 34.0, sym, true, has_bg)
		else:
			TarotRenderer.draw_relic_icon(self, rc, 36.5 if has_bg else 34.0, "", false, has_bg)
		if i == hover_relic_idx:
			draw_arc(rc, 40.5 if has_bg else 37.5, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.90), 2.2)

func _draw_status_strip() -> void:
	# 道心 HP 条
	var hp_rect := Rect2(56, 152, 196, 24)
	draw_rect(hp_rect, Color("12110F"), true)
	var ratio := clampf(float(hp) / float(MAX_HP), 0.0, 1.0)
	draw_rect(Rect2(hp_rect.position.x + 2, hp_rect.position.y + 2, (hp_rect.size.x - 4) * ratio, hp_rect.size.y - 4), CardData.COL_WAX_LIGHT, true)
	draw_rect(hp_rect, CardData.COL_BRASS, false, 1.5)
	_txt_center(hp_rect.get_center(), "道心 %d" % hp, 13, CardData.COL_IVORY_LIGHT)

	# 波次
	var w_txt := "第 %d/%d 波 · %s" % [wave, MAX_WAVES, "战斗" if phase == Phase.BATTLE else "备战"]
	_txt_center(Vector2(342, 164), w_txt, 15, CardData.COL_BRASS_LIGHT)

	# 灵气
	_txt_center(Vector2(464, 164), "灵气", 13, CardData.COL_IVORY)
	var m_pos := Vector2(506, 164)
	draw_circle(m_pos, 17.5, Color("1B1916"))
	draw_arc(m_pos, 17.5, 0.0, TAU, 24, CardData.COL_GOLD_FX, 2.0)
	_txt_center(m_pos, str(mana), 17, CardData.COL_GOLD_BRIGHT)

	# 右上角折叠图鉴按钮（典籍 · 配方）
	draw_rect(BTN_CODEX, Color("241C16") if codex_open else Color("171513"), true)
	draw_rect(BTN_CODEX, CardData.COL_GOLD_FX if codex_open else CardData.COL_BRASS, false, 1.8 if codex_open else 1.4)
	_txt_center(BTN_CODEX.get_center(), "典籍 · 配方", 12, CardData.COL_GOLD_BRIGHT if codex_open else CardData.COL_IVORY_LIGHT)

func _draw_dashed_circle(center: Vector2, radius: float, col: Color, width: float = 1.6, dash_count: int = 44, clip_rect: Rect2 = Rect2()) -> void:
	var step := TAU / float(dash_count)
	var use_clip := clip_rect.size.x > 0.0 and clip_rect.size.y > 0.0
	for i in range(dash_count):
		var a0 := float(i) * step
		var a1 := a0 + step * 0.56
		if use_clip:
			var mid := center + Vector2(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)) * radius
			if not clip_rect.has_point(mid):
				continue
		draw_arc(center, radius, a0, a1, 3, col, width)

func _draw_grid() -> void:
	var has_bg := _has_bg()
	if not has_bg:
		TarotRenderer.draw_brass_frame(self, GRID_RECT.grow(8), 4.0, CardData.COL_BRASS, true)
	var sel_cid := ""
	var sel_type := -1
	if selected_hand_idx >= 0 and selected_hand_idx < hand.size():
		sel_cid = hand[selected_hand_idx]
		sel_type = int(CardData.CARDS[sel_cid]["type"])

	var fuse_targets: Array[Vector2i] = []
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var quad := _cell_quad(cell, 4.0)
			if not has_bg:
				var rect := _cell_rect(cell)
				var fill := CardData.COL_SLATE_MID if (r + c) % 2 == 0 else CardData.COL_SLATE_ALT
				draw_rect(rect, fill, true)
				draw_rect(rect.grow(-4), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.32), false, 1.2)
				TarotRenderer.draw_diamond(self, rect.get_center(), 10.0, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.14))

			# 选中守卫时脉动标记可配方融合的目标格（贴合梯形透视格）
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell):
				var u_exist: Dictionary = grid_units[cell]
				if int(CardData.CARDS[u_exist["id"]]["tier"]) == 1 and CardData.find_fusion(u_exist["id"], sel_cid) != "":
					fuse_targets.append(cell)
					var pulse := 0.55 + 0.25 * sin(global_time * 5.0)
					draw_colored_polygon(quad, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14 * pulse))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, pulse), 2.4)

			# 选中或拖拽手牌时高亮目标梯形格
			if sel_type >= 0:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = (not grid_units.has(cell)) or int(CardData.CARDS[grid_units[cell]["id"]]["tier"]) == 1
				elif sel_type == CardData.CardType.TRAP:
					valid = not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				if valid and hover_cell == cell:
					draw_colored_polygon(quad, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.22))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), CardData.COL_GOLD_FX, 2.8)

	# 守卫射程虚线圆环（裁切到棋盘包围范围内）
	if hover_cell.x >= 0:
		if sel_type == CardData.CardType.UNIT:
			var valid_unit_cell := (not grid_units.has(hover_cell)) or int(CardData.CARDS[grid_units[hover_cell]["id"]]["tier"]) == 1
			if valid_unit_cell:
				var preview_id := sel_cid
				if grid_units.has(hover_cell):
					var ex_id: String = grid_units[hover_cell]["id"]
					var fused := CardData.find_fusion(ex_id, sel_cid)
					preview_id = fused if fused != "" else "colossus"
				var range_px := float(CardData.CARDS[preview_id]["range"]) * CELL_H
				_draw_dashed_circle(_cell_center(hover_cell), range_px, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.48), 1.9, 56, GRID_RECT.grow(3.0))
		elif sel_type < 0 and grid_units.has(hover_cell):
			var gid: String = grid_units[hover_cell]["id"]
			var g_range := float(CardData.CARDS[gid]["range"]) * CELL_H
			_draw_dashed_circle(_cell_center(hover_cell), g_range, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.30), 1.5, 56, GRID_RECT.grow(3.0))

	# 绘制底层暗纹盖卡（2:3 等比 + 罗马数字/牌名暗标）与上层石雕守卫
	for r in range(ROWS):
		var rh := ROW_YS[r + 1] - ROW_YS[r]
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var cc := _cell_center(cell)
			if grid_traps.has(cell):
				var tid: String = grid_traps[cell]["id"]
				var tdata: Dictionary = CardData.CARDS[tid]
				var ch := clampf(rh * 0.80, 90.0, 124.0)
				var cw := ch * (256.0 / 384.0)
				var tr_rect := Rect2(cc.x - cw * 0.5, cc.y - ch * 0.5, cw, ch)
				TarotRenderer.draw_card_back(self, tr_rect, 0.25 + sin(global_time * 3.0 + float(r + c)) * 0.18)
				var roman: String = tdata.get("roman", "")
				var r_tag := Rect2(tr_rect.position.x + 5.0, tr_rect.position.y + 5.0, 26.0, 15.0)
				draw_rect(r_tag, Color(0.08, 0.07, 0.06, 0.82), true)
				_txt_center(r_tag.get_center(), roman, 10, CardData.COL_GOLD_FX)
				if not grid_units.has(cell):
					var n_tag := Rect2(cc.x - 32.0, tr_rect.end.y - 20.0, 64.0, 16.0)
					draw_rect(n_tag, Color(0.08, 0.07, 0.06, 0.86), true)
					_txt_center(n_tag.get_center(), tdata["name"], 11, CardData.COL_IVORY_LIGHT)

			if grid_units.has(cell):
				var u: Dictionary = grid_units[cell]
				var tier: int = int(CardData.CARDS[u["id"]]["tier"])
				var spr_sz := clampf(rh * 0.84, 94.0, 126.0)
				TarotRenderer.draw_guardian(self, cc + Vector2(0, 2.0), u["id"], tier, float(u["kick"]), float(u["flash"]), spr_sz)
				var u_tag := Rect2(cc.x - 34.0, cc.y + rh * 0.31, 68.0, 17.0)
				draw_rect(u_tag, Color(0.08, 0.07, 0.06, 0.82), true)
				_txt_center(u_tag.get_center(), CardData.CARDS[u["id"]]["name"], 12, CardData.COL_IVORY_LIGHT)

	# 选中「连环引信」悬停空格时预览四邻联动引爆连线
	if sel_cid == "chain_fuse" and hover_cell.x >= 0 and not grid_traps.has(hover_cell):
		var hc := _cell_center(hover_cell)
		var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for d: Vector2i in dirs:
			var nc := hover_cell + d
			if grid_traps.has(nc):
				var tc := _cell_center(nc)
				draw_line(hc, tc, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.88), 3.0)
				TarotRenderer.draw_diamond(self, hc, 6.0, CardData.COL_GOLD_BRIGHT)
				TarotRenderer.draw_diamond(self, tc, 6.0, CardData.COL_GOLD_BRIGHT)

	# 敌方妖物（按 Y 排序 + 随透视缩放）
	enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["pos"].y) < float(b["pos"].y))
	for e: Dictionary in enemies:
		if not bool(e["dead"]):
			var ty := clampf((float(e["pos"].y) - ROW_YS[0]) / (ROW_YS[5] - ROW_YS[0]), 0.0, 1.0)
			var sc := lerpf(0.86, 1.08, ty)
			TarotRenderer.draw_enemy(self, e["pos"], e["kind"], float(e["hp"]) / float(e["max_hp"]), float(e["flash"]), float(e["wobble"]), float(e["freeze"]) > 0.0, sc)

	# 融合/献祭可操作小标签与悬停预览胶囊
	for fc: Vector2i in fuse_targets:
		if fc == hover_cell:
			continue
		var frect := _cell_rect(fc)
		var pill := Rect2(frect.get_center().x - 32, frect.position.y + 6, 64, 20)
		draw_rect(pill, Color(0.10, 0.08, 0.06, 0.92), true)
		draw_rect(pill, CardData.COL_GOLD_FX, false, 1.3)
		_txt_center(pill.get_center(), "可融合", 11, CardData.COL_GOLD_BRIGHT)

	if sel_type == CardData.CardType.UNIT and hover_cell.x >= 0 and grid_units.has(hover_cell):
		var ex_data: Dictionary = CardData.CARDS[grid_units[hover_cell]["id"]]
		if int(ex_data["tier"]) == 1:
			var fused_id := CardData.find_fusion(ex_data["id"], sel_cid)
			var hrect := _cell_rect(hover_cell)
			var p_text := "融合 → %s" % CardData.CARDS[fused_id]["name"] if fused_id != "" else "献祭 → 圣殿巨像"
			var p_col := CardData.COL_GOLD_FX if fused_id != "" else CardData.COL_BRASS_LIGHT
			var pill := Rect2(hrect.get_center().x - 62, hrect.position.y + 6, 124, 24)
			draw_rect(pill, Color(0.09, 0.07, 0.05, 0.94), true)
			draw_rect(pill, p_col, false, 1.6)
			_txt_center(pill.get_center(), p_text, 12, CardData.COL_GOLD_BRIGHT if fused_id != "" else CardData.COL_IVORY_LIGHT)

	# 战斗出怪列提前 0.85s 顶边预警指示器（严格对齐第 0 行透视区间）
	if phase == Phase.BATTLE and spawn_queue.size() > 0:
		var warn_rem: Dictionary = {}
		var warn_boss: Dictionary = {}
		for item: Dictionary in spawn_queue:
			var rem := float(item["delay"]) - wave_timer
			if rem > 0.0 and rem <= 0.85:
				var scol: int = int(item.get("col", 0))
				if not warn_rem.has(scol) or rem < float(warn_rem[scol]):
					warn_rem[scol] = rem
				if item["kind"] == "boss":
					warn_boss[scol] = true
		var top_b := _grid_x_bounds(ROW_YS[0])
		var top_cw := (top_b.y - top_b.x) / float(COLS)
		for scol: int in warn_rem.keys():
			var urgency := 1.0 - clampf(float(warn_rem[scol]) / 0.85, 0.0, 1.0)
			var pulse := 0.6 + 0.4 * sin(global_time * 16.0)
			var alpha := clampf((0.45 + 0.55 * urgency) * pulse, 0.25, 1.0)
			var cell_x := top_b.x + float(scol) * top_cw
			var cx := cell_x + top_cw * 0.5
			var is_boss := bool(warn_boss.get(scol, false))
			var wcol := Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha)
			draw_rect(Rect2(cell_x + 12.0, ROW_YS[0] - 3.0, top_cw - 24.0, 5.0), wcol, true)
			var bob := sin(global_time * 12.0) * 1.8
			var ay := ROW_YS[0] + 9.0 + bob
			var tri := PackedVector2Array([
				Vector2(cx - 11.0, ay - 6.0),
				Vector2(cx + 11.0, ay - 6.0),
				Vector2(cx, ay + 6.5),
			])
			draw_colored_polygon(tri, wcol)
			if is_boss:
				draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha), 1.6)
				_txt_center(Vector2(cx + 30.0, ay + 1.0), "妖王", 12, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))

func _draw_action_bar() -> void:
	_draw_button(BTN_DRAW, "抽牌(%d)·%d" % [DRAW_COST, draw_pile.size()], mana >= DRAW_COST and hand.size() < MAX_HAND, CardData.COL_BRASS, 14)
	var wave_label := "战斗中..." if phase == Phase.BATTLE else "开启第 %d 波" % wave
	_draw_button(BTN_WAVE, wave_label, phase == Phase.PREP, CardData.COL_WAX_LIGHT if phase == Phase.PREP else CardData.COL_SLATE_MID, 16)
	var fast := battle_speed > 1.5
	_draw_button(BTN_SPEED, "2×倍速" if fast else "1×常速", true, CardData.COL_GOLD_FX if fast else CardData.COL_BRASS, 14)
	_draw_button(BTN_RESET, "重开", true, CardData.COL_BRASS_DARK, 15)
	var is_muted := (sfx != null and sfx.is_muted())
	_draw_button(BTN_MUTE, "静音" if is_muted else "音效", true, CardData.COL_WAX_LIGHT if is_muted else CardData.COL_BRASS, 14)

func _draw_button(rect: Rect2, label: String, enabled: bool, accent: Color, font_size: int = 16) -> void:
	draw_rect(rect, Color("1A1815") if enabled else Color("141311"), true)
	draw_rect(rect, accent if enabled else Color("3D382F"), false, 2.2)
	_txt_center(rect.get_center(), label, font_size, CardData.COL_IVORY_LIGHT if enabled else Color("686055"))

func _draw_hand() -> void:
	for i in range(hand.size()):
		var cid: String = hand[i]
		var rect := _hand_card_rect(i)
		var is_sel := (i == selected_hand_idx)
		var card_alpha := 0.35 if (is_dragging and i == drag_hand_idx) else 1.0
		_draw_card_visual(cid, rect, is_sel, card_alpha, false)

func _draw_drag_ghost() -> void:
	if not is_dragging or drag_hand_idx < 0 or drag_hand_idx >= hand.size():
		return
	var cid := hand[drag_hand_idx]
	if hover_cell.x >= 0:
		var hc := _cell_center(hover_cell)
		draw_line(drag_pos, hc, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.52), 2.0)
		TarotRenderer.draw_diamond(self, hc, 5.5, CardData.COL_GOLD_BRIGHT)
	var gw := 124.0 * 0.78
	var gh := 182.0 * 0.78
	var grect := Rect2(drag_pos.x - gw * 0.5, drag_pos.y - gh * 0.5, gw, gh)
	_draw_card_visual(cid, grect, true, 0.90, true)

func _draw_card_visual(cid: String, rect: Rect2, is_sel: bool, alpha: float, compact: bool) -> void:
	var data: Dictionary = CardData.CARDS[cid]
	var ctype: int = int(data["type"])
	var sc := rect.size.x / 124.0

	# 阴影 & 羊皮纸卡面
	var shadow_rect := rect.grow(2.0 * sc)
	shadow_rect.position += Vector2(0, 5.0 * sc)
	draw_rect(shadow_rect, Color(0, 0, 0, 0.50 * alpha), true)
	var bg_base := CardData.COL_IVORY_LIGHT if ctype == CardData.CardType.UNIT else (Color("241C1A") if ctype == CardData.CardType.TRAP else Color("1E2024"))
	var bg := Color(bg_base.r, bg_base.g, bg_base.b, alpha)
	draw_rect(rect, bg, true)

	var card_tex: Texture2D = null
	if ctype != CardData.CardType.UNIT:
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % cid)
	if card_tex != null:
		draw_texture_rect(card_tex, rect.grow(-3.0 * sc), false, Color(1.0, 1.0, 1.0, alpha))
		var shade_h := (34.0 if compact else 52.0) * sc
		var shade_r := Rect2(rect.position.x + 3.0 * sc, rect.end.y - shade_h - 3.0 * sc, rect.size.x - 6.0 * sc, shade_h)
		draw_rect(shade_r, Color(0.06, 0.05, 0.04, 0.86 * alpha), true)
		draw_line(shade_r.position, Vector2(shade_r.end.x, shade_r.position.y), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.72 * alpha), 1.0)
	else:
		# 卡面中央简约纹章（仅单位石雕框或缺失贴图兜底）
		var c := rect.get_center() - Vector2(0, 11.0 * sc)
		if ctype == CardData.CardType.UNIT:
			var inset := Rect2(rect.position.x + 12.0 * sc, rect.position.y + 37.0 * sc, rect.size.x - 24.0 * sc, 82.0 * sc)
			draw_rect(inset, Color(CardData.COL_SLATE_DARK.r, CardData.COL_SLATE_DARK.g, CardData.COL_SLATE_DARK.b, alpha), true)
			draw_rect(inset, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, alpha), false, 1.4 * sc)
			TarotRenderer.draw_guardian(self, inset.get_center() + Vector2(0, 4.0 * sc), cid, int(data["tier"]), 0.0, 0.0, 74.0 * sc)
		elif ctype == CardData.CardType.TRAP:
			TarotRenderer.draw_diamond(self, c, 23.0 * sc, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha))
			TarotRenderer.draw_diamond(self, c, 11.5 * sc, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha))
		else:
			draw_circle(c, 19.0 * sc, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha))
			draw_circle(c + Vector2(7.5 * sc, -2.0 * sc), 15.8 * sc, bg)

	var rim_base := CardData.COL_GOLD_BRIGHT if is_sel else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS)
	var rim := Color(rim_base.r, rim_base.g, rim_base.b, alpha)
	TarotRenderer.draw_brass_frame(self, rect, (3.0 if is_sel else 2.2) * sc, rim, false)

	var fg_base := CardData.COL_INK if (ctype == CardData.CardType.UNIT and card_tex == null) else CardData.COL_IVORY_LIGHT
	var fg := Color(fg_base.r, fg_base.g, fg_base.b, alpha)
	# 顶部罗马数字（带小暗衬防止被正式卡面纹理吞字） + 左上费用圆 + 右上红蜡封
	if card_tex != null:
		var r_bg := Rect2(rect.get_center().x - 18.0 * sc, rect.position.y + 8.0 * sc, 36.0 * sc, 16.0 * sc)
		draw_rect(r_bg, Color(0.07, 0.06, 0.05, 0.80 * alpha), true)
	_txt_center(rect.position + Vector2(rect.size.x * 0.5, 16.5 * sc), data.get("roman", "I"), maxi(9, int(roundf(12.0 * sc))), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha) if card_tex != null else Color(fg.r, fg.g, fg.b, 0.68 * alpha))
	draw_circle(rect.position + Vector2(20.0 * sc, 19.0 * sc), 13.5 * sc, Color(CardData.COL_SLATE_DARK.r, CardData.COL_SLATE_DARK.g, CardData.COL_SLATE_DARK.b, alpha))
	draw_arc(rect.position + Vector2(20.0 * sc, 19.0 * sc), 13.5 * sc, 0.0, TAU, 16, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha), 1.8 * sc)
	_txt_center(rect.position + Vector2(20.0 * sc, 19.0 * sc), str(data["cost"]), maxi(10, int(roundf(14.0 * sc))), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))
	if not compact:
		TarotRenderer.draw_wax_seal(self, Vector2(rect.end.x - 16.0 * sc, rect.position.y + 18.0 * sc), 7.8 * sc)

	# 名称与超短效果（≤10 字）
	var name_y := rect.end.y - (20.0 if compact else 40.0) * sc
	_txt_center(Vector2(rect.get_center().x, name_y), data["name"], maxi(11, int(roundf(16.0 * sc))), fg)
	if not compact:
		var tag := "守卫" if ctype == CardData.CardType.UNIT else ("暗牌" if ctype == CardData.CardType.TRAP else "术法")
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 19.0 * sc), "%s · %s" % [tag, data["short"]], maxi(10, int(roundf(11.0 * sc))), Color(fg.r, fg.g, fg.b, 0.88 * alpha))

func _draw_fx() -> void:
	for fx: Dictionary in flip_fx:
		var prog := clampf(1.0 - float(fx["t"]) / float(fx["max_t"]), 0.0, 1.0)
		var fpos: Vector2 = fx["pos"]
		var chain_lv: int = int(fx.get("chain", 1))
		var fade := 1.0 - clampf((prog - 0.55) / 0.45, 0.0, 1.0)

		# 旋转双层八角暗金法阵扩散
		var rad := 28.0 + prog * (112.0 + float(mini(chain_lv, 4)) * 14.0)
		var rot1 := prog * PI * 0.9
		var rot2 := -prog * PI * 0.75
		var ring_a := (1.0 - prog) * 0.95
		draw_arc(fpos, rad, 0.0, TAU, 36, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ring_a), 3.6 * (1.0 - prog * 0.55))
		draw_arc(fpos, rad * 0.64, 0.0, TAU, 28, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, ring_a * 0.85), 2.4)
		for rot: float in [rot1, rot2]:
			var oct := PackedVector2Array()
			var r_oct := rad * 0.78 if rot == rot1 else rad * 0.54
			for k in range(5):
				var ang := rot + float(k) * (PI * 0.5)
				oct.append(fpos + Vector2(cos(ang), sin(ang)) * r_oct)
			draw_polyline(oct, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ring_a * 0.72), 1.6)
		if chain_lv >= 2 and prog < 0.55:
			var star_a := (1.0 - prog / 0.55) * 0.85
			var sl := 34.0 + prog * 95.0
			draw_line(fpos + Vector2(-sl, 0), fpos + Vector2(sl, 0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, star_a), 2.2)
			draw_line(fpos + Vector2(0, -sl), fpos + Vector2(0, sl), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, star_a), 2.2)

		# 真实卡牌横向压扁翻开动画（scale_x: 1 -> 0 -> 1）
		var base_w := 76.0
		var base_h := 114.0
		var lift := sin(minf(prog * 1.6, 1.0) * PI * 0.5) * 14.0
		var c_draw := fpos + Vector2(0, -lift)
		if prog < 0.24:
			var sx := maxf(0.04, 1.0 - prog / 0.24)
			var w := base_w * sx
			var rect_b := Rect2(c_draw.x - w * 0.5, c_draw.y - base_h * 0.5, w, base_h)
			TarotRenderer.draw_card_back(self, rect_b, 0.55 + (1.0 - sx) * 0.45)
		elif prog < 0.48:
			var sx := maxf(0.04, (prog - 0.24) / 0.24)
			var w := base_w * sx
			var rect_f := Rect2(c_draw.x - w * 0.5, c_draw.y - base_h * 0.5, w, base_h)
			TarotRenderer.draw_trap_card_face(self, rect_f, str(fx.get("id", "")), str(fx.get("roman", "")), str(fx.get("name", "")), font, 1.0, chain_lv)
			if prog < 0.30:
				var blade_a := 1.0 - (prog - 0.24) / 0.06
				draw_line(c_draw + Vector2(0, -base_h * 0.65), c_draw + Vector2(0, base_h * 0.65), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, blade_a), 4.5)
		else:
			var rect_s := Rect2(c_draw.x - base_w * 0.5, c_draw.y - base_h * 0.5, base_w, base_h)
			TarotRenderer.draw_trap_card_face(self, rect_s, str(fx.get("id", "")), str(fx.get("roman", "")), str(fx.get("name", "")), font, fade, chain_lv)

	for b: Dictionary in bolts:
		var a := float(b["t"]) / float(b["max_t"])
		var col: Color = b["col"]
		TarotRenderer.draw_lightning(self, b["a"], b["b"], Color(col.r, col.g, col.b, a), 2.6, int(b["seed"]))

	for p: Dictionary in particles:
		var col: Color = p["col"]
		draw_circle(p["pos"], float(p["r"]) * clampf(float(p["t"]) * 2.5, 0.2, 1.0), Color(col.r, col.g, col.b, clampf(float(p["t"]) * 2.2, 0.0, 1.0)))

	for f: Dictionary in floaters:
		var alpha := clampf(float(f["t"]) / 0.35, 0.0, 1.0)
		var col: Color = f["col"]
		_txt_center(f["pos"], f["text"], int(f["size"]), Color(col.r, col.g, col.b, alpha))

func _pick_card_rect(idx: int, total: int) -> Rect2:
	var cw := 186.0
	var ch := 266.0
	var gap := 24.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 470.0 - (14.0 if idx == hover_pick_idx else 0.0)
	return Rect2(start_x + float(idx) * (cw + gap), y, cw, ch)

func _draw_title_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.075, 0.068, 0.058, 0.90), true)
	var frame := Rect2(38, 42, VIEW_W - 76, VIEW_H - 84)
	draw_rect(frame, Color(0.11, 0.098, 0.084, 0.94), true)
	TarotRenderer.draw_brass_frame(self, frame, 3.2, CardData.COL_BRASS, true)
	TarotRenderer.draw_brass_frame(self, frame.grow(-18.0), 1.2, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.40), false)

	var bob := sin(global_time * 1.8) * 7.0
	var emb_center := Vector2(VIEW_W * 0.5, 420.0 + bob)
	draw_arc(emb_center, 166.0 + sin(global_time * 1.8) * 4.0, 0.0, TAU, 48, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16), 2.2)
	draw_arc(emb_center, 184.0, 0.0, TAU, 48, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.22), 1.2)
	var emb := TarotRenderer.get_tex("res://assets/ui/title_emblem.png")
	if emb != null:
		var esz := 316.0
		draw_texture_rect(emb, Rect2(emb_center.x - esz * 0.5, emb_center.y - esz * 0.5, esz, esz), false)
	else:
		TarotRenderer.draw_diamond(self, emb_center, 96.0, CardData.COL_WAX)

	_txt_center(Vector2(VIEW_W * 0.5, 650.0), "缄 默 牌 桌", 52, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 696.0), "SILENT TABLE", 16, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.85))
	draw_line(Vector2(180, 722), Vector2(VIEW_W - 180, 722), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 1.2)
	_txt_center(Vector2(VIEW_W * 0.5, 754.0), "盖牌设伏 · 连锁破阵 · 献祭合体", 19, CardData.COL_IVORY)

	var btn_hover := BTN_TITLE_START.has_point(hover_pos)
	draw_rect(BTN_TITLE_START.grow(3.0), Color(0, 0, 0, 0.55), true)
	draw_rect(BTN_TITLE_START, Color("2F1211") if btn_hover else Color("211210"), true)
	TarotRenderer.draw_brass_frame(self, BTN_TITLE_START, 2.8, CardData.COL_GOLD_BRIGHT if btn_hover else CardData.COL_GOLD_FX, true)
	_txt_center(BTN_TITLE_START.get_center(), "入 座 开 局", 26, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 924.0), "点击或按 Enter 开始 · 10 波妖潮终局试炼", 14, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.78))

func _draw_codex_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.72), true)
	draw_rect(CODEX_RECT, Color(0.095, 0.085, 0.075, 0.97), true)
	TarotRenderer.draw_brass_frame(self, CODEX_RECT, 2.8, CardData.COL_BRASS_LIGHT, true)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 42.0), "缄默典籍 · 融合配方与连锁", 25, CardData.COL_GOLD_BRIGHT)
	draw_line(Vector2(CODEX_RECT.position.x + 36, CODEX_RECT.position.y + 70), Vector2(CODEX_RECT.end.x - 36, CODEX_RECT.position.y + 70), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 1.2)

	var recipes := [
		{"a": "wolf", "b": "eagle", "res": "storm_eagle", "title": "霜狼 + 雷鹰 → 风暴天鹰", "desc": "冰雷群击：寒霜减速 + 3 段连锁闪电"},
		{"a": "knight", "b": "knight", "res": "colossus", "title": "双骑 / 任意双 1 阶献祭 → 圣殿巨像", "desc": "阻挡 4 敌 + 广域震击，前排铜墙铁壁"},
		{"a": "owl", "b": "stag", "res": "prophet", "title": "夜枭 + 三眼鹿 → 星界先知", "desc": "每波 +2 灵气 + 每次翻牌射出双金箭"},
	]
	for idx in range(recipes.size()):
		var rec: Dictionary = recipes[idx]
		var row_r := Rect2(CODEX_RECT.position.x + 28, CODEX_RECT.position.y + 92 + float(idx) * 114.0, CODEX_RECT.size.x - 56, 98.0)
		draw_rect(row_r, Color(0.14, 0.125, 0.108, 0.96), true)
		draw_rect(row_r, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65), false, 1.4)
		var cy := row_r.get_center().y
		TarotRenderer.draw_guardian(self, Vector2(row_r.position.x + 48, cy + 4), rec["a"], 1, 0.0, 0.0, 56.0)
		_txt_center(Vector2(row_r.position.x + 88, cy), "+", 22, CardData.COL_GOLD_FX)
		TarotRenderer.draw_guardian(self, Vector2(row_r.position.x + 128, cy + 4), rec["b"], 1, 0.0, 0.0, 56.0)
		_txt_center(Vector2(row_r.position.x + 170, cy), "→", 22, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_guardian(self, Vector2(row_r.position.x + 218, cy + 4), rec["res"], 2, 0.0, 0.0, 62.0)
		draw_string(font, Vector2(row_r.position.x + 266, cy - 8), rec["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CardData.COL_GOLD_BRIGHT)
		draw_string(font, Vector2(row_r.position.x + 266, cy + 20), rec["desc"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CardData.COL_IVORY)

	var sec_y := CODEX_RECT.position.y + 452.0
	draw_line(Vector2(CODEX_RECT.position.x + 36, sec_y - 16), Vector2(CODEX_RECT.end.x - 36, sec_y - 16), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.45), 1.0)
	_txt_center(Vector2(VIEW_W * 0.5, sec_y + 10), "翻牌连锁倍率规则（Chain）", 19, CardData.COL_GOLD_BRIGHT)
	var tiers := [
		["CHAIN ×1", "1.0 倍"],
		["CHAIN ×2", "1.5 倍"],
		["CHAIN ×3", "2.0 倍"],
		["CHAIN ×4+", "2.5 倍+"],
	]
	for k in range(tiers.size()):
		var bx := CODEX_RECT.position.x + 32.0 + float(k) * 140.0
		var box := Rect2(bx, sec_y + 34.0, 128.0, 58.0)
		draw_rect(box, Color(0.18, 0.09, 0.07, 0.90) if k >= 1 else Color(0.14, 0.125, 0.11, 0.90), true)
		draw_rect(box, CardData.COL_GOLD_FX if k >= 2 else CardData.COL_BRASS, false, 1.4)
		_txt_center(Vector2(box.get_center().x, box.position.y + 20), tiers[k][0], 13, CardData.COL_GOLD_BRIGHT)
		_txt_center(Vector2(box.get_center().x, box.position.y + 42), tiers[k][1], 14, CardData.COL_IVORY_LIGHT)

	_txt_center(Vector2(VIEW_W * 0.5, sec_y + 118), "2.8 秒内连续触发暗牌自动叠层 · 【连环引信】引爆四邻 · 【黑金超载】每层再 +0.5 倍", 12, CardData.COL_IVORY)
	var total_deck := hand.size() + draw_pile.size() + discard_pile.size()
	var deck_box := Rect2(CODEX_RECT.position.x + 36, CODEX_RECT.end.y - 78, CODEX_RECT.size.x - 72, 42)
	draw_rect(deck_box, Color(0.12, 0.11, 0.095, 0.92), true)
	draw_rect(deck_box, CardData.COL_BRASS_DARK, false, 1.2)
	_txt_center(deck_box.get_center(), "当前牌库 %d 张  ·  抽牌堆 %d  |  手牌 %d  |  弃牌堆 %d" % [total_deck, draw_pile.size(), hand.size(), discard_pile.size()], 14, CardData.COL_BRASS_LIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.end.y - 18), "点击空白处、典籍按钮或按 ESC 关闭", 12, CardData.COL_IVORY_SHADOW)

func _draw_card_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80), true)
	_txt_center(Vector2(VIEW_W * 0.5, 368.0), "择牌入库 · 构筑牌组", 32, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 412.0), "选择 1 张加入牌库（下波优先抽到），或跳过获得 +1 灵气", 16, CardData.COL_IVORY)
	for i in range(card_choices.size()):
		var cid := card_choices[i]
		var rect := _pick_card_rect(i, card_choices.size())
		_draw_card_visual(cid, rect, i == hover_pick_idx, 1.0, false)
		var base_rect := Rect2(rect.position.x, 470.0, rect.size.x, rect.size.y)
		var sub := ""
		match cid:
			"owl": sub = "+【三眼鹿】→ 星界先知"
			"wolf": sub = "+【雷鹰】→ 风暴天鹰"
			"eagle": sub = "+【霜狼】→ 风暴天鹰"
			"knight": sub = "+【重甲骑】→ 圣殿巨像"
			"stag": sub = "+【夜枭】→ 星界先知"
			"spike_trap": sub = "踩踏 · 定身2s + 易伤35%"
			"eclipse_mirror": sub = "半血 · 击退并重伤"
			"chain_fuse": sub = "踩踏 · 连爆四邻暗牌"
			"chalice_doom": sub = "击杀 · 引爆周边区域"
			"fusion_pact": sub = "即时 · 自动合体灵兽"
			"draw_tome": sub = "即时 · 抽牌堆抽 2 张"
			"overload": sub = "本波 · 连锁+0.5倍"
			_: sub = CardData.CARDS[cid]["short"]
		_txt_center(Vector2(base_rect.get_center().x, base_rect.end.y + 30.0), sub, 13, CardData.COL_GOLD_BRIGHT if i == hover_pick_idx else CardData.COL_BRASS_LIGHT)

	var skip_hover := BTN_CARD_SKIP.has_point(hover_pos)
	draw_rect(BTN_CARD_SKIP, Color("29211B") if skip_hover else Color("1B1815"), true)
	TarotRenderer.draw_brass_frame(self, BTN_CARD_SKIP, 2.2, CardData.COL_GOLD_FX if skip_hover else CardData.COL_BRASS, false)
	_txt_center(BTN_CARD_SKIP.get_center(), "跳过并 +1 灵气（当前 %d）" % mana, 17, CardData.COL_GOLD_BRIGHT if skip_hover else CardData.COL_IVORY_LIGHT)

func _draw_relic_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80), true)
	_txt_center(Vector2(VIEW_W * 0.5, 400), "择一法器 · 改写牌局", 30, CardData.COL_GOLD_BRIGHT)
	for i in range(relic_choices.size()):
		var rid := relic_choices[i]
		var rdata: Dictionary = CardData.RELICS[rid]
		var rect := _relic_card_rect(i, relic_choices.size())
		if i == hover_pick_idx:
			rect.position.y -= 10.0
		draw_rect(rect, CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, rect, 3.0, CardData.COL_GOLD_BRIGHT if i == hover_pick_idx else CardData.COL_BRASS_LIGHT, true)
		TarotRenderer.draw_relic_icon(self, Vector2(rect.get_center().x, rect.position.y + 84), 42.0, rdata["symbol"], true)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 68), rdata["name"], 22, CardData.COL_GOLD_BRIGHT)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 34), rdata["short"], 16, CardData.COL_IVORY)

func _draw_end_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80), true)
	var win := (phase == Phase.VICTORY)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 - 48), "牌桌已定 · 大胜" if win else "道心破碎 · 落败", 38, CardData.COL_GOLD_BRIGHT if win else CardData.COL_WAX_LIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 + 4), "抵达第 %d / %d 波 · 持有法器 %d 件" % [wave, MAX_WAVES, relics.size()], 20, CardData.COL_IVORY)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 + 38), "最高连锁 ×%d  ·  斩妖 %d  ·  融合 %d 次" % [max_chain, total_kills, total_fusions], 16, CardData.COL_BRASS_LIGHT)
	_draw_button(Rect2(VIEW_W * 0.5 - 110, VIEW_H * 0.5 + 80, 220, 64), "再来一局", true, CardData.COL_GOLD_FX)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var ascent := font.get_ascent(size)
	draw_string(font, Vector2(center.x - w * 0.5, center.y + ascent * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
