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

	# 暗纹盖卡（陷阱）
	"spike_trap": {
		"id": "spike_trap", "name": "尖刺阵", "type": CardType.TRAP, "cost": 1,
		"short": "定身+易伤", "dmg": 75.0, "trigger": "step", "roman": "VI"
	},
	"eclipse_mirror": {
		"id": "eclipse_mirror", "name": "日蚀镜", "type": CardType.TRAP, "cost": 2,
		"short": "击退并重伤", "dmg": 90.0, "trigger": "low_hp", "roman": "VII"
	},
	"chain_fuse": {
		"id": "chain_fuse", "name": "连环引信", "type": CardType.TRAP, "cost": 1,
		"short": "引爆相邻暗牌", "dmg": 55.0, "trigger": "step", "roman": "VIII"
	},
	"chalice_doom": {
		"id": "chalice_doom", "name": "亡语圣杯", "type": CardType.TRAP, "cost": 2,
		"short": "击杀爆周边", "dmg": 115.0, "trigger": "death", "roman": "IX"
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
}

# 抽牌卡池权重
const DRAW_POOL: Array[String] = [
	"owl", "owl",
	"wolf", "wolf",
	"eagle", "eagle",
	"knight", "knight",
	"stag",
	"spike_trap", "spike_trap",
	"eclipse_mirror",
	"chain_fuse", "chain_fuse",
	"chalice_doom",
	"fusion_pact", "fusion_pact",
	"draw_tome",
	"overload",
]

# 开局抽牌堆（配合起手 4 张手牌构成 16 张初始牌组）
const STARTER_DRAW_PILE: Array[String] = [
	"owl", "wolf", "eagle", "knight", "knight", "stag",
	"spike_trap", "eclipse_mirror", "chain_fuse",
	"fusion_pact", "draw_tome", "overload",
]

# 波次战后三选一构筑奖励池（覆盖全部 12 种可构筑卡牌）
const REWARD_POOL: Array[String] = [
	"owl", "wolf", "eagle", "knight", "stag",
	"spike_trap", "eclipse_mirror", "chain_fuse", "chalice_doom",
	"fusion_pact", "draw_tome", "overload",
]

# 出现守关妖王 Boss 的波次（第 3/5/8 波击败后先择法器再择牌）
const BOSS_WAVES: Array[int] = [3, 5, 8, 10]

# 融合配方（两张基础怪组合 → 上位神兽）
const FUSIONS: Array[Dictionary] = [
	{"a": "wolf", "b": "eagle", "result": "storm_eagle"},
	{"a": "knight", "b": "knight", "result": "colossus"},
	{"a": "owl", "b": "stag", "result": "prophet"},
]

# 顶部 5 槽法器（肉鸽遗物）
const RELICS: Dictionary = {
	"eye": {"id": "eye", "name": "全知之眼", "short": "翻牌+1灵气", "symbol": "eye"},
	"hourglass": {"id": "hourglass", "name": "秘银沙漏", "short": "首张盖卡双发", "symbol": "hourglass"},
	"serpent": {"id": "serpent", "name": "衔尾蛇", "short": "献祭/融合抽2", "symbol": "serpent"},
	"crown": {"id": "crown", "name": "骸骨王冠", "short": "上位怪伤+40%", "symbol": "crown"},
	"keys": {"id": "keys", "name": "双匙印", "short": "连锁≥3全屏雷", "symbol": "keys"},
	"bell": {"id": "bell", "name": "黑金金钟", "short": "免死清屏1次", "symbol": "bell"},
}

static func find_fusion(id_a: String, id_b: String) -> String:
	for f: Dictionary in FUSIONS:
		var fa: String = f["a"]
		var fb: String = f["b"]
		if (fa == id_a and fb == id_b) or (fa == id_b and fb == id_a):
			return f["result"]
	return ""

static func get_wave_enemies(wave: int) -> Array[Dictionary]:
	const HP_SCALES: Array[float] = [1.00, 1.24, 1.52, 1.85, 2.20, 2.55, 2.95, 3.35, 3.75, 4.15]
	const COUNTS: Array[int] = [6, 8, 9, 11, 12, 14, 15, 17, 19, 20]
	var w_idx := clampi(wave - 1, 0, HP_SCALES.size() - 1)
	var hp_scale: float = HP_SCALES[w_idx]
	var count: int = COUNTS[w_idx]
	var interval: float = maxf(0.52, 1.12 - float(wave - 1) * 0.06)
	var list: Array[Dictionary] = []
	for i in range(count):
		var kind := "fiend"
		if wave >= 2 and i % 3 == 1:
			kind = "hound"
		elif wave >= 3 and i % 4 == 2:
			kind = "raven"
		var base_hp := 75.0
		var speed := 44.0
		var dmg := 240
		match kind:
			"hound":
				base_hp = 60.0
				speed = 62.0
				dmg = 210
			"raven":
				base_hp = 92.0
				speed = 52.0
				dmg = 280
		list.append({
			"kind": kind,
			"hp": roundf(base_hp * hp_scale),
			"speed": speed + float(wave - 1) * 1.0,
			"dmg": dmg,
			"delay": 0.4 + float(i) * interval,
		})
	# 第 3 / 5 / 8 / 10 波阶梯守关妖王 Boss
	if BOSS_WAVES.has(wave):
		var boss_base_hp := 360.0
		var boss_speed := 30.0
		var boss_dmg := 650
		match wave:
			5:
				boss_base_hp = 440.0
				boss_speed = 30.5
				boss_dmg = 850
			8:
				boss_base_hp = 480.0
				boss_speed = 31.0
				boss_dmg = 1000
			10:
				boss_base_hp = 640.0
				boss_speed = 29.0
				boss_dmg = 1400
		list.append({
			"kind": "boss",
			"hp": roundf(boss_base_hp * hp_scale),
			"speed": boss_speed,
			"dmg": boss_dmg,
			"delay": 0.8 + float(count) * maxf(0.46, interval * 0.82),
		})
	return list
