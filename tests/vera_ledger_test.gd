extends SceneTree

## 《被划去的名字》独立无头自动化验收测试套件（覆盖 A01–A13 可自动化核验项）
## 严格在隔离临时目录运行，绝不触碰玩家正式 user:// 存档！
## 失败时返回退出码 1。

const AdventureStoreScript = preload("res://scripts/adventure/adventure_store.gd")
const VeraStoryScript = preload("res://scripts/adventure/vera_story.gd")
const VeraEncounterScript = preload("res://scripts/adventure/vera_encounter.gd")
const CardDataScript = preload("res://scripts/data/card_data.gd")
const SaveManagerScript = preload("res://scripts/core/save_manager.gd")

var _passed := 0
var _failed := 0
var _tmp_root := ""
var _main: Node = null

func _init() -> void:
	_tmp_root = "/tmp/silent_table_vera_test_%d_%d" % [OS.get_process_id(), Time.get_ticks_msec()]
	DirAccess.make_dir_recursive_absolute(_tmp_root)
	var adv_path := _tmp_root.path_join("adventure_save.json")
	print("=== Vera Ledger Test Suite ===")
	print("OS.get_user_data_dir() = ", OS.get_user_data_dir())
	print("Isolated test dir = ", _tmp_root)
	_assert(not _tmp_root.begins_with(OS.get_user_data_dir()), "测试目录与正式 user_data_dir 隔离")

	# 在任何启用存档的节点进入场景树前隔离冒险、十波与 meta 三份档案
	var main_script: GDScript = load("res://scripts/main.gd")
	main_script.set("override_adventure_save_path", adv_path)
	main_script.set("override_run_save_path", _tmp_root.path_join("run_save.json"))
	main_script.set("override_meta_save_path", _tmp_root.path_join("meta_save.json"))

	_test_a02_a03_a04_pure_story_and_store()
	_test_a05_deck_verification_and_slots()
	_test_a06_a07_a08_encounter_waves_and_echo_rules()
	_test_a09_proofread_rules()
	_test_a10_atomic_backup_and_write_failure()

	# 挂入真实 main.tscn 运行端到端集成校验（A01 / A05 / A06 / A07 / A08 / A09 / A10 / A11 / A12 / A13）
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

func _make_store(subname: String) -> RefCounted:
	var dir := _tmp_root.path_join(subname)
	DirAccess.make_dir_recursive_absolute(dir)
	var st: RefCounted = AdventureStoreScript.new(dir.path_join("adventure_save.json"))
	st.load_store()
	return st

func _test_a02_a03_a04_pure_story_and_store() -> void:
	print("\n--- A02/A03/A04 Pure Story & Store ---")
	# A02: 跳过调查普通胜利 -> xp=60, mat=1, 仍无鹿和羁绊
	var st2 := _make_store("a02")
	_assert(not st2.has_card("stag"), "A02 新档初始无三眼鹿")
	_assert_eq((st2.data["owned_cards"] as Array).size(), 9, "A02 新档基础收藏为 9 张")
	var wres: Dictionary = st2.claim_gate_victory(false)
	_assert(bool(wres["ok"]) and bool(wres["first_win"]), "A02 首次普通胜利成功入账")
	_assert_eq(int(st2.data["xp"]), 60, "A02 经验 +60")
	_assert_eq(int(st2.data["repair_materials"]), 1, "A02 修复材料 +1")
	_assert(not st2.has_card("stag") and not st2.has_bond("proofread"), "A02 普通胜利不发鹿和羁绊")
	# 重启复读验证去重
	var st2_re := AdventureStoreScript.new(st2.save_path)
	st2_re.load_store()
	var wres2: Dictionary = st2_re.claim_gate_victory(false)
	_assert(bool(wres2["ok"]) and not bool(wres2["first_win"]), "A02 重复胜利不重复发首胜")
	_assert_eq(int(st2_re.data["xp"]), 60, "A02 经验保持 60")
	_assert_eq(int(st2_re.data["repair_materials"]), 1, "A02 材料保持 1")

	# A03: 重复点证词与墨迹不重计，错两次、清空、查证、未听证词直接解开
	var st3 := _make_store("a03")
	var r: Dictionary = VeraStoryScript.apply_action(st3.data, "to_voice")
	st3.commit(r["candidate"])
	r = VeraStoryScript.apply_action(st3.data, "to_voice")
	st3.commit(r["candidate"])
	_assert_eq((st3.vera()["clues"] as Array).size(), 1, "A03 重复听证词不重计")
	r = VeraStoryScript.apply_action(st3.data, "to_ink")
	st3.commit(r["candidate"])
	r = VeraStoryScript.apply_action(st3.data, "to_ink")
	st3.commit(r["candidate"])
	_assert_eq((st3.vera()["clues"] as Array).size(), 2, "A03 重复查墨迹不重计")

	# 另开一档：未听证词直接进温室解谜
	var st3b := _make_store("a03_no_voice")
	r = VeraStoryScript.apply_action(st3b.data, "to_puzzle")
	st3b.commit(r["candidate"])
	r = VeraStoryScript.apply_action(st3b.data, "puzzle_turn")
	st3b.commit(r["candidate"])
	# 错两次
	for _t in range(2):
		for mk in [0, 1, 2]:
			r = VeraStoryScript.apply_action(st3b.data, "puzzle_mark", {"index": mk})
			st3b.commit(r["candidate"])
	_assert_eq(int(st3b.vera()["errors"]), 2, "A03 错两次 errors=2")
	_assert_eq((st3b.vera()["marks"] as Array).size(), 0, "A03 错误自动清空顺序")
	# 同印重复点击无效 + 清空
	r = VeraStoryScript.apply_action(st3b.data, "puzzle_mark", {"index": 2})
	st3b.commit(r["candidate"])
	r = VeraStoryScript.apply_action(st3b.data, "puzzle_mark", {"index": 2})
	_assert(not bool(r["dirty"]), "A03 单轮同一铜印只能按一次")
	r = VeraStoryScript.apply_action(st3b.data, "puzzle_clear")
	st3b.commit(r["candidate"])
	_assert_eq((st3b.vera()["marks"] as Array).size(), 0, "A03 清空顺序生效")
	# 正确输入 2,1,0（羽毛、提灯、鹿角）
	for mk in [2, 1, 0]:
		r = VeraStoryScript.apply_action(st3b.data, "puzzle_mark", {"index": mk})
		st3b.commit(r["candidate"])
	_assert_eq(str(st3b.vera()["node"]), "witness", "A03 未听证词亦可解开进入 witness")

	# A04: 分别选维拉与希尔薇，重启后首次选择不被覆盖、三眼鹿只有一份
	var st4a := _make_store("a04_vera")
	var cw1: Dictionary = st4a.claim_stag_witness("vera")
	_assert(bool(cw1["newly_claimed"]) and st4a.has_card("stag"), "A04 维拉路线获得三眼鹿")
	var cw1b: Dictionary = st4a.claim_stag_witness("sylvie")
	_assert(not bool(cw1b["newly_claimed"]), "A04 重复领奖去重")
	_assert_eq(str(st4a.vera()["first_witness"]), "vera", "A04 首次证人 vera 不被覆盖")
	var stag_cnt := 0
	for cid in st4a.data["owned_cards"]:
		if str(cid) == "stag":
			stag_cnt += 1
	_assert_eq(stag_cnt, 1, "A04 三眼鹿仅有一份")
	var vm_a := VeraStoryScript.build_view_model(st4a.data)
	_assert(str(vm_a["blocks"][1]["heading"]) == "维拉的页边批注", "A04 维拉路线显示维拉批注")

	var st4b := _make_store("a04_sylvie")
	st4b.claim_stag_witness("sylvie")
	var vm_b := VeraStoryScript.build_view_model(st4b.data)
	_assert(str(vm_b["blocks"][1]["heading"]) == "希尔薇的镜面拓片", "A04 希尔薇路线显示希尔薇拓片")

func _test_a05_deck_verification_and_slots() -> void:
	print("\n--- A05 Deck Verification & Slots ---")
	var st := _make_store("a05")
	# 无鹿时尝试设置 replace_slot 应自动回退
	var raw_bad: Dictionary = st.snapshot()
	raw_bad["vera"]["replace_slot"] = 2
	var deck_bad := VeraEncounterScript.build_verified_deck(raw_bad)
	_assert_eq(int(deck_bad["replace_slot"]), -1, "A05 无鹿时槽位自动回退 -1")
	_assert_eq(deck_bad["opening_hand"], ["owl", "wolf", "eagle", "spike_trap"], "A05 回退默认起手")

	# 得鹿后测试四个槽位、撤销、推荐
	st.claim_stag_witness("vera")
	for slot in range(4):
		var r: Dictionary = VeraStoryScript.apply_action(st.data, "select_slot", {"slot": slot})
		st.commit(r["candidate"])
		var d := VeraEncounterScript.build_verified_deck(st.data)
		_assert_eq(str(d["opening_hand"][slot]), "stag", "A05 槽位 %d 成功替换为三眼鹿" % slot)
		_assert_eq((d["opening_hand"] as Array).size(), 4, "A05 槽位 %d 起手 4 张" % slot)
		_assert_eq((d["reserve"] as Array).size(), 12, "A05 槽位 %d 后备 12 张" % slot)
		# 再次点同格撤销
		r = VeraStoryScript.apply_action(st.data, "select_slot", {"slot": slot})
		st.commit(r["candidate"])
		_assert_eq(int(st.vera()["replace_slot"]), -1, "A05 再点槽位 %d 撤销" % slot)
	var rec: Dictionary = VeraStoryScript.apply_action(st.data, "recommend_slot")
	st.commit(rec["candidate"])
	_assert_eq(int(st.vera()["replace_slot"]), 2, "A05 推荐搭配换下雷鹰（槽位 2）")

func _test_a06_a07_a08_encounter_waves_and_echo_rules() -> void:
	print("\n--- A06/A07/A08 Waves & Prophet Echo Rules ---")
	var orig_w1 := CardDataScript.get_wave_enemies(1)
	var orig_w2 := CardDataScript.get_wave_enemies(2)
	var orig_w2_kinds := orig_w2.map(func(x): return str(x["kind"]))
	var g1 := VeraEncounterScript.get_gate_wave_enemies(1)
	var g2 := VeraEncounterScript.get_gate_wave_enemies(2)
	_assert_eq(g1.size(), 12, "门廊第 1 波 12 只")
	_assert_eq(g2.size(), 16, "门廊第 2 波 16 只")
	_assert(str(g2[13]["kind"]) == "hound" and str(g2[14]["kind"]) == "hound" and str(g2[15]["kind"]) == "hound", "第二波末三只是黑墨猎犬")
	_assert_eq(float(g2[13]["delay"]), float(orig_w2[13]["delay"]), "第二波保留原 delay")
	_assert_eq(int(g2[13]["volley_slot"]), int(orig_w2[13]["volley_slot"]), "第二波保留原 volley_slot")
	# 十波原数据未被污染
	var orig_w2_after := CardDataScript.get_wave_enemies(2)
	_assert_eq(orig_w2_after.map(func(x): return str(x["kind"])), orig_w2_kinds, "十波第 2 波数据未被修改")
	# 空场总漏伤高于 4000
	var leak_total := 0
	for item in g1:
		leak_total += int(item["dmg"])
	for item in g2:
		leak_total += int(item["dmg"])
	_assert(leak_total > 4000, "空场总漏伤 %d > 4000" % leak_total)
	_assert_eq(VeraEncounterScript.wave_preview_text(2), "最后一拨有三头黑墨猎犬", "第二波预告文案正确")

	# 追射合法与防误判校验（A07 / A08）
	var myth_prophet := {"fusion": CardDataScript.resolve_fusion("owl", "stag")}
	var myth_rev := {"fusion": CardDataScript.resolve_fusion("stag", "owl")}
	var asc_prophet := {"fusion": CardDataScript.ascend_fusion(myth_prophet["fusion"], "knight")}
	var double_stag := {"fusion": CardDataScript.resolve_fusion("stag", "stag")}
	var storm_eagle := {"fusion": CardDataScript.resolve_fusion("wolf", "eagle")}
	_assert(VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, myth_prophet, true), "A07 夜枭+三眼鹿先知追射有效")
	_assert(VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, myth_rev, true), "A07 三眼鹿+夜枭无序匹配有效")
	_assert(VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, asc_prophet, true), "A07 升三星后仍按前两项判定有效")
	_assert(not VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, double_stag, true), "A08 双三眼鹿自由融合不得触发隐藏")
	_assert(not VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, storm_eagle, true), "A08 风暴天鹰不得触发隐藏")
	_assert(not VeraEncounterScript.is_valid_prophet_echo_hit("classic", true, true, myth_prophet, true), "A08 十波战斗不得触发隐藏")
	_assert(not VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", true, true, myth_prophet, false), "A08 无目标空翻不得触发隐藏")
	_assert(not VeraEncounterScript.is_valid_prophet_echo_hit("vera_gate", false, true, myth_prophet, true), "A08 非 BATTLE 阶段不得触发隐藏")

func _test_a09_proofread_rules() -> void:
	print("\n--- A09 Proofread Swap Order ---")
	var pile := ["owl", "knight", "spike_trap"]
	_assert_eq(VeraEncounterScript.peek_top_two(pile), ["spike_trap", "knight"], "A09 顶两张依次为末项与倒数第二项")
	_assert(VeraEncounterScript.apply_proofread(pile, true), "A09 执行交换成功")
	_assert_eq(pile, ["owl", "spike_trap", "knight"], "A09 交换后依次抽到 knight、spike_trap")
	_assert_eq(pile.pop_back(), "knight", "A09 第一次抽到 knight")
	_assert_eq(pile.pop_back(), "spike_trap", "A09 第二次抽到 spike_trap")
	_assert(not VeraEncounterScript.apply_proofread(["only_one"], true), "A09 少于两张不得交换")

func _test_a10_atomic_backup_and_write_failure() -> void:
	print("\n--- A10 Atomic Save, Backup & Write Failure ---")
	var st := _make_store("a10")
	st.claim_stag_witness("vera")
	st.claim_gate_victory(false)
	# 模拟写入失败
	st.simulate_write_fail = true
	var fail_res: Dictionary = st.claim_proofread_bond()
	_assert(not bool(fail_res["ok"]), "A10 写入失败返回 ok=false")
	_assert(not st.has_bond("proofread"), "A10 写入失败未提前修改内存羁绊")
	st.simulate_write_fail = false
	var ok_res: Dictionary = st.claim_proofread_bond()
	_assert(bool(ok_res["ok"]) and st.has_bond("proofread"), "A10 恢复写入后重试成功")
	# 损坏主档并验证从 .bak 恢复
	var f := FileAccess.open(st.save_path, FileAccess.WRITE)
	f.store_string("{corrupted json")
	f.close()
	var st_bak := AdventureStoreScript.new(st.save_path)
	st_bak.load_store()
	_assert(st_bak.recovered_from_backup, "A10 坏档自动从 .bak 恢复")
	_assert(st_bak.has_card("stag"), "A10 备份恢复后仍保留三眼鹿")
	# 未知高版本保护不覆盖（当前版本 +1）
	var hv_ver := int(AdventureStoreScript.SAVE_VERSION) + 1
	var hv_path := _tmp_root.path_join("a10_highver/adventure_save.json")
	DirAccess.make_dir_recursive_absolute(hv_path.get_base_dir())
	var hv_raw := '{"version":%d,"owned_cards":[],"claimed":[],"bonds":[],"vera":{}}' % hv_ver
	var fh := FileAccess.open(hv_path, FileAccess.WRITE)
	fh.store_string(hv_raw)
	fh.close()
	var st_hv := AdventureStoreScript.new(hv_path)
	st_hv.load_store()
	_assert(st_hv.read_only_high_version, "A10 未知高版本 (v%d) 进入只读保护" % hv_ver)
	_assert(not st_hv.commit(st_hv.snapshot()), "A10 禁止覆盖未知高版本存档")
	_assert_eq(FileAccess.get_file_as_string(hv_path), hv_raw, "A10 未知高版本原文件内容字节不变")

	# 专项 v1 迁移兼容验证（保留旧版格式可读）
	var v1_path := _tmp_root.path_join("a10_v1_migrate/adventure_save.json")
	DirAccess.make_dir_recursive_absolute(v1_path.get_base_dir())
	var fv1 := FileAccess.open(v1_path, FileAccess.WRITE)
	fv1.store_string('{"version":1,"owned_cards":["owl","wolf","eagle","knight","stag","spike_trap","chain_fuse","eclipse_mirror","draw_tome","fusion_pact"],"xp":0,"repair_materials":0,"claimed":["vera.stag"],"bonds":[],"vera":{"node":"prepare","replace_slot":2,"first_witness":"vera"},"active_battle":null}')
	fv1.close()
	var st_v1 := AdventureStoreScript.new(v1_path)
	_assert(st_v1.load_store(), "A10 v1 旧档可正常读取迁入")
	_assert(bool(st_v1.migrated_from_v1), "A10 正确识别 v1 迁移标记")
	_assert_eq(int(st_v1.data["version"]), int(AdventureStoreScript.SAVE_VERSION), "A10 迁入后版本升级至当前 v2")
	_assert_eq(str((st_v1.data["decks"]["A"] as Array)[2]), "stag", "A10 v1 replace_slot=2 迁入 A 第 3 格")

func _run_integration_tests() -> void:
	print("\n--- Integration Tests on main.tscn ---")
	var st: RefCounted = _main.get("adventure_store")
	# A11: 准备隔离目录十波 run_save.json 并记录原始字节，验证整个支线流程不改动一字节
	var run_save_path := _tmp_root.path_join("run_save.json")
	var run_existed_before := FileAccess.file_exists(run_save_path)
	var orig_run_bytes := PackedByteArray()
	if run_existed_before:
		orig_run_bytes = FileAccess.get_file_as_bytes(run_save_path)
	else:
		# 仅在当前进程 user:// 不存在 run_save 时记录空态，测试完删除以免留脏文件
		pass

	# 1. A01: 从残章线索板进入与返回，验证一次进页及纸签命中
	_main.call("_enter_chronicle", false)
	_assert_eq(int(_main.get("phase")), 16, "A01 成功进入残章线索板 Phase=16")
	var c1_center: Vector2 = _main.call("_chronicle_c1_pos")
	_assert(bool(_main.call("_chronicle_vera_hit_contains", c1_center)), "A01 照片本体可命中")
	var tag_r: Rect2 = _main.call("_chronicle_vera_local_tag_rect")
	var tag_world := c1_center + tag_r.get_center().rotated(float(_main.call("_chronicle_c1_rot")))
	_assert(bool(_main.call("_chronicle_vera_hit_contains", tag_world)), "A01 纸签本体可命中")
	_main.call("_enter_vera_story", "")
	_assert_eq(int(_main.get("phase")), 18, "A01 进入支线 Phase.VERA_STORY=18")
	_main.call("_on_vera_action_triggered", "back", {"action": "return_chronicle"})
	_assert_eq(int(_main.get("phase")), 16, "A01 返回残章原页")

	# 2. A05 / A06 / A07: 走完得鹿 -> 推荐换下雷鹰 -> 真实门廊战斗
	_main.call("_enter_vera_story", "opening")
	_main.call("_on_vera_action_triggered", "to_ink", {"action": "to_ink"})
	_main.call("_on_vera_action_triggered", "to_puzzle", {"action": "to_puzzle"})
	_main.call("_on_vera_action_triggered", "turn", {"action": "puzzle_turn"})
	for mk in [2, 1, 0]:
		_main.call("_on_vera_action_triggered", "m", {"action": "puzzle_mark", "index": mk})
	_main.call("_on_vera_action_triggered", "w", {"action": "witness_vera"})
	_assert(st.has_card("stag"), "集成测试 获得三眼鹿入藏")
	_main.call("_on_vera_action_triggered", "p", {"action": "to_prepare"})
	_main.call("_on_vera_action_triggered", "rec", {"action": "recommend_slot"})
	_main.call("_on_vera_action_triggered", "go", {"action": "start_gate"})
	_assert_eq(str(_main.get("battle_context")), "vera_gate", "进入真实门廊战 battle_context=vera_gate")
	_assert_eq(int(_main.get("hp")), 4000, "门廊初始道心 4000")
	_assert_eq(int(_main.get("mana")), 8, "门廊初始灵气 8")
	_assert_eq((_main.get("relics") as Array).size(), 0, "门廊不赠送契约法器")
	var start_hand: Array = _main.get("hand")
	_assert_eq(start_hand, ["owl", "wolf", "stag", "spike_trap"], "A05 牌桌起手与推荐编队一致")
	_assert_eq((_main.get("draw_pile") as Array).size(), 12, "A05 后备牌库 12 张")

	# 满手和双空抽牌不扣费检查（原地修改强类型 Array[String]，避免 GDScript 无类型赋值被忽略）
	var mana_before_draw: int = int(_main.get("mana"))
	var dp_ref: Array = _main.get("draw_pile")
	var disc_ref: Array = _main.get("discard_pile")
	var saved_draw: Array[String] = []
	for c in dp_ref:
		saved_draw.append(str(c))
	dp_ref.clear()
	disc_ref.clear()
	_main.call("_handle_click", _main.get("BTN_DRAW").get_center())
	_assert_eq(int(_main.get("mana")), mana_before_draw, "A05 双堆空抽牌不扣费")
	for c in saved_draw:
		dp_ref.append(c)
	_assert_eq(int(_main.call("_draw_cards", 1)), 1, "补抽 1 张达到满手 5")
	_assert_eq((_main.get("hand") as Array).size(), 5, "当前手牌 5/5")
	mana_before_draw = int(_main.get("mana"))
	_main.call("_handle_click", _main.get("BTN_DRAW").get_center())
	_assert_eq(int(_main.get("mana")), mana_before_draw, "A05 满手抽牌不扣费")

	# 重开门廊测试文档第 5 节复现路径：内坛 (1,1) 打 owl + stag 合先知，入口 (0,0) 盖 spike_trap，剩 3 灵气
	_main.call("_start_vera_gate_encounter", false)
	_main.call("_try_play_card", 0, Vector2i(1, 1)) # owl (cost 2)
	var stag_idx := (_main.get("hand") as Array).find("stag")
	_main.call("_try_play_card", stag_idx, Vector2i(1, 1)) # stag (cost 2) -> 自动融合为星界先知
	var trap_idx := (_main.get("hand") as Array).find("spike_trap")
	_main.call("_try_play_card", trap_idx, Vector2i(0, 0)) # spike_trap (cost 1)
	_assert_eq(int(_main.get("mana")), 3, "A07 复现路径剩 3 灵气")
	var units: Dictionary = _main.get("grid_units")
	_assert(units.has(Vector2i(1, 1)) and str(units[Vector2i(1, 1)]["id"]) == "prophet", "A07 内坛 (1,1) 成功合成星界先知")

	# 开第 1 波：小鬼出现在入口 (0,0) 自动踩中尖刺阵 -> 星界先知率先追射金箭触发 echo_hit=true，尖刺阵随后击杀小鬼
	_main.call("_start_wave")
	_assert_eq(int(_main.get("phase")), 9, "进入真实 Phase.BATTLE=9")
	_main.call("_update_battle", 0.35)
	var traps_left: Dictionary = _main.get("grid_traps")
	var meta: Dictionary = _main.get("vera_deck_meta")
	_assert(not traps_left.has(Vector2i(0, 0)), "A07 入口 (0,0) 尖刺阵被首只小鬼自动踩中触发")
	_assert(bool(meta.get("echo_hit", false)), "A07 自动踩阵真实金箭追射触发 echo_hit=true")

	# 另测 A08：构造双三眼鹿自由融合（同有 2 支金箭，但非 owl+stag 原典先知）不得触发 echo_hit
	_main.call("_start_vera_gate_encounter", false)
	var gu: Dictionary = _main.get("grid_units")
	gu[Vector2i(2, 2)] = {"id": "prophet", "fusion": CardDataScript.resolve_fusion("stag", "stag"), "weapons": [], "cd": 10.0, "kick": 0.0, "flash": 0.0, "recoil": Vector2.ZERO}
	var gt: Dictionary = _main.get("grid_traps")
	gt[Vector2i(0, 3)] = {"id": "spike_trap", "place_delay": 0.0, "place_t": 0.0, "place_max": 0.24, "impact_done": true}
	_main.call("_start_wave")
	_main.call("_update_battle", 0.35)
	_main.call("_trigger_trap", Vector2i(0, 3), {})
	_assert(not bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "A08 棋盘双三眼鹿自由融合追射不得触发隐藏")

	# 另测手动触发：先知 + (0,3) 尖刺阵 + 敌人在场，手动翻牌触发 echo_hit
	_main.call("_start_vera_gate_encounter", false)
	gu = _main.get("grid_units")
	gu[Vector2i(1, 1)] = {"id": "prophet", "fusion": CardDataScript.resolve_fusion("owl", "stag"), "weapons": [], "cd": 10.0, "kick": 0.0, "flash": 0.0, "recoil": Vector2.ZERO}
	gt = _main.get("grid_traps")
	gt[Vector2i(0, 3)] = {"id": "spike_trap", "place_delay": 0.0, "place_t": 0.0, "place_max": 0.24, "impact_done": true}
	_main.call("_start_wave")
	_main.call("_update_battle", 0.35)
	_main.call("_trigger_trap", Vector2i(0, 3), {})
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "A07 手动翻牌真实金箭追射触发 echo_hit=true")

	# A06: 复现“已有追射再战败”，重试后 echo_hit 归零
	_main.set("hp", 50)
	_main.call("_take_core_damage", 180)
	_assert_eq(int(_main.get("hp")), 0, "A06 低道心扣血至 0 失败")
	_assert(not _main.get("_vera_end_modal").is_empty(), "A06 弹出门廊失败弹层")
	_main.call("_start_vera_gate_encounter", false)
	_assert(not bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "A06 重试不继承失败局 echo_hit")

	# A07 跨波保留：第 1 波命中 echo_hit -> 过波到第 2 波 PREP -> 强退重建 -> 保留第 1 波 echo_hit，第 2 波胜落到 echo
	meta = _main.get("vera_deck_meta")
	meta["echo_hit"] = true
	_main.set("vera_deck_meta", meta)
	(_main.get("enemies") as Array).clear()
	(_main.get("spawn_queue") as Array).clear()
	_main.call("_finish_wave")
	_assert_eq(int(_main.get("wave")), 2, "A07 首波胜利直接进第 2 波")
	_assert_eq(int(_main.get("phase")), 7, "A07 第 2 波停留在 Phase.PREP=7")
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "A07 第 2 波保留第 1 波 echo_hit")
	# 模拟开第 2 波时强退重启恢复
	_main.call("_start_wave")
	var pre_pile: Array = (_main.get("draw_pile") as Array).duplicate()
	_main.call("_start_vera_gate_encounter", true)
	_assert_eq(int(_main.get("phase")), 7, "A10 恢复回到第 2 波布阵")
	_assert_eq(int(_main.get("wave")), 2, "A10 恢复波次仍为 2")
	_assert_eq(_main.get("draw_pile"), pre_pile, "A10 恢复抽牌顺序一致")
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("echo_hit", false)), "A10 恢复保留第 1 波命中")

	# 第 2 波胜利 -> 进 echo -> 读出第三行解锁校勘
	(_main.get("enemies") as Array).clear()
	(_main.get("spawn_queue") as Array).clear()
	_main.set("hp", 3600)
	_main.call("_finish_wave")
	_assert_eq(str(st.vera()["node"]), "echo", "A07 第二波胜利+echo_hit 落到 echo 节点")
	_main.call("_on_vera_action_triggered", "end", {"action": "to_ending"})
	_assert(st.has_bond("proofread"), "A07/M4 读出第三行永久解锁 proofread 羁绊")
	_assert_eq(int(st.data["xp"]), 60, "A07 首胜经验 60 入账")
	_assert_eq(int(st.data["repair_materials"]), 1, "A07 首胜材料 1 入账")

	# A09: 补读两份证词 + 归档 + 门廊重演实际使用「校勘」换序且第 2 波不重置
	_main.call("_on_vera_action_triggered", "sw", {"action": "switch_testimony"})
	_assert_eq((st.vera()["read_testimonies"] as Array).size(), 2, "A09 两份证词均已记录已读")
	_main.call("_on_vera_action_triggered", "ord", {"action": "to_order"})
	_main.call("_on_vera_action_triggered", "coda", {"action": "coda_swap"})
	_assert(bool(st.vera()["archived"]), "A09 余音选择后已归档")
	_main.call("_start_vera_gate_encounter", false)
	var dp2: Array = _main.get("draw_pile")
	dp2.clear()
	dp2.append("owl")
	dp2.append("knight")
	dp2.append("spike_trap")
	_assert(bool(_main.call("_vera_proofread_btn_visible")), "A09 重演门廊自动装备校勘按钮可见")
	_main.call("_open_vera_proofread_modal")
	_assert(bool(_main.get("vera_view").call("is_proofread_modal_open")), "A09 打开校勘弹层")
	var cancel_r := Rect2(0, 0, 1, 1)
	for hh in _main.get("vera_view").get("_proofread_hits"):
		if str(hh["id"]) == "cancel":
			cancel_r = hh["rect"]
	_main.call("_handle_vera_gate_modal_click", cancel_r.get_center())
	_assert(not bool((_main.get("vera_deck_meta") as Dictionary).get("proofread_used", false)), "A09 取消校勘不耗次数")
	_main.call("_open_vera_proofread_modal")
	var swap_r := Rect2()
	for hh in _main.get("vera_view").get("_proofread_hits"):
		if str(hh["id"]) == "swap":
			swap_r = hh["rect"]
	_main.call("_handle_vera_gate_modal_click", swap_r.get_center())
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("proofread_used", false)), "A09 交换后消耗本场次数")
	_assert_eq(_main.get("draw_pile"), ["owl", "spike_trap", "knight"], "A09 校勘实际改变了 draw_pile 顺序")
	(_main.get("enemies") as Array).clear()
	(_main.get("spawn_queue") as Array).clear()
	_main.call("_finish_wave")
	_assert(bool((_main.get("vera_deck_meta") as Dictionary).get("proofread_used", false)), "A09 第二波不重置校勘次数")
	_main.call("_exit_vera_gate_to_story", true)
	_assert_eq(str(_main.get("battle_context")), "classic", "退出门廊恢复 classic 上下文")

	# A11: 核对十波存档 run_save.json 字节未被修改
	if run_existed_before:
		var after_bytes := FileAccess.get_file_as_bytes(run_save_path)
		_assert(after_bytes == orig_run_bytes, "A11 原 run_save.json 字节完全未变")
	else:
		_assert(not FileAccess.file_exists(run_save_path), "A11 支线全程未生成或污染 run_save.json")

	# A12: 经典模式与竞速模式入口可正常切换
	_main.call("_enter_world_hub", false)
	_assert_eq(int(_main.get("phase")), 15, "A12 正常回到钟楼密室 Phase=15")

	# A13: 多尺寸布局计算检查（720x1280、390x844 -> ~720x1558、375x667 -> ~720x960 短比例）
	var vv: Node2D = _main.get("vera_view")
	_main.call("_enter_vera_story", "opening")
	vv.call("set_layout_metrics", Rect2(0, 0, 720, 1280), 0.0, 0.0, false)
	await process_frame
	await process_frame
	var snap_std: Dictionary = vv.call("get_last_layout_snapshot")
	_assert(float(snap_std["actions_top"]) <= 1280.0 and int(snap_std["hit_count"]) >= 4, "A13 720x1280 布局与热区正常 (hits=%d)" % int(snap_std["hit_count"]))
	vv.call("set_layout_metrics", Rect2(0, -140, 720, 1560), 50.0, 34.0, false)
	var snap_tall: Dictionary = vv.call("get_last_layout_snapshot")
	_assert(float(snap_tall["stage_bottom"]) > 200.0, "A13 长屏比例布局正常")
	vv.call("set_layout_metrics", Rect2(0, 0, 720, 960), 0.0, 0.0, false)
	var snap_short: Dictionary = vv.call("get_last_layout_snapshot")
	_assert(float(snap_short["actions_top"]) < 960.0 and float(snap_short["scroll_max"]) >= 0.0, "A13 极短屏主操作仍固定可见")

	print("\n=== Summary: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
