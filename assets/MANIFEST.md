# 正式美术资产完整清单（复古塔罗木刻风 · 共 28 张）

全游戏所有单位、敌人、法器、陷阱/法术卡面与 UI 关键资产均已补齐为复古塔罗木刻版画风，无几何占位图残留，可直接 `load("res://assets/...")` 使用。

## 1. UI 底图、卡背与标题徽章（3 张）
| 路径 | 尺寸 | 用途 |
| :--- | :--- | :--- |
| `res://assets/ui/board_bg.png` | `720×1280` | 竖屏空牌桌底图（顶 5 空法器槽、3×5 石板网格、底手牌托盘） |
| `res://assets/ui/card_back.png` | `256×384` | 暗纹红蜡封盖卡卡背（透明底） |
| `res://assets/ui/title_emblem.png` | `360×360` | 标题界面主徽章（黄铜圆环、红蜡封与暗纹符号，透明底） |

## 2. 我方石雕守卫（8 张，全部已支持自动按 ID 挂载）
| 路径 | 尺寸 | 阶位 | 对应 ID |
| :--- | :--- | :--- | :--- |
| `res://assets/units/owl.png` | `256×256` | 1 阶基础 | `owl`（夜枭） |
| `res://assets/units/wolf.png` | `256×256` | 1 阶基础 | `wolf`（霜狼） |
| `res://assets/units/eagle.png` | `256×256` | 1 阶基础 | `eagle`（雷鹰） |
| `res://assets/units/knight.png` | `256×256` | 1 阶基础 | `knight`（重甲骑） |
| `res://assets/units/stag.png` | `256×256` | 1 阶基础 | `stag`（三眼鹿） |
| `res://assets/units/storm_eagle.png` | `288×288` | 2 阶上位融合 | `storm_eagle`（风暴天鹰，烫金底座） |
| `res://assets/units/colossus.png` | `288×288` | 2 阶上位融合 | `colossus`（圣殿巨像，烫金底座） |
| `res://assets/units/prophet.png` | `288×288` | 2 阶上位融合 | `prophet`（星界先知，烫金底座） |

## 3. 敌方黑影妖物（4 张，全部已支持自动按 ID 挂载）
| 路径 | 尺寸 | 对应 ID |
| :--- | :--- | :--- |
| `res://assets/enemies/fiend.png` | `256×256` | `fiend`（四臂小魔） |
| `res://assets/enemies/hound.png` | `256×256` | `hound`（暗影猎犬） |
| `res://assets/enemies/raven.png` | `256×256` | `raven`（骸骨渡鸦） |
| `res://assets/enemies/boss.png` | `320×320` | `boss`（守关妖王） |

## 4. 顶部圆形法器徽章（6 张，透明底黄铜圆章 + 红蜡封）
| 路径 | 尺寸 | 对应 ID / symbol |
| :--- | :--- | :--- |
| `res://assets/relics/eye.png` | `160×160` | `eye`（全知之眼） |
| `res://assets/relics/hourglass.png` | `160×160` | `hourglass`（秘银沙漏） |
| `res://assets/relics/serpent.png` | `160×160` | `serpent`（衔尾蛇） |
| `res://assets/relics/crown.png` | `160×160` | `crown`（骸骨王冠） |
| `res://assets/relics/keys.png` | `160×160` | `keys`（双匙印） |
| `res://assets/relics/bell.png` | `160×160` | `bell`（黑金金钟） |

## 5. 陷阱与法术塔罗卡面（7 张，`240×320`）
| 路径 | 尺寸 | 类别 | 对应 ID |
| :--- | :--- | :--- | :--- |
| `res://assets/cards/spike_trap.png` | `240×320` | 陷阱 | `spike_trap`（骨刺陷阱） |
| `res://assets/cards/eclipse_mirror.png` | `240×320` | 陷阱 | `eclipse_mirror`（蚀镜） |
| `res://assets/cards/chain_fuse.png` | `240×320` | 陷阱 | `chain_fuse`（连锁引信） |
| `res://assets/cards/chalice_doom.png` | `240×320` | 陷阱 | `chalice_doom`（厄运圣杯） |
| `res://assets/cards/fusion_pact.png` | `240×320` | 法术 | `fusion_pact`（融合契约） |
| `res://assets/cards/draw_tome.png` | `240×320` | 法术 | `draw_tome`（缄默典籍） |
| `res://assets/cards/overload.png` | `240×320` | 法术 | `overload`（过载） |

## 接入说明（给脚本侧）
- `units/` 与 `enemies/` 的 12 张素材已由 `tarot_renderer.gd` 自动按 ID 加载。
- `relics/` 的 6 张素材：在 `tarot_renderer.gd` 的 `draw_relic_icon()` 中加载 `get_tex("res://assets/relics/%s.png" % symbol)`，当 `active and tex != null` 时居中绘制（约 `r * 2.15`）。
- `cards/` 的 7 张素材：
  - 在 `scripts/main.gd` 的手牌绘制 `_draw_hand()` 中，非单位卡（陷阱 / 法术）直接读取 `TarotRenderer.get_tex("res://assets/cards/%s.png" % card_id)` 铺满卡面插画框。
  - 在 `tarot_renderer.gd` 的 `draw_trap_card_face()`（3D 翻牌正面）中，加载 `get_tex("res://assets/cards/%s.png" % trap_id)` 替代几何菱形占位。
- `ui/title_emblem.png`：用于开局标题界面（`Phase.TITLE`）居中展示，配合游戏标题《缄默牌桌》与“入座开局”按钮。
