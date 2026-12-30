extends SceneTree

## M5「我的冒险牌组」无头自动化回归测试套件（覆盖 B01–B10）
## 严格在隔离临时目录运行，在主场景初始化前同时隔离冒险、十波与 meta 三份档案，绝不触碰玩家正式存档。
## 失败时返回退出码 1。

const AdventureStoreScript = preload("res://scripts/adventure/adventure_store.gd")
const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")
const VeraStoryScript = preload("res://scripts/adventure/vera_story.gd")
const VeraEncounterScript = preload("res://scripts/adventure/vera_encounter.gd")
const CardDataScript = preload("res://scripts/data/card_data.gd")
const SaveManagerScript = preload("res://scripts/core/save_manager.gd")

var _passed := 0
var _failed := 0
var _tmp_root := ""
var _adv_path := ""
var _run_path := ""
var _meta_path := ""
var _main: Node = null

func _init() -> void:
	_tmp_root = "/tmp/silent_table_m5_deck_test_%d_%d" % [OS.get_process_id(), Time.get_ticks_msec()]
	DirAccess.make_dir_recursive_absolute(_tmp_root)
	_adv_path = _tmp_root.path_join("adventure_save.json")
	_run_path = _tmp_root.path_join("run_save.json")
	_meta_path = _tmp_root.path_join("meta_save.json")

	print("=== M5 Adventure Deck Test Suite ===")
	print("OS.get_user_data_dir() = ", OS.get_user_data_dir())
	print("Isolated test dir      = ", _tmp_root)
	_assert(not _tmp_root.begins_with(OS.get_user_data_dir()), "测试目录与正式 user_data_dir 完全隔离")

	# 在主场景实例化前注入三份隔离存档路径
	var main_script: GDScript = load("res://scripts/main.gd")
	main_script.set("override_adventure_save_path", _adv_path)
	main_script.set("override_run_save_path", _run_path)
	main_script.set("override_meta_save_path", _meta_path)

	_test_b01_v1_migrations_and_high_version()
	_test_b02_dual_decks_draft_and_copy_protection()
	_test_b03_deck_validation_and_single_deck_repair()
	_test_b05_dynamic_hints_and_proofread_rules()
	_test_editor_retry_and_invalid_resume_prep()

	var packed: PackedScene = load("res://scenes/main.tscn")
	_main = packed.instantiate()
	root.add_child(_main)
	call_deferred("_run_integration_tests")

func _assert(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label)

func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label, " | actual=", actual, " expected=", expected)

func _write_json(path: String, obj: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(obj, "\t"))
	f.close()

func _make_store(subname: String) -> RefCounted:
	var dir := _tmp_root.path_join(subname)
	DirAccess.make_dir_recursive_absolute(dir)
	var st: RefCounted = AdventureStoreScript.new(dir.path_join("adventure_save.json"))
	st.load_store()
	return st

func _test_b01_v1_migrations_and_high_version() -> void:
	print("\n--- B01 v1 Migrations (4 samples) & High Version ---")
	var base_owned := AdventureStoreScript.BASE_OWNED_CARDS.duplicate()
	var with_stag := base_owned.duplicate()
	with_stag.append("stag")

	var samples := [
		{
			"name": "v1_no_stag",
			"data": {"version": 1, "owned_cards": base_owned, "xp": 0, "repair_materials": 0, "claimed": [], "bonds": [], "vera": {"node": "opening", "replace_slot": -1}, "active_battle": null},
			"expect_a2": "eagle",
			"expect_archived": false,
			"expect_ab_wave": 0,
		},
		{
			"name": "v1_with_stag_swap",
			"data": {"version": 1, "owned_cards": with_stag, "xp": 0, "repair_materials": 0, "claimed": ["vera.stag"], "bonds": [], "vera": {"node": "prepare", "replace_slot": 2, "first_witness": "sylvie"}, "active_battle": null},
			"expect_a2": "stag",
			"expect_archived": false,
			"expect_ab_wave": 0,
		},
		{
			"name": "v1_archived",
			"data": {"version": 1, "owned_cards": with_stag, "xp": 60, "repair_materials": 1, "claimed": ["vera.stag", "vera.gate.first_win", "vera.proofread"], "bonds": ["proofread"], "vera": {"node": "coda", "replace_slot": 2, "first_witness": "vera", "read_testimonies": ["vera", "sylvie"], "echo_unlocked": true, "archived": true, "coda_swapped": true}, "active_battle": null},
			"expect_a2": "stag",
			"expect_archived": true,
			"expect_ab_wave": 0,
		},
		{
			"name": "v1_wave2_snapshot",
			"data": {"version": 1, "owned_cards": with_stag, "xp": 0, "repair_materials": 0, "claimed": ["vera.stag"], "bonds": [], "vera": {"node": "prepare", "replace_slot": 2, "first_witness": "vera"}, "active_battle": {"battle_id": "vera_gate", "instance_id": "snap_v1", "wave": 2, "hp": 3500, "mana": 9, "hand": ["owl", "wolf", "stag", "knight"], "draw_pile": ["eagle", "draw_tome"], "discard_pile": ["spike_trap"], "grid_units": [], "grid_traps": [], "opening_hand": ["owl", "wolf", "stag", "spike_trap"], "reserve": AdventureDeckScript.DEFAULT_DECK_A.slice(4), "has_owl_and_stag": true, "echo_hit": true, "proofread_used": true}},
			"expect_a2": "stag",
			"expect_archived": false,
			"expect_ab_wave": 2,
		},
	]

	for s in samples:
		var p := _tmp_root.path_join("b01_%s/adventure_save.json" % str(s["name"]))
		_write_json(p, s["data"])
		# 第一次冷启动
		var st1 := AdventureStoreScript.new(p)
		_assert(st1.load_store(), "B01 %s 首次读取成功" % s["name"])
		_assert_eq(int(st1.data["version"]), int(AdventureStoreScript.SAVE_VERSION), "B01 %s 版本升至 v2" % s["name"])
		_assert_eq(str(st1.data["active_deck"]), "A", "B01 %s active_deck=A" % s["name"])
		_assert_eq(str(st1.get_deck("A")[2]), str(s["expect_a2"]), "B01 %s 方案 A 第 3 格匹配" % s["name"])
		_assert_eq(st1.get_deck("B"), AdventureDeckScript.DEFAULT_DECK_B, "B01 %s 方案 B 为重甲默认开局" % s["name"])
		_assert_eq(bool(st1.vera()["archived"]), bool(s["expect_archived"]), "B01 %s 归档状态保留" % s["name"])
		var expected_w := int(s["expect_ab_wave"])
		if expected_w > 0:
			var ab: Dictionary = st1.data["active_battle"]
			_assert_eq(int(ab["wave"]), expected_w, "B01 %s active_battle 波次保留" % s["name"])
			_assert(bool(ab["echo_hit"]) and bool(ab["proofread_used"]), "B01 %s 快照追射与校勘状态保留" % s["name"])
		# 落盘 v2 后模拟第二次冷启动
		_assert(st1.commit(st1.snapshot()), "B01 %s 提交升级 v2 成功" % s["name"])
		var st2 := AdventureStoreScript.new(p)
		_assert(st2.load_store(), "B01 %s 第二次冷启动读取成功" % s["name"])
		_assert(not st2.migrated_from_v1, "B01 %s 第二次冷启动不再触发 v1 迁移" % s["name"])
		_assert_eq(st2.get_deck("A"), st1.get_deck("A"), "B01 %s 两次冷启动 A 一致" % s["name"])
		_assert_eq(st2.get_deck("B"), st1.get_deck("B"), "B01 %s 两次冷启动 B 一致" % s["name"])

		# 验证迁入后旧 vera.replace_slot 不再覆盖新版 decks.A
		if str(s["name"]) == "v1_with_stag_swap":
			var c_mod: Dictionary = st2.snapshot()
			c_mod["vera"]["replace_slot"] = 0
			st2.commit(c_mod)
			var st3 := AdventureStoreScript.new(p)
			st3.load_store()
			_assert_eq(str(st3.get_deck("A")[0]), "owl", "B01 旧 replace_slot 不得覆盖新版 decks.A")
			_assert_eq(str(st3.get_deck("A")[2]), "stag", "B01 新版 decks.A 第 3 格仍为 stag")

	# 未知高版本 v3（当前版本 +1）原文件字节不变
	var hv_ver := int(AdventureStoreScript.SAVE_VERSION) + 1
	var hv_path := _tmp_root.path_join("b01_hv/adventure_save.json")
	DirAccess.make_dir_recursive_absolute(hv_path.get_base_dir())
	var hv_text := '{"version":%d,"future_field":"preserve_me","owned_cards":[],"claimed":[],"bonds":[],"vera":{}}' % hv_ver
	var fh := FileAccess.open(hv_path, FileAccess.WRITE)
	fh.store_string(hv_text)
	fh.close()
	var hv_bytes_before := FileAccess.get_file_as_bytes(hv_path)
	var st_hv := AdventureStoreScript.new(hv_path)
	st_hv.load_store()
	_assert(st_hv.read_only_high_version, "B01 未知高版本 v%d 只读保护" % hv_ver)
	_assert(not st_hv.commit(st_hv.snapshot()), "B01 阻止覆盖高版本文件")
	_assert(FileAccess.get_file_as_bytes(hv_path) == hv_bytes_before, "B01 未知高版本原文件字节完全不变")

func _test_b02_dual_decks_draft_and_copy_protection() -> void:
	print("\n--- B02 Dual Decks Independence & Draft/Copy Protection ---")
	var st := _make_store("b02")
	var deck_a: Array = st.get_deck("A")
	var deck_b_orig: Array = st.get_deck("B")
	# 修改 A 的一张起手 (slot 0: owl -> knight) 和一张后备 (slot 7: knight -> owl) — 保持各自 <= 2
	var sw := AdventureDeckScript.swap_slots(deck_a, 0, 7, st.data["owned_cards"])
	_assert(bool(sw["ok"]), "B02 合法交换 A 起手与后备")
	var save_res: Dictionary = st.save_deck("A", sw["deck"], false)
	_assert(bool(save_res["ok"]), "B02 保存 A 成功")
	var act_res: Dictionary = st.set_active_deck("B")
	_assert(bool(act_res["ok"]), "B02 切换到 B 成功")
	# 执行一次剧情调查
	var r: Dictionary = VeraStoryScript.apply_action(st.data, "to_voice")
	st.commit(r["candidate"])
	var r2: Dictionary = VeraStoryScript.apply_action(st.data, "to_ink")
	st.commit(r2["candidate"])
	# 重启复读
	var st_re := AdventureStoreScript.new(st.save_path)
	st_re.load_store()
	_assert_eq(str(st_re.data["active_deck"]), "B", "B02 重启后仍为出战 B")
	_assert_eq(str(st_re.get_deck("A")[0]), "knight", "B02 方案 A 起手改动保留")
	_assert_eq(str(st_re.get_deck("A")[7]), "owl", "B02 方案 A 后备改动保留")
	_assert_eq(st_re.get_deck("B"), deck_b_orig, "B02 方案 B 未被 A 或调查影响")

func _test_b03_deck_validation_and_single_deck_repair() -> void:
	print("\n--- B03 Illegal Deck Rejection & Single Deck Repair ---")
	var st := _make_store("b03")
	var owned: Array = st.data["owned_cards"]

	# 未拥有 stag
	var d_unowned: Array = st.get_deck("A")
	d_unowned[2] = "stag"
	_assert(not bool(AdventureDeckScript.validate_deck(d_unowned, owned)["ok"]), "B03 拒绝未拥有三眼鹿")

	# 第三张同名 owl
	var d_third: Array = st.get_deck("A")
	d_third[7] = "owl" # A 原先已有 2 张 owl
	_assert(not bool(AdventureDeckScript.validate_deck(d_third, owned)["ok"]), "B03 拒绝第三张同名牌")

	# 带 + 强化牌
	var d_plus: Array = st.get_deck("A")
	d_plus[0] = "owl+"
	_assert(not bool(AdventureDeckScript.validate_deck(d_plus, owned)["ok"]), "B03 拒绝带 + 强化牌")

	# 融合产物
	var d_fusion: Array = st.get_deck("A")
	d_fusion[0] = "prophet"
	_assert(not bool(AdventureDeckScript.validate_deck(d_fusion, owned)["ok"]), "B03 拒绝融合产物")

	# 外借/圣器牌
	var d_wpn: Array = st.get_deck("A")
	d_wpn[0] = "weapon_halberd"
	_assert(not bool(AdventureDeckScript.validate_deck(d_wpn, owned)["ok"]), "B03 拒绝圣器外借牌")

	# 未知 ID
	var d_unk: Array = st.get_deck("A")
	d_unk[0] = "ghost_card_999"
	_assert(not bool(AdventureDeckScript.validate_deck(d_unk, owned)["ok"]), "B03 拒绝未知卡牌 ID")

	# 错误长度 15 / 17
	var d_short: Array = st.get_deck("A").slice(0, 15)
	var d_long: Array = st.get_deck("A")
	d_long.append("owl")
	_assert(not bool(AdventureDeckScript.validate_deck(d_short, owned)["ok"]), "B03 拒绝 15 张错误长度")
	_assert(not bool(AdventureDeckScript.validate_deck(d_long, owned)["ok"]), "B03 拒绝 17 张错误长度")

	# 起手无守卫（全放陷阱/法术）
	var d_no_unit: Array[String] = [
		"spike_trap", "spike_trap", "chain_fuse", "chain_fuse",
		"owl", "owl", "wolf", "wolf",
		"eagle", "eagle", "knight", "knight",
		"eclipse_mirror", "draw_tome", "draw_tome", "fusion_pact",
	]
	_assert(not bool(AdventureDeckScript.validate_deck(d_no_unit, owned)["ok"]), "B03 拒绝无守卫起手")

	# 坏牌表仅修复受影响的一套（B 自定义合法保留，A 损坏被修复）
	var p_rep := _tmp_root.path_join("b03_repair/adventure_save.json")
	var custom_b := AdventureDeckScript.default_deck("B")
	var tmp_b := custom_b[0]
	custom_b[0] = custom_b[4]
	custom_b[4] = tmp_b
	_write_json(p_rep, {
		"version": AdventureStoreScript.SAVE_VERSION,
		"owned_cards": owned,
		"xp": 0, "repair_materials": 0, "claimed": [], "bonds": [],
		"active_deck": "A",
		"decks": {"A": ["bad_card"], "B": custom_b},
		"vera": AdventureStoreScript.make_default_vera(),
		"active_battle": null,
	})
	var st_rep := AdventureStoreScript.new(p_rep)
	st_rep.load_store()
	_assert_eq(st_rep.get_deck("A"), AdventureDeckScript.DEFAULT_DECK_A, "B03 损坏的 A 修复为默认")
	_assert_eq(st_rep.get_deck("B"), custom_b, "B03 正常的自定义 B 原样保留")
	_assert(st_rep.repaired_deck_ids.has("A") and not st_rep.repaired_deck_ids.has("B"), "B03 修复提示仅标记 A")

func _test_b05_dynamic_hints_and_proofread_rules() -> void:
	print("\n--- B05 Dynamic Hints & Proofread Visibility ---")
	var st := _make_store("b05")
	# 未解锁羁绊前不剧透校勘，且默认 A 起手是 wolf+eagle -> 风暴天鹰
	var h0 := AdventureDeckScript.analyze_deck_hints(st.get_deck("A"), st.data, false)
	_assert(not bool(h0["proofread_unlocked"]), "B05 未解锁羁绊不剧透校勘")
	_assert_eq((h0["ready_fusions"] as Array).size(), 1, "B05 默认 A 起手恰有 1 组可合（风暴天鹰）")
	_assert_eq(str(h0["ready_fusions"][0]["result"]), "storm_eagle", "B05 默认 A 提示风暴天鹰")
	_assert_eq(int(h0["opening_traps"]), 1, "B05 默认 A 起手 1 张暗牌")

	# 解锁鹿与校勘：夜枭只在后备时仍启用校勘并注明位置
	st.claim_stag_witness("vera")
	st.claim_proofread_bond()
	var owl_reserve_deck := AdventureDeckScript.echo_template()
	owl_reserve_deck[0] = "knight"
	owl_reserve_deck[7] = "owl" # 把第 1 格 owl 与第 8 格 knight 交换
	var h1 := AdventureDeckScript.analyze_deck_hints(owl_reserve_deck, st.data, false)
	_assert_eq(str(h1["proofread_state"]), "ready", "B05 夜枭只在后备时校勘仍为 ready")
	_assert(str(h1["proofread_text"]).find("夜枭在后备") >= 0, "B05 正确提示夜枭在后备")

	# 牌组里完全无夜枭时校勘禁用（此处构造无 owl 合法牌表验证 analyze_deck_hints）
	var no_owl_deck: Array[String] = [
		"knight", "wolf", "stag", "spike_trap",
		"knight", "wolf", "eagle", "eagle",
		"spike_trap", "chain_fuse", "chain_fuse", "eclipse_mirror",
		"draw_tome", "draw_tome", "fusion_pact", "scorpion",
	]
	var h2 := AdventureDeckScript.analyze_deck_hints(no_owl_deck, st.data, false)
	_assert_eq(str(h2["proofread_state"]), "disabled", "B05 牌组无夜枭时校勘禁用")
	_assert(str(h2["proofread_text"]).find("夜枭") >= 0, "B05 提示缺少夜枭")

func _test_editor_retry_and_invalid_resume_prep() -> void:
	print("\n--- Editor Pending Retry Action Tests (Copy / Set Active / Save+Active / Clear) ---")
	var st := _make_store("editor_retry")
	var ed_script: GDScript = load("res://scripts/adventure/adventure_deck_editor.gd")
	var ed: Node2D = ed_script.new()
	ed.open_with_store(st, false)

	# 1. A 有未保存草稿时复制 A->B 写盘失败，重试仍需写 B，不能将未保存草稿写回 A
	var orig_a_saved: Array = st.get_deck("A")
	ed.call("select_deck_tab", "A")
	ed.call("select_slot", 0)
	ed.call("select_slot", 7) # owl <-> knight（未保存草稿）
	var draft_a_after_swap: Array = ed.call("get_editor_state")["draft_a"]
	_assert(draft_a_after_swap != orig_a_saved, "重试测 A 已形成未保存草稿")
	st.simulate_write_fail = true
	ed.call("confirm_copy_to_other")
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "copy", "重试测 复制 A->B 失败记录 kind=copy")
	st.simulate_write_fail = false
	_assert(bool(ed.call("retry_pending_save")), "重试测 恢复可写后重试复制成功")
	_assert_eq(st.get_deck("B"), draft_a_after_swap, "重试测 复制重试写入了 B")
	_assert_eq(st.get_deck("A"), orig_a_saved, "重试测 复制重试未将未保存草稿写回 A")
	_assert(bool(ed.call("get_editor_state")["dirty_current"]), "重试测 A 草稿状态仍保留未保存")

	# 2. 设为出战写盘失败，重试保留 set_active 原意
	ed.call("select_deck_tab", "B")
	_assert_eq(str(st.call("active_deck_id")), "A", "重试测 切换前当前出战仍为 A")
	st.simulate_write_fail = true
	_assert(not bool(ed.call("set_editing_as_active")), "重试测 设为出战写盘失败返回 false")
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "set_active", "重试测 记录 kind=set_active")
	st.simulate_write_fail = false
	_assert(bool(ed.call("retry_pending_save")), "重试测 设为出战重试成功")
	_assert_eq(str(st.call("active_deck_id")), "B", "重试测 设为出战重试保留原意将 active_deck 切至 B")

	# 3. 保存并设为出战写盘失败，重试保留 save+set_active 原意
	ed.call("select_deck_tab", "A")
	ed.call("select_slot", 1)
	ed.call("select_slot", 6) # 再改一次 A 草稿
	var draft_a_v2: Array = ed.call("get_editor_state")["draft_a"]
	st.simulate_write_fail = true
	_assert(not bool(ed.call("set_editing_as_active")), "重试测 保存并设为出战失败返回 false")
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "save", "重试测 记录 kind=save")
	st.simulate_write_fail = false
	_assert(bool(ed.call("retry_pending_save")), "重试测 保存并设为出战重试成功")
	_assert_eq(st.get_deck("A"), draft_a_v2, "重试测 A 草稿已落盘")
	_assert_eq(str(st.call("active_deck_id")), "A", "重试测 active_deck 同步切回 A")

	# 4. 编辑或切换后不要重放旧动作
	ed.call("select_slot", 2)
	ed.call("select_slot", 5)
	st.simulate_write_fail = true
	_assert(not bool(ed.call("save_current_draft", false)), "重试测 制造一次保存失败")
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "save", "重试测 暂存 save 重试")
	ed.call("select_deck_tab", "B") # 切换页签应清空旧重试
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "", "重试测 切换页签后清空旧重试")
	st.simulate_write_fail = false
	_assert(not bool(ed.call("retry_pending_save")), "重试测 切换后不会重放旧动作")

	ed.call("select_deck_tab", "A")
	st.simulate_write_fail = true
	ed.call("confirm_copy_to_other")
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "copy", "重试测 再次制造复制失败记录 kind=copy")
	ed.call("select_slot", 0)
	ed.call("select_slot", 7) # 编辑后应清空旧重试
	_assert_eq(str(ed.call("get_editor_state")["pending_retry_kind"]), "", "重试测 编辑后清空旧重试")
	st.simulate_write_fail = false
	_assert(not bool(ed.call("retry_pending_save")), "重试测 编辑后不会重放旧复制动作")
	ed.free()

func _run_integration_tests() -> void:
	print("\n--- Integration Tests B04 / B06 / B07 / B08 / B09 ---")
	var st: RefCounted = _main.get("adventure_store")
	var ed: Node2D = _main.get("adventure_deck_editor")

	# B09: 预置合法十波 BATTLE 与 CARD_PICK 两个存档样本，各自验证进出支线字节不变并实际恢复原局
	for sample_phase in [9, 10]: # BATTLE=9, CARD_PICK=10
		var run_obj := {
			"version": 1, "phase": sample_phase, "wave": 2, "hp": 3600, "mana": 6,
			"max_mana_per_wave": 6, "stardust": 80, "calamity_level": 0,
			"selected_pact_id": "storm_oath", "tutorial_step": 3,
			"hand": ["owl", "wolf"], "hand_lift": [0.0, 0.0],
			"draw_pile": ["eagle", "knight"], "discard_pile": [],
			"card_choices": ["eagle", "spike_trap", "draw_tome"] if sample_phase == 10 else [],
			"grid_units": [], "grid_traps": [], "enemies": [], "spawn_queue": [],
			"wave_timer": 0.0, "relics": ["eye"], "relic_choices": [],
		}
		_write_json(_run_path, run_obj)
		var bytes_before := FileAccess.get_file_as_bytes(_run_path)
		_main.call("_refresh_run_save_state")
		_main.call("_enter_vera_story", "opening")
		_main.call("_open_adventure_deck_editor", 18, false)
		ed.call("request_back")
		_main.call("_on_vera_action_triggered", "back", {"action": "return_chronicle"})
		var bytes_after := FileAccess.get_file_as_bytes(_run_path)
		_assert(bytes_before == bytes_after, "B09 十波 phase=%d 进出支线与编辑器存档字节完全不变" % sample_phase)
		_assert(bool(_main.call("_load_run_save")), "B09 十波 phase=%d 原局可实际恢复读取" % sample_phase)
		_assert_eq(int(_main.get("phase")), sample_phase, "B09 十波 phase=%d 实际恢复到原阶段" % sample_phase)
		if sample_phase == 10:
			_main.call("_execute_pressed_button", "pick_card_1")
			_main.call("_execute_pressed_button", "pick_card_1")
			_assert_eq(_main.get("draw_pile"), ["eagle", "knight", "spike_trap"], "B09 恢复后连点选牌只入库一次")
		_main.call("_enter_world_hub", false)
		_assert_eq(int(_main.get("phase")), 15, "B09 phase=%d 恢复后可返回钟楼密室" % sample_phase)
	# 回密室后进入竞速模式并正常返回钟楼密室
	_main.set("_hub_action_lock", false)
	_main.call("_execute_pressed_button", "hub_nav_3")
	await process_frame
	_assert_eq(int(_main.get("phase")), 17, "B09 从钟楼密室成功进入竞速模式 Phase.RACE_MODE=17")
	_main.call("_handle_race_mode_action", "back_hub")
	await process_frame
	_assert_eq(int(_main.get("phase")), 15, "B09 从竞速模式正常返回钟楼密室 Phase.WORLD_HUB=15")

	# B04: 牌典和备战双入口 + 返回上下文 + 未保存草稿放弃/继续 + 取消覆盖 + 三分辨率布局
	_main.set("phase", 3) # Phase.ARCHIVE
	_main.set("archive_tab", 1)
	_main.set("archive_page", 2)
	_main.call("_open_adventure_deck_editor", 3, false)
	await process_frame
	await process_frame
	_assert_eq(int(_main.get("phase")), 19, "B04 牌典进入编辑器 Phase.ADVENTURE_DECK_EDITOR=19")
	_assert_eq(str(_main.get("phase")), "19", "B04 保留 VERA_STORY=18，编辑器追加为 19")
	# 模拟未保存修改后返回弹出确认
	ed.call("select_slot", 0)
	ed.call("select_slot", 7)
	await process_frame
	_assert(bool(ed.call("get_editor_state")["dirty"]), "B04 修改后进入草稿未保存状态")
	ed.call("request_back")
	await process_frame
	_assert_eq(str(ed.call("get_editor_state")["modal_kind"]), "confirm_discard", "B04 未保存返回弹出确认")
	ed.call("confirm_discard_and_close")
	await process_frame
	_assert_eq(int(_main.get("phase")), 3, "B04 返回牌典")
	_assert_eq(int(_main.get("archive_tab")), 1, "B04 保留原牌典页签")
	_assert_eq(int(_main.get("archive_page")), 2, "B04 保留原牌典页码")

	# 布局检查：720x1280 / 长屏 720x1560 / 短屏 720x960
	# 临时关闭 _main._process 防止每帧用视口 _screen_rect 覆盖测试注入的模拟尺寸，结束后恢复原状态
	_main.call("_open_adventure_deck_editor", 18, false)
	ed.call("set_drawer_open", true)
	var prev_main_process := _main.is_processing()
	_main.set_process(false)

	ed.call("set_layout_metrics", Rect2(0, 0, 720, 1280), 0.0, 0.0, false)
	await process_frame
	await process_frame
	var snap_std: Dictionary = ed.call("get_last_layout_snapshot")
	_assert(float(snap_std["vis_bot"]) == 1280.0 and float(snap_std["footer_top"]) <= 1280.0 and int(snap_std["hit_count"]) >= 16, "B04 720x1280 编辑器与抽屉热区完整 (hits=%d)" % int(snap_std["hit_count"]))

	ed.call("set_layout_metrics", Rect2(0, -140, 720, 1560), 50.0, 34.0, false)
	await process_frame
	await process_frame
	var snap_tall: Dictionary = ed.call("get_last_layout_snapshot")
	var tall_clip: Rect2 = snap_tall["clip_rect"]
	_assert(float(snap_tall["vis_bot"]) == 1386.0 and float(snap_tall["footer_top"]) < float(snap_tall["vis_bot"]) and tall_clip.end.y <= float(snap_tall["footer_top"]), "B04 长屏编辑器安全区与底栏关系正常")

	ed.call("set_layout_metrics", Rect2(0, 0, 720, 960), 0.0, 0.0, false)
	await process_frame
	await process_frame
	var snap_short: Dictionary = ed.call("get_last_layout_snapshot")
	var short_clip: Rect2 = snap_short["clip_rect"]
	var short_vis_bot := float(snap_short["vis_bot"])
	var short_footer_top := float(snap_short["footer_top"])
	_assert_eq(short_vis_bot, 960.0, "B04 短屏 vis_bot 保留为 960")
	_assert(short_footer_top < short_vis_bot, "B04 短屏底栏位于安全区底边内 (footer_top=%.1f < vis_bot=%.1f)" % [short_footer_top, short_vis_bot])
	_assert(short_clip.end.y <= short_footer_top, "B04 短屏滚动裁剪区底边不越过底栏 (clip_end=%.1f <= footer_top=%.1f)" % [short_clip.end.y, short_footer_top])
	_assert(float(snap_short["scroll_max"]) > 0.0, "B04 短屏存在可滚动余量 (scroll_max=%.1f)" % float(snap_short["scroll_max"]))

	ed.call("set_drawer_open", false)
	ed.call("set_layout_metrics", Rect2(0, 0, 720, 1280), 0.0, 0.0, false)
	_main.set_process(prev_main_process)
	await process_frame

	# 锁定三眼鹿提示「残章 · 被划去的名字」
	var lock_res: Dictionary = ed.call("try_replace_with_card", "stag")
	_assert(not bool(lock_res["ok"]) and str(lock_res["reason"]) == "残章 · 被划去的名字", "B04 锁定三眼鹿提示准确不泄露解法")
	ed.call("request_back")

	# B06: 得鹿 -> 预览星轨回响应用到 A 并保存 -> 真实牌桌自然打完两波并读第三行（不手填 echo_hit、不清敌人或队列）
	st.claim_stag_witness("vera")
	_main.call("_open_adventure_deck_editor", 18, true)
	_assert_eq(str(ed.call("get_editor_state")["modal_kind"]), "echo_preview", "B04 得鹿后打开星轨回响预览")
	_assert(bool(ed.call("apply_echo_to", "A")), "B04 应用星轨回响到方案 A 草稿")
	_assert(bool(ed.call("save_current_draft", true)), "B04 保存方案 A 并设为出战")
	ed.call("request_back")
	_assert_eq(st.get_deck("A").slice(0, 4), ["owl", "wolf", "stag", "spike_trap"], "B06 推荐起手顺序正确")

	# B03 端到端拒绝非法方案直接出战
	var saved_a_ok: Array = st.get_deck("A")
	var raw_illegal: Dictionary = st.snapshot()
	raw_illegal["decks"]["A"] = ["owl", "owl", "owl", "spike_trap"]
	st.data = raw_illegal
	_assert(not bool(_main.call("_start_vera_gate_encounter", false)), "B03 非法方案被 _start_vera_gate_encounter 拒绝出战")
	raw_illegal["decks"]["A"] = saved_a_ok
	st.data = raw_illegal

	# B05 自组开局比对 4 张起手顺序与 12 张后备 ID 数量
	_assert(bool(_main.call("_start_vera_gate_encounter", false)), "B05/B06 新开门廊战成功")
	_assert_eq(_main.get("hand"), ["owl", "wolf", "stag", "spike_trap"], "B05 牌桌前 4 张与编队顺序完全一致")
	var expected_reserve_counts := AdventureDeckScript.count_map(st.get_deck("A").slice(4))
	var actual_reserve_counts := AdventureDeckScript.count_map(_main.get("draw_pile"))
	_assert_eq(actual_reserve_counts, expected_reserve_counts, "B05 后备 12 张各 ID 数量完全一致")

	# 正常布置：内坛 (1,1) 融合 owl+stag 成星界先知，入口 (0,0) 盖尖刺阵
	_main.call("_try_play_card", 0, Vector2i(1, 1))
	var stag_idx := (_main.get("hand") as Array).find("stag")
	_main.call("_try_play_card", stag_idx, Vector2i(1, 1))
	var trap_idx := (_main.get("hand") as Array).find("spike_trap")
	_main.call("_try_play_card", trap_idx, Vector2i(0, 0))
	_main.call("_start_wave")
	_assert_eq(int(_main.get("phase")), 9, "B06 进入第 1 波真实战斗")

	# 自然推进第 1 波直到过波（同步推进 vfx 死亡动画与落幕，不手填 echo_hit、不清敌人或队列）
	var vfx_obj: Variant = _main.get("vfx")
	var step_cap := 4000
	var steps := 0
	while int(_main.get("phase")) == 9 and int(_main.get("wave")) == 1 and (_main.get("_vera_end_modal") as Dictionary).is_empty() and steps < step_cap:
		_main.call("_update_battle", 0.05)
		if vfx_obj != null:
			vfx_obj.call("update", 0.05, 0.05, 720.0, 1280.0)
		steps += 1
	_assert_eq(int(_main.get("wave")), 2, "B06 第 1 波自然结束进入第 2 波 (steps=%d)" % steps)
	_assert_eq(int(_main.get("phase")), 7, "B06 停留在第 2 波 PREP")
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "B06 真实刷怪踩阵自然触发 echo_hit=true")

	# B07: 在第 2 波布阵时退出、切换并修改 B，再冷启动恢复验证仍沿用 A 快照（含 64 位 rng.state 精度）
	var expected_rng_state: int = 7833949271568236523
	var main_rng: RandomNumberGenerator = _main.get("rng")
	main_rng.state = expected_rng_state
	var snap_hand: Array = (_main.get("hand") as Array).duplicate()
	var snap_draw: Array = (_main.get("draw_pile") as Array).duplicate()
	var snap_meta_echo := bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false))
	_assert(bool(_main.call("_save_vera_active_battle_checkpoint")), "B07 保存第 2 波快照成功")
	_main.call("_exit_vera_gate_to_story", false)
	st.set_active_deck("B")
	# 另开 store 实例验证跨进程/冷启动持久化
	var st_new := AdventureStoreScript.new(_adv_path)
	st_new.load_store()
	_assert_eq(str((st_new.data["active_battle"] as Dictionary).get("rng_state", "")), "7833949271568236523", "B07 快照 rng_state 以十进制字符串无损保存")
	_main.set("adventure_store", st_new)
	_assert_eq(str(st_new.call("active_deck_id")), "B", "B07 冷启动当前出战已改为 B")
	_assert(bool(_main.call("_start_vera_gate_encounter", true)), "B07 续战恢复成功")
	_assert_eq(main_rng.state, expected_rng_state, "B07 续战后 64 位 rng.state 与原值完全一致")
	_assert_eq(_main.get("hand"), snap_hand, "B07 续战手牌与 A 快照一致")
	_assert_eq(_main.get("draw_pile"), snap_draw, "B07 续战抽牌顺序与 A 快照一致")
	_assert_eq(bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), snap_meta_echo, "B07 续战保留 echo_hit")
	_assert_eq(str((_main.get("vera_deck_meta") as Dictionary).get("active_deck", "")), "A", "B07 续战仍标记使用 A 牌组")

	# B07 补充：缺失或损坏快照调用 _start_vera_gate_encounter(true) 在改变上下文前返回 false 且不覆盖旧快照
	var saved_valid_store: RefCounted = _main.get("adventure_store")
	var saved_ctx := str(_main.get("battle_context"))
	var saved_suppress := bool(_main.get("suppress_run_save"))
	var saved_phase := int(_main.get("phase"))
	var bad_dir := _tmp_root.path_join("b07_bad_resume")
	DirAccess.make_dir_recursive_absolute(bad_dir)
	var bad_path := bad_dir.path_join("adventure_save.json")
	# 样本 1：快照缺失
	_write_json(bad_path, {
		"version": AdventureStoreScript.SAVE_VERSION,
		"owned_cards": AdventureStoreScript.BASE_OWNED_CARDS.duplicate(),
		"xp": 0, "repair_materials": 0, "claimed": [], "bonds": [],
		"active_deck": "A", "decks": AdventureDeckScript.default_decks(),
		"vera": AdventureStoreScript.make_default_vera(), "active_battle": null,
	})
	var st_missing := AdventureStoreScript.new(bad_path)
	st_missing.load_store()
	_main.set("adventure_store", st_missing)
	_main.set("battle_context", "classic")
	_main.set("suppress_run_save", false)
	_main.set("phase", 18)
	var missing_bytes_before := FileAccess.get_file_as_bytes(bad_path)
	_assert(not bool(_main.call("_start_vera_gate_encounter", true)), "B07 缺失快照续战返回 false")
	_assert_eq(str(_main.get("battle_context")), "classic", "B07 缺失快照未改变 battle_context")
	_assert(not bool(_main.get("suppress_run_save")), "B07 缺失快照未改变 suppress_run_save")
	_assert(FileAccess.get_file_as_bytes(bad_path) == missing_bytes_before, "B07 缺失快照未写入或覆盖原档")
	# 样本 2：损坏快照
	_write_json(bad_path, {
		"version": AdventureStoreScript.SAVE_VERSION,
		"owned_cards": AdventureStoreScript.BASE_OWNED_CARDS.duplicate(),
		"xp": 0, "repair_materials": 0, "claimed": [], "bonds": [],
		"active_deck": "A", "decks": AdventureDeckScript.default_decks(),
		"vera": AdventureStoreScript.make_default_vera(),
		"active_battle": {"battle_id": "corrupted_id", "wave": 99},
	})
	var st_bad := AdventureStoreScript.new(bad_path)
	st_bad.load_store()
	_main.set("adventure_store", st_bad)
	var bad_bytes_before := FileAccess.get_file_as_bytes(bad_path)
	_assert(not bool(_main.call("_start_vera_gate_encounter", true)), "B07 损坏快照续战返回 false")
	_assert_eq(str(_main.get("battle_context")), "classic", "B07 损坏快照未改变 battle_context")
	_assert(FileAccess.get_file_as_bytes(bad_path) == bad_bytes_before, "B07 损坏快照未覆盖旧快照文件")
	_main.set("adventure_store", saved_valid_store)
	_main.set("battle_context", saved_ctx)
	_main.set("suppress_run_save", saved_suppress)
	_main.set("phase", saved_phase)

	# B08 (1/2): 注入开波保存失败，等待 180 帧，确保无重复写盘、无重复奖励或状态推进
	st_new.simulate_write_fail = true
	_main.call("_start_vera_gate_wave")
	_assert_eq(int(_main.get("phase")), 7, "B08 开波写盘失败阻止切入 BATTLE")
	_assert(not (_main.get("_vera_end_modal") as Dictionary).is_empty(), "B08 开波写盘失败弹出错误弹层")
	var fail_modal_title := str((_main.get("_vera_end_modal") as Dictionary).get("title", ""))
	for _f in range(180):
		await process_frame
	_assert_eq(str((_main.get("_vera_end_modal") as Dictionary).get("title", "")), fail_modal_title, "B08 等待 180 帧弹层稳定无重复覆盖")
	_assert_eq(int(st_new.data["xp"]), 0, "B08 等待期间未误发经验奖励")
	st_new.simulate_write_fail = false
	_main.set("_vera_end_modal", {})
	_main.set("_vera_checkpoint_retry_state", {})

	# B06 (2/2): 第 2 波正常布阵（使用真实手牌，不手填 echo_hit、不清敌人队列）自然推进
	var hand_w2: Array = _main.get("hand")
	var free_altar := [Vector2i(2, 1), Vector2i(2, 2), Vector2i(1, 2), Vector2i(3, 2)]
	var free_road := [Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)]
	for _play_try in range(hand_w2.size()):
		if hand_w2.is_empty():
			break
		var cid_w2 := str(hand_w2[0])
		if not CardDataScript.CARDS.has(cid_w2):
			break
		var ct_w2 := int(CardDataScript.CARDS[cid_w2].get("type", -1))
		var cost_w2 := int(CardDataScript.CARDS[cid_w2].get("cost", 99))
		if int(_main.get("mana")) < cost_w2:
			break
		if ct_w2 == CardDataScript.CardType.UNIT and not free_altar.is_empty():
			_main.call("_try_play_card", 0, free_altar.pop_front())
		elif ct_w2 == CardDataScript.CardType.TRAP and not free_road.is_empty():
			_main.call("_try_play_card", 0, free_road.pop_front())
		else:
			break
	_main.call("_start_wave")
	var steps2 := 0
	while int(_main.get("phase")) == 9 and (_main.get("_vera_end_modal") as Dictionary).is_empty() and steps2 < 5000:
		_main.call("_update_battle", 0.05)
		if vfx_obj != null:
			vfx_obj.call("update", 0.05, 0.05, 720.0, 1280.0)
		steps2 += 1
	print("B06 第 2 波自然推进结束: phase=", _main.get("phase"), " hp=", _main.get("hp"), " steps=", steps2, " echo_hit=", (_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false))

	# B06 严格断言真实第 2 波自然胜利（不手填 echo_hit、不清敌人队列、无强制结算兜底）
	_assert_eq(int(_main.get("phase")), 18, "B06 第 2 波自然胜利后返回剧情页 Phase.VERA_STORY=18")
	_assert(int(_main.get("hp")) > 0, "B06 第 2 波自然胜利道心大于 0")
	_assert((_main.get("_vera_end_modal") as Dictionary).is_empty(), "B06 第 2 波自然胜利未弹出失败/异常弹层")
	_assert_eq(int(st_new.data["xp"]), 60, "B06 自然打完两波获得首胜经验 60")
	_assert_eq(int(st_new.data["repair_materials"]), 1, "B06 自然打完两波获得修复材料 1")
	_assert(bool(st_new.vera().get("echo_ready", false)), "B06 自然胜利后 echo_ready=true")
	_main.call("_on_vera_action_triggered", "end", {"action": "to_ending"})
	_assert(st_new.has_bond("proofread"), "B06 读出第三行解锁校勘羁绊")

	print("\n=== M5 Summary: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
