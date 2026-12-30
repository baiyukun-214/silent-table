class_name VeraStory
extends RefCounted

## 《被划去的名字》纯剧情脚本、状态机与回访规则模块（零 UI / Node 依赖）
## 内容与 ID 严格对照 docs/VERA_LEDGER_GODOT_IMPLEMENTATION.md 及 docs/vera-ledger.html。

const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")
const AshBridgeScript = preload("res://scripts/adventure/ash_bridge.gd")

const DEFAULT_HAND: Array[String] = ["owl", "wolf", "eagle", "spike_trap"]
const RESERVE_DECK: Array[String] = [
	"owl", "wolf", "eagle",
	"knight", "knight",
	"spike_trap",
	"chain_fuse", "chain_fuse",
	"eclipse_mirror",
	"draw_tome", "draw_tome",
	"fusion_pact",
]
const CARD_NAMES: Dictionary = {
	"owl": "夜枭",
	"wolf": "霜狼",
	"eagle": "雷鹰",
	"knight": "重甲骑",
	"stag": "三眼鹿",
	"spike_trap": "尖刺阵",
	"chain_fuse": "连环引信",
	"eclipse_mirror": "日蚀镜",
	"draw_tome": "秘典抽牌",
	"fusion_pact": "融合契约",
}
const MARKS: Array[String] = ["鹿角", "提灯", "羽毛"]
const SOLUTION_MARKS: Array[int] = [2, 1, 0] # 羽毛、提灯、鹿角

const PORTRAITS: Dictionary = {
	"owl": {"en": "VERA", "label": "维拉 · 午夜守书人"},
	"stag": {"en": "SYLVIE", "label": "希尔薇 · 林间司辰使"},
	"prophet": {"en": "ISELINE", "label": "伊瑟琳 · 星轨编织者"},
	"storm_eagle": {"en": "STORM EAGLE", "label": "风暴天鹰"},
	"knight": {"en": "BALDER", "label": "巴尔德 · 铁誓持戟官"},
}

static func resolve_entry_summary(save_data: Dictionary) -> Dictionary:
	var v: Dictionary = save_data.get("vera", {})
	var owned: Array = save_data.get("owned_cards", [])
	var ab: Variant = save_data.get("active_battle", null)
	var has_active_battle := ab is Dictionary and not (ab as Dictionary).is_empty()
	var has_stag := owned.has("stag")
	var gate_won := bool(v.get("gate_won", false))
	var echo_ready := bool(v.get("echo_ready", false))
	var echo_unlocked := bool(v.get("echo_unlocked", false))
	var archived := bool(v.get("archived", false))

	if has_active_battle:
		var ab_wave := clampi(int((ab as Dictionary).get("wave", 1)), 1, 2)
		return {
			"badge": "继续第 %d 波" % ab_wave,
			"detail": "旧约门廊 · 沿用上次出战牌组",
			"entry_node": "battle_resume",
			"accent": "gold",
		}
	if echo_ready and not echo_unlocked:
		return {
			"badge": "读出第三行",
			"detail": "纸上的墨迹已经松动",
			"entry_node": "echo",
			"accent": "crimson",
		}
	if archived:
		return {
			"badge": "已归档",
			"detail": "旧钟室的钥匙 · 可重读",
			"entry_node": "coda",
			"accent": "gold",
		}
	if gate_won and not echo_unlocked:
		return {
			"badge": "尚有疑点",
			"detail": "门廊已守住 · 可回来补查",
			"entry_node": "prepare" if has_stag else "opening",
			"accent": "gold",
		}
	if has_stag:
		return {
			"badge": "已得三眼鹿",
			"detail": "去门廊守门或比对牌背",
			"entry_node": str(v.get("node", "prepare")),
			"accent": "emerald",
		}
	var cur_node := str(v.get("node", "opening"))
	if cur_node != "opening":
		return {
			"badge": "继续调查",
			"detail": "《被划去的名字》",
			"entry_node": cur_node,
			"accent": "gold",
		}
	return {
		"badge": "新残章",
		"detail": "《被划去的名字》",
		"entry_node": "opening",
		"accent": "crimson",
	}

static func opening_hand_for(save_data: Dictionary) -> Array[String]:
	var full_deck := AdventureDeckScript.get_active_deck(save_data)
	var parts := AdventureDeckScript.split_deck(full_deck)
	var out: Array[String] = []
	for item in parts["opening"]:
		out.append(str(item))
	return out

static func status_header_text(save_data: Dictionary) -> String:
	var v: Dictionary = save_data.get("vera", {})
	var owned: Array = save_data.get("owned_cards", [])
	var clues: Array = v.get("clues", [])
	if bool(v.get("echo_unlocked", false)):
		return "羁绊已解锁"
	if owned.has("stag"):
		return "已收录 · 三眼鹿"
	if bool(v.get("gate_won", false)):
		return "门廊已守住"
	return "线索 %d / 2" % clues.size()

static func _append_unique(arr: Array, val: String) -> void:
	if val == "":
		return
	for item in arr:
		if str(item) == val:
			return
	arr.append(val)

static func _room_for(node_id: String, person: String, part: int) -> String:
	if part == 5 or node_id == "echo" or node_id == "ending" or node_id == "order" or node_id == "coda":
		return "stars"
	if person == "knight":
		return "tower"
	if part == 4 or node_id == "prepare" or node_id == "gate":
		return "gate"
	if person == "stag":
		return "glass"
	return "library"

static func _get_reading_witness(v: Dictionary) -> String:
	var rw := str(v.get("reading_witness", ""))
	if rw == "vera" or rw == "sylvie":
		return rw
	var fw := str(v.get("first_witness", ""))
	if fw == "vera" or fw == "sylvie":
		return fw
	return "vera"

static func build_view_model(save_data: Dictionary, transient: Dictionary = {}) -> Dictionary:
	var v: Dictionary = save_data.get("vera", {})
	var owned: Array = save_data.get("owned_cards", [])
	var has_stag := owned.has("stag")
	var clues: Array = v.get("clues", [])
	var node_id := str(v.get("node", "opening"))
	var xp := int(save_data.get("xp", 0))
	var mats := int(save_data.get("repair_materials", 0))
	var read_list: Array = v.get("read_testimonies", [])
	var ab: Variant = save_data.get("active_battle", null)
	var has_active_battle := ab is Dictionary and not (ab as Dictionary).is_empty()
	var last_win_first := bool(transient.get("last_win_first", false))

	var vm := {
		"node": node_id,
		"person": "owl",
		"part": 1,
		"room": "library",
		"area": "灰烬回廊",
		"section": "禁书室",
		"title": "被划去的名字",
		"status_text": status_header_text(save_data),
		"blocks": [],
		"actions": [],
		"reward_card": "",
		"xp": xp,
		"repair_materials": mats,
		"has_active_battle": has_active_battle,
		"show_reread": node_id != "opening",
	}

	match node_id:
		"opening":
			vm["person"] = "owl"
			vm["part"] = 1
			vm["area"] = "灰烬回廊"
			vm["section"] = "禁书室"
			vm["title"] = "被划去的名字"
			vm["blocks"] = [
				{"type": "quote", "text": "「有人越过红线，夜枭就敲一下表盖。\n那晚，它敲了三下。」"},
				{"type": "para", "text": "维拉把一本旧账簿推到我手边。\n纸上还留着提灯烫出的圆印。"},
				{"type": "ledger", "action": "to_ink"},
			]
			var acts: Array = [
				{"id": "to_ink", "label": "检查第三行", "style": "primary"},
				{"id": "to_voice", "label": "问她那晚发生了什么", "style": "normal"},
			]
			if has_active_battle:
				acts.append({"id": "resume_battle", "label": "继续门廊布阵", "style": "link"})
			else:
				acts.append({"id": "to_prepare", "label": "暂时合上账簿，先去守门", "style": "link"})
			vm["actions"] = acts

		"voice":
			vm["person"] = "owl"
			vm["part"] = 1
			vm["area"] = "禁书室"
			vm["section"] = "证词"
			vm["title"] = "那天的灯是我熄的"
			vm["blocks"] = [
				{"type": "quote", "text": "「钟声一响，账上最后一个人就会被封进牌里。我把灯吹熄了，可笔尖还在动。」"},
				{"type": "para", "text": "维拉捏住我的手腕。她的指尖正好盖住了我虎口那道旧烫伤。"},
				{"type": "para", "text": "「笔是从里面划出去的。那个人亲手划掉了自己的名字。」"},
			]
			vm["actions"] = [
				{"id": "to_ink", "label": "用提灯照一照纸背", "style": "primary"},
				{"id": "to_opening", "label": "回到账簿", "style": "link"},
			]

		"ink":
			vm["person"] = "owl"
			vm["part"] = 1
			vm["area"] = "禁书室"
			vm["section"] = "压痕"
			vm["title"] = "纸背上的三道印"
			vm["blocks"] = [
				{"type": "para", "text": "我侧过灯，纸背浮起三道细细的压痕。最后一笔拐了两次。和我握笔的习惯一样。"},
				{"type": "paper", "heading": "从左到右", "lines": ["鹿角　·　提灯　·　羽毛"]},
				{"type": "para", "text": "一片银色的苔藓夹在书脊里。只有翡翠温室的镜面沙漏旁，才长这种草。"},
			]
			vm["actions"] = [
				{"id": "to_puzzle", "label": "去翡翠温室", "style": "primary"},
				{"id": "to_voice", "label": "重听维拉的证词" if clues.has("voice") else "问她为何熄灯", "style": "link"},
			]

		"puzzle":
			var turned := bool(v.get("turned", false))
			var errs := int(v.get("errors", 0))
			var marks_sel: Array = v.get("marks", [])
			vm["person"] = "stag"
			vm["part"] = 2
			vm["area"] = "翡翠温室"
			vm["section"] = "镜面沙漏"
			vm["title"] = "谁最后一个过门？"
			var blocks: Array = [
				{"type": "para", "text": "银砂向上流去。镜框背面浮出一行字。" if turned else "月光照在一只停摆的沙漏上。三枚铜印嵌在底座里。"},
				{"type": "paper", "heading": "账簿压痕", "lines": ["鹿角　·　提灯　·　羽毛"]},
			]
			if turned:
				blocks.append({"type": "quote", "text": "「沙漏倒转，末位先行。」"})
				blocks.append({"type": "sigils", "selected": marks_sel})
				var seq_labels: Array[String] = []
				for si in range(3):
					if si < marks_sel.size():
						seq_labels.append(MARKS[int(marks_sel[si])])
					else:
						seq_labels.append("＿")
				blocks.append({"type": "row", "left": "按下铜印", "right": "　".join(PackedStringArray(seq_labels))})
				if errs > 0:
					blocks.append({"type": "note", "text": "从纸背最右边的羽毛开始，一枚一枚向左读。" if errs > 1 else "沙漏纹丝不动。再看看印记的方向。"})
				vm["actions"] = [
					{"id": "puzzle_clear", "label": "清空顺序", "style": "link"},
					{"id": "puzzle_hint", "label": "查看提示", "style": "link"},
					{"id": "to_ink", "label": "回禁书室查证", "style": "link"},
				]
			else:
				blocks.append({"type": "rule", "icon": "hourglass", "title": "镜中的沙，一粒也没有落下。", "sub": ""})
				vm["actions"] = [
					{"id": "puzzle_turn", "label": "倒转镜面沙漏", "style": "primary"},
					{"id": "to_ink", "label": "回禁书室查证", "style": "link"},
				]
			vm["blocks"] = blocks

		"witness":
			vm["person"] = "stag"
			vm["part"] = 2
			vm["area"] = "翡翠温室"
			vm["section"] = "密匣"
			vm["title"] = "停在午夜前的三秒"
			if has_stag:
				var fw := str(v.get("first_witness", "vera"))
				vm["blocks"] = [
					{"type": "quote", "text": "「我只能把钟拨慢三秒。维拉一定还留着那页纸。」"},
					{"type": "para", "text": "铜印已经弹开，三眼鹿已收录进你的冒险收藏。"},
					{"type": "note", "text": "首次证人已锁定为：%s（不可覆盖，可在结局补读另一份证词）。" % ("维拉" if fw == "vera" else "希尔薇")},
				]
				vm["actions"] = [
					{"id": "to_gain", "label": "查看三眼鹿与批注", "style": "primary"},
					{"id": "to_prepare", "label": "前往旧约门廊", "style": "link"},
				]
			else:
				vm["blocks"] = [
					{"type": "quote", "text": "「我只能把钟拨慢三秒。维拉一定还留着那页纸。」"},
					{"type": "para", "text": "铜印依次弹开。夹层里，一张三眼鹿的牌压着一页薄纸。我看见两个陌生的字，墨迹转眼就褪掉了。"},
					{"type": "para", "text": "希尔薇伸出手。「纸上有两层字。你想让谁来读第一层？」"},
				]
				vm["actions"] = [
					{"id": "witness_vera", "label": "把原页交给维拉", "style": "primary"},
					{"id": "witness_sylvie", "label": "让希尔薇留下拓片", "style": "normal"},
				]

		"gain":
			var who := str(v.get("first_witness", "vera"))
			if who != "vera" and who != "sylvie":
				who = "vera"
			vm["person"] = "stag"
			vm["part"] = 3
			vm["area"] = "牌典新增"
			vm["section"] = "守卫 Ⅴ"
			vm["title"] = "三眼鹿 · 希尔薇"
			vm["reward_card"] = "stag"
			vm["blocks"] = [
				{"type": "para", "text": "希尔薇把牌放到我掌中。那只琥珀色的眼睛缓缓睁开，望向了我牌组里的夜枭。"},
				{
					"type": "paper",
					"heading": "维拉的页边批注" if who == "vera" else "希尔薇的镜面拓片",
					"lines": [
						"那天，第三个人早就出去了。我听得出回来的脚步。" if who == "vera" else "我把那三秒倒过来看。第三个人把我和维拉推到了门外。",
					],
				},
				{"type": "rule", "icon": "hourglass", "title": "回灵 · 每波结束额外获得 2 灵气", "sub": "同行线索　夜枭和三眼鹿的牌背，各有半支金箭。"},
			]
			vm["actions"] = [
				{"id": "to_prepare", "label": "将三眼鹿收入牌组，前往门廊", "style": "primary"},
				{"id": "open_deck_editor_echo", "label": "试试星轨回响（预览差异）", "style": "normal"},
				{"id": "to_clue", "label": "比对两张牌背", "style": "link"},
			]

		"clue":
			vm["person"] = "owl"
			vm["part"] = 3
			vm["area"] = "残章"
			vm["section"] = "两张牌背"
			vm["title"] = "箭尖指向同一处"
			vm["blocks"] = [
				{"type": "quote", "text": "「两张牌叠起来，就能看见追着最后一行字飞出去的两支箭。」"},
				{"type": "paper", "heading": "维拉的手记", "lines": ["夜枭 ＋ 三眼鹿 → 星界先知", "先知在场时，翻开暗牌。"]},
				{"type": "para", "text": "账簿背面的两个小孔，恰好吻合金箭的间距。"},
			]
			vm["actions"] = [
				{"id": "to_prepare", "label": "去旧约门廊试一试", "style": "primary"},
				{"id": "to_opening", "label": "回禁书室", "style": "link"},
			]

		"prepare":
			var active_id := str(save_data.get("active_deck", "A"))
			if not AdventureDeckScript.deck_id_valid(active_id):
				active_id = "A"
			var full_deck := AdventureDeckScript.get_active_deck(save_data)
			var cards := opening_hand_for(save_data)
			var deck_val := AdventureDeckScript.validate_deck(full_deck, owned)
			var deck_ok := bool(deck_val["ok"])
			var hints := AdventureDeckScript.analyze_deck_hints(full_deck, save_data, false)
			var slot := -1
			for si in range(mini(4, cards.size())):
				if cards[si] == "stag":
					slot = si
					break
			var open_cost := int(hints["opening_cost"])
			var ab_wave := 1
			if has_active_battle:
				ab_wave = clampi(int((ab as Dictionary).get("wave", 1)), 1, 2)
			vm["person"] = "stag" if has_stag else "owl"
			vm["part"] = 3
			vm["area"] = "备战 · 牌组 %s" % active_id
			vm["section"] = "旧约门廊"
			vm["title"] = "我的起手牌"
			var desc := "账簿留在了禁书室。今晚，先带熟悉的守卫去守门。"
			if has_stag:
				desc = "点起手牌可快捷换入或撤销三眼鹿（仅改当前方案 %s 该槽）。更多编队请点「编辑牌组」。" % active_id
			var summary_lines := AdventureDeckScript.format_summary_lines(full_deck, save_data, false)
			var tip := "\n".join(summary_lines)
			if not deck_ok:
				var errs: Array = deck_val["errors"]
				tip = "当前牌组校验未通过：" + (str(errs[0]) if not errs.is_empty() else "请重新编辑。")
			var growth_stats := AshBridgeScript.stats(save_data)
			var saved_hint := "方案 %s · 灵气 %d · 战力 %d" % [active_id, open_cost, int(growth_stats["power"])]
			vm["blocks"] = [
				{"type": "para", "text": desc},
				{"type": "cards", "cards": cards, "editable": has_stag, "selected_slot": slot},
				{"type": "row", "left": "开局灵气 8", "right": "起手 4/4 · " + saved_hint},
				{"type": "note", "text": tip},
			]
			var acts_p: Array = []
			if has_active_battle:
				acts_p.append({"id": "resume_battle", "label": "继续第 %d 波 · 沿用上次出战牌组" % ab_wave, "style": "primary"})
				acts_p.append({"id": "start_gate", "label": "用当前牌组重新挑战", "style": "normal"})
			else:
				acts_p.append({"id": "start_gate", "label": "带当前牌组（%s）出战" % active_id, "style": "primary"})
			acts_p.append({"id": "open_deck_editor", "label": "编辑牌组", "style": "normal"})
			if has_stag:
				acts_p.append({"id": "open_deck_editor_echo", "label": "试试星轨回响（预览差异）", "style": "link"})
				acts_p.append({"id": "to_clue", "label": "比对两张牌背", "style": "link"})
			else:
				acts_p.append({"id": "to_opening", "label": "回禁书室翻开账簿", "style": "link"})
			vm["actions"] = acts_p

		"normal":
			var reward_txt := "首次守住门廊 · 经验 +60 · 修复材料 +1" if last_win_first else "演练完成 · 首胜奖励已领取（经验 %d · 修复材料 %d）" % [xp, mats]
			vm["person"] = "knight"
			vm["part"] = 4
			vm["area"] = "旧约门廊"
			vm["section"] = "守卫成功"
			vm["title"] = "门外，脚步声停了"
			vm["blocks"] = [
				{"type": "para", "text": "巴尔德放下重盾，点过最后一个守夜人的名字。大家都回来了。"},
				{"type": "highlight", "text": reward_txt},
				{
					"type": "paper",
					"heading": "未解的残章",
					"lines": [
						"两张牌背上的金箭还没飞出去。账簿上，第三行仍是一片漆黑。" if has_stag else "维拉仍在禁书室等我。账簿里那个被划去的人，究竟是谁？",
					],
				},
			]
			vm["actions"] = [
				{"id": "to_prepare" if has_stag else "to_opening", "label": "换一套牌，重演门廊之战" if has_stag else "回禁书室查账", "style": "primary"},
				{"id": "to_leave", "label": "带着疑问继续前行", "style": "link"},
			]

		"leave":
			vm["person"] = "knight"
			vm["part"] = 4
			vm["area"] = "回到钟楼"
			vm["section"] = "支线保留"
			vm["title"] = "空着的一行"
			vm["blocks"] = [
				{"type": "para", "text": "巴尔德清点过门的人数时，我才想起，刚才谁也没有问我的名字。"},
				{"type": "para", "text": "「下次来，记得带上那本账簿。」他说。"},
				{"type": "note", "text": "已入藏：%s　·　经验 %d　·　修复材料 %d" % [("三眼鹿" if has_stag else "未得三眼鹿"), xp, mats]},
			]
			vm["actions"] = [
				{"id": "to_clue" if has_stag else "to_opening", "label": "查阅牌背线索" if has_stag else "回去找维拉", "style": "primary"},
				{"id": "return_chronicle", "label": "返回残章线索板", "style": "link"},
			]

		"echo":
			var reward_echo := "首次守住门廊 · 经验 +60 · 修复材料 +1" if last_win_first else "演练完成 · 首胜奖励已领取（经验 %d · 修复材料 %d）" % [xp, mats]
			vm["person"] = "prophet"
			vm["part"] = 4
			vm["area"] = "旧约门廊"
			vm["section"] = "暗牌追射"
			vm["title"] = "两支箭，三声轻响"
			vm["blocks"] = [
				{"type": "para", "text": "尖刺绊住了领头的猎犬。先知的金箭一前一后，穿过黑雾，钉在我的影子两侧。"},
				{"type": "quote", "text": "嗒。嗒。\n第三声，来自我自己的胸口。"},
				{"type": "para", "text": "残页上的墨渍正在褪去。"},
				{"type": "highlight", "text": reward_echo},
			]
			vm["actions"] = [
				{"id": "to_ending", "label": "读出第三行", "style": "primary"},
			]

		"ending":
			var who_e := _get_reading_witness(v)
			var is_vera := who_e == "vera"
			vm["person"] = "owl" if is_vera else "stag"
			vm["part"] = 5
			vm["area"] = "秘密残章"
			vm["section"] = "星轨回响"
			vm["title"] = "被划去的人，是我"
			vm["blocks"] = [
				{"type": "para", "text": "我读出了自己的笔迹。钟响时，名册最后一人会被封进牌里。为了让她们逃出去，我又跨回了红线。"},
				{
					"type": "quote",
					"text": "「你问我为什么熄灯。那晚你回来接我们的时候，明明已经走出去了。」" if is_vera else "「我只偷到了三秒。你用两秒划掉名字，最后一秒，还在跟我们说晚安。」",
				},
				{"type": "para", "text": "我划去了名字。天亮时，我也忘了它。"},
				{"type": "rule", "icon": "hourglass", "title": "羁绊解锁　·　校勘", "sub": "维拉与希尔薇同行时，每战可查看并调整牌库顶两张牌的顺序一次。"},
				{"type": "note", "text": "已读证词：%d / 2" % read_list.size()},
			]
			vm["actions"] = [
				{"id": "to_order", "label": "试用羁绊　·　校勘", "style": "primary"},
				{"id": "switch_testimony", "label": "读另一位守卫的证词", "style": "link"},
			]

		"order":
			vm["person"] = "prophet"
			vm["part"] = 5
			vm["area"] = "余音"
			vm["section"] = "校勘"
			vm["title"] = "下一张，留给谁？"
			vm["blocks"] = [
				{"type": "para", "text": "去旧钟室的路上，前方传来金属刮擦声。先知把牌库顶的两张牌展给我看。"},
				{"type": "paper", "heading": "接下来的两次抽牌", "lines": ["一　尖刺阵　·　定身", "二　重甲骑　·　阻挡"]},
			]
			vm["actions"] = [
				{"id": "coda_keep", "label": "保留顺序，先抽尖刺阵", "style": "primary"},
				{"id": "coda_swap", "label": "交换顺序，先抽重甲骑", "style": "normal"},
			]

		"coda":
			var swapped := bool(v.get("coda_swapped", false))
			var read_cnt := read_list.size()
			var witness_label := "第二份证词" if read_cnt >= 2 else "第一份证词"
			vm["person"] = "knight" if swapped else "owl"
			vm["part"] = 5
			vm["area"] = witness_label
			vm["section"] = "已归档"
			vm["title"] = "旧钟室的钥匙"
			vm["blocks"] = [
				{"type": "para", "text": "巴尔德用盾顶住了下坠的铁门。\n我从他身侧钻进旧钟室。" if swapped else "我用尖刺卡住了滑落的铁门。\n维拉弯下腰，替我照亮锁孔。"},
				{"type": "para", "text": "门上插着一把钥匙。黄铜牌上刻着一行字。"},
				{"type": "paper", "heading": "给下一个我", "lines": ["这一次，别让庄家替你拨钟。"]},
				{"type": "note", "text": "已永久归档 · 三眼鹿与羁绊「校勘」已生效\n经验 %d · 修复材料 %d · 已读证词 %d/2" % [xp, mats, read_cnt]},
			]
			vm["actions"] = [
				{"id": "to_ending", "label": "重读证词", "style": "primary"},
				{"id": "to_prepare", "label": "带羁绊重演门廊之战", "style": "normal"},
				{"id": "return_chronicle", "label": "返回残章线索板", "style": "link"},
			]

		_:
			var fallback_data := save_data.duplicate(true)
			fallback_data["vera"]["node"] = "opening"
			return build_view_model(fallback_data, transient)

	vm["room"] = _room_for(node_id, str(vm["person"]), int(vm["part"]))
	return vm

static func apply_action(save_data: Dictionary, action_id: String, payload: Dictionary = {}) -> Dictionary:
	## 纯状态转移函数。特殊写入（发牌、胜利、羁绊解锁）通过 event 返回给调用方走 AdventureStore 的原子领奖方法。
	var candidate := save_data.duplicate(true)
	var v: Dictionary = candidate["vera"]
	var owned: Array = candidate["owned_cards"]
	var dirty := false
	var events: Array = []

	match action_id:
		"to_opening":
			v["node"] = "opening"
			dirty = true
		"to_voice":
			_append_unique(v["clues"], "voice")
			v["node"] = "voice"
			dirty = true
		"to_ink":
			_append_unique(v["clues"], "ink")
			v["node"] = "ink"
			dirty = true
		"to_puzzle":
			v["node"] = "puzzle"
			dirty = true
		"puzzle_turn":
			v["turned"] = true
			v["node"] = "puzzle"
			dirty = true
		"puzzle_clear":
			v["marks"] = []
			dirty = true
		"puzzle_hint":
			v["errors"] = maxi(2, int(v.get("errors", 0)))
			dirty = true
		"puzzle_mark":
			var mark_idx := int(payload.get("index", -1))
			if bool(v.get("turned", false)) and mark_idx >= 0 and mark_idx <= 2:
				var marks: Array = v.get("marks", [])
				if not marks.has(mark_idx):
					marks.append(mark_idx)
					if marks.size() == 3:
						var ok := (int(marks[0]) == SOLUTION_MARKS[0] and int(marks[1]) == SOLUTION_MARKS[1] and int(marks[2]) == SOLUTION_MARKS[2])
						v["marks"] = []
						if ok:
							v["node"] = "witness"
							events.append("puzzle_solved")
						else:
							v["errors"] = int(v.get("errors", 0)) + 1
							events.append("puzzle_wrong")
					else:
						v["marks"] = marks
						events.append("puzzle_mark_tap")
					dirty = true
		"witness_vera":
			events.append("claim_witness:vera")
			return {"candidate": candidate, "dirty": false, "events": events}
		"witness_sylvie":
			events.append("claim_witness:sylvie")
			return {"candidate": candidate, "dirty": false, "events": events}
		"to_gain":
			if owned.has("stag"):
				v["node"] = "gain"
				dirty = true
		"to_clue":
			v["node"] = "clue"
			dirty = true
		"to_prepare":
			v["node"] = "prepare"
			dirty = true
		"select_slot":
			if owned.has("stag"):
				var slot := int(payload.get("slot", -1))
				if slot >= 0 and slot <= 3:
					var active_id := str(candidate.get("active_deck", "A"))
					if not AdventureDeckScript.deck_id_valid(active_id):
						active_id = "A"
					if not (candidate.get("decks", null) is Dictionary):
						candidate["decks"] = AdventureDeckScript.default_decks()
					var cur_deck: Array[String] = AdventureDeckScript.get_deck_by_id(candidate, active_id)
					var prev_card := ""
					var prev_map: Variant = v.get("stag_undo_card", {})
					var undo_key := "%s:%d" % [active_id, slot]
					if prev_map is Dictionary and (prev_map as Dictionary).has(undo_key):
						prev_card = str((prev_map as Dictionary)[undo_key])
					elif slot < DEFAULT_HAND.size() and DEFAULT_HAND[slot] != "stag":
						prev_card = DEFAULT_HAND[slot]
					var qres := AdventureDeckScript.apply_quick_stag_slot(cur_deck, owned, slot, prev_card)
					if bool(qres["ok"]) and bool(qres["changed"]):
						var new_map: Dictionary = (prev_map as Dictionary).duplicate(true) if prev_map is Dictionary else {}
						if bool(qres["reverted"]):
							new_map.erase(undo_key)
							v["replace_slot"] = -1
						else:
							new_map[undo_key] = str(qres["previous"])
							v["replace_slot"] = slot
						v["stag_undo_card"] = new_map
						candidate["decks"][active_id] = qres["deck"]
						candidate["active_deck"] = active_id
						dirty = true
						events.append("slot_changed")
					elif not bool(qres["ok"]):
						events.append("slot_rejected:" + str(qres["reason"]))
		"recommend_slot":
			if owned.has("stag"):
				# 兼容旧操作 ID：仅修改当前方案的第 3 格（槽位 2）为三眼鹿，遵守两张上限且不重置其他 15 张
				var active_id_r := str(candidate.get("active_deck", "A"))
				if not AdventureDeckScript.deck_id_valid(active_id_r):
					active_id_r = "A"
				if not (candidate.get("decks", null) is Dictionary):
					candidate["decks"] = AdventureDeckScript.default_decks()
				var cur_deck_r: Array[String] = AdventureDeckScript.get_deck_by_id(candidate, active_id_r)
				var qres_r := AdventureDeckScript.apply_quick_stag_slot(cur_deck_r, owned, 2, "")
				if bool(qres_r["ok"]):
					if bool(qres_r["changed"]):
						var prev_map_r: Variant = v.get("stag_undo_card", {})
						var new_map_r: Dictionary = (prev_map_r as Dictionary).duplicate(true) if prev_map_r is Dictionary else {}
						new_map_r["%s:2" % active_id_r] = str(qres_r["previous"])
						v["stag_undo_card"] = new_map_r
					v["replace_slot"] = 2
					candidate["decks"][active_id_r] = qres_r["deck"]
					candidate["active_deck"] = active_id_r
					dirty = true
					events.append("slot_changed")
				else:
					events.append("slot_rejected:" + str(qres_r["reason"]))
		"open_deck_editor":
			events.append("open_deck_editor")
			return {"candidate": candidate, "dirty": false, "events": events}
		"open_deck_editor_echo":
			events.append("open_deck_editor_echo")
			return {"candidate": candidate, "dirty": false, "events": events}
		"start_gate":
			events.append("start_gate")
			return {"candidate": candidate, "dirty": false, "events": events}
		"resume_battle":
			events.append("resume_battle")
			return {"candidate": candidate, "dirty": false, "events": events}
		"to_leave":
			v["node"] = "leave"
			dirty = true
		"to_ending":
			if bool(v.get("echo_ready", false)) or bool(v.get("echo_unlocked", false)):
				events.append("claim_proofread")
				return {"candidate": candidate, "dirty": false, "events": events}
		"switch_testimony":
			if bool(v.get("echo_unlocked", false)):
				var cur := _get_reading_witness(v)
				var nxt := "sylvie" if cur == "vera" else "vera"
				v["reading_witness"] = nxt
				_append_unique(v["read_testimonies"], nxt)
				v["node"] = "ending"
				dirty = true
		"to_order":
			if bool(v.get("echo_unlocked", false)):
				v["node"] = "order"
				dirty = true
		"coda_keep":
			if bool(v.get("echo_unlocked", false)):
				v["coda_swapped"] = false
				v["archived"] = true
				v["node"] = "coda"
				dirty = true
				events.append("archived")
		"coda_swap":
			if bool(v.get("echo_unlocked", false)):
				v["coda_swapped"] = true
				v["archived"] = true
				v["node"] = "coda"
				dirty = true
				events.append("archived")
		"reread":
			# 仅重置阅读位置，保留所有永久奖励、首次选择、已读记录、编队与完成状态
			v["node"] = "opening"
			dirty = true
			events.append("reread")
		"return_chronicle":
			events.append("return_chronicle")
			return {"candidate": candidate, "dirty": false, "events": events}

	return {"candidate": candidate, "dirty": dirty, "events": events}
