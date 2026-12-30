extends RefCounted

## 经典十波 M8 地形捷径与首领读条纯逻辑模块（零 UI / Node / main 依赖）

const ROAD_CELL_COUNT: int = 15
const ENTRY_OFFSET: float = 0.52

const KEY_LANTERN_RAIDER: String = "lantern_raider"
const KEY_SHORTCUT_ENTRY: String = "shortcut_entry"
const KEY_SHORTCUT_EXIT: String = "shortcut_exit"
const KEY_SHORTCUT_USED: String = "shortcut_used"
const KEY_SHORTCUT_SEALED: String = "shortcut_sealed"

const STATE_CHARGING: String = "charging"
const STATE_RESOLVED: String = "resolved"
const STATE_INTERRUPTED: String = "interrupted"

const ARMOR_CAP: int = 5
const IRON_WALL_ARMOR_GAIN: int = 2
const REWIND_HEAL_RATIO: float = 0.25
const ECLIPSE_HASTE_SECONDS: float = 5.0


static func shortcut(wave: int) -> Dictionary:
	match wave:
		4:
			return {"name": "断桥", "entry": 5, "exit": 8, "quota": 3}
		5:
			return {"name": "断桥", "entry": 5, "exit": 8, "quota": 4}
		7:
			return {"name": "暗渠", "entry": 1, "exit": 4, "quota": 5}
		8:
			return {"name": "暗渠", "entry": 1, "exit": 4, "quota": 6}
		9:
			return {"name": "镜门", "entry": 5, "exit": 10, "quota": 7}
		10:
			return {"name": "镜门", "entry": 5, "exit": 10, "quota": 9}
		_:
			return {}


static func mark_runners(queue: Array[Dictionary], wave: int) -> int:
	var cfg: Dictionary = shortcut(wave)
	if cfg.is_empty():
		return 0
	var entry: int = int(cfg["entry"])
	var exit_idx: int = int(cfg["exit"])
	var quota: int = int(cfg["quota"])

	var already: int = 0
	var fast_indices: Array[int] = []
	var fiend_indices: Array[int] = []

	for i: int in range(queue.size()):
		var item: Dictionary = queue[i]
		if item.has(KEY_SHORTCUT_ENTRY) and item.has(KEY_SHORTCUT_EXIT):
			already += 1
			continue
		var kind: String = str(item.get("kind", ""))
		if kind == "boss" or kind == "boss_final" or kind == "wraith":
			continue
		if bool(item.get(KEY_LANTERN_RAIDER, false)):
			continue
		if float(item.get("road_prog", -0.22)) > 0.0:
			continue
		if kind == "raven" or kind == "hound":
			fast_indices.append(i)
		elif kind == "fiend":
			fiend_indices.append(i)

	var remaining: int = quota - already
	if remaining <= 0:
		return already

	var chosen: Array[int] = _pick_evenly(fast_indices, mini(remaining, fast_indices.size()))
	var left_to_pick: int = remaining - chosen.size()
	if left_to_pick > 0:
		var extra: Array[int] = _pick_evenly(fiend_indices, mini(left_to_pick, fiend_indices.size()))
		for idx: int in extra:
			chosen.append(idx)

	for idx: int in chosen:
		var target: Dictionary = queue[idx]
		target[KEY_SHORTCUT_ENTRY] = entry
		target[KEY_SHORTCUT_EXIT] = exit_idx

	return already + chosen.size()


static func cross_shortcut(enemy: Dictionary, previous: float, current: float) -> float:
	if not enemy.has(KEY_SHORTCUT_ENTRY) or not enemy.has(KEY_SHORTCUT_EXIT):
		return current
	if bool(enemy.get(KEY_SHORTCUT_SEALED, false)):
		return current
	if bool(enemy.get(KEY_SHORTCUT_USED, false)):
		return current
	if bool(enemy.get("dead", false)):
		return current

	var entry: int = int(enemy[KEY_SHORTCUT_ENTRY])
	var exit_idx: int = int(enemy[KEY_SHORTCUT_EXIT])
	var max_prog: float = float(ROAD_CELL_COUNT - 1)
	if entry < 0 or exit_idx <= entry or exit_idx >= ROAD_CELL_COUNT:
		return current

	var trigger: float = float(entry) + ENTRY_OFFSET
	if previous < trigger and current >= trigger:
		var overflow: float = maxf(0.0, current - trigger)
		enemy[KEY_SHORTCUT_USED] = true
		return clampf(float(exit_idx) + overflow, float(exit_idx), max_prog)
	return current


static func seal_shortcut(queue: Array[Dictionary], enemies: Array[Dictionary]) -> int:
	var sealed_count: int = 0
	for item: Dictionary in queue:
		if _try_seal_actor(item, false):
			sealed_count += 1
	for enemy: Dictionary in enemies:
		if _try_seal_actor(enemy, true):
			sealed_count += 1
	return sealed_count


static func begin_cast(boss: Dictionary, wave: int) -> void:
	var kind: String = str(boss.get("kind", ""))
	if kind != "boss" and kind != "boss_final":
		return
	if bool(boss.get("dead", false)):
		return

	var cfg: Dictionary = cast_config(wave)
	if cfg.is_empty():
		return

	var duration: float = float(cfg["duration"])
	boss["cast_wave"] = wave
	boss["cast_left"] = duration
	boss["cast_total"] = duration
	boss["cast_name"] = str(cfg["name"])
	boss["cast_state"] = STATE_CHARGING


static func tick_cast(boss: Dictionary, delta: float) -> String:
	if not boss.has("cast_state"):
		return ""
	if str(boss.get("cast_state", "")) != STATE_CHARGING:
		return ""

	var is_dead: bool = bool(boss.get("dead", false)) or (boss.has("hp") and float(boss["hp"]) <= 0.0)
	var armor_broken: bool = boss.has("armor_left") and int(boss["armor_left"]) <= 0
	if is_dead or armor_broken:
		boss["cast_left"] = 0.0
		boss["cast_state"] = STATE_INTERRUPTED
		return STATE_INTERRUPTED

	var left: float = float(boss.get("cast_left", 0.0)) - maxf(0.0, delta)
	if left > 0.0:
		boss["cast_left"] = left
		return ""

	boss["cast_left"] = 0.0
	boss["cast_state"] = STATE_RESOLVED
	var cast_name: String = str(boss.get("cast_name", ""))
	_apply_cast_effect(boss, cast_name)
	return cast_name


static func cast_config(wave: int) -> Dictionary:
	match wave:
		3:
			return {"name": "铁壁", "duration": 3.6}
		5:
			return {"name": "逆时", "duration": 3.2}
		8:
			return {"name": "蚀日", "duration": 3.0}
		10:
			return {"name": "裂界", "duration": 2.8}
		_:
			return {}


static func _apply_cast_effect(boss: Dictionary, cast_name: String) -> void:
	match cast_name:
		"铁壁":
			var cur_armor: int = maxi(0, int(boss.get("armor_left", 0)))
			boss["armor_left"] = mini(ARMOR_CAP, cur_armor + IRON_WALL_ARMOR_GAIN)
		"逆时":
			var max_hp: float = maxf(0.0, float(boss.get("max_hp", boss.get("hp", 0.0))))
			var cur_hp: float = float(boss.get("hp", max_hp))
			boss["hp"] = minf(max_hp, cur_hp + max_hp * REWIND_HEAL_RATIO)
		"蚀日":
			boss["haste_t"] = maxf(float(boss.get("haste_t", 0.0)), ECLIPSE_HASTE_SECONDS)
		"裂界":
			boss["boss_skill_cd"] = 0.0


static func _try_seal_actor(actor: Dictionary, check_dead: bool) -> bool:
	if not actor.has("boss_arrival") and (not actor.has(KEY_SHORTCUT_ENTRY) or not actor.has(KEY_SHORTCUT_EXIT)):
		return false
	if check_dead and bool(actor.get("dead", false)):
		return false
	if bool(actor.get(KEY_SHORTCUT_USED, false)):
		return false
	if bool(actor.get(KEY_SHORTCUT_SEALED, false)):
		return false
	actor[KEY_SHORTCUT_SEALED] = true
	return true


static func _pick_evenly(indices: Array[int], count: int) -> Array[int]:
	var out: Array[int] = []
	var total: int = indices.size()
	if count <= 0 or total == 0:
		return out
	if count >= total:
		for idx: int in indices:
			out.append(idx)
		return out
	for k: int in range(count):
		var pick_pos: int = int(floor((float(k) + 0.5) * float(total) / float(count)))
		pick_pos = clampi(pick_pos, 0, total - 1)
		out.append(indices[pick_pos])
	return out

# 羁绊由本局遗物实时推导，储存的只有该局已经消耗的效果。
const PORTAL_COLOR := Color("80eddb")
const FAMILIES := {"serpent":"破阵", "crown":"破阵", "chalice":"长明", "compass":"长明", "bell":"长明", "keys":"烬火", "hourglass":"烬火", "eye":"烬火"}
const BONUSES := {"长明":"每路首岗多照一只", "破阵":"首次重击破两层甲", "烬火":"完美暗牌多触发一次"}

static func family(id: String) -> String:
	return str(FAMILIES.get(id, ""))

static func family_count(owned: Array[String], wanted: String) -> int:
	var count := 0
	for id in owned:
		if family(id) == wanted:
			count += 1
	return count

# 保留洗牌结果，每个流派先出一件，余位再从候补中补齐。
static func draft(pool: Array[String]) -> Array[String]:
	var seen := {}
	var options: Array[String] = []
	for id in pool:
		var key := family(id)
		if not seen.has(key):
			seen[key] = true
			options.append(id)
		if options.size() == 3:
			return options
	for id in pool:
		if not options.has(id):
			options.append(id)
		if options.size() == 3:
			break
	return options

static func cast_effect(wave: int) -> String:
	return str({3:"护甲 +2", 5:"回复25%生命", 8:"加速5秒", 10:"召唤猎犬"}.get(wave,""))
