extends Node2D

# ── Layout Constants (720 x 1280 Portrait) ───────────────────────────────────
const VIEW_W := 720.0
const VIEW_H := 1280.0
const COLS := 3
const ROWS := 5
const GRID_RECT := Rect2(90.0, 218.0, 540.0, 690.0)
const CELL_W := 180.0
const CELL_H := 138.0
const MAX_HAND := 5
const MAX_WAVES := 10
const MAX_HP := 4000
const DRAW_COST := 2

const BTN_DRAW := Rect2(90.0, 926.0, 165.0, 54.0)
const BTN_WAVE := Rect2(272.0, 926.0, 224.0, 54.0)
const BTN_RESET := Rect2(512.0, 926.0, 118.0, 54.0)

enum Phase { PREP, BATTLE, RELIC_PICK, VICTORY, DEFEAT }

# ── Fonts & State ────────────────────────────────────────────────────────────
var font: SystemFont
var phase: Phase = Phase.PREP
var wave: int = 1
var hp: int = MAX_HP
var mana: int = 7
var max_mana_per_wave: int = 6

var hand: Array[String] = []
var selected_hand_idx: int = -1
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
	_start_new_game()

func _start_new_game() -> void:
	phase = Phase.PREP
	wave = 1
	hp = MAX_HP
	mana = 8
	hand.clear()
	selected_hand_idx = -1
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
	flip_fx.clear()
	bolts.clear()
	particles.clear()
	floaters.clear()
	wave_timer = 0.0

	# 起手赠送 1 件开局法器 & 4 张体验极佳的初始手牌
	relics.append("eye")
	hand = ["wolf", "eagle", "spike_trap", "chain_fuse"]
	_show_toast("点击手牌并落位棋盘，第 1 波可随时开启")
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

	if chain_decay_timer > 0.0:
		chain_decay_timer -= delta
		if chain_decay_timer <= 0.0:
			chain_count = 0

	# 动画衰减
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["kick"] = maxf(0.0, float(u["kick"]) - delta * 4.5)
		u["flash"] = maxf(0.0, float(u["flash"]) - delta * 5.0)

	_update_fx(delta)

	if phase == Phase.BATTLE:
		_update_battle(delta)

	queue_redraw()

func _update_battle(delta: float) -> void:
	wave_timer += delta

	# 刷怪
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", rng.randi_range(0, COLS - 1)))
		var pos := Vector2(GRID_RECT.position.x + (float(col) + 0.5) * CELL_W, GRID_RECT.position.y - 26.0)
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
			e["pos"] = Vector2(e["pos"].x, float(e["pos"].y) + spd * delta)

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
		if float(e["pos"].y) >= GRID_RECT.end.y + 8.0 and not bool(e["dead"]):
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
	var trigger_chain := chain_count
	chain_decay_timer = 2.8
	var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
	var data: Dictionary = CardData.CARDS[tid]
	var base_dmg := float(data["dmg"])
	var c_pos := _cell_center(cell)

	# 翻牌视觉 & 顿帧震屏
	flip_fx.append({"pos": c_pos, "t": 0.42, "max_t": 0.42, "name": data["name"], "chain": chain_count})
	hitstop_timer = 0.045
	_add_shake(0.20, 6.0 + float(chain_count) * 2.5)
	_spawn_burst(c_pos, CardData.COL_GOLD_FX, 14)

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
						e["pos"] = Vector2(e["pos"].x, maxf(GRID_RECT.position.y + 10.0, float(e["pos"].y) - 210.0))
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
		_spawn_burst(e["pos"], CardData.COL_INK_EDGE, 8)
		var cell := _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tid: String = grid_traps[cell]["id"]
			if CardData.CARDS[tid]["trigger"] == "death":
				_trigger_trap(cell, e)

func _take_core_damage(amount: int) -> void:
	hp -= amount
	_add_shake(0.26, 9.0)
	_add_floater(Vector2(VIEW_W * 0.5, GRID_RECT.end.y - 12), "-%d 道心" % amount, CardData.COL_WAX_LIGHT, 22)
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
		return
	# 三眼鹿 / 先知 产出灵气
	var bonus_mana := 0
	for key: Vector2i in grid_units.keys():
		bonus_mana += int(CardData.CARDS[grid_units[key]["id"]].get("mana_gen", 0))
	mana += max_mana_per_wave + bonus_mana
	chain_bonus_mult = 0.5
	chain_count = 0
	hourglass_used_this_wave = false

	# 第 3/6/9 波击败 Boss → 法器三选一
	if wave == 3 or wave == 6 or wave == 9:
		var pool: Array[String] = []
		for r_id: String in CardData.RELICS.keys():
			if not relics.has(r_id):
				pool.append(r_id)
		pool.shuffle()
		relic_choices = pool.slice(0, mini(3, pool.size()))
		if relic_choices.size() > 0:
			phase = Phase.RELIC_PICK
			_show_toast("击败守关妖王！请选择 1 件法器")
			return

	wave += 1
	phase = Phase.PREP
	_draw_cards(2)
	_show_toast("第 %d 波备战 · 灵气 +%d" % [wave, max_mana_per_wave + bonus_mana])

func _start_wave() -> void:
	if phase != Phase.PREP:
		return
	phase = Phase.BATTLE
	selected_hand_idx = -1
	wave_timer = 0.0
	spawn_queue = CardData.get_wave_enemies(wave)
	for item: Dictionary in spawn_queue:
		item["col"] = rng.randi_range(0, COLS - 1)
	_show_toast("第 %d 波开始！盖卡将在触发时自动翻开" % wave)

func _draw_cards(count: int) -> void:
	for _i in range(count):
		if hand.size() >= MAX_HAND:
			break
		var cid: String = CardData.DRAW_POOL[rng.randi_range(0, CardData.DRAW_POOL.size() - 1)]
		hand.append(cid)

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
			selected_hand_idx = -1
			_spawn_burst(_cell_center(cell), CardData.COL_IVORY, 8)
		else:
			# 献祭 / 融合到已有石雕！
			var existing: Dictionary = grid_units[cell]
			var fused := CardData.find_fusion(existing["id"], cid)
			if fused != "":
				mana -= cost
				grid_units[cell] = {"id": fused, "cd": 0.2, "kick": 1.2, "flash": 1.0}
				hand.remove_at(idx)
				selected_hand_idx = -1
				_spawn_burst(_cell_center(cell), CardData.COL_GOLD_BRIGHT, 18)
				_add_shake(0.22, 8.0)
				_add_floater(_cell_center(cell) + Vector2(0, -54), "融合 · %s!" % CardData.CARDS[fused]["name"], CardData.COL_GOLD_BRIGHT, 22)
				if relics.has("serpent"):
					_draw_cards(2)
			elif int(CardData.CARDS[existing["id"]]["tier"]) == 1:
				# 普通双卡献祭强化为上位圣殿巨像
				mana -= cost
				grid_units[cell] = {"id": "colossus", "cd": 0.2, "kick": 1.2, "flash": 1.0}
				hand.remove_at(idx)
				selected_hand_idx = -1
				_spawn_burst(_cell_center(cell), CardData.COL_BRASS_LIGHT, 16)
				_add_floater(_cell_center(cell) + Vector2(0, -54), "献祭召唤 · 圣殿巨像!", CardData.COL_GOLD_FX, 20)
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
		selected_hand_idx = -1
		_spawn_burst(_cell_center(cell), CardData.COL_WAX_LIGHT, 7)
		_add_floater(_cell_center(cell), "已盖牌", CardData.COL_IVORY, 16)

	elif ctype == CardData.CardType.SPELL:
		match cid:
			"fusion_pact":
				if _auto_fuse_on_board():
					mana -= cost
					hand.remove_at(idx)
					selected_hand_idx = -1
					if relics.has("serpent"):
						_draw_cards(2)
				else:
					_show_toast("场上暂无可融合的一对灵兽")
			"draw_tome":
				mana -= cost
				hand.remove_at(idx)
				selected_hand_idx = -1
				_draw_cards(2)
				_show_toast("秘典抽牌：抽取 2 张")
			"overload":
				mana -= cost
				hand.remove_at(idx)
				selected_hand_idx = -1
				chain_bonus_mult += 0.5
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

# ── Input ────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if phase == Phase.PREP or phase == Phase.BATTLE:
			if event.keycode >= KEY_1 and event.keycode <= KEY_5:
				var idx: int = event.keycode - KEY_1
				if idx < hand.size():
					selected_hand_idx = -1 if selected_hand_idx == idx else idx
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(event.position)

func _update_hover(pos: Vector2) -> void:
	hover_pos = pos
	if phase != Phase.PREP and phase != Phase.BATTLE:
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
		var rc := Vector2(124.0 + float(i) * 118.0, 82.0)
		if pos.distance_to(rc) <= 36.0:
			hover_relic_idx = i
			break

func _handle_click(pos: Vector2) -> void:
	if phase == Phase.RELIC_PICK:
		for i in range(relic_choices.size()):
			var r := _relic_card_rect(i, relic_choices.size())
			if r.has_point(pos):
				relics.append(relic_choices[i])
				var rname: String = CardData.RELICS[relic_choices[i]]["name"]
				relic_choices.clear()
				wave += 1
				phase = Phase.PREP
				_draw_cards(2)
				_show_toast("获得法器【%s】，进入第 %d 波" % [rname, wave])
				return
		return

	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		var retry := Rect2(VIEW_W * 0.5 - 110, VIEW_H * 0.5 + 80, 220, 64)
		if retry.has_point(pos):
			_start_new_game()
		return

	# 操作栏按钮
	if BTN_RESET.has_point(pos):
		_start_new_game()
		return
	if BTN_DRAW.has_point(pos):
		if hand.size() >= MAX_HAND:
			_show_toast("手牌已满（上限 5 张）")
		elif mana < DRAW_COST:
			_show_toast("灵气不足（抽牌需要 %d）" % DRAW_COST)
		else:
			mana -= DRAW_COST
			_draw_cards(1)
		return
	if BTN_WAVE.has_point(pos) and phase == Phase.PREP:
		_start_wave()
		return

	# 手牌点击
	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			selected_hand_idx = -1 if selected_hand_idx == i else i
			return

	# 棋盘落位
	if selected_hand_idx >= 0 and GRID_RECT.has_point(pos):
		var cell := _pos_to_cell(pos)
		if cell.x >= 0:
			_try_play_card(selected_hand_idx, cell)
			return

	selected_hand_idx = -1

# ── Helpers ──────────────────────────────────────────────────────────────────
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

func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(GRID_RECT.position.x + float(cell.x) * CELL_W, GRID_RECT.position.y + float(cell.y) * CELL_H, CELL_W, CELL_H)

func _cell_center(cell: Vector2i) -> Vector2:
	return _cell_rect(cell).get_center()

func _pos_to_cell(pos: Vector2) -> Vector2i:
	if not GRID_RECT.has_point(pos):
		return Vector2i(-1, -1)
	var cx := int((pos.x - GRID_RECT.position.x) / CELL_W)
	var cy := int((pos.y - GRID_RECT.position.y) / CELL_H)
	if cx < 0 or cx >= COLS or cy < 0 or cy >= ROWS:
		return Vector2i(-1, -1)
	return Vector2i(cx, cy)

func _hand_card_rect(idx: int) -> Rect2:
	var count := hand.size()
	var cw := 124.0
	var ch := 188.0
	var gap := 10.0 if count >= 5 else 16.0
	var total_w := float(count) * cw + float(maxi(0, count - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 1032.0 - (24.0 if idx == selected_hand_idx else 0.0)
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

	# 背景炭灰石桌
	draw_rect(Rect2(-20, -20, VIEW_W + 40, VIEW_H + 40), CardData.COL_BG, true)
	draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
	TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	_draw_relic_bar()
	_draw_status_strip()
	_draw_grid()
	_draw_action_bar()
	_draw_hand()
	_draw_fx()
	_draw_info_banner()

	if phase == Phase.RELIC_PICK:
		_draw_relic_pick_overlay()
	elif phase == Phase.VICTORY or phase == Phase.DEFEAT:
		_draw_end_overlay()

func _draw_info_banner() -> void:
	var bar := Rect2(56, 178, VIEW_W - 112, 30)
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
			hint = "空法器槽 · 击败第 3 / 6 / 9 波妖王后三选一解锁"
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

	if hint != "":
		draw_rect(bar, Color(0.08, 0.07, 0.06, 1.0), true)
		draw_rect(bar, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), false, 1.0)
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
	var bar_rect := Rect2(56, 36, VIEW_W - 112, 92)
	draw_rect(bar_rect, Color("1A1815"), true)
	TarotRenderer.draw_brass_frame(self, bar_rect, 2.2, CardData.COL_BRASS, true)
	for i in range(5):
		var cx := 124.0 + float(i) * 118.0
		var cy := 82.0
		if i < relics.size():
			var sym: String = CardData.RELICS[relics[i]]["symbol"]
			TarotRenderer.draw_relic_icon(self, Vector2(cx, cy), 34.0, sym, true)
		else:
			TarotRenderer.draw_relic_icon(self, Vector2(cx, cy), 34.0, "", false)
		if i == hover_relic_idx:
			draw_arc(Vector2(cx, cy), 37.5, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.85), 2.0)

func _draw_status_strip() -> void:
	# 道心 HP 条
	var hp_rect := Rect2(56, 144, 240, 26)
	draw_rect(hp_rect, Color("12110F"), true)
	var ratio := clampf(float(hp) / float(MAX_HP), 0.0, 1.0)
	draw_rect(Rect2(hp_rect.position.x + 2, hp_rect.position.y + 2, (hp_rect.size.x - 4) * ratio, hp_rect.size.y - 4), CardData.COL_WAX_LIGHT, true)
	draw_rect(hp_rect, CardData.COL_BRASS, false, 1.5)
	_txt_center(hp_rect.get_center(), "道心 %d" % hp, 14, CardData.COL_IVORY_LIGHT)

	# 波次
	var w_txt := "第 %d / %d 波 · %s" % [wave, MAX_WAVES, "战斗" if phase == Phase.BATTLE else "备战"]
	_txt_center(Vector2(VIEW_W * 0.5 + 32, 157), w_txt, 17, CardData.COL_BRASS_LIGHT)

	# 灵气
	var m_pos := Vector2(616, 157)
	draw_circle(m_pos, 22.0, Color("1B1916"))
	draw_arc(m_pos, 22.0, 0.0, TAU, 24, CardData.COL_GOLD_FX, 2.2)
	_txt_center(m_pos, str(mana), 20, CardData.COL_GOLD_BRIGHT)
	_txt_center(m_pos + Vector2(-46, 0), "灵气", 14, CardData.COL_IVORY)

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
			var rect := _cell_rect(cell)
			var fill := CardData.COL_SLATE_MID if (r + c) % 2 == 0 else CardData.COL_SLATE_ALT
			draw_rect(rect, fill, true)
			draw_rect(rect.grow(-4), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.25), false, 1.2)
			TarotRenderer.draw_diamond(self, rect.get_center(), 10.0, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.14))

			# 选中守卫时脉动标记可配方融合的目标格
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell):
				var u_exist: Dictionary = grid_units[cell]
				if int(CardData.CARDS[u_exist["id"]]["tier"]) == 1 and CardData.find_fusion(u_exist["id"], sel_cid) != "":
					fuse_targets.append(cell)
					var pulse := 0.55 + 0.25 * sin(global_time * 5.0)
					draw_rect(rect.grow(-3), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.12 * pulse), true)
					draw_rect(rect.grow(-3), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, pulse), false, 2.4)

			# 选中手牌时高亮目标格
			if sel_type >= 0:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = (not grid_units.has(cell)) or int(CardData.CARDS[grid_units[cell]["id"]]["tier"]) == 1
				elif sel_type == CardData.CardType.TRAP:
					valid = not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				if valid and hover_cell == cell:
					draw_rect(rect.grow(-3), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.20), true)
					draw_rect(rect.grow(-3), CardData.COL_GOLD_FX, false, 2.6)

	# 守卫射程虚线圆环（悬停合法落位格或已有守卫格）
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
				_draw_dashed_circle(_cell_center(hover_cell), range_px, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.42), 1.8, 56, GRID_RECT.grow(3.0))
		elif sel_type < 0 and grid_units.has(hover_cell):
			var gid: String = grid_units[hover_cell]["id"]
			var g_range := float(CardData.CARDS[gid]["range"]) * CELL_H
			_draw_dashed_circle(_cell_center(hover_cell), g_range, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.28), 1.4, 56, GRID_RECT.grow(3.0))

	# 绘制底层暗纹盖卡（含罗马数字与牌名暗标）与上层石雕守卫
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var rect := _cell_rect(cell)
			if grid_traps.has(cell):
				var tid: String = grid_traps[cell]["id"]
				var tdata: Dictionary = CardData.CARDS[tid]
				var tr_rect := Rect2(rect.get_center().x - 38, rect.get_center().y - 52, 76, 104)
				TarotRenderer.draw_card_back(self, tr_rect, 0.25 + sin(global_time * 3.0 + float(r + c)) * 0.18)
				var roman: String = tdata.get("roman", "")
				if grid_units.has(cell):
					_txt_center(tr_rect.position + Vector2(22, 13), roman, 10, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.85))
				else:
					_txt_center(tr_rect.position + Vector2(16, 13), roman, 10, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.82))
					_txt_center(Vector2(rect.get_center().x, tr_rect.end.y - 12), tdata["name"], 11, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.84))

			if grid_units.has(cell):
				var u: Dictionary = grid_units[cell]
				var tier: int = int(CardData.CARDS[u["id"]]["tier"])
				TarotRenderer.draw_guardian(self, rect.get_center() + Vector2(0, 6), u["id"], tier, float(u["kick"]), float(u["flash"]))
				_txt_center(rect.get_center() + Vector2(0, 50), CardData.CARDS[u["id"]]["name"], 13, CardData.COL_IVORY)

	# 选中「连环引信」悬停空格时预览四邻联动引爆连线
	if sel_cid == "chain_fuse" and hover_cell.x >= 0 and not grid_traps.has(hover_cell):
		var hc := _cell_center(hover_cell)
		var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for d: Vector2i in dirs:
			var nc := hover_cell + d
			if grid_traps.has(nc):
				var tc := _cell_center(nc)
				draw_line(hc, tc, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.85), 3.0)
				TarotRenderer.draw_diamond(self, hc, 6.0, CardData.COL_GOLD_BRIGHT)
				TarotRenderer.draw_diamond(self, tc, 6.0, CardData.COL_GOLD_BRIGHT)

	# 敌方妖物（按 Y 排序形成纵深）
	enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["pos"].y) < float(b["pos"].y))
	for e: Dictionary in enemies:
		if not bool(e["dead"]):
			TarotRenderer.draw_enemy(self, e["pos"], e["kind"], float(e["hp"]) / float(e["max_hp"]), float(e["flash"]), float(e["wobble"]), float(e["freeze"]) > 0.0)

	# 融合/献祭可操作小标签与悬停预览胶囊（置于单位与敌人之上避免遮挡）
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

	# 战斗出怪列提前 0.85s 顶边预警指示器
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
		for scol: int in warn_rem.keys():
			var urgency := 1.0 - clampf(float(warn_rem[scol]) / 0.85, 0.0, 1.0)
			var pulse := 0.6 + 0.4 * sin(global_time * 16.0)
			var alpha := clampf((0.45 + 0.55 * urgency) * pulse, 0.25, 1.0)
			var cell_x := GRID_RECT.position.x + float(scol) * CELL_W
			var cx := cell_x + CELL_W * 0.5
			var is_boss := bool(warn_boss.get(scol, false))
			var wcol := Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha)
			draw_rect(Rect2(cell_x + 14.0, GRID_RECT.position.y - 2.0, CELL_W - 28.0, 5.0), wcol, true)
			var bob := sin(global_time * 12.0) * 1.8
			var ay := GRID_RECT.position.y + 9.0 + bob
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
	_draw_button(BTN_DRAW, "抽牌 (%d)" % DRAW_COST, mana >= DRAW_COST and hand.size() < MAX_HAND, CardData.COL_BRASS)
	var wave_label := "战斗中..." if phase == Phase.BATTLE else "开启第 %d 波" % wave
	_draw_button(BTN_WAVE, wave_label, phase == Phase.PREP, CardData.COL_WAX_LIGHT if phase == Phase.PREP else CardData.COL_SLATE_MID)
	_draw_button(BTN_RESET, "重开", true, CardData.COL_BRASS_DARK)

func _draw_button(rect: Rect2, label: String, enabled: bool, accent: Color) -> void:
	draw_rect(rect, Color("1A1815") if enabled else Color("141311"), true)
	draw_rect(rect, accent if enabled else Color("3D382F"), false, 2.2)
	_txt_center(rect.get_center(), label, 18, CardData.COL_IVORY_LIGHT if enabled else Color("686055"))

func _draw_hand() -> void:
	for i in range(hand.size()):
		var cid: String = hand[i]
		var data: Dictionary = CardData.CARDS[cid]
		var rect := _hand_card_rect(i)
		var is_sel := (i == selected_hand_idx)
		var ctype: int = int(data["type"])

		# 阴影 & 羊皮纸卡面
		var shadow_rect := rect.grow(2)
		shadow_rect.position += Vector2(0, 5)
		draw_rect(shadow_rect, Color(0, 0, 0, 0.52), true)
		var bg := CardData.COL_IVORY_LIGHT if ctype == CardData.CardType.UNIT else (Color("241C1A") if ctype == CardData.CardType.TRAP else Color("1E2024"))
		draw_rect(rect, bg, true)
		var rim := CardData.COL_GOLD_BRIGHT if is_sel else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS)
		TarotRenderer.draw_brass_frame(self, rect, 3.0 if is_sel else 2.2, rim, false)

		var fg := CardData.COL_INK if ctype == CardData.CardType.UNIT else CardData.COL_IVORY_LIGHT
		# 罗马数字 + 灵气费用
		_txt_center(rect.position + Vector2(rect.size.x * 0.5, 18), data.get("roman", "I"), 12, Color(fg.r, fg.g, fg.b, 0.65))
		draw_circle(rect.position + Vector2(20, 20), 14.0, CardData.COL_SLATE_DARK)
		draw_arc(rect.position + Vector2(20, 20), 14.0, 0.0, TAU, 16, CardData.COL_GOLD_FX, 1.8)
		_txt_center(rect.position + Vector2(20, 20), str(data["cost"]), 15, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_wax_seal(self, Vector2(rect.end.x - 16, rect.position.y + 18), 8.0)

		# 卡面中央简约纹章
		var c := rect.get_center() - Vector2(0, 12)
		if ctype == CardData.CardType.UNIT:
			var inset := Rect2(rect.position.x + 12.0, rect.position.y + 38.0, rect.size.x - 24.0, 86.0)
			draw_rect(inset, CardData.COL_SLATE_DARK, true)
			draw_rect(inset, CardData.COL_BRASS, false, 1.4)
			TarotRenderer.draw_guardian(self, inset.get_center() + Vector2(0, 4), cid, int(data["tier"]), 0.0, 0.0)
		elif ctype == CardData.CardType.TRAP:
			TarotRenderer.draw_diamond(self, c, 24.0, CardData.COL_WAX_LIGHT)
			TarotRenderer.draw_diamond(self, c, 12.0, CardData.COL_GOLD_FX)
		else:
			draw_circle(c, 20.0, CardData.COL_GOLD_FX)
			draw_circle(c + Vector2(8, -2), 16.5, bg)

		# 名称与超短效果（≤10 字）
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 46), data["name"], 17, fg)
		var tag := "守卫" if ctype == CardData.CardType.UNIT else ("暗牌" if ctype == CardData.CardType.TRAP else "术法")
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 22), "%s · %s" % [tag, data["short"]], 11, Color(fg.r, fg.g, fg.b, 0.85))

func _draw_fx() -> void:
	for fx: Dictionary in flip_fx:
		var prog := 1.0 - float(fx["t"]) / float(fx["max_t"])
		var alpha := 1.0 - prog
		var rad := 26.0 + prog * 115.0
		draw_arc(fx["pos"], rad, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha * 0.9), 4.0 * (1.0 - prog * 0.6))
		draw_arc(fx["pos"], rad * 0.65, 0.0, TAU, 24, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha * 0.8), 2.5)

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

func _draw_relic_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.78), true)
	_txt_center(Vector2(VIEW_W * 0.5, 400), "择一法器 · 改写牌局", 30, CardData.COL_GOLD_BRIGHT)
	for i in range(relic_choices.size()):
		var rid := relic_choices[i]
		var rdata: Dictionary = CardData.RELICS[rid]
		var rect := _relic_card_rect(i, relic_choices.size())
		draw_rect(rect, CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, rect, 3.0, CardData.COL_BRASS_LIGHT, true)
		TarotRenderer.draw_relic_icon(self, Vector2(rect.get_center().x, rect.position.y + 84), 42.0, rdata["symbol"], true)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 68), rdata["name"], 22, CardData.COL_GOLD_BRIGHT)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - 34), rdata["short"], 16, CardData.COL_IVORY)

func _draw_end_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80), true)
	var win := (phase == Phase.VICTORY)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 - 30), "牌桌已定 · 大胜" if win else "道心破碎 · 落败", 38, CardData.COL_GOLD_BRIGHT if win else CardData.COL_WAX_LIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, VIEW_H * 0.5 + 24), "抵达第 %d / %d 波 · 持有法器 %d 件" % [wave, MAX_WAVES, relics.size()], 20, CardData.COL_IVORY)
	_draw_button(Rect2(VIEW_W * 0.5 - 110, VIEW_H * 0.5 + 80, 220, 64), "再来一局", true, CardData.COL_GOLD_FX)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var ascent := font.get_ascent(size)
	draw_string(font, Vector2(center.x - w * 0.5, center.y + ascent * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
