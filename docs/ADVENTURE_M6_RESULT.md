# M6 灰烬桥 · 实施与验收

从「残章 → 三幕线索板」点左下方的 [主线 · 灰烬桥](adventure-m6-reference/entry.jpg)。维拉的原入口依然可用，两关可按任意顺序完成。已有门廊首胜的玩家直接打桥即可拿到第二份材料。

![从桥上调查到翻开时停沙网的牌背](adventure-m6-reference/preview.jpg)

## 一次试玩

1. 在 [桥景](adventure-m6-reference/clues.jpg) 上查看断钟、石拱和桥灯，按物证还原守桥人当晚的动作。顺序选错可重试，线索保留。
2. 带当前冒险牌组守两波。第一波有 10 只小鬼从左上进入。第二波有 8 只小鬼沿原路前进，另有两批各 4 只猎犬直接从底边中格进入。可提前将暗牌布在 [桥拱位置](adventure-m6-reference/battle2.jpg)。沿用原 U 形棋盘，桥战有独立入口、预告、出怪时序与暖金指引。
3. [首胜](adventure-m6-reference/victory.jpg) 永久获得「时停沙网」，还可翻开 [《借来的三秒》](adventure-m6-reference/story.jpg)。时停沙网沿用已有 2 费定身和易伤效果。点「把沙网编入牌组」，选一个槽位，再从 [收藏抽屉](adventure-m6-reference/drawer.jpg) 选择沙网并保存。系统不会自动换掉原牌。
4. 随维拉去查账簿，按原支线推进至旧约门廊。两地各首次胜利给 60 经验、1 份修复材料。两关通关后在灰烬桥页面下方点「修复牌匣」，确认消耗两份材料。已开战的存档保留当时属性。
5. 回看 [修复后的属性](adventure-m6-reference/done.jpg)。每 100 经验升一级，每级道心上限增加 40，当前上限 3 级。牌匣每阶为守卫和暗牌增加 2% 伤害，当前上限两阶。两关奖励够升一级、修一次。战力是道心与伤害的汇总显示，战斗只计算一次属性增益。

| 进度 | 等级 | 道心 | 牌匣 | 战力 |
|---|---:|---:|---:|---:|
| 新档 | 1 | 4000 | 0 | 1000 |
| 两地首胜 | 2 | 4040 | 0 | 1005 |
| 修复后新战 | 2 | 4040 | 1 | 1015 |

## 接入与验证

Gemini Helium High 实施 [桥战规则](../scripts/adventure/ash_bridge.gd)、[主场景调度](../scripts/main.gd)、[存档与成长](../scripts/adventure/adventure_store.gd)，并根据行进逻辑调整猎犬的真实入口。Codex 侧完成 [场景交互与牌背故事](../scripts/adventure/ash_bridge_view.gd)、[原创桥景](../assets/adventure/ash_bridge.png)、[收藏抽屉适配](../scripts/adventure/adventure_deck_editor.gd) 和集成验证。

冒险档继续使用 v2，兼容 v1 和已有 v2 文件。桥与门廊分别使用 bridge_battle 和 active_battle。旧版程序写回时可能忽略新增字段，建议保留新版存档备份后再回退版本。

在 macOS 的 Godot 4.7.2 隔离副本中完成 **423 项断言，0 失败**。测试脚本在初始化主场景前将冒险、十波与 meta 存档重定向到临时目录。未使用玩家正式存档。Godot 导入、启动和 git diff --check 均通过。

| 测试 | 通过 | 重点 |
|---|---:|---|
| [原支线](../tests/vera_ledger_test.gd) | 127 | 维拉、追射、羁绊和归档 |
| [冒险牌组](../tests/adventure_deck_test.gd) | 166 | 双预设、坏档保护、十波和竞速 |
| [门廊跨进程](../tests/adventure_restart_test.gd) | 9 + 38 | 恢复全部快照字段，新增 5 个成长字段，重试结算 |
| [灰烬桥与成长](../tests/ash_bridge_test.gd) | 67 | 两种首胜顺序、11 张收藏、伤害倍率、跨关快照。伤害测量单独提高首怪血量以承受两次攻击 |
| [灰烬桥跨进程](../tests/ash_bridge_restart_test.gd) | 7 + 9 | 调查解谜、带 A 组存档再切 B、续战、桥拱踩阵、失败重试、空场失守 |

另在 720×1280 和 [390×844 窗口](adventure-m6-reference/long.jpg) 检查了画面。桌面脚本通过鼠标事件点入主线、调查、解谜、编队、翻牌和修复，在同一冒险档内通过战斗函数实际打完灰烬桥和门廊两波。战斗验证采用脚本布阵，未做人手试玩难度评估，未进行手机触控或设备安全区验收。工作区未提交或推送。

## 复验命令

在隔离副本的根目录执行。跨进程用例每轮使用新的数字编号。

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/vera_ledger_test.gd
godot --headless --path . --script res://tests/adventure_deck_test.gd
godot --headless --path . --script res://tests/ash_bridge_test.gd
batch="$(date +%s)$$"
for suite in adventure_restart_test ash_bridge_restart_test; do
  godot --headless --path . --script "res://tests/$suite.gd" -- write "$batch"
  godot --headless --path . --script "res://tests/$suite.gd" -- read "$batch"
done
```
