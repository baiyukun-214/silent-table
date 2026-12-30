class_name AdventureStore
extends RefCounted

## 《灰雾之上》独立冒险存档管理器（单一写入者）
## 负责版本校验、备份、临时文件原子替换、奖励去重与坏档恢复。
## 绝不读写或修改经典十波模式的 run_save.json / meta_save.json。

const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")
const AshBridgeScript = preload("res://scripts/adventure/ash_bridge.gd")

const DEFAULT_SAVE_PATH := "user://adventure_save.json"
const SAVE_VERSION := 2
const MIN_SAVE_VERSION := 1

const BASE_OWNED_CARDS: Array[String] = [
	"owl", "wolf", "eagle", "knight",
	"spike_trap", "chain_fuse", "eclipse_mirror",
	"draw_tome", "fusion_pact",
]

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}
var last_error: String = ""
var read_only_high_version: bool = false
var recovered_from_backup: bool = false
var migrated_from_v1: bool = false
var deck_warnings: Array[String] = []
var repaired_deck_ids: Array[String] = []
var simulate_write_fail: bool = false # 仅供自动化测试 A10 / B08 模拟写盘失败

func _init(custom_path: String = "") -> void:
	if custom_path != "":
		save_path = custom_path
	data = make_default_data()

func set_save_path(path: String) -> void:
	save_path = path if path != "" else DEFAULT_SAVE_PATH

func tmp_path() -> String:
	return save_path + ".tmp"

func backup_path() -> String:
	return save_path + ".bak"

static func make_default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"owned_cards": BASE_OWNED_CARDS.duplicate(),
		"xp": 0,
		"repair_materials": 0,
		"claimed": [],
		"bonds": [],
		"active_deck": "A",
		"decks": AdventureDeckScript.default_decks(),
		"vera": make_default_vera(),
		"active_battle": null,
		"bridge": AshBridgeScript.make_default_bridge(),
		"box_rank": 0,
		"bridge_battle": null,
	}

static func make_default_vera() -> Dictionary:
	return {
		"node": "opening",
		"clues": [],
		"turned": false,
		"puzzle_solved": false,
		"errors": 0,
		"marks": [],
		"first_witness": "",
		"read_testimonies": [],
		"reading_witness": "",
		"replace_slot": -1,
		"stag_undo_card": {},
		"gate_won": false,
		"echo_ready": false,
		"echo_unlocked": false,
		"archived": false,
		"coda_swapped": false,
	}

static func _append_unique(arr: Array, val: String) -> void:
	if val == "":
		return
	for existing in arr:
		if str(existing) == val:
			return
	arr.append(val)

static func _dedupe_string_array(raw: Variant) -> Array:
	var out: Array = []
	if raw is Array:
		for item in raw:
			_append_unique(out, str(item))
	return out

static func normalize_data_with_meta(raw: Dictionary) -> Dictionary:
	var out := make_default_data()
	var src_ver := int(raw.get("version", MIN_SAVE_VERSION))
	var is_v1_migration := (src_ver == 1 or not (raw.get("decks", null) is Dictionary))
	out["version"] = SAVE_VERSION
	var owned := _dedupe_string_array(raw.get("owned_cards", []))
	for cid in BASE_OWNED_CARDS:
		_append_unique(owned, cid)
	out["owned_cards"] = owned
	out["xp"] = maxi(0, int(raw.get("xp", 0)))
	out["repair_materials"] = maxi(0, int(raw.get("repair_materials", 0)))
	out["claimed"] = _dedupe_string_array(raw.get("claimed", []))
	out["bonds"] = _dedupe_string_array(raw.get("bonds", []))

	# 不变式修复（先行确保已领三眼鹿，以便 v1 迁入准确恢复 replace_slot）
	var claimed_arr: Array = out["claimed"]
	if claimed_arr.has("vera.stag"):
		_append_unique(out["owned_cards"], "stag")

	var vera_def := make_default_vera()
	var vera_raw: Variant = raw.get("vera", {})
	if vera_raw is Dictionary:
		var v: Dictionary = vera_raw
		vera_def["node"] = str(v.get("node", "opening"))
		vera_def["clues"] = _dedupe_string_array(v.get("clues", []))
		vera_def["turned"] = bool(v.get("turned", false))
		vera_def["puzzle_solved"] = bool(v.get("puzzle_solved", false))
		vera_def["errors"] = maxi(0, int(v.get("errors", 0)))
		var marks_clean: Array = []
		var marks_raw: Variant = v.get("marks", [])
		if marks_raw is Array:
			for m in marks_raw:
				var mi := int(m)
				if mi >= 0 and mi <= 2 and not marks_clean.has(mi):
					marks_clean.append(mi)
		vera_def["marks"] = marks_clean
		var fw := str(v.get("first_witness", ""))
		vera_def["first_witness"] = fw if (fw == "vera" or fw == "sylvie") else ""
		vera_def["read_testimonies"] = _dedupe_string_array(v.get("read_testimonies", []))
		var rw := str(v.get("reading_witness", ""))
		vera_def["reading_witness"] = rw if (rw == "vera" or rw == "sylvie") else str(vera_def["first_witness"])
		var slot := int(v.get("replace_slot", -1))
		if slot < -1 or slot > 3:
			slot = -1
		if not (out["owned_cards"] as Array).has("stag"):
			slot = -1
		vera_def["replace_slot"] = slot
		var undo_raw: Variant = v.get("stag_undo_card", {})
		var undo_clean: Dictionary = {}
		if undo_raw is Dictionary:
			for uk in (undo_raw as Dictionary).keys():
				var uv := str((undo_raw as Dictionary)[uk])
				if AdventureDeckScript.is_base_allowed_card(uv):
					undo_clean[str(uk)] = uv
		vera_def["stag_undo_card"] = undo_clean
		vera_def["gate_won"] = bool(v.get("gate_won", false))
		vera_def["echo_ready"] = bool(v.get("echo_ready", false))
		vera_def["echo_unlocked"] = bool(v.get("echo_unlocked", false))
		vera_def["archived"] = bool(v.get("archived", false))
		vera_def["coda_swapped"] = bool(v.get("coda_swapped", false))
	out["vera"] = vera_def

	if claimed_arr.has("vera.stag"):
		out["vera"]["puzzle_solved"] = true
	if claimed_arr.has("vera.gate.first_win"):
		out["vera"]["gate_won"] = true
	if claimed_arr.has("vera.proofread"):
		_append_unique(out["bonds"], "proofread")
		out["vera"]["echo_unlocked"] = true

	var ab: Variant = raw.get("active_battle", null)
	if ab is Dictionary and not (ab as Dictionary).is_empty():
		out["active_battle"] = (ab as Dictionary).duplicate(true)
	else:
		out["active_battle"] = null

	var bridge_def := AshBridgeScript.make_default_bridge()
	var bridge_raw: Variant = raw.get("bridge", {})
	if bridge_raw is Dictionary:
		var br: Dictionary = bridge_raw
		bridge_def["clues"] = _dedupe_string_array(br.get("clues", []))
		bridge_def["solved"] = bool(br.get("solved", false))
		bridge_def["won"] = bool(br.get("won", false))
	out["bridge"] = bridge_def
	if claimed_arr.has("bridge.first_win"):
		out["bridge"]["won"] = true
		_append_unique(out["owned_cards"], "time_snare")

	out["box_rank"] = clampi(int(raw.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)

	var bb: Variant = raw.get("bridge_battle", null)
	if bb is Dictionary and not (bb as Dictionary).is_empty():
		out["bridge_battle"] = (bb as Dictionary).duplicate(true)
	else:
		out["bridge_battle"] = null

	var warnings: Array = []
	var repaired_ids: Array = []
	if is_v1_migration:
		# v1 -> v2 迁移：A 复原原先四张起手（含合法 replace_slot）和 12 张后备；B 使用重甲开局
		out["active_deck"] = "A"
		out["decks"] = {
			"A": AdventureDeckScript.migrate_v1_deck_a(out["owned_cards"], int(out["vera"]["replace_slot"])),
			"B": AdventureDeckScript.default_deck("B"),
		}
	else:
		# v2 读取：旧 vera.replace_slot 只供兼容，绝不再覆盖新版 decks
		var deck_res := AdventureDeckScript.repair_decks_in_save({
			"owned_cards": out["owned_cards"],
			"active_deck": raw.get("active_deck", "A"),
			"decks": raw.get("decks", {}),
		})
		out["active_deck"] = str(deck_res["active_deck"])
		out["decks"] = deck_res["decks"]
		warnings = deck_res["warnings"]
		repaired_ids = deck_res["repaired_ids"]

	return {
		"data": out,
		"migrated_from_v1": is_v1_migration and src_ver == 1,
		"deck_warnings": warnings,
		"repaired_deck_ids": repaired_ids,
	}

static func normalize_data(raw: Dictionary) -> Dictionary:
	return normalize_data_with_meta(raw)["data"] as Dictionary

static func _validate_parsed(parsed: Variant) -> int:
	# 返回值：0=有效，1=结构损坏，2=未知高版本
	if not (parsed is Dictionary):
		return 1
	var d: Dictionary = parsed
	if not d.has("version") or not (d["version"] is int or d["version"] is float):
		return 1
	var ver := int(d["version"])
	if ver > SAVE_VERSION:
		return 2
	if ver < MIN_SAVE_VERSION:
		return 1
	if not (d.get("owned_cards", null) is Array):
		return 1
	if not (d.get("claimed", null) is Array):
		return 1
	if not (d.get("bonds", null) is Array):
		return 1
	if not (d.get("vera", null) is Dictionary):
		return 1
	return 0

func _read_and_validate(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"status": -1, "data": null}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"status": 1, "data": null}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return {"status": 1, "data": null}
	var parsed: Variant = json.data
	var code := _validate_parsed(parsed)
	return {"status": code, "data": parsed}

func load_store() -> bool:
	last_error = ""
	read_only_high_version = false
	recovered_from_backup = false
	migrated_from_v1 = false
	deck_warnings.clear()
	repaired_deck_ids.clear()

	var main_res := _read_and_validate(save_path)
	var main_status := int(main_res["status"])
	if main_status == 0:
		var meta := normalize_data_with_meta(main_res["data"] as Dictionary)
		data = meta["data"]
		migrated_from_v1 = bool(meta["migrated_from_v1"])
		deck_warnings.clear()
		for w_v in meta["deck_warnings"]:
			deck_warnings.append(str(w_v))
		repaired_deck_ids.clear()
		for rid_v in meta["repaired_deck_ids"]:
			repaired_deck_ids.append(str(rid_v))
		return true
	if main_status == 2:
		# 保留未知高版本原文件，禁止直接覆盖
		read_only_high_version = true
		last_error = "发现更高版本的冒险存档，已进入只读保护模式，未覆盖原文件。"
		data = make_default_data()
		return false

	# 主档缺失或损坏：尝试读取备份
	var bak_res := _read_and_validate(backup_path())
	if int(bak_res["status"]) == 0:
		var bak_meta := normalize_data_with_meta(bak_res["data"] as Dictionary)
		data = bak_meta["data"]
		migrated_from_v1 = bool(bak_meta["migrated_from_v1"])
		deck_warnings.clear()
		for w_v in bak_meta["deck_warnings"]:
			deck_warnings.append(str(w_v))
		repaired_deck_ids.clear()
		for rid_v in bak_meta["repaired_deck_ids"]:
			repaired_deck_ids.append(str(rid_v))
		recovered_from_backup = true
		if main_status == 1:
			last_error = "主存档已损坏，已从备份恢复。"
		return true

	data = make_default_data()
	if main_status == 1:
		last_error = "主存档损坏且无可用备份，已初始化新档（原文件保留）。"
	return main_status == -1

func snapshot() -> Dictionary:
	return data.duplicate(true)

func vera() -> Dictionary:
	return data["vera"] as Dictionary

func bridge() -> Dictionary:
	if not (data.get("bridge", null) is Dictionary):
		data["bridge"] = AshBridgeScript.make_default_bridge()
	return data["bridge"] as Dictionary

func has_card(card_id: String) -> bool:
	return (data.get("owned_cards", []) as Array).has(card_id)

func has_bond(bond_id: String) -> bool:
	return (data.get("bonds", []) as Array).has(bond_id)

func has_claimed(claim_id: String) -> bool:
	return (data.get("claimed", []) as Array).has(claim_id)

func _ensure_parent_dir() -> bool:
	var abs_path := ProjectSettings.globalize_path(save_path)
	var parent_dir := abs_path.get_base_dir()
	if parent_dir == "":
		return false
	if DirAccess.dir_exists_absolute(parent_dir):
		return true
	return DirAccess.make_dir_recursive_absolute(parent_dir) == OK

func _copy_file_bytes(src_abs: String, dst_abs: String) -> bool:
	if not FileAccess.file_exists(src_abs):
		return false
	var bytes := FileAccess.get_file_as_bytes(src_abs)
	if bytes.is_empty():
		return false
	var out := FileAccess.open(dst_abs, FileAccess.WRITE)
	if out == null:
		return false
	out.store_buffer(bytes)
	out.flush()
	out.close()
	return true

func commit(candidate: Dictionary) -> bool:
	last_error = ""
	if read_only_high_version:
		last_error = "当前为高版本存档只读保护模式，已阻止覆盖原文件。"
		return false
	if simulate_write_fail:
		last_error = "写入存档失败（模拟错误），原进度已保留，请重试。"
		return false

	var normalized := normalize_data(candidate)
	if _validate_parsed(normalized) != 0:
		last_error = "候选存档数据校验未通过。"
		return false
	if not _ensure_parent_dir():
		last_error = "无法创建存档目录。"
		return false

	var abs_main := ProjectSettings.globalize_path(save_path)
	var abs_tmp := ProjectSettings.globalize_path(tmp_path())
	var abs_bak := ProjectSettings.globalize_path(backup_path())
	var json_text := JSON.stringify(normalized, "\t")

	# 1. 写入同目录临时文件
	var file := FileAccess.open(abs_tmp, FileAccess.WRITE)
	if file == null:
		last_error = "无法打开临时存档文件写入。"
		return false
	file.store_string(json_text)
	file.flush()
	file.close()

	# 2. 关闭并重读校验
	var check := _read_and_validate(abs_tmp)
	if int(check["status"]) != 0:
		if FileAccess.file_exists(abs_tmp):
			DirAccess.remove_absolute(abs_tmp)
		last_error = "临时存档重读校验失败，已保留旧档。"
		return false

	# 3. 备份当前可用正式文件
	if FileAccess.file_exists(abs_main):
		var main_check := _read_and_validate(abs_main)
		if int(main_check["status"]) == 0:
			_copy_file_bytes(abs_main, abs_bak)

	# 4. 原子替换正式文件（macOS/Linux rename 覆盖同目录文件；若跨平台失败则回退删后移）
	var rename_err := DirAccess.rename_absolute(abs_tmp, abs_main)
	if rename_err != OK:
		if FileAccess.file_exists(abs_main) and FileAccess.file_exists(abs_bak):
			DirAccess.remove_absolute(abs_main)
			rename_err = DirAccess.rename_absolute(abs_tmp, abs_main)
		if rename_err != OK:
			if FileAccess.file_exists(abs_bak) and not FileAccess.file_exists(abs_main):
				_copy_file_bytes(abs_bak, abs_main)
			if FileAccess.file_exists(abs_tmp):
				DirAccess.remove_absolute(abs_tmp)
			last_error = "原子替换存档文件失败（err=%d），已保留旧档。" % rename_err
			return false

	data = normalized
	recovered_from_backup = false
	return true

func commit_with_mutator(mutator: Callable) -> bool:
	var candidate := snapshot()
	mutator.call(candidate)
	return commit(candidate)

# ── 一次性奖励与原子业务提交 ─────────────────────────────────────────────────
func claim_stag_witness(who: String) -> Dictionary:
	var norm_who := "sylvie" if who == "sylvie" else "vera"
	var candidate := snapshot()
	var v: Dictionary = candidate["vera"]
	var already_claimed := (candidate["claimed"] as Array).has("vera.stag")
	if str(v.get("first_witness", "")) == "":
		v["first_witness"] = norm_who
	if str(v.get("reading_witness", "")) == "":
		v["reading_witness"] = str(v["first_witness"])
	v["puzzle_solved"] = true
	v["turned"] = true
	v["marks"] = []
	v["node"] = "gain"
	_append_unique(candidate["owned_cards"], "stag")
	_append_unique(candidate["claimed"], "vera.stag")
	var ok := commit(candidate)
	return {"ok": ok, "newly_claimed": ok and not already_claimed, "error": last_error}

func claim_gate_victory(echo_hit: bool) -> Dictionary:
	var candidate := snapshot()
	var v: Dictionary = candidate["vera"]
	var already_first_win := (candidate["claimed"] as Array).has("vera.gate.first_win")
	candidate["active_battle"] = null
	v["gate_won"] = true
	if not already_first_win:
		_append_unique(candidate["claimed"], "vera.gate.first_win")
		candidate["xp"] = int(candidate.get("xp", 0)) + 60
		candidate["repair_materials"] = int(candidate.get("repair_materials", 0)) + 1
	if echo_hit:
		v["echo_ready"] = true
		v["node"] = "echo"
	else:
		# 普通胜利不把已解锁的隐藏/归档状态改回未解
		v["node"] = "normal"
	var ok := commit(candidate)
	return {
		"ok": ok,
		"first_win": ok and not already_first_win,
		"secret": echo_hit,
		"error": last_error,
	}

func claim_proofread_bond() -> Dictionary:
	var candidate := snapshot()
	var v: Dictionary = candidate["vera"]
	var already_claimed := (candidate["claimed"] as Array).has("vera.proofread")
	v["echo_unlocked"] = true
	v["echo_ready"] = false
	v["node"] = "ending"
	var target_w := str(v.get("reading_witness", ""))
	if target_w != "vera" and target_w != "sylvie":
		target_w = str(v.get("first_witness", ""))
	if target_w != "vera" and target_w != "sylvie":
		target_w = "vera"
	v["reading_witness"] = target_w
	_append_unique(v["read_testimonies"], target_w)
	_append_unique(candidate["claimed"], "vera.proofread")
	_append_unique(candidate["bonds"], "proofread")
	var ok := commit(candidate)
	return {"ok": ok, "newly_claimed": ok and not already_claimed, "error": last_error}

func clear_active_battle(target_node: String = "") -> bool:
	var candidate := snapshot()
	candidate["active_battle"] = null
	if target_node != "":
		candidate["vera"]["node"] = target_node
	return commit(candidate)

func save_active_battle(battle_payload: Dictionary) -> bool:
	var candidate := snapshot()
	candidate["active_battle"] = battle_payload.duplicate(true)
	return commit(candidate)

func claim_bridge_victory() -> Dictionary:
	var candidate := snapshot()
	if not (candidate.get("bridge", null) is Dictionary):
		candidate["bridge"] = AshBridgeScript.make_default_bridge()
	var br: Dictionary = candidate["bridge"]
	var already_first_win := (candidate["claimed"] as Array).has("bridge.first_win")
	# 严禁污染维拉剧情及门廊快照 active_battle
	candidate["bridge_battle"] = null
	br["won"] = true
	if not already_first_win:
		_append_unique(candidate["claimed"], "bridge.first_win")
		_append_unique(candidate["owned_cards"], "time_snare")
		candidate["xp"] = int(candidate.get("xp", 0)) + 60
		candidate["repair_materials"] = int(candidate.get("repair_materials", 0)) + 1
	var ok := commit(candidate)
	return {
		"ok": ok,
		"first_win": ok and not already_first_win,
		"error": last_error,
	}

func repair_box() -> Dictionary:
	var cur_rank := clampi(int(data.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)
	if cur_rank >= AshBridgeScript.MAX_BOX_RANK:
		return {"ok": false, "error": "牌匣已达最高阶（%d 阶）。" % AshBridgeScript.MAX_BOX_RANK}
	var cur_mats := maxi(0, int(data.get("repair_materials", 0)))
	if cur_mats < AshBridgeScript.REPAIR_MATERIAL_COST:
		return {"ok": false, "error": "修复材料不足（需要 %d 份，当前 %d 份）。" % [AshBridgeScript.REPAIR_MATERIAL_COST, cur_mats]}
	var candidate := snapshot()
	candidate["repair_materials"] = cur_mats - AshBridgeScript.REPAIR_MATERIAL_COST
	candidate["box_rank"] = cur_rank + 1
	var ok := commit(candidate)
	return {"ok": ok, "error": last_error}

func save_bridge_battle(battle_payload: Dictionary) -> bool:
	var candidate := snapshot()
	candidate["bridge_battle"] = battle_payload.duplicate(true)
	return commit(candidate)

func clear_bridge_battle() -> bool:
	var candidate := snapshot()
	candidate["bridge_battle"] = null
	return commit(candidate)

# ── 冒险牌组（A/B 双预设，保存与切换均不改动 active_battle）─────────────────
func active_deck_id() -> String:
	var did := str(data.get("active_deck", "A"))
	return did if AdventureDeckScript.deck_id_valid(did) else "A"

func get_deck(deck_id: String) -> Array[String]:
	return AdventureDeckScript.get_deck_by_id(data, deck_id)

func get_active_deck() -> Array[String]:
	return AdventureDeckScript.get_active_deck(data)

func save_deck(deck_id: String, cards: Array, set_as_active: bool = false) -> Dictionary:
	if not AdventureDeckScript.deck_id_valid(deck_id):
		return {"ok": false, "error": "未知牌组方案：%s" % deck_id}
	var owned: Array = data.get("owned_cards", [])
	var vres := AdventureDeckScript.validate_deck(cards, owned)
	if not bool(vres["ok"]):
		var errs: Array = vres["errors"]
		return {"ok": false, "error": str(errs[0]) if not errs.is_empty() else "牌组校验未通过", "errors": errs}
	var candidate := snapshot()
	if not (candidate.get("decks", null) is Dictionary):
		candidate["decks"] = AdventureDeckScript.default_decks()
	candidate["decks"][deck_id] = (vres["deck"] as Array).duplicate()
	if set_as_active:
		candidate["active_deck"] = deck_id
	var ok := commit(candidate)
	if ok:
		repaired_deck_ids.erase(deck_id)
	return {"ok": ok, "error": last_error}

func set_active_deck(deck_id: String) -> Dictionary:
	if not AdventureDeckScript.deck_id_valid(deck_id):
		return {"ok": false, "error": "未知牌组方案：%s" % deck_id}
	var candidate := snapshot()
	candidate["active_deck"] = deck_id
	var ok := commit(candidate)
	return {"ok": ok, "error": last_error}

func copy_deck(from_id: String, to_id: String) -> Dictionary:
	if not AdventureDeckScript.deck_id_valid(from_id) or not AdventureDeckScript.deck_id_valid(to_id):
		return {"ok": false, "error": "未知牌组方案。"}
	var src := get_deck(from_id)
	return save_deck(to_id, src, false)

func consume_deck_warnings() -> Array[String]:
	var out := deck_warnings.duplicate()
	deck_warnings.clear()
	return out
