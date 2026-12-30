extends SceneTree
## godot --headless --path . --script res://tests/eclipse_tactics_test.gd
const Tactics = preload("res://scripts/core/eclipse_tactics.gd")
const Lantern = preload("res://scripts/core/lantern_defense.gd")
const Cards = preload("res://scripts/data/card_data.gd")
var game
var passed := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("[FAIL] ", label)
	return ok

func _run() -> void:
	var folder := "/tmp/silent_table_eclipse_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(folder) != OK:
		quit(2)
		return
	print("M8 isolated dir ", folder)
	var main: GDScript = load("res://scripts/main.gd")
	for kind in ["adventure", "run", "meta"]:
		main.set("override_" + kind + "_save_path", folder.path_join(kind + ".json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	_test_queues()
	_test_crossing()
	_test_casts()
	_test_route_live()
	_test_seal_live()
	_test_boss_live()
	_test_draft()
	_test_boss_entry()
	_test_impact_timing()
	_test_sunder()
	_test_lights()
	_test_embers()
	_test_adventure()
	game.queue_free()
	await process_frame
	print("M8 Eclipse: %d PASSED, %d FAILED" % [passed, failed])
	quit(1 if failed else 0)

func _test_queues() -> void:
	var expected := {4: [5,8,3], 5: [5,8,4], 7: [1,4,5], 8: [1,4,6], 9: [5,10,7], 10: [5,10,9]}
	for wave in range(1, 11):
		var queue := Cards.get_wave_enemies(wave)
		Lantern.apply_classic_wave_raiders(queue, wave)
		var before := queue.duplicate(true)
		var cfg := Tactics.shortcut(wave)
		var count := Tactics.mark_runners(queue, wave)
		if not expected.has(wave):
			_check(cfg.is_empty() and count == 0 and queue == before, "第 %d 波没有捷径" % wave)
			continue
		if not _check([cfg.get("entry"), cfg.get("exit"), cfg.get("quota")] == expected[wave], "第 %d 波起点、出口与人数" % wave):
			continue
		var once := queue.duplicate(true)
		Tactics.mark_runners(queue, wave)
		_check(once == queue, "第 %d 波重复标记结果相同" % wave)
		var marked := 0
		var legal := true
		for item in queue:
			if item.has("shortcut_entry"):
				marked += 1
				legal = legal and item.kind in ["raven", "hound", "fiend"] and not Lantern.is_enemy_raider(item)
				legal = legal and item.shortcut_entry == cfg.entry and item.get("shortcut_exit") == cfg.exit
				item.erase("shortcut_entry")
				item.erase("shortcut_exit")
		_check(marked == count and marked == cfg.quota and legal, "第 %d 波捷径只分给普通敌人" % wave)
		_check(queue == before, "第 %d 波保留守灯字段、出场时序、属性及总数" % wave)

func _test_crossing() -> void:
	var runner := {"shortcut_entry": 5, "shortcut_exit": 8}
	var upcoming: Array[Dictionary] = [runner.duplicate()]
	var current: Array[Dictionary] = [runner, runner.duplicate(), {}, {"dead": true, "shortcut_entry": 5, "shortcut_exit": 8}]
	_check(Tactics.cross_shortcut(runner, 4.95, 5.50) == 5.50 and not runner.get("shortcut_used", false), "保留入口暗牌触发机会")
	_check(is_equal_approx(Tactics.cross_shortcut(runner, 5.50, 5.72), 8.20), "跨越捷径时保留帧内溢出的距离")
	_check(runner.get("shortcut_used", false) and Tactics.cross_shortcut(runner, 5.51, 5.80) == 5.80, "击退后不能二次传送")
	_check(Tactics.seal_shortcut(upcoming, current) == 2 and Tactics.seal_shortcut(upcoming, current) == 0, "仅封住未进门的两名敌人，重复封路无效")
	_check(upcoming[0].get("shortcut_sealed", false) and current[1].get("shortcut_sealed", false) and not runner.has("shortcut_sealed"), "封路保留已传送敌人的进度")
	_check(Tactics.cross_shortcut(current[1], 5.51, 5.80) == 5.80, "被封后走原路")
	_check(Tactics.cross_shortcut({"shortcut_entry": 5, "shortcut_exit": 15}, 5.4, 5.8) == 5.8, "越界出口忽略")
	_check(Tactics.cross_shortcut({}, 5.4, 5.8) == 5.8, "旧档无标记的敌人不瞬移")

func _test_casts() -> void:
	var names := {3: "铁壁", 5: "逆时", 8: "蚀日", 10: "裂界"}
	var durations := {3: 3.6, 5: 3.2, 8: 3.0, 10: 2.8}
	for wave in names:
		var boss := {"kind": "boss" if wave < 8 else "boss_final", "armor_left": 3, "hp": 40.0, "max_hp": 100.0, "boss_skill_cd": 6.0}
		Tactics.begin_cast(boss, wave)
		if not _check(boss.get("cast_state") == "charging" and boss.get("cast_left") == durations[wave], "第 %d 波首领起手读条" % wave):
			continue
		var broken := boss.duplicate()
		broken.armor_left = 0
		_check(Tactics.tick_cast(broken, 5.0) == "interrupted" and Tactics.tick_cast(broken, 5.0) == "", "第 %d 波先判破甲，仅中断一次" % wave)
		var dead := boss.duplicate()
		dead.hp = 0.0
		_check(Tactics.tick_cast(dead, 5.0) == "interrupted" and dead.hp == 0.0, "第 %d 波死亡取消读条" % wave)
		_check(Tactics.tick_cast(boss, boss.cast_left - 0.01) == "" and Tactics.tick_cast(boss, 0.02) == names[wave], "第 %d 波跨帧读条结束" % wave)
		match wave:
			3: _check(boss.armor_left == 5, "铁壁提高两层甲")
			5: _check(boss.hp == 65.0, "逆时恢复最大生命的四分之一")
			8: _check(boss.get("haste_t") == 5.0, "蚀日加速五秒")
			10: _check(boss.boss_skill_cd == 0.0, "裂界触发召唤")
		var after := boss.duplicate()
		_check(boss.cast_state == "resolved" and Tactics.tick_cast(boss, 10.0) == "" and boss == after, "第 %d 波技能只结算一次" % wave)
	var legacy := {"kind": "boss", "armor_left": 1}
	_check(Tactics.tick_cast(legacy, 10.0) == "" and not legacy.has("cast_state"), "旧档首领无新增读条")

func _start(wave: int) -> void:
	game._start_new_game("storm_oath", false)
	game.rng.seed = 17
	game.phase = game.Phase.PREP
	game.wave = wave
	game._refresh_wave_preview()
	game._start_wave()

func _reload() -> bool:
	game._save_run_checkpoint()
	game.enemies.clear()
	game.spawn_queue.clear()
	return _check(game._load_run_save() and not game.enemies.is_empty(), "重读战斗现场")

func _start_runners() -> bool:
	_start(4)
	# 保留三只原队列中的捷径怪，一只在场，两只排队。提高首只血量以测完封路后的移动。
	for i in range(game.spawn_queue.size() - 1, -1, -1):
		if not game.spawn_queue[i].has("shortcut_entry"):
			game.spawn_queue.remove_at(i)
	if not _check(game.spawn_queue.size() == 3, "经典第 4 波实际标记三只怪"):
		return false
	for i in range(3):
		game.spawn_queue[i].delay = 15.0 * i
	game.spawn_queue[0].hp = 1000.0
	game._update_battle(0.05)
	return _check(game.enemies.size() == 1 and game.enemies[0].get("shortcut_entry") == 5 and game.enemies[0].get("shortcut_exit") == 8, "捷径标记随敌人入场")

func _test_route_live() -> void:
	if not _start_runners():
		return
	var runner: Dictionary = game.enemies[0]
	var entry: Vector2i = game.U_ROAD_CELLS[5]
	runner.road_prog = 4.98
	game.grid_traps[entry] = {"id": "spike_trap"}
	game._update_battle(0.05)
	_check(not game.grid_traps.has(entry) and runner.hp < 1000.0 and not runner.get("shortcut_sealed", false), "自动触发伤害但不封路")
	for frame in range(150):
		game._update_battle(0.05)
		if runner.get("shortcut_used", false):
			break
	_check(runner.get("shortcut_used", false) and runner.road_prog >= 8.0 and runner.road_prog < 8.2, "自动触发后仍能通过断桥")
	if not _reload():
		return
	runner = game.enemies[0]
	runner.road_prog = 5.51
	game._update_battle(0.05)
	_check(runner.get("shortcut_used", false) and runner.road_prog < 6.0, "重读后击退不再传送")

func _test_seal_live() -> void:
	if not _start_runners():
		return
	var runner: Dictionary = game.enemies[0]
	var entry: Vector2i = game.U_ROAD_CELLS[5]
	runner.road_prog = 4.4
	runner.pos = game._road_pos_at_progress(4.4)
	game.grid_traps[entry] = {"id": "spike_trap"}
	_check(game._try_swipe_detonate_at(game._cell_center(entry)) and runner.get("shortcut_sealed", false), "入口金环期间手动引爆封路")
	if not _reload():
		return
	runner = game.enemies[0]
	_check(runner.get("shortcut_sealed", false) and game.spawn_queue.size() == 2 and game.spawn_queue.all(func(item): return item.get("shortcut_sealed", false)), "重读后在场与未出场敌人保持封路")
	runner.road_prog = 5.51
	runner.root = 0.0
	game.spawn_queue[0].delay = 0.0
	game._update_battle(0.05)
	_check(runner.road_prog > 5.52 and runner.road_prog < 6.0 and game.enemies.size() == 2 and game.enemies[1].get("shortcut_sealed", false), "当前与后续敌人改走原路")

func _test_boss_live() -> void:
	for strategy in ["timeout", "perfect", "regular", "mythic"]:
		_start(3)
		for i in range(game.spawn_queue.size() - 1, -1, -1):
			if game.spawn_queue[i].kind != "boss":
				game.spawn_queue.remove_at(i)
		if not _check(game.spawn_queue.size() == 1, "经典第三波保留首领"):
			return
		game.spawn_queue[0].delay = 0.0
		game._update_battle(0.25)
		var boss: Dictionary = game._find_active_boss()
		if not _check(boss.get("cast_state") == "charging", "首领入场读条"):
			return
		var remaining: float = boss.cast_left
		if not _reload():
			return
		boss = game._find_active_boss()
		_check(is_equal_approx(boss.get("cast_left", -1.0), remaining) and remaining < 3.6, "读档保留剩余施法时间")
		if strategy == "perfect":
			var cell: Vector2i = game.U_ROAD_CELLS[0]
			game.grid_traps[cell] = {"id": "spike_trap"}
			_check(game._try_swipe_detonate_at(game._cell_center(cell)), "首领脚下手动引爆")
		elif strategy in ["regular", "mythic"]:
			# 双夜枭与星界先知共用外观，二星普攻都应能及时打断铁壁。
			var pair := Cards.resolve_fusion("owl", "stag" if strategy == "mythic" else "owl")
			game.grid_units[Vector2i(1, 1)] = {"id": pair.visual_id, "fusion": pair, "cd": 0.0}
		for frame in range(80):
			game._update_battle(0.05)
		var expected := "resolved" if strategy == "timeout" else "interrupted"
		_check(boss.get("cast_state") == expected and boss.armor_left == (5 if strategy == "timeout" else 0), "铁壁结算 " + strategy)
		if not game.grid_units.is_empty():
			continue
		boss.armor_left = 1
		if not _reload():
			return
		for frame in range(80):
			game._update_battle(0.05)
		boss = game._find_active_boss()
		_check(boss.get("cast_state") == expected and boss.get("armor_left") == 1, "读档不重放铁壁 " + expected)

func _test_draft() -> void:
	var pool: Array[String] = ["eye", "hourglass", "keys", "crown", "serpent", "bell"]
	_check(Tactics.draft(pool) == ["eye", "crown", "bell"], "三系齐全时保留每系最靠前的一件")
	pool.pop_back()
	_check(Tactics.draft(pool) == ["eye", "crown", "hourglass"], "仅有两系时从候补补满三件")
	_start(3)
	game._finish_wave()
	var options: Array = game.relic_choices
	_check(options.size() == 3 and options.all(func(id): return id not in game.relics), "首领后赐福提供三件未拥有的遗物")
	for family in ["长明", "破阵", "烬火"]:
		_check(Tactics.family_count(game.relic_choices, family) == 1, "首领赐福包含 " + family)

func _test_sunder() -> void:
	_start(3)
	_check(not game._has_resonance("破阵"), "一件衔尾蛇不触发破阵")
	game.relics.assign(["serpent", "crown"])
	for i in range(game.spawn_queue.size() - 1, -1, -1):
		if game.spawn_queue[i].kind != "boss":
			game.spawn_queue.remove_at(i)
	if not _check(game.spawn_queue.size() == 1, "破阵保留第三波首领"):
		return
	game.spawn_queue[0].delay = 0.0
	# 先让铁壁结算至五层，保证首击之后还能区分破一层或两层。
	for frame in range(76):
		game._update_battle(0.05)
	var boss: Dictionary = game._find_active_boss()
	if not _check(boss.get("armor_left") == 5, "铁壁完成后仍可触发破阵"):
		return
	var post := Vector2i(1, 1)
	var pair := Cards.resolve_fusion("owl", "owl")
	game.grid_units[post] = {"id": pair.visual_id, "fusion": pair, "cd": 0.0}
	game._update_battle(0.05)
	_check(boss.armor_left == 3 and boss.get("sunder_used", false), "破阵二星首击破两层甲")
	if not _reload():
		return
	game.grid_units[post].cd = 0.0
	game._update_battle(0.05)
	_check(game._has_resonance("破阵") and game._find_active_boss().get("armor_left") == 2, "读档后第二击只破一层")

func _test_lights() -> void:
	_start(8)
	game.relics.assign(["compass", "chalice"])
	for post in [Lantern.GUARD_CELLS_LEFT[0], Lantern.GUARD_CELLS_GATE[0]]:
		game.grid_units[post] = {"id": "owl", "cd": 100.0}
	# 同步两路来犬，每次放入各路一只，首轮照明后立即重读。
	var arrivals: Array[Dictionary] = []
	var left: Array = game.spawn_queue.filter(func(item): return item.get(Lantern.KEY_LANE) == Lantern.LANE_LEFT)
	var gate: Array = game.spawn_queue.filter(func(item): return item.get(Lantern.KEY_LANE) == Lantern.LANE_GATE)
	if not _check(left.size() == 3 and gate.size() == 3, "第八波每路三只窃灯犬"):
		return
	for i in range(3):
		for dog in [left[i], gate[i]]:
			dog.delay = 10.0
			arrivals.append(dog)
	game.spawn_queue.assign(arrivals)
	for i in range(3):
		if not _check(game.spawn_queue.size() >= 2, "待出场窃灯犬数量正确"):
			return
		game.spawn_queue[0].delay = 0.0
		game.spawn_queue[1].delay = 0.0
		game._update_battle(0.05)
		var lit: Array = game.enemies.filter(Lantern.is_enemy_revealed_raider)
		var expected := mini(i + 1, 2)
		for lane in [Lantern.LANE_LEFT, Lantern.LANE_GATE]:
			var lane_lit: Array = lit.filter(func(dog): return dog[Lantern.KEY_LANE] == lane)
			_check(lane_lit.size() == expected, "%s第 %d 轮累计照亮 %d 只" % [lane, i + 1, expected])
		if i == 0 and not _reload():
			return

func _test_embers() -> void:
	if not _start_runners():
		return
	game.relics.assign(["hourglass", "keys"])
	var cell: Vector2i = game.U_ROAD_CELLS[1]
	var center: Vector2 = game._cell_center(cell)
	# 除去连锁倍率，逐击比较尖刺阵自身 35% 易伤和完美封蜡倍率。
	for i in range(3):
		var target: Dictionary = game.enemies[0]
		target.pos = center
		game.grid_traps[cell] = {"id": "spike_trap"}
		game.chain_count = 0
		var hp: float = target.hp
		var mana: int = game.mana
		var perfect := i != 2
		if perfect:
			_check(game._try_swipe_detonate_at(center), "烬火完美引爆")
		else:
			game._trigger_trap(cell, target)
		var hits := 3 - i
		var damage := float(Cards.CARDS.spike_trap.dmg) * 1.35 * (1.35 if perfect else 1.0)
		_check(is_equal_approx(hp - target.hp, hits * damage), "沙漏叠加烬火，第 %d 张触发 %d 次" % [i + 1, hits])
		_check(game.mana == mana + int(perfect), "多发不重复结算完美回灵")
		if i == 0 and not _reload():
			return

func _test_adventure() -> void:
	var data: Dictionary = game.adventure_store.snapshot()
	data.bridge.solved = true
	if not _check(game.adventure_store.commit(data) and game._start_vera_gate_encounter(false), "冒险进入旧约门廊"):
		return
	game.wave = 2
	game._refresh_wave_preview()
	game._start_wave()
	_check_adventure_queue("门廊")
	game._exit_vera_gate_to_story(false)
	if not _check(game._start_ash_bridge_encounter(false), "冒险进入灰烬桥"):
		return
	game.wave = 2
	game._refresh_wave_preview()
	game._start_wave()
	_check_adventure_queue("灰烬桥")

func _check_adventure_queue(label: String) -> void:
	_check(not game.spawn_queue.is_empty() and game.spawn_queue.all(func(item): return not item.has("shortcut_entry") and not item.has("cast_state")), label + "无捷径与读条")
	var original: Array = game.relics.duplicate()
	game.relics.assign(["crown", "serpent", "bell", "compass", "keys", "eye"])
	_check(not game._has_resonance("破阵") and not game._has_resonance("长明") and not game._has_resonance("烬火"), label + "不触发经典羁绊")
	game.relics.assign(original)

func _test_boss_entry() -> void:
	for w in [5, 8, 10]:
		for sealed in [false, true]:
			_start(w)
			var route := Tactics.shortcut(w)
			var entry: Vector2i = game.U_ROAD_CELLS[route.entry]
			if sealed:
				# 保留真实首领队列，用一只临近的敌人触发完美封路窗口。
				game.spawn_queue[0].delay = 0.0
				game._update_battle(0.01)
				var pos: Vector2 = game._cell_center(entry)
				game.enemies[0].pos = pos
				game.grid_traps[entry] = {"id": "spike_trap"}
				_check(game._try_swipe_detonate_at(pos), "第%d波完美引爆" % w)
				game._save_run_checkpoint()
				_check(game._load_run_save(), "第%d波封口读档" % w)
			game.enemies.clear()
			for i in range(game.spawn_queue.size() - 1, -1, -1):
				if game.spawn_queue[i].kind not in ["boss", "boss_final"]:
					game.spawn_queue.remove_at(i)
			game.spawn_queue[0].delay = 0.0
			game._update_battle(0.01)
			var boss: Dictionary = game._find_active_boss()
			var start := -0.22 if sealed else float(route.exit)
			_check(absf(float(boss.road_prog) - start) < 0.02, "首领入口与封路一致 %d / %s" % [w, sealed])

func _test_impact_timing() -> void:
	for limited in [false, true]:
		for lethal in [false, true]:
			_start(1)
			game.reduced_motion = limited
			game.vfx.reduced_motion = limited
			game.vfx.foes.sync(false, Vector2.ZERO, limited)
			game.spawn_queue.resize(1)
			game.spawn_queue[0].delay = 0.0
			game.spawn_queue[0].hp = 10.0 if lethal else 300.0
			game._update_battle(0.01)
			var enemy: Dictionary = game.enemies[0]
			var before: float = enemy.hp
			var kills: int = game.total_kills
			game.hitstop_timer = 0.0
			game.grid_units[Vector2i(1, 0)] = {"id":"wolf", "cd":0.0, "kick":0.0, "recoil":Vector2.ZERO, "flash":0.0}
			game._update_battle(0.01)
			_check(enemy.hp < before and game.total_kills == kills + int(lethal), "命中前逻辑只结算一次")
			game.vfx.update(0.08,0.08,720,1280)
			_check(game.vfx.pending_visual(enemy).get("hp", -1) == before and game.vfx.foes.pose(enemy) == Vector4.ZERO and game.hitstop_timer == 0, "飞行时保留命中前画面")
			if lethal:
				_check(game._closing_wave() and game.vfx.foes.finishing(), "末击等待弹道和余烬")
			game.vfx.update(0.06,0.06,720,1280)
			_check(game.vfx.pending_visual(enemy).is_empty(), "抵达后释放表现快照")
			if lethal:
				_check((game.hitstop_timer > 0) == (not limited), "致死命中只在普通模式停顿")
				game.vfx.update(0.7,0.7,720,1280)
				_check(not game.vfx.foes.finishing() and game.total_kills == kills + 1, "末击消散且没有重复击杀")
			else:
				var pose: Vector4 = game.vfx.foes.pose(enemy)
				_check((pose.x == 0 and pose.y == 0) == limited, "减弱动态关闭受击位移")
	game.vfx.foes.sync(false, Vector2.ZERO, false)
