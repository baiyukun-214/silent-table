# M5 我的冒险牌组 · 实施与验收

Gemini Helium High 已按 [M5 任务单](ADVENTURE_M5_HELIUM.md) 在 Godot 接入两套冒险牌组。Codex 做了独立复验，补充了跨进程与普通选牌测试。最终共 **335 项断言通过，0 项失败**。当前是本地工作区版本，未提交、推送或安装到手机。

![旧约门廊备战、牌组编辑、推荐搭配预览](adventure-m5-reference/preview.jpg)

## 从哪里玩

1. 在 [牌典](adventure-m5-reference/archive.jpg) 左下点「我的冒险牌组」。也可以从「残章 → 被划去的名字」推进到 [旧约门廊备战](adventure-m5-reference/prepare.jpg)，点「编辑牌组」。
2. 在 [编辑器](adventure-m5-reference/m5.jpg) 选 A 或 B。前 4 张按顺序起手，后 12 张开战时洗牌。点两个槽位交换，或选中一格再开 [收藏抽屉](adventure-m5-reference/drawer.jpg) 换牌。长按可看 [守卫档案](adventure-m5-reference/inspect.jpg)。保存后可设为出战。
3. 取得三眼鹿后可 [预览星轨回响](adventure-m5-reference/modal.jpg)，选择应用到哪一套，保存并设为出战。推荐先保留一套原有配置。在 [推荐牌组](adventure-m5-reference/echo.jpg) 中，夜枭、霜狼、三眼鹿、尖刺阵合计 7 灵气。
4. 已有进度时选择继续，仍沿用当局的牌组与盘面。确认重新挑战才使用当前出战方案。首胜奖励仍是 60 经验与 1 份修复材料。

## 接入位置

- [牌组规则](../scripts/adventure/adventure_deck.gd) 与 [编辑器](../scripts/adventure/adventure_deck_editor.gd) 负责卡牌所有权、每套同名上限两张、起手守卫、预设、草稿及提示。十波中的发现记录不会授予冒险卡牌。
- [冒险档](../scripts/adventure/adventure_store.gd) 支持 v1 迁移至 v2，保留支线进度与战斗快照。遇到未知高版本时只读。
- [主场景逻辑](../scripts/main.gd)、[剧情](../scripts/adventure/vera_story.gd)、[门廊战](../scripts/adventure/vera_encounter.gd) 与 [剧情视图](../scripts/adventure/vera_view.gd) 复用原战斗循环。续战快照校验失败时保留原档。新快照以十进制字符串保存随机数状态，避免 JSON 读回时损失精度。旧快照如果此前已经损失精度，无法追回丢失的位数。

## 验收范围

| 编号 | 结果 | 已核对的行为 |
|---|---|---|
| B01 | 通过 | 无鹿、已换鹿、已归档、第二波四类 v1 样本迁移并重新加载。未知高版本文件字节不变。四类样本使用同进程重建存档对象，完整跨进程续战见 B07。 |
| B02 | 通过 | 调换起手与后备后保存 A，切 B、调查并重载。两套相互独立。复制、设为出战与保存失败后重试执行原操作，切组或编辑会取消过期重试。 |
| B03 | 通过 | 拦截未持有、第三张同名牌、强化牌、融合产物、外借牌、错误数量与无守卫起手。坏牌表单独修复。 |
| B04 | 桌面通过 | 点击两个入口均能进入编辑器。检查了返回、长按、移出取消、滚动与推荐预览。720×1280 实际渲染，另有 [390×844 长屏](adventure-m5-reference/long.jpg) 和 [720×960 模拟短屏可见区](adventure-m5-reference/short.jpg)。短屏图从 540×960 窗口裁取对应区域。尚未在手机上验证触控与刘海安全区。 |
| B05 | 通过 | 比对起手次序与后备牌数量。融合和暗牌提示按配置更新，校勘按羁绊及整副牌判断。 |
| B06 | 通过 | 夜枭和三眼鹿在内坛合成星界先知，入口布置尖刺阵。自然刷怪、伤害与追射完成两波，读出第三行解锁校勘。重甲方案也能自然通关普通结局。 |
| B07 | 通过 | 进程一使用 A 打到第二波，使用校勘、退出并改用 B。进程二继续 A，核对手牌、抽弃牌序、盘面、追射、校勘与随机数。新战才启用修改过的 B。另测缺失与损坏快照保护。 |
| B08 | 通过 | 模拟开波及结算写入失败，验证等待 180 帧时的弹层与奖励状态。重试结算仅发一份首胜奖励。单独验证战败后等待 180 帧。未逐次统计底层磁盘调用或音效播放。 |
| B09 | 通过 | 预置十波战斗和选牌两类档案，进出支线后原文件字节不变，可恢复原阶段。连点选牌只入库一次。竞速可进可退。 |
| B10 | 通过 | 原支线 127 项、冒险牌组 166 项、独立进程写入 9 项和读取 33 项全部通过。Godot 导入及 git diff --check 通过。 |

## 复验命令

本次使用 macOS 上的 Godot 4.7.2，在专用项目副本和独立用户目录内执行。测试脚本在主场景初始化前将冒险、十波、meta 三份档案指向临时目录。未读写玩家正式存档。跨进程测试两次调用共用同一编号，每轮使用新编号。

```sh
godot --headless --path . --script res://tests/vera_ledger_test.gd
godot --headless --path . --script res://tests/adventure_deck_test.gd
batch="$(date +%s)$$"
godot --headless --path . --script res://tests/adventure_restart_test.gd -- write "$batch"
godot --headless --path . --script res://tests/adventure_restart_test.gd -- read "$batch"
git diff --check
```

[原支线测试](../tests/vera_ledger_test.gd) · [牌组测试](../tests/adventure_deck_test.gd) · [跨进程与结算测试](../tests/adventure_restart_test.gd)

## 下一步建议

M6 再做灰烬桥，让玩家在第二张地图获得「时停沙网」，带回旧约门廊尝试新搭配。两关首胜后再接入主角升级与牌匣修复。本轮没有增加新地图、升级或战力数值。
