class_name CardData
extends RefCounted

# ── Locked Vintage Tarot Woodcut Palette ─────────────────────────────────────
const COL_BG := Color("141311")
const COL_SLATE_DARK := Color("1E1D1B")
const COL_SLATE_MID := Color("282622")
const COL_SLATE_ALT := Color("23211E")
const COL_BRASS := Color("A6894C")
const COL_BRASS_LIGHT := Color("D4BA7A")
const COL_BRASS_DARK := Color("5D4B28")
const COL_IVORY := Color("D8CCB4")
const COL_IVORY_LIGHT := Color("EFE5D0")
const COL_IVORY_SHADOW := Color("8F846E")
const COL_WAX := Color("8C2323")
const COL_WAX_LIGHT := Color("B83232")
const COL_INK := Color("0D0C0B")
const COL_INK_EDGE := Color("2A2622")
const COL_AMBER := Color("E8A848")
const COL_GOLD_FX := Color("F5D27A")
const COL_GOLD_BRIGHT := Color("FFF4CC")
const COL_ICE := Color("7EAAC4")
const COL_STORM := Color("C4A6FF")
const COL_POISON := Color("88B27A")

# ── Card Types ───────────────────────────────────────────────────────────────
enum CardType { UNIT, TRAP, SPELL }

const CARDS: Dictionary = {
	# 基础守卫（象牙石雕 + 石座）
	"owl": {
		"id": "owl", "name": "夜枭", "type": CardType.UNIT, "cost": 2,
		"short": "远程快射", "dmg": 28.0, "rate": 0.95, "range": 4.2, "tier": 1,
		"color": COL_IVORY, "roman": "I"
	},
	"wolf": {
		"id": "wolf", "name": "霜狼", "type": CardType.UNIT, "cost": 2,
		"short": "寒霜减速", "dmg": 22.0, "rate": 1.15, "range": 2.6, "tier": 1,
		"slow": 0.45, "color": COL_ICE, "roman": "II"
	},
	"eagle": {
		"id": "eagle", "name": "雷鹰", "type": CardType.UNIT, "cost": 3,
		"short": "连锁闪电", "dmg": 34.0, "rate": 1.35, "range": 3.4, "tier": 1,
		"chain_hits": 2, "color": COL_GOLD_FX, "roman": "III"
	},
	"knight": {
		"id": "knight", "name": "重甲骑", "type": CardType.UNIT, "cost": 3,
		"short": "阻挡反伤", "dmg": 24.0, "rate": 1.10, "range": 1.25, "tier": 1,
		"block": 2, "color": COL_BRASS_LIGHT, "roman": "IV"
	},
	"stag": {
		"id": "stag", "name": "三眼鹿", "type": CardType.UNIT, "cost": 2,
		"short": "每波+2灵气", "dmg": 14.0, "rate": 1.5, "range": 2.2, "tier": 1,
		"mana_gen": 2, "color": COL_IVORY_LIGHT, "roman": "V"
	},
	"scorpion": {
		"id": "scorpion", "name": "毒蝎", "type": CardType.UNIT, "cost": 2,
		"short": "剧毒蚀甲", "dmg": 18.0, "rate": 1.05, "range": 3.0, "tier": 1,
		"poison_dps": 16.0, "poison_dur": 3.2, "color": COL_POISON, "roman": "XIII"
	},
	"gargoyle": {
		"id": "gargoyle", "name": "石像鬼", "type": CardType.UNIT, "cost": 3,
		"short": "重击破甲", "dmg": 42.0, "rate": 1.45, "range": 2.4, "tier": 1,
		"armor_break": 1.28, "color": COL_IVORY_SHADOW, "roman": "XIV"
	},

	# 上位融合/献祭神兽（烫金底座）
	"storm_eagle": {
		"id": "storm_eagle", "name": "风暴天鹰", "type": CardType.UNIT, "cost": 0,
		"short": "冰雷群击", "dmg": 58.0, "rate": 1.0, "range": 4.2, "tier": 2,
		"slow": 0.40, "chain_hits": 3, "color": COL_STORM, "roman": "XV"
	},
	"colossus": {
		"id": "colossus", "name": "圣殿巨像", "type": CardType.UNIT, "cost": 0,
		"short": "广域震击", "dmg": 72.0, "rate": 1.25, "range": 1.9, "tier": 2,
		"block": 4, "aoe": 1.2, "color": COL_BRASS_LIGHT, "roman": "XVI"
	},
	"prophet": {
		"id": "prophet", "name": "星界先知", "type": CardType.UNIT, "cost": 0,
		"short": "翻牌射双箭", "dmg": 46.0, "rate": 0.9, "range": 5.0, "tier": 2,
		"mana_gen": 2, "on_flip_bolts": 2, "color": COL_GOLD_BRIGHT, "roman": "XVII"
	},
	"plague_hydra": {
		"id": "plague_hydra", "name": "蚀毒多头蛇", "type": CardType.UNIT, "cost": 0,
		"short": "冰毒传染", "dmg": 44.0, "rate": 0.95, "range": 3.8, "tier": 2,
		"slow": 0.42, "poison_dps": 26.0, "poison_dur": 3.6, "poison_spread": true,
		"color": COL_POISON, "roman": "XVIII"
	},
	"obsidian_seraph": {
		"id": "obsidian_seraph", "name": "黑曜炽天使", "type": CardType.UNIT, "cost": 0,
		"short": "破甲天雷", "dmg": 66.0, "rate": 1.15, "range": 4.0, "tier": 2,
		"chain_hits": 2, "armor_break": 1.35, "color": COL_GOLD_BRIGHT, "roman": "XIX"
	},

	# 暗纹盖卡（陷阱）
	"spike_trap": {
		"id": "spike_trap", "name": "尖刺阵", "type": CardType.TRAP, "cost": 1,
		"short": "定身+易伤", "dmg": 75.0, "trigger": "step", "tag": "定身", "radius_cells": 0.95, "roman": "VI"
	},
	"eclipse_mirror": {
		"id": "eclipse_mirror", "name": "日蚀镜", "type": CardType.TRAP, "cost": 2,
		"short": "击退并重伤", "dmg": 90.0, "trigger": "low_hp", "tag": "半血", "radius_cells": 1.40, "roman": "VII"
	},
	"chain_fuse": {
		"id": "chain_fuse", "name": "连环引信", "type": CardType.TRAP, "cost": 1,
		"short": "引爆相邻暗牌", "dmg": 55.0, "trigger": "step", "tag": "连爆", "radius_cells": 1.10, "roman": "VIII"
	},
	"chalice_doom": {
		"id": "chalice_doom", "name": "亡语圣杯", "type": CardType.TRAP, "cost": 2,
		"short": "击杀爆周边", "dmg": 115.0, "trigger": "death", "tag": "亡语", "radius_cells": 1.45, "roman": "IX"
	},
	"blood_altar": {
		"id": "blood_altar", "name": "血祭祭坛", "type": CardType.TRAP, "cost": 1,
		"short": "伤敌回道心", "dmg": 65.0, "trigger": "step", "tag": "回血", "radius_cells": 1.10, "roman": "XX"
	},
	"time_snare": {
		"id": "time_snare", "name": "时停沙网", "type": CardType.TRAP, "cost": 2,
		"short": "广域时停", "dmg": 55.0, "trigger": "step", "tag": "时停", "radius_cells": 1.35, "roman": "XXI"
	},
	"mirror_curse": {
		"id": "mirror_curse", "name": "镜咒反噬", "type": CardType.TRAP, "cost": 2,
		"short": "按血反噬", "dmg": 60.0, "trigger": "step", "tag": "反噬", "radius_cells": 1.15, "roman": "XXII"
	},

	# 即时术法
	"fusion_pact": {
		"id": "fusion_pact", "name": "融合契约", "type": CardType.SPELL, "cost": 1,
		"short": "合体上位神兽", "roman": "X"
	},
	"draw_tome": {
		"id": "draw_tome", "name": "秘典抽牌", "type": CardType.SPELL, "cost": 1,
		"short": "立刻抽 2 张", "roman": "XI"
	},
	"overload": {
		"id": "overload", "name": "黑金超载", "type": CardType.SPELL, "cost": 1,
		"short": "连锁倍率+0.5", "roman": "XII"
	},
	"soul_harvest": {
		"id": "soul_harvest", "name": "灵魂收割", "type": CardType.SPELL, "cost": 2,
		"short": "全屏斩杀回灵", "roman": "XXIII"
	},
	"trap_echo": {
		"id": "trap_echo", "name": "暗牌回响", "type": CardType.SPELL, "cost": 2,
		"short": "双格自动埋雷", "roman": "XXIV"
	},
}

# 抽牌卡池权重
const DRAW_POOL: Array[String] = [
	"owl", "owl",
	"wolf", "wolf",
	"eagle", "eagle",
	"knight", "knight",
	"stag",
	"scorpion", "scorpion",
	"gargoyle", "gargoyle",
	"spike_trap", "spike_trap",
	"eclipse_mirror",
	"chain_fuse", "chain_fuse",
	"chalice_doom",
	"blood_altar",
	"time_snare",
	"mirror_curse",
	"fusion_pact", "fusion_pact",
	"draw_tome",
	"overload",
	"soul_harvest",
	"trap_echo",
]

# 开局抽牌堆（配合起手 4 张手牌构成 16 张初始牌组，融入新卡毒蝎与血祭祭坛）
const STARTER_DRAW_PILE: Array[String] = [
	"owl", "wolf", "eagle", "knight", "scorpion", "gargoyle",
	"spike_trap", "blood_altar", "chain_fuse",
	"fusion_pact", "draw_tome", "soul_harvest",
]

# 波次战后三选一构筑奖励池（覆盖全部 19 种可构筑卡牌）
const REWARD_POOL: Array[String] = [
	"owl", "wolf", "eagle", "knight", "stag", "scorpion", "gargoyle",
	"spike_trap", "eclipse_mirror", "chain_fuse", "chalice_doom",
	"blood_altar", "time_snare", "mirror_curse",
	"fusion_pact", "draw_tome", "overload", "soul_harvest", "trap_echo",
]

# 出现守关妖王 Boss 的波次（第 3/5/8 波击败后先择法器再择牌）
const BOSS_WAVES: Array[int] = [3, 5, 8, 10]

# 融合配方（两张基础怪组合 → 上位神兽）
const FUSIONS: Array[Dictionary] = [
	{"a": "wolf", "b": "eagle", "result": "storm_eagle"},
	{"a": "knight", "b": "knight", "result": "colossus"},
	{"a": "owl", "b": "stag", "result": "prophet"},
	{"a": "wolf", "b": "scorpion", "result": "plague_hydra"},
	{"a": "gargoyle", "b": "eagle", "result": "obsidian_seraph"},
]

# 顶部 5 槽法器（肉鸽遗物，8 选池）
const RELICS: Dictionary = {
	"eye": {"id": "eye", "name": "全知之眼", "short": "翻牌+1灵气", "symbol": "eye"},
	"hourglass": {"id": "hourglass", "name": "秘银沙漏", "short": "首张盖卡双发", "symbol": "hourglass"},
	"serpent": {"id": "serpent", "name": "衔尾蛇", "short": "献祭/融合抽2", "symbol": "serpent"},
	"crown": {"id": "crown", "name": "骸骨王冠", "short": "上位怪伤+40%", "symbol": "crown"},
	"keys": {"id": "keys", "name": "双匙印", "short": "连锁≥3全屏雷", "symbol": "keys"},
	"bell": {"id": "bell", "name": "黑金金钟", "short": "免死清屏1次", "symbol": "bell"},
	"chalice": {"id": "chalice", "name": "圣血圣杯", "short": "每波回400道心", "symbol": "chalice"},
	"compass": {"id": "compass", "name": "星盘罗盘", "short": "每波+2灵多抽1", "symbol": "compass"},
}

static func find_fusion(id_a: String, id_b: String) -> String:
	for f: Dictionary in FUSIONS:
		var fa: String = f["a"]
		var fb: String = f["b"]
		if (fa == id_a and fb == id_b) or (fa == id_b and fb == id_a):
			return f["result"]
	return ""

# 基础守卫属性色系与短徽标（供双色灵珠与棋盘微缩词条展示）
const UNIT_TAG_BADGES: Dictionary = {
	"owl": {"badge": "速", "col": COL_IVORY_LIGHT},
	"wolf": {"badge": "冰", "col": COL_ICE},
	"eagle": {"badge": "雷", "col": COL_STORM},
	"knight": {"badge": "盾", "col": COL_BRASS_LIGHT},
	"stag": {"badge": "灵", "col": COL_GOLD_BRIGHT},
	"scorpion": {"badge": "毒", "col": COL_POISON},
	"gargoyle": {"badge": "甲", "col": COL_IVORY_SHADOW},
}

const BADGE_COLORS: Dictionary = {
	"速": COL_IVORY_LIGHT,
	"冰": COL_ICE,
	"雷": COL_STORM,
	"盾": COL_BRASS_LIGHT,
	"震": COL_WAX_LIGHT,
	"灵": COL_GOLD_BRIGHT,
	"箭": COL_GOLD_FX,
	"毒": COL_POISON,
	"甲": COL_AMBER,
}

# 其余任意双 1 阶守卫自由融合表（按排序键 "a+b" 索引，含 scorpion & gargoyle）
const OMNI_FUSION_DEFS: Dictionary = {
	"owl+owl": {"visual_id": "prophet", "name": "炽金枭王", "accent": COL_GOLD_BRIGHT},
	"wolf+wolf": {"visual_id": "storm_eagle", "name": "凛冬狼王", "accent": COL_ICE},
	"eagle+eagle": {"visual_id": "storm_eagle", "name": "天雷主宰", "accent": COL_GOLD_FX},
	"stag+stag": {"visual_id": "prophet", "name": "万灵神鹿", "accent": COL_GOLD_BRIGHT},
	"scorpion+scorpion": {"visual_id": "plague_hydra", "name": "万毒蝎皇", "accent": COL_POISON},
	"gargoyle+gargoyle": {"visual_id": "obsidian_seraph", "name": "黑曜巨神", "accent": COL_AMBER},
	"owl+wolf": {"visual_id": "storm_eagle", "name": "寒羽猎枭", "accent": COL_ICE},
	"eagle+owl": {"visual_id": "storm_eagle", "name": "迅雷天枭", "accent": COL_STORM},
	"knight+owl": {"visual_id": "colossus", "name": "圣盾巡枭", "accent": COL_IVORY_LIGHT},
	"knight+wolf": {"visual_id": "colossus", "name": "霜甲巨像", "accent": COL_ICE},
	"eagle+knight": {"visual_id": "colossus", "name": "雷霆圣像", "accent": COL_GOLD_FX},
	"stag+wolf": {"visual_id": "prophet", "name": "霜灵先知", "accent": COL_ICE},
	"eagle+stag": {"visual_id": "prophet", "name": "雷谕先知", "accent": COL_STORM},
	"knight+stag": {"visual_id": "colossus", "name": "秘银圣像", "accent": COL_GOLD_BRIGHT},
	"owl+scorpion": {"visual_id": "plague_hydra", "name": "毒羽夜枭", "accent": COL_POISON},
	"eagle+scorpion": {"visual_id": "plague_hydra", "name": "雷毒双首", "accent": COL_POISON},
	"knight+scorpion": {"visual_id": "plague_hydra", "name": "蚀甲毒骑", "accent": COL_POISON},
	"scorpion+stag": {"visual_id": "plague_hydra", "name": "腐灵蛇祝", "accent": COL_POISON},
	"gargoyle+owl": {"visual_id": "obsidian_seraph", "name": "碎岩夜枭", "accent": COL_AMBER},
	"gargoyle+wolf": {"visual_id": "obsidian_seraph", "name": "冰岩魔像", "accent": COL_ICE},
	"gargoyle+knight": {"visual_id": "colossus", "name": "黑曜圣像", "accent": COL_BRASS_LIGHT},
	"gargoyle+stag": {"visual_id": "obsidian_seraph", "name": "铭石先知", "accent": COL_GOLD_FX},
	"gargoyle+scorpion": {"visual_id": "plague_hydra", "name": "毒岩魔蛇", "accent": COL_POISON},
}

static func _add_unique(arr: Array, val: String) -> void:
	if not arr.has(val):
		arr.append(val)

static func _build_traits_and_badges(d: Dictionary) -> void:
	var traits: Array[String] = []
	var badges: Array[String] = []
	if float(d.get("slow", 0.0)) > 0.0:
		traits.append("寒霜减速 %d%%" % int(roundf(float(d["slow"]) * 100.0)))
		_add_unique(badges, "冰")
	if int(d.get("chain_hits", 0)) > 0:
		traits.append("%d段连锁闪电" % int(d["chain_hits"]))
		_add_unique(badges, "雷")
	if int(d.get("block", 0)) > 0:
		traits.append("阻挡 %d 敌" % int(d["block"]))
		_add_unique(badges, "盾")
	if float(d.get("aoe", 0.0)) > 0.0:
		traits.append("广域震击 AOE")
		_add_unique(badges, "震")
	if int(d.get("mana_gen", 0)) > 0:
		traits.append("每波 +%d 灵气" % int(d["mana_gen"]))
		_add_unique(badges, "灵")
	if int(d.get("on_flip_bolts", 0)) > 0:
		traits.append("翻牌追射 %d 金箭" % int(d["on_flip_bolts"]))
		_add_unique(badges, "箭")
	if float(d.get("poison_dps", 0.0)) > 0.0:
		traits.append("剧毒%s %d/秒" % ["传染" if bool(d.get("poison_spread", false)) else "蚀甲", int(roundf(float(d["poison_dps"])))])
		_add_unique(badges, "毒")
	if float(d.get("armor_break", 1.0)) > 1.05:
		traits.append("重击破甲 +%d%%" % int(roundf((float(d["armor_break"]) - 1.0) * 100.0)))
		_add_unique(badges, "甲")
	if float(d.get("rate", 1.0)) <= 0.78:
		traits.append("极速连射")
		_add_unique(badges, "速")
	if traits.is_empty():
		traits.append("高阶强袭")
		_add_unique(badges, "速")
	d["traits"] = traits
	d["badges"] = badges

static func _orb_colors_for_sources(sources: Array) -> Array:
	var cols: Array = []
	for sid in sources:
		var key := str(sid)
		if UNIT_TAG_BADGES.has(key):
			cols.append(UNIT_TAG_BADGES[key]["col"])
	if cols.is_empty():
		cols.append(COL_GOLD_FX)
	return cols

# 万象融合：任意两张 1 阶守卫皆可融合（3 条神话原典 + 12 种双核自由组合）
static func resolve_fusion(id_a: String, id_b: String) -> Dictionary:
	if not CARDS.has(id_a) or not CARDS.has(id_b):
		return {}
	var da: Dictionary = CARDS[id_a]
	var db: Dictionary = CARDS[id_b]
	if int(da["type"]) != CardType.UNIT or int(db["type"]) != CardType.UNIT:
		return {}
	if int(da["tier"]) != 1 or int(db["tier"]) != 1:
		return {}

	var sources: Array = [id_a, id_b]
	var mythic := find_fusion(id_a, id_b)
	if mythic != "":
		var m: Dictionary = CARDS[mythic]
		var out := {
			"id": mythic, "visual_id": mythic, "name": m["name"],
			"dmg": float(m["dmg"]), "rate": float(m["rate"]), "range": float(m["range"]),
			"slow": float(m.get("slow", 0.0)),
			"chain_hits": int(m.get("chain_hits", 0)),
			"block": int(m.get("block", 0)),
			"aoe": float(m.get("aoe", 0.0)),
			"mana_gen": int(m.get("mana_gen", 0)),
			"on_flip_bolts": int(m.get("on_flip_bolts", 0)),
			"poison_dps": float(m.get("poison_dps", 0.0)),
			"poison_dur": float(m.get("poison_dur", 0.0)),
			"poison_spread": bool(m.get("poison_spread", false)),
			"armor_break": float(m.get("armor_break", 1.0)),
			"color": m.get("color", COL_GOLD_BRIGHT),
			"accent": m.get("color", COL_GOLD_BRIGHT),
			"is_mythic": true, "star": 2, "tier": 2,
			"sources": sources,
			"orb_cols": _orb_colors_for_sources(sources),
		}
		if mythic == "storm_eagle":
			out["traits"] = ["寒霜减速 40%", "3段连锁闪电"]
			out["badges"] = ["冰", "雷"]
		elif mythic == "colossus":
			out["traits"] = ["阻挡 4 敌", "广域震击 AOE"]
			out["badges"] = ["盾", "震"]
		elif mythic == "plague_hydra":
			out["traits"] = ["寒霜减速 42%", "剧毒传染 26/秒"]
			out["badges"] = ["冰", "毒"]
		elif mythic == "obsidian_seraph":
			out["traits"] = ["2段连锁闪电", "重击破甲 +35%"]
			out["badges"] = ["雷", "甲"]
		else:
			out["traits"] = ["每波 +2 灵气", "翻牌追射 2 金箭"]
			out["badges"] = ["灵", "箭"]
		return out

	var pair: Array[String] = [id_a, id_b]
	pair.sort()
	var key := "%s+%s" % [pair[0], pair[1]]
	var def: Dictionary = OMNI_FUSION_DEFS.get(key, {"visual_id": "colossus", "name": "秘仪巨像", "accent": COL_GOLD_FX})
	var same := (id_a == id_b)
	var dmg_mult := 1.28 if same else 1.18
	var dmg := roundf((float(da["dmg"]) + float(db["dmg"])) * dmg_mult)
	var rate := maxf(0.58, minf(float(da["rate"]), float(db["rate"])) * (0.78 if same else 0.90))
	var rng_val := maxf(float(da["range"]), float(db["range"])) + (0.35 if same else 0.20)
	var slow := maxf(float(da.get("slow", 0.0)), float(db.get("slow", 0.0)))
	var aoe := maxf(float(da.get("aoe", 0.0)), float(db.get("aoe", 0.0)))
	if id_a == "wolf" and id_b == "wolf":
		slow = 0.55
		aoe = maxf(aoe, 0.95)
	var chain_hits := int(da.get("chain_hits", 0)) + int(db.get("chain_hits", 0))
	var block := int(da.get("block", 0)) + int(db.get("block", 0))
	if id_a == "knight" or id_b == "knight":
		block = maxi(block, 3)
		aoe = maxf(aoe, 0.95)
	var mana_gen := int(da.get("mana_gen", 0)) + int(db.get("mana_gen", 0))
	var flip_bolts := (2 if (id_a == "stag" and id_b == "stag") else (1 if (id_a == "stag" or id_b == "stag") else 0))
	var poison_dps := float(da.get("poison_dps", 0.0)) + float(db.get("poison_dps", 0.0))
	var poison_dur := maxf(float(da.get("poison_dur", 0.0)), float(db.get("poison_dur", 0.0)))
	var poison_spread := (id_a == "scorpion" and id_b == "scorpion")
	var armor_break := maxf(float(da.get("armor_break", 1.0)), float(db.get("armor_break", 1.0)))
	if id_a == "gargoyle" and id_b == "gargoyle":
		armor_break = 1.45

	var out := {
		"id": def["visual_id"], "visual_id": def["visual_id"], "name": def["name"],
		"dmg": dmg, "rate": rate, "range": rng_val,
		"slow": slow, "chain_hits": chain_hits, "block": block, "aoe": aoe,
		"mana_gen": mana_gen, "on_flip_bolts": flip_bolts,
		"poison_dps": poison_dps, "poison_dur": poison_dur, "poison_spread": poison_spread,
		"armor_break": armor_break,
		"color": def["accent"], "accent": def["accent"],
		"is_mythic": false, "star": 2, "tier": 2,
		"sources": sources,
		"orb_cols": _orb_colors_for_sources(sources),
	}
	_build_traits_and_badges(out)
	return out

# 为直接入场或鉴赏的 2 阶神兽构建完整融合态属性字典（含双色灵珠、徽章与特性列表）
static func make_mythic_unit_fusion(mythic_id: String) -> Dictionary:
	for f: Dictionary in FUSIONS:
		if str(f["result"]) == mythic_id:
			return resolve_fusion(str(f["a"]), str(f["b"]))
	if not CARDS.has(mythic_id):
		return {}
	var m: Dictionary = CARDS[mythic_id].duplicate(true)
	m["visual_id"] = mythic_id
	m["star"] = int(m.get("tier", 2))
	m["accent"] = m.get("color", COL_GOLD_BRIGHT)
	m["is_mythic"] = true
	m["sources"] = [mythic_id]
	m["orb_cols"] = [m["accent"], COL_GOLD_BRIGHT]
	_build_traits_and_badges(m)
	return m

# 冠位升华：2 阶融合神兽再吃 1 张守卫（支持 1 阶或奇遇获得的 2 阶神兽）升华至 ★★★
static func ascend_fusion(existing_fusion: Dictionary, sacrifice_id: String) -> Dictionary:
	if not CARDS.has(sacrifice_id):
		return {}
	var sac: Dictionary = CARDS[sacrifice_id]
	if int(sac["type"]) != CardType.UNIT:
		return {}
	var is_t2_sac := int(sac.get("tier", 1)) >= 2
	var out := existing_fusion.duplicate(true)
	out["star"] = 3
	out["tier"] = 2
	out["dmg"] = roundf(float(out.get("dmg", 48.0)) * (1.45 if is_t2_sac else 1.35))
	out["rate"] = maxf(0.48, float(out.get("rate", 1.0)) * (0.84 if is_t2_sac else 0.88))
	out["range"] = float(out.get("range", 3.0)) + (0.45 if is_t2_sac else 0.35)
	if float(sac.get("slow", 0.0)) > 0.0:
		out["slow"] = maxf(float(out.get("slow", 0.0)), float(sac["slow"]))
	if int(sac.get("chain_hits", 0)) > 0:
		out["chain_hits"] = int(out.get("chain_hits", 0)) + mini(2, int(sac["chain_hits"]))
	if int(sac.get("block", 0)) > 0:
		out["block"] = int(out.get("block", 0)) + int(sac["block"])
		out["aoe"] = maxf(float(out.get("aoe", 0.0)), 1.05)
	if int(sac.get("mana_gen", 0)) > 0:
		out["mana_gen"] = int(out.get("mana_gen", 0)) + 1
		out["on_flip_bolts"] = int(out.get("on_flip_bolts", 0)) + 1
	if float(sac.get("poison_dps", 0.0)) > 0.0:
		out["poison_dps"] = float(out.get("poison_dps", 0.0)) + float(sac["poison_dps"])
		out["poison_dur"] = maxf(float(out.get("poison_dur", 0.0)), float(sac.get("poison_dur", 3.2)))
		out["poison_spread"] = true
	if float(sac.get("armor_break", 1.0)) > 1.05:
		out["armor_break"] = maxf(float(out.get("armor_break", 1.0)), float(sac["armor_break"])) + 0.12
	var srcs: Array = out.get("sources", [])
	srcs.append(sacrifice_id)
	out["sources"] = srcs
	out["orb_cols"] = _orb_colors_for_sources(srcs)
	out["accent"] = COL_GOLD_BRIGHT
	_build_traits_and_badges(out)
	return out

# 敌人名称与特性元数据
const ENEMY_META: Dictionary = {
	"fiend": {"name": "蚀影小鬼", "trait": "常规冲锋"},
	"hound": {"name": "黑墨猎犬", "trait": "高速突袭"},
	"raven": {"name": "冥鸦疫使", "trait": "中坚飞袭"},
	"golem": {"name": "重甲石魔", "trait": "高血·免疫减速"},
	"acolyte": {"name": "焚咒侍从", "trait": "亡语·狂热加速"},
	"wraith": {"name": "影魅分身", "trait": "半血·分裂双影"},
	"boss": {"name": "深渊妖王", "trait": "守关统领"},
	"boss_final": {"name": "终局魔王·蚀日之主", "trait": "裂隙召唤·终局霸主"},
}

static func get_wave_enemies(wave: int) -> Array[Dictionary]:
	const HP_SCALES: Array[float] = [0.78, 0.96, 1.18, 1.42, 1.72, 2.04, 2.38, 2.75, 3.15, 3.55]
	const COUNTS: Array[int] = [14, 18, 22, 26, 30, 34, 38, 42, 46, 54]
	var w_idx := clampi(wave - 1, 0, HP_SCALES.size() - 1)
	var hp_scale: float = HP_SCALES[w_idx]
	var count: int = COUNTS[w_idx]
	var base_gap: float = maxf(0.32, 0.68 - float(wave - 1) * 0.036)
	var list: Array[Dictionary] = []
	var cur_delay := 0.30
	var volley_size := 3 if wave <= 2 else (4 if wave <= 5 else 5)
	for i in range(count):
		var kind := "fiend"
		if wave >= 6 and i % 7 == 5:
			kind = "wraith"
		elif wave >= 5 and i % 6 == 4:
			kind = "acolyte"
		elif wave >= 4 and i % 6 == 0 and i > 0:
			kind = "golem"
		elif wave >= 2 and i % 3 == 1:
			kind = "hound"
		elif wave >= 3 and i % 4 == 2:
			kind = "raven"
		var base_hp := 66.0
		var speed := 52.0
		var dmg := 180
		var slow_immune := false
		match kind:
			"hound":
				base_hp = 52.0
				speed = 74.0
				dmg = 160
			"raven":
				base_hp = 82.0
				speed = 60.0
				dmg = 210
			"golem":
				base_hp = 158.0
				speed = 36.0
				dmg = 320
				slow_immune = true
			"acolyte":
				base_hp = 78.0
				speed = 55.0
				dmg = 200
			"wraith":
				base_hp = 94.0
				speed = 58.0
				dmg = 200
		# 多路齐攻妖潮阵型：每 volley_size 只成群并排冲锋，波段之间留出喘息节奏
		var in_volley := (i % volley_size) != 0
		if i > 0:
			cur_delay += base_gap * (0.22 if in_volley else 1.65)
		list.append({
			"kind": kind,
			"hp": roundf(base_hp * hp_scale),
			"speed": speed + float(wave - 1) * 1.5,
			"dmg": dmg,
			"delay": cur_delay,
			"slow_immune": slow_immune,
			"volley_slot": i % volley_size,
		})
	# 第 3 / 5 波深渊妖王，第 8 / 10 波终局魔王·蚀日之主
	if BOSS_WAVES.has(wave):
		var boss_kind := "boss_final" if wave >= 8 else "boss"
		var boss_base_hp := 460.0
		var boss_speed := 35.0
		var boss_dmg := 650
		var boss_title := "深渊妖王降临"
		var boss_sub := "第 %d 波守关统领 · 击破可获上古法器" % wave
		match wave:
			5:
				boss_base_hp = 560.0
				boss_speed = 36.0
				boss_dmg = 850
				boss_title = "深渊妖王再临"
			8:
				boss_base_hp = 640.0
				boss_speed = 37.0
				boss_dmg = 1000
				boss_title = "终局魔王 · 蚀日先驱"
				boss_sub = "裂隙召唤猎犬 · 击破解锁高阶法器"
			10:
				boss_base_hp = 860.0
				boss_speed = 35.0
				boss_dmg = 1400
				boss_title = "终局魔王 · 蚀日之主"
				boss_sub = "最终试炼 · 裂隙召唤与血环震荡"
		list.append({
			"kind": boss_kind,
			"hp": roundf(boss_base_hp * hp_scale),
			"speed": boss_speed,
			"dmg": boss_dmg,
			"delay": cur_delay + 1.0,
			"slow_immune": false,
			"boss_title": boss_title,
			"boss_sub": boss_sub,
		})
	return list


# ── 卡牌与法器暗黑寓言库（藏经阁与 3D 陀螺仪鉴赏展示）─────────────────────────
const CARD_LORE: Dictionary = {
	"owl": "在绝对的黑暗里，闭上眼睛的猎手反而看得最清。",
	"wolf": "永夜降临那晚，群狼对着熄灭的太阳嚎叫，直到吐息冻成了白霜。",
	"eagle": "它曾栖息在钟楼避雷针的顶端，羽翼间至今仍噼啪作响。",
	"knight": "盔甲里早已空无一物，唯有立誓守门的执念仍在举盾。",
	"stag": "第三只眼不看生灵，只凝视命运星轨断裂的瞬间。",
	"scorpion": "炼金师打翻了最后一瓶蚀骨液，沙漏里的砂砾从此有了毒。",
	"gargoyle": "檐角滴水千年，终于滴穿了它石化的心脏。",
	"storm_eagle": "霜与雷本不相容，直到执牌人用同一枚火漆封住了它们的真名。",
	"colossus": "两尊残骸相融，铸成了连蚀日也无法撼动的最后门扉。",
	"prophet": "它能听见下一张被翻开的暗牌，在黑暗里发出轻笑。",
	"plague_hydra": "寒霜锁住伤口，剧毒便在冰层之下静静蔓延。",
	"obsidian_seraph": "折断的石翼沾染天雷，成了比神明更酷烈的裁决。",
	"spike_trap": "踏入缄默领地者，每走一步都要以血立契。",
	"eclipse_mirror": "镜中映出的不是来敌，而是它最惧怕的死状。",
	"chain_fuse": "点燃第一枚火漆，整张牌桌的秘密都会一并苏醒。",
	"chalice_doom": "饮下它的人不会立刻倒下，只是好运从此不再眷顾。",
	"blood_altar": "黑曜石桌从不拒绝鲜血，只要代价足够诚恳。",
	"time_snare": "钟摆停滞的三秒里，唯有执牌人还能落子。",
	"mirror_curse": "咒言落进银镜，便会沿着来敌的影子折返。",
	"fusion_pact": "两份残缺的灵魂，足以拼凑出一尊完整的神明。",
	"draw_tome": "翻开残页的代价是灵气，不翻开的代价是性命。",
	"overload": "把未来的烛火挪到今夜燃尽——只要能活过这一波。",
	"soul_harvest": "消散的妖魂并未远去，它们化作桌上微烫的灵气。",
	"trap_echo": "已撕开的火漆仍留余温，足以再引爆一次旧誓。",
	"eye": "前代执牌人留下的黄铜义眼，仍死死盯着牌面翻开的刹那。",
	"hourglass": "倒转的秘银沙砾，让第一枚暗牌得以违背时间触发两次。",
	"serpent": "咬尾之蛇见证献祭：每一次合体，都会唤来新的残页。",
	"crown": "戴上它的人都成了石像，但上位神兽仍听从王冠号令。",
	"keys": "双匙交错之际，钟楼顶层的雷霆会替你清扫棋盘。",
	"bell": "黑金古钟只鸣响一次，替你将道心从渊底拉回。",
	"chalice": "圣杯里的余温，在每波妖潮退去后抚平裂开的道心。",
	"compass": "天球仪拆下的最后一枚罗盘，为你多拨出两缕灵气。",
}

# ── 三流派初始契约（序章入座 3 选 1）────────────────────────────────────────
const STARTER_PACTS: Array[Dictionary] = [
	{
		"id": "storm_oath",
		"name": "风雷猎誓",
		"motto": "以旧兽之骨，唤长夜惊雷",
		"tag": "融合速杀 · 霜狼 + 雷鹰",
		"relic": "serpent",
		"frame": "res://assets/ui/frame_unit.png",
		"hero": "storm_eagle",
		"hand": ["wolf", "eagle", "spike_trap", "chain_fuse"],
		"extra_draw": ["wolf", "eagle", "fusion_pact", "draw_tome", "owl", "stag", "spike_trap", "chain_fuse", "eclipse_mirror", "knight", "overload", "scorpion"],
		"tutorial": true,
	},
	{
		"id": "wax_pact",
		"name": "红蜡秘约",
		"motto": "缄默之下，皆为杀机",
		"tag": "暗牌连锁 · 首张盖卡双发",
		"relic": "hourglass",
		"frame": "res://assets/ui/frame_trap.png",
		"hero": "eclipse_mirror",
		"hand": ["owl", "spike_trap", "chain_fuse", "eclipse_mirror"],
		"extra_draw": ["spike_trap", "chain_fuse", "eclipse_mirror", "chalice_doom", "trap_echo", "draw_tome", "wolf", "eagle", "stag", "owl", "overload", "time_snare"],
		"tutorial": false,
	},
	{
		"id": "temple_iron",
		"name": "圣殿遗铁",
		"motto": "纵使太阳陨落，石墙犹在",
		"tag": "重甲阵地 · 每波回道心",
		"relic": "chalice",
		"frame": "res://assets/ui/frame_relic.png",
		"hero": "colossus",
		"hand": ["knight", "knight", "gargoyle", "chalice_doom"],
		"extra_draw": ["knight", "gargoyle", "scorpion", "wolf", "eagle", "chalice_doom", "spike_trap", "fusion_pact", "draw_tome", "soul_harvest", "blood_altar", "stag"],
		"tutorial": false,
	},
]


# ── 三幕主线章节（阶段三）────────────────────────────────────────────────────
const CHAPTERS: Dictionary = {
	1: {
		"act": "第 一 幕",
		"title": "灰 烬 回 廊",
		"sub": "第 1 – 3 波 · 守关妖王：噬灯铁卫",
		"quote": "烛火摇曳于残碑之间，旧世的石雕正在等待第一道血契。",
	},
	4: {
		"act": "第 二 幕",
		"title": "星 象 废 墟",
		"sub": "第 4 – 7 波 · 守关妖王：逆时星官",
		"quote": "天球仪崩裂成尘，钟楼深处传来逆转指针的低鸣。",
	},
	8: {
		"act": "第 三 幕",
		"title": "蚀 日 圣 殿",
		"sub": "第 8 – 10 波 · 终局魔王：蚀日之主",
		"quote": "最后一道封印已然龟裂。执牌人，亮出你全部的底牌吧。",
	},
}

# ── Boss 战前庄家低语独白与残页解锁 ───────────────────────────────────────────
const BOSS_INTRO_STORY: Dictionary = {
	3: {
		"boss": "噬灯铁卫",
		"quote": "「噬灯铁卫」从灰烬里苏醒了。前七位执牌人里，有三位倒在了它的提灯之下。",
		"note": "《前任执牌人的笔记·其一》",
	},
	5: {
		"boss": "逆时星官",
		"quote": "「逆时星官」降临星象废墟。你的落牌手法……竟与上一位失败者如此相似。",
		"note": "《星象祭司的断章·其二》",
	},
	8: {
		"boss": "蚀日先锋",
		"quote": "圣殿的门扉在哀鸣。再往前一步，便不再是游戏，而是你与长夜的生死赌局。",
		"note": "《钟楼禁忌契约·其三》",
	},
	10: {
		"boss": "蚀日之主",
		"quote": "钟声敲响第十二下。太阳的残骸就在眼前——若你能斩碎它，我便为你摘下面具。",
		"note": "《蚀日真名录·终章》",
	},
}

# ── 庄家奇遇暗黑叙事事件（阶段二）─────────────────────────────────────────────
const STORY_EVENTS: Array[Dictionary] = [
	{
		"id": "cracked_watch",
		"title": "裂开的怀表",
		"desc": "缄默庄家将一只仍在倒转的古铜怀表推至桌心，表盘裂纹里渗出幽微的星光。",
		"choices": [
			{"id": "sacrifice_fuse", "label": "献祭 500 道心 · 夺取神兽", "sub": "随机 1 张 2 阶融合牌入库，并立即灵气 +3"},
			{"id": "wind_hands", "label": "拨正表针 · 校准星轨", "sub": "本局永久每波回灵上限 +1"},
			{"id": "close_watch", "label": "合上怀表 · 守住道心", "sub": "回复 +450 道心并获得 40 星屑"},
		],
	},
	{
		"id": "faceless_traveler",
		"title": "雾中无面旅人",
		"desc": "钟楼回廊的迷雾中走出一位没有五官的旧日执牌人，沉默地递来一叠渗血残页。",
		"choices": [
			{"id": "burn_inscribe", "label": "撕毁 1 张旧牌 · 铭刻禁忌", "sub": "精简牌库 1 张基础牌，获「灵魂收割」与「暗牌回响」"},
			{"id": "share_mana", "label": "赠予烛火 · 换取庇佑", "sub": "回复 +600 道心，并获 2 张随机暗牌入库"},
			{"id": "watch_silent", "label": "沉默目送 · 蓄势待发", "sub": "立即灵气 +4，获得 60 星屑"},
		],
	},
	{
		"id": "bleeding_statue",
		"title": "渗血的石雕",
		"desc": "牌桌侧畔的守卫雕像眼角滑落鎏金与暗红，仿佛在渴求执牌人唤醒它的真名。",
		"choices": [
			{"id": "blood_awaken", "label": "以 400 道心浇灌石雕", "sub": "场上随机 2★ 守卫直接升华★★★（若无则送融合契约+4灵气）"},
			{"id": "scrape_gold", "label": "刮取鎏金粉尘", "sub": "获得 120 星屑（可在星屑工坊挥霍）"},
			{"id": "light_candle", "label": "点燃祭坛烛火", "sub": "回复 +350 道心，立即灵气 +2"},
		],
	},
	{
		"id": "forbidden_scales",
		"title": "禁忌天平",
		"desc": "庄家在桌心摆下古铜天平，左盘压着一枚散发寒意的上古法器，右盘空无一物。",
		"choices": [
			{"id": "bet_relic", "label": "押上 600 道心豪赌", "sub": "直接夺取 1 件随机未拥有上古法器！"},
			{"id": "trade_dust", "label": "以筹码换取星屑", "sub": "获得 140 星屑，并立即灵气 +3"},
			{"id": "decline_bet", "label": "拒绝赌约 · 稳健补牌", "sub": "获得「融合契约」与「秘典抽牌」入库"},
		],
	},
]

# ── 通关第 10 波 · 真结局反转演出台词（阶段三）────────────────────────────────
const TRUE_ENDING_LINES: Array[String] = [
	"蚀日之主的残躯化作黑曜飞灰，钟楼停摆百年的黄铜指针，终于向前走动了一格。",
	"缄默庄家缓缓抬起手，古铜日蚀面具裂开一角——面具之下，竟浮现出与你一模一样的瞳孔。",
	"「原来你终于记起来了……每一次败北，你都会把自己封进牌堆，再由『我』坐到对面，等你下一次醒来。」",
	"「长夜尚未真正终结。下一轮蚀日灾厄已然苏醒——执牌人，还敢再开一局吗？」",
]
