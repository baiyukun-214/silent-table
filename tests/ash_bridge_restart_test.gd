extends SceneTree
## 两个独立进程分别验证调查、第一波和第二波续战。命令见 docs/ADVENTURE_M6_RESULT.md。
var game
var view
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

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["write", "read"] or not args[1].is_valid_int():
		quit(2)
		return
	var folder := "/tmp/silent_table_bridge_" + args[1]
	if args[0] == "write" and DirAccess.make_dir_absolute(folder) != OK:
		quit(2)
		return
	if args[0] == "read" and not FileAccess.file_exists(folder.path_join("adventure.json")):
		quit(2)
		return
	print("M6 ", args[0], " PID=", OS.get_process_id(), " ", folder)
	var main: GDScript = load("res://scripts/main.gd")
	for kind in ["adventure", "run", "meta"]:
		main.set("override_" + kind + "_save_path", folder.path_join(kind + ".json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	store = game.adventure_store
	view = game.ash_bridge_view
	game._enter_ash_bridge()
	if args[0] == "write":
		await _investigate()
	else:
		await _resume()
	game.queue_free()
	await process_frame
	print("M6 ", args[0], " ", passed, " PASSED, ", failed, " FAILED")
	quit(1 if failed else 0)

func _tap(id: String) -> void:
	await process_frame
	await process_frame
	for hit in view.get_hit_items():
		if hit.id == id:
			var point: Vector2 = hit.rect.get_center()
			view.handle_pointer_down(point)
			view.handle_pointer_up(point)
			return
	_check(false, "找不到操作 " + id)

func _advance() -> void:
	for i in range(4000):
		if game.phase != game.Phase.BATTLE or not game._vera_end_modal.is_empty():
			return
		game._update_battle(0.05)
		game.vfx.update(0.05, 0.05, 720.0, 1280.0)
	_check(false, "战斗未能结束")

func _investigate() -> void:
	store.simulate_write_fail = true
	await _tap("fire")
	_check(store.bridge().clues.is_empty(), "未写入的线索不能生效")
	store.simulate_write_fail = false
	for id in ["arch", "fire", "clock", "clock", "puzzle", "arch", "clock", "fire"]:
		await _tap(id)
	_check(not store.bridge().solved and store.bridge().clues.size() == 3, "顺序有误，线索不丢失也不重复")
	for id in ["fire", "clock", "arch"]:
		await _tap(id)
	_check(store.bridge().solved and not store.has_card("time_snare"), "解谜后解锁守桥")
	await _tap("start")
	_check(game.battle_context == "ash_bridge" and game.phase == game.Phase.PREP, "备战出发")
	game._try_play_card(0, Vector2i(1, 1))
	game._try_play_card(0, Vector2i(3, 3))
	game._try_play_card(0, Vector2i(2, 4))
	game._start_wave()
	_advance()
	_check(game.phase == game.Phase.PREP and game.wave == 2, "自然进入第二波")
	game._try_play_card(game.hand.find("spike_trap"), Vector2i(2, 5))
	_check(game.grid_traps.has(Vector2i(2, 5)) and game._save_ash_bridge_checkpoint(), "桥拱布阵存档")
	game._exit_ash_bridge_to_chronicle()
	_check(store.set_active_deck("B").ok, "换到 B")

func _resume() -> void:
	_check(store.bridge().solved and store.active_deck_id() == "B", "读取已解谜状态及 B 组")
	var before: Dictionary = store.data.bridge_battle.duplicate(true)
	await _tap("restart")
	await _tap("cancel")
	_check(store.data.bridge_battle == before, "取消重开保留 A")
	await _tap("resume")
	var actual: Dictionary = JSON.parse_string(JSON.stringify(game._serialize_ash_bridge_checkpoint()))
	_check(actual == before and actual.active_deck == "A" and game.wave == 2, "手牌、牌序、棋盘、成长、随机数完整恢复")
	game._start_wave()
	store.simulate_write_fail = true
	for i in range(9):
		game._update_battle(0.05)
	_check(not game.grid_traps.has(Vector2i(2, 5)), "猎犬从底边桥拱触发暗牌")
	_advance()
	_check(game._vera_end_modal.get("kind") == "write_fail" and not store.has_card("time_snare"), "结算失败未发卡")
	store.simulate_write_fail = false
	game._vera_fail_hit_cache.clear()
	game._vera_fail_hit_cache.append({"id": "retry_win_save", "rect": Rect2(10, 10, 50, 50)})
	game._handle_vera_gate_modal_click(Vector2(30, 30))
	_check(game.phase == game.Phase.ASH_BRIDGE and store.data.bridge_battle == null, "重试进入桥结算页")
	_check(store.has_card("time_snare") and store.data.xp == 60 and store.data.repair_materials == 1, "奖励到账一次")
	await _tap("story")
	await _tap("cancel")
	_check(not store.vera().gate_won and not store.vera().echo_ready, "未污染门廊结局")
	game._start_ash_bridge_encounter(false)
	game._start_wave()
	_advance()
	game._start_wave()
	_advance()
	_check(game._vera_end_modal.get("kind") == "defeat" and store.data.xp == 60, "空场守桥失败，无重复奖励")
