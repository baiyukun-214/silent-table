extends SceneTree
## M6 成长与跨关隔离。奖励测试使用存档接口，伤害测试由实际出牌和战斗循环结算。
const Store = preload("res://scripts/adventure/adventure_store.gd")
const Bridge = preload("res://scripts/adventure/ash_bridge.gd")
const Cards = preload("res://scripts/data/card_data.gd")
var folder := ""
var game
var store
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

func _write(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_check(false, "无法创建隔离样本 " + path)
		return
	file.store_string(JSON.stringify(data))
	file.close()

func _run() -> void:
	folder = "/tmp/silent_table_m6_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(folder) != OK:
		printerr("无法创建测试目录")
		quit(2)
		return
	print("M6 isolated dir ", folder)
	var main_script: GDScript = load("res://scripts/main.gd")
	for kind in ["adventure", "run", "meta"]:
		main_script.set("override_" + kind + "_save_path", folder.path_join(kind + ".json"))
	_test_old_saves()
	for bridge_first in [true, false]:
		_test_reward_order(bridge_first)

	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	store = game.adventure_store
	# 预置经典档，在两关执行真实出牌、续战和存盘入口后逐字节比较。
	var run_path := folder.path_join("run.json")
	var meta_path := folder.path_join("meta.json")
	var run: Dictionary = game._run_save_payload()
	run["phase"] = game.Phase.PREP
	_write(run_path, run)
	_write(meta_path, {"version": 1, "highest_wave": 5})
	var run_before := FileAccess.get_file_as_bytes(run_path)
	var meta_before := FileAccess.get_file_as_bytes(meta_path)
	await _test_two_encounters()
	_check(game._current_max_hp() == 4000 and game._adventure_damage_mult() == 1.0, "经典属性未受成长影响")
	_check(FileAccess.get_file_as_bytes(run_path) == run_before, "十波进度字节不变")
	_check(FileAccess.get_file_as_bytes(meta_path) == meta_before, "经典永久档字节不变")
	game.queue_free()
	await process_frame
	print("M6 Ash Bridge: %d PASSED, %d FAILED" % [passed, failed])
	quit(1 if failed else 0)

func _test_old_saves() -> void:
	for version in [1, 2]:
		var old := Store.make_default_data()
		for key in ["bridge", "bridge_battle", "box_rank"]:
			old.erase(key)
		old.version = version
		old.xp = 60
		old.repair_materials = 1
		old.claimed = ["vera.gate.first_win", "vera.stag"]
		old.vera.replace_slot = 2
		old.active_battle = {"battle_id": "vera_gate", "wave": 2, "hand": ["owl"], "draw_pile": [], "discard_pile": []}
		if version == 1:
			old.erase("decks")
		else:
			old.active_deck = "B"
		var s := Store.new(folder.path_join("v%d.json" % version))
		_write(s.save_path, old)
		_check(s.load_store() and s.has_card("stag") and not s.has_card("time_snare"), "旧档卡牌 v%d" % version)
		_check(s.get_deck("A")[2] == "stag" if version == 1 else s.active_deck_id() == "B", "旧档编队 v%d" % version)
		_check(s.data.bridge_battle == null and not s.bridge().won and s.data.box_rank == 0, "旧档桥与牌匣初始值")
		_check(s.data.active_battle.wave == 2 and s.data.xp == 60 and s.data.repair_materials == 1, "旧档保留第二波和首胜")

func _test_reward_order(bridge_first: bool) -> void:
	var s := Store.new(folder.path_join("order_%s.json" % str(bridge_first)))
	var start := s.snapshot()
	start.bridge.solved = true
	_check(s.commit(start) and Bridge.stats(s.data).power == 1000, "初始战力")
	if not bridge_first:
		_check(s.claim_gate_victory(false).first_win and not s.has_card("time_snare"), "门廊先通不送沙网")
	var before := s.snapshot()
	var bytes := FileAccess.get_file_as_bytes(s.save_path)
	s.simulate_write_fail = true
	_check(not s.claim_bridge_victory().ok and s.data == before, "桥结算失败不提前发奖")
	_check(FileAccess.get_file_as_bytes(s.save_path) == bytes, "桥结算失败原档不变")
	s.simulate_write_fail = false
	_check(s.claim_bridge_victory().first_win and s.bridge().won and s.has_card("time_snare"), "重试获得时停沙网")
	_check(s.data.xp == before.xp + 60 and s.data.repair_materials == before.repair_materials + 1, "灰烬桥首胜增量")
	if bridge_first:
		_check(not s.repair_box().ok and s.data.repair_materials == 1, "单份材料不能修复")
		_check(s.claim_gate_victory(false).first_win and s.bridge().won, "桥先通后再通门廊")
	_check(s.load_store() and s.data.xp == 120 and s.data.repair_materials == 2, "两关奖励持久化")
	var stats := Bridge.stats(s.data)
	_check(stats.level == 2 and stats.max_hp == 4040 and stats.power == 1005, "升级战力")
	before = s.snapshot()
	bytes = FileAccess.get_file_as_bytes(s.save_path)
	s.simulate_write_fail = true
	_check(not s.repair_box().ok and s.data == before, "修复保存失败不扣材料")
	_check(FileAccess.get_file_as_bytes(s.save_path) == bytes, "修复保存失败原档不变")
	s.simulate_write_fail = false
	_check(s.repair_box().ok and s.load_store() and s.data.box_rank == 1 and s.data.repair_materials == 0, "修复耗两份材料")
	_check(Bridge.stats(s.data).power == 1015 and not s.repair_box().ok, "修复后战力与防重复扣费")
	var again := s.claim_bridge_victory()
	var gate := s.claim_gate_victory(false)
	_check(again.ok and gate.ok and not again.first_win and not gate.first_win, "重复通关")
	_check(s.data.xp == 120 and s.data.repair_materials == 0 and s.data.owned_cards.count("time_snare") == 1, "无重复奖励")

func _test_two_encounters() -> void:
	_check(not game._start_ash_bridge_encounter(false), "未解谜不能出战")
	var ready_data: Dictionary = store.snapshot()
	ready_data.bridge.solved = true
	_check(store.commit(ready_data) and game._start_vera_gate_encounter(false), "先留一份门廊进度")
	var gate_save: Dictionary = store.data.active_battle.duplicate(true)
	game._exit_vera_gate_to_story(false)
	_check(game._start_ash_bridge_encounter(false) and game.hp == 4000, "初次登桥")
	_check(store.data.active_battle == gate_save, "桥不覆盖门廊")
	game._exit_ash_bridge_to_chronicle()
	_check(store.claim_bridge_victory().first_win and store.data.active_battle == gate_save, "桥结算只清自己的快照")
	await _equip_snare(false)
	_check(store.claim_stag_witness("vera").ok, "取得三眼鹿")
	await _equip_snare(true)
	_check(game._start_ash_bridge_encounter(false) and game.hand.has("time_snare"), "重战带入新卡")
	var bridge_save: Dictionary = store.data.bridge_battle.duplicate(true)
	game._exit_ash_bridge_to_chronicle()
	_check(game._start_vera_gate_encounter(true) and not game.hand.has("time_snare"), "旧门廊保留旧起手")
	_check(store.data.bridge_battle == bridge_save, "门廊不覆盖桥")
	game._exit_vera_gate_to_story(false)
	_check(store.claim_gate_victory(false).first_win and store.data.bridge_battle == bridge_save, "门廊结算只清自己的快照")
	_check(store.repair_box().ok and store.load_store() and Bridge.stats(store.data).power == 1015, "局外完成升级修复")
	_check(game._start_ash_bridge_encounter(true), "恢复成长前的桥")
	_check(game._current_max_hp() == 4000 and game._adventure_damage_mult() == 1.0, "旧战不追溯套用局外成长")
	game._save_run_checkpoint()
	game._save_meta_save()
	game._exit_ash_bridge_to_chronicle()
	_check(game._start_vera_gate_encounter(false) and game.hp == 4040 and game._current_max_hp() == 4040, "新门廊获得道心上限")
	_check(game.hand == ["owl", "wolf", "time_snare", "spike_trap"], "新门廊带入编辑器保存的起手")
	_test_damage()
	game._exit_vera_gate_to_story(false)

func _equip_snare(has_stag: bool) -> void:
	game._open_adventure_deck_editor(game.Phase.ARCHIVE, false)
	var ed = game.adventure_deck_editor
	ed.set_drawer_open(true)
	await process_frame
	await process_frame
	var items := {}
	for hit in ed.get_hit_items():
		if hit.id == "pick_card":
			items[hit.payload.card_id] = hit
	_check(items.size() == 11 and items.has("fusion_pact") and items.has("stag") and items.has("time_snare"), "收藏十一张均有热区")
	if items.has("stag") and items.has("time_snare"):
		_check(items.stag.payload.has("inspect_card") == has_stag, "鹿锁定状态与收藏匹配")
		ed.select_slot(2)
		if not has_stag:
			var lock_pos: Vector2 = items.stag.rect.get_center()
			ed.handle_pointer_down(lock_pos)
			ed.handle_pointer_up(lock_pos)
			_check(ed.get_editor_state().feedback_text == "残章 · 被划去的名字", "锁鹿提示可点击")
		var pos: Vector2 = items.time_snare.rect.get_center()
		ed.handle_pointer_down(pos)
		ed.handle_pointer_up(pos)
		_check(ed.get_editor_state().draft[2] == "time_snare" and ed.save_current_draft(true), "点击沙网并保存草稿")
	ed.confirm_discard_and_close()

func _test_damage() -> void:
	# 只调整首怪生命以承受暗牌和普通攻击，沿用真实入场、寻敌、踩牌、伤害管线。
	game._try_play_card(game.hand.find("owl"), Vector2i(1, 1))
	game._try_play_card(game.hand.find("time_snare"), Vector2i(0, 0))
	_check(game.mana == 4 and game.grid_traps.has(Vector2i.ZERO), "夜枭和沙网各耗两点灵气")
	game._start_wave()
	if game.spawn_queue.is_empty():
		_check(false, "门廊缺少首怪")
		return
	game.spawn_queue[0]["hp"] = 1000.0
	for step in range(100):
		game._update_battle(0.05)
		if not game.enemies.is_empty() and not game.grid_traps.has(Vector2i.ZERO) and game.grid_units.get(Vector2i(1, 1), {}).get("mp", 0) == 1:
			break
	if game.enemies.is_empty():
		_check(false, "首怪未入场")
		return
	var enemy: Dictionary = game.enemies[0]
	_check(enemy.root > 0 and enemy.freeze > 0 and is_equal_approx(enemy.vuln, 1.25), "沙网命中、定身、易伤")
	for source in ["owl", "time_snare"]:
		var damage := float(game.damage_by_guard.get(source, 0.0))
		_check(is_equal_approx(damage, float(Cards.CARDS[source].dmg) * 1.02 * 1.25), "实战伤害只加成一次 " + source)
	var expected := (float(Cards.CARDS.time_snare.dmg) + float(Cards.CARDS.owl.dmg)) * 1.02 * 1.25
	_check(is_equal_approx(1000.0 - float(enemy.hp), expected), "沙网和夜枭各获得一次 2% 伤害加成")
