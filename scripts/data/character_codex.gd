class_name CharacterCodex
extends RefCounted

# 《缄默牌桌》2.0 神秘学角色档案库（含专属真名、称号、媒介、关键词、台词与冠位注记）
# 供《缄默法典》、3D 陀螺仪查卡、奥义胶片 Cut-in 与战斗关键词胶囊直接读取

const KEYWORD_COLORS: Dictionary = {
	"远程": Color("E6C77E"),
	"寒霜": Color("7CC8E8"),
	"速攻": Color("F0B85A"),
	"链雷": Color("82D8FF"),
	"重甲": Color("D4B483"),
	"阻挡": Color("C9A46B"),
	"回灵": Color("8EE0B8"),
	"剧毒": Color("7ED46B"),
	"破甲": Color("E87E6B"),
	"穿刺": Color("E89A62"),
	"全屏": Color("F2D078"),
	"冠位": Color("FFE08A"),
	"群控": Color("9AC4F8"),
	"斩杀": Color("E85E6B"),
	"连击": Color("F5C26B"),
}

const DOSSIERS: Dictionary = {
	"owl": {
		"no": "No.01",
		"true_name": "维拉",
		"en_name": "VERA",
		"title": "午夜守书人",
		"affiliation": "钟楼禁书回廊",
		"medium": "黄铜单片镜 · 鲸油提灯 · 发条夜枭",
		"keywords": ["远程", "速攻"],
		"ult_name": "无声校勘",
		"deploy_line": "「嘘——翻页声太大，会惊醒夹在书脊里的旧债。」",
		"ult_line": "「此页错漏百出，准予当场划销。」",
		"crown_note": "一阶契约守卫，可与【巴尔德·重甲骑】融合为【伊瑟琳·星界先知】，或与【卡蜜拉·毒蝎】融合为【美狄亚·蚀毒多头蛇】。",
		"dossier": "维拉总在子夜零点准时点亮提灯，将违约者的名字抄录进铅灰账簿。肩头的发条夜枭从不鸣叫，只在猎物越过红线时轻敲一次表盖。",
	},
	"wolf": {
		"no": "No.02",
		"true_name": "洛伦",
		"en_name": "LOREN",
		"title": "寒夜巡礼者",
		"affiliation": "北境钟楼驿站",
		"medium": "银镜短刃 · 狼颌半面 · 切面银镜狼灵",
		"keywords": ["寒霜", "群控"],
		"ult_name": "霜钟迟滞",
		"deploy_line": "「雪落下来的时候，连秒针都会走慢半拍。」",
		"ult_line": "「别急着向前，你的体温已经归零了。」",
		"crown_note": "一阶契约守卫，与【克莱尔·雷鹰】献祭融合可觉醒二阶神兽【阿斯特里昂·风暴天鹰】。",
		"dossier": "洛伦的大衣领口终年凝着一层不化的细霜。他颈间挂着一枚冷银狼颌半面，身畔那头由碎镜凝成的霜狼只听从他拔刃时的轻响。",
	},
	"eagle": {
		"no": "No.03",
		"true_name": "克莱尔",
		"en_name": "CLAIRE",
		"title": "避雷针观测员",
		"affiliation": "钟楼尖顶气象台",
		"medium": "铜制风向标 · 莱顿镜瓶 · 雷羽",
		"keywords": ["远程", "链雷"],
		"ult_name": "引雷落笔",
		"deploy_line": "「气压骤降三毫巴——今晚的雷，归我调度。」",
		"ult_line": "「高处的电弧，从不偏袒站得太近的人。」",
		"crown_note": "一阶契约守卫，与【洛伦·霜狼】融合可觉醒【阿斯特里昂·风暴天鹰】，与【吉迪恩·石像鬼】融合可觉醒【路西昂·黑曜炽天使】。",
		"dossier": "克莱尔是暴雨夜里唯一敢爬上钟楼铜顶的人。她把积雨云的怒火封进玻璃莱顿瓶，像寄信一样准确投递给牌桌对面的闯入者。",
	},
	"knight": {
		"no": "No.04",
		"true_name": "巴尔德",
		"en_name": "BALDER",
		"title": "铁誓持戟官",
		"affiliation": "旧约防卫厅",
		"medium": "镜面鸢盾 · 缄默蜡封 · 骑士长戟",
		"keywords": ["重甲", "阻挡"],
		"ult_name": "不动之誓",
		"deploy_line": "「契约未尽之前，这面盾不会后退半寸。」",
		"ult_line": "「以旧约之名，止步于此！」",
		"crown_note": "一阶契约守卫，与【希尔薇·三眼鹿】融合可觉醒【奥古斯都·圣殿巨像】，与【维拉·夜枭】融合可觉醒【伊瑟琳·星界先知】。",
		"dossier": "巴尔德的盔甲缝隙里封着三枚早已干涸的红蜡印。没人见过他摘下面甲的模样，但每当底线告急，他总是最先站进阴影里的那个人。",
	},
	"stag": {
		"no": "No.05",
		"true_name": "希尔薇",
		"en_name": "SYLVIE",
		"title": "林间司辰使",
		"affiliation": "翡翠温室秘社",
		"medium": "琥珀鹿角 · 镜面沙漏 · 灵泉银杯",
		"keywords": ["回灵", "重甲"],
		"ult_name": "三瞳回响",
		"deploy_line": "「别慌，牌桌下的灵脉仍在替你呼吸。」",
		"ult_line": "「借来明晨的一缕微光，续写今夜的牌局。」",
		"crown_note": "一阶契约守卫，与【巴尔德·重甲骑】融合可觉醒【奥古斯都·圣殿巨像】，提供稳定的波次灵气供给。",
		"dossier": "希尔薇额前的第三只瞳孔只映照时间的流向。她走过的木地板会短暂生出银色苔藓，为枯竭的牌手悄悄蓄满下一张筹码的灵气。",
	},
	"scorpion": {
		"no": "No.06",
		"true_name": "卡蜜拉",
		"en_name": "CAMILLA",
		"title": "暗室调香师",
		"affiliation": "黑玻璃炼金房",
		"medium": "翠绿棱镜滴管 · 蚀骨毒囊 · 银针",
		"keywords": ["剧毒", "破甲"],
		"ult_name": "慢板蚀骨",
		"deploy_line": "「最优雅的毒药，闻起来总像苦杏仁与旧书页。」",
		"ult_line": "「只需三滴——够让最厚的甲壳软成蜡油。」",
		"crown_note": "一阶契约守卫，与【维拉·夜枭】融合可觉醒【美狄亚·蚀毒多头蛇】，持续腐蚀高甲目标。",
		"dossier": "卡蜜拉的指尖总沾着洗不掉的孔雀石绿渍。她对正面厮杀毫无兴趣，只热衷于记录不同敌人护甲在酸雾中瓦解所需的精确秒数。",
	},
	"gargoyle": {
		"no": "No.07",
		"true_name": "吉迪恩",
		"en_name": "GIDEON",
		"title": "檐角守望者",
		"affiliation": "钟楼外墙回廊",
		"medium": "黑曜镜钉 · 裂纹花岗岩 · 钟摆残片",
		"keywords": ["穿刺", "阻挡"],
		"ult_name": "坠石重裁",
		"deploy_line": "「我俯瞰这座城市三百年，也俯瞰过无数傲慢的脚步。」",
		"ult_line": "「石翼既落，概不赦免。」",
		"crown_note": "一阶契约守卫，与【克莱尔·雷鹰】融合可觉醒终极神兽【路西昂·黑曜炽天使】。",
		"dossier": "吉迪恩白昼只是教堂檐角一尊风化的石雕，唯有蚀日钟声敲响时才会抖落青苔苏醒，用沉重石翼碾碎一切试图越界之徒。",
	},
	"storm_eagle": {
		"no": "No.08",
		"true_name": "阿斯特里昂",
		"en_name": "ASTERION",
		"title": "暴雪雷霆之裁",
		"affiliation": "二阶融合神兽 · 洛伦 × 克莱尔",
		"medium": "霜雷镜盘 · 极光羽翼 · 高压星弧",
		"keywords": ["寒霜", "链雷", "冠位"],
		"ult_name": "天穹冰雷律",
		"deploy_line": "「风雪封路，雷霆点名——今夜的天空没有退路。」",
		"ult_line": "「听见雷鸣之前，霜纹已刻上你的脊背！」",
		"crown_note": "三星冠位觉醒：连锁闪电弹跳范围与伤害大幅跃升，并附带更强的寒霜迟滞力场。",
		"dossier": "洛伦的绝对低温与克莱尔的高压电弧在献祭阵中交汇，化作俯瞰整张牌桌的风暴化身阿斯特里昂。凡踏入寒雾者，皆会成为下一道雷弧的导体。",
	},
	"colossus": {
		"no": "No.09",
		"true_name": "奥古斯都",
		"en_name": "AUGUSTUS",
		"title": "鎏金圣殿壁垒",
		"affiliation": "二阶融合神兽 · 巴尔德 × 希尔薇",
		"medium": "青铜镜面石碑 · 永恒沙漏 · 黄金巨盾",
		"keywords": ["重甲", "回灵", "群控"],
		"ult_name": "圣碑镇岳",
		"deploy_line": "「只要石碑犹在，牌桌便永不倾覆。」",
		"ult_line": "「众星归位，圣殿封门！」",
		"crown_note": "三星冠位觉醒：阻挡上限与震地冲击波范围强化，同时每波稳定回馈更高灵气。",
		"dossier": "旧约骑士的誓言与林间司辰的灵脉融为一体，铸成名为奥古斯都的青铜圣碑。敌潮撞上他时，只会听见整座钟楼低沉的回响。",
	},
	"prophet": {
		"no": "No.10",
		"true_name": "伊瑟琳",
		"en_name": "ISELINE",
		"title": "星轨编织者",
		"affiliation": "二阶融合神兽 · 维拉 × 巴尔德",
		"medium": "液态镜金浑天仪 · 棱镜晶核 · 裂纹古镜",
		"keywords": ["远程", "回灵", "冠位"],
		"ult_name": "星盘终局演算",
		"deploy_line": "「你的下一步，早在三回合前就已写进星图。」",
		"ult_line": "「转动浑天仪——让命运向我们倾斜。」",
		"crown_note": "三星冠位觉醒：星爆覆盖与灵气回流效率显著提升，成为全队最核心的节奏引擎。",
		"dossier": "伊瑟琳透过黑纱凝视每一张盖牌背后的因果。她指间的镜金浑天仪每转过一格，敌人的破绽便在星光与碎镜下无所遁形。",
	},
	"plague_hydra": {
		"no": "No.11",
		"true_name": "美狄亚",
		"en_name": "MEDEA",
		"title": "炼金蚀毒九首",
		"affiliation": "二阶融合神兽 · 维拉 × 卡蜜拉",
		"medium": "翡翠棱镜炼金瓶 · 腐化鳞羽 · 多头蛇影",
		"keywords": ["剧毒", "破甲", "连击"],
		"ult_name": "万毒归流",
		"deploy_line": "「砍断一缕毒雾，只会腾起九倍的芬芳。」",
		"ult_line": "「请细品这支多头蛇酿了百年的苦酒。」",
		"crown_note": "三星冠位觉醒：多重腐蚀溅射与破甲层数成倍放大，专克高血量守关妖王。",
		"dossier": "卡蜜拉的剧毒经由维拉的禁咒催化，凝成游弋于棋盘阴影中的炼金女王美狄亚。再坚固的王座，也会在她的无声腐蚀中崩塌。",
	},
	"obsidian_seraph": {
		"no": "No.12",
		"true_name": "路西昂",
		"en_name": "LUCIAN",
		"title": "黑日炽焰审判者",
		"affiliation": "二阶融合神兽 · 克莱尔 × 吉迪恩",
		"medium": "黑镜切面巨翼 · 玫瑰窗日蚀金环 · 绯红碎镜",
		"keywords": ["全屏", "斩杀", "冠位"],
		"ult_name": "日蚀终审",
		"deploy_line": "「蚀日已至，凡坐于此桌者，皆须接受终审。」",
		"ult_line": "「黑日降临——以炽焰焚尽一切虚妄！」",
		"crown_note": "三星冠位觉醒：释放冠位级全屏炽焰裁决，触发终局级别的清场与斩杀威压。",
		"dossier": "当尖顶雷火点燃檐角黑曜石像，折翼的炽天使路西昂自日蚀阴影中降临。他不宣告慈悲，只在钟摆停顿的一瞬落下最后的红蜡判词。",
	},
}

static func get_dossier(unit_id: String) -> Dictionary:
	return DOSSIERS.get(unit_id, {})

static func get_display_name(unit_id: String, fallback_name: String = "") -> String:
	var d: Dictionary = DOSSIERS.get(unit_id, {})
	if d.is_empty():
		return fallback_name
	var tname := str(d.get("true_name", ""))
	if tname == "":
		return fallback_name
	return "%s · %s" % [tname, fallback_name] if fallback_name != "" else tname

static func get_keywords(unit_id: String) -> Array:
	var d: Dictionary = DOSSIERS.get(unit_id, {})
	return d.get("keywords", [])

static func get_keyword_color(kw: String) -> Color:
	return KEYWORD_COLORS.get(kw, Color("E6C77E"))
