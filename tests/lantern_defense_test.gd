extends SceneTree
## 守灯回归。仅在主场景初始化前创建的临时目录读写三份存档。
const Lantern = preload("res://scripts/core/lantern_defense.gd")
const Cards = preload("res://scripts/data/card_data.gd")
const Bridge = preload("res://scripts/adventure/ash_bridge.gd")
var game
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("[FAIL] ", label)

func _run() -> void:
	var folder := "/tmp/silent_table_lantern_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(folder) != OK:
		quit(2)
		return
	print("M7 isolated dir ", folder)
	var main: GDScript = load("res://scripts/main.gd")
	for kind in ["adventure", "run", "meta"]:
		main.set("override_" + kind + "_save_path", folder.path_join(kind + ".json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	_test_queues()
	_test_lighting()
	_test_prep()
	_test_post_save()
	_test_breach()
	_test_trap_reward()
	_test_armor()
	_test_gate()
	game.queue_free()
	await process_frame
	print("M7 Lantern: %d PASSED, %d FAILED" % [passed, failed])
	quit(1 if failed else 0)

func _test_queues() -> void:
	for wave in range(1, game.MAX_WAVES + 1):
		var queue := Cards.get_wave_enemies(wave)
		var before := queue.duplicate(true)
		Lantern.apply_classic_wave_raiders(queue, wave)
		var counts := {Lantern.LANE_LEFT: 0, Lantern.LANE_GATE: 0}
		var sorted := true
		var original_delay := -1.0
		for item in queue:
			sorted = sorted and item.delay >= original_delay
			original_delay = item.delay
			if Lantern.is_enemy_raider(item):
				counts[item[Lantern.KEY_LANE]] += 1
			else:
				before.erase(item)
		var cfg := Lantern.get_wave_config("classic", wave)
		_check(counts.left == cfg.get("left", 0) and counts.gate == cfg.get("gate", 0), "第 %d 波两路数量" % wave)
		_check(sorted and queue.size() == Cards.get_wave_enemies(wave).size() and before.size() == counts.left + counts.gate and before.all(func(e): return e.kind in ["fiend", "hound"]), "第 %d 波保留首领、其他敌人与刷怪时序" % wave)
	var bridge := Bridge.get_bridge_wave_enemies(Lantern.BRIDGE_WAVE)
	var original := bridge.duplicate(true)
	Lantern.apply_ash_bridge_wave_raiders(bridge, Lantern.BRIDGE_WAVE)
	var same := bridge.size() == original.size()
	for i in range(mini(bridge.size(), original.size())):
		var tail := i >= original.size() - Lantern.BRIDGE_TAIL_RAIDER_COUNT
		same = same and Lantern.is_enemy_raider(bridge[i]) == tail
		for key in ["kind", "delay", "road_prog", "col"]:
			same = same and bridge[i][key] == original[i][key]
	_check(same, "桥战只标记尾队，原队列顺序和出生点不变")

func _test_lighting() -> void:
	for lane in [Lantern.LANE_LEFT, Lantern.LANE_GATE]:
		var start := Lantern.spawn_prog_for_lane(lane)
		var finish := Lantern.lantern_prog_for_lane(lane)
		var near := Lantern.guard_cells_for_lane(lane)[0]
		var far := Vector2i(2, 1)
		var dog := {"road_prog": start, "pos": game._road_pos_at_progress(start)}
		Lantern.mark_queue_item(dog, lane, 1)
		game.grid_units[far] = {"id": "owl"}
		_check(not game._check_lantern_guard_reveal(dog) and Lantern.is_enemy_stealthed(dog), "%s 中央守卫无法照亮入口" % lane)
		game.grid_units.clear()
		game.grid_units[near] = {"id": "owl"}
		_check(game._check_lantern_guard_reveal(dog) and dog[Lantern.KEY_REVEALED_REASON] == "guard", "%s 贴路守卫提前破雾" % lane)
		game.grid_units.clear()
		dog.road_prog = finish
		_check(not game._check_lantern_guard_reveal(dog) and Lantern.is_enemy_revealed_raider(dog), "%s 离开照明范围仍可锁定" % lane)

func _start_raiders() -> void:
	game._start_new_game("storm_oath", false)
	game.rng.seed = 17
	game.phase = game.Phase.PREP
	game.wave = 2
	game._refresh_wave_preview()
	game._start_wave()
	# 单独保留这波的真实窃灯犬，排除普通怪抢踩暗牌、抵达出口扣血的干扰。
	for i in range(game.spawn_queue.size() - 1, -1, -1):
		if not Lantern.is_enemy_raider(game.spawn_queue[i]):
			game.spawn_queue.remove_at(i)
	_check(game.spawn_queue.size() == game.lantern_state.total and game.lantern_state.total > 0, "预告与实际入场一致")
	for frame in range(600):
		game._update_battle(0.05)
		if not game.enemies.is_empty() or game.phase != game.Phase.BATTLE:
			break

func _test_prep() -> void:
	game._start_new_game("storm_oath", false)
	game.phase = game.Phase.PREP
	_check(not game.try_prep_mulligan(0) and not game.prep_tactical_snapshot().visible, "首波不开放换牌")
	game._advance_to_next_wave("")
	game.phase = game.Phase.PREP
	var src := Vector2i(1, 1)
	var dst := Vector2i(3, 3)
	var fusion := Cards.resolve_fusion("owl", "owl")
	var owl := {"id": fusion.visual_id, "fusion": fusion, "weapons": ["weapon_fang"], "mp": 1}
	game.grid_units[src] = owl
	game.grid_units[dst] = {"id": "wolf"}
	var mana: int = game.mana
	var hand: Array = game.hand.duplicate()
	var pile: Array = game.draw_pile.duplicate()
	var discarded: Array = game.discard_pile.duplicate()
	_check(not game.try_prep_reposition(src, Vector2i.ZERO) and not game.try_prep_mulligan(-1), "非法操作不消耗次数")
	_check(game.try_prep_reposition(src, dst) and game.grid_units[src].id == "wolf" and game.grid_units[dst] == owl, "调防交换且保留完整守卫")
	var old_card: String = hand[0]
	hand[0] = pile.pop_back()
	pile.push_front(old_card)
	_check(game.try_prep_mulligan(0) and game.hand == hand and game.draw_pile == pile and game.discard_pile == discarded, "换牌仅将原牌置底、顶牌入手")
	_check(game.mana == mana and game.prep_mulligan_left == 0 and game.prep_reposition_left == 0, "两操作免费且各消耗一次")
	game._reset_prep_tactical_charges()
	_check(game._load_run_save() and not game.try_prep_reposition(dst, src) and not game.try_prep_mulligan(0), "读档不能重复调防或换牌")
	var loaded: Dictionary = game.grid_units.get(dst, {})
	_check(game.hand == hand and game.draw_pile == pile and game.mana == mana and game._unit_star(loaded) == 2 and loaded.weapons == ["weapon_fang"] and loaded.mp == 1, "已保存牌序、灵气、星级、装备与蓄能")
	_check(game._ultimate_source(loaded) == "owl", "双夜枭使用夜枭奥义")
	game._cast_unit_ultimate(dst, loaded, {}, game._cell_center(dst), fusion.dmg, 2)
	_check(game.mana == mana, "双夜枭奥义不回灵")
	var mythic := Cards.resolve_fusion("owl", "stag")
	var prophet := {"id": mythic.visual_id, "fusion": mythic}
	_check(game._ultimate_source(prophet) == "prophet", "原典夜枭加鹿仍是星界先知")
	game._cast_unit_ultimate(src, prophet, {}, game._cell_center(src), mythic.dmg, 2)
	_check(game.mana == mana + 2, "原典先知奥义仍回两灵气")

func _test_post_save() -> void:
	_start_raiders()
	if game.enemies.is_empty():
		_check(false, "缺失岗哨测试目标")
		return
	var post := Lantern.GUARD_CELLS_LEFT[0]
	game._try_play_card(game.hand.find("wolf"), post)
	_check(game._check_lantern_guard_reveal(game.enemies[0]), "岗哨照亮第一只")
	var second := {"pos": game._cell_center(Vector2i.ZERO)}
	Lantern.mark_queue_item(second, Lantern.LANE_LEFT, 1)
	game._try_play_card(game.hand.find("eagle"), post)
	_check(not game._check_lantern_guard_reveal(second) and Lantern.is_enemy_stealthed(second), "临阵融合不刷新已使用岗哨")
	game._save_run_checkpoint()
	game.lantern_state.clear()
	_check(game._load_run_save() and game.lantern_state.spent_posts.has(str(post)) and not game._check_lantern_guard_reveal(second), "读档不刷新已使用岗哨")

func _test_breach() -> void:
	_start_raiders()
	if game.enemies.is_empty():
		_check(false, "未刷出窃灯犬")
		return
	var start_hp: int = game.hp
	var total: int = game.lantern_state.total
	var pending: int = game.spawn_queue.size()
	game._save_run_checkpoint()
	game.lantern_state.clear()
	_check(game._load_run_save() and game.lantern_state.total == total and game.spawn_queue.size() == pending, "读档保留总数和待刷阵列")
	if game.enemies.is_empty():
		_check(false, "读档丢失场上窃灯犬")
		return
	var dog: Dictionary = game.enemies[0]
	var hp: float = dog.hp
	game._damage_enemy(dog, hp, false, "owl")
	_check(Lantern.is_enemy_stealthed(dog) and dog.hp == hp and game._find_target(dog.pos, 500).is_empty(), "读档后雾中免疫守卫伤害与索敌")
	for frame in range(600):
		game._update_battle(0.05)
		if game.enemies.is_empty() and game.spawn_queue.is_empty():
			break
	game._on_lantern_raider_breached(dog)
	_check(game.hp == start_hp - total * Lantern.get_loss_damage("classic", game.wave), "每只越灯只扣一次道心")
	_check(game.lantern_state.breached == total and not game.lantern_state.reward_granted, "漏灯无奖励")

func _test_trap_reward() -> void:
	_start_raiders()
	if game.enemies.is_empty():
		_check(false, "未刷出暗牌测试目标")
		return
	var dog: Dictionary = game.enemies[0]
	var cell: Vector2i = game._road_progress_to_cell(dog.road_prog)
	game._try_play_card(game.hand.find("spike_trap"), cell)
	var mana: int = game.mana
	var reward: int = game.lantern_state.reward_mana
	game._update_battle(0.05)
	_check(dog[Lantern.KEY_REVEALED_REASON] == "trap" and not game.grid_traps.has(cell), "踩阵破雾")
	# 其余敌人用暗牌伤害接口完成击杀，单测全拦计数与奖励去重。
	for frame in range(600):
		for enemy in game.enemies:
			game._damage_enemy(enemy, enemy.hp, true, "spike_trap")
		if game.lantern_state.reward_granted:
			break
		game._update_battle(0.05)
	_check(game.lantern_state.reward_granted and game.lantern_state.intercepted == game.lantern_state.total and game.mana == mana + reward, "全防发奖")
	game._save_run_checkpoint()
	_check(game._load_run_save() and game.lantern_state.reward_granted, "保留已领奖标识")
	game._try_grant_lantern_reward()
	_check(game.mana == mana + reward, "读档后全防奖励不重复")

func _test_armor() -> void:
	game._start_new_game("storm_oath", false)
	game.phase = game.Phase.PREP
	game.wave = 3
	game._refresh_wave_preview()
	game._start_wave()
	for i in range(game.spawn_queue.size() - 1, -1, -1):
		if game.spawn_queue[i].kind != "boss":
			game.spawn_queue.remove_at(i)
	if game.spawn_queue.is_empty():
		_check(false, "第三波缺少首领")
		return
	game.spawn_queue[0].delay = 0.0
	game._update_battle(0.05)
	var boss: Dictionary = game._find_active_boss()
	_check(boss.get("armor_left", 0) == 3, "经典首领登场带三层甲")
	if boss.is_empty():
		return
	var hp: float = boss.hp
	game._damage_enemy(boss, 100, true, "owl")
	_check(boss.armor_left == 3 and is_equal_approx(hp - boss.hp, 100 * game.ARMORED_DAMAGE_SCALE), "守卫奥义不冒充暗牌破甲")
	var post := Vector2i(1, 1)
	var pair := Cards.resolve_fusion("owl", "owl")
	game.grid_units[post] = {"id": pair.visual_id, "fusion": pair, "cd": 0.0}
	for layer in [2, 1, 0]:
		game.grid_units[post].cd = 0.0
		game._update_battle(0.05)
		_check(boss.armor_left == layer, "二星普攻后护甲剩余 %d 层" % layer)
	game.grid_units.clear()
	var cell: Vector2i = game.U_ROAD_CELLS[1]
	var center: Vector2 = game._cell_center(cell)
	boss.pos = center
	boss.armor_left = 3
	game.grid_traps[cell] = {"id": "spike_trap"}
	game._trigger_trap(cell, boss)
	_check(boss.armor_left == 2, "普通暗牌仅破一层")
	game._save_run_checkpoint()
	_check(game._load_run_save() and game._find_active_boss().get("armor_left", -1) == 2, "重读保留首领护甲")
	boss = game._find_active_boss()
	boss.pos = center + Vector2(0, game.CELL_W * 0.78)
	var mana: int = game.mana
	game.grid_traps[cell] = {"id": "spike_trap"}
	_check(game._try_swipe_detonate_at(center) and game.mana == mana + 1 and boss.armor_left == 0, "金环期间手动引爆全破并回灵")
	var legacy := boss.duplicate(true)
	legacy.erase("armor_left")
	legacy.vuln = 1.0
	var old_hp: float = legacy.hp
	game._damage_enemy(legacy, 10, false, "owl")
	_check(is_equal_approx(old_hp - legacy.hp, 10), "旧存档中已在场的无甲首领沿用原伤害")

func _test_gate() -> void:
	_check(game._start_vera_gate_encounter(false), "进入旧约门廊")
	game.wave = 2
	game._refresh_wave_preview()
	game._start_wave()
	_check(not game.lantern_state.active and not game.spawn_queue.is_empty() and not game.spawn_queue.any(Lantern.is_enemy_raider), "门廊无窃灯犬")
