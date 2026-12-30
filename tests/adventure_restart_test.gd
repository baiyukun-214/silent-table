extends SceneTree
## M5 跨进程测试。用同一个唯一数字编号先运行 write 再运行 read，详见 ADVENTURE_M5_RESULT.md。
const Deck = preload("res://scripts/adventure/adventure_deck.gd")
const RNG_STATE := 7833949271568236523
var game
var store
var failed := 0
var passed := 0

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("[FAIL] ", label)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["write", "read"] or not args[1].is_valid_int():
		printerr("参数应为 -- write 或 -- read，后接同一数字编号")
		quit(2)
		return
	var folder := "/tmp/silent_table_m5_restart_" + args[1]
	var expected_path := folder.path_join("expected.json")
	if args[0] == "write":
		if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_absolute(folder) != OK:
			printerr("请为本轮测试使用新的编号")
			quit(2)
			return
	elif not FileAccess.file_exists(expected_path):
		printerr("缺少首个进程的记录")
		quit(2)
		return
	print("M5 ", args[0], " PID=", OS.get_process_id(), " ", folder)
	var main_script: GDScript = load("res://scripts/main.gd")
	for kind in ["adventure", "run", "meta"]:
		main_script.set("override_" + kind + "_save_path", folder.path_join(kind + ".json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	store = game.adventure_store
	if args[0] == "write":
		_write_checkpoint(expected_path)
	else:
		await _resume_and_retry(expected_path)
	game.queue_free()
	await process_frame
	print("M5 ", args[0], " ", passed, " PASSED, ", failed, " FAILED")
	quit(1 if failed else 0)

func _play_wave(fail_settlement: bool = false) -> void:
	game._start_wave()
	_check(game.phase == game.Phase.BATTLE, "进入战斗")
	store.simulate_write_fail = fail_settlement
	for step in range(5000):
		if game.phase != game.Phase.BATTLE or not game._vera_end_modal.is_empty():
			return
		game._update_battle(0.05)
		game.vfx.update(0.05, 0.05, 720.0, 1280.0)
	_check(false, "推进超时")

func _write_checkpoint(path: String) -> void:
	# 预置已获得羁绊的玩家，以便验证使用次数。首次获得在 adventure_deck_test 中独立验证。
	_check(store.claim_stag_witness("vera").ok and store.claim_proofread_bond().ok, "建立样本")
	_check(store.save_deck("A", Deck.echo_template(), true).ok, "应用星轨回响")
	_check(game._start_vera_gate_encounter(false), "从 A 开战")
	game._try_play_card(0, Vector2i(1, 1))
	game._try_play_card(game.hand.find("stag"), Vector2i(1, 1))
	game._try_play_card(game.hand.find("spike_trap"), Vector2i(0, 0))
	_play_wave()
	_check(game.phase == game.Phase.PREP and game.wave == 2 and game.vera_deck_meta.echo_hit, "触发追射进入第二波")
	_check(game._apply_vera_proofread_with_save(true), "第二波使用校勘")
	game.rng.state = RNG_STATE
	_check(game._save_vera_active_battle_checkpoint(), "保存第二波")
	var expected: Dictionary = game._serialize_vera_battle_checkpoint()
	game._exit_vera_gate_to_story(false)
	var deck_b: Array = store.get_deck("B")
	deck_b[2] = "chain_fuse"
	deck_b[3] = "spike_trap"
	_check(store.save_deck("B", deck_b, true).ok, "编辑 B 并设为出战")
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null, "创建比对文件")
	if file != null:
		file.store_string(JSON.stringify(expected))
		file.close()

func _resume_and_retry(path: String) -> void:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(store.active_deck_id() == "B", "当前选择 B")
	_check(game._start_vera_gate_encounter(true), "恢复 A 战斗")
	# 将内存侧普通数值与 JSON 读出的数值统一，再逐项比对。大整数另作原值校验。
	var restored: Dictionary = JSON.parse_string(JSON.stringify(game._serialize_vera_battle_checkpoint()))
	for key in expected:
		_check(restored.has(key) and restored[key] == expected[key], "恢复 " + str(key))
	_check(game.grid_units.get(Vector2i(1, 1), {}).get("id") == "prophet", "先知仍在内坛")
	_check(game.rng.state == RNG_STATE and game.vera_deck_meta.proofread_used, "随机序列与校勘次数")
	game._exit_vera_gate_to_story(false)
	_check(game._start_vera_gate_encounter(false) and game.hand == ["knight", "knight", "chain_fuse", "spike_trap"], "新战使用 B")
	game._try_play_card(0, Vector2i(1, 1))
	game._try_play_card(0, Vector2i(3, 1))
	game._try_play_card(game.hand.find("spike_trap"), Vector2i(0, 0))
	game._try_play_card(game.hand.find("chain_fuse"), Vector2i(0, 1))
	_play_wave()
	_check(game.phase == game.Phase.PREP and game.wave == 2, "重甲方案守过第一波")
	_play_wave(true)
	_check(game._vera_end_modal.get("kind") == "write_fail" and int(store.data.xp) == 0, "结算写盘失败未发奖")
	for frame in range(180):
		await process_frame
	_check(game._vera_end_modal.get("kind") == "write_fail" and int(store.data.xp) == 0 and game.phase == game.Phase.BATTLE, "等待后仍可重试")
	store.simulate_write_fail = false
	# 无头环境没有渲染按钮，提供按钮热区，走原来的点击处理。
	game._vera_fail_hit_cache.clear()
	game._vera_fail_hit_cache.append({"id": "retry_win_save", "rect": Rect2(10, 10, 50, 50)})
	game._handle_vera_gate_modal_click(Vector2(30, 30))
	_check(store.vera().node == "normal" and game.phase == game.Phase.VERA_STORY, "重甲方案进入普通结局")
	_check(int(store.data.xp) == 60 and int(store.data.repair_materials) == 1 and store.data.active_battle == null, "仅发一份首胜奖励")
	_check(game._start_vera_gate_encounter(false), "重新开战验证失败提示")
	game._start_wave()
	game._take_core_damage(game.hp)
	for frame in range(180):
		await process_frame
	_check(game._vera_end_modal.get("kind") == "defeat" and store.data.active_battle == null, "失败弹层保持，旧快照已清理")
	_check(int(store.data.xp) == 60 and int(store.data.repair_materials) == 1, "失败未重复发奖")
