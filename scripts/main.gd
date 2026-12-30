extends Node2D

const UI = preload("res://scripts/ui/filigree_ui.gd")

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")
const CardDealMotion = preload("res://scripts/ui/card_deal_motion.gd")
const GrimoireFxScript = preload("res://scripts/ui/grimoire_fx.gd")
const RaceModeScript = preload("res://scripts/race_mode.gd")
const GlowLayerScript = preload("res://scripts/ui/glow_layer.gd")
const VfxShaderLayerScript = preload("res://scripts/ui/vfx_shader_layer.gd")
const SaveManagerScript = preload("res://scripts/core/save_manager.gd")
const TEX_ZINE_TITLE_RANSOM: Texture2D = preload("res://assets/ui/zine_hub/zine_title_ransom.png")
const TEX_ZINE_PANEL_DOSSIER: Texture2D = preload("res://assets/ui/zine_hub/zine_panel_dossier.png")
const TEX_ZINE_PANEL_POLAROID: Texture2D = preload("res://assets/ui/zine_hub/zine_panel_polaroid.png")
const TEX_ZINE_WHISPER_STRIP: Texture2D = preload("res://assets/ui/zine_hub/zine_whisper_strip.png")
const TEX_ZINE_BTN_SETTINGS: Texture2D = preload("res://assets/ui/zine_title/title_btn_settings.png")
const TEX_ZINE_BTN_SOUND: Texture2D = preload("res://assets/ui/zine_title/title_btn_sound.png")
const TEX_ZINE_GUARDIAN_T3_IDLE: Texture2D = preload("res://assets/ui/zine_guardian/guardian_t3_idle.png")
const TEX_ZINE_GUARDIAN_T3_REACT: Texture2D = preload("res://assets/ui/zine_guardian/guardian_t3_react.png")
const TEX_ZINE_STAMP_JUDGMENT: Texture2D = preload("res://assets/ui/zine_guardian/stamp_judgment_zine.png")
const HUB_GUARDIAN_IDLE_LINE := "……别误会，我只是恰好路过这张牌桌而已。"
const HUB_GUARDIAN_REACT_LINES: Array[String] = [
	"敢直视蚀日的人，通常撑不过第三张牌。",
	"啧……手脚放规矩点，别碰我的牌。",
	"哼，既然这么急着受审，那就坐下。",
	"别盯着我看。要开局就快点揭牌。",
	"……真拿你没办法。这局我勉强陪你玩到底。",
]
const TEX_HUB_CHAMBER_BG: Texture2D = preload("res://assets/ui/hub_silent_chamber_bg.png")
const TEX_HUB_DEALER_CUTOUT: Texture2D = preload("res://assets/ui/dealer_stage_cutout.png")
const TEX_HUB_CTA_PARCHMENT: Texture2D = preload("res://assets/ui/ui_torn_parchment_cta.png")
const TEX_HUB_WAX_SEAL: Texture2D = preload("res://assets/ui/ui_wax_seal_crimson.png")
const TEX_HUB_MASKING_TAPE: Texture2D = preload("res://assets/ui/ui_masking_tape_strip.png")
const TEX_HUB_BRASS_TACK: Texture2D = preload("res://assets/ui/ui_brass_thumbtack.png")
const TEX_TITLE_BG_ALTAR: Texture2D = preload("res://assets/ui/zine_title/title_bg_cathedral_altar.png")
const TEX_TITLE_LOGO_RANSOM: Texture2D = preload("res://assets/ui/zine_title/title_logo_ransom.png")
const TEX_TITLE_TAROT_RING: Texture2D = preload("res://assets/ui/zine_title/title_tarot_ring.png")
const TEX_TITLE_FOOL_CARD: Texture2D = preload("res://assets/ui/zine_title/title_center_fool_card.png")
const TEX_TITLE_BTN_START: Texture2D = preload("res://assets/ui/zine_title/title_btn_start_primary.png")
const TEX_TITLE_BTN_CONTINUE: Texture2D = preload("res://assets/ui/zine_title/title_btn_continue_strip.png")
const TEX_TITLE_BTN_SETTINGS: Texture2D = preload("res://assets/ui/zine_title/title_btn_settings.png")
const TEX_TITLE_BTN_SOUND: Texture2D = preload("res://assets/ui/zine_title/title_btn_sound.png")
const TITLE_CANDLE_UVS: Array[Vector2] = [
	Vector2(0.1642, 0.6176),
	Vector2(0.2164, 0.5811),
	Vector2(0.7370, 0.6100),
	Vector2(0.7865, 0.5804),
	Vector2(0.8371, 0.6224),
]
const AdventureStoreScript = preload("res://scripts/adventure/adventure_store.gd")
const AdventureDeckScript = preload("res://scripts/adventure/adventure_deck.gd")
const AdventureDeckEditorScript = preload("res://scripts/adventure/adventure_deck_editor.gd")
const VeraStoryScript = preload("res://scripts/adventure/vera_story.gd")
const VeraEncounterScript = preload("res://scripts/adventure/vera_encounter.gd")
const VeraViewScript = preload("res://scripts/adventure/vera_view.gd")
const AshBridgeScript = preload("res://scripts/adventure/ash_bridge.gd")
const Eclipse = preload("res://scripts/core/eclipse_tactics.gd")
const LanternDefenseScript = preload("res://scripts/core/lantern_defense.gd")

# ── Layout Constants (720 x 1280 Portrait) ───────────────────────────────────
const VIEW_W := 720.0
const VIEW_H := 1280.0
const COLS := 5
const ROWS := 6
# 竖屏大纵深战场：外环 15 格 U 形石板妖道 + 内核 3x5 黑曜石祭坛（最终 0px 贴合 battle_uroad_altar_bg.png 透视格线）
const GRID_RECT := Rect2(50.0, 354.0, 620.0, 582.0)
const ROW_YS: Array[float] = [358.0, 434.0, 512.0, 594.0, 682.0, 782.0, 932.0]
const GRID_TOP_LEFT_X := 136.0
const GRID_TOP_RIGHT_X := 584.0
const GRID_BOT_LEFT_X := 54.0
const GRID_BOT_RIGHT_X := 666.0
const CELL_W := 112.0
const CELL_H := 92.0
const U_ROAD_CELLS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5),
	Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5),
	Vector2i(4, 4), Vector2i(4, 3), Vector2i(4, 2), Vector2i(4, 1), Vector2i(4, 0),
]
const MAX_HAND := 5
const MAX_RELICS := 5
const MAX_WAVES := 10
const MAX_HP := 4000
const DRAW_COST := 2
const HAND_CARD_W := 224.0
const HAND_CARD_H := 326.0
const HAND_BASE_Y := 824.0
const HAND_CANCEL_ZONE_H := 88.0
const HAND_SPRING_STIFFNESS := 210.0
const HAND_SPRING_DAMPING := 28.0
const HAND_ROT_SPRING_STIFFNESS := 260.0
const HAND_ROT_SPRING_DAMPING := 32.0
const HAND_MAX_DRAG_TILT := 0.27925268 # 16 degrees in radians

# 顶部哥特教堂石雕 HUD（y = 0..155）——立体石雕工具圆钮置于左右下侧
const TOP_HUD_H := 155.0
const BOT_BAR_H := 131.0
const BTN_CODEX := Rect2(550.0, 152.0, 80.0, 80.0)
const BTN_RESET := Rect2(16.0, 152.0, 80.0, 80.0)
const BTN_MUTE := Rect2(632.0, 152.0, 80.0, 80.0)
const BOSS_BAR := Rect2(112.0, 172.0, 424.0, 36.0)
const BOSS_ARMOR_LAYERS := 3
const ARMORED_DAMAGE_SCALE := 0.08
const BTN_INSPECT_STAR := Rect2(486.0, 182.0, 198.0, 54.0)

# 锻铁操作栏内的相对位置。绘制、发牌、教程指示与触控共享同一基线。
const BTN_DRAW := Rect2(14.0, 1166.0, 222.0, 96.0)
const BTN_WAVE := Rect2(242.0, 1164.0, 236.0, 98.0)
const BTN_SPEED := Rect2(484.0, 1166.0, 222.0, 96.0)
const BTN_PREP_REPOSITION := Rect2(106.0, 250.0, 154.0, 60.0)
const BTN_PREP_MULLIGAN := Rect2(460.0, 250.0, 154.0, 60.0)
const BOSS_BLOCK_MAX_SECONDS := 1.8

const BTN_TITLE_START := Rect2(148.0, 1008.0, 424.0, 96.0)
const BTN_TITLE_CONTINUE := Rect2(48.0, 1176.0, 148.0, 44.0)
const BTN_TITLE_SETTINGS := Rect2(524.0, 1176.0, 148.0, 44.0)
const BTN_TITLE_MUTE := Rect2(612.0, 62.0, 64.0, 58.0)
const HUB_VAULT_RECT := Rect2(68, 230, 584, 872)
const BTN_HUB_VAULT_GIFT := Rect2(204, 997, 312, 48)
const BTN_HUB_VAULT_PACT := Rect2(399, 1140, 264, 78)
const BTN_HUB_VAULT_CLOSE := Rect2(44, 1127, 295, 100)
const BTN_RELIC_SKIP := Rect2(164, 1052, 392, 124)
const BTN_RELIC_REROLL := Rect2(497, 1162, 197, 88)
const BTN_DEFEAT_RETRY := Rect2(365, 1124, 300, 100)

const MENU_RECT := Rect2(62, 154, 596, 948)
const BTN_MENU_MUTE := Rect2(113, 385, 162, 66)
const BTN_MENU_HAPTIC := Rect2(279, 385, 162, 66)
const BTN_MENU_SPEED := Rect2(445, 385, 162, 66)
const BTN_MENU_SAVE_HOME := Rect2(115, 934, 245, 72)
const BTN_MENU_RESTART := Rect2(360, 934, 245, 72)
const BTN_MENU_CLOSE := Rect2(146, 1034, 428, 116)

const BTN_CHRONICLE_BACK := Rect2(14.0, 7.0, 82.0, 82.0)
const BTN_CHRONICLE_REPLAY := Rect2(496.0, 18.0, 202.0, 60.0)
const BTN_CHRONICLE_TAB_BOARD := Rect2(86.0, 198.0, 258.0, 48.0)
const BTN_CHRONICLE_TAB_NOTES := Rect2(376.0, 198.0, 258.0, 48.0)
const BTN_VERA_PROOFREAD := Rect2(14.0, 234.0, 148.0, 50.0)
const BTN_PROLOGUE_SKIP := Rect2(560.0, 70.0, 122.0, 50.0)
const BTN_ARCHIVE_BACK := Rect2(10.0, 21.0, 82.0, 82.0)
const BTN_ARCHIVE_GEAR := Rect2(628.0, 21.0, 82.0, 82.0)
const BTN_ARCHIVE_PREV := Rect2(226.0, 1094.0, 64.0, 48.0)
const BTN_ARCHIVE_NEXT := Rect2(430.0, 1094.0, 64.0, 48.0)
const BTN_ARCHIVE_ADV_DECK := Rect2(44.0, 1092.0, 168.0, 50.0)
const ARCHIVE_PER_PAGE := 9
const BTN_CARD_SKIP := Rect2(142.0, 1018.0, 436.0, 104.0)
const BTN_TUT_SKIP := Rect2(408.0, 172.0, 132.0, 48.0)
const CODEX_RECT := Rect2(28.0, 166.0, 664.0, 884.0)
const ARCHIVE_BOOK_RECT := Rect2(40.0, 214.0, 640.0, 874.0)
const CHRONICLE_BOOK_RECT := Rect2(46.0, 204.0, 628.0, 820.0)
const END_PANEL_RECT := Rect2(56.0, 146.0, 608.0, 912.0)
const BTN_END_RETRY := Rect2(374.0, 1114.0, 278.0, 76.0)
const BTN_END_CALAMITY := Rect2(244.0, 108.0, 232.0, 28.0)
const BTN_END_HUB_WIN := Rect2(54.0, 1106.0, 276.0, 92.0)
const BTN_END_HUB_LOSE := Rect2(60, 1134, 283, 80)
const BTN_WAGER_CONFIRM := Rect2(166.0, 1054.0, 388.0, 92.0)
const BTN_INSPECT_RECALL := Rect2(214.0, 1164.0, 292.0, 44.0)
const BTN_WORKSHOP_REROLL := Rect2(480.0, 676.0, 184.0, 86.0)
const BTN_WORKSHOP_PURGE := Rect2(114.0, 990.0, 492.0, 68.0)
const BTN_WORKSHOP_UPGRADE := Rect2(96.0, 868.0, 528.0, 92.0)
const BTN_WORKSHOP_HEAL := Rect2(56.0, 676.0, 184.0, 86.0)
const BTN_WORKSHOP_LEAVE := Rect2(174.0, 1082.0, 372.0, 74.0)
const BTN_WORKSHOP_BACK := Rect2(20.0, 41.0, 82.0, 82.0)
const GAME_FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"
const RUN_SAVE_PATH := "user://run_save.json"
const RUN_SAVE_VERSION := 1
const META_SAVE_PATH := "user://meta_save.json"
const META_SAVE_VERSION := 1

# Keep the original phase numbers stable for run_save.json. New shell screens
# are appended so an older checkpoint still resumes the same playable phase.
enum Phase { TITLE, PROLOGUE, PACT_PICK, ARCHIVE, CHAPTER_CARD, EVENT_NODE, WORKSHOP, PREP, BOSS_WAGER, BATTLE, CARD_PICK, RELIC_PICK, TRUE_ENDING, VICTORY, DEFEAT, WORLD_HUB, CHRONICLE, RACE_MODE, VERA_STORY, ADVENTURE_DECK_EDITOR, ASH_BRIDGE }

# ── Fonts, Audio, VFX & State ────────────────────────────────────────────────
var font: Font
var ui_touch_pos := Vector2(-999, -999)
var _wordmark: Label
var _falloff: GradientTexture2D
var _paper_grain: ImageTexture
var sfx: TarotSfx
var vfx: VfxEngine
var grimoire_fx: RefCounted
var race_mode: RefCounted
var transition_director: Node
var codex_open_t: float = 0.0
var archive_reveal_t: float = 1.0
var pact_enter_t: float = 1.0
var phase: Phase = Phase.TITLE
const TITLE_INTRO_SECONDS := 1.2
var title_intro_t: float = 0.0
var _title_returned: bool = false
var _title_nav_lock: bool = false
var _title_fiber_fired: bool = false
var _title_fibers: Array[Dictionary] = []
var _hub_idle_t: float = 0.0
var _hub_sweep_done: bool = false
var _hub_seat_twist_t: float = 0.0
var _hub_action_lock: bool = false
var _hub_anim_t: float = 0.0
var _hub_dossier_press_u: float = 0.0
var _hub_polaroid_press_u: float = 0.0
var _hub_cta_press_u: float = 0.0
var _hub_guard_react_t: float = 0.0
var _hub_guard_punch_t: float = 0.0
var _hub_guard_blend_u: float = 0.0
var _hub_guard_flash_t: float = 0.0
var _hub_guard_line_idx: int = -1
var _hub_guard_stamp_rot: float = -0.03
var _hub_header_cache_key := Vector3(-9999.0, -9999.0, -9999.0)
var _hub_header_tear_pts := PackedVector2Array()
var _hub_header_bar_strips: Array[Rect2] = []
var _prologue_intro_t: float = 0.0
var _prologue_replay_short: bool = false
var _prologue_top_trail: Array = []
var _prologue_seal_sound_fired: bool = false
var _prologue_wax_shards: Array[Dictionary] = []
var _prologue_finishing: bool = false
var _pact_flip_t: float = 0.0
var _pact_brush_fired: Array[bool] = [false, false, false]
var _pact_hold_idx: int = -1
var _pact_hold_t: float = 0.0
var _pact_candidate_idx: int = -1
var _pact_candidate_t: float = 0.0
var _pact_commit_lock: bool = false
var _pact_first_deal_tint: Color = Color(0.0, 0.0, 0.0, 0.0)
# 05 第零筹码状态
var _wager_enter_t: float = 0.0
var _wager_chip_pos := Vector2.ZERO
var _wager_chip_from := Vector2.ZERO
var _wager_chip_to := Vector2.ZERO
var _wager_chip_t: float = 1.0
var _wager_sparks: Array[Dictionary] = []
var _wager_confirming: bool = false
var _wager_confirm_t: float = 0.0
var _wager_confirm_sound_done: bool = false
# 09 战后择牌状态（不含 16 法器）
var _card_pick_guard_ms: int = 0
var _card_pick_committing: bool = false
var _card_pick_chosen_idx: int = -1
var _card_pick_commit_t: float = 0.0
var _card_pick_commit_id: String = ""
var _card_pick_commit_from := Vector2.ZERO
var _card_pick_commit_to := Vector2.ZERO
var _card_pick_skipping: bool = false
var _card_pick_skip_t: float = 0.0
# 10 灰雾奇遇状态
var _event_hold_idx: int = -1
var _event_hold_t: float = 0.0
var _event_scale_deg: float = 0.0
var _event_scale_target: float = 0.0
var _event_confirm_id: String = ""
var _event_confirm_t: float = 0.0
var _event_receipt_text: String = ""
var _event_receipt_t: float = 0.0
# 11 秘仪工坊状态
var _ws_hold_action: String = ""
var _ws_reroll_t: float = 1.0
var _ws_forge_t: float = 1.0
var _ws_forge_card_name: String = ""
var _ws_forge_prev_label: String = ""
var _ws_forge_new_label: String = ""
var _ws_purge_t: float = 1.0
var _ws_purge_name: String = ""
var _ws_purge_ash: Array[Dictionary] = []
var _ws_buy_fly: Array[Dictionary] = []
var _ws_hp_display: float = float(MAX_HP)
var menu_open: bool = false
var confirm_new_game: bool = false
var resume_available: bool = false
var resume_wave: int = 0
var run_save_timer: float = 0.0
var suppress_run_save: bool = false
var wave: int = 1
var hp: int = MAX_HP
var hp_display: float = float(MAX_HP)
var mana: int = 8
var max_mana_per_wave: int = 6

var hand: Array[String] = []
var hand_lift: Array[float] = []
var hand_lift_velocity: Array[float] = []
var hand_anim: Array[Dictionary] = []
var play_fly_fx: Array[Dictionary] = []
var deck_in_fx: Array[Dictionary] = []
var draw_btn_pulse: float = 0.0
var _frame_shake := Vector2.ZERO
var _last_play_origin := Vector2.ZERO
var _last_play_from_drag: bool = false
var _deal_seq: int = 0
var _deal_batch_id: int = 0
var reduced_motion: bool = false

# 统一按钮按压/回弹/滑出取消手感（0–64ms quad-out 缩至 0.96，0–110ms cubic-out 回弹，移出 12px 立即取消）
const BTN_PRESS_DOWN_SEC := 0.064
const BTN_PRESS_UP_SEC := 0.110
const BTN_PRESS_MIN_SCALE := 0.96
const BTN_PRESS_SLIDE_CANCEL_PX := 12.0
var _btn_press_id: String = ""
var _btn_press_rect := Rect2()
var _btn_press_active: bool = false
var _btn_press_t: float = 0.0
var _btn_release_id: String = ""
var _btn_release_t: float = 1.0
var _btn_release_from: float = 1.0

# 局部拒绝反馈（原控件 2 道短条纹 0–120ms 内收 3px + 原因文案停留 1.2s，绝不扣费/碎蜡）
const REJECT_FX_DUR := 1.20
var _reject_fx_anchor := Vector2.ZERO
var _reject_fx_half_w: float = 72.0
var _reject_fx_text: String = ""
var _reject_fx_elapsed: float = 99.0
var _mana_icon_flash_t: float = 0.0
var _perfect_return_fx: Array[Dictionary] = []
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []
var card_choices: Array[String] = []
var card_pick_anim: Array[Dictionary] = []
var pending_card_pick_after_relic: bool = false
var codex_open: bool = false
var hover_pick_idx: int = -1

# 第 1 波 3 步交互引导（0=放霜狼, 1=雷鹰叠放融合, 2=埋暗牌并开战, 3=完成）
const IDLE_GUIDE_DELAY := 1.8
var tutorial_step: int = 0
var tutorial_first_cell := Vector2i(2, 3)
var interactive_tutorial_done: bool = false
var idle_timer: float = 0.0
var guide_fade: float = 0.0

var selected_hand_idx: int = -1
var drag_hand_idx: int = -1
var is_dragging: bool = false
var is_swiping_hand: bool = false
var hand_scroll: float = 0.0
var hand_target_scroll: float = 0.0
# Cover-flow hand state. hand_scroll remains as the legacy input accumulator so
# old save/input paths continue to work, while these values expose the smooth
# focus used by the portrait hand rail.
var hand_focus_f: float = 0.0
var hand_focus_idx: int = 0
var swipe_start_scroll: float = 0.0
var swipe_last_snap: int = -1
var swipe_blank_active: bool = false
var _pointer_is_touch: bool = false
var _dispatching_touch: bool = false
var drag_start_pos := Vector2.ZERO
var drag_pos := Vector2.ZERO
var drag_velocity := Vector2.ZERO
var drag_last_pos := Vector2.ZERO
var drag_last_time: float = 0.0
var drag_cancel_active: bool = false
var hover_cell := Vector2i(-1, -1)
var hover_pos := Vector2(-999.0, -999.0)
var hover_hand_idx: int = -1
var hover_relic_idx: int = -1
var hover_codex_idx: int = -1
var pending_wave_draw: int = 0
var wave_preview_lanes: Array[int] = []

# 序章演出 / 初始契约 / 钟楼藏经阁状态
const PROLOGUE_LINES: Array[String] = [
	"钟声响了。又一位忘记自己姓名的执牌人，坐到了这张黑曜石桌前。",
	"桌上封印着旧世最后的神兽与禁忌。妖潮若噬尽你的道心，你也会化作石雕，被压进我的牌堆。",
	"在第一道裂缝撕开前，挑一份属于你的初始契约吧——愿烛火照见你的命数。"
]
const PROLOGUE_WELCOME_LINES: Array[String] = [
	"钟声响了。推开这扇门的人，都是忘记自己姓名的执牌人。",
	"钟楼圣殿封印着旧世神兽与禁忌牌局——既可在黑曜石桌前布阵御敌，亦可驾驭神兽驰骋星轨天穹。",
	"烛火已为你点亮。先步入钟楼圣殿，熟悉你的法典、契约与牌座吧。"
]
const PROLOGUE_ARCANA: Array[Dictionary] = [
	{"roman": "0", "title": "失 名 者", "inscription": "钟声响起，忘名者入座", "sub": "灰雾吞没了你的来路", "card": "wolf", "accent": Color(0.86, 0.72, 0.42, 1.0)},
	{"roman": "VIII", "title": "黑 曜 赌 约", "inscription": "守卫阻潮，封蜡焚妖", "sub": "外环暗牌与祭坛神兽共鸣", "card": "spike_trap", "accent": Color(0.76, 0.28, 0.24, 1.0)},
	{"roman": "XXI", "title": "启 封 之 蜡", "inscription": "破印启局，以命为注", "sub": "按碎火漆，步入第零牌局", "card": "eclipse_mirror", "accent": Color(0.95, 0.80, 0.44, 1.0)},
]
var prologue_step: int = 0
var prologue_char_t: float = 0.0
var prologue_cards_flipped: Array[bool] = [false, false, false]
var prologue_card_flip_t: Array[float] = [0.0, 0.0, 0.0]
var prologue_seal_crushed: bool = false
var prologue_seal_t: float = 0.0
var prologue_seen: bool = false
var prologue_return_target: String = "hub"  # "hub" | "pact" | "chronicle"
var hub_intro_seen: bool = false
var hub_intro_open: bool = false
var hub_enter_t: float = 1.0
var hub_vault_open: bool = false
var hub_show_dealer: bool = true
var hub_daily_claimed: bool = false
var hub_theme_idx: int = 0
var chapter_cutin_t: float = 0.0
var event_tilt_x: float = 0.0
var boss_wager_tier: int = 1  # 0=稳健试探, 1=血契加注, 2=第零豪赌
var boss_wager_resolved_wave: int = -1
var run_perfect_seals: int = 0
var run_max_chain_dmg: int = 0
var run_elapsed_sec: float = 0.0
const BTN_HUB_INTRO_OK := Rect2(204.0, 1020.0, 312.0, 58.0)
const HUB_INTRO_RECT := Rect2(52.0, 290.0, 616.0, 704.0)
var selected_pact_id: String = "storm_oath"
var archive_tab: int = 0  # 0=守卫, 1=暗牌, 2=术法, 3=法器, 4=融合律令
var archive_page: int = 0
var archive_hover_idx: int = -1
var archive_touch_active: bool = false
var archive_touch_start := Vector2.ZERO
var archive_touch_swiped: bool = false
var archive_drag_progress: float = 0.0
var archive_scroll_page: float = 0.0
var archive_drag_start_page: float = 0.0
var _archive_tab_slide_from: float = 0.0
var _archive_tab_slide_x: float = 0.0
var _archive_tab_slide_t: float = 1.0
var _archive_row_reveal_t: float = 1.0
var _archive_snap_active: bool = false
var _archive_snap_from: float = 0.0
var _archive_snap_t: float = 1.0
var _archive_midline_sound_page: int = -1
var _archive_pull_active: bool = false
var _archive_pull_t: float = 0.0
var _archive_pull_local_i: int = -1
var _archive_pull_item: String = ""
var _archive_pull_card_id: String = ""
var _archive_pull_star3: bool = false
var _archive_pull_rect := Rect2()
var _archive_pull_finger := Vector2.ZERO
var chronicle_page: int = 0
var _chronicle_return_page: int = 0
var _chronicle_archived_notes: Array[String] = []
var _chronicle_archive_fx_t: float = 1.0
var _chronicle_new_notes: Array[String] = []
var _victory_stamp_t: float = 1.0
var _victory_action_lock: bool = false
var _victory_stamp_sound_done: bool = true
var _victory_fibers: Array[Dictionary] = []

# 第四批：15 缄默密藏 / 16 契约赐福 / 17 章节揭幕 / 18 败局战报 / 19 日蚀终局 / 20 系统菜单与典籍（仅表现态，不入存档）
var _vault_open_t: float = 0.0
var _vault_closing: bool = false
var _vault_close_t: float = 0.0
var _vault_ready: bool = false
var _vault_theme_hold_idx: int = -1
var _vault_theme_from_tint := Color(0.96, 0.93, 0.89, 1.0)
var _vault_theme_cur_tint := Color(0.96, 0.93, 0.89, 1.0)
var _vault_theme_blend_t: float = 1.0
var _vault_gift_sparks: Array[Dictionary] = []
var _vault_close_guard_ms: int = 0

var _relic_enter_t: float = 0.0
var _relic_hold_idx: int = -1
var _relic_hold_t: float = 0.0
var _relic_committing: bool = false
var _relic_commit_t: float = 0.0
var _relic_commit_id: String = ""
var _relic_commit_idx: int = -1
var _relic_commit_from := Vector2.ZERO
var _relic_commit_to := Vector2.ZERO
var _relic_commit_slot: int = -1
var _relic_fly_copy: Dictionary = {}
var _relic_pending_table_pulse_id: String = ""
var _relic_lock_sound_done: bool = false
var _relic_guard_ms: int = 0

var _chapter_exiting: bool = false
var _chapter_tear_sound_done: bool = false
var _chapter_boss_bell_done: bool = false
var _chapter_fibers: Array[Dictionary] = []

var _defeat_t: float = 0.80
var _defeat_action_lock: bool = false
var _defeat_paper_sound_done: bool = true
var _defeat_ignore_release: bool = false
var _defeat_debris: Array[Dictionary] = []
var _defeat_ash: Array[Dictionary] = []

var _ending_step_t: float = 0.0
var _ending_mask_cracked: bool = false
var _ending_crack_t: float = 0.0
var _ending_crack_sound_done: bool = false
var _ending_shards: Array[Dictionary] = []
var _ending_press_down: bool = false
var _ending_press_ms: int = 0

var _menu_restart_arm_ms: int = 0
var _menu_restart_flash_t: float = 0.0
var _menu_toggle_fx: Dictionary = {}
var _recipe_inspect_active: bool = false
var _recipe_inspect_row: int = -1
var _recipe_inspect_from_menu: bool = false
var _recipe_inspect_t: float = 0.0
var _recipe_return_row: int = -1
var _recipe_return_t: float = 0.0

# 阶段二 & 三：星屑、三幕章节转场、庄家奇遇、星屑工坊、真结局与蚀日灾厄
var stardust: int = 40
var calamity_level: int = 0
var unlocked_calamity := 0
var relic_rerolled := false
var chapter_act: String = ""
var chapter_title: String = ""
var chapter_sub: String = ""
var chapter_quote: String = ""
var chapter_is_boss: bool = false
var chapter_char_t: float = 0.0
var current_event: Dictionary = {}
var used_events: Array[String] = []
var workshop_cards: Array[String] = []
var workshop_bought: Array[bool] = [false, false, false]
var workshop_purged: bool = false
var workshop_upgraded: bool = false
var workshop_healed: bool = false
var workshop_rerolled: bool = false
var ending_step: int = 0
var ending_char_t: float = 0.0
var unlocked_notes: Array[String] = []
var discovered_cards: Array[String] = []
var discovered_relics: Array[String] = []
var highest_wave: int = 0
var race_matches: int = 0
var race_wins: int = 0
var race_best_time: float = 0.0

# 3D 陀螺仪 / 视差卡牌鉴赏状态
var inspect_card_id: String = ""
var inspect_is_relic: bool = false
var inspect_custom_fusion: Dictionary = {}
var inspect_board_cell := Vector2i(-1, -1)
var inspect_preview_star: int = 2
var _previous_form_weight := 0.0
var inspect_open_t: float = 0.0
var inspect_opened_ms: int = -1000
var inspect_tilt := Vector2.ZERO
var inspect_tilt_target := Vector2.ZERO
var inspect_gyro_accum := Vector2.ZERO
var inspect_press_idx: int = -1
var inspect_press_t: float = 0.0
# 场景 12 古铜三连印与连看/差量轻压状态（仅限属性章，点击圆章不触发升级）
var _inspect_last_close_ms: int = -10000
var _medal_anim_mode: String = "stamp" # "stamp" | "fade" | "diff" | "static"
var _medal_anim_t: float = 0.0
var _medal_started: bool = false
var _medal_changed_mask: Array[bool] = [false, false, false]
var _medal_sound_fired: Array[bool] = [false, false, false]
var _medal_fiber_fired: Array[bool] = [false, false, false]
var _medal_last_values: Array[String] = []
var _medal_fibers: Array[Dictionary] = []

var grid_units: Dictionary = {}   # Vector2i -> Dictionary
var grid_traps: Dictionary = {}   # Vector2i -> Dictionary
var enemies: Array[Dictionary] = []
var spawn_queue: Array[Dictionary] = []
var wave_timer: float = 0.0

var relics: Array[String] = []
var relic_choices: Array[String] = []
var relic_trigger_fx: Array[Dictionary] = []
var bell_used: bool = false
var hourglass_used_this_wave: bool = false

var chain_count: int = 0
var chain_decay_timer: float = 0.0
var chain_bonus_mult: float = 0.5
var last_trap_pos := Vector2.ZERO
var battle_speed: float = 1.0
var wave_preview_text: String = ""
var wave_preview_is_boss: bool = false
var max_chain: int = 0
var total_kills: int = 0
var total_fusions: int = 0
var damage_by_guard: Dictionary = {}
var kills_by_guard: Dictionary = {}
var run_codex_unlocks: int = 0
# 舞台与安全区均以 Main 本地坐标表示；全屏插画和控件使用不同的边界。
var _content_rect := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var _screen_rect := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var _screen_safe_rect := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var safe_area_poll_timer: float = 0.0
var mvp_guard_id: String = ""

var hitstop_timer: float = 0.0
var hitstop_cooldown_t: float = 0.0
var ult_cutin_cd: float = 0.0
var bell_slowmo_elapsed: float = 1.0
const BELL_SLOWMO_SECONDS := 0.45
var shake_timer: float = 0.0
var shake_strength: float = 0.0
var _shake_duration := 0.0
var global_time: float = 0.0
var toast_text: String = ""
var toast_timer: float = 0.0

var flip_fx: Array[Dictionary] = []
var floaters: Array[Dictionary] = []
# 交互钩子：一指连划引爆外环暗牌 + 完美封蜡印章
var swipe_detonate_active: bool = false
var swipe_detonate_trail: Array[Dictionary] = []
var perfect_seal_stamps: Array[Dictionary] = []
var _ready_seal_centers: Array[Vector2] = []
var rng := RandomNumberGenerator.new()
var _inspector_portrait_sprite: Sprite2D = null
var _inspector_shader_mat: ShaderMaterial = null
var _hub_portrait_sprite: Sprite2D = null
var _hub_shader_mat: ShaderMaterial = null
var _end_mvp_portrait_sprite: Sprite2D = null
var _end_mvp_shader_mat: ShaderMaterial = null
var _end_fg_layer: Node2D = null
var _card_pick_frame_overlay: TextureRect = null
var _wager_slips_layer: Node2D = null
var _wager_slip_nodes: Array[Dictionary] = []
# 守卫档案（12）与缄默残章（13）物理装帧层（真实编织红毛线 Line2D / 褶皱美纹胶布 / 3D 黄铜图钉）
var _dossier_bg_layer: Node2D = null
var _dossier_yarn_layer: Node2D = null
var _dossier_fg_layer: Node2D = null
var _dossier_props_layer: Node2D = null
var _dossier_adj_yarns: Array[Dictionary] = []
var _dossier_top_tapes: Array[Dictionary] = []
var _chronicle_bg_layer: Node2D = null
var _chronicle_yarn_back_layer: Node2D = null
var _chronicle_fg_layer: Node2D = null
var _chronicle_yarn_top_layer: Node2D = null
var _chronicle_props_layer: Node2D = null
var _chronicle_c3_yarns: Array[Dictionary] = []
var _chronicle_c2_yarn_links: Array[Dictionary] = []
var _chronicle_pin_nodes: Array[Dictionary] = []
var _chronicle_glint_node: Sprite2D = null
var _atmosphere_rect: ColorRect = null
var _atmosphere_mat: ShaderMaterial = null
var _glow_layer: Node2D = null
var _vfx_shader_layer: VfxShaderLayerScript
var _combat_art: Node2D
var _combat_ink: Node2D
var _glow_active_last: bool = false
const HUB_SHOWCASE_IDS: Array[String] = ["obsidian_seraph", "prophet", "storm_eagle", "wolf", "owl", "plague_hydra"]

# 《被划去的名字》支线与独立门廊战状态（与经典十波模式严格隔离）
static var override_adventure_save_path: String = ""
static var override_run_save_path: String = ""
static var override_meta_save_path: String = ""
var adventure_store: RefCounted = null
var vera_view: Node2D = null
var ash_bridge_view: Node2D = null
var adventure_deck_editor: Node2D = null
var battle_context: String = "classic" # "classic" | "vera_gate" | "ash_bridge"
var vera_deck_meta: Dictionary = {}
var bridge_deck_meta: Dictionary = {}
var lantern_state: Dictionary = {}
var prep_reposition_left: int = 0
var prep_mulligan_left: int = 0
var prep_tactical_mode: String = "" # "" | "reposition" | "mulligan"
var prep_reposition_src := Vector2i(-1, -1)
var _adventure_battle_stats: Dictionary = {}
var _vera_transient: Dictionary = {}
var _vera_pending_retry_action: String = ""
var _vera_pending_retry_payload: Dictionary = {}
var _vera_entry_return_phase: Phase = Phase.CHRONICLE
var _ash_bridge_return_page: String = "map"
var _deck_editor_return_phase: Phase = Phase.ARCHIVE
var _deck_editor_return_archive_page: int = 0
var _deck_editor_return_archive_tab: int = 0
var _vera_confirm_restart_modal: bool = false
var _vera_restart_overlay: Node2D = null
var _vera_restart_hits: Array[Dictionary] = []
var _vera_checkpoint_retry_state: Dictionary = {}
var _classic_run_backup: Dictionary = {}
var _vera_end_modal: Dictionary = {} # 失败/写入失败重试弹层
var _vera_fail_hit_cache: Array[Dictionary] = []

func _run_save_path() -> String:
	return override_run_save_path if override_run_save_path != "" else RUN_SAVE_PATH

func _meta_save_path() -> String:
	return override_meta_save_path if override_meta_save_path != "" else META_SAVE_PATH

func _ready() -> void:
	rng.randomize()
	var serif_body := TarotRenderer.font_body_serif()
	if serif_body != null:
		font = serif_body
	else:
		var bundled_font := load(GAME_FONT_PATH) as Font
		if bundled_font != null:
			font = bundled_font
		else:
			push_warning("内置字体加载失败，回退至 SystemFont: " + GAME_FONT_PATH)
			var sys_font := SystemFont.new()
			sys_font.font_names = PackedStringArray([
				"PingFang SC", "STHeiti", "Hiragino Sans GB",
				"Noto Sans CJK SC", "Microsoft YaHei", "sans-serif"
			])
			font = sys_font
	_setup_title_art()
	sfx = TarotSfx.new()
	add_child(sfx)
	vfx = VfxEngine.new()
	vfx.projectile_arrived.connect(_on_projectile_contact)
	grimoire_fx = GrimoireFxScript.new()
	race_mode = RaceModeScript.new()
	var board_clip := Control.new()
	board_clip.position = VfxShaderLayerScript.FX_BOARD.position
	board_clip.size = VfxShaderLayerScript.FX_BOARD.size
	board_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_clip.clip_contents = true
	add_child(board_clip)
	vfx.foes.setup(board_clip)
	_combat_art = Node2D.new()
	_combat_art.z_index = 3
	_combat_art.position = -board_clip.position
	_combat_art.draw.connect(_draw_board_effects)
	board_clip.add_child(_combat_art)
	_glow_layer = GlowLayerScript.new() as Node2D
	_glow_layer.position = -board_clip.position
	_glow_layer.set("owner_main", self)
	board_clip.add_child(_glow_layer)
	_vfx_shader_layer = VfxShaderLayerScript.new()
	add_child(_vfx_shader_layer)
	_combat_ink = Node2D.new()
	_combat_ink.z_index = 9
	_combat_ink.draw.connect(_draw_combat_ink)
	add_child(_combat_ink)
	var transition_script := load("res://scripts/ui/transition_director.gd") as Script
	if transition_script != null:
		transition_director = transition_script.new() as Node
		add_child(transition_director)
	# 全局牌桌光影暗角焊合层（统一所有贴图与 UI 的明暗与色温）
	var atmos_shader := load("res://assets/shaders/table_atmosphere.gdshader") as Shader
	if atmos_shader != null:
		_atmosphere_mat = ShaderMaterial.new()
		_atmosphere_mat.shader = atmos_shader
		_atmosphere_rect = ColorRect.new()
		_atmosphere_rect.position = Vector2.ZERO
		_atmosphere_rect.size = Vector2(VIEW_W, VIEW_H)
		_atmosphere_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Keep the grade as a low-alpha final veil. Its shader contribution is
		# intentionally subtle so it unifies the painted assets without washing
		# out the hierarchy on title, hub and result pages.
		_atmosphere_rect.z_index = 0
		_atmosphere_rect.modulate = Color(1.0, 1.0, 1.0, 0.22)
		_atmosphere_rect.material = _atmosphere_mat
		add_child(_atmosphere_rect)
	# 3D 鉴赏 & 主厅活体看板 GPU 镜面立绘节点
	var portrait_shader := load("res://assets/shaders/portrait_alive.gdshader") as Shader
	_inspector_portrait_sprite = Sprite2D.new()
	_inspector_portrait_sprite.visible = false
	_inspector_portrait_sprite.z_index = 20
	_inspector_portrait_sprite.centered = true
	if portrait_shader != null:
		_inspector_shader_mat = ShaderMaterial.new()
		_inspector_shader_mat.shader = portrait_shader
		_inspector_portrait_sprite.material = _inspector_shader_mat
	add_child(_inspector_portrait_sprite)
	_hub_portrait_sprite = Sprite2D.new()
	_hub_portrait_sprite.visible = false
	_hub_portrait_sprite.z_index = 8
	_hub_portrait_sprite.centered = true
	if portrait_shader != null:
		_hub_shader_mat = ShaderMaterial.new()
		_hub_shader_mat.shader = portrait_shader
		_hub_portrait_sprite.material = _hub_shader_mat
	add_child(_hub_portrait_sprite)
	_end_mvp_portrait_sprite = Sprite2D.new()
	_end_mvp_portrait_sprite.visible = false
	_end_mvp_portrait_sprite.z_index = 14
	_end_mvp_portrait_sprite.centered = true
	if portrait_shader != null:
		_end_mvp_shader_mat = ShaderMaterial.new()
		_end_mvp_shader_mat.shader = portrait_shader
		_end_mvp_portrait_sprite.material = _end_mvp_shader_mat
	add_child(_end_mvp_portrait_sprite)
	_end_fg_layer = Node2D.new()
	_end_fg_layer.visible = false
	_end_fg_layer.z_index = 16
	_end_fg_layer.draw.connect(_draw_end_overlay_fg)
	add_child(_end_fg_layer)
	_card_pick_frame_overlay = TextureRect.new()
	_card_pick_frame_overlay.texture = TarotRenderer.get_tex("res://assets/ui/ui_zine_corner_frame_overlay.png")
	_card_pick_frame_overlay.position = Vector2.ZERO
	_card_pick_frame_overlay.size = Vector2(VIEW_W, VIEW_H)
	_card_pick_frame_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_pick_frame_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_card_pick_frame_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_pick_frame_overlay.z_index = 12
	_card_pick_frame_overlay.visible = false
	add_child(_card_pick_frame_overlay)
	_setup_boss_wager_slips()
	_setup_physical_board_layers()
	_setup_vera_adventure()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_update_display_safe_area):
		get_viewport().size_changed.connect(_update_display_safe_area)
	_update_display_safe_area()
	# Touch the high-frequency shader/texture resources once on the main thread.
	# Godot caches them after this quiet pass, avoiding the first long-press hitch.
	_prewarm_showcase_resources()
	# Build a clean in-memory shell while preserving a previous run for the
	# title-page Continue entry. A deliberate new-game action clears it later.
	# Load persistent meta preferences before building the initial empty run shell
	# so _start_new_game/_mark_discovered never overwrite meta_save.json with defaults.
	_load_meta_save()
	suppress_run_save = true
	_start_new_game("", false)
	suppress_run_save = false
	phase = Phase.TITLE
	title_intro_t = 0.0
	_refresh_run_save_state()

func _update_display_safe_area() -> void:
	var vp_size := get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = Vector2(VIEW_W, VIEW_H)
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		if win.x <= 1.0 or win.y <= 1.0:
			win = Vector2(DisplayServer.screen_get_size())
		_apply_display_layout(vp_size, win, Rect2(DisplayServer.get_display_safe_area()))
	else:
		_apply_display_layout(vp_size, vp_size, Rect2(Vector2.ZERO, vp_size))

func _apply_display_layout(vp_size: Vector2, window_px: Vector2, safe_px: Rect2) -> void:
	var screen := Rect2(Vector2.ZERO, vp_size)
	var safe := screen
	if window_px.x > 1.0 and window_px.y > 1.0 and safe_px.has_area():
		var ratio := vp_size / window_px
		var clipped := screen.intersection(Rect2(safe_px.position * ratio, safe_px.size * ratio))
		if clipped.size.x > 1.0 and clipped.size.y > 1.0:
			safe = clipped

	# 将固定布局的牌桌、弹窗、结算整体放入安全区。仅当短屏真的放不下才等比缩小。
	var stage := Vector2(VIEW_W, VIEW_H)
	var fit := minf(1.0, minf(safe.size.x / stage.x, safe.size.y / stage.y))
	scale = Vector2.ONE * fit
	position = safe.get_center() - stage * fit * 0.5
	var local := transform.affine_inverse()
	_screen_rect = local * screen
	_screen_safe_rect = local * safe
	# 全屏页从物理屏幕起算，不能用安全区与 1280 高舞台的交集推算刘海高度。
	# 额外留白只使用长屏富余空间，保证短屏底栏不会盖住翻页及开局按钮。
	var gap := clampf((_screen_safe_rect.size.y - VIEW_H) * 0.5, 0.0, 14.0)
	_content_rect = _screen_safe_rect.grow_individual(0, -gap, 0, -gap)
	if _atmosphere_rect != null:
		_atmosphere_rect.position = _screen_rect.position
		_atmosphere_rect.size = _screen_rect.size
	if _chronicle_bg_layer != null:
		_chronicle_bg_layer.queue_redraw()

func _hub_top_y() -> float:
	return _content_rect.position.y

func _hub_nav_bottom_y() -> float:
	return _content_rect.end.y

func _layout_adventure(view: Node2D) -> void:
	var top := _content_rect.position.y - _screen_rect.position.y
	var bottom := _screen_rect.end.y - _content_rect.end.y
	view.set_layout_metrics(_screen_rect, top, bottom, reduced_motion)

func _hub_back_rect() -> Rect2:
	return Rect2(14.0, _hub_top_y() + 18.0, 312.0, 148.0)

func _hub_top_menu_rect() -> Rect2:
	return Rect2(546.0, _hub_top_y() + 122.0, 68.0, 68.0)

func _hub_top_mute_rect() -> Rect2:
	return Rect2(632.0, _hub_top_y() + 122.0, 68.0, 68.0)

func _hub_calamity_chip_rect() -> Rect2:
	return Rect2(346.0, _hub_top_y() + 74.0, 170.0, 40.0)

func _hub_codex_chip_rect() -> Rect2:
	return Rect2(528.0, _hub_top_y() + 74.0, 176.0, 40.0)

func _hub_dossier_rect() -> Rect2:
	return Rect2(8.0, _hub_top_y() + 206.0, 206.0, 260.0)

func _hub_stage_card_rect() -> Rect2:
	return Rect2(506.0, _hub_top_y() + 206.0, 206.0, 258.0)

func _hub_cta_base_y() -> float:
	var nav_top := _hub_nav_bottom_y() - TarotRenderer.DS_NAV_BAR_H
	var reserve := 208.0 if resume_available else 156.0
	return clampf(nav_top - reserve, 956.0, 1110.0)

func _hub_table_rect() -> Rect2:
	return Rect2(152.0, _hub_cta_base_y(), 416.0, 112.0)

func _hub_new_rect() -> Rect2:
	return Rect2(206.0, _hub_cta_base_y() + 122.0, 308.0, 60.0)

func _hub_pact_tab_rect() -> Rect2:
	return Rect2(0.0, _hub_cta_base_y() + 26.0, 140.0, 64.0)

func _hub_swap_tab_rect() -> Rect2:
	return Rect2(580.0, _hub_cta_base_y() + 26.0, 140.0, 64.0)

func _handle_race_mode_action(r_act: String) -> void:
	if r_act == "":
		return
	if r_act == "back_hub" or r_act == "nav_2":
		_enter_world_hub(false)
		if sfx != null:
			sfx.play_ui_click()
	elif r_act == "nav_0":
		_enter_world_hub(false)
		_open_hub_vault()
		if sfx != null:
			sfx.play_ui_click()
	elif r_act == "nav_1":
		_hub_action_lock = false
		hub_vault_open = false
		phase = Phase.ARCHIVE
		archive_tab = 0
		archive_page = 0
		archive_scroll_page = 0.0
		archive_reveal_t = 0.0
		if sfx != null:
			sfx.play_page_turn(1)
	elif r_act == "nav_4":
		_hub_action_lock = false
		hub_vault_open = false
		_enter_chronicle(false)
		if grimoire_fx != null:
			grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
		if sfx != null:
			sfx.play_page_turn(1)

func _prewarm_showcase_resources() -> void:
	CardShowcase.prewarm_resources()
	VfxEngine.FxTextures.prewarm()
	var fibres := FastNoiseLite.new()
	fibres.seed = 8153
	fibres.frequency = 0.21
	fibres.fractal_octaves = 3
	_paper_grain = ImageTexture.create_from_image(fibres.get_image(332, 415))
	# Submit one off-screen, almost-transparent draw for each high-frequency
	# shader. ResourceLoader alone only warms parsing, while this also primes the
	# first GPU material compile before a long press opens the inspector.
	var warm_tex := TarotRenderer.unit_texture("prophet")
	if _inspector_portrait_sprite != null and warm_tex != null:
		_inspector_portrait_sprite.texture = warm_tex
		_inspector_portrait_sprite.position = Vector2(VIEW_W * 0.5, VIEW_H * 0.5)
		_inspector_portrait_sprite.scale = Vector2(0.01, 0.01)
		_inspector_portrait_sprite.modulate = Color(1.0, 1.0, 1.0, 0.001)
		_inspector_portrait_sprite.visible = true
	call_deferred("_finish_showcase_prewarm")

func _finish_showcase_prewarm() -> void:
	if _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false
		_inspector_portrait_sprite.modulate = Color.WHITE

func _load_meta_save() -> void:
	var parsed: Variant = SaveManagerScript.read_json_variant(_meta_save_path())
	if not parsed is Dictionary or int(parsed.get("version", 0)) != META_SAVE_VERSION:
		return
	var data: Dictionary = parsed
	if sfx != null:
		sfx.set_muted(bool(data.get("muted", false)))
		# Accept both spellings so older meta saves keep their preference while
		# new saves expose the singular field used by the mobile settings spec.
		sfx.set_haptics_enabled(bool(data.get("haptic_enabled", data.get("haptics_enabled", true))))
	interactive_tutorial_done = bool(data.get("interactive_tutorial_done", false))
	prologue_seen = bool(data.get("prologue_seen", false))
	hub_intro_seen = bool(data.get("hub_intro_seen", false))
	reduced_motion = bool(data.get("reduced_motion", false))
	battle_speed = 2.0 if float(data.get("battle_speed", 1.0)) >= 1.5 else 1.0
	discovered_cards.clear()
	var loaded_cards: Variant = data.get("discovered_cards", [])
	if loaded_cards is Array:
		for value in loaded_cards:
			if CardData.CARDS.has(str(value)):
				discovered_cards.append(str(value))
	discovered_relics.clear()
	var loaded_relics: Variant = data.get("discovered_relics", [])
	if loaded_relics is Array:
		for value in loaded_relics:
			if CardData.RELICS.has(str(value)):
				discovered_relics.append(str(value))
	unlocked_notes.clear()
	var loaded_notes: Variant = data.get("unlocked_notes", [])
	if loaded_notes is Array:
		for value in loaded_notes:
			unlocked_notes.append(str(value))
	# 启动时已拥有的残卷视为已归档，仅后续本会话新解锁的记录才触发 0–900 ms 线索归档分镜
	_chronicle_archived_notes = unlocked_notes.duplicate()
	highest_wave = maxi(0, int(data.get("highest_wave", 0)))
	unlocked_calamity = maxi(0, int(data.get("unlocked_calamity", 0)))
	race_matches = maxi(0, int(data.get("race_matches", 0)))
	race_wins = maxi(0, int(data.get("race_wins", 0)))
	race_best_time = maxf(0.0, float(data.get("race_best_time", 0.0)))
	if race_mode != null:
		race_mode.career_stats = {"matches": race_matches, "wins": race_wins, "best_time": race_best_time}

func _save_meta_save() -> void:
	if _is_vera_context():
		return
	var data := {
		"version": META_SAVE_VERSION,
		"muted": sfx != null and sfx.is_muted(),
		"haptics_enabled": sfx == null or sfx.is_haptics_enabled(),
		"haptic_enabled": sfx == null or sfx.is_haptics_enabled(),
		"interactive_tutorial_done": interactive_tutorial_done,
		"prologue_seen": prologue_seen,
		"hub_intro_seen": hub_intro_seen,
		"battle_speed": battle_speed,
		"unlocked_notes": unlocked_notes.duplicate(),
		"discovered_cards": discovered_cards.duplicate(),
		"discovered_relics": discovered_relics.duplicate(),
		"highest_wave": highest_wave,
		"unlocked_calamity": unlocked_calamity,
		"race_matches": race_matches,
		"race_wins": race_wins,
		"race_best_time": race_best_time,
	}
	SaveManagerScript.write_json_file(_meta_save_path(), data)

func _complete_interactive_tutorial() -> void:
	if interactive_tutorial_done:
		return
	interactive_tutorial_done = true
	_save_meta_save()

func _card_def(cid: String) -> Dictionary:
	return CardData.get_card_def(cid)

func _mark_discovered(item_id: String, is_relic: bool) -> void:
	if _is_vera_context():
		return
	var norm_id := item_id if is_relic else CardData.base_card_id(item_id)
	var target := discovered_relics if is_relic else discovered_cards
	if not target.has(norm_id):
		target.append(norm_id)
		run_codex_unlocks += 1
		if not suppress_run_save:
			_save_meta_save()

func _start_new_game(pact_id: String = "", clear_save: bool = true) -> void:
	Engine.time_scale = 1.0
	bell_slowmo_elapsed = BELL_SLOWMO_SECONDS
	if clear_save:
		_clear_run_save()
	phase = Phase.PREP
	wave = 1
	hp = MAX_HP
	hp_display = float(MAX_HP)
	mana = 8
	max_mana_per_wave = 6
	stardust = 40
	used_events.clear()
	current_event = {}
	ending_step = 0
	ending_char_t = 0.0
	run_save_timer = 0.0
	hand.clear()
	hand_lift.clear()
	hand_lift_velocity.clear()
	hand_anim.clear()
	play_fly_fx.clear()
	deck_in_fx.clear()
	draw_btn_pulse = 0.0
	_last_play_origin = Vector2.ZERO
	_last_play_from_drag = false
	_deal_seq = 0
	draw_pile.clear()
	discard_pile.clear()
	card_choices.clear()
	card_pick_anim.clear()
	pending_card_pick_after_relic = false
	codex_open = false
	hover_pick_idx = -1
	tutorial_step = 0
	tutorial_first_cell = Vector2i(2, 3)
	idle_timer = 0.0
	guide_fade = 0.0
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	drag_velocity = Vector2.ZERO
	drag_cancel_active = false
	is_swiping_hand = false
	swipe_blank_active = false
	ult_cutin_cd = 0.0
	hand_scroll = 0.0
	hand_target_scroll = 0.0
	hand_focus_f = 0.0
	hand_focus_idx = 0
	swipe_last_snap = -1
	pending_wave_draw = 0
	wave_preview_lanes.clear()
	hover_cell = Vector2i(-1, -1)
	hover_pos = Vector2(-999.0, -999.0)
	hover_hand_idx = -1
	hover_relic_idx = -1
	hover_codex_idx = -1
	inspect_card_id = ""
	inspect_is_relic = false
	inspect_custom_fusion = {}
	inspect_board_cell = Vector2i(-1, -1)
	inspect_preview_star = 2
	inspect_open_t = 0.0
	inspect_opened_ms = -1000
	inspect_tilt = Vector2.ZERO
	inspect_tilt_target = Vector2.ZERO
	inspect_gyro_accum = Vector2.ZERO
	inspect_press_idx = -1
	inspect_press_t = 0.0
	workshop_rerolled = false
	workshop_upgraded = false
	grid_units.clear()
	grid_traps.clear()
	enemies.clear()
	spawn_queue.clear()
	lantern_state = LanternDefenseScript.make_empty_state()
	prep_reposition_left = 0
	prep_mulligan_left = 0
	prep_tactical_mode = ""
	prep_reposition_src = Vector2i(-1, -1)
	relics.clear()
	relic_choices.clear()
	relic_trigger_fx.clear()
	bell_used = false
	hourglass_used_this_wave = false
	chain_count = 0
	chain_decay_timer = 0.0
	chain_bonus_mult = 0.5
	last_trap_pos = Vector2.ZERO
	max_chain = 0
	total_kills = 0
	boss_wager_tier = 1
	boss_wager_resolved_wave = -1
	run_perfect_seals = 0
	run_max_chain_dmg = 0
	run_elapsed_sec = 0.0
	total_fusions = 0
	damage_by_guard.clear()
	kills_by_guard.clear()
	run_codex_unlocks = 0
	mvp_guard_id = ""
	flip_fx.clear()
	floaters.clear()
	wave_timer = 0.0
	if vfx != null:
		vfx.reset(VIEW_W, VIEW_H)
	if grimoire_fx != null:
		grimoire_fx.reset()

	# 按选定流派契约配置开局法器、起手牌与抽牌堆
	if pact_id != "":
		selected_pact_id = pact_id
	_pact_commit_lock = false
	_hub_action_lock = false
	_title_nav_lock = false
	var chosen_pact: Dictionary = CardData.STARTER_PACTS[0]
	for pk: Dictionary in CardData.STARTER_PACTS:
		if str(pk["id"]) == selected_pact_id:
			chosen_pact = pk
			break
	# 08 缔结契约后，首手第一张发牌带一次对应流派微光
	match str(chosen_pact["id"]):
		"storm_oath":
			_pact_first_deal_tint = CardData.COL_STORM
		"wax_pact":
			_pact_first_deal_tint = CardData.COL_WAX_LIGHT
		_:
			_pact_first_deal_tint = CardData.COL_GOLD_BRIGHT
	var starter_relic := str(chosen_pact["relic"])
	relics.append(starter_relic)
	_mark_discovered(starter_relic, true)
	hand.clear()
	for cid_v in chosen_pact["hand"]:
		var cid_s := str(cid_v)
		hand.append(cid_s)
		_mark_discovered(cid_s, false)
	hand_lift.clear()
	hand_lift_velocity.clear()
	hand_anim.clear()
	_deal_batch_id += 1
	for i in range(hand.size()):
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_enqueue_hand_deal(i, _battle_button(BTN_DRAW).get_center(), float(i) * 0.085, 0.36, _deal_batch_id, i == hand.size() - 1)
	hand_scroll = 0.0 if bool(chosen_pact.get("tutorial", false)) else maxf(0.0, float(hand.size() - 1) * 0.5)
	hand_target_scroll = hand_scroll
	hand_focus_f = hand_scroll
	hand_focus_idx = clampi(roundi(hand_scroll), 0, maxi(0, hand.size() - 1))
	draw_pile.clear()
	for cid_v in chosen_pact["extra_draw"]:
		draw_pile.append(str(cid_v))
	_shuffle_strings(draw_pile)
	if not bool(chosen_pact.get("tutorial", false)) or interactive_tutorial_done:
		tutorial_step = 3
	_refresh_wave_preview()
	_open_chapter_or_prep("契约已成【%s】· 拖拽手牌布阵迎敌" % str(chosen_pact["name"]))
	queue_redraw()

# ── Run checkpoint / resume ────────────────────────────────────────────────
# Save data is deliberately made from plain JSON-compatible values. CardData
# contains Colors and the board maps use Vector2i keys, so those values carry a
# tiny type marker and are reconstructed on load.
func _save_value(value: Variant) -> Variant:
	return SaveManagerScript.encode_value(value)

func _load_value(value: Variant) -> Variant:
	return SaveManagerScript.decode_value(value)

func _save_grid_map(source: Dictionary) -> Array:
	return SaveManagerScript.encode_grid_map(source)

func _restore_grid_map(target: Dictionary, encoded: Variant) -> void:
	SaveManagerScript.restore_grid_map(target, encoded)

func _run_save_payload() -> Dictionary:
	return {
		"version": RUN_SAVE_VERSION,
		"phase": int(phase),
		"wave": wave,
		"hp": hp,
		"mana": mana,
		"max_mana_per_wave": max_mana_per_wave,
		"stardust": stardust,
		"calamity_level": calamity_level,
		"relic_rerolled": relic_rerolled,
		"run_elapsed_sec": run_elapsed_sec,
		"run_max_chain_dmg": run_max_chain_dmg,
		"selected_pact_id": selected_pact_id,
		"tutorial_step": tutorial_step,
		"hand": _save_value(hand),
		"hand_lift": _save_value(hand_lift),
		"draw_pile": _save_value(draw_pile),
		"discard_pile": _save_value(discard_pile),
		"card_choices": _save_value(card_choices),
		"pending_card_pick_after_relic": pending_card_pick_after_relic,
		"grid_units": _save_grid_map(grid_units),
		"grid_traps": _save_grid_map(grid_traps),
		"enemies": _save_value(enemies),
		"spawn_queue": _save_value(spawn_queue),
		"wave_timer": wave_timer,
		"relics": _save_value(relics),
		"relic_choices": _save_value(relic_choices),
		"bell_used": bell_used,
		"hourglass_used_this_wave": hourglass_used_this_wave,
		"chain_count": chain_count,
		"chain_decay_timer": chain_decay_timer,
		"chain_bonus_mult": chain_bonus_mult,
		"max_chain": max_chain,
		"total_kills": total_kills,
		"total_fusions": total_fusions,
		"damage_by_guard": _save_value(damage_by_guard),
		"kills_by_guard": _save_value(kills_by_guard),
		"run_codex_unlocks": run_codex_unlocks,
		"pending_wave_draw": pending_wave_draw,
		"wave_preview_lanes": _save_value(wave_preview_lanes),
		"wave_preview_text": wave_preview_text,
		"wave_preview_is_boss": wave_preview_is_boss,
		"lantern_state": _save_value(lantern_state),
		"prep_reposition_left": prep_reposition_left,
		"prep_mulligan_left": prep_mulligan_left,
		"used_events": _save_value(used_events),
		"current_event": _save_value(current_event),
		"workshop_cards": _save_value(workshop_cards),
		"workshop_bought": _save_value(workshop_bought),
		"workshop_purged": workshop_purged,
		"workshop_upgraded": workshop_upgraded,
		"workshop_healed": workshop_healed,
		"workshop_rerolled": workshop_rerolled,
		"chapter_act": chapter_act,
		"chapter_title": chapter_title,
		"chapter_sub": chapter_sub,
		"chapter_quote": chapter_quote,
		"chapter_is_boss": chapter_is_boss,
		"chapter_char_t": chapter_char_t,
		"unlocked_notes": _save_value(unlocked_notes),
		"ending_step": ending_step,
	}

func _save_run_checkpoint() -> void:
	if suppress_run_save or _is_vera_context():
		return
	highest_wave = maxi(highest_wave, wave)
	_save_meta_save()
	if not SaveManagerScript.write_json_file(_run_save_path(), _run_save_payload()):
		push_warning("无法写入牌局存档: " + _run_save_path())
		return
	resume_available = true
	resume_wave = wave

func _clear_run_save() -> void:
	if _is_vera_context():
		return
	resume_available = false
	resume_wave = 0
	SaveManagerScript.remove_file(_run_save_path())

func _refresh_run_save_state() -> void:
	resume_available = false
	resume_wave = 0
	if not SaveManagerScript.file_exists(_run_save_path()):
		return
	var parsed: Variant = SaveManagerScript.read_json_variant(_run_save_path())
	if not parsed is Dictionary:
		_clear_run_save()
		return
	var data: Dictionary = parsed
	var saved_phase := int(data.get("phase", -1))
	var resumable_phases: Array[int] = [int(Phase.CHAPTER_CARD), int(Phase.PREP), int(Phase.BATTLE), int(Phase.CARD_PICK), int(Phase.RELIC_PICK), int(Phase.EVENT_NODE), int(Phase.WORKSHOP)]
	if int(data.get("version", 0)) != RUN_SAVE_VERSION or int(data.get("wave", 0)) < 1 or not resumable_phases.has(saved_phase):
		_clear_run_save()
		return
	resume_available = true
	resume_wave = int(data.get("wave", 1))

func _load_run_save() -> bool:
	if not SaveManagerScript.file_exists(_run_save_path()):
		return false
	var parsed: Variant = SaveManagerScript.read_json_variant(_run_save_path())
	if not parsed is Dictionary:
		_clear_run_save()
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 0)) != RUN_SAVE_VERSION:
		_clear_run_save()
		return false

	# Resume every playable checkpoint overlay, including card/relic picks,
	# events and the workshop. Terminal phases are cleared when reached.
	var saved_phase := int(data.get("phase", int(Phase.PREP)))
	var resumable_phases: Array[int] = [int(Phase.CHAPTER_CARD), int(Phase.PREP), int(Phase.BATTLE), int(Phase.CARD_PICK), int(Phase.RELIC_PICK), int(Phase.EVENT_NODE), int(Phase.WORKSHOP)]
	if not resumable_phases.has(saved_phase):
		_clear_run_save()
		return false
	phase = saved_phase
	wave = maxi(1, int(data.get("wave", 1)))
	hp = int(data.get("hp", MAX_HP))
	hp_display = float(hp)
	mana = int(data.get("mana", 8))
	max_mana_per_wave = int(data.get("max_mana_per_wave", 6))
	stardust = int(data.get("stardust", 40))
	calamity_level = int(data.get("calamity_level", 0))
	unlocked_calamity = maxi(unlocked_calamity, calamity_level)
	relic_rerolled = bool(data.get("relic_rerolled", false))
	run_elapsed_sec = float(data.get("run_elapsed_sec", 0.0))
	run_max_chain_dmg = int(data.get("run_max_chain_dmg", 0))
	selected_pact_id = str(data.get("selected_pact_id", "storm_oath"))
	tutorial_step = int(data.get("tutorial_step", 3))

	hand.clear()
	for item in _load_value(data.get("hand", [])):
		hand.append(str(item))
	hand_lift.clear()
	hand_lift_velocity.clear()
	for item in _load_value(data.get("hand_lift", [])):
		hand_lift.append(float(item))
		hand_lift_velocity.append(0.0)
	draw_pile.clear()
	for item in _load_value(data.get("draw_pile", [])):
		draw_pile.append(str(item))
	discard_pile.clear()
	for item in _load_value(data.get("discard_pile", [])):
		discard_pile.append(str(item))
	card_choices.clear()
	for item in _load_value(data.get("card_choices", [])):
		card_choices.append(str(item))
	pending_card_pick_after_relic = bool(data.get("pending_card_pick_after_relic", false))
	_restore_grid_map(grid_units, data.get("grid_units", []))
	_restore_grid_map(grid_traps, data.get("grid_traps", []))
	enemies.clear()
	for item in _load_value(data.get("enemies", [])):
		if item is Dictionary:
			enemies.append(item)
	spawn_queue.clear()
	for item in _load_value(data.get("spawn_queue", [])):
		if item is Dictionary:
			spawn_queue.append(item)
	wave_timer = float(data.get("wave_timer", 0.0))
	relics.clear()
	for item in _load_value(data.get("relics", [])):
		relics.append(str(item))
	relic_choices.clear()
	for item in _load_value(data.get("relic_choices", [])):
		relic_choices.append(str(item))
	relic_trigger_fx.clear()
	bell_used = bool(data.get("bell_used", false))
	hourglass_used_this_wave = bool(data.get("hourglass_used_this_wave", false))
	chain_count = int(data.get("chain_count", 0))
	chain_decay_timer = float(data.get("chain_decay_timer", 0.0))
	chain_bonus_mult = float(data.get("chain_bonus_mult", 0.5))
	max_chain = int(data.get("max_chain", 0))
	total_kills = int(data.get("total_kills", 0))
	total_fusions = int(data.get("total_fusions", 0))
	damage_by_guard.clear()
	var saved_damage: Variant = _load_value(data.get("damage_by_guard", {}))
	if saved_damage is Dictionary:
		for source_id in saved_damage.keys():
			damage_by_guard[str(source_id)] = float(saved_damage[source_id])
	kills_by_guard.clear()
	var saved_kills: Variant = _load_value(data.get("kills_by_guard", {}))
	if saved_kills is Dictionary:
		for source_id in saved_kills.keys():
			kills_by_guard[str(source_id)] = int(saved_kills[source_id])
	run_codex_unlocks = int(data.get("run_codex_unlocks", 0))
	pending_wave_draw = int(data.get("pending_wave_draw", 0))
	wave_preview_lanes.clear()
	for item in _load_value(data.get("wave_preview_lanes", [])):
		wave_preview_lanes.append(int(item))
	wave_preview_text = str(data.get("wave_preview_text", ""))
	wave_preview_is_boss = bool(data.get("wave_preview_is_boss", false))
	lantern_state = LanternDefenseScript.normalize_loaded_state(_load_value(data.get("lantern_state", {})))
	if data.has("prep_reposition_left"):
		prep_reposition_left = clampi(int(data.get("prep_reposition_left", 0)), 0, 1)
	else:
		prep_reposition_left = 1 if (wave >= 2 and phase == Phase.PREP) else 0
	if data.has("prep_mulligan_left"):
		prep_mulligan_left = clampi(int(data.get("prep_mulligan_left", 0)), 0, 1)
	else:
		prep_mulligan_left = 1 if (wave >= 2 and phase == Phase.PREP) else 0
	_cancel_prep_tactical_mode()
	used_events.clear()
	for item in _load_value(data.get("used_events", [])):
		used_events.append(str(item))
	var loaded_event: Variant = _load_value(data.get("current_event", {}))
	current_event = loaded_event if loaded_event is Dictionary else {}
	workshop_cards.clear()
	for item in _load_value(data.get("workshop_cards", [])):
		workshop_cards.append(str(item))
	workshop_bought.clear()
	var loaded_bought: Variant = _load_value(data.get("workshop_bought", [false, false, false]))
	if loaded_bought is Array:
		for item in loaded_bought:
			workshop_bought.append(bool(item))
	while workshop_bought.size() < 3:
		workshop_bought.append(false)
	workshop_purged = bool(data.get("workshop_purged", false))
	workshop_upgraded = bool(data.get("workshop_upgraded", false))
	workshop_healed = bool(data.get("workshop_healed", false))
	workshop_rerolled = bool(data.get("workshop_rerolled", false))
	chapter_act = str(data.get("chapter_act", ""))
	chapter_title = str(data.get("chapter_title", ""))
	chapter_sub = str(data.get("chapter_sub", ""))
	chapter_quote = str(data.get("chapter_quote", ""))
	chapter_is_boss = bool(data.get("chapter_is_boss", false))
	chapter_char_t = float(data.get("chapter_char_t", 0.0))
	for item in _load_value(data.get("unlocked_notes", [])):
		var note_id := str(item)
		if not unlocked_notes.has(note_id):
			unlocked_notes.append(note_id)
	ending_step = int(data.get("ending_step", 0))

	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	is_swiping_hand = false
	codex_open = false
	inspect_card_id = ""
	inspect_board_cell = Vector2i(-1, -1)
	hand_scroll = 0.0 if hand.is_empty() else clampf(float(hand.size() - 1) * 0.5, 0.0, float(hand.size() - 1))
	hand_target_scroll = hand_scroll
	hand_focus_f = hand_scroll
	hand_focus_idx = clampi(roundi(hand_focus_f), 0, maxi(0, hand.size() - 1))
	hand_anim.clear()
	flip_fx.clear()
	floaters.clear()
	play_fly_fx.clear()
	deck_in_fx.clear()
	if vfx != null:
		vfx.reset(VIEW_W, VIEW_H)
	if grimoire_fx != null:
		grimoire_fx.reset()
	_refresh_wave_preview()
	resume_available = false
	resume_wave = wave
	queue_redraw()
	return true

func _hand_anchor_x(total: int) -> float:
	return VIEW_W * 0.5

func _cover_smooth01(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _hand_cover_segment(ad: float, first: float, second: float, outer: float) -> float:
	if ad <= 1.0:
		return lerpf(first, second, _cover_smooth01(ad))
	return lerpf(second, outer, _cover_smooth01(ad - 1.0))

func _hand_depth_dim(idx: int) -> float:
	var active_i := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if active_i < 0 or idx == active_i:
		return 0.0
	return clampf(absf(float(idx - active_i)) * 0.08, 0.0, 0.22)

# 100% 严守 1:1 等比缩放！彻底废除导致两侧手牌横向挤扁成瘦鸡蛋的 fold_sx 畸变！
func _hand_slot_fold_sx(_idx: int) -> float:
	return 1.0

func _hand_slot_scale(idx: int) -> float:
	var total := maxi(1, hand.size())
	var base_sc := 0.62 if total >= 5 else (0.65 if total == 4 else 0.68)
	if idx == selected_hand_idx:
		return 0.78
	if idx == hover_hand_idx and not is_dragging and not is_swiping_hand:
		return 0.74
	return base_sc

func _hand_slot_target_center(idx: int, total: int) -> Vector2:
	if total <= 0:
		return Vector2(VIEW_W * 0.5, HAND_BASE_Y + HAND_CARD_H * 0.56 + _battle_footer_offset())
	var mid := float(total - 1) * 0.5
	var d := float(idx) - mid
	var step := 106.0 if total >= 5 else (118.0 if total == 4 else 132.0)
	var offset_x := d * step
	# 殿堂级邻牌自动退让弹簧（Neighbor Parting，对标《杀戮尖塔》《炉石》）
	var active_i := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if active_i >= 0 and idx != active_i:
		var side := signf(float(idx - active_i))
		var dist_i := absf(float(idx - active_i))
		var push := 34.0 if dist_i <= 1.1 else (20.0 if dist_i <= 2.1 else 12.0)
		offset_x += side * push
	var lift := hand_lift[idx] if idx < hand_lift.size() else 0.0
	var arch_dip := d * d * 6.0
	if idx == active_i:
		arch_dip = -10.0
	var x := clampf(_hand_anchor_x(total) + offset_x, 82.0, VIEW_W - 82.0)
	var y := HAND_BASE_Y + HAND_CARD_H * 0.56 - lift + arch_dip + _battle_footer_offset()
	return Vector2(x, y)

func _hand_slot_fan_rot(idx: int, total: int) -> float:
	if total <= 1:
		return 0.0
	var active_i := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if idx == active_i:
		return 0.0
	var mid := float(total - 1) * 0.5
	return (float(idx) - mid) * 0.068

func _spring_scalar(current: float, velocity: float, target: float, stiffness: float, damping: float, delta: float) -> Vector2:
	# Clamp frame delta and substep semi-implicit Euler so a hitch frame cannot
	# destabilize the hand springs into negative or exploding card scales.
	var rem := clampf(delta, 0.0, 0.05)
	while rem > 0.0001:
		var dt := minf(rem, 1.0 / 120.0)
		var accel := (target - current) * stiffness - velocity * damping
		velocity += accel * dt
		current += velocity * dt
		rem -= dt
	return Vector2(current, velocity)

func _spring_vector(current: Vector2, velocity: Vector2, target: Vector2, stiffness: float, damping: float, delta: float) -> Array[Vector2]:
	var rem := clampf(delta, 0.0, 0.05)
	while rem > 0.0001:
		var dt := minf(rem, 1.0 / 120.0)
		var accel := (target - current) * stiffness - velocity * damping
		velocity += accel * dt
		current += velocity * dt
		rem -= dt
	return [current, velocity]

func _enqueue_hand_deal(idx: int, from_pos: Vector2, delay: float, dur: float = 0.36, batch_id: int = 0, is_batch_last: bool = true) -> void:
	while hand_anim.size() <= idx:
		hand_anim.append({})
	_deal_seq += 1
	var target_c := _hand_slot_target_center(idx, maxi(hand.size(), idx + 1))
	var target_rot := _hand_slot_fan_rot(idx, maxi(hand.size(), idx + 1))
	var target_sc := _hand_slot_scale(idx)
	hand_anim[idx] = {
		"pos": target_c if reduced_motion else from_pos,
		"pos_velocity": Vector2.ZERO,
		"from_pos": from_pos,
		"rot": target_rot if reduced_motion else CardDealMotion.START_ROT_RAD,
		"rot_velocity": 0.0,
		"scale": target_sc if reduced_motion else 0.42,
		"scale_velocity": 0.0,
		"fold_sx": 1.0,
		"fold_velocity": 0.0,
		"deal_delay": 0.0 if reduced_motion else delay,
		"deal_t": 0.0,
		"deal_dur": CardDealMotion.REDUCED_FADE_SEC if reduced_motion else dur,
		"yaw_deg": 180.0 if reduced_motion else 0.0,
		"flip_t": 1.0 if reduced_motion else 0.0,
		"deal_alpha": 0.0 if reduced_motion else 1.0,
		"shadow_lift": 0.0,
		"ring_alpha": 0.0,
		"ring_u": 1.0,
		"sheen_t": 0.0,
		"sheen_fired": reduced_motion,
		"sound_played": false,
		"brush_played": reduced_motion,
		"settle_haptic_done": reduced_motion,
		"batch_id": batch_id,
		"is_batch_last": is_batch_last,
		"corner_trail": [],
		"seq": _deal_seq,
	}

func _is_curtain_blocking() -> bool:
	if transition_director == null:
		return false
	if transition_director.has_method("is_curtain_opaque"):
		return bool(transition_director.is_curtain_opaque())
	if transition_director.has_method("is_busy"):
		return bool(transition_director.is_busy())
	return false

func _is_hand_card_settled(idx: int) -> bool:
	if idx < 0 or idx >= hand.size():
		return false
	if idx >= hand_anim.size():
		return true
	var a: Dictionary = hand_anim[idx]
	var dur := float(a.get("deal_dur", 0.36))
	return float(a.get("deal_delay", 0.0)) <= 0.0 and float(a.get("deal_t", dur)) >= dur

func _snap_all_hand_deals_to_rest() -> void:
	var n := hand.size()
	for i in range(mini(n, hand_anim.size())):
		if not _is_hand_card_settled(i):
			CardDealMotion.snap_card_to_rest(
				hand_anim[i],
				_hand_slot_target_center(i, n),
				_hand_slot_fan_rot(i, n),
				_hand_slot_scale(i),
				_hand_slot_fold_sx(i)
			)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		# 切后台 / 失焦统一撤销未提交预览并静态补齐飞行中手牌（不重抽、不改顺序、不补放声音）
		drag_hand_idx = -1
		is_dragging = false
		is_swiping_hand = false
		drag_cancel_active = false
		drag_velocity = Vector2.ZERO
		swipe_detonate_active = false
		inspect_press_idx = -1
		inspect_press_t = 0.0
		_btn_press_id = ""
		_btn_press_active = false
		_btn_press_t = 0.0
		_cancel_prep_tactical_mode()
		# 07/01/03/08 切后台容错：撤销未提交按压比较，静默补齐入场静态终态（不重抽、不改存档、不补声音）
		_pact_hold_idx = -1
		_pact_hold_t = 0.0
		_pact_candidate_idx = -1
		_pact_candidate_t = 0.0
		if phase == Phase.TITLE and title_intro_t < TITLE_INTRO_SECONDS:
			title_intro_t = TITLE_INTRO_SECONDS
			_title_fibers.clear()
		elif phase == Phase.WORLD_HUB and hub_enter_t < 1.04:
			hub_enter_t = 1.04
		elif phase == Phase.PROLOGUE:
			var p_dur := 0.12 if reduced_motion else (0.22 if _prologue_replay_short else 0.88)
			_prologue_intro_t = maxf(_prologue_intro_t, p_dur)
			_prologue_top_trail.clear()
			for pi in range(3):
				if prologue_cards_flipped[pi]:
					prologue_card_flip_t[pi] = 1.0
		elif phase == Phase.PACT_PICK:
			_pact_flip_t = maxf(_pact_flip_t, 0.12 if reduced_motion else 0.58)
			pact_enter_t = 1.0
			_pact_brush_fired = [true, true, true]
		elif phase == Phase.BOSS_WAGER:
			_wager_enter_t = maxf(_wager_enter_t, 0.60)
			_wager_chip_t = 1.0
			_wager_chip_pos = _wager_chip_anchor(boss_wager_tier)
			_wager_sparks.clear()
		elif phase == Phase.CARD_PICK:
			for ci in range(card_pick_anim.size()):
				var ca: Dictionary = card_pick_anim[ci]
				ca["delay"] = 0.0
				ca["t"] = float(ca.get("dur", 0.48))
				ca["flip_t"] = 1.0
				ca["yaw_deg"] = 180.0
				ca["sheen_t"] = 0.0
				ca["sheen_fired"] = true
				ca["sound_played"] = true
				ca["brush_played"] = true
		elif phase == Phase.EVENT_NODE:
			_event_hold_idx = -1
			_event_hold_t = 0.0
			if _event_confirm_id == "":
				_event_scale_target = 0.0
		elif phase == Phase.WORKSHOP:
			_ws_hold_action = ""
			_ws_reroll_t = 1.0
			_ws_hp_display = float(hp)
		elif phase == Phase.ARCHIVE:
			archive_touch_active = false
			archive_touch_swiped = false
			archive_drag_progress = 0.0
			archive_scroll_page = float(archive_page)
			_archive_snap_active = false
			_archive_snap_t = 1.0
			_archive_tab_slide_t = 1.0
			_archive_row_reveal_t = 1.0
			_archive_pull_active = false
			_archive_pull_t = 0.0
		elif phase == Phase.VICTORY:
			_victory_stamp_t = 0.94
			_victory_stamp_sound_done = true
			_victory_fibers.clear()
		elif phase == Phase.DEFEAT:
			_defeat_t = 0.80
			_defeat_paper_sound_done = true
			_defeat_debris.clear()
			_defeat_ash.clear()
			_defeat_ignore_release = false
		elif phase == Phase.CHAPTER_CARD:
			chapter_cutin_t = maxf(chapter_cutin_t, 2.04)
			_chapter_fibers.clear()
		elif phase == Phase.RELIC_PICK:
			_relic_enter_t = 0.50
			_relic_hold_idx = -1
			_relic_hold_t = 0.0
		elif phase == Phase.TRUE_ENDING:
			_ending_press_down = false
			if ending_step >= 1:
				_ending_mask_cracked = true
				_ending_crack_t = 0.98
				_ending_shards.clear()
		elif phase == Phase.CHRONICLE:
			_chronicle_archive_fx_t = 0.90
			_mark_chronicle_notes_archived()
		elif phase == Phase.RACE_MODE and race_mode != null and race_mode.has_method("on_focus_lost"):
			race_mode.on_focus_lost()
		elif phase == Phase.VERA_STORY and vera_view != null:
			vera_view.cancel_pointer()
			vera_view.snap_animations()
		elif phase == Phase.ADVENTURE_DECK_EDITOR and adventure_deck_editor != null:
			adventure_deck_editor.cancel_pointer()
		elif phase == Phase.ASH_BRIDGE and ash_bridge_view != null:
			ash_bridge_view.cancel_pointer()
		elif _is_vera_gate_battle():
			if vera_view != null and vera_view.is_proofread_modal_open():
				vera_view.close_proofread_modal()
			if phase == Phase.PREP and _vera_end_modal.is_empty():
				_save_vera_active_battle_checkpoint()
		elif _is_ash_bridge_battle():
			if phase == Phase.PREP and _vera_end_modal.is_empty():
				_save_ash_bridge_checkpoint()
		if hub_vault_open:
			_vault_open_t = 0.44
			_vault_ready = true
			_vault_theme_hold_idx = -1
			_vault_theme_blend_t = 1.0
			_vault_theme_cur_tint = _vault_target_tint(hub_theme_idx)
			_vault_gift_sparks.clear()
		_recipe_inspect_active = false
		_recipe_inspect_row = -1
		if _vault_closing:
			_vault_closing = false
			hub_vault_open = false
		if grimoire_fx != null:
			grimoire_fx.clear_drag_trail()
		_snap_all_hand_deals_to_rest()
		if sfx != null:
			sfx.cancel_bronze_seal_audio()

func _btn_press_begin(btn_id: String, rect: Rect2) -> void:
	_btn_press_id = btn_id
	_btn_press_rect = rect
	_btn_press_active = true
	_btn_press_t = 0.0
	if _btn_release_id == btn_id:
		_btn_release_id = ""
		_btn_release_t = 1.0

func _btn_press_update_pointer(pos: Vector2) -> void:
	if _btn_press_id == "":
		return
	var still_in := _btn_press_rect.grow(BTN_PRESS_SLIDE_CANCEL_PX).has_point(pos)
	if still_in != _btn_press_active:
		if not still_in:
			# 移出原命中区 12 px 立即撤销压痕并回弹
			_btn_release_id = _btn_press_id
			_btn_release_from = _button_press_scale(_btn_press_id)
			_btn_release_t = 0.0
			_btn_press_t = 0.0
		_btn_press_active = still_in

func _btn_press_finish(pos: Vector2) -> String:
	if _btn_press_id == "":
		return ""
	var bid := _btn_press_id
	var hit := _btn_press_active and _btn_press_rect.has_point(pos)
	var cur_scale := _button_press_scale(bid)
	_btn_press_id = ""
	_btn_press_active = false
	_btn_press_t = 0.0
	if cur_scale < 0.999:
		_btn_release_id = bid
		_btn_release_from = cur_scale
		_btn_release_t = 0.0
	return bid if hit else ""

func _update_button_press_motion(real_delta: float) -> void:
	if _btn_press_id != "" and _btn_press_active:
		_btn_press_t = minf(1.0, _btn_press_t + real_delta / BTN_PRESS_DOWN_SEC)
	if _btn_release_id != "" and _btn_release_t < 1.0:
		_btn_release_t = minf(1.0, _btn_release_t + real_delta / BTN_PRESS_UP_SEC)
		if _btn_release_t >= 1.0:
			_btn_release_id = ""

func _button_press_scale(btn_id: String) -> float:
	if reduced_motion:
		return 1.0
	if _btn_press_id == btn_id and _btn_press_active:
		return lerpf(1.0, BTN_PRESS_MIN_SCALE, CardDealMotion.ease_quad_out(_btn_press_t))
	if _btn_release_id == btn_id and _btn_release_t < 1.0:
		return lerpf(_btn_release_from, 1.0, CardDealMotion.ease_cubic_out(_btn_release_t))
	return 1.0

func _button_text_scale(btn_id: String) -> float:
	var s := _button_press_scale(btn_id)
	return lerpf(1.0, 0.99, clampf((1.0 - s) / maxf(0.001, 1.0 - BTN_PRESS_MIN_SCALE), 0.0, 1.0))

func _trigger_reject_feedback(anchor_pos: Vector2, half_w: float, reason: String) -> void:
	_reject_fx_anchor = anchor_pos
	_reject_fx_half_w = clampf(half_w, 44.0, 136.0)
	_reject_fx_text = reason
	_reject_fx_elapsed = 0.0
	if sfx != null:
		sfx.play_deny()

func _clear_reject_feedback() -> void:
	_reject_fx_elapsed = REJECT_FX_DUR + 1.0
	_reject_fx_text = ""

func _sync_hand_lift(delta: float) -> void:
	var max_idx := float(maxi(0, hand.size() - 1))
	hand_target_scroll = clampf(hand_target_scroll, 0.0, max_idx)
	if not is_swiping_hand:
		hand_scroll = lerpf(hand_scroll, hand_target_scroll, minf(1.0, delta * 14.0))
	else:
		hand_scroll = clampf(hand_scroll, 0.0, max_idx)
	# The rendered focus follows both a swipe accumulator and a tap/keyboard snap.
	# Keeping this as a float gives the cover-flow rail a short, damped glide.
	hand_focus_f = lerpf(hand_focus_f, hand_scroll, minf(1.0, delta * 18.0))
	hand_focus_f = clampf(hand_focus_f, 0.0, max_idx)
	hand_focus_idx = clampi(roundi(hand_focus_f), 0, maxi(0, hand.size() - 1))
	while hand_lift.size() < hand.size():
		hand_lift.append(0.0)
	while hand_lift_velocity.size() < hand.size():
		hand_lift_velocity.append(0.0)
	while hand_lift.size() > hand.size():
		hand_lift.pop_back()
	while hand_lift_velocity.size() > hand.size():
		hand_lift_velocity.pop_back()
	for i in range(hand.size()):
		var target := 0.0
		if i == selected_hand_idx:
			target = 32.0
		elif i == hover_hand_idx and not is_dragging and not is_swiping_hand:
			target = 24.0
		var spring := _spring_scalar(hand_lift[i], hand_lift_velocity[i], target, HAND_SPRING_STIFFNESS, HAND_SPRING_DAMPING, delta)
		hand_lift[i] = spring.x
		hand_lift_velocity[i] = spring.y

func _sync_hand_anim(delta: float) -> void:
	var n := hand.size()
	while hand_anim.size() < n:
		var k := hand_anim.size()
		var tc := _hand_slot_target_center(k, n)
		hand_anim.append({
			"pos": tc, "from_pos": tc, "rot": _hand_slot_fan_rot(k, n), "scale": _hand_slot_scale(k),
			"pos_velocity": Vector2.ZERO, "rot_velocity": 0.0, "scale_velocity": 0.0, "fold_velocity": 0.0,
			"fold_sx": _hand_slot_fold_sx(k),
			"deal_delay": 0.0, "deal_t": 0.36, "deal_dur": 0.36, "yaw_deg": 180.0, "flip_t": 1.0,
			"deal_alpha": 1.0, "shadow_lift": 0.0, "ring_alpha": 0.0, "ring_u": 1.0,
			"sheen_t": 0.0, "sheen_fired": true, "sound_played": true, "brush_played": true,
			"settle_haptic_done": true, "batch_id": 0, "is_batch_last": false, "corner_trail": [], "seq": 0,
		})
	while hand_anim.size() > n:
		hand_anim.pop_back()

	var table_visible := (phase == Phase.PREP or phase == Phase.BATTLE) and not _is_curtain_blocking()
	for i in range(n):
		var a: Dictionary = hand_anim[i]
		var target_c := _hand_slot_target_center(i, n)
		var target_rot := _hand_slot_fan_rot(i, n)
		var target_sc := _hand_slot_scale(i)
		var target_fsx := _hand_slot_fold_sx(i)
		if is_dragging and i == drag_hand_idx:
			target_c = drag_pos
			target_rot = clampf(-drag_velocity.x * 0.0018, -HAND_MAX_DRAG_TILT, HAND_MAX_DRAG_TILT)
			target_sc = 0.78 if drag_cancel_active else 1.04
			target_fsx = 1.0
		var delay := float(a.get("deal_delay", 0.0))
		if delay > 0.0:
			# 仅在进入牌桌且幕布退去后才起算发牌，禁止在幕布下提前播完
			if table_visible:
				delay = maxf(0.0, delay - delta)
				a["deal_delay"] = delay
			continue
		var dur := float(a.get("deal_dur", 0.36))
		var dt := float(a.get("deal_t", dur))
		if dt < dur:
			if not table_visible:
				continue
			if not bool(a.get("sound_played", true)):
				a["sound_played"] = true
				draw_btn_pulse = 1.0
				var fp: Vector2 = a.get("from_pos", _battle_button(BTN_DRAW).get_center())
				if vfx != null and not reduced_motion:
					vfx.add_sparks(fp, CardData.COL_GOLD_FX, 5, 45.0, 125.0, 0.22)
					vfx.add_ring(fp, 8.0, 36.0, CardData.COL_GOLD_BRIGHT, 0.22, 2.2)
				if sfx != null:
					sfx.play_card_deal(int(a.get("seq", 0)) % 6)
			dt = minf(dur, dt + delta)
			a["deal_t"] = dt
			var from_p: Vector2 = a.get("from_pos", _battle_button(BTN_DRAW).get_center())
			var pose := CardDealMotion.eval_hand_deal_pose(from_p, target_c, target_rot, target_sc, dt, dur, reduced_motion)
			a["pos"] = pose["pos"]
			a["rot"] = float(pose["z_rot"])
			a["yaw_deg"] = float(pose["yaw_deg"])
			a["flip_t"] = float(pose["flip_t"])
			a["scale"] = float(pose["scale"])
			a["deal_alpha"] = float(pose["alpha"])
			a["shadow_lift"] = float(pose["shadow_lift"])
			a["ring_alpha"] = float(pose["ring_alpha"])
			a["ring_u"] = float(pose["ring_u"])
			a["fold_sx"] = target_fsx
			if not reduced_motion:
				var corner_p := CardDealMotion.card_trail_corner(a["pos"], float(a["rot"]), float(a["yaw_deg"]), float(a["scale"]), Vector2(HAND_CARD_W, HAND_CARD_H))
				CardDealMotion.push_corner_trail(a, corner_p, delta, true)
				if float(a["yaw_deg"]) >= 90.0 and not bool(a.get("brush_played", false)):
					a["brush_played"] = true
					a["sheen_fired"] = true
					a["sheen_t"] = 1.0
					if sfx != null:
						sfx.play_card_flip_brush(int(a.get("seq", 0)))
					if grimoire_fx != null:
						grimoire_fx.emit_card_dust(a["pos"], CardData.COL_GOLD_BRIGHT, 5, 42.0, 120.0, 0.36)
			else:
				a["corner_trail"] = []
			if dt >= dur and bool(a.get("is_batch_last", false)) and not bool(a.get("settle_haptic_done", false)):
				a["settle_haptic_done"] = true
				if sfx != null:
					sfx.play_deal_settle_haptic()
		else:
			var p_spring := _spring_vector(a.get("pos", target_c), a.get("pos_velocity", Vector2.ZERO), target_c, HAND_SPRING_STIFFNESS, HAND_SPRING_DAMPING, delta)
			a["pos"] = p_spring[0]
			a["pos_velocity"] = p_spring[1]
			var r_spring := _spring_scalar(float(a.get("rot", target_rot)), float(a.get("rot_velocity", 0.0)), target_rot, HAND_ROT_SPRING_STIFFNESS, HAND_ROT_SPRING_DAMPING, delta)
			a["rot"] = r_spring.x
			a["rot_velocity"] = r_spring.y
			var s_spring := _spring_scalar(float(a.get("scale", target_sc)), float(a.get("scale_velocity", 0.0)), target_sc, HAND_SPRING_STIFFNESS, HAND_SPRING_DAMPING, delta)
			a["scale"] = clampf(s_spring.x, 0.1, 1.8)
			a["scale_velocity"] = s_spring.y
			var f_spring := _spring_scalar(float(a.get("fold_sx", target_fsx)), float(a.get("fold_velocity", 0.0)), target_fsx, HAND_SPRING_STIFFNESS, HAND_SPRING_DAMPING, delta)
			a["fold_sx"] = f_spring.x
			a["fold_velocity"] = f_spring.y
			a["yaw_deg"] = 180.0
			a["flip_t"] = 1.0
			a["deal_alpha"] = 1.0
			a["shadow_lift"] = 0.0
			a["ring_alpha"] = 0.0
			CardDealMotion.push_corner_trail(a, Vector2.ZERO, delta, false)
		a["sheen_t"] = maxf(0.0, float(a.get("sheen_t", 0.0)) - delta * 2.1)

func _process(delta: float) -> void:
	# 双时钟分离：UI 交互/按压/长按/转场/发牌/鉴赏走真实时间 real_delta（补偿 Engine.time_scale，且不受 2x 倍速压缩）；
	# 战斗推进、敌人移动与 chain_decay_timer 等继续走模拟时间 sim_delta。
	var real_delta := clampf(delta / maxf(Engine.time_scale, 0.01), 0.0, 0.05)
	global_time += real_delta
	safe_area_poll_timer += real_delta
	if safe_area_poll_timer >= 1.0:
		safe_area_poll_timer = 0.0
		_update_display_safe_area()
	# The bell clutch uses real-time compensation because Engine.time_scale also
	# scales this callback. This keeps the 0.45 s recovery stable on mobile.
	if bell_slowmo_elapsed < BELL_SLOWMO_SECONDS:
		bell_slowmo_elapsed = minf(BELL_SLOWMO_SECONDS, bell_slowmo_elapsed + real_delta)
		var bell_u := clampf(bell_slowmo_elapsed / BELL_SLOWMO_SECONDS, 0.0, 1.0)
		var bell_eased := bell_u * bell_u * (3.0 - 2.0 * bell_u)
		Engine.time_scale = lerpf(0.25, 1.0, bell_eased)
		if bell_slowmo_elapsed >= BELL_SLOWMO_SECONDS:
			Engine.time_scale = 1.0
	if _atmosphere_mat != null:
		_atmosphere_mat.set_shader_parameter("time_sec", global_time)
		var mood := 2.0 if wave >= 8 else (1.0 if wave >= 4 else 0.0)
		if phase != Phase.PREP and phase != Phase.BATTLE:
			mood = 0.25
		_atmosphere_mat.set_shader_parameter("wave_mood", mood)
	if _hub_portrait_sprite != null:
		# 缄默密室立绘改由 _draw_world_hub_overlay() 直接按正确图层顺序绘制，避免 z_index=8 遮挡两侧拼贴卡与耳语条
		_hub_portrait_sprite.visible = false
	if _end_mvp_portrait_sprite != null and (phase != Phase.VICTORY and phase != Phase.DEFEAT):
		_end_mvp_portrait_sprite.visible = false
	if _end_fg_layer != null and (phase != Phase.VICTORY and phase != Phase.DEFEAT or menu_open):
		_end_fg_layer.visible = false
	if _card_pick_frame_overlay != null:
		var show_pick_frame := (phase == Phase.CARD_PICK and not menu_open and inspect_card_id == "")
		if show_pick_frame and _card_pick_frame_overlay.texture == null:
			_card_pick_frame_overlay.texture = TarotRenderer.get_tex("res://assets/ui/ui_zine_corner_frame_overlay.png")
		_card_pick_frame_overlay.visible = show_pick_frame
	_sync_boss_wager_slips()
	if (phase == Phase.PREP or phase == Phase.BATTLE) and not _is_adventure_battle():
		run_elapsed_sec += real_delta
		run_save_timer += real_delta
		if run_save_timer >= 2.5:
			run_save_timer = 0.0
			_save_run_checkpoint()
	else:
		run_save_timer = 0.0
	if vera_view != null:
		vera_view.visible = (phase == Phase.VERA_STORY and not menu_open)
		if vera_view.visible:
			_layout_adventure(vera_view)
	if ash_bridge_view != null:
		ash_bridge_view.visible = (phase == Phase.ASH_BRIDGE and not menu_open)
		if ash_bridge_view.visible:
			_layout_adventure(ash_bridge_view)
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = (phase == Phase.ADVENTURE_DECK_EDITOR and not menu_open and inspect_card_id == "")
		if adventure_deck_editor.visible:
			_layout_adventure(adventure_deck_editor)
	if _vera_restart_overlay != null:
		_vera_restart_overlay.visible = (phase == Phase.VERA_STORY and _vera_confirm_restart_modal and not menu_open)
		if _vera_restart_overlay.visible:
			_vera_restart_overlay.queue_redraw()
	_update_button_press_motion(real_delta)
	_sync_hand_lift(real_delta)
	_sync_hand_anim(real_delta)
	_update_inspector_motion(real_delta)
	if vfx != null:
		vfx.reduced_motion = reduced_motion
	if grimoire_fx != null:
		grimoire_fx.reduced_motion = reduced_motion
		grimoire_fx.dust_budget = 64 if (phase == Phase.PREP or phase == Phase.BATTLE) else 24
		grimoire_fx.update(real_delta)
	if _reject_fx_elapsed < REJECT_FX_DUR + 0.5:
		_reject_fx_elapsed += real_delta
	if _mana_icon_flash_t > 0.0:
		_mana_icon_flash_t = maxf(0.0, _mana_icon_flash_t - real_delta * 3.2)
	for pfi in range(_perfect_return_fx.size() - 1, -1, -1):
		var pf: Dictionary = _perfect_return_fx[pfi]
		pf["t"] = float(pf["t"]) + real_delta
		if float(pf["t"]) >= float(pf["dur"]):
			_mana_icon_flash_t = 1.0
			_perfect_return_fx.remove_at(pfi)
	if _glow_layer != null:
		var glow_active := (phase == Phase.PREP or phase == Phase.BATTLE)
		if glow_active or _glow_active_last:
			_glow_layer.queue_redraw()
		_glow_active_last = glow_active
	if phase == Phase.PREP or phase == Phase.BATTLE:
		if hp_display < float(hp):
			hp_display = float(hp)
		elif hp_display > float(hp):
			hp_display = maxf(float(hp), lerpf(hp_display, float(hp), minf(1.0, delta * 3.8)) - delta * 60.0)
		_combat_art.queue_redraw()
		_combat_ink.queue_redraw()
	if _vault_theme_cur_tint.a <= 0.01:
		_vault_theme_cur_tint = _vault_target_tint(hub_theme_idx)
	if phase == Phase.RACE_MODE and race_mode != null:
		race_mode.reduced_motion = reduced_motion
		race_mode.update(real_delta, sfx)
		if not race_mode.pending_record.is_empty():
			var rec: Dictionary = race_mode.pending_record
			race_mode.pending_record = {}
			race_matches += 1
			if int(rec.get("rank", 4)) == 1:
				race_wins += 1
			var rec_t := float(rec.get("total_time", 0.0))
			if rec_t > 0.0 and (race_best_time <= 0.0 or rec_t < race_best_time):
				race_best_time = rec_t
			race_mode.career_stats = {"matches": race_matches, "wins": race_wins, "best_time": race_best_time}
			if not suppress_run_save:
				_save_meta_save()
	var page_visible := not _is_curtain_blocking()
	if phase == Phase.TITLE:
		if page_visible and title_intro_t < TITLE_INTRO_SECONDS:
			var step_t := TITLE_INTRO_SECONDS if reduced_motion else (title_intro_t + real_delta)
			title_intro_t = minf(TITLE_INTRO_SECONDS, step_t)
			if not reduced_motion and not _title_fiber_fired and title_intro_t >= 0.78:
				_title_fiber_fired = true
				for _fi in range(4):
					var ang := rng.randf_range(-0.65, 0.45)
					_title_fibers.append({
						"pos": Vector2(522.0 + rng.randf_range(-6.0, 6.0), 362.0 + rng.randf_range(-4.0, 4.0)),
						"vel": Vector2(cos(ang), sin(ang)) * rng.randf_range(42.0, 84.0),
						"len": rng.randf_range(4.0, 8.0),
						"rot": ang,
						"vrot": rng.randf_range(-4.0, 4.0),
						"t": rng.randf_range(0.18, 0.30),
						"max_t": 0.30,
					})
		for tfi in range(_title_fibers.size() - 1, -1, -1):
			var tf: Dictionary = _title_fibers[tfi]
			tf["t"] = float(tf["t"]) - real_delta
			if float(tf["t"]) <= 0.0:
				_title_fibers.remove_at(tfi)
				continue
			var tv: Vector2 = tf["vel"]
			tv.y += 260.0 * real_delta
			tf["vel"] = tv
			tf["pos"] = Vector2(tf["pos"]) + tv * real_delta
			tf["rot"] = float(tf["rot"]) + float(tf["vrot"]) * real_delta
	if codex_open:
		codex_open_t = minf(1.0, codex_open_t + real_delta * 3.6)
	else:
		codex_open_t = maxf(0.0, codex_open_t - real_delta * 5.2)
	if archive_reveal_t < 1.0:
		archive_reveal_t = minf(1.0, archive_reveal_t + real_delta * 4.5)
	if phase == Phase.CHRONICLE:
		if page_visible and _chronicle_archive_fx_t < 0.90:
			_chronicle_archive_fx_t = 0.90 if reduced_motion else minf(0.90, _chronicle_archive_fx_t + real_delta)
			if _chronicle_archive_fx_t >= 0.90:
				_mark_chronicle_notes_archived()
	if phase == Phase.VICTORY:
		if page_visible and _victory_stamp_t < 0.94:
			var next_vt := 0.94 if reduced_motion else minf(0.94, _victory_stamp_t + real_delta)
			var prev_vt := _victory_stamp_t
			_victory_stamp_t = next_vt
			# 660 ms 接触帧触发红印落章声与纸纤维飞散（仅一次）
			if not reduced_motion and not _victory_stamp_sound_done and prev_vt < 0.66 and next_vt >= 0.66:
				_victory_stamp_sound_done = true
				if sfx != null:
					sfx.play_bronze_seal_stamp(2)
				var stamp_c := Vector2(END_PANEL_RECT.end.x - 66.0, END_PANEL_RECT.position.y + 240.0)
				_victory_fibers.clear()
				for fi in range(6):
					var fang := -0.8 + float(fi) * 1.05 + rng.randf_range(-0.2, 0.2)
					_victory_fibers.append({
						"pos": stamp_c + Vector2(cos(fang), sin(fang)) * 34.0,
						"vel": Vector2(cos(fang), sin(fang)) * rng.randf_range(52.0, 108.0),
						"len": rng.randf_range(5.0, 9.0),
						"rot": fang,
						"vrot": rng.randf_range(-4.5, 4.5),
						"t": rng.randf_range(0.18, 0.28),
						"max_t": 0.28,
					})
		for vfi in range(_victory_fibers.size() - 1, -1, -1):
			var vf: Dictionary = _victory_fibers[vfi]
			vf["t"] = float(vf["t"]) - real_delta
			if float(vf["t"]) <= 0.0:
				_victory_fibers.remove_at(vfi)
				continue
			var vv: Vector2 = vf["vel"]
			vv.y += 220.0 * real_delta
			vf["vel"] = vv
			vf["pos"] = Vector2(vf["pos"]) + vv * real_delta
			vf["rot"] = float(vf["rot"]) + float(vf["vrot"]) * real_delta
	if phase == Phase.ARCHIVE:
		if _archive_tab_slide_t < 1.0:
			_archive_tab_slide_t = 1.0 if reduced_motion else minf(1.0, _archive_tab_slide_t + real_delta / 0.12)
		if _archive_row_reveal_t < 1.0:
			_archive_row_reveal_t = 1.0 if reduced_motion else minf(1.0, _archive_row_reveal_t + real_delta / 0.24)
		if _archive_pull_active:
			_archive_pull_t = minf(0.31, _archive_pull_t + real_delta)
			if _archive_pull_t >= 0.31:
				var pull_cid := _archive_pull_card_id
				var pull_s3 := _archive_pull_star3
				_archive_pull_active = false
				_archive_pull_t = 0.0
				_archive_pull_local_i = -1
				if pull_cid != "":
					_open_card_inspector(pull_cid, false)
					if pull_s3:
						inspect_preview_star = 3
		if not archive_touch_active:
			if _archive_snap_active:
				# 低于 52 px 松手：140 ms 平滑回正
				_archive_snap_t = 1.0 if reduced_motion else minf(1.0, _archive_snap_t + real_delta / 0.14)
				var snap_e := 1.0 - pow(1.0 - _archive_snap_t, 3.0)
				archive_scroll_page = lerpf(_archive_snap_from, float(archive_page), snap_e)
				if _archive_snap_t >= 1.0:
					archive_scroll_page = float(archive_page)
					_archive_snap_active = false
			else:
				var diff_p := float(archive_page) - archive_scroll_page
				if absf(diff_p) > 0.002:
					archive_scroll_page = lerpf(archive_scroll_page, float(archive_page), 1.0 - exp(-15.0 * real_delta))
				else:
					archive_scroll_page = float(archive_page)
	if phase == Phase.PACT_PICK:
		var pact_dur := 0.12 if reduced_motion else 0.58
		if page_visible and _pact_flip_t < pact_dur:
			_pact_flip_t = minf(pact_dur, _pact_flip_t + real_delta)
			pact_enter_t = clampf(_pact_flip_t / maxf(0.01, pact_dur), 0.0, 1.0)
			if not reduced_motion:
				var p_ms := _pact_flip_t * 1000.0
				var flip_mids := [292.0, 247.0, 337.0]
				for pi in range(3):
					if not _pact_brush_fired[pi] and p_ms >= flip_mids[pi]:
						_pact_brush_fired[pi] = true
						if sfx != null:
							sfx.play_card_flip_brush(pi)
		else:
			pact_enter_t = 1.0
		if _pact_hold_idx >= 0:
			_pact_hold_t += real_delta
		if _pact_candidate_idx >= 0 and _pact_candidate_idx != _pact_hold_idx:
			_pact_candidate_t += real_delta
			# 按住横移到另一牌稳定 80 ms 后才转焦
			if _pact_candidate_t >= 0.080:
				_pact_hold_idx = _pact_candidate_idx
				_pact_hold_t = 0.0
				hover_pick_idx = _pact_hold_idx
				if sfx != null:
					sfx.play_card_tick(_pact_hold_idx)
	if phase == Phase.WORLD_HUB:
		if page_visible and not reduced_motion:
			_hub_anim_t += real_delta
		if page_visible and hub_enter_t < 1.2:
			hub_enter_t = minf(1.2, hub_enter_t + (1.2 if reduced_motion else real_delta))
		var modal_blocking := menu_open or inspect_card_id != "" or hub_vault_open or hub_intro_open
		if page_visible and not modal_blocking and hub_enter_t >= 1.04:
			_hub_idle_t += real_delta
		if _hub_seat_twist_t > 0.0:
			_hub_seat_twist_t = maxf(0.0, _hub_seat_twist_t - real_delta)
		if _hub_guard_react_t > 0.0:
			_hub_guard_react_t = maxf(0.0, _hub_guard_react_t - real_delta)
		if _hub_guard_punch_t > 0.0:
			_hub_guard_punch_t = maxf(0.0, _hub_guard_punch_t - real_delta)
		if _hub_guard_flash_t > 0.0:
			_hub_guard_flash_t = maxf(0.0, _hub_guard_flash_t - real_delta)
		var guard_target_u := 1.0 if ((not hub_show_dealer) and _hub_guard_react_t > 0.0) else 0.0
		var guard_blend_speed := 10.5 if guard_target_u > _hub_guard_blend_u else 3.8
		_hub_guard_blend_u = guard_target_u if reduced_motion else move_toward(_hub_guard_blend_u, guard_target_u, real_delta * guard_blend_speed)
		var press_lerp_k := 1.0 if reduced_motion else (1.0 - exp(-real_delta / 0.042))
		_hub_dossier_press_u = lerpf(_hub_dossier_press_u, 1.0 if (_btn_press_id == "hub_dossier" and _btn_press_active) else 0.0, press_lerp_k)
		_hub_polaroid_press_u = lerpf(_hub_polaroid_press_u, 1.0 if (_btn_press_id == "hub_swap" and _btn_press_active) else 0.0, press_lerp_k)
		_hub_cta_press_u = lerpf(_hub_cta_press_u, 1.0 if (_btn_press_id == "hub_table" and _btn_press_active) else 0.0, press_lerp_k)
		# 15 缄默密藏：推开 0–440 ms（220 ms 靠稳才接受面板新手势）/ 反向收起 160 ms / 换景 180 ms 混色交叉淡化
		if hub_vault_open and not _vault_closing:
			_vault_open_t = 0.44 if reduced_motion else minf(0.44, _vault_open_t + real_delta)
			if _vault_open_t >= (0.01 if reduced_motion else 0.22):
				_vault_ready = true
		elif _vault_closing:
			_vault_close_t = 0.16 if reduced_motion else minf(0.16, _vault_close_t + real_delta)
			if _vault_close_t >= (0.05 if reduced_motion else 0.16):
				_vault_closing = false
				hub_vault_open = false
				_vault_ready = false
				_vault_close_guard_ms = Time.get_ticks_msec() + 140
		if _vault_theme_blend_t < 1.0:
			_vault_theme_blend_t = 1.0 if reduced_motion else minf(1.0, _vault_theme_blend_t + real_delta / 0.18)
			var te := CardDealMotion.ease_cubic_out(_vault_theme_blend_t)
			_vault_theme_cur_tint = _vault_theme_from_tint.lerp(_vault_target_tint(hub_theme_idx), te)
		for gsi in range(_vault_gift_sparks.size() - 1, -1, -1):
			var gs: Dictionary = _vault_gift_sparks[gsi]
			gs["t"] = float(gs["t"]) + real_delta
			if float(gs["t"]) >= float(gs["dur"]):
				_vault_gift_sparks.remove_at(gsi)
	if phase == Phase.PROLOGUE:
		var pro_dur := 0.12 if reduced_motion else (0.22 if _prologue_replay_short else 0.88)
		if page_visible and _prologue_intro_t < pro_dur:
			_prologue_intro_t = minf(pro_dur, _prologue_intro_t + real_delta)
			if not reduced_motion and not _prologue_replay_short and _prologue_intro_t >= 0.12 and _prologue_intro_t < 0.70:
				var top_r := _prologue_card_rect(1)
				var top_pose := CardDealMotion.eval_prologue_spin_pose(1, Vector2(VIEW_W * 0.5, 514.0), top_r.get_center(), 0.0, _prologue_intro_t, false, false)
				var corner_p := CardDealMotion.card_trail_corner(top_pose["pos"], float(top_pose["z_rot"]), 0.0, float(top_pose["scale"]), top_r.size)
				var tmp_dict := {"corner_trail": _prologue_top_trail}
				CardDealMotion.push_corner_trail(tmp_dict, corner_p, real_delta, true)
				_prologue_top_trail = tmp_dict["corner_trail"]
			else:
				var tmp_dict2 := {"corner_trail": _prologue_top_trail}
				CardDealMotion.push_corner_trail(tmp_dict2, Vector2.ZERO, real_delta, false)
				_prologue_top_trail = tmp_dict2["corner_trail"]
		elif not _prologue_top_trail.is_empty():
			var tmp_dict3 := {"corner_trail": _prologue_top_trail}
			CardDealMotion.push_corner_trail(tmp_dict3, Vector2.ZERO, real_delta, false)
			_prologue_top_trail = tmp_dict3["corner_trail"]
		prologue_char_t += real_delta * 26.0
		for pi in range(3):
			if prologue_cards_flipped[pi] and prologue_card_flip_t[pi] < 1.0:
				var f_speed := (1.0 / 0.12) if reduced_motion else 3.8
				prologue_card_flip_t[pi] = minf(1.0, prologue_card_flip_t[pi] + real_delta * f_speed)
		if prologue_seal_crushed:
			prologue_seal_t += real_delta
			# 0–140 ms 裂纹扩至外圈才给一次脆响与短触感，并散出 6 片厚蜡落边
			if not _prologue_seal_sound_fired and prologue_seal_t >= (0.01 if reduced_motion else 0.14):
				_prologue_seal_sound_fired = true
				if sfx != null:
					sfx.play_fusion()
				if not reduced_motion:
					_prologue_wax_shards.clear()
					for wi in range(6):
						var ang := -PI * 0.85 + float(wi) * (PI * 0.70 / 5.0) + rng.randf_range(-0.18, 0.18)
						var spd := rng.randf_range(100.0, 195.0)
						_prologue_wax_shards.append({
							"pos": Vector2(360.0, 1024.0) + Vector2(cos(ang), sin(ang)) * 18.0,
							"vel": Vector2(cos(ang), sin(ang)) * spd + Vector2(0.0, -40.0),
							"size": rng.randf_range(4.0, 8.0),
							"rot": rng.randf() * TAU,
							"vrot": rng.randf_range(-5.5, 5.5),
							"t": rng.randf_range(0.26, 0.41),
							"max_t": 0.41,
						})
			for wsi in range(_prologue_wax_shards.size() - 1, -1, -1):
				var ws: Dictionary = _prologue_wax_shards[wsi]
				ws["t"] = float(ws["t"]) - real_delta
				if float(ws["t"]) <= 0.0:
					_prologue_wax_shards.remove_at(wsi)
					continue
				var wv: Vector2 = ws["vel"]
				wv.y += 460.0 * real_delta
				ws["vel"] = wv
				ws["pos"] = Vector2(ws["pos"]) + wv * real_delta
				ws["rot"] = float(ws["rot"]) + float(ws["vrot"]) * real_delta
			if prologue_seal_t >= (0.14 if reduced_motion else 0.42):
				prologue_seal_crushed = false
				_finish_prologue()
	# 16 契约赐福：进场法器转 12°、按住验看、脱框飞行副本
	if phase == Phase.RELIC_PICK:
		if page_visible:
			_relic_enter_t = 0.50 if reduced_motion else minf(0.50, _relic_enter_t + real_delta)
		if _relic_hold_idx >= 0:
			_relic_hold_t += real_delta
		if _relic_committing:
			_relic_commit_t += real_delta
			if not _relic_lock_sound_done and _relic_commit_t >= (0.04 if reduced_motion else 0.48):
				_relic_lock_sound_done = true
				if sfx != null:
					sfx.play_unit_place()
			if _relic_commit_t >= (0.14 if reduced_motion else 0.62):
				var picked_nm := str(CardData.RELICS.get(_relic_commit_id, {}).get("name", _relic_commit_id))
				_relic_committing = false
				_relic_commit_t = 0.0
				_relic_commit_idx = -1
				_finish_blessing("获得赐福「%s」" % picked_nm)
	if not _relic_fly_copy.is_empty():
		_relic_fly_copy["t"] = float(_relic_fly_copy["t"]) + real_delta
		if float(_relic_fly_copy["t"]) >= float(_relic_fly_copy["dur"]):
			_relic_fly_copy.clear()
	if (phase == Phase.PREP or phase == Phase.BATTLE) and _relic_pending_table_pulse_id != "":
		_pulse_relic(_relic_pending_table_pulse_id, GRID_RECT.get_center())
		_relic_pending_table_pulse_id = ""
	# 17 章节揭幕：0–2350 ms 斜切幕牌（走 real_delta，幕布退去起算，唯一出口 _exit_chapter_card）
	if phase == Phase.CHAPTER_CARD and page_visible and not _chapter_exiting:
		var prev_ct := chapter_cutin_t
		chapter_cutin_t += real_delta
		chapter_char_t = float(chapter_quote.length())
		if not reduced_motion:
			if not _chapter_tear_sound_done and prev_ct < 0.12 and chapter_cutin_t >= 0.12:
				_chapter_tear_sound_done = true
				if sfx != null:
					sfx.play_page_turn(1)
				_chapter_fibers.clear()
				for cfi in range(4):
					_chapter_fibers.append({
						"off": Vector2(rng.randf_range(-12.0, 12.0), -110.0 + float(cfi) * 72.0),
						"vel": Vector2(rng.randf_range(55.0, 120.0), rng.randf_range(-40.0, 40.0)),
						"len": rng.randf_range(6.0, 12.0),
						"rot": rng.randf_range(-0.6, 0.6),
						"t": 0.24, "max_t": 0.24,
					})
			if chapter_is_boss and not _chapter_boss_bell_done and chapter_cutin_t >= 0.34:
				_chapter_boss_bell_done = true
				if sfx != null:
					sfx.play_boss_warning()
		for cfi in range(_chapter_fibers.size() - 1, -1, -1):
			var cf: Dictionary = _chapter_fibers[cfi]
			cf["t"] = float(cf["t"]) - real_delta
			if float(cf["t"]) <= 0.0:
				_chapter_fibers.remove_at(cfi)
				continue
			cf["off"] = Vector2(cf["off"]) + Vector2(cf["vel"]) * real_delta
		if chapter_cutin_t >= 2.35:
			_exit_chapter_card(false)
	# 18 败局战报：0–800 ms 裂塔余烬（均留在画框内，无二次震屏）
	elif phase == Phase.DEFEAT:
		if page_visible and _defeat_t < 0.80:
			var prev_dt := _defeat_t
			_defeat_t = 0.80 if reduced_motion else minf(0.80, _defeat_t + real_delta)
			if not reduced_motion and not _defeat_paper_sound_done and prev_dt < 0.38 and _defeat_t >= 0.38:
				_defeat_paper_sound_done = true
				if sfx != null:
					sfx.play_page_turn(-1)
		if not reduced_motion:
			var frame_box := Rect2(159.0, 287.0, 402.0, 667.0)
			if _defeat_t >= 0.14:
				for di in range(_defeat_debris.size() - 1, -1, -1):
					var db: Dictionary = _defeat_debris[di]
					var dv: Vector2 = db["vel"]
					dv.y += 420.0 * real_delta
					db["vel"] = dv
					var np: Vector2 = Vector2(db["pos"]) + dv * real_delta
					if np.y > frame_box.end.y - 6.0:
						np.y = frame_box.end.y - 6.0
						dv.y = 0.0
						dv.x *= 0.4
						db["vel"] = dv
					np.x = clampf(np.x, frame_box.position.x + 6.0, frame_box.end.x - 6.0)
					db["pos"] = np
				for ai in range(_defeat_ash.size()):
					var ash: Dictionary = _defeat_ash[ai]
					var ap: Vector2 = Vector2(ash["pos"]) + Vector2(ash["vel"]) * real_delta
					if ap.y < frame_box.position.y + 10.0:
						ap.y = frame_box.end.y - 12.0
					ap.x = clampf(ap.x, frame_box.position.x + 8.0, frame_box.end.x - 8.0)
					ash["pos"] = ap
	# 19 日蚀终局：第 2 段 0–980 ms 面具裂开一角（停留再久不重复裂开，不自动翻页）
	elif phase == Phase.TRUE_ENDING:
		_ending_step_t += real_delta
		ending_char_t += real_delta * 32.0
		if ending_step == 1 and not _ending_mask_cracked and page_visible:
			var prev_ek := _ending_crack_t
			_ending_crack_t = 0.98 if reduced_motion else minf(0.98, _ending_crack_t + real_delta)
			if not reduced_motion and not _ending_crack_sound_done and prev_ek < 0.18 and _ending_crack_t >= 0.18:
				_ending_crack_sound_done = true
				if sfx != null:
					sfx.play_metal_tension()
			if not reduced_motion and prev_ek < 0.40 and _ending_crack_t >= 0.40:
				_ending_shards.clear()
				var mask_c := Vector2(360.0, 446.0)
				for si in range(3):
					_ending_shards.append({
						"pos": mask_c + Vector2(18.0 + float(si) * 14.0, -8.0 + float(si) * 12.0),
						"vel": Vector2(44.0 + float(si) * 28.0, 38.0 + float(si) * 20.0),
						"rot": rng.randf_range(-0.6, 0.6),
						"vrot": rng.randf_range(2.2, 4.8),
						"sz": 7.0 + float(si) * 2.0,
						"t": 0.56, "max_t": 0.56,
					})
			for esi in range(_ending_shards.size() - 1, -1, -1):
				var es: Dictionary = _ending_shards[esi]
				es["t"] = float(es["t"]) - real_delta
				if float(es["t"]) <= 0.0:
					_ending_shards.remove_at(esi)
					continue
				var ev: Vector2 = es["vel"]
				ev.y += 180.0 * real_delta
				es["vel"] = ev
				es["pos"] = Vector2(es["pos"]) + ev * real_delta
				es["rot"] = float(es["rot"]) + float(es["vrot"]) * real_delta
			if _ending_crack_t >= 0.98:
				_ending_mask_cracked = true
	# 20 系统菜单与融合典籍：开关 100 ms 翻转 + 配方查阅 0–560 ms 汇光打开 12 档案
	for tk in _menu_toggle_fx.keys().duplicate():
		var tv := float(_menu_toggle_fx[tk]) + real_delta / (0.04 if reduced_motion else 0.10)
		if tv >= 1.0:
			_menu_toggle_fx.erase(tk)
		else:
			_menu_toggle_fx[tk] = tv
	if _menu_restart_flash_t > 0.0:
		_menu_restart_flash_t = maxf(0.0, _menu_restart_flash_t - real_delta)
	if _recipe_inspect_active:
		_recipe_inspect_t += real_delta
		if _recipe_inspect_t >= (0.02 if reduced_motion else 0.20):
			var rec_row := _recipe_inspect_row
			_recipe_inspect_active = false
			_recipe_inspect_t = 0.0
			if rec_row >= 0 and rec_row < CardData.FUSIONS.size():
				var rid := str(CardData.FUSIONS[rec_row]["result"])
				_open_card_inspector(rid, false)
	if _recipe_return_t > 0.0:
		_recipe_return_t = maxf(0.0, _recipe_return_t - real_delta)
		if _recipe_return_t <= 0.0:
			_recipe_return_row = -1
	if phase == Phase.BOSS_WAGER:
		if page_visible:
			_wager_enter_t = minf(1.0, _wager_enter_t + (1.0 if reduced_motion else real_delta))
		if _wager_chip_t < 0.58:
			_wager_chip_t = minf(0.58, _wager_chip_t + (0.58 if reduced_motion else real_delta))
			var move_u := clampf((_wager_chip_t - 0.09) / 0.13, 0.0, 1.0)
			var arc_h := sin(PI * move_u) * 34.0
			var e := CardDealMotion.ease_cubic_out(move_u)
			_wager_chip_pos = _wager_chip_from.lerp(_wager_chip_to, e) + Vector2(arc_h, 0.0)
			if _wager_chip_t >= 0.22 and _wager_sparks.is_empty() and not reduced_motion:
				for side_s: float in [-1.0, 1.0]:
					for k in range(2):
						var ang := (0.35 + float(k) * 0.45) * side_s
						_wager_sparks.append({
							"pos": _wager_chip_to + Vector2(side_s * 14.0, side_s * 10.0),
							"vel": Vector2(cos(ang) * 120.0, sin(ang) * 110.0 - 40.0),
							"t": 0.34, "max_t": 0.34,
						})
		for wsi in range(_wager_sparks.size() - 1, -1, -1):
			var sp: Dictionary = _wager_sparks[wsi]
			sp["t"] = float(sp["t"]) - real_delta
			if float(sp["t"]) <= 0.0:
				_wager_sparks.remove_at(wsi)
				continue
			sp["pos"] = Vector2(sp["pos"]) + Vector2(sp["vel"]) * real_delta
			sp["vel"] = Vector2(sp["vel"]) * pow(0.12, real_delta)
		if _wager_confirming:
			_wager_confirm_t += real_delta
			if not _wager_confirm_sound_done and _wager_confirm_t >= (0.01 if reduced_motion else 0.075):
				_wager_confirm_sound_done = true
				if sfx != null:
					sfx.play_unit_place()
			if _wager_confirm_t >= (0.10 if reduced_motion else 0.255):
				_wager_confirming = false
				boss_wager_resolved_wave = wave
				phase = Phase.PREP
				_start_wave()
	elif phase == Phase.CARD_PICK:
		if _card_pick_committing:
			_card_pick_commit_t += real_delta
			if _card_pick_commit_t >= (0.12 if reduced_motion else 0.47):
				var chosen_id := _card_pick_commit_id
				var cname := str(CardData.CARDS.get(chosen_id, {}).get("name", chosen_id))
				_card_pick_committing = false
				_card_pick_chosen_idx = -1
				_card_pick_commit_t = 0.0
				card_choices.clear()
				deck_in_fx.clear()
				_advance_to_next_wave("【%s】已入牌库 · 进入第 %d 波" % [cname, wave + 1])
		elif _card_pick_skipping:
			_card_pick_skip_t += real_delta
			if _card_pick_skip_t >= (0.10 if reduced_motion else 0.30):
				_card_pick_skipping = false
				_card_pick_skip_t = 0.0
				card_choices.clear()
				deck_in_fx.clear()
				_advance_to_next_wave("跳过择牌 · 灵气 +1，进入第 %d 波" % (wave + 1))
	elif phase == Phase.EVENT_NODE:
		if _event_hold_idx >= 0:
			_event_hold_t += real_delta
			if _event_hold_t >= 0.14:
				_event_scale_target = 3.0
		elif _event_confirm_id == "":
			_event_scale_target = 0.0
		var scale_tau := 0.045 if _event_confirm_id != "" else 0.055
		if reduced_motion:
			_event_scale_deg = _event_scale_target
		else:
			_event_scale_deg = lerpf(_event_scale_deg, _event_scale_target, 1.0 - exp(-real_delta / scale_tau))
		if _event_confirm_id != "":
			_event_confirm_t += real_delta
			if _event_confirm_t >= (0.04 if reduced_motion else 0.14):
				var cid_ev := _event_confirm_id
				_event_confirm_id = ""
				_event_confirm_t = 0.0
				_apply_event_choice(cid_ev)
	elif phase == Phase.WORKSHOP:
		if _ws_reroll_t < 1.0:
			_ws_reroll_t = minf(1.0, _ws_reroll_t + real_delta / (0.10 if reduced_motion else 0.32))
		if _ws_forge_t < 1.0:
			_ws_forge_t = minf(1.0, _ws_forge_t + real_delta / (0.12 if reduced_motion else 0.78))
		if _ws_purge_t < 1.0:
			_ws_purge_t = minf(1.0, _ws_purge_t + real_delta / (0.12 if reduced_motion else 0.36))
		for ai in range(_ws_purge_ash.size() - 1, -1, -1):
			var pa: Dictionary = _ws_purge_ash[ai]
			pa["t"] = float(pa["t"]) - real_delta
			if float(pa["t"]) <= 0.0:
				_ws_purge_ash.remove_at(ai)
				continue
			pa["pos"] = Vector2(pa["pos"]) + Vector2(pa["vel"]) * real_delta
		for bfi in range(_ws_buy_fly.size() - 1, -1, -1):
			var bf: Dictionary = _ws_buy_fly[bfi]
			bf["t"] = float(bf["t"]) + real_delta
			if float(bf["t"]) >= float(bf["dur"]):
				_ws_buy_fly.remove_at(bfi)
		if absf(_ws_hp_display - float(hp)) > 0.5:
			_ws_hp_display = move_toward(_ws_hp_display, float(hp), maxf(240.0, absf(float(hp) - _ws_hp_display) / 0.22) * real_delta)
		else:
			_ws_hp_display = float(hp)
	if _event_receipt_t > 0.0:
		_event_receipt_t = maxf(0.0, _event_receipt_t - real_delta)
	var can_idle_guide := (phase == Phase.PREP and wave == 1 and tutorial_step < 3 and not codex_open and inspect_card_id == "" and not is_dragging and not _is_hand_dealing() and play_fly_fx.is_empty())
	var pact_has_tutorial := false
	for pk: Dictionary in CardData.STARTER_PACTS:
		if str(pk["id"]) == selected_pact_id:
			pact_has_tutorial = bool(pk.get("tutorial", false))
			break
	if pact_has_tutorial and phase == Phase.PREP and wave == 1 and tutorial_step >= 3 and not interactive_tutorial_done:
		_complete_interactive_tutorial()
	if can_idle_guide:
		idle_timer += delta
	else:
		idle_timer = 0.0
	if can_idle_guide and idle_timer >= IDLE_GUIDE_DELAY:
		guide_fade = minf(1.0, guide_fade + delta * 1.4)
	else:
		guide_fade = maxf(0.0, guide_fade - delta * 4.8)
	if draw_btn_pulse > 0.0:
		draw_btn_pulse = maxf(0.0, draw_btn_pulse - real_delta * 3.2)
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - real_delta)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - real_delta)
	if hitstop_cooldown_t > 0.0:
		hitstop_cooldown_t = maxf(0.0, hitstop_cooldown_t - real_delta)
	for si in range(swipe_detonate_trail.size() - 1, -1, -1):
		swipe_detonate_trail[si]["t"] = float(swipe_detonate_trail[si]["t"]) - real_delta * 3.8
		if float(swipe_detonate_trail[si]["t"]) <= 0.0:
			swipe_detonate_trail.remove_at(si)
	for pi in range(perfect_seal_stamps.size() - 1, -1, -1):
		perfect_seal_stamps[pi]["t"] = float(perfect_seal_stamps[pi]["t"]) - real_delta
		if float(perfect_seal_stamps[pi]["t"]) <= 0.0:
			perfect_seal_stamps.remove_at(pi)
	if ult_cutin_cd > 0.0:
		ult_cutin_cd = maxf(0.0, ult_cutin_cd - real_delta)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - real_delta)
		if vfx != null:
			vfx.update(0.0, real_delta, VIEW_W, VIEW_H)
		_update_card_flight_fx(real_delta)
		queue_redraw()
		return

	if _is_adventure_battle() and not _vera_end_modal.is_empty():
		queue_redraw()
		return
	var sim_delta := delta * (battle_speed if phase == Phase.BATTLE else 1.0)
	if chain_decay_timer > 0.0:
		chain_decay_timer -= sim_delta
		if chain_decay_timer <= 0.0:
			chain_count = 0
			last_trap_pos = Vector2.ZERO

	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["kick"] = maxf(0.0, float(u.get("kick", 0.0)) - sim_delta * 4.8)
		u["flash"] = maxf(0.0, float(u.get("flash", 0.0)) - sim_delta * 5.2)
		if float(u.get("name_timer", 0.0)) > 0.0:
			u["name_timer"] = maxf(0.0, float(u["name_timer"]) - delta)
		var s_del := float(u.get("spawn_delay", 0.0))
		if s_del > 0.0:
			s_del = maxf(0.0, s_del - delta)
			u["spawn_delay"] = s_del
			if s_del <= 0.0 and not bool(u.get("impact_done", true)):
				u["impact_done"] = true
				u["name_timer"] = 1.6
				var prev_uid := str(u.get("prev_id", u["id"]))
				if u.has("prev_id"):
					u["prev_id_anim"] = str(u.get("prev_id", ""))
					u["prev_star_anim"] = int(u.get("prev_star", 1))
				u.erase("prev_id")
				u.erase("prev_star")
				var cc := _cell_center(key)
				if bool(u.get("is_fusion", false)):
					var fused_name := _unit_display_name(u)
					var u_star := _unit_star(u)
					var u_stats := _unit_stats(u)
					var is_asc := bool(u.get("is_ascend", false))
					var is_myth := bool(u_stats.get("is_mythic", false))
					var ac: Color = u_stats.get("accent", CardData.COL_GOLD_BRIGHT)
					var traits_arr: Array = u_stats.get("traits", [])
					var sub_txt := " · ".join(PackedStringArray(traits_arr.slice(0, mini(2, traits_arr.size()))))
					_mark_discovered(str(u["id"]), false)
					if vfx != null:
						vfx.add_fusion_pillar(cc, fused_name)
						vfx.add_fusion_reveal(cc, prev_uid, str(u["id"]), fused_name, sub_txt, u_star, ac)
					_trigger_hitstop("ascend" if is_asc else ("mythic" if is_myth else "fusion"))
					if sfx != null:
						sfx.play_fusion()
				else:
					if vfx != null:
						vfx.add_card_slam(cc + Vector2(0, 7), CardData.COL_BRASS_LIGHT)
					_add_shake(0.075, 2.6)
					if sfx != null:
						sfx.play_unit_place()
		elif float(u.get("spawn_t", 0.0)) > 0.0:
			u["spawn_t"] = maxf(0.0, float(u["spawn_t"]) - delta)
			if float(u["spawn_t"]) <= 0.0:
				u.erase("prev_id_anim")
				u.erase("prev_star_anim")

	for key: Vector2i in grid_traps.keys():
		var t: Dictionary = grid_traps[key]
		var p_del := float(t.get("place_delay", 0.0))
		if p_del > 0.0:
			p_del = maxf(0.0, p_del - delta)
			t["place_delay"] = p_del
			if p_del <= 0.0 and not bool(t.get("impact_done", true)):
				t["impact_done"] = true
				var cc := _cell_center(key)
				if vfx != null:
					vfx.add_card_slam(cc, CardData.COL_WAX_LIGHT)
				if sfx != null:
					sfx.play_trap_place()
		elif float(t.get("place_t", 0.0)) > 0.0:
			t["place_t"] = maxf(0.0, float(t["place_t"]) - delta)

	_update_fx(sim_delta)
	_update_card_flight_fx(real_delta)
	_update_relic_trigger_fx(real_delta)
	_update_card_pick_anim(real_delta)
	if vfx != null:
		vfx.update(sim_delta, real_delta, VIEW_W, VIEW_H)

	var vera_modal_frozen := _is_adventure_battle() and not _vera_end_modal.is_empty()
	if phase == Phase.BATTLE and not vera_modal_frozen:
		_update_battle(sim_delta)

	queue_redraw()

func _pulse_relic(relic_id: String, target: Vector2) -> void:
	if not relics.has(relic_id):
		return
	for link: Dictionary in relic_trigger_fx:
		if link.id == relic_id:
			link.target = target
			link.t = 0.35
			return
	relic_trigger_fx.append({"id": relic_id, "target": target, "t": 0.35, "max_t": 0.35})

func _update_relic_trigger_fx(delta: float) -> void:
	for i in range(relic_trigger_fx.size() - 1, -1, -1):
		var fx: Dictionary = relic_trigger_fx[i]
		fx["t"] = maxf(0.0, float(fx.get("t", 0.0)) - delta)
		if float(fx.get("t", 0.0)) <= 0.0:
			relic_trigger_fx.remove_at(i)

func _closing_wave() -> bool:
	return phase == Phase.BATTLE and spawn_queue.is_empty() and enemies.is_empty()

# 队列、预警与实际刷怪共用同一个入口计算，封路后立即回到主路。
func _spawn_progress(item: Dictionary) -> float:
	if battle_context == "classic" and not item.get("shortcut_sealed", false):
		if item.has("boss_arrival"):
			return float(item.boss_arrival)
		if item.has("shortcut_entry"):
			return float(item.shortcut_entry) - 1.15
	if _is_ash_bridge_battle() or LanternDefenseScript.is_enemy_raider(item):
		return float(item.get("road_prog", -0.22))
	return -0.22

func _update_battle(delta: float) -> void:
	if _is_adventure_battle() and not _vera_end_modal.is_empty():
		return
	# Only visual time advances during the last impact. No extra attacks or draws.
	if _closing_wave():
		if not vfx.foes.finishing():
			_finish_wave()
		return
	wave_timer += delta

	# 刷怪（从左上灰雾裂隙 (0,0) 沿 15 格外环 U 形石板妖道行军；灰烬桥及经典窃灯猎犬使用指定起始 road_prog）
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", 0))
		var is_raider_item: bool = bool(item.get(LanternDefenseScript.KEY_IS_RAIDER, false))
		var start_prog := _spawn_progress(item)
		var jitter := rng.randf_range(-13.0, 13.0)
		var pos := _road_pos_at_progress(start_prog, jitter)
		var kind: String = item["kind"]
		var is_boss := (kind == "boss" or kind == "boss_final")
		var spawned_enemy: Dictionary = {
			"kind": kind,
			"col": col,
			"road_prog": start_prog,
			"lane_jitter": jitter,
			"pos": pos,
			"hp": float(item["hp"]),
			"max_hp": float(item["hp"]),
			"speed": float(item["speed"]),
			"dmg": int(item["dmg"]),
			"slow_immune": bool(item.get("slow_immune", false)),
			"slow_pct": 0.45,
			"block_tick": 0.0,
			"haste_t": 0.0,
			"split_done": false,
			"scale_extra": 1.0,
			"boss_skill_cd": 5.2,
			"boss_title": str(item.get("boss_title", "守关妖王")),
			"flash": 0.0,
			"freeze": 0.0,
			"root": 0.0,
			"vuln": 1.0,
			"poison_t": 0.0,
			"poison_dps": 0.0,
			"poison_spread": false,
			"poison_tick": 0.0,
			"wobble": rng.randf() * TAU,
			"dash_t": rng.randf_range(0.6, 1.4),
			"dead": false,
			"boss_half_warned": false,
		}
		if is_boss and battle_context == "classic":
			spawned_enemy["armor_left"] = BOSS_ARMOR_LAYERS
			Eclipse.begin_cast(spawned_enemy, wave)
		elif item.has("shortcut_entry") and battle_context == "classic":
			spawned_enemy["shortcut_entry"] = int(item.shortcut_entry)
			spawned_enemy["shortcut_exit"] = int(item.shortcut_exit)
			spawned_enemy["shortcut_sealed"] = bool(item.get("shortcut_sealed", false))
		if is_raider_item:
			var r_lane: String = str(item.get(LanternDefenseScript.KEY_LANE, LanternDefenseScript.LANE_LEFT))
			spawned_enemy[LanternDefenseScript.KEY_IS_RAIDER] = true
			spawned_enemy[LanternDefenseScript.KEY_LANE] = r_lane
			spawned_enemy[LanternDefenseScript.KEY_LANTERN_PROG] = float(item.get(LanternDefenseScript.KEY_LANTERN_PROG, LanternDefenseScript.lantern_prog_for_lane(r_lane)))
			spawned_enemy[LanternDefenseScript.KEY_LOSS_DMG] = int(item.get(LanternDefenseScript.KEY_LOSS_DMG, LanternDefenseScript.get_loss_damage(battle_context, wave)))
			spawned_enemy[LanternDefenseScript.KEY_STEALTHED] = bool(item.get(LanternDefenseScript.KEY_STEALTHED, true))
			spawned_enemy[LanternDefenseScript.KEY_REVEALED_REASON] = str(item.get(LanternDefenseScript.KEY_REVEALED_REASON, ""))
			spawned_enemy[LanternDefenseScript.KEY_SETTLED] = bool(item.get(LanternDefenseScript.KEY_SETTLED, false))
		enemies.append(spawned_enemy)
		if is_raider_item:
			_check_lantern_guard_reveal(spawned_enemy)
		if vfx != null:
			vfx.add_ring(pos + Vector2(0, 12.0), 8.0, 64.0 if is_boss else 34.0, CardData.COL_WAX_LIGHT, 0.32, 3.2)
		if is_boss:
			_add_shake(0.42 if kind == "boss_final" else 0.35, 13.0 if kind == "boss_final" else 11.0)
			if sfx != null:
				sfx.play_core_hit()
			if vfx != null:
				vfx.trigger_boss_alert(pos.x, _boss_title(), "", not spawned_enemy.has("cast_state"))

	# 重置阻挡计数：内环祭坛边缘重装守卫向相邻外环妖道投射黄金阻挡结界
	var blocked_by: Dictionary = {}
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var block_cap: int = int(_unit_stats(u).get("block", 0))
		if block_cap > 0:
			var proj := _blocker_projected_road_cell(key)
			if proj.x >= 0:
				blocked_by[proj] = {"cap": block_cap, "unit_cell": key}
			else:
				blocked_by[key] = {"cap": block_cap, "unit_cell": key}

	# 敌人沿外环 U 形妖道行进（含猎犬突袭 / 石魔免控 / 焚咒加速 / 终局魔王裂隙召唤）& 触发盖卡
	var summoned_this_tick: Array[Dictionary] = []
	for e: Dictionary in enemies:
		if bool(e["dead"]):
			continue
		e["wobble"] = float(e["wobble"]) + delta * (8.5 if e["kind"] == "hound" else (4.2 if e["kind"] == "golem" else 6.8))
		e["flash"] = maxf(0.0, float(e["flash"]) - delta * 5.5)
		var cur_ehp := maxf(0.0, float(e["hp"]))
		var tr_ehp := float(e.get("hp_trail", float(e["max_hp"])))
		if tr_ehp < cur_ehp:
			tr_ehp = cur_ehp
		elif tr_ehp > cur_ehp:
			tr_ehp = maxf(cur_ehp, lerpf(tr_ehp, cur_ehp, minf(1.0, delta * 3.5)) - float(e["max_hp"]) * delta * 0.12)
		e["hp_trail"] = tr_ehp
		e["freeze"] = maxf(0.0, float(e["freeze"]) - delta)
		e["root"] = maxf(0.0, float(e["root"]) - delta)
		e["haste_t"] = maxf(0.0, float(e.get("haste_t", 0.0)) - delta)
		var pt := float(e.get("poison_t", 0.0))
		if pt > 0.0:
			pt = maxf(0.0, pt - delta)
			e["poison_t"] = pt
			var p_tick := float(e.get("poison_tick", 0.0)) + delta
			if p_tick >= 0.50:
				p_tick -= 0.50
				var pdmg := float(e.get("poison_dps", 16.0)) * 0.50
				_damage_enemy(e, pdmg, false, str(e.get("poison_source_id", "poison")), Vector2.INF, true)
				if vfx != null:
					vfx.add_sparks(e["pos"] + Vector2(0, -14.0), CardData.COL_POISON, 3, 24.0, 68.0, 0.24)
			e["poison_tick"] = p_tick
			if bool(e["dead"]):
				continue

		# 终局魔王周期裂隙召唤：每 5.5 秒在身侧妖道唤出 1 只黑墨猎犬
		var cur_prog := float(e.get("road_prog", 0.0))
		if e.has("cast_state") and battle_context == "classic":
			var cast := Eclipse.tick_cast(e, delta)
			if cast != "" and cast != "interrupted":
				_add_floater(e.pos + Vector2(0, -76), "%s · %s" % [cast, Eclipse.cast_effect(wave)], CardData.COL_WAX_LIGHT, 21)
				if vfx != null:
					vfx.add_ring(e.pos, 15, 91, CardData.COL_WAX_LIGHT, 0.42, 3.8)
		if e["kind"] == "boss_final" and cur_prog > 0.8:
			e["boss_skill_cd"] = float(e.get("boss_skill_cd", 5.5)) - delta
			if float(e["boss_skill_cd"]) <= 0.0:
				e["boss_skill_cd"] = 5.6
				var s_prog := maxf(0.0, cur_prog - 0.65)
				var s_jit := rng.randf_range(-14.0, 14.0)
				var spos := _road_pos_at_progress(s_prog, s_jit)
				summoned_this_tick.append({
					"kind": "hound", "col": int(e["col"]), "road_prog": s_prog, "lane_jitter": s_jit, "pos": spos,
					"hp": roundf(58.0 * (1.0 + float(wave - 1) * 0.30)),
					"max_hp": roundf(58.0 * (1.0 + float(wave - 1) * 0.30)),
					"speed": 72.0, "dmg": 190, "slow_immune": false, "slow_pct": 0.45, "block_tick": 0.0,
					"haste_t": 0.0, "split_done": false, "scale_extra": 0.88,
					"flash": 0.5, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
					"poison_t": 0.0, "poison_dps": 0.0, "poison_spread": false, "poison_tick": 0.0,
					"wobble": rng.randf() * TAU, "dash_t": 1.2, "dead": false, "boss_half_warned": false,
				})
				if vfx != null:
					vfx.add_beam(e["pos"], spos, CardData.COL_WAX_LIGHT, 0.36, 4.0, true)
					vfx.add_ring(spos, 10.0, 62.0, CardData.COL_WAX_LIGHT, 0.35, 3.2)
				_add_floater(e["pos"] + Vector2(0, -56.0), "蚀日裂隙 · 召唤!", CardData.COL_WAX_LIGHT, 20)

		# 检查任意守卫进入窃灯猎犬 1.65 格范围（棋盘格坐标判定，持续检测）
		if LanternDefenseScript.is_enemy_stealthed(e):
			_check_lantern_guard_reveal(e)

		var cell := _road_progress_to_cell(cur_prog)
		var is_blocked := false
		if cell.x >= 0 and blocked_by.has(cell) and int(blocked_by[cell]["cap"]) > 0:
			var is_boss_blk: bool = (str(e.get("kind", "")) == "boss" or str(e.get("kind", "")) == "boss_final")
			var can_block: bool = not _is_lantern_stealthed(e)
			if is_boss_blk:
				var cell_key: String = "%d,%d" % [cell.x, cell.y]
				var timers_v: Variant = e.get("block_cell_timers", {})
				var timers: Dictionary = timers_v if (timers_v is Dictionary) else {}
				var prev_blk_t: float = float(timers.get(cell_key, 0.0))
				if prev_blk_t >= BOSS_BLOCK_MAX_SECONDS:
					can_block = false
				else:
					var next_blk_t: float = prev_blk_t + delta
					timers[cell_key] = next_blk_t
					e["block_cell_timers"] = timers
					if next_blk_t >= BOSS_BLOCK_MAX_SECONDS:
						can_block = false
						_add_floater(e["pos"] + Vector2(0.0, -52.0), "妖王破阵!", CardData.COL_WAX_LIGHT, 22)
						if vfx != null:
							vfx.add_ring(e["pos"], 12.0, 68.0, CardData.COL_WAX_LIGHT, 0.34, 3.4)
			if can_block:
				is_blocked = true
				blocked_by[cell]["cap"] = int(blocked_by[cell]["cap"]) - 1
				var u_cell: Vector2i = blocked_by[cell]["unit_cell"]
				if grid_units.has(u_cell):
					var knight: Dictionary = grid_units[u_cell]
					var b_tick := float(e.get("block_tick", 0.0)) + delta
					if b_tick >= 0.85:
						b_tick -= 0.85
						var thorn_dmg := maxf(18.0, float(_unit_stats(knight).get("dmg", 24.0)) * 0.65) * _unit_dmg_mult(knight)
						_damage_enemy(e, thorn_dmg, false, str(knight.get("id", "knight")), _cell_center(u_cell))
						if vfx != null:
							vfx.add_sparks(e["pos"] + Vector2(0, 8.0), CardData.COL_BRASS_LIGHT, 4, 45.0, 125.0, 0.20)
					e["block_tick"] = b_tick
				if bool(e["dead"]):
					continue

		if float(e["root"]) <= 0.0 and not is_blocked:
			var dash_mult := 1.0
			if e["kind"] == "hound":
				e["dash_t"] = float(e["dash_t"]) - delta
				if float(e["dash_t"]) <= 0.0:
					e["dash_t"] = 2.1
				elif float(e["dash_t"]) > 1.65:
					dash_mult = 1.65
			var haste_mult := 1.38 if float(e.get("haste_t", 0.0)) > 0.0 else 1.0
			var cur_slow := clampf(float(e.get("slow_pct", 0.45)), 0.20, 0.68)
			var freeze_mult := 1.0 if bool(e.get("slow_immune", false)) else ((1.0 - cur_slow) if float(e["freeze"]) > 0.0 else 1.0)
			var spd := float(e["speed"]) * dash_mult * haste_mult * freeze_mult
			var previous_prog := cur_prog
			cur_prog += (spd / CELL_H) * delta
			if e.has("shortcut_entry"):
				var jumped := Eclipse.cross_shortcut(e, previous_prog, cur_prog)
				if jumped > cur_prog:
					cur_prog = jumped
					e.haste_t = maxf(e.haste_t, 3.0)
					var arrival := _road_pos_at_progress(jumped, float(e.lane_jitter))
					if vfx != null:
						vfx.add_ring(e.pos, 39, 6, Eclipse.PORTAL_COLOR, 0.2, 2.5)
						vfx.add_ring(arrival, 6, 42, Eclipse.PORTAL_COLOR, 0.28, 2.5)
						if not reduced_motion:
							vfx.add_sparks(arrival, Eclipse.PORTAL_COLOR, 6, 28, 115, 0.24)
			e["road_prog"] = cur_prog
			e["pos"] = _road_pos_at_progress(cur_prog, float(e.get("lane_jitter", 0.0)))

		# 移动后再次检查守卫贴路破雾；越过金灯则立即消失并仅扣一次灯伤（不扣门伤）
		if LanternDefenseScript.is_enemy_raider(e) and not bool(e["dead"]):
			_check_lantern_guard_reveal(e)
			var l_prog: float = float(e.get(LanternDefenseScript.KEY_LANTERN_PROG, LanternDefenseScript.LANTERN_PROG_LEFT))
			if cur_prog >= l_prog:
				e["dead"] = true
				_on_lantern_raider_breached(e)
				continue

		# 检查踩到外环妖道封蜡暗牌
		cell = _road_progress_to_cell(cur_prog)
		if cell.x >= 0 and grid_traps.has(cell):
			var tr: Dictionary = grid_traps[cell]
			var tid: String = tr["id"]
			var trigger: String = str(_card_def(tid).get("trigger", "step"))
			if trigger == "step":
				_trigger_trap(cell, e)
			elif trigger == "low_hp" and float(e["hp"]) <= float(e["max_hp"]) * 0.55:
				_trigger_trap(cell, e)

		# 抵达右上钟楼圣门 (4,0) 扣道心
		if cur_prog >= float(U_ROAD_CELLS.size()) - 0.15 and not bool(e["dead"]):
			e["dead"] = true
			_take_core_damage(int(e["dmg"]))

	for sm: Dictionary in summoned_this_tick:
		enemies.append(sm)

	# 我方石雕守卫攻击（带方向后坐力 + 高质感弹道/连锁光束 + 命中震荡波）
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		u["cd"] = float(u["cd"]) - delta
		if float(u["cd"]) > 0.0:
			continue
		var data := _unit_stats(u)
		var u_star := _unit_star(u)
		var range_px := float(data["range"]) * CELL_H
		var u_pos := _cell_center(key)
		var target: Dictionary = _find_target(u_pos, range_px)
		if target.is_empty():
			continue
		u["cd"] = float(data["rate"])
		u["kick"] = 1.0
		var aim_dir: Vector2 = (target["pos"] - u_pos).normalized()
		u["recoil"] = aim_dir * 8.0
		var dmg := float(data["dmg"]) * _unit_dmg_mult(u)
		var col: Color = data.get("accent", data.get("color", CardData.COL_GOLD_FX))
		var muzzle := _unit_visual_anchor(key)
		var uid_fx: String = str(u["id"])
		# 规则仍然即刻结算，只让在途投射物保留这一击之前的显示状态。
		var flight := vfx != null and (uid_fx in ["wolf", "scorpion", "plague_hydra", "owl", "stag", "prophet"] or (uid_fx not in ["knight", "gargoyle", "colossus", "obsidian_seraph"] and int(data.get("chain_hits", 0)) == 0))
		var before := _shot_snapshot(target) if flight else {}
		if u_star >= 2 and int(target.get("armor_left", 0)) > 0:
			var sunder: bool = _has_resonance("破阵") and not target.get("sunder_used", false)
			if sunder:
				target["sunder_used"] = true
			var layers := 2 if sunder else 1
			if flight:
				before.crack = _remove_armor(target, layers)
			else:
				_break_boss_armor(target, layers)
		_damage_enemy(target, dmg, false, uid_fx, muzzle, false, before)
		var chain_hits: int = int(data.get("chain_hits", 0))
		if sfx != null:
			var atk_elem := "default"
			if uid_fx == "wolf":
				atk_elem = "ice"
			elif uid_fx == "scorpion" or uid_fx == "plague_hydra":
				atk_elem = "poison"
			elif uid_fx == "knight" or uid_fx == "gargoyle" or uid_fx == "colossus":
				atk_elem = "heavy"
			elif uid_fx == "eagle" or uid_fx == "storm_eagle" or uid_fx == "obsidian_seraph" or chain_hits > 0:
				atk_elem = "lightning"
			sfx.play_attack(atk_elem)
		var aoe: float = float(data.get("aoe", 0.0))
		var w_boost := 1.4 if u_star >= 3 else (1.18 if u_star >= 2 else 1.0)
		if vfx != null:
			match uid_fx:
				"wolf":
					vfx.add_projectile(muzzle, target.pos, CardData.COL_ICE, 0.11, 7.0 * w_boost, "ice", target, before)
				"scorpion", "plague_hydra":
					var venom := "twin" if uid_fx == "plague_hydra" else "venom"
					vfx.add_projectile(muzzle, target.pos, CardData.COL_POISON, 0.12, 7.0 * w_boost, venom, target, before)
				"owl", "stag", "prophet":
					var style := "feather" if uid_fx == "owl" else ("star" if uid_fx == "prophet" else "leaf")
					var tint := CardData.COL_STORM if uid_fx == "prophet" else col
					vfx.add_projectile(muzzle, target.pos, tint, 0.11, 6.8 * w_boost, style, target, before)
				"knight", "gargoyle", "colossus":
					vfx.add_melee_strike(uid_fx, muzzle, target.pos, col, w_boost, aoe * CELL_W)
				"obsidian_seraph":
					vfx.add_cinder_slash(muzzle, target.pos, w_boost)
					vfx.add_beam(muzzle, target.pos, CardData.COL_AMBER, 0.19, 3.5 * w_boost, true)
				_:
					if chain_hits > 0:
						vfx.add_beam(muzzle, target.pos, col, 0.21, 3.4 * w_boost, true)
						if uid_fx == "storm_eagle":
							vfx.add_frost_burst(target.pos, 39.0 * w_boost, 0.26, aim_dir)
						vfx.add_sparks(target["pos"], col, 7 + (u_star - 1) * 3, 70.0, 210.0, 0.26)
					else:
						vfx.add_projectile(muzzle, target["pos"], col, 0.12, 6.5 * w_boost, "orb", target, before)

		var slow_v := float(data.get("slow", 0.0))
		if slow_v > 0.0:
			if not bool(target.get("slow_immune", false)):
				target["freeze"] = maxf(float(target["freeze"]), 2.2)
				target["slow_pct"] = maxf(float(target.get("slow_pct", 0.0)), slow_v)

		var pdps := float(data.get("poison_dps", 0.0))
		if pdps > 0.0:
			target["poison_t"] = maxf(float(target.get("poison_t", 0.0)), float(data.get("poison_dur", 3.2)))
			target["poison_dps"] = maxf(float(target.get("poison_dps", 0.0)), pdps * _unit_dmg_mult(u))
			target["poison_source_id"] = uid_fx
			if bool(data.get("poison_spread", false)):
				target["poison_spread"] = true

		var ab := float(data.get("armor_break", 0.0))
		if ab > 1.0:
			target["vuln"] = maxf(float(target["vuln"]), ab)
			if vfx != null and uid_fx not in ["gargoyle", "obsidian_seraph"]:
				vfx.add_sparks(target.pos, CardData.COL_BRASS_LIGHT, 5, 68, 160, 0.22)

		if chain_hits > 0:
			var prev_pos: Vector2 = target["pos"]
			var hit_list: Array = [target]
			for _h in range(chain_hits):
				var nxt := _find_nearest_excluding(prev_pos, 260.0, hit_list)
				if nxt.is_empty():
					break
				hit_list.append(nxt)
				if ab > 1.0:
					nxt["vuln"] = maxf(float(nxt["vuln"]), ab)
				_damage_enemy(nxt, dmg * 0.72, false, uid_fx, prev_pos)
				if vfx != null:
					vfx.add_beam(prev_pos, nxt["pos"], CardData.COL_GOLD_FX, 0.24, 3.0, true)
					vfx.add_sparks(nxt["pos"], CardData.COL_GOLD_BRIGHT, 6, 70.0, 180.0, 0.24)
				prev_pos = nxt["pos"]

		if aoe > 0.0:
			for other: Dictionary in enemies:
				if other != target and not bool(other["dead"]) and not _is_lantern_stealthed(other) and other["pos"].distance_to(target["pos"]) <= aoe * CELL_W:
					_damage_enemy(other, dmg * 0.65, false, uid_fx, target.pos)

		# 英雄技能蓄能：满格自动施放专属奥义技
		var max_mp := _ultimate_charge(u)
		u["mp"] = int(u.get("mp", 0)) + 1
		if int(u["mp"]) >= max_mp:
			u["mp"] = 0
			_cast_unit_ultimate(key, u, target, _unit_visual_anchor(key), dmg, u_star)

	# 清理死亡敌人
	for i in range(enemies.size() - 1, -1, -1):
		if bool(enemies[i]["dead"]):
			enemies.remove_at(i)

	# 波次结束判定
	if _closing_wave() and not vfx.foes.finishing():
		_finish_wave()

func _ultimate_charge(u: Dictionary) -> int:
	var fusion: Dictionary = u.get("fusion", {})
	return 3 if fusion.get("is_mythic", false) else 4

func _ultimate_source(u: Dictionary) -> String:
	# 普通融合保留原位守卫的奥义。visual_id 只是棋子外观，不能用来推断技能。
	var fusion: Dictionary = u.get("fusion", {})
	var sources: Array = fusion.get("sources", [])
	if not fusion.get("is_mythic", false) and not sources.is_empty():
		return CardData.base_card_id(str(sources[0]))
	return str(u["id"])

func _cast_unit_ultimate(cell: Vector2i, u: Dictionary, target: Dictionary, u_pos: Vector2, base_dmg: float, u_star: int) -> void:
	var uid := _ultimate_source(u)
	var t_pos: Vector2 = target.get("pos", u_pos + Vector2(0, -110.0))
	var boost := 1.35 if u_star >= 3 else (1.18 if u_star >= 2 else 1.0)
	var skill_name := ""
	var skill_col := CardData.COL_GOLD_BRIGHT
	u["flash"] = 1.0
	if sfx != null:
		sfx.play_ultimate(u_star)

	match uid:
		"wolf":
			skill_name = "奥义 · 冰霜狼牙"
			skill_col = CardData.COL_ICE
			if vfx != null:
				vfx.add_frost_burst(t_pos, 118.0 * boost, 0.56)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 125.0 * boost:
					_damage_enemy(e, base_dmg * 1.85, true, uid, u_pos)
					if not bool(e.get("slow_immune", false)):
						e["freeze"] = maxf(float(e["freeze"]), 3.2)
		"eagle":
			skill_name = "奥义 · 天穹雷矢"
			skill_col = CardData.COL_GOLD_FX
			var struck: Array = []
			for _k in range(3):
				var nxt := _find_nearest_excluding(t_pos, 320.0, struck)
				if nxt.is_empty():
					break
				struck.append(nxt)
				_damage_enemy(nxt, base_dmg * 1.75, true, uid, u_pos)
				if vfx != null:
					vfx.add_beam(Vector2(nxt["pos"].x, ROW_YS[0] - 24.0), nxt["pos"], CardData.COL_GOLD_BRIGHT, 0.34, 4.6, true)
					vfx.add_sparks(nxt["pos"], CardData.COL_GOLD_BRIGHT, 12, 90.0, 240.0, 0.32)
		"knight":
			skill_name = "奥义 · 圣盾裁决"
			skill_col = CardData.COL_BRASS_LIGHT
			if vfx != null:
				vfx.add_quake_slam(t_pos, 122.0 * boost, CardData.COL_GOLD_BRIGHT, 0.54)
				vfx.add_blade_arc(u_pos, (t_pos - u_pos).angle(), 92.0 * boost, CardData.COL_GOLD_BRIGHT, 0.34, 2.0)
			_add_shake(0.18, 6.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 125.0 * boost:
					_damage_enemy(e, base_dmg * 1.9, true, uid, u_pos)
					e["root"] = maxf(float(e["root"]), 1.6)
		"owl":
			skill_name = "奥义 · 星羽齐射"
			skill_col = Color(0.70, 0.80, 1.0, 1.0)
			if vfx != null:
				vfx.add_arcane_nova(u_pos, 86.0 * boost, skill_col, 0.48)
			var hits := 0
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and hits < 4:
					hits += 1
					var shot_before := _shot_snapshot(e) if vfx != null else {}
					_damage_enemy(e, base_dmg * 1.65, true, uid, u_pos, false, shot_before)
					if vfx != null:
						vfx.add_projectile(u_pos + Vector2(0, -16.0), e["pos"], skill_col, 0.16, 8.0, "feather", e, shot_before)
		"stag":
			skill_name = "奥义 · 灵鹿圣祝"
			skill_col = Color(0.54, 0.94, 0.72, 1.0)
			hp = mini(_current_max_hp(), hp + 120)
			mana += 1
			if vfx != null:
				vfx.add_arcane_nova(u_pos, 108.0 * boost, skill_col, 0.54)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 115.0:
					_damage_enemy(e, base_dmg * 1.45, true, uid, u_pos)
		"scorpion":
			skill_name = "奥义 · 蚀骨毒雾"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 126.0 * boost, 0.95)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 130.0 * boost:
					_damage_enemy(e, base_dmg * 1.55, true, uid, u_pos)
					e["poison_t"] = maxf(float(e.get("poison_t", 0.0)), 4.5)
					e["poison_dps"] = maxf(float(e.get("poison_dps", 0.0)), base_dmg * 0.55)
					e["poison_source_id"] = uid
		"gargoyle":
			skill_name = "奥义 · 熔岩裂地斩"
			skill_col = CardData.COL_WAX_LIGHT
			if vfx != null:
				vfx.add_blade_arc(u_pos, (t_pos - u_pos).angle(), 98.0 * boost, CardData.COL_WAX_LIGHT, 0.34, 2.1)
				vfx.add_quake_slam(t_pos, 128.0 * boost, CardData.COL_WAX_LIGHT, 0.52)
			_add_shake(0.20, 7.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 132.0 * boost:
					e["vuln"] = maxf(float(e["vuln"]), 1.45)
					_damage_enemy(e, base_dmg * 2.05, true, uid, u_pos)
		"storm_eagle":
			skill_name = "奥义 · 冰雷天罚"
			skill_col = CardData.COL_ICE
			if vfx != null:
				vfx.add_frost_burst(t_pos, 58.0 * boost, 0.37)
			var struck2: Array = []
			for _k2 in range(5):
				var nxt2 := _find_nearest_excluding(t_pos, 380.0, struck2)
				if nxt2.is_empty():
					break
				struck2.append(nxt2)
				_damage_enemy(nxt2, base_dmg * 1.95, true, uid, u_pos)
				if not bool(nxt2.get("slow_immune", false)):
					nxt2["freeze"] = maxf(float(nxt2["freeze"]), 3.0)
				if vfx != null:
					vfx.add_beam(Vector2(nxt2["pos"].x, ROW_YS[0] - 28.0), nxt2["pos"], CardData.COL_GOLD_BRIGHT, 0.36, 4.8, true)
					vfx.add_sparks(nxt2["pos"], CardData.COL_ICE, 12, 95.0, 260.0, 0.36)
			_add_shake(0.22, 7.5)
		"colossus":
			skill_name = "奥义 · 圣殿天震"
			skill_col = CardData.COL_GOLD_BRIGHT
			if vfx != null:
				vfx.add_quake_slam(t_pos, 103.0 * boost, CardData.COL_AMBER, 0.47)
				vfx.add_blade_arc(u_pos, (t_pos - u_pos).angle(), 110.0 * boost, CardData.COL_GOLD_BRIGHT, 0.36, 2.3)
			_add_shake(0.26, 9.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
					_damage_enemy(e, base_dmg * 2.25, true, uid, u_pos)
					e["root"] = maxf(float(e["root"]), 2.0)
		"prophet":
			skill_name = "奥义 · 星界预言"
			skill_col = Color(0.84, 0.72, 1.0, 1.0)
			mana += 2
			if vfx != null:
				vfx.add_arcane_nova(u_pos, 126.0 * boost, skill_col, 0.58)
			var hits2 := 0
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and hits2 < 5:
					hits2 += 1
					var shot_before := _shot_snapshot(e) if vfx != null else {}
					_damage_enemy(e, base_dmg * 1.85, true, uid, u_pos, false, shot_before)
					if vfx != null:
						vfx.add_projectile(u_pos + Vector2(0, -18.0), e["pos"], skill_col, 0.16, 8.8, "feather", e, shot_before)
		"plague_hydra":
			skill_name = "奥义 · 深渊双蛇噬"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 129.0 * boost, 0.63)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 158.0 * boost:
					_damage_enemy(e, base_dmg * 2.0, true, uid, u_pos)
					e["poison_t"] = maxf(float(e.get("poison_t", 0.0)), 5.5)
					e["poison_dps"] = maxf(float(e.get("poison_dps", 0.0)), base_dmg * 0.75)
					e["poison_source_id"] = uid
					e["poison_spread"] = true
		"obsidian_seraph":
			skill_name = "奥义 · 黑曜终焉剑"
			skill_col = CardData.COL_WAX_LIGHT
			if vfx != null:
				vfx.add_cinder_slash(u_pos, t_pos, boost, true)
				vfx.add_sparks(t_pos, CardData.COL_AMBER, 14, 95.0, 240.0, 0.32)
				vfx.add_beam(Vector2(t_pos.x, ROW_YS[0] - 32.0), t_pos, CardData.COL_WAX_LIGHT, 0.38, 6.2, true)
			_add_shake(0.28, 10.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and not _is_lantern_stealthed(e) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
					e["vuln"] = maxf(float(e["vuln"]), 1.55)
					_damage_enemy(e, base_dmg * 2.45, true, uid, u_pos)
		_:
			skill_name = "奥义爆发"
			_damage_enemy(target, base_dmg * 1.8, true, uid, u_pos)

	var codex: Dictionary = CharacterCodex.get_dossier(uid)
	var ult_title := str(codex.get("ult_name", "")) if not codex.is_empty() else ""
	if ult_title != "":
		skill_name = "奥义 · %s" % ult_title
	var is_mythic_ult := uid in ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"] or u_star >= 3
	if is_mythic_ult:
		if vfx != null:
			vfx.add_signature_ult_vfx(uid, u_pos, t_pos, u_star)
		var show_cutin := (not _closing_wave()) and ((not bool(u.get("ult_cutin_shown", false))) or (ult_cutin_cd <= 0.0 and (not _find_active_boss().is_empty() or u_star >= 3)))
		if show_cutin:
			u["ult_cutin_shown"] = true
			ult_cutin_cd = 8.0
			_trigger_hitstop("ascend" if u_star >= 3 else "mythic")
			if vfx != null:
				var true_nm := str(codex.get("true_name", str(CardData.CARDS.get(uid, {}).get("name", uid))))
				var ult_quote := str(codex.get("ult_line", ""))
				vfx.add_ult_cutin(uid, true_nm, ult_title if ult_title != "" else skill_name, ult_quote, skill_col, u_star)
				if not is_dragging and not _is_exit_urgent():
					vfx.trigger_flash(skill_col, 0.20)

	if skill_name != "" and not _closing_wave() and (vfx == null or vfx.ult_cutins.is_empty()):
		_add_floater(u_pos + Vector2(0, -52.0), skill_name, skill_col, 34)

func _perfect_seal_radius() -> float:
	# 经典关的金环在踩格自动引爆前亮起，留出手动引爆的时间，仍在最小暗牌半径内。
	return CELL_W * (0.9 if battle_context == "classic" else 0.58)

func _try_swipe_detonate_at(pos: Vector2) -> bool:
	if phase != Phase.BATTLE:
		return false
	var cell := _pos_to_cell(pos)
	if cell.x < 0 or not _is_road_cell(cell) or not grid_traps.has(cell):
		return false
	var c_pos := _cell_center(cell)
	var best_e: Dictionary = {}
	var best_dist := 99999.0
	for e: Dictionary in enemies:
		if bool(e["dead"]):
			continue
		var d := c_pos.distance_to(e["pos"])
		if d < best_dist:
			best_dist = d
			best_e = e
	# 完美封蜡：金环亮起时手动引爆 -> +35% 伤害、重置连锁、+1 灵气
	var is_perfect := (not best_e.is_empty()) and best_dist <= _perfect_seal_radius()
	if is_perfect:
		mana += 1
		run_perfect_seals += 1
		perfect_seal_stamps.append({
			"pos": c_pos + Vector2(0.0, -44.0),
			"text": "完美封蜡 +1灵",
			"t": 0.95,
			"max_t": 0.95,
		})
		if not reduced_motion:
			_perfect_return_fx.append({
				"from": c_pos,
				"to": Vector2(638.0, 49.0 + _battle_header_y()),
				"t": 0.0,
				"dur": 0.23,
			})
		else:
			_mana_icon_flash_t = 1.0
		if grimoire_fx != null and not reduced_motion:
			grimoire_fx.emit_card_dust(c_pos, CardData.COL_GOLD_BRIGHT, 14, 85.0, 220.0, 0.48)
		if battle_context == "classic":
			var path := Eclipse.shortcut(wave)
			if not path.is_empty() and cell == U_ROAD_CELLS[int(path.entry)]:
				var sealed_count := Eclipse.seal_shortcut(spawn_queue, enemies)
				if sealed_count > 0:
					_add_floater(c_pos + Vector2(0, -80), "%s已封 · %d只绕行" % [path.name, sealed_count], Eclipse.PORTAL_COLOR, 21)
					if vfx != null:
						vfx.add_ring(c_pos, 66, 5, Eclipse.PORTAL_COLOR, 0.35, 3.2)
		_trigger_trap(cell, best_e, Vector2.ZERO, 1.35)
		chain_decay_timer = 3.2
	else:
		_trigger_trap(cell, best_e, Vector2.ZERO, 1.0)
	return true

func _trigger_trap(cell: Vector2i, trigger_enemy: Dictionary, source_pos := Vector2.ZERO, perfect_mult: float = 1.0) -> void:
	if not grid_traps.has(cell):
		return
	var tr: Dictionary = grid_traps[cell]
	var tid: String = tr["id"]
	grid_traps.erase(cell)

	chain_count += 1
	max_chain = maxi(max_chain, chain_count)
	var trigger_chain := chain_count
	chain_decay_timer = 2.8
	var mult := (1.0 + float(chain_count - 1) * chain_bonus_mult) * perfect_mult
	var data: Dictionary = _card_def(tid)
	var base_tid := CardData.base_card_id(tid)
	var base_dmg := float(data["dmg"]) * _adventure_damage_mult()
	var trap_rad_cells := float(data.get("radius_cells", 1.10))
	var c_pos := _cell_center(cell)
	var parent := source_pos if source_pos != Vector2.ZERO else last_trap_pos
	var lag := minf(0.135, flip_fx.size() * 0.045)
	if vfx != null and trigger_chain >= 2 and parent != Vector2.ZERO and parent.distance_to(c_pos) > 10.0:
		vfx.add_chain_link(parent, c_pos, 0.34)
	last_trap_pos = c_pos

	for fi in range(floaters.size() - 1, -1, -1):
		if str(floaters[fi]["text"]) == "已盖牌" and floaters[fi]["pos"].distance_to(c_pos) < 80.0:
			floaters.remove_at(fi)

	flip_fx.append({
		"pos": c_pos, "t": 0.44 + lag, "max_t": 0.44,
		"id": base_tid, "name": data["name"], "roman": data.get("roman", ""), "chain": trigger_chain,
	})
	if trigger_chain >= 3:
		_trigger_hitstop("chain")
	if vfx != null:
		vfx.add_decal(c_pos, 38.0, Color(CardData.COL_WAX, 0.31), 0.68)
		if trigger_chain >= 2:
			vfx.add_chain_stamp(trigger_chain, mult)
	if sfx != null:
		sfx.play_chain(trigger_chain)

	if relics.has("eye"):
		mana += 1
		_pulse_relic("eye", c_pos)

	# 星界先知被动：翻牌射出双金箭
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var extra_bolts: int = int(_unit_stats(u).get("on_flip_bolts", 0))
		if extra_bolts > 0:
			u["kick"] = 1.0
			for _b in range(extra_bolts):
				var tgt := _find_target(_cell_center(key), 999.0)
				if not tgt.is_empty():
					var prev_tgt_hp := float(tgt.get("hp", 0.0))
					var tgt_alive := not bool(tgt.get("dead", false))
					_damage_enemy(tgt, 52.0 * mult * _unit_dmg_mult(u), true, str(u.get("id", "prophet")), _unit_visual_anchor(key))
					var hit_landed := tgt_alive and float(tgt.get("hp", prev_tgt_hp)) < prev_tgt_hp
					if _is_vera_gate_battle() and hit_landed:
						_check_vera_prophet_echo_hit(u, true)
					if vfx != null:
						u["recoil"] = _cell_center(key).direction_to(tgt.pos) * 8.0
						vfx.add_beam(_unit_visual_anchor(key), tgt.pos, CardData.COL_GOLD_BRIGHT, 0.26, 3.6, true)

	# 秘银沙漏：首张盖卡双发
	var times := 1
	if perfect_mult > 1.0 and _has_resonance("烬火"):
		times += 1
	if relics.has("hourglass") and not hourglass_used_this_wave:
		hourglass_used_this_wave = true
		times += 1
		_pulse_relic("hourglass", c_pos)

	# 只计算实际命中该首领的暗牌。沙漏双发和连锁不会额外获得手动完美奖励。
	if battle_context == "classic" and wave in CardData.BOSS_WAVES:
		for boss: Dictionary in enemies:
			if int(boss.get("armor_left", 0)) > 0 and not boss["dead"] and boss["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
				_break_boss_armor(boss, int(boss.armor_left) if perfect_mult > 1.0 else 1)

	for _r in range(times):
		match base_tid:
			"spike_trap":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						e["root"] = 2.0
						e["vuln"] = 1.35
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
			"eclipse_mirror":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						var ekind := str(e.get("kind", ""))
						var is_boss_e: bool = (ekind == "boss" or ekind == "boss_final")
						var knock_px := 95.0 if is_boss_e else 210.0
						var nprog := maxf(0.0, float(e.get("road_prog", 0.0)) - knock_px / CELL_H)
						e["road_prog"] = nprog
						e["pos"] = _road_pos_at_progress(nprog, float(e.get("lane_jitter", 0.0)))
						if is_boss_e:
							e["vuln"] = maxf(float(e["vuln"]), 1.25)
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.28, 3.8, true)
			"chain_fuse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
				var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
				for d: Vector2i in dirs:
					var nc := cell + d
					if grid_traps.has(nc):
						_trigger_trap(nc, trigger_enemy, c_pos)
			"chalice_doom":
				var chalice_kills := 0
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
						if bool(e["dead"]):
							chalice_kills += 1
				if chalice_kills > 0:
					var mana_back := mini(2, chalice_kills)
					mana += mana_back
					_add_floater(c_pos + Vector2(0, -68), "亡语圣杯 · +%d 灵气" % mana_back, CardData.COL_GOLD_BRIGHT, 20)
			"blood_altar":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
				hp = mini(_current_max_hp(), hp + (200 if CardData.is_upgraded_id(tid) else 150))
				_add_floater(c_pos + Vector2(0, -68), "+%d 道心" % (200 if CardData.is_upgraded_id(tid) else 150), CardData.COL_WAX_LIGHT, 21)
			"time_snare":
				if vfx != null:
					vfx.add_ring(c_pos, 16.0, CELL_W * trap_rad_cells, CardData.COL_ICE, 0.42, 3.8)
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						e["root"] = maxf(float(e["root"]), 3.2 if CardData.is_upgraded_id(tid) else 2.6)
						if not bool(e.get("slow_immune", false)):
							e["freeze"] = maxf(float(e["freeze"]), 3.2 if CardData.is_upgraded_id(tid) else 2.6)
						e["vuln"] = maxf(float(e["vuln"]), 1.25)
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
			"mirror_curse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_reveal_lantern_raider(e, "trap")
						var pct_dmg := minf(420.0, float(e["hp"]) * (0.28 if CardData.is_upgraded_id(tid) else 0.22) * mult)
						_damage_enemy(e, maxf(base_dmg * mult, pct_dmg), true, base_tid, c_pos)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.26, 3.6, true)

	# 双匙印：连锁>=3 全屏落雷（不误破雾中窃灯猎犬）
	if relics.has("keys") and trigger_chain >= 3:
		_pulse_relic("keys", GRID_RECT.get_center())
		for e: Dictionary in enemies:
			if not bool(e["dead"]) and not _is_lantern_stealthed(e):
				_damage_enemy(e, 95.0 * mult, true, "keys")
				if vfx != null:
					vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 40.0), e["pos"], CardData.COL_GOLD_BRIGHT, 0.34, 4.5, true)
					vfx.add_ring(e["pos"], 8.0, 52.0, CardData.COL_GOLD_BRIGHT, 0.30, 3.2)

func _shot_snapshot(e: Dictionary) -> Dictionary:
	return {"hp": e.hp, "freeze": e.get("freeze", 0.0), "poison_t": e.get("poison_t", 0.0),
		"flash": e.get("flash", 0.0), "armor_left": e.get("armor_left", 0), "cast_state": e.get("cast_state", ""),
		"cast_left": e.get("cast_left", 0.0), "vuln": e.get("vuln", 1.0)}

func _break_boss_armor(e: Dictionary, layers: int) -> void:
	_draw_armor_hit(e, _remove_armor(e, layers))

func _remove_armor(e: Dictionary, layers: int) -> Dictionary:
	var left := maxi(0, int(e["armor_left"]) - layers)
	e["armor_left"] = left
	var stopped := left == 0 and Eclipse.tick_cast(e, 0.0) == "interrupted"
	return {"left": left, "layers": layers, "stopped": stopped}

func _draw_armor_hit(e: Dictionary, crack: Dictionary) -> void:
	var left := int(crack.left)
	var layers := int(crack.layers)
	var stopped := bool(crack.stopped)
	var pos: Vector2 = e["pos"]
	_add_floater(pos + Vector2(0, -58), ("打断 · " + str(e.cast_name) if stopped else "破甲！") if left == 0 else "护甲 −%d" % layers, CardData.COL_GOLD_BRIGHT, 24 if left == 0 else 17)
	if vfx != null:
		vfx.add_ring(pos, 10.0, 76.0 if left == 0 else 38.0, CardData.COL_GOLD_BRIGHT, 0.32, 3.0)
		if left == 0:
			vfx.add_sparks(pos, CardData.COL_GOLD_BRIGHT, 14, 65.0, 180.0, 0.35)

func _on_projectile_contact(e: Dictionary, before: Dictionary) -> void:
	if before.has("crack"):
		_draw_armor_hit(e, before.crack)
	if before.has("impact"):
		_play_contact(e, before.impact)

func _play_contact(e: Dictionary, impact: Dictionary) -> void:
	if impact.stop != "" and not reduced_motion:
		_trigger_hitstop(impact.stop)
	if impact.warning:
		if vfx != null:
			vfx.trigger_boss_phase_warning(e.pos)
		if sfx != null:
			sfx.play_boss_warning()
		_add_floater(e.pos + Vector2(0, -84), "妖王半血", CardData.COL_WAX_LIGHT, 20)
	if impact.fatal:
		if sfx != null:
			sfx.play_enemy_kill()
		if vfx != null and not reduced_motion:
			vfx.add_death_burst(e.pos, impact.boss)

func _damage_enemy(e: Dictionary, raw_dmg: float, from_trap: bool, source_id: String = "", origin := Vector2.INF, periodic := false, shot: Dictionary = {}) -> void:
	if bool(e["dead"]):
		return
	if _is_lantern_stealthed(e):
		var src_base: String = CardData.base_card_id(source_id)
		var src_type: int = int(CardData.CARDS.get(src_base, {}).get("type", -1)) if CardData.has_card(src_base) else -1
		if LanternDefenseScript.can_card_type_break_fog(src_type):
			_reveal_lantern_raider(e, "trap" if src_type == CardData.CardType.TRAP else "spell")
		else:
			return
	var dmg := raw_dmg * float(e["vuln"])
	if int(e.get("armor_left", 0)) > 0:
		dmg *= ARMORED_DAMAGE_SCALE
	run_max_chain_dmg = maxi(run_max_chain_dmg, int(roundf(dmg)))
	var source := source_id if source_id != "" else "unknown"
	damage_by_guard[source] = float(damage_by_guard.get(source, 0.0)) + maxf(0.0, dmg)
	var previous_hp := float(e["hp"])
	e["hp"] = float(e["hp"]) - dmg
	if not periodic:
		e["flash"] = 1.0
	var damage_kind := "execute" if float(e["hp"]) <= 0.0 else ("chain" if from_trap else ("crit" if float(e.get("vuln", 1.0)) > 1.05 or dmg >= 60.0 else "normal"))
	if vfx != null and (not periodic or damage_kind == "execute"):
		vfx.foes.impact(e, origin, source, damage_kind != "normal", damage_kind == "execute")
	if from_trap or dmg >= 36.0:
		_add_damage_floater(e, dmg, damage_kind)
	var boss_hit := str(e.kind) in ["boss", "boss_final"]
	var warning := boss_hit and not bool(e.get("boss_half_warned", false)) and previous_hp > float(e.max_hp) * 0.5 and float(e.hp) <= float(e.max_hp) * 0.5
	if warning:
		e["boss_half_warned"] = true
	var stop := ""
	if from_trap and chain_count >= 3:
		stop = "chain"
	elif damage_kind == "execute" or damage_kind == "crit":
		stop = "crit"
	var fatal := damage_kind == "execute"
	if fatal and boss_hit:
		stop = "boss_kill"
	# 留下发射时的反馈参数。实际扣血、击杀归属和奖励仍在这一帧只结算一次。
	if fatal or warning or stop != "":
		var impact := {"fatal": fatal, "warning": warning and not fatal, "boss": boss_hit, "stop": stop}
		if shot.is_empty():
			_play_contact(e, impact)
		else:
			shot.impact = impact
	# 影魅分身半血分裂：拆出 1 只小型高速分身（保留本体 road_prog，补齐 poison_t 等字段防瞬移/报错）
	if e["kind"] == "wraith" and not bool(e.get("split_done", false)) and float(e["hp"]) > 0.0 and float(e["hp"]) <= float(e["max_hp"]) * 0.50:
		e["split_done"] = true
		e["scale_extra"] = 0.78
		var clone_prog: float = float(e.get("road_prog", 0.0))
		var clone_jit: float = clampf(float(e.get("lane_jitter", 0.0)) + (12.0 if rng.randf() < 0.5 else -12.0), -14.0, 14.0)
		var clone_pos: Vector2 = _road_pos_at_progress(clone_prog, clone_jit)
		var clone_hp := maxf(32.0, float(e["hp"]))
		enemies.append({
			"kind": "wraith", "col": int(e.get("col", 0)),
			"road_prog": clone_prog, "lane_jitter": clone_jit, "pos": clone_pos,
			"hp": clone_hp, "max_hp": clone_hp, "speed": float(e["speed"]) * 1.15,
			"dmg": 150, "slow_immune": false, "slow_pct": 0.45, "block_tick": 0.0,
			"haste_t": 0.0, "split_done": true, "scale_extra": 0.74,
			"flash": 0.6, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
			"poison_t": 0.0, "poison_dps": 0.0, "poison_spread": false, "poison_tick": 0.0,
			"wobble": rng.randf() * TAU, "dash_t": 1.0, "dead": false, "boss_half_warned": false,
		})
		if vfx != null:
			vfx.add_beam(e["pos"], clone_pos, CardData.COL_STORM, 0.28, 3.0, true)
			vfx.add_ring(clone_pos, 8.0, 48.0, CardData.COL_STORM, 0.30, 2.8)
		_add_floater(e["pos"] + Vector2(0, -40), "影魅分裂!", CardData.COL_STORM, 18)
	if float(e["hp"]) <= 0.0:
		e["dead"] = true
		total_kills += 1
		kills_by_guard[source] = int(kills_by_guard.get(source, 0)) + 1
		if LanternDefenseScript.is_enemy_raider(e):
			_on_lantern_raider_intercepted(e)
		var is_boss: bool = (e["kind"] == "boss" or e["kind"] == "boss_final")
		var dust_gain := 55 if is_boss else (18 if (e["kind"] == "golem" or e["kind"] == "acolyte" or e["kind"] == "wraith") else 8)
		if is_boss and boss_wager_resolved_wave == wave:
			if boss_wager_tier == 1:
				dust_gain = int(roundf(float(dust_gain) * 1.5))
			elif boss_wager_tier == 2:
				dust_gain = dust_gain * 2 + 65
				_show_toast("第零豪赌兑现：星屑翻倍 + 额外神兽星尘！")
		stardust += dust_gain
		# 蚀毒多头蛇剧毒传染：宿敌毙命时向周边扩散剧毒
		if bool(e.get("poison_spread", false)) and float(e.get("poison_t", 0.0)) > 0.0:
			var spread_cnt := 0
			for ally: Dictionary in enemies:
				if ally != e and not bool(ally["dead"]) and not _is_lantern_stealthed(ally) and ally["pos"].distance_to(e["pos"]) <= 220.0:
					ally["poison_t"] = maxf(float(ally.get("poison_t", 0.0)), 3.2)
					ally["poison_dps"] = maxf(float(ally.get("poison_dps", 0.0)), float(e.get("poison_dps", 24.0)))
					ally["poison_spread"] = true
					spread_cnt += 1
			if spread_cnt > 0:
				if vfx != null:
					vfx.add_ring(e["pos"], 10.0, 140.0, CardData.COL_POISON, 0.38, 3.6)
				_add_floater(e["pos"] + Vector2(0, -32), "蚀毒传染!", CardData.COL_POISON, 18)
		# 焚咒侍从亡语：为周边妖物施加 2.4 秒狂热加速
		if e["kind"] == "acolyte":
			var boosted := 0
			for ally: Dictionary in enemies:
				if ally != e and not bool(ally["dead"]) and not _is_lantern_stealthed(ally) and ally["pos"].distance_to(e["pos"]) <= 260.0:
					ally["haste_t"] = maxf(float(ally.get("haste_t", 0.0)), 2.4)
					boosted += 1
			if boosted > 0:
				if vfx != null:
					vfx.add_ring(e["pos"], 12.0, 160.0, CardData.COL_WAX_LIGHT, 0.42, 4.2)
				_add_floater(e["pos"] + Vector2(0, -34), "焚咒狂热!", CardData.COL_WAX_LIGHT, 19)
		# 圣器「噬魂血刃」击杀回道心触发
		if source != "unknown":
			for u_cell: Vector2i in grid_units.keys():
				var gu: Dictionary = grid_units[u_cell]
				if str(gu.get("id", "")) == source:
					var life_gain := int(_unit_stats(gu).get("life_on_kill", 0))
					if life_gain > 0:
						hp = mini(_current_max_hp(), hp + life_gain)
						break
		var cell := _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tid: String = grid_traps[cell]["id"]
			if str(_card_def(tid).get("trigger", "")) == "death":
				_trigger_trap(cell, e)

func _take_core_damage(amount: int) -> void:
	hp -= amount
	_add_shake(0.28, 10.0)
	if vfx != null:
		vfx.trigger_flash(CardData.COL_WAX_LIGHT, 0.24)
	if sfx != null:
		sfx.play_core_hit()
	_add_floater(Vector2(VIEW_W * 0.5, ROW_YS[ROWS] - 18.0), "-%d 道心" % amount, CardData.COL_WAX_LIGHT, 30)
	if hp <= 0:
		if _is_vera_gate_battle():
			if _vera_end_modal.is_empty():
				_vera_gate_defeat()
			return
		if _is_ash_bridge_battle():
			if _vera_end_modal.is_empty():
				_ash_bridge_defeat()
			return
		if relics.has("bell") and not bell_used:
			bell_used = true
			hp = 1200
			bell_slowmo_elapsed = 0.0
			Engine.time_scale = 0.25
			_pulse_relic("bell", GRID_RECT.get_center())
			if sfx != null:
				sfx.play_bell_clutch()
			for e: Dictionary in enemies:
				e["dead"] = true
				if vfx != null:
					vfx.foes.impact(e, GRID_RECT.get_center(), "bell", true, true)
			if vfx != null:
				vfx.add_ring(Vector2(VIEW_W * 0.5, VIEW_H * 0.5), 24.0, 360.0, CardData.COL_GOLD_BRIGHT, 0.45, 5.6)
			_show_toast("黑金金钟发动！免死并震退全屏妖物")
		else:
			_enter_defeat_report()

func _finish_wave() -> void:
	if _is_vera_gate_battle():
		_finish_vera_gate_wave()
		return
	if _is_ash_bridge_battle():
		_try_grant_lantern_reward()
		_finish_ash_bridge_wave()
		return
	_try_grant_lantern_reward()
	if wave >= MAX_WAVES:
		if CardData.BOSS_INTRO_STORY.has(10):
			var n10 := str(CardData.BOSS_INTRO_STORY[10]["note"])
			if not unlocked_notes.has(n10):
				unlocked_notes.append(n10)
		unlocked_calamity = maxi(unlocked_calamity, calamity_level + 1)
		_save_meta_save()
		_clear_run_save()
		_enter_true_ending()
		if sfx != null:
			sfx.play_fusion()
		return
	if sfx != null:
		sfx.play_wave_clear()
	var bonus_mana := 0
	for key: Vector2i in grid_units.keys():
		bonus_mana += int(_unit_stats(grid_units[key]).get("mana_gen", 0))
	if relics.has("compass"):
		bonus_mana += 2
	if relics.has("chalice"):
		hp = mini(MAX_HP, hp + 400)
		_add_floater(Vector2(VIEW_W * 0.5, 220.0), "圣血圣杯 · +400 道心", CardData.COL_GOLD_BRIGHT, 21)
	mana += max_mana_per_wave + bonus_mana
	chain_bonus_mult = 0.5
	chain_count = 0
	hourglass_used_this_wave = false
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	codex_open = false
	tutorial_step = 3

	if wave == 3 or wave == 5 or wave == 8:
		if CardData.BOSS_INTRO_STORY.has(wave):
			var b_note := str(CardData.BOSS_INTRO_STORY[wave]["note"])
			if not unlocked_notes.has(b_note):
				unlocked_notes.append(b_note)
		if relics.size() < MAX_RELICS:
			var pool: Array[String] = []
			for r_id: String in CardData.RELICS.keys():
				if not relics.has(r_id):
					pool.append(r_id)
			_shuffle_strings(pool)
			relic_rerolled = false
			relic_choices = Eclipse.draft(pool)
			if relic_choices.size() > 0:
				pending_card_pick_after_relic = true
				_enter_relic_pick()
				_show_toast("妖王已伏，选一道赐福")
				_save_run_checkpoint()
				return
		else:
			stardust += 120
			mana += 2
			_add_floater(Vector2(VIEW_W * 0.5, 420.0), "赐福已满 · 星屑 +120  灵气 +2", CardData.COL_GOLD_BRIGHT, 24)

	_enter_card_pick("第 %d 波捷报 · 灵气 +%d，请择 1 张牌入库" % [wave, max_mana_per_wave + bonus_mana])

func _enter_card_pick(msg: String) -> void:
	_prepare_card_choices()
	card_pick_anim.clear()
	for i in range(card_choices.size()):
		card_pick_anim.append({
			"delay": 0.0 if reduced_motion else float(i) * 0.14,
			"t": 0.0,
			"dur": CardDealMotion.REDUCED_FADE_SEC if reduced_motion else 0.48,
			"yaw_deg": 180.0 if reduced_motion else 0.0,
			"flip_t": 1.0 if reduced_motion else 0.0,
			"sheen_t": 0.0,
			"sheen_fired": reduced_motion,
			"sound_played": false,
			"brush_played": reduced_motion,
		})
	_card_pick_guard_ms = Time.get_ticks_msec() + 160
	_card_pick_committing = false
	_card_pick_chosen_idx = -1
	_card_pick_commit_t = 0.0
	_card_pick_skipping = false
	_card_pick_skip_t = 0.0
	phase = Phase.CARD_PICK
	hover_pick_idx = -1
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	_show_toast(msg)
	_save_run_checkpoint()

func _is_pick_card_settled(idx: int) -> bool:
	if idx < 0 or idx >= card_choices.size():
		return false
	if idx >= card_pick_anim.size():
		return true
	var a: Dictionary = card_pick_anim[idx]
	return float(a.get("delay", 0.0)) <= 0.0 and float(a.get("t", 1.0)) >= float(a.get("dur", 0.48))

func _update_card_pick_anim(delta: float) -> void:
	if phase != Phase.CARD_PICK or _is_curtain_blocking():
		return
	if _card_pick_committing or _card_pick_skipping:
		return
	for i in range(card_pick_anim.size()):
		var a: Dictionary = card_pick_anim[i]
		var dl := float(a["delay"])
		if dl > 0.0:
			a["delay"] = maxf(0.0, dl - delta)
			continue
		var t := float(a["t"])
		var dur := float(a["dur"])
		if t < dur:
			if not bool(a["sound_played"]):
				a["sound_played"] = true
				if sfx != null:
					sfx.play_card_deal(i)
			t = minf(dur, t + delta)
			a["t"] = t
			var pose := CardDealMotion.eval_card_pick_reveal_pose(i, Vector2(VIEW_W * 0.5, 790.0), Vector2(VIEW_W * 0.5, 620.0), 0.0, t, dur, reduced_motion)
			var yaw := float(pose["yaw_deg"])
			a["yaw_deg"] = yaw
			a["flip_t"] = yaw / 180.0
			if yaw >= 90.0 and not bool(a.get("brush_played", false)):
				a["brush_played"] = true
				if sfx != null:
					sfx.play_card_flip_brush(i)
			if t >= dur and not bool(a["sheen_fired"]):
				a["sheen_fired"] = true
				# 仅在有真实协同时补一次牌肩窄光
				if i < card_choices.size() and not _get_card_radar_badges(card_choices[i]).is_empty():
					a["sheen_t"] = 1.0
		else:
			a["yaw_deg"] = 180.0
			a["flip_t"] = 1.0
		a["sheen_t"] = maxf(0.0, float(a["sheen_t"]) - delta * 1.9)

func _prepare_card_choices() -> void:
	card_choices.clear()
	var unit_pool: Array[String] = []
	var non_unit_pool: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if int(CardData.CARDS[cid]["type"]) == CardData.CardType.UNIT:
			unit_pool.append(cid)
		else:
			non_unit_pool.append(cid)
	_shuffle_strings(unit_pool)
	_shuffle_strings(non_unit_pool)
	if unit_pool.size() > 0:
		card_choices.append(unit_pool[0])
	if non_unit_pool.size() > 0:
		card_choices.append(non_unit_pool[0])
	var rest: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if not card_choices.has(cid):
			rest.append(cid)
	_shuffle_strings(rest)
	while card_choices.size() < 3 and rest.size() > 0:
		card_choices.append(rest.pop_back())
	_shuffle_strings(card_choices)

func _advance_to_next_wave(msg: String) -> void:
	wave += 1
	hover_pick_idx = -1
	_reset_prep_tactical_charges()
	_refresh_wave_preview()
	pending_wave_draw = 3 if relics.has("compass") else 2
	if wave == 3 or wave == 7:
		_open_event_node()
		return
	if wave == 5 or wave == 8:
		_open_workshop()
		return
	_open_chapter_or_prep(msg)

func _flush_pending_wave_draw() -> void:
	if pending_wave_draw > 0:
		var n := pending_wave_draw
		pending_wave_draw = 0
		_draw_cards(n)
		if hand.size() > 0:
			hand_target_scroll = float(hand.size() - 1)

func _refresh_wave_preview() -> void:
	if _is_ash_bridge_battle():
		wave_preview_is_boss = false
		wave_preview_lanes = AshBridgeScript.wave_preview_lanes(wave)
		wave_preview_text = AshBridgeScript.wave_preview_text(wave)
		if phase != Phase.BATTLE:
			lantern_state = LanternDefenseScript.make_wave_state("ash_bridge", wave, wave < AshBridgeScript.MAX_WAVES)
		return
	if _is_vera_gate_battle():
		var vlist := VeraEncounterScript.get_gate_wave_enemies(wave)
		wave_preview_is_boss = false
		wave_preview_lanes.clear()
		for k in range(mini(5, vlist.size())):
			var vln := (wave * 2 + k) % COLS
			if not wave_preview_lanes.has(vln):
				wave_preview_lanes.append(vln)
		wave_preview_text = VeraEncounterScript.wave_preview_text(wave)
		lantern_state = LanternDefenseScript.make_empty_state()
		return
	wave_preview_is_boss = CardData.BOSS_WAVES.has(wave)
	# 经典模式消除误导的顶部假 5 列预测：真实进路只有左上裂隙与雾门
	wave_preview_lanes.clear()
	wave_preview_text = _boss_title() if wave_preview_is_boss else "第 %d 波" % wave
	if phase != Phase.BATTLE:
		lantern_state = LanternDefenseScript.make_wave_state("classic", wave, wave < MAX_WAVES)

func _shuffle_strings(arr: Array[String]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

func _start_wave() -> void:
	if phase != Phase.PREP:
		return
	if _is_vera_gate_battle():
		_start_vera_gate_wave()
		return
	if _is_ash_bridge_battle():
		_start_ash_bridge_wave()
		return
	codex_open = false
	tutorial_step = 3
	_cancel_prep_tactical_mode()
	if wave == 1:
		_complete_interactive_tutorial()
	phase = Phase.BATTLE
	selected_hand_idx = -1
	ult_cutin_cd = 0.0
	wave_timer = 0.0
	spawn_queue = CardData.get_wave_enemies(wave)
	if calamity_level > 0:
		var cal_mult := 1.0 + float(calamity_level) * 0.22
		for c_item: Dictionary in spawn_queue:
			c_item["hp"] = float(c_item["hp"]) * cal_mult
	if wave_preview_is_boss and boss_wager_resolved_wave == wave and boss_wager_tier > 0:
		var w_hp := 1.20 if boss_wager_tier == 1 else 1.15
		var w_spd := 1.0 if boss_wager_tier == 1 else 1.35
		for w_item: Dictionary in spawn_queue:
			w_item["hp"] = float(w_item["hp"]) * w_hp
			if w_spd > 1.0:
				w_item["speed"] = float(w_item.get("speed", 48.0)) * w_spd
	LanternDefenseScript.apply_classic_wave_raiders(spawn_queue, wave)
	Eclipse.mark_runners(spawn_queue, wave)
	var route := Eclipse.shortcut(wave)
	if not route.is_empty() and wave in CardData.BOSS_WAVES:
		for actor in spawn_queue:
			if actor.kind in ["boss", "boss_final"]:
				actor["boss_arrival"] = int(route.exit)
	lantern_state = LanternDefenseScript.make_wave_state("classic", wave, wave < MAX_WAVES)
	var lane_bag: Array[int] = []
	for item: Dictionary in spawn_queue:
		if bool(item.get(LanternDefenseScript.KEY_IS_RAIDER, false)):
			continue
		var k_kind: String = str(item.get("kind", ""))
		if k_kind == "boss" or k_kind == "boss_final":
			item["col"] = rng.randi_range(1, COLS - 2)
		else:
			var v_slot := int(item.get("volley_slot", 0))
			if v_slot == 0 or lane_bag.is_empty():
				lane_bag = [0, 1, 2, 3, 4]
				for li in range(lane_bag.size() - 1, 0, -1):
					var lj := rng.randi_range(0, li)
					var ltmp := lane_bag[li]
					lane_bag[li] = lane_bag[lj]
					lane_bag[lj] = ltmp
			item["col"] = lane_bag.pop_back()
	if vfx != null:
		vfx.add_banner("第 %d 波" % wave, "", CardData.COL_WAX_LIGHT if CardData.BOSS_WAVES.has(wave) else CardData.COL_UI_PRIMARY, 1.15)
	toast_timer = 0.0
	_save_run_checkpoint()

func _draw_cards(count: int) -> int:
	var drawn := 0
	var start_pt := _battle_button(BTN_DRAW).get_center()
	var newly_drawn_indices: Array[int] = []
	_deal_batch_id += 1
	var batch_id := _deal_batch_id
	for _i in range(count):
		if hand.size() >= MAX_HAND:
			break
		if draw_pile.is_empty():
			if not discard_pile.is_empty():
				draw_pile.assign(discard_pile)
				discard_pile.clear()
				_shuffle_strings(draw_pile)
				_show_toast("牌库已重洗（%d 张）" % draw_pile.size())
			else:
				if _is_adventure_battle():
					break
				var fallback: String = CardData.DRAW_POOL[rng.randi_range(0, CardData.DRAW_POOL.size() - 1)]
				draw_pile.append(fallback)
		var cid: String = draw_pile.pop_back()
		hand.append(cid)
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_mark_discovered(cid, false)
		newly_drawn_indices.append(hand.size() - 1)
		drawn += 1
	# 平时补牌沿用 95 ms 错峰，仅对新增牌调用发牌入场，原有手牌保持静止不跟着转
	for di in range(newly_drawn_indices.size()):
		var h_idx := newly_drawn_indices[di]
		_enqueue_hand_deal(h_idx, start_pt, float(di) * 0.095, 0.36, batch_id, di == newly_drawn_indices.size() - 1)
	if drawn > 0:
		draw_btn_pulse = 1.0
	return drawn

func _enqueue_play_fly(cid: String, mode: String, from_pos: Vector2, to_pos: Vector2, dur: float) -> void:
	play_fly_fx.append({
		"id": cid, "mode": mode, "from": from_pos, "to": to_pos,
		"t": 0.0, "dur": dur,
	})
	if grimoire_fx != null:
		if mode == "spell":
			var sp_col := CardData.COL_WAX_LIGHT if cid == "soul_harvest" or cid == "trap_echo" else (CardData.COL_STORM if cid == "draw_tome" else CardData.COL_GOLD_BRIGHT)
			grimoire_fx.spawn_spell_ritual(to_pos, sp_col, dur)
		elif mode == "trap":
			grimoire_fx.emit_card_dust(from_pos, CardData.COL_WAX_LIGHT, 8, 45.0, 140.0, 0.44)
		else:
			grimoire_fx.emit_card_dust(from_pos, CardData.COL_GOLD_BRIGHT if mode == "fusion" else CardData.COL_GOLD_FX, 10 if mode == "fusion" else 6, 48.0, 150.0, 0.45)

func _consume_hand_card(idx: int) -> Vector2:
	var origin := _last_play_origin
	if origin == Vector2.ZERO:
		if idx < hand_anim.size() and hand_anim[idx].has("pos"):
			origin = hand_anim[idx]["pos"]
		else:
			origin = _hand_card_rect(idx).get_center()
	_last_play_origin = Vector2.ZERO
	hand.remove_at(idx)
	if idx < hand_lift.size():
		hand_lift.remove_at(idx)
	if idx < hand_lift_velocity.size():
		hand_lift_velocity.remove_at(idx)
	if idx < hand_anim.size():
		hand_anim.remove_at(idx)
	return origin

func _try_play_card(idx: int, cell: Vector2i) -> void:
	if _closing_wave():
		return
	if idx < 0 or idx >= hand.size():
		_last_play_origin = Vector2.ZERO
		_last_play_from_drag = false
		return
	var cid: String = hand[idx]
	var data: Dictionary = _card_def(cid)
	var base_cid := CardData.base_card_id(cid)
	var is_up := CardData.is_upgraded_id(cid)
	var cost: int = int(data["cost"])
	var reject_anchor := _cell_center(cell) if cell.x >= 0 else _hand_anim_rect(idx).get_center()
	if mana < cost:
		_last_play_origin = Vector2.ZERO
		_last_play_from_drag = false
		_trigger_reject_feedback(_hand_anim_rect(idx).get_center(), 68.0, "需 %d · 现有 %d" % [cost, mana])
		return

	var from_drag := _last_play_from_drag
	_last_play_from_drag = false
	var ctype: int = int(data["type"])
	if ctype == CardData.CardType.WEAPON:
		if not grid_units.has(cell):
			_last_play_origin = Vector2.ZERO
			_trigger_reject_feedback(reject_anchor, 64.0, "需瞄准场上守卫")
			return
		var target_u: Dictionary = grid_units[cell]
		var eq_list: Array = target_u.get("weapons", [])
		if eq_list.size() >= CardData.MAX_EQUIP_WEAPONS:
			_last_play_origin = Vector2.ZERO
			_trigger_reject_feedback(reject_anchor, 64.0, "圣器槽已满（%d/%d）" % [eq_list.size(), CardData.MAX_EQUIP_WEAPONS])
			return
		_clear_reject_feedback()
		mana -= cost
		var origin_w := _consume_hand_card(idx)
		selected_hand_idx = -1
		eq_list.append(cid)
		target_u["weapons"] = eq_list
		target_u["flash"] = 1.0
		var cc_w := _cell_center(cell)
		_enqueue_play_fly(cid, "fusion", origin_w, cc_w, 0.18 if from_drag else 0.25)
		if vfx != null:
			vfx.add_card_slam(cc_w, data.get("color", CardData.COL_GOLD_BRIGHT))
			vfx.add_sparks(cc_w, CardData.COL_GOLD_BRIGHT, 16, 70.0, 220.0, 0.40)
		if grimoire_fx != null:
			grimoire_fx.emit_card_dust(cc_w, data.get("color", CardData.COL_GOLD_BRIGHT), 14, 65.0, 190.0, 0.52)
		_add_floater(cc_w + Vector2(0.0, -56.0), "武装 · %s!" % str(data["name"]), CardData.COL_GOLD_BRIGHT, 28)
		_show_toast("【%s】已装备圣器【%s】" % [_unit_display_name(target_u), str(data["name"])])
		if sfx != null:
			sfx.play_fusion()
		_save_run_checkpoint()
		return

	if ctype == CardData.CardType.UNIT:
		if not _is_altar_cell(cell):
			_last_play_origin = Vector2.ZERO
			_trigger_reject_feedback(reject_anchor, 64.0, "仅可放于 3×5 内坛")
			return
		var card_tier := int(data.get("tier", 1))
		if not grid_units.has(cell):
			_clear_reject_feedback()
			mana -= cost
			var origin := _consume_hand_card(idx)
			discard_pile.append(cid)
			selected_hand_idx = -1
			var fly_dur := 0.16 if from_drag else 0.25
			_enqueue_play_fly(cid, "fusion" if card_tier >= 2 else "unit", origin, _cell_center(cell), fly_dur)
			var u_entry := {
				"id": base_cid, "upgraded": is_up, "weapons": [],
				"cd": 0.25, "kick": 1.0, "flash": 0.8, "recoil": Vector2.ZERO,
				"spawn_delay": fly_dur * 0.72, "spawn_t": 0.50, "spawn_max": 0.50,
				"impact_done": false, "is_fusion": card_tier >= 2,
			}
			if card_tier >= 2:
				u_entry["fusion"] = CardData.make_mythic_unit_fusion(base_cid)
				u_entry["is_ascend"] = false
			grid_units[cell] = u_entry
			if tutorial_step == 0:
				tutorial_first_cell = cell
				tutorial_step = 1
		else:
			var existing: Dictionary = grid_units[cell]
			var ex_star := _unit_star(existing)
			var carried_weapons: Array = existing.get("weapons", []).duplicate()
			var ex_src_id: String = str(existing["id"]) + ("+" if bool(existing.get("upgraded", false)) else "")
			if ex_star == 1 and card_tier == 1:
				var res := CardData.resolve_fusion(ex_src_id, cid)
				if not res.is_empty():
					var prev_id: String = existing["id"]
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					if tutorial_step == 2:
						tutorial_step = 3
					elif tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": res["visual_id"], "prev_id": prev_id, "prev_star": ex_star, "fusion": res, "weapons": carried_weapons,
						"cd": 0.2, "kick": 1.3, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.48, "spawn_max": 0.48,
						"impact_done": false, "is_fusion": true, "is_ascend": false,
					}
					if relics.has("serpent"):
						_draw_cards(1)
						_pulse_relic("serpent", _cell_center(cell))
			elif (ex_star == 1 and card_tier >= 2) or ex_star == 2:
				var base_f: Dictionary = {}
				var sac_id: String = cid
				if ex_star == 1 and card_tier >= 2:
					# 手牌 2 阶神兽吞噬场上 1★ 守卫，直接越阶觉醒为 ★★★ 冠位神兽！
					base_f = CardData.make_mythic_unit_fusion(base_cid)
					sac_id = ex_src_id
				else:
					base_f = existing.get("fusion", {}).duplicate(true)
					if base_f.is_empty():
						base_f = CardData.make_mythic_unit_fusion(str(existing["id"]))
				var asc := CardData.ascend_fusion(base_f, sac_id)
				if not asc.is_empty():
					var prev_id: String = existing["id"]
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					if tutorial_step == 2:
						tutorial_step = 3
					elif tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": asc["visual_id"], "prev_id": prev_id, "prev_star": ex_star, "fusion": asc, "weapons": carried_weapons,
						"cd": 0.15, "kick": 1.45, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.50, "spawn_max": 0.50,
						"impact_done": false, "is_fusion": true, "is_ascend": true,
					}
					if relics.has("serpent"):
						_draw_cards(1)
						_pulse_relic("serpent", _cell_center(cell))
			else:
				_last_play_origin = Vector2.ZERO
				_trigger_reject_feedback(reject_anchor, 64.0, "已达 3★ 满星")

	elif ctype == CardData.CardType.TRAP:
		if not _is_road_cell(cell):
			_last_play_origin = Vector2.ZERO
			_trigger_reject_feedback(reject_anchor, 64.0, "仅可埋于 U 形外道")
			return
		if grid_traps.has(cell):
			_last_play_origin = Vector2.ZERO
			_trigger_reject_feedback(reject_anchor, 64.0, "此格已埋有暗牌")
			return
		_clear_reject_feedback()
		mana -= cost
		var origin := _consume_hand_card(idx)
		discard_pile.append(cid)
		selected_hand_idx = -1
		var fly_dur := 0.19 if from_drag else 0.29
		_enqueue_play_fly(cid, "trap", origin, _cell_center(cell), fly_dur)
		grid_traps[cell] = {
			"id": cid, "place_delay": fly_dur * 0.85, "place_t": 0.24, "place_max": 0.24,
			"impact_done": false,
		}
		if tutorial_step == 1:
			tutorial_step = 2

	elif ctype == CardData.CardType.SPELL:
		match base_cid:
			"fusion_pact":
				if _auto_fuse_on_board():
					mana -= cost
					total_fusions += 1
					var origin := _consume_hand_card(idx)
					discard_pile.append(cid)
					selected_hand_idx = -1
					_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 500.0), 0.44)
					if tutorial_step == 2:
						tutorial_step = 3
					elif tutorial_step <= 1:
						tutorial_step = 2
					if sfx != null:
						sfx.play_fusion()
					if relics.has("serpent"):
						_draw_cards(1)
						_pulse_relic("serpent", _cell_center(cell))
				else:
					_last_play_origin = Vector2.ZERO
					_show_toast("场上暂无可融合的一对灵兽")
					if sfx != null:
						sfx.play_deny()
			"draw_tome":
				var draw_n := 3 if is_up else 2
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 580.0), 0.56)
				_draw_cards(draw_n)
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("%s：抽取 %d 张" % [str(data["name"]), draw_n])
			"overload":
				var add_m := 0.8 if is_up else 0.5
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 580.0), 0.56)
				chain_bonus_mult += add_m
				if vfx != null:
					vfx.trigger_flash(CardData.COL_GOLD_FX, 0.20)
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("%s：本波连锁每层 +%d%% 伤害" % [str(data["name"]), int(roundf(add_m * 100.0))])
			"soul_harvest":
				var sh_dmg := 120.0 if is_up else 85.0
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 580.0), 0.56)
				var harvested := 0
				for e: Dictionary in enemies:
					if not bool(e["dead"]):
						var was_alive := not bool(e["dead"])
						_damage_enemy(e, sh_dmg, true, base_cid)
						if vfx != null:
							vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 18.0), e["pos"], CardData.COL_WAX_LIGHT, 0.30, 4.2, true)
						if was_alive and bool(e["dead"]):
							harvested += 1
				if harvested > 0:
					mana += harvested
				if vfx != null:
					vfx.trigger_flash(CardData.COL_WAX_LIGHT, 0.18)
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("%s：全屏 %d 伤，斩杀回灵 +%d" % [str(data["name"]), int(sh_dmg), harvested])
			"trap_echo":
				var empty_cells: Array[Vector2i] = []
				for c_try: Vector2i in U_ROAD_CELLS:
					if not grid_traps.has(c_try):
						empty_cells.append(c_try)
				if empty_cells.is_empty():
					_last_play_origin = Vector2.ZERO
					_show_toast("棋盘暗牌已满，无法发动暗牌回响")
					if sfx != null:
						sfx.play_deny()
					return
				mana -= cost
				var origin := _consume_hand_card(idx)
				discard_pile.append(cid)
				selected_hand_idx = -1
				_enqueue_play_fly(cid, "spell", origin, Vector2(VIEW_W * 0.5, 580.0), 0.56)
				var echo_traps := ["spike_trap", "chain_fuse", "blood_altar"]
				var echo_cnt := 3 if is_up else 2
				var placed := 0
				for k in range(mini(echo_cnt, empty_cells.size())):
					var pick_i := rng.randi_range(0, empty_cells.size() - 1)
					var ec := empty_cells[pick_i]
					empty_cells.remove_at(pick_i)
					grid_traps[ec] = {"id": echo_traps[k], "place_delay": 0.14, "place_t": 0.24, "place_max": 0.24, "impact_done": false}
					placed += 1
				if sfx != null:
					sfx.play_trap_place()
				_show_toast("%s：已在 %d 处自动埋下暗牌" % [str(data["name"]), placed])

func _auto_fuse_on_board() -> bool:
	var keys := grid_units.keys()
	var pick_a := Vector2i(-1, -1)
	var pick_b := Vector2i(-1, -1)
	var pick_res := {}
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var ka: Vector2i = keys[i]
			var kb: Vector2i = keys[j]
			if _unit_star(grid_units[ka]) != 1 or _unit_star(grid_units[kb]) != 1:
				continue
			var ida: String = str(grid_units[ka]["id"]) + ("+" if bool(grid_units[ka].get("upgraded", false)) else "")
			var idb: String = str(grid_units[kb]["id"]) + ("+" if bool(grid_units[kb].get("upgraded", false)) else "")
			var res := CardData.resolve_fusion(ida, idb)
			if res.is_empty():
				continue
			if bool(res.get("is_mythic", false)):
				pick_a = ka
				pick_b = kb
				pick_res = res
				break
			elif pick_res.is_empty():
				pick_a = ka
				pick_b = kb
				pick_res = res
		if not pick_res.is_empty() and bool(pick_res.get("is_mythic", false)):
			break
	if pick_res.is_empty():
		return false
	var pa := _cell_center(pick_a)
	var pb := _cell_center(pick_b)
	var prev_id: String = grid_units[pick_a]["id"]
	# 合并继承两只守卫身上的全部圣器武器，超过 2 件的部分退回手牌或牌库
	var merged_weapons: Array = []
	for w in grid_units[pick_a].get("weapons", []):
		merged_weapons.append(w)
	for w in grid_units[pick_b].get("weapons", []):
		if merged_weapons.size() < CardData.MAX_EQUIP_WEAPONS:
			merged_weapons.append(w)
		elif hand.size() < MAX_HAND:
			hand.append(str(w))
			hand_lift.append(0.0)
			hand_lift_velocity.append(0.0)
		else:
			draw_pile.append(str(w))
	grid_units.erase(pick_b)
	grid_units[pick_a] = {
		"id": pick_res["visual_id"], "fusion": pick_res, "weapons": merged_weapons,
		"cd": 0.15, "kick": 1.3, "flash": 1.0, "recoil": Vector2.ZERO,
	}
	_mark_discovered(str(pick_res["visual_id"]), false)
	var traits_arr: Array = pick_res.get("traits", [])
	var sub_txt := " · ".join(PackedStringArray(traits_arr.slice(0, mini(2, traits_arr.size()))))
	if vfx != null:
		vfx.add_beam(pb, pa, CardData.COL_GOLD_BRIGHT, 0.42, 5.0, true)
		vfx.add_fusion_pillar(pa, str(pick_res["name"]))
		vfx.add_fusion_reveal(pa, prev_id, str(pick_res["visual_id"]), str(pick_res["name"]), sub_txt, 2, pick_res.get("accent", CardData.COL_GOLD_BRIGHT))
	_add_shake(0.28, 10.0)

	return true

# ── Fusion Detection & Unit Metadata Helpers ─────────────────────────────────
func _unit_stats(u: Dictionary) -> Dictionary:
	var base: Dictionary
	if u.has("fusion") and u["fusion"] is Dictionary and not (u["fusion"] as Dictionary).is_empty():
		base = u["fusion"]
	else:
		var uid_key := str(u["id"]) + ("+" if bool(u.get("upgraded", false)) else "")
		base = _card_def(uid_key)
	var ws: Array = u.get("weapons", [])
	return CardData.apply_weapons_to_stats(base, ws) if not ws.is_empty() else base

func _unit_display_name(u: Dictionary) -> String:
	return str(_unit_stats(u).get("name", u["id"]))

func _unit_star(u: Dictionary) -> int:
	if u.has("fusion") and u["fusion"] is Dictionary:
		return int(u["fusion"].get("star", 2))
	return int(_card_def(str(u["id"])).get("tier", 1))

func _unit_sources_text(u: Dictionary) -> String:
	if not u.has("fusion"):
		return ""
	var srcs: Array = u["fusion"].get("sources", [])
	if srcs.is_empty():
		return ""
	var names: PackedStringArray = []
	for sid in srcs:
		var k := CardData.base_card_id(str(sid))
		names.append(str(CardData.CARDS[k]["name"]) if CardData.CARDS.has(k) else k)
	return "来源：" + " + ".join(names)

func _get_board_fusion_targets(cid: String) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	if not CardData.has_card(cid):
		return res
	var cdef := _card_def(cid)
	if int(cdef["type"]) != CardData.CardType.UNIT:
		return res
	var card_tier := int(cdef.get("tier", 1))
	for cell: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[cell]
		var st := _unit_star(u)
		if st == 1 and card_tier == 1:
			var f := CardData.resolve_fusion(u["id"], cid)
			if not f.is_empty():
				res.append({
					"cell": cell, "result": f["visual_id"], "result_name": f["name"],
					"is_mythic": bool(f.get("is_mythic", false)), "is_ascend": false,
					"accent": f.get("accent", CardData.COL_GOLD_BRIGHT), "partner": u["id"],
				})
		elif (st == 1 and card_tier >= 2) or st == 2:
			var r_name := str(cdef["name"]) if (st == 1 and card_tier >= 2) else _unit_display_name(u)
			res.append({
				"cell": cell, "result": CardData.base_card_id(cid) if (st == 1 and card_tier >= 2) else u["id"], "result_name": r_name,
				"is_mythic": false, "is_ascend": true,
				"accent": CardData.COL_GOLD_BRIGHT, "partner": u["id"],
			})
	return res

func _has_hand_fusion_pair(idx: int) -> bool:
	if idx < 0 or idx >= hand.size():
		return false
	var cid := hand[idx]
	if not CardData.has_card(cid) or int(_card_def(cid)["type"]) != CardData.CardType.UNIT:
		return false
	if int(_card_def(cid).get("tier", 1)) != 1:
		return false
	for j in range(hand.size()):
		if j == idx:
			continue
		var oid := hand[j]
		if CardData.has_card(oid) and int(_card_def(oid)["type"]) == CardData.CardType.UNIT and int(_card_def(oid).get("tier", 1)) == 1:
			return true
	return false

# 按顶层焦点/悬停/右侧层叠 Z-order 逆序精准命中手牌
func _pick_hand_card_at(pos: Vector2) -> int:
	if hand.is_empty():
		return -1
	var order: Array[int] = []
	for i in range(hand.size()):
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		if a == selected_hand_idx and b != selected_hand_idx:
			return true
		if b == selected_hand_idx and a != selected_hand_idx:
			return false
		if a == hover_hand_idx and b != hover_hand_idx:
			return true
		if b == hover_hand_idx and a != hover_hand_idx:
			return false
		return a > b
	)
	for idx: int in order:
		if _hand_card_rect(idx).has_point(pos):
			return idx
	return -1

func _step_hand_scroll(dir: int) -> void:
	if hand.is_empty():
		return
	var cur := roundi(hand_target_scroll)
	var nxt := clampi(cur + dir, 0, hand.size() - 1)
	if nxt != cur:
		hand_target_scroll = float(nxt)
		selected_hand_idx = nxt
		if sfx != null:
			sfx.play_card_tick(nxt % 6)

# ── Input ────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if _closing_wave() and not menu_open and not codex_open and inspect_card_id.is_empty() and event.is_pressed():
		return
	# Native touches are normalized below. Some desktop/mobile backends still
	# queue an emulated mouse event even when the project setting is disabled,
	# so discard that duplicate before it can open and immediately close a card.
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and event.device == InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled()
		return
	# Mobile builds deliver native screen events. Normalize them into the same
	# single-pointer path used by desktop input so the cover-flow hand, drag-to-
	# board placement, tap-to-inspect and forgiving trap hit box behave identically
	# on a 720x1280 touch surface. Returning here avoids processing the synthetic
	# event twice when a platform also emulates mouse input from touch.
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		var local_touch_pos := to_local(touch.position)
		ui_touch_pos = local_touch_pos if touch.pressed else Vector2(-999, -999)
		_pointer_is_touch = true
		var mouse_touch := InputEventMouseButton.new()
		mouse_touch.button_index = MOUSE_BUTTON_LEFT
		mouse_touch.pressed = touch.pressed
		mouse_touch.position = local_touch_pos
		mouse_touch.global_position = local_touch_pos
		_dispatching_touch = true
		_input(mouse_touch)
		_dispatching_touch = false
		if not touch.pressed:
			archive_hover_idx = -1
			hover_codex_idx = -1
			hover_hand_idx = -1
			hover_cell = Vector2i(-1, -1)
			hover_relic_idx = -1
		return
	if event is InputEventScreenDrag:
		var screen_drag := event as InputEventScreenDrag
		var local_drag_pos := to_local(screen_drag.position)
		ui_touch_pos = local_drag_pos
		_pointer_is_touch = true
		var mouse_drag := InputEventMouseMotion.new()
		mouse_drag.position = local_drag_pos
		mouse_drag.global_position = local_drag_pos
		mouse_drag.relative = screen_drag.relative / scale
		mouse_drag.velocity = screen_drag.velocity / scale
		_dispatching_touch = true
		_input(mouse_drag)
		_dispatching_touch = false
		return
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not _dispatching_touch:
		# 触屏抓住的牌只跟随手指，接入触控板时也不会被鼠标移入取消区。
		if _pointer_is_touch and drag_hand_idx >= 0 and event is InputEventMouseMotion:
			return
		_pointer_is_touch = false
		event = make_input_local(event)
	if phase == Phase.ADVENTURE_DECK_EDITOR and not menu_open and inspect_card_id == "" and (event is InputEventMouseButton or event is InputEventMouseMotion):
		if event is InputEventMouseMotion and adventure_deck_editor != null:
			adventure_deck_editor.handle_pointer_move(event.position)
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton:
			var mb_de := event as InputEventMouseButton
			if mb_de.button_index == MOUSE_BUTTON_LEFT and adventure_deck_editor != null:
				if mb_de.pressed:
					adventure_deck_editor.handle_pointer_down(mb_de.position)
				else:
					adventure_deck_editor.handle_pointer_up(mb_de.position)
				get_viewport().set_input_as_handled()
				return
		return
	if phase == Phase.VERA_STORY and _vera_confirm_restart_modal and not menu_open and (event is InputEventMouseButton or event is InputEventMouseMotion):
		if event is InputEventMouseButton:
			var mb_vr := event as InputEventMouseButton
			if mb_vr.button_index == MOUSE_BUTTON_LEFT and mb_vr.pressed:
				_handle_vera_restart_modal_click(mb_vr.position)
		get_viewport().set_input_as_handled()
		return
	if phase == Phase.VERA_STORY and not menu_open and (event is InputEventMouseButton or event is InputEventMouseMotion):
		if event is InputEventMouseMotion and vera_view != null:
			vera_view.handle_pointer_move(event.position)
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton:
			var mb_v := event as InputEventMouseButton
			if mb_v.button_index == MOUSE_BUTTON_LEFT and vera_view != null:
				if mb_v.pressed:
					vera_view.handle_pointer_down(mb_v.position)
				else:
					vera_view.handle_pointer_up(mb_v.position)
				get_viewport().set_input_as_handled()
				return
		return
	if phase == Phase.ASH_BRIDGE and not menu_open and (event is InputEventMouseButton or event is InputEventMouseMotion):
		if event is InputEventMouseMotion and ash_bridge_view != null:
			ash_bridge_view.handle_pointer_move(event.position)
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton:
			var mb_ab := event as InputEventMouseButton
			if mb_ab.button_index == MOUSE_BUTTON_LEFT and ash_bridge_view != null:
				if mb_ab.pressed:
					ash_bridge_view.handle_pointer_down(mb_ab.position)
				else:
					ash_bridge_view.handle_pointer_up(mb_ab.position)
				get_viewport().set_input_as_handled()
				return
		return
	if _is_adventure_battle() and (not _vera_end_modal.is_empty() or (_is_vera_gate_battle() and vera_view != null and vera_view.is_proofread_modal_open())) and not menu_open and (event is InputEventMouseButton or event is InputEventMouseMotion):
		if event is InputEventMouseButton:
			var mb_vm := event as InputEventMouseButton
			if mb_vm.button_index == MOUSE_BUTTON_LEFT and mb_vm.pressed:
				_handle_vera_gate_modal_click(mb_vm.position)
		get_viewport().set_input_as_handled()
		return
	if menu_open and (event is InputEventMouseMotion or event is InputEventMouseButton):
		if event is InputEventMouseMotion:
			_btn_press_update_pointer(event.position)
			return
		var mb_m := event as InputEventMouseButton
		if mb_m.button_index != MOUSE_BUTTON_LEFT:
			return
		if inspect_card_id != "":
			# 若从 20 配方打开了 12 档案，交给档案层处理关闭返回
			if mb_m.pressed and Time.get_ticks_msec() - inspect_opened_ms >= 180:
				if not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2 and BTN_INSPECT_STAR.has_point(mb_m.position):
					_btn_press_begin("inspect_star", BTN_INSPECT_STAR)
					return
				_close_card_inspector()
			elif not mb_m.pressed and _btn_press_id == "inspect_star":
				var f_st := _btn_press_finish(mb_m.position)
				if f_st == "inspect_star":
					_toggle_inspector_preview_star()
			get_viewport().set_input_as_handled()
			return
		if mb_m.pressed:
			if _recipe_inspect_active:
				get_viewport().set_input_as_handled()
				return
			if BTN_MENU_MUTE.has_point(mb_m.position):
				_btn_press_begin("menu_mute", BTN_MENU_MUTE)
			elif BTN_MENU_HAPTIC.has_point(mb_m.position):
				_btn_press_begin("menu_haptic", BTN_MENU_HAPTIC)
			elif BTN_MENU_SPEED.has_point(mb_m.position):
				_btn_press_begin("menu_speed", BTN_MENU_SPEED)
			elif BTN_MENU_SAVE_HOME.has_point(mb_m.position):
				_btn_press_begin("menu_save_home", BTN_MENU_SAVE_HOME)
			elif BTN_MENU_RESTART.has_point(mb_m.position):
				_btn_press_begin("menu_restart", BTN_MENU_RESTART)
			elif BTN_MENU_CLOSE.has_point(mb_m.position) or not MENU_RECT.has_point(mb_m.position):
				_btn_press_begin("menu_close", BTN_MENU_CLOSE if BTN_MENU_CLOSE.has_point(mb_m.position) else _screen_rect)
			else:
				for ri in range(CardData.FUSIONS.size()):
					var ry := 594 + ri * 73
					var rr := Rect2(119, ry - 35, 482, 70)
					if rr.has_point(mb_m.position):
						_start_recipe_preview(ri, true)
						break
		else:
			if _btn_press_id != "":
				var fired_m := _btn_press_finish(mb_m.position)
				if fired_m != "":
					_execute_menu_action(fired_m)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		_update_hover(event.position)
		_btn_press_update_pointer(event.position)
		# 08 初始契约：按住比较横移到另一牌稳定 80 ms 后转焦，移出缝隙/卡区清除候选
		if phase == Phase.PACT_PICK and _pact_hold_idx >= 0 and inspect_card_id == "":
			var hit_p := -1
			for pi in range(CardData.STARTER_PACTS.size()):
				if _pact_hit_rect(pi).has_point(event.position):
					hit_p = pi
					break
			if hit_p != _pact_candidate_idx:
				_pact_candidate_idx = hit_p
				_pact_candidate_t = 0.0
			if hit_p < 0:
				hover_pick_idx = -1
			return
		# 10 灰雾奇遇：按住滑出 12 px 即撤销掂量
		if phase == Phase.EVENT_NODE and _event_hold_idx >= 0 and inspect_card_id == "":
			if not _event_choice_rect(_event_hold_idx).grow(BTN_PRESS_SLIDE_CANCEL_PX).has_point(event.position):
				_event_hold_idx = -1
				_event_hold_t = 0.0
				_event_scale_target = 0.0
			return
		# 11 秘仪工坊：按住核价滑出 12 px 取消预览
		if phase == Phase.WORKSHOP and _ws_hold_action != "" and inspect_card_id == "":
			if _btn_press_id == "" or not _btn_press_active:
				_ws_hold_action = ""
			return
		if phase == Phase.RACE_MODE and race_mode != null:
			race_mode.handle_pointer_move(event.position, sfx)
			return
		if phase == Phase.ARCHIVE and archive_touch_active and inspect_card_id == "":
			var archive_dx: float = event.position.x - archive_touch_start.x
			if absf(archive_dx) >= 10.0:
				# 水平位移 >= 10 px 立即锁翻页并撤销抽牌点选
				archive_touch_swiped = true
				_archive_pull_active = false
				_archive_pull_local_i = -1
			var archive_items := _get_archive_items()
			var archive_pages := maxi(1, int(ceil(float(archive_items.size()) / float(ARCHIVE_PER_PAGE))))
			var max_p := float(archive_pages - 1)
			var raw_p := archive_drag_start_page - archive_dx / ARCHIVE_BOOK_RECT.size.x
			# 首页/末页边界仅露 12 逻辑 px 纸背（严格限幅，不穿帮）
			var edge_cap := 12.0 / maxf(1.0, ARCHIVE_BOOK_RECT.size.x)
			if raw_p < 0.0:
				raw_p = maxf(-edge_cap, raw_p * 0.22)
			elif raw_p > max_p:
				raw_p = minf(max_p + edge_cap, max_p + (raw_p - max_p) * 0.22)
			archive_scroll_page = raw_p
			archive_drag_progress = clampf(-archive_dx / 240.0, -1.0, 1.0)
			# 中线经过视口（跨过半页）时仅响一次翻页纸声
			var crossed_p := clampi(roundi(clampf(archive_scroll_page, 0.0, max_p)), 0, archive_pages - 1)
			if archive_touch_swiped and crossed_p != archive_page and crossed_p != _archive_midline_sound_page:
				_archive_midline_sound_page = crossed_p
				if sfx != null:
					sfx.play_page_turn(1 if crossed_p > archive_page else -1)
			return
		if inspect_card_id == "" and not codex_open:
			if phase == Phase.BATTLE and swipe_detonate_active and drag_hand_idx < 0:
				swipe_detonate_trail.append({"pos": event.position, "t": 1.0})
				if swipe_detonate_trail.size() > 26:
					swipe_detonate_trail.pop_front()
				_try_swipe_detonate_at(event.position)
				return
			if drag_hand_idx >= 0 and drag_hand_idx < hand.size():
				drag_pos = event.position
				if is_dragging:
					var drag_dt := maxf(0.008, global_time - drag_last_time)
					var drag_sample := (drag_pos - drag_last_pos) / drag_dt
					drag_velocity = drag_velocity.lerp(drag_sample, 0.45)
					drag_last_pos = drag_pos
					drag_last_time = global_time
					drag_cancel_active = _is_drag_cancel_zone(drag_pos)
					if grimoire_fx != null and not drag_cancel_active:
						var d_type := int(_card_def(hand[drag_hand_idx])["type"])
						var trail_col := CardData.COL_WAX_LIGHT if d_type == CardData.CardType.TRAP else (CardData.COL_STORM if d_type == CardData.CardType.SPELL else CardData.COL_GOLD_BRIGHT)
						grimoire_fx.push_drag_trail(drag_pos, trail_col)
				var dp: Vector2 = drag_pos - drag_start_pos
				if not is_dragging and inspect_press_idx >= 0 and dp.length() > 14.0:
					inspect_press_idx = -1
					inspect_press_t = 0.0
				if not is_dragging and dp.length() >= 14.0:
					# 任意方向拖出超过 14px 立即进入出牌拖拽，支持斜向拖入边列
					is_dragging = true
					drag_last_pos = drag_pos
					drag_last_time = global_time
					drag_velocity = Vector2.ZERO
					drag_cancel_active = _is_drag_cancel_zone(drag_pos)
					idle_timer = 0.0
					selected_hand_idx = drag_hand_idx
					hand_target_scroll = float(drag_hand_idx)
					inspect_press_idx = -1
					inspect_press_t = 0.0
	elif event is InputEventKey and event.pressed and not event.echo:
		idle_timer = 0.0
		if inspect_card_id != "" and event.keycode == KEY_ESCAPE:
			_close_card_inspector()
			return
		if prep_tactical_mode != "" and event.keycode == KEY_ESCAPE:
			_cancel_prep_tactical_mode()
			if sfx != null:
				sfx.play_ui_click()
			return
		if codex_open and event.keycode == KEY_ESCAPE:
			codex_open = false
			if sfx != null:
				sfx.play_ui_click()
			return
		if phase == Phase.TITLE and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_KP_ENTER):
			if transition_director != null and transition_director.has_method("is_busy") and transition_director.is_busy():
				return
			if resume_available and _load_run_save():
				if sfx != null:
					sfx.play_ui_click()
			else:
				_enter_from_title()
			return
		if phase == Phase.PROLOGUE and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_KP_ENTER):
			_advance_prologue()
			return
		if phase == Phase.ADVENTURE_DECK_EDITOR and event.keycode == KEY_ESCAPE:
			if adventure_deck_editor != null:
				adventure_deck_editor.request_back()
			return
		if phase == Phase.ASH_BRIDGE and event.keycode == KEY_ESCAPE:
			if ash_bridge_view != null:
				ash_bridge_view.request_back()
			return
		if (phase == Phase.ARCHIVE or phase == Phase.PACT_PICK or phase == Phase.PROLOGUE or phase == Phase.RACE_MODE) and event.keycode == KEY_ESCAPE:
			if phase == Phase.ARCHIVE or phase == Phase.PACT_PICK or phase == Phase.RACE_MODE:
				_enter_world_hub(false)
			else:
				phase = Phase.TITLE
			if sfx != null:
				sfx.play_ui_click()
			return
		if not codex_open and (phase == Phase.PREP or phase == Phase.BATTLE):
			if event.keycode == KEY_LEFT or event.keycode == KEY_A:
				_step_hand_scroll(-1)
				return
			elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
				_step_hand_scroll(1)
				return
			if event.keycode >= KEY_1 and event.keycode <= KEY_5:
				var idx: int = event.keycode - KEY_1
				if idx < hand.size():
					hand_target_scroll = float(idx)
					selected_hand_idx = -1 if selected_hand_idx == idx else idx
					if sfx != null:
						sfx.play_ui_click()
	elif event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN) and event.pressed:
		if inspect_card_id == "" and not codex_open and (phase == Phase.PREP or phase == Phase.BATTLE):
			_step_hand_scroll(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		idle_timer = 0.0
		if inspect_card_id != "":
			_close_card_inspector()
			return
		if prep_tactical_mode != "":
			_cancel_prep_tactical_mode()
			if sfx != null:
				sfx.play_ui_click()
			return
		if phase == Phase.CARD_PICK:
			for i in range(card_choices.size()):
				if _pick_card_rect(i, card_choices.size()).has_point(event.position):
					_open_card_inspector(card_choices[i], false)
					return
		elif phase == Phase.RELIC_PICK:
			for i in range(relic_choices.size()):
				if _relic_card_rect(i, relic_choices.size()).has_point(event.position):
					_open_card_inspector(relic_choices[i], true)
					return
		elif phase == Phase.PREP or phase == Phase.BATTLE:
			var rh_idx := _pick_hand_card_at(event.position)
			if rh_idx >= 0:
				_open_card_inspector(hand[rh_idx], false)
				return
			if _inspect_relic_at(event.position):
				return
			var rcell := _pick_board_cell(event.position)
			if rcell.x >= 0:
				if grid_units.has(rcell):
					var ru: Dictionary = grid_units[rcell]
					_open_card_inspector(str(ru["id"]), false, ru.get("fusion", {}), rcell)
					return
				elif grid_traps.has(rcell):
					_open_card_inspector(str(grid_traps[rcell]["id"]), false)
					return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		idle_timer = 0.0
		if phase == Phase.RACE_MODE and race_mode != null:
			if event.pressed:
				var r_act: String = str(race_mode.handle_pointer_down(event.position, sfx, 0.0, _hub_nav_bottom_y()))
				_handle_race_mode_action(r_act)
			else:
				race_mode.handle_pointer_up(event.position, sfx)
			return
		if event.pressed:
			# 07 启动封面：播出期间首击只补齐终帧并消费手势；独立按钮统一走按压/12px 滑出取消
			if phase == Phase.TITLE:
				if _is_curtain_blocking() or _title_nav_lock:
					return
				if title_intro_t < TITLE_INTRO_SECONDS:
					title_intro_t = TITLE_INTRO_SECONDS
					_title_fibers.clear()
					get_viewport().set_input_as_handled()
					queue_redraw()
					return
				if _title_mute_rect().has_point(event.position):
					_btn_press_begin("title_mute", _title_mute_rect())
					return
				if _title_settings_rect().has_point(event.position):
					_btn_press_begin("title_settings", _title_settings_rect())
					return
				if _title_start_rect().has_point(event.position):
					_btn_press_begin("title_start", _title_start_rect())
					return
				if resume_available and _title_continue_rect().has_point(event.position):
					_btn_press_begin("title_continue", _title_continue_rect())
					return
				# 点击非按钮空白区域也触发开始/继续，沿用 _title_nav_lock 防连点
				_btn_press_begin("title_start", _screen_rect)
				return
			# 15 缄默密藏：抽屉开启期间拦截手势（靠稳 220 ms 后才接受操作，关闭绝不点穿背后入座）
			if phase == Phase.WORLD_HUB and (hub_vault_open or _vault_closing) and inspect_card_id == "":
				if _vault_closing or not _vault_ready:
					get_viewport().set_input_as_handled()
					return
				# 优先判定真实绘制控件（BTN_HUB_VAULT_CLOSE/PACT 位于 HUB_VAULT_RECT 外且不绘底栏）
				if BTN_HUB_VAULT_CLOSE.has_point(event.position):
					_btn_press_begin("vault_close", BTN_HUB_VAULT_CLOSE)
					get_viewport().set_input_as_handled()
					return
				if BTN_HUB_VAULT_PACT.has_point(event.position):
					_btn_press_begin("vault_pact", BTN_HUB_VAULT_PACT)
					get_viewport().set_input_as_handled()
					return
				if BTN_HUB_VAULT_GIFT.has_point(event.position):
					_btn_press_begin("vault_gift", BTN_HUB_VAULT_GIFT)
					get_viewport().set_input_as_handled()
					return
				for ti_v in range(3):
					var crow := _calamity_row(ti_v)
					if crow.has_point(event.position):
						if _vault_tier(ti_v) <= unlocked_calamity:
							_btn_press_begin("vault_cal_%d" % ti_v, crow)
						else:
							_trigger_reject_feedback(crow.get_center(), crow.size.x * 0.42, "通关上一阶后解锁")
						return
					var tbox := _hub_vault_theme_rect(ti_v)
					if tbox.has_point(event.position):
						_vault_theme_hold_idx = ti_v
						_btn_press_begin("vault_theme_%d" % ti_v, tbox)
						return
				if not HUB_VAULT_RECT.has_point(event.position):
					_btn_press_begin("vault_close", _screen_rect)
					get_viewport().set_input_as_handled()
					return
				return
			# 01 缄默密室：主入口/新局/左右侧签/顶部拼贴功能卡/五槽底栏统一按压与 12px 滑出取消
			if phase == Phase.WORLD_HUB and not hub_vault_open and not hub_intro_open and inspect_card_id == "":
				if Time.get_ticks_msec() < _vault_close_guard_ms or _is_curtain_blocking() or _hub_action_lock:
					return
				var nav_bot_y := _hub_nav_bottom_y()
				for ni in range(5):
					var nr := TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bot_y)
					if nr.has_point(event.position):
						_btn_press_begin("hub_nav_%d" % ni, nr)
						return
				var tbl_r := _hub_table_rect()
				if tbl_r.has_point(event.position):
					_btn_press_begin("hub_table", tbl_r)
					return
				var new_r := _hub_new_rect()
				if resume_available and new_r.has_point(event.position):
					_btn_press_begin("hub_new", new_r)
					return
				var pact_tab_r := _hub_pact_tab_rect()
				if pact_tab_r.has_point(event.position):
					_btn_press_begin("hub_pact", pact_tab_r)
					return
				var swap_tab_r := _hub_swap_tab_rect()
				if swap_tab_r.has_point(event.position):
					_btn_press_begin("hub_swap", swap_tab_r)
					return
				var stage_card_r := _hub_stage_card_rect()
				if stage_card_r.has_point(event.position):
					_btn_press_begin("hub_swap", stage_card_r)
					return
				var dossier_r := _hub_dossier_rect()
				if dossier_r.has_point(event.position):
					_btn_press_begin("hub_dossier", dossier_r)
					return
				var cal_chip_r := _hub_calamity_chip_rect()
				if cal_chip_r.has_point(event.position):
					_btn_press_begin("hub_nav_0", cal_chip_r)
					return
				var codex_chip_r := _hub_codex_chip_rect()
				if codex_chip_r.has_point(event.position):
					_btn_press_begin("hub_nav_1", codex_chip_r)
					return
				var menu_r := _hub_top_menu_rect().grow(7.0)
				if menu_r.has_point(event.position):
					_btn_press_begin("hub_menu", menu_r)
					return
				var mute_r := _hub_top_mute_rect().grow(7.0)
				if mute_r.has_point(event.position):
					_btn_press_begin("hub_mute", mute_r)
					return
				var back_r := _hub_back_rect()
				if back_r.has_point(event.position):
					_btn_press_begin("hub_back", back_r)
					return
				if not hub_show_dealer:
					# 使用与立绘绘制一致的 720×1280 固定逻辑坐标，避免全面屏 _hub_top_y() 为负导致热区上移
					var guard_hit_r := Rect2(130.0, 210.0, 460.0, 570.0)
					if guard_hit_r.has_point(event.position):
						_btn_press_begin("hub_guardian", guard_hit_r)
						return
				return
			# 03 三牌序章：入场旋牌中首击只收齐牌背并消费触点；跳过按钮走按压/滑出取消；快点正在翻面的牌补齐本张末帧不顺带碎印
			if phase == Phase.PROLOGUE and inspect_card_id == "":
				if _is_curtain_blocking() or _prologue_finishing:
					return
				if BTN_PROLOGUE_SKIP.has_point(event.position):
					_btn_press_begin("prologue_skip", BTN_PROLOGUE_SKIP)
					return
				var pro_dur := 0.12 if reduced_motion else (0.22 if _prologue_replay_short else 0.88)
				if _prologue_intro_t < pro_dur:
					_prologue_intro_t = pro_dur
					_prologue_top_trail.clear()
					get_viewport().set_input_as_handled()
					queue_redraw()
					return
				if prologue_seal_crushed:
					return
				# 若有牌正在翻面中，快点只补齐该张末帧并消费触点，绝不顺带碎印
				var snapped_flip := false
				for pi in range(3):
					if prologue_cards_flipped[pi] and prologue_card_flip_t[pi] < 0.99:
						prologue_card_flip_t[pi] = 1.0
						snapped_flip = true
				if snapped_flip:
					get_viewport().set_input_as_handled()
					return
				var all_done_pro := prologue_cards_flipped[0] and prologue_cards_flipped[1] and prologue_cards_flipped[2]
				if all_done_pro:
					# 底部火漆破印区走统一按压/滑出取消
					var seal_hit := Rect2(0.0, 960.0, VIEW_W, VIEW_H - 960.0)
					if seal_hit.has_point(event.position):
						_btn_press_begin("prologue_seal", seal_hit)
						return
					return
				_handle_click(event.position)
				return
			# 08 初始契约：入场对翻未稳时首击补齐并消费触点；按下比较、横移 80 ms 转焦、抬起同牌一次点按提交
			if phase == Phase.PACT_PICK and inspect_card_id == "":
				if _is_curtain_blocking() or _pact_commit_lock:
					return
				if BTN_ARCHIVE_BACK.has_point(event.position):
					_btn_press_begin("pact_back", BTN_ARCHIVE_BACK)
					return
				var pact_dur := 0.12 if reduced_motion else 0.58
				if _pact_flip_t < pact_dur:
					_pact_flip_t = pact_dur
					pact_enter_t = 1.0
					_pact_brush_fired = [true, true, true]
					get_viewport().set_input_as_handled()
					queue_redraw()
					return
				for pi in range(CardData.STARTER_PACTS.size()):
					if _pact_hit_rect(pi).has_point(event.position):
						_pact_hold_idx = pi
						_pact_hold_t = 0.0
						_pact_candidate_idx = pi
						_pact_candidate_t = 0.0
						hover_pick_idx = pi
						if sfx != null:
							sfx.play_card_tick(pi)
						return
				return
			# 05 第零筹码：透视梯形选档 + 底部确认条走统一按压/滑出取消，确认后锁档防双触发
			if phase == Phase.BOSS_WAGER and inspect_card_id == "":
				if _wager_confirming or _is_curtain_blocking():
					return
				for wi in range(3):
					if _wager_slip_contains(wi, event.position):
						if boss_wager_tier != wi:
							_wager_chip_from = _wager_chip_pos if _wager_chip_pos != Vector2.ZERO else _wager_chip_anchor(boss_wager_tier)
							boss_wager_tier = wi
							_wager_chip_to = _wager_chip_anchor(wi)
							_wager_chip_t = 0.0
							_wager_sparks.clear()
							if sfx != null:
								sfx.play_card_tick(wi)
						return
				if BTN_WAGER_CONFIRM.has_point(event.position):
					_btn_press_begin("wager_confirm", BTN_WAGER_CONFIRM)
					return
				return
			# 16 契约赐福：按住验看（0–120 ms），严禁按下即入库，全部移至热区抬起提交并防穿透到 09
			if phase == Phase.RELIC_PICK and inspect_card_id == "":
				if Time.get_ticks_msec() < _relic_guard_ms or _relic_committing or _is_curtain_blocking():
					get_viewport().set_input_as_handled()
					return
				if BTN_RELIC_SKIP.has_point(event.position):
					_btn_press_begin("relic_skip", BTN_RELIC_SKIP)
					return
				if BTN_RELIC_REROLL.has_point(event.position):
					_btn_press_begin("relic_reroll", BTN_RELIC_REROLL)
					return
				for ri in range(relic_choices.size()):
					var rrect := _relic_card_rect(ri, relic_choices.size())
					if rrect.has_point(event.position):
						_relic_hold_idx = ri
						_relic_hold_t = 0.0
						_btn_press_begin("relic_card_%d" % ri, rrect)
						return
				return
			# 17 章节揭幕：点按跳过消费本次触点，走唯一出口 _exit_chapter_card
			if phase == Phase.CHAPTER_CARD and inspect_card_id == "":
				if not _chapter_exiting and not _is_curtain_blocking():
					_exit_chapter_card(true)
				get_viewport().set_input_as_handled()
				return
			# 18 败局战报：点击主图快进仅完展，两按钮需明确点按且防重复清档/重开
			if phase == Phase.DEFEAT:
				_defeat_ignore_release = false
				if _defeat_action_lock:
					return
				if BTN_END_HUB_LOSE.has_point(event.position):
					_btn_press_begin("defeat_hub", BTN_END_HUB_LOSE)
					return
				if BTN_DEFEAT_RETRY.has_point(event.position):
					_btn_press_begin("defeat_retry", BTN_DEFEAT_RETRY)
					return
				if _defeat_t < 0.80:
					_defeat_t = 0.80
					_defeat_paper_sound_done = true
					_defeat_debris.clear()
					_defeat_ash.clear()
					get_viewport().set_input_as_handled()
				return
			# 19 日蚀终局：记录本页按下时刻，仅短轻触抬起推进（长按/遗留松手不自动翻页）
			if phase == Phase.TRUE_ENDING:
				_ending_press_down = true
				_ending_press_ms = Time.get_ticks_msec()
				get_viewport().set_input_as_handled()
				return
			# 09 战后择牌（不含 16 法器）：已落稳的牌可先选、未落稳不抢触点，防 16→09 手势穿透
			if phase == Phase.CARD_PICK and inspect_card_id == "":
				if Time.get_ticks_msec() < _card_pick_guard_ms or _card_pick_committing or _card_pick_skipping or _is_curtain_blocking():
					get_viewport().set_input_as_handled()
					return
				for i in range(card_choices.size()):
					var cr := _pick_card_rect(i, card_choices.size())
					if cr.has_point(event.position):
						if _is_pick_card_settled(i):
							_btn_press_begin("pick_card_%d" % i, cr)
						else:
							get_viewport().set_input_as_handled()
						return
				if BTN_CARD_SKIP.has_point(event.position):
					_btn_press_begin("pick_skip", BTN_CARD_SKIP)
					return
				return
			# 10 灰雾奇遇：整条按下加深掂量、移出 12 px 取消、松手落秤单次提交
			if phase == Phase.EVENT_NODE and inspect_card_id == "":
				if _event_confirm_id != "" or _is_curtain_blocking():
					return
				var ev_choices: Array = current_event.get("choices", [])
				for ci in range(ev_choices.size()):
					var er := _event_choice_rect(ci)
					if er.has_point(event.position):
						_event_hold_idx = ci
						_event_hold_t = 0.0
						_btn_press_begin("event_choice_%d" % ci, er)
						if sfx != null:
							sfx.play_ui_click()
						return
				return
			# 11 秘仪工坊：按住核价预览 + 12 px 滑出取消；刷新重铺中旧货架禁点
			if phase == Phase.WORKSHOP and inspect_card_id == "":
				if _is_curtain_blocking():
					return
				if BTN_WORKSHOP_LEAVE.has_point(event.position):
					_ws_hold_action = ""
					_btn_press_begin("ws_leave", BTN_WORKSHOP_LEAVE)
					return
				if BTN_WORKSHOP_BACK.has_point(event.position):
					_ws_hold_action = ""
					_btn_press_begin("ws_back", BTN_WORKSHOP_BACK)
					return
				if _ws_reroll_t < 1.0:
					return
				for wi in range(workshop_cards.size()):
					var wr := _workshop_card_rect(wi)
					if wr.has_point(event.position):
						_ws_hold_action = "buy_%d" % wi
						_btn_press_begin("ws_buy_%d" % wi, wr)
						return
				if BTN_WORKSHOP_REROLL.has_point(event.position):
					_ws_hold_action = "reroll"
					_btn_press_begin("ws_reroll", BTN_WORKSHOP_REROLL)
					return
				if BTN_WORKSHOP_PURGE.has_point(event.position):
					_ws_hold_action = "purge"
					_btn_press_begin("ws_purge", BTN_WORKSHOP_PURGE)
					return
				if BTN_WORKSHOP_UPGRADE.has_point(event.position):
					_ws_hold_action = "upgrade"
					_btn_press_begin("ws_upgrade", BTN_WORKSHOP_UPGRADE)
					return
				if BTN_WORKSHOP_HEAL.has_point(event.position):
					_ws_hold_action = "heal"
					_btn_press_begin("ws_heal", BTN_WORKSHOP_HEAL)
					return
				return
			if phase == Phase.CHRONICLE:
				var c_back := BTN_CHRONICLE_BACK
				if c_back.has_point(event.position):
					_btn_press_begin("chronicle_back", c_back)
					return
				var c_replay := BTN_CHRONICLE_REPLAY.grow(10)
				if c_replay.has_point(event.position):
					_btn_press_begin("chronicle_replay", c_replay)
					return
				if BTN_CHRONICLE_TAB_BOARD.has_point(event.position):
					_btn_press_begin("chronicle_tab_board", BTN_CHRONICLE_TAB_BOARD)
					return
				if BTN_CHRONICLE_TAB_NOTES.has_point(event.position):
					_btn_press_begin("chronicle_tab_notes", BTN_CHRONICLE_TAB_NOTES)
					return
				if chronicle_page == 0 and _chronicle_vera_hit_contains(event.position):
					_btn_press_begin("chronicle_vera", _chronicle_c1_aabb())
					return
				if chronicle_page == 0 and _chronicle_bridge_rect().has_point(event.position):
					_btn_press_begin("chronicle_bridge", _chronicle_bridge_rect())
					return
				var nav_bottom_c := _hub_nav_bottom_y()
				for ni_c in range(5):
					var nr_c := TarotRenderer.hub_nav_slot_rect(ni_c, VIEW_W, nav_bottom_c)
					if nr_c.has_point(event.position):
						_btn_press_begin("chronicle_nav_%d" % ni_c, nr_c)
						return
				return
			if phase == Phase.VICTORY:
				if _victory_action_lock:
					return
				var cal_r_v := BTN_END_CALAMITY
				if cal_r_v.has_point(event.position):
					_btn_press_begin("victory_calamity", cal_r_v)
					return
				if BTN_END_RETRY.has_point(event.position):
					_btn_press_begin("victory_retry", BTN_END_RETRY)
					return
				if BTN_END_HUB_WIN.has_point(event.position):
					_btn_press_begin("victory_hub", BTN_END_HUB_WIN)
					return
				# 点展示区快进至压印末帧并消费本次触点
				if _victory_stamp_t < 0.94:
					_victory_stamp_t = 0.94
					_victory_stamp_sound_done = true
					_victory_fibers.clear()
					get_viewport().set_input_as_handled()
				return
			if phase == Phase.ARCHIVE and inspect_card_id == "":
				if _archive_pull_active:
					return
				archive_touch_active = true
				archive_touch_start = event.position
				archive_touch_swiped = false
				archive_drag_progress = 0.0
				archive_drag_start_page = archive_scroll_page
				_archive_snap_active = false
				_archive_midline_sound_page = archive_page
				return
			if inspect_card_id != "":
				# A touch can arrive as a second release/click on the same frame as
				# opening the inspector. Keep the freshly opened view stable for a
				# short settle window on every platform.
				if Time.get_ticks_msec() - inspect_opened_ms < 180:
					get_viewport().set_input_as_handled()
					return
				# 备战期查看场上己方守卫时，支持「撤回格位（返还灵气）」——走统一按压/滑出取消手感
				if phase == Phase.PREP and inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell) and BTN_INSPECT_RECALL.has_point(event.position):
					_btn_press_begin("inspect_recall", BTN_INSPECT_RECALL)
					return
				# 在 3D 鉴赏中，若是 2 阶融合神兽且非场上锁定实例，星阶按钮走统一按压/滑出取消手感
				if not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2:
					if BTN_INSPECT_STAR.has_point(event.position):
						_btn_press_begin("inspect_star", BTN_INSPECT_STAR)
						return
				# 点击属性圆章区域本身不触发战斗升级，也不误操作
				var medal_strip_r := Rect2(92.0, 882.0, 536.0, 144.0)
				if not inspect_is_relic and medal_strip_r.has_point(event.position):
					return
				_close_card_inspector()
				return
			if codex_open:
				if _recipe_inspect_active:
					get_viewport().set_input_as_handled()
					return
				var inner_l := CODEX_RECT.position.x + 106.0
				var inner_r := CODEX_RECT.end.x - 106.0
				var row_start_y := CODEX_RECT.position.y + 230.0
				for r_i in range(CardData.FUSIONS.size()):
					var cy := row_start_y + float(r_i) * 66.0
					var row_r := Rect2(inner_l - 4.0, cy - 30.0, (inner_r - inner_l) + 8.0, 60.0)
					if row_r.has_point(event.position):
						_start_recipe_preview(r_i, false)
						return
				if _battle_tool_rect(BTN_CODEX).has_point(event.position) or not CODEX_RECT.has_point(event.position):
					codex_open = false
					if sfx != null:
						sfx.play_ui_click()
					get_viewport().set_input_as_handled()
				return
			if phase == Phase.PREP or phase == Phase.BATTLE:
				if _inspect_relic_at(event.position):
					return
				if tutorial_step < 3 and _battle_tool_rect(BTN_TUT_SKIP).has_point(event.position):
					tutorial_step = 3
					_complete_interactive_tutorial()
					if sfx != null:
						sfx.play_ui_click()
					return
				# M7「调防」「换牌」免费按钮（仅经典第 2 波起 PREP；按下消费触点，绝不穿透）
				if _is_prep_tactical_visible():
					if BTN_PREP_REPOSITION.has_point(event.position):
						_btn_press_begin("prep_reposition", BTN_PREP_REPOSITION)
						get_viewport().set_input_as_handled()
						return
					if BTN_PREP_MULLIGAN.has_point(event.position):
						_btn_press_begin("prep_mulligan", BTN_PREP_MULLIGAN)
						get_viewport().set_input_as_handled()
						return
				# 本批 02 牌桌按钮统一走按下缩至 0.96 / 滑出 12 px 取消 / 热区抬起执行
				if _battle_button(BTN_DRAW).has_point(event.position):
					_cancel_prep_tactical_mode()
					_btn_press_begin("draw", _battle_button(BTN_DRAW))
					return
				if _battle_button(BTN_WAVE).has_point(event.position) and phase == Phase.PREP:
					_cancel_prep_tactical_mode()
					_btn_press_begin("wave", _battle_button(BTN_WAVE))
					return
				if _battle_button(BTN_SPEED).has_point(event.position):
					_cancel_prep_tactical_mode()
					_btn_press_begin("speed", _battle_button(BTN_SPEED))
					return
				if _battle_tool_rect(BTN_CODEX).has_point(event.position):
					_cancel_prep_tactical_mode()
					_btn_press_begin("codex", _battle_tool_rect(BTN_CODEX))
					return
				if _battle_tool_rect(BTN_MUTE).has_point(event.position):
					_cancel_prep_tactical_mode()
					_btn_press_begin("mute", _battle_tool_rect(BTN_MUTE))
					return
				if _battle_tool_rect(BTN_RESET).has_point(event.position):
					_cancel_prep_tactical_mode()
					_btn_press_begin("reset", _battle_tool_rect(BTN_RESET))
					return
				if prep_tactical_mode == "reposition":
					_handle_prep_reposition_click(event.position)
					get_viewport().set_input_as_handled()
					return
				if prep_tactical_mode == "mulligan":
					_handle_prep_mulligan_click(event.position)
					get_viewport().set_input_as_handled()
					return
				if _is_vera_gate_battle() and phase == Phase.PREP and _vera_proofread_btn_visible():
					var pr_rect := _battle_tool_rect(BTN_VERA_PROOFREAD)
					if pr_rect.has_point(event.position):
						_btn_press_begin("vera_proofread", pr_rect)
						return
				var hit_h := _pick_hand_card_at(event.position)
				if hit_h >= 0:
					# 发牌交互接手：点中仍在飞的牌立刻快进整批到齐牌并消耗本次触点（不顺带选牌或出牌）；
					# 已落稳的牌可立即拿起并交给拖动弹簧。
					if not _is_hand_card_settled(hit_h):
						_snap_all_hand_deals_to_rest()
						get_viewport().set_input_as_handled()
						return
					drag_hand_idx = hit_h
					drag_start_pos = event.position
					drag_pos = event.position
					drag_last_pos = event.position
					drag_last_time = global_time
					drag_velocity = Vector2.ZERO
					drag_cancel_active = false
					swipe_start_scroll = hand_scroll
					is_dragging = false
					is_swiping_hand = false
					inspect_press_idx = hit_h
					inspect_press_t = 0.0
					return
				if phase == Phase.BATTLE and selected_hand_idx < 0 and GRID_RECT.has_point(event.position):
					swipe_detonate_active = true
					swipe_detonate_trail.append({"pos": event.position, "t": 1.0})
					if _try_swipe_detonate_at(event.position):
						return
			_handle_click(event.position)
		else:
			swipe_detonate_active = false
			# 18 败局战报：保留结算前遗留按住归属，松开不算重开
			if phase == Phase.DEFEAT and _defeat_ignore_release:
				_defeat_ignore_release = false
				_btn_press_id = ""
				_btn_press_active = false
				return
			# 19 日蚀终局：一触一步（仅本页新按下且非长按 <= 350 ms 才推进，末句明确点按进 06）
			if phase == Phase.TRUE_ENDING:
				if _ending_press_down:
					var held_ms := Time.get_ticks_msec() - _ending_press_ms
					_ending_press_down = false
					if held_ms <= 350:
						_advance_true_ending()
				get_viewport().set_input_as_handled()
				return
			if phase == Phase.PACT_PICK and _pact_hold_idx >= 0:
				var held := _pact_hold_idx
				_pact_hold_idx = -1
				_pact_hold_t = 0.0
				_pact_candidate_idx = -1
				_pact_candidate_t = 0.0
				# 抬起命中当前聚焦的同一张牌才提交；松在缝隙或移出取消且不改存档
				if not _pact_commit_lock and held < CardData.STARTER_PACTS.size() and _pact_hit_rect(held).has_point(event.position):
					_pact_commit_lock = true
					var pid := str(CardData.STARTER_PACTS[held]["id"])
					if sfx != null:
						sfx.play_fusion()
					_start_new_game(pid)
				else:
					hover_pick_idx = -1
				return
			if _btn_press_id != "":
				var fired_btn := _btn_press_finish(event.position)
				_ws_hold_action = ""
				_vault_theme_hold_idx = -1
				_relic_hold_idx = -1
				_relic_hold_t = 0.0
				if _event_hold_idx >= 0 and fired_btn == "":
					_event_hold_idx = -1
					_event_hold_t = 0.0
					_event_scale_target = 0.0
				if fired_btn != "":
					_execute_pressed_button(fired_btn)
				return
			if phase == Phase.ARCHIVE and archive_touch_active:
				archive_touch_active = false
				archive_drag_progress = 0.0
				if archive_touch_swiped:
					var dx_rel: float = event.position.x - archive_touch_start.x
					var archive_items := _get_archive_items()
					var archive_pages := maxi(1, int(ceil(float(archive_items.size()) / float(ARCHIVE_PER_PAGE))))
					var target_p := archive_page
					# 松手 >= 52 px 翻一页；低于 52 px 严格不翻页、不进详情，140 ms 平滑回正
					if absf(dx_rel) >= 52.0:
						target_p = clampi(archive_page + (-1 if dx_rel > 0.0 else 1), 0, archive_pages - 1)
					if target_p != archive_page:
						var s_dir := 1 if target_p > archive_page else -1
						archive_page = target_p
						_archive_snap_active = false
						if _archive_midline_sound_page != target_p and sfx != null:
							sfx.play_page_turn(s_dir)
					else:
						_archive_snap_from = archive_scroll_page
						_archive_snap_t = 0.0
						_archive_snap_active = true
				else:
					_handle_click(event.position)
				return
			inspect_press_idx = -1
			inspect_press_t = 0.0
			if drag_hand_idx >= 0:
				var idx := drag_hand_idx
				var was_drag := is_dragging
				var was_cancelled := drag_cancel_active or _is_drag_cancel_zone(event.position)
				drag_hand_idx = -1
				is_dragging = false
				is_swiping_hand = false
				drag_cancel_active = false
				drag_velocity = Vector2.ZERO
				if grimoire_fx != null:
					grimoire_fx.clear_drag_trail()
				if idx < hand.size():
					var is_spell := int(_card_def(hand[idx])["type"]) == CardData.CardType.SPELL
					if was_drag and not was_cancelled:
						var cell := _pick_board_cell(event.position, idx)
						if cell.x >= 0:
							_last_play_origin = drag_pos
							_last_play_from_drag = true
							_try_play_card(idx, cell)
						elif is_spell and event.position.y < 860.0:
							_last_play_origin = drag_pos
							_last_play_from_drag = true
							_try_play_card(idx, Vector2i(2, 3))
						else:
							selected_hand_idx = -1
					elif was_drag and was_cancelled:
						# The bottom safe area is an explicit cancel gesture. The spring
						# target is restored on the next frame and no card is consumed.
						selected_hand_idx = -1
					else:
						# 轻点手牌：首次选中并同步焦点，再次轻点法术直接施放，其它卡取消选中
						if is_spell and selected_hand_idx == idx:
							_try_play_card(idx, Vector2i(2, 3))
						else:
							hand_target_scroll = float(idx)
							selected_hand_idx = -1 if selected_hand_idx == idx else idx
							if sfx != null:
								sfx.play_ui_click()

func _update_hover(pos: Vector2) -> void:
	hover_pos = pos
	hover_pick_idx = -1
	archive_hover_idx = -1
	if phase == Phase.PACT_PICK:
		for i in range(CardData.STARTER_PACTS.size()):
			if _pact_hit_rect(i).has_point(pos):
				hover_pick_idx = i
				break
		return
	if phase == Phase.ARCHIVE:
		var items := _get_archive_items()
		var page_start := archive_page * ARCHIVE_PER_PAGE
		for i in range(ARCHIVE_PER_PAGE):
			var item_i := page_start + i
			if item_i < items.size() and _archive_card_hit_rect(i).has_point(pos):
				archive_hover_idx = i
				break
		return
	if phase == Phase.CHRONICLE:
		return
	if phase == Phase.CARD_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(card_choices.size()):
			if _pick_card_rect(i, card_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if phase == Phase.RELIC_PICK:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		for i in range(relic_choices.size()):
			if _relic_card_rect(i, relic_choices.size()).has_point(pos):
				hover_pick_idx = i
				break
		return
	if codex_open:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		hover_codex_idx = -1
		var inner_l := CODEX_RECT.position.x + 106.0
		var inner_r := CODEX_RECT.end.x - 106.0
		var row_start_y := CODEX_RECT.position.y + 230.0
		for r_i in range(5):
			var cy := row_start_y + float(r_i) * 66.0
			if Rect2(inner_l - 4.0, cy - 30.0, (inner_r - inner_l) + 8.0, 60.0).has_point(pos):
				hover_codex_idx = r_i
				break
		return
	hover_codex_idx = -1
	if phase != Phase.PREP and phase != Phase.BATTLE:
		hover_cell = Vector2i(-1, -1)
		hover_hand_idx = -1
		hover_relic_idx = -1
		return
	hover_cell = _pick_board_cell(pos, drag_hand_idx if drag_hand_idx >= 0 else selected_hand_idx)
	hover_hand_idx = _pick_hand_card_at(pos)
	hover_relic_idx = _relic_at(pos)

func _handle_click(pos: Vector2) -> void:
	if menu_open:
		if BTN_MENU_CLOSE.has_point(pos):
			menu_open = false
			confirm_new_game = false
			if sfx != null:
				sfx.play_ui_click()
			queue_redraw()
			return
		if BTN_MENU_MUTE.has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			queue_redraw()
			return
		if BTN_MENU_HAPTIC.has_point(pos):
			if sfx != null:
				sfx.toggle_haptics()
			_save_meta_save()
			queue_redraw()
			return
		if BTN_MENU_SPEED.has_point(pos):
			battle_speed = 2.0 if battle_speed < 1.5 else 1.0
			_save_meta_save()
			queue_redraw()
			return
		if BTN_MENU_SAVE_HOME.has_point(pos):
			if phase != Phase.TITLE and phase != Phase.WORLD_HUB and phase != Phase.CHRONICLE:
				_save_run_checkpoint()
			phase = Phase.WORLD_HUB
			menu_open = false
			confirm_new_game = false
			if sfx != null:
				sfx.play_ui_click()
			queue_redraw()
			return
		if BTN_MENU_RESTART.has_point(pos):
			if confirm_new_game:
				confirm_new_game = false
				menu_open = false
				_clear_run_save()
				_start_new_game(selected_pact_id)
				if sfx != null:
					sfx.play_ui_click()
			else:
				confirm_new_game = true
			queue_redraw()
			return
		if MENU_RECT.has_point(pos):
			return
		menu_open = false
		confirm_new_game = false
		queue_redraw()
		return

	if phase == Phase.TITLE:
		if transition_director != null and transition_director.has_method("is_busy") and transition_director.is_busy():
			return
		if _title_mute_rect().has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			return
		if _title_settings_rect().has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			queue_redraw()
			return
		if resume_available:
			if _title_start_rect().has_point(pos):
				if _load_run_save():
					if sfx != null:
						sfx.play_ui_click()
					return
			if _title_continue_rect().has_point(pos):
				_enter_prologue("pact")
				return
			if _load_run_save():
				if sfx != null:
					sfx.play_ui_click()
			return
		if sfx != null:
			sfx.play_title_enter()
		_enter_from_title()
		return

	if phase == Phase.WORLD_HUB:
		if transition_director != null and transition_director.has_method("is_busy") and transition_director.is_busy():
			return
		if hub_intro_open:
			hub_intro_open = false
			hub_intro_seen = true
			if not suppress_run_save:
				_save_meta_save()
			return
		# 底部五槽主城导航栏（密藏 / 牌典 / 牌局 / 竞速 / 残章）
		var nav_bottom_y := _hub_nav_bottom_y()
		for ni in range(5):
			if not hub_vault_open and TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_y).has_point(pos):
				if ni == 0:
					hub_vault_open = not hub_vault_open
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 1:
					hub_vault_open = false
					phase = Phase.ARCHIVE
					archive_tab = 0
					archive_page = 0
					archive_scroll_page = 0.0
					archive_reveal_t = 0.0
					if sfx != null:
						sfx.play_page_turn(1)
				elif ni == 2:
					hub_vault_open = false
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 3:
					hub_vault_open = false
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
					if sfx != null:
						sfx.play_page_turn(1)
				elif ni == 4:
					hub_vault_open = false
					_enter_chronicle(false)
					if grimoire_fx != null:
						grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
					if sfx != null:
						sfx.play_page_turn(1)
				return
		if hub_vault_open:
			if BTN_HUB_VAULT_GIFT.has_point(pos):
				if not hub_daily_claimed:
					hub_daily_claimed = true
					stardust += 30
					if grimoire_fx != null:
						grimoire_fx.emit_card_dust(BTN_HUB_VAULT_GIFT.get_center(), CardData.COL_GOLD_BRIGHT, 22, 70.0, 220.0, 0.55)
					if sfx != null:
						sfx.play_fusion()
					_show_toast("烛火馈赠：已领取 +30 星屑")
				else:
					_show_toast("今日烛火馈赠已领取")
				return
			# 牌桌氛围主题三选一
			for ti in range(3):
				if _calamity_row(ti).has_point(pos):
					var tier := _vault_tier(ti)
					if tier <= unlocked_calamity:
						calamity_level = tier
						if sfx != null:
							sfx.play_ui_click()
					else:
						_show_toast("通关上一阶后解锁")
					return
				var tr := _hub_vault_theme_rect(ti)
				if tr.has_point(pos):
					hub_theme_idx = ti
					if sfx != null:
						sfx.play_ui_click()
					var theme_names: Array[String] = ["黑曜烛火", "深渊银月", "绯红蚀日"]
					_show_toast("密室氛围已切换为【%s】" % theme_names[ti])
					return
			if BTN_HUB_VAULT_PACT.has_point(pos):
				hub_vault_open = false
				phase = Phase.PACT_PICK
				pact_enter_t = 0.0
				if sfx != null:
					sfx.play_page_turn(1)
				return
			if BTN_HUB_VAULT_CLOSE.has_point(pos) or not HUB_VAULT_RECT.has_point(pos):
				hub_vault_open = false
				if sfx != null:
					sfx.play_ui_click()
			return
		if _hub_top_menu_rect().grow(7.0).has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			return
		if _hub_top_mute_rect().grow(7.0).has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			return
		if _hub_swap_tab_rect().has_point(pos):
			hub_show_dealer = not hub_show_dealer
			if sfx != null:
				sfx.play_ui_click()
			return
		if _hub_pact_tab_rect().has_point(pos):
			phase = Phase.PACT_PICK
			pact_enter_t = 0.0
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if _hub_table_rect().has_point(pos):
			if resume_available and _load_run_save():
				if sfx != null:
					sfx.play_ui_click()
			elif prologue_seen:
				_transit_to("初 始 契 约", "「择一份旧世誓约，开启牌桌试炼」", func() -> void:
					phase = Phase.PACT_PICK
					pact_enter_t = 0.0
					hover_pick_idx = -1
				)
			else:
				_enter_prologue("pact")
			return
		if resume_available and _hub_new_rect().has_point(pos):
			confirm_new_game = not confirm_new_game
			if confirm_new_game:
				_show_toast("再次点击以清除旧牌局并开启新局")
			else:
				_clear_run_save()
				if prologue_seen:
					_transit_to("初 始 契 约", "「重洗命运牌库，再启钟楼试炼」", func() -> void:
						phase = Phase.PACT_PICK
						pact_enter_t = 0.0
						hover_pick_idx = -1
					)
				else:
					_enter_prologue("pact")
			return
		if _hub_back_rect().has_point(pos):
			phase = Phase.TITLE
			return
		return

	if phase == Phase.RACE_MODE:
		if race_mode != null:
			var r_act: String = str(race_mode.handle_click(pos, sfx, 0.0, _hub_nav_bottom_y()))
			_handle_race_mode_action(r_act)
		return

	if phase == Phase.CHRONICLE:
		var nav_bottom_c := _hub_nav_bottom_y()
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_c).has_point(pos):
				if ni == 0:
					_enter_world_hub(false)
					_open_hub_vault()
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 1:
					_hub_action_lock = false
					phase = Phase.ARCHIVE
					archive_tab = 0
					archive_page = 0
					archive_scroll_page = 0.0
					archive_reveal_t = 0.0
					if sfx != null:
						sfx.play_page_turn(1)
				elif ni == 2:
					_enter_world_hub(false)
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 3:
					_hub_action_lock = false
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
					if sfx != null:
						sfx.play_ui_click()
				return
		if BTN_CHRONICLE_BACK.has_point(pos):
			_enter_world_hub(false)
			return
		if BTN_CHRONICLE_REPLAY.grow(10).has_point(pos):
			_enter_prologue("chronicle")
			return
		if BTN_CHRONICLE_TAB_BOARD.has_point(pos):
			if chronicle_page != 0:
				chronicle_page = 0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, -1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if BTN_CHRONICLE_TAB_NOTES.has_point(pos):
			if chronicle_page != 1:
				chronicle_page = 1
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(1)
			return
		if chronicle_page == 0 and _chronicle_vera_hit_contains(pos):
			_enter_vera_story()
			return
		if chronicle_page == 0 and _chronicle_bridge_rect().has_point(pos):
			_enter_ash_bridge("map")
			return
		return

	if phase == Phase.PROLOGUE:
		if transition_director != null and transition_director.has_method("is_busy") and transition_director.is_busy():
			return
		if BTN_PROLOGUE_SKIP.has_point(pos):
			_finish_prologue()
			return
		# 3张秘仪塔罗牌：点击任意未翻开的牌立即翻面；全部翻开后点击火漆印碎印开局
		var all_flipped := prologue_cards_flipped[0] and prologue_cards_flipped[1] and prologue_cards_flipped[2]
		if not all_flipped:
			for pi in range(3):
				if not prologue_cards_flipped[pi] and _prologue_card_rect(pi).has_point(pos):
					prologue_cards_flipped[pi] = true
					prologue_card_flip_t[pi] = 0.01
					if grimoire_fx != null:
						grimoire_fx.emit_card_dust(_prologue_card_rect(pi).get_center(), CardData.COL_GOLD_BRIGHT, 16, 60.0, 180.0, 0.48)
					if sfx != null:
						sfx.play_page_turn(1)
					return
		_advance_prologue()
		return

	if phase == Phase.PACT_PICK:
		if BTN_ARCHIVE_BACK.has_point(pos):
			phase = Phase.WORLD_HUB
			if sfx != null:
				sfx.play_ui_click()
			return
		for i in range(CardData.STARTER_PACTS.size()):
			if _pact_hit_rect(i).has_point(pos):
				var pid := str(CardData.STARTER_PACTS[i]["id"])
				if sfx != null:
					sfx.play_ui_click()
				_start_new_game(pid)
				return
		return

	if phase == Phase.ARCHIVE:
		# 底部五槽主城导航栏无缝切换（密藏 / 牌典 / 牌局 / 竞速 / 残章）
		var arch_nav_y := _hub_nav_bottom_y()
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, arch_nav_y).has_point(pos):
				if ni == 0:
					_enter_world_hub(false)
					_open_hub_vault()
				elif ni == 1:
					pass
				elif ni == 2:
					_enter_world_hub(false)
				elif ni == 3:
					_hub_action_lock = false
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
				elif ni == 4:
					_hub_action_lock = false
					_enter_chronicle(false)
					if grimoire_fx != null:
						grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
				if sfx != null:
					sfx.play_ui_click()
				return
		if BTN_ARCHIVE_BACK.has_point(pos):
			phase = Phase.WORLD_HUB
			if sfx != null:
				sfx.play_ui_click()
			return
		if BTN_ARCHIVE_GEAR.has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			return
		if BTN_ARCHIVE_ADV_DECK.grow_individual(5, 10, 5, 12).has_point(pos):
			_open_adventure_deck_editor(Phase.ARCHIVE, false)
			return
		for t_i in range(4):
			if _archive_tab_rect(t_i).has_point(pos):
				if t_i != archive_tab:
					var old_r := _archive_tab_rect(archive_tab)
					var new_r := _archive_tab_rect(t_i)
					_archive_tab_slide_from = lerpf(_archive_tab_slide_from, old_r.get_center().x, _archive_tab_slide_t) if _archive_tab_slide_t < 1.0 else old_r.get_center().x
					_archive_tab_slide_x = new_r.get_center().x
					_archive_tab_slide_t = 1.0 if reduced_motion else 0.0
					# 连续切换分类时从当前透明度续播，不闪黑归零
					_archive_row_reveal_t = 1.0 if reduced_motion else minf(_archive_row_reveal_t, 0.36)
				var t_dir := 1 if t_i >= archive_tab else -1
				archive_tab = t_i
				archive_page = 0
				archive_scroll_page = 0.0
				_archive_snap_active = false
				_archive_pull_active = false
				_archive_pull_local_i = -1
				archive_reveal_t = 1.0 if reduced_motion else maxf(0.28, archive_reveal_t * 0.45)
				if sfx != null:
					sfx.play_page_turn(t_dir)
				return
		var items_page := _get_archive_items()
		var pages := maxi(1, int(ceil(float(items_page.size()) / float(ARCHIVE_PER_PAGE))))
		if BTN_ARCHIVE_PREV.grow_individual(5, 10, 5, 12).has_point(pos):
			var prev_p := clampi(archive_page - 1, 0, pages - 1)
			if prev_p != archive_page:
				archive_page = prev_p
				archive_reveal_t = 1.0
				_archive_pull_active = false
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if BTN_ARCHIVE_NEXT.grow_individual(5, 10, 5, 12).has_point(pos):
			var next_p := clampi(archive_page + 1, 0, pages - 1)
			if next_p != archive_page:
				archive_page = next_p
				archive_reveal_t = 1.0
				_archive_pull_active = false
				if sfx != null:
					sfx.play_page_turn(1)
			return
		for i in range(ARCHIVE_PER_PAGE):
			var item_i := archive_page * ARCHIVE_PER_PAGE + i
			if item_i < items_page.size() and _archive_card_hit_rect(i).has_point(pos):
				var raw_item := str(items_page[item_i])
				var base_id := _archive_item_base_id(raw_item)
				var want_s3 := raw_item.ends_with("#3")
				if raw_item.contains("+"):
					var fusion_parts := raw_item.split("+")
					if fusion_parts.size() >= 3:
						base_id = str(fusion_parts[2])
				if not _is_archive_card_unlocked(base_id, item_i):
					# 不可查看留锁与条件，走统一拒绝反馈不打开详情
					var lock_r := _archive_card_rect(i, archive_page)
					_trigger_reject_feedback(lock_r.get_center(), lock_r.size.x * 0.42, "牌局遭遇后解锁")
					return
				if reduced_motion:
					_open_card_inspector(base_id, false)
					if want_s3:
						inspect_preview_star = 3
				else:
					# 0–310 ms 从书页抽牌（角钉亮 -> 金线拉起旧槽压痕 -> 交 12 鉴赏）
					_archive_pull_active = true
					_archive_pull_t = 0.0
					_archive_pull_local_i = i
					_archive_pull_item = raw_item
					_archive_pull_card_id = base_id
					_archive_pull_star3 = want_s3
					_archive_pull_rect = _archive_card_rect(i, archive_page)
					_archive_pull_finger = pos
					if sfx != null:
						sfx.play_card_tick(i % 6)
				return
		return

	if phase == Phase.RELIC_PICK:
		if BTN_RELIC_SKIP.has_point(pos):
			stardust += 30
			_finish_blessing("放弃赐福，星屑 +30")
			return
		if BTN_RELIC_REROLL.has_point(pos) and not relic_rerolled:
			var reserve := _relic_reserve()
			if not reserve.is_empty():
				_shuffle_strings(reserve)
				for i in range(mini(reserve.size(), relic_choices.size())):
					relic_choices[i] = reserve[i]
				relic_rerolled = true
				_save_run_checkpoint()
				if sfx != null:
					sfx.play_page_turn(1)
			return
		for i in range(relic_choices.size()):
			if _relic_card_rect(i, relic_choices.size()).has_point(pos):
				var picked_relic := relic_choices[i]
				relics.append(picked_relic)
				_mark_discovered(picked_relic, true)
				_finish_blessing("获得赐福「%s」" % CardData.RELICS[picked_relic].name)
				return
		return

	if phase == Phase.CARD_PICK:
		for i in range(card_choices.size()):
			var cr := _pick_card_rect(i, card_choices.size())
			if cr.has_point(pos):
				var chosen: String = card_choices[i]
				var cname: String = CardData.CARDS[chosen]["name"]
				_mark_discovered(chosen, false)
				deck_in_fx.append({
					"id": chosen, "from": cr.get_center(), "to": _battle_button(BTN_DRAW).get_center(),
					"t": 0.0, "dur": 0.36,
				})
				draw_pile.append(chosen)
				card_choices.clear()
				if sfx != null:
					sfx.play_ui_click()
				_advance_to_next_wave("【%s】已入牌库 · 进入第 %d 波" % [cname, wave + 1])
				return
		if BTN_CARD_SKIP.has_point(pos):
			mana += 1
			card_choices.clear()
			if sfx != null:
				sfx.play_ui_click()
			_advance_to_next_wave("跳过择牌 · 灵气 +1，进入第 %d 波" % (wave + 1))
		return

	if phase == Phase.CHAPTER_CARD:
		phase = Phase.PREP
		_flush_pending_wave_draw()
		_save_run_checkpoint()
		if sfx != null:
			sfx.play_ui_click()
		return

	if phase == Phase.EVENT_NODE:
		var choices: Array = current_event.get("choices", [])
		for ci in range(choices.size()):
			if _event_choice_rect(ci).has_point(pos):
				_apply_event_choice(str(choices[ci]["id"]))
				return
		return

	if phase == Phase.WORKSHOP:
		if not workshop_rerolled and BTN_WORKSHOP_REROLL.has_point(pos):
			if stardust >= 25:
				stardust -= 25
				workshop_rerolled = true
				_roll_workshop_stock()
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("星屑重铸：已刷新旧书商残页货架")
				_save_run_checkpoint()
			else:
				_show_toast("星屑不足（刷新需要 25 星屑）")
				if sfx != null:
					sfx.play_deny()
			return
		for wi in range(workshop_cards.size()):
			if not workshop_bought[wi] and _workshop_card_rect(wi).has_point(pos):
				if stardust >= 60:
					stardust -= 60
					workshop_bought[wi] = true
					draw_pile.append(workshop_cards[wi])
					_mark_discovered(workshop_cards[wi], false)
					if sfx != null:
						sfx.play_ui_click()
					_show_toast("购入【%s】已放入牌库" % CardData.CARDS[workshop_cards[wi]]["name"])
					_save_run_checkpoint()
				else:
					_show_toast("星屑不足（需要 60 星屑）")
					if sfx != null:
						sfx.play_deny()
				return
		if not workshop_purged and BTN_WORKSHOP_PURGE.has_point(pos):
			if stardust >= 50:
				var purged_id := _purge_one_basic_card()
				if purged_id != "":
					stardust -= 50
					workshop_purged = true
					if sfx != null:
						sfx.play_ui_click()
					var pname := str(_card_def(purged_id).get("name", purged_id))
					_show_toast("已焚毁基础牌【%s】，牌组更精炼！" % pname)
					_save_run_checkpoint()
				else:
					_show_toast("牌库中已无基础牌可删")
					if sfx != null:
						sfx.play_deny()
			else:
				_show_toast("星屑不足（需要 50 星屑）")
				if sfx != null:
					sfx.play_deny()
			return
		if not workshop_upgraded and BTN_WORKSHOP_UPGRADE.has_point(pos):
			if stardust >= 55:
				var up_id := _upgrade_one_deck_card()
				if up_id != "":
					stardust -= 55
					workshop_upgraded = true
					if grimoire_fx != null:
						grimoire_fx.emit_card_dust(BTN_WORKSHOP_UPGRADE.get_center(), CardData.COL_GOLD_BRIGHT, 18, 65.0, 210.0, 0.56)
					if sfx != null:
						sfx.play_fusion()
					_show_toast("鎏金铭刻成功！【%s】已强化升级" % str(_card_def(up_id).get("name", up_id)))
					_save_run_checkpoint()
				else:
					_show_toast("牌组中已无待升级的卡牌")
					if sfx != null:
						sfx.play_deny()
			else:
				_show_toast("星屑不足（鎏金升级需要 55 星屑）")
				if sfx != null:
					sfx.play_deny()
			return
		if not workshop_healed and BTN_WORKSHOP_HEAL.has_point(pos):
			if stardust >= 40:
				stardust -= 40
				workshop_healed = true
				hp = mini(MAX_HP, hp + 500)
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("石碑祈愿：道心回复 +500")
				_save_run_checkpoint()
			else:
				_show_toast("星屑不足（需要 40 星屑）")
				if sfx != null:
					sfx.play_deny()
			return
		if BTN_WORKSHOP_LEAVE.has_point(pos) or BTN_WORKSHOP_BACK.has_point(pos):
			if sfx != null:
				sfx.play_ui_click()
			_open_chapter_or_prep("离开秘仪工坊 · 迎战第 %d 波" % wave)
			return
		return

	if phase == Phase.TRUE_ENDING:
		ending_step += 1
		ending_char_t = 0.0
		if sfx != null:
			sfx.play_ui_click()
		if ending_step >= CardData.TRUE_ENDING_LINES.size():
			_enter_victory_report()
		return

	if phase == Phase.BOSS_WAGER:
		for wi in range(3):
			if _boss_wager_slip_rect(wi).has_point(pos):
				boss_wager_tier = wi
				if sfx != null:
					sfx.play_ui_click()
				return
		if BTN_WAGER_CONFIRM.has_point(pos):
			boss_wager_resolved_wave = wave
			phase = Phase.PREP
			_start_wave()
			if sfx != null:
				sfx.play_fusion()
		return

	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		var win_end := (phase == Phase.VICTORY)
		if win_end and BTN_END_CALAMITY.has_point(pos):
			calamity_level += 1
			_start_new_game(selected_pact_id)
			if sfx != null:
				sfx.play_fusion()
			return
		var retry := BTN_END_RETRY if win_end else BTN_DEFEAT_RETRY
		if retry.has_point(pos):
			_clear_run_save()
			_start_new_game(selected_pact_id)
			if sfx != null:
				sfx.play_ui_click()
			return
		var hub_btn := BTN_END_HUB_WIN if win_end else BTN_END_HUB_LOSE
		if hub_btn.has_point(pos):
			_enter_world_hub()
		return

	if _battle_tool_rect(BTN_CODEX).has_point(pos):
		_cancel_prep_tactical_mode()
		codex_open = not codex_open
		selected_hand_idx = -1
		if codex_open:
			codex_open_t = 0.0
			if grimoire_fx != null:
				grimoire_fx.emit_card_dust(CODEX_RECT.get_center(), CardData.COL_GOLD_BRIGHT, 16, 60.0, 210.0, 0.56)
			if sfx != null:
				sfx.play_page_turn(1)
		elif sfx != null:
			sfx.play_page_turn(-1)
		return

	if _battle_button(BTN_SPEED).has_point(pos):
		battle_speed = 2.0 if battle_speed < 1.5 else 1.0
		_save_meta_save()
		if sfx != null:
			sfx.play_ui_click()
		_show_toast("已切换至 2× 战斗倍速" if battle_speed > 1.5 else "已恢复 1× 常速")
		return

	if _battle_tool_rect(BTN_MUTE).has_point(pos):
		if sfx != null:
			var now_muted := sfx.toggle_mute()
			_save_meta_save()
			if not now_muted:
				sfx.play_ui_click()
			_show_toast("已开启音效" if not now_muted else "已静音")
		return

	if _battle_tool_rect(BTN_RESET).has_point(pos):
		_cancel_prep_tactical_mode()
		menu_open = true
		if sfx != null:
			sfx.play_ui_click()
		queue_redraw()
		return

	if _battle_button(BTN_DRAW).has_point(pos):
		if _closing_wave():
			return
		if hand.size() >= MAX_HAND:
			_trigger_reject_feedback(_battle_button(BTN_DRAW).get_center(), 84.0, "手牌已满 %d/%d" % [hand.size(), MAX_HAND])
		elif _is_adventure_battle() and draw_pile.is_empty() and discard_pile.is_empty():
			_trigger_reject_feedback(_battle_button(BTN_DRAW).get_center(), 84.0, "牌库已空")
		elif mana < DRAW_COST:
			_trigger_reject_feedback(_battle_button(BTN_DRAW).get_center(), 84.0, "需 %d · 现有 %d" % [DRAW_COST, mana])
		else:
			_clear_reject_feedback()
			mana -= DRAW_COST
			_draw_cards(1)
			if sfx != null:
				sfx.play_ui_click()
		return

	if _battle_button(BTN_WAVE).has_point(pos) and phase == Phase.PREP:
		_cancel_prep_tactical_mode()
		if wave_preview_is_boss and boss_wager_resolved_wave != wave:
			_enter_boss_wager()
			return
		_start_wave()
		if sfx != null:
			sfx.play_ui_click()
		return

	# 战斗中的暗牌整格都是主动引爆热区。优先于手牌选中状态处理，避免玩家
	# 选中下一张牌后点击场上盖卡却被误判为再次出牌。
	var direct_battle_cell := _pos_to_cell(pos)
	if phase == Phase.BATTLE and direct_battle_cell.x >= 0 and grid_traps.has(direct_battle_cell):
		_try_swipe_detonate_at(pos)
		return

	for i in range(hand.size()):
		if _hand_card_rect(i).has_point(pos):
			selected_hand_idx = -1 if selected_hand_idx == i else i
			if sfx != null:
				sfx.play_ui_click()
			return

	if selected_hand_idx >= 0:
		var cell := _pick_board_cell(pos, selected_hand_idx)
		if cell.x >= 0:
			_try_play_card(selected_hand_idx, cell)
			return
	elif phase == Phase.BATTLE:
		var bcell := _pick_board_cell(pos)
		if bcell.x >= 0 and grid_units.has(bcell):
			var bu: Dictionary = grid_units[bcell]
			_open_card_inspector(str(bu["id"]), false, bu.get("fusion", {}), bcell)
			return
	elif phase == Phase.PREP:
		var pcell := _pick_board_cell(pos)
		if pcell.x >= 0 and grid_units.has(pcell):
			var pu: Dictionary = grid_units[pcell]
			_open_card_inspector(str(pu["id"]), false, pu.get("fusion", {}), pcell)
			return
		if pcell.x >= 0 and grid_traps.has(pcell):
			_open_card_inspector(str(grid_traps[pcell]["id"]), false)
			return

	selected_hand_idx = -1

func _execute_pressed_button(btn_id: String) -> void:
	match btn_id:
		"draw":
			_handle_click(_battle_button(BTN_DRAW).get_center())
		"wave":
			_handle_click(_battle_button(BTN_WAVE).get_center())
		"speed":
			_handle_click(_battle_button(BTN_SPEED).get_center())
		"codex":
			_handle_click(_battle_tool_rect(BTN_CODEX).get_center())
		"mute":
			_handle_click(_battle_tool_rect(BTN_MUTE).get_center())
		"reset":
			_handle_click(_battle_tool_rect(BTN_RESET).get_center())
		"prep_reposition":
			_toggle_prep_reposition_mode()
		"prep_mulligan":
			_toggle_prep_mulligan_mode()
		"vera_proofread":
			_open_vera_proofread_modal()
		"inspect_recall":
			if inspect_card_id != "" and phase == Phase.PREP and inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
				_recall_board_unit(inspect_board_cell)
				_close_card_inspector()
		"inspect_star":
			if inspect_card_id != "" and not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2:
				_toggle_inspector_preview_star()
		# 07 启动封面
		"title_mute":
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
		"title_settings":
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			queue_redraw()
		"title_start":
			if _title_nav_lock or _is_curtain_blocking():
				return
			if resume_available:
				_title_nav_lock = true
				if _load_run_save():
					if sfx != null:
						sfx.play_title_enter()
				else:
					_title_nav_lock = false
					_show_toast("读取存档失败，保留原地")
			else:
				_title_nav_lock = true
				if sfx != null:
					sfx.play_title_enter()
				_enter_from_title()
		"title_continue":
			if _title_nav_lock or _is_curtain_blocking():
				return
			_title_nav_lock = true
			if sfx != null:
				sfx.play_title_enter()
			if resume_available:
				_enter_prologue("pact")
			else:
				_enter_from_title()
		# 01 缄默密室（不含 15 密藏抽屉内部）
		"hub_table":
			if _hub_action_lock or _is_curtain_blocking():
				return
			_hub_action_lock = true
			_hub_seat_twist_t = 0.22
			confirm_new_game = false
			if resume_available:
				if _load_run_save():
					if sfx != null:
						sfx.play_page_turn(1)
				else:
					_hub_action_lock = false
					_show_toast("读取存档失败，保留原地")
			elif prologue_seen:
				if sfx != null:
					sfx.play_page_turn(1)
				_transit_to("初 始 契 约", "「择一份旧世誓约，开启牌桌试炼」", func() -> void:
					_enter_pact_pick()
				)
			else:
				_enter_prologue("pact")
		"hub_new":
			if _hub_action_lock or _is_curtain_blocking() or not resume_available:
				return
			if not confirm_new_game:
				confirm_new_game = true
				if sfx != null:
					sfx.play_ui_click()
				_show_toast("再次点击确认：将清除当前续局进度并开启新局")
			else:
				confirm_new_game = false
				_hub_action_lock = true
				_clear_run_save()
				if sfx != null:
					sfx.play_fusion()
				if prologue_seen:
					_transit_to("初 始 契 约", "「重洗命运牌库，再启钟楼试炼」", func() -> void:
						_enter_pact_pick()
					)
				else:
					_enter_prologue("pact")
		"hub_pact":
			if _hub_action_lock or _is_curtain_blocking():
				return
			_hub_action_lock = true
			_enter_pact_pick()
			if sfx != null:
				sfx.play_page_turn(1)
		"hub_dossier":
			if _hub_action_lock or _is_curtain_blocking():
				return
			if not hub_daily_claimed:
				_open_hub_vault()
				if sfx != null:
					sfx.play_ui_click()
			else:
				_hub_action_lock = true
				_enter_pact_pick()
				if sfx != null:
					sfx.play_page_turn(1)
		"hub_swap":
			hub_show_dealer = not hub_show_dealer
			_hub_guard_react_t = 0.0
			_hub_guard_punch_t = 0.0
			_hub_guard_blend_u = 0.0
			_hub_guard_flash_t = 0.0
			_hub_idle_t = 0.0
			if sfx != null:
				sfx.play_ui_click()
		"hub_guardian":
			if not hub_show_dealer:
				_hub_guard_react_t = 2.4
				_hub_guard_punch_t = 0.28
				_hub_guard_flash_t = 0.16
				_hub_guard_line_idx = (_hub_guard_line_idx + 1) % HUB_GUARDIAN_REACT_LINES.size()
				# 贴纸原图自带倾斜角，仅叠加轻微动态倾角变化
				_hub_guard_stamp_rot = -0.03 if (_hub_guard_line_idx % 2 == 0) else 0.02
				_hub_idle_t = 0.0
				if sfx != null:
					sfx.play_card_tick(_hub_guard_line_idx % 3)
		"hub_menu":
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
		"hub_mute":
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
		"hub_back":
			_title_returned = true
			_title_nav_lock = false
			title_intro_t = TITLE_INTRO_SECONDS
			phase = Phase.TITLE
			if sfx != null:
				sfx.play_ui_click()
		"hub_nav_0", "hub_nav_1", "hub_nav_2", "hub_nav_3", "hub_nav_4":
			if _hub_action_lock or _is_curtain_blocking():
				return
			var ni := int(btn_id.substr(8))
			if ni == 2:
				# 点当前已在的牌局槽只回正，不重触发
				hub_vault_open = false
				confirm_new_game = false
				if sfx != null:
					sfx.play_ui_click()
			elif ni == 0:
				if hub_vault_open:
					_close_hub_vault()
				else:
					_open_hub_vault()
				confirm_new_game = false
				if sfx != null:
					sfx.play_ui_click()
			elif ni == 1:
				_hub_action_lock = true
				hub_vault_open = false
				phase = Phase.ARCHIVE
				archive_tab = 0
				archive_page = 0
				archive_scroll_page = 0.0
				archive_reveal_t = 0.0
				if sfx != null:
					sfx.play_page_turn(1)
			elif ni == 3:
				_hub_action_lock = true
				hub_vault_open = false
				phase = Phase.RACE_MODE
				if race_mode != null:
					race_mode.enter_setup()
				if sfx != null:
					sfx.play_page_turn(1)
			elif ni == 4:
				_hub_action_lock = true
				hub_vault_open = false
				_enter_chronicle(false)
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
				if sfx != null:
					sfx.play_page_turn(1)
		# 03 三牌序章
		"prologue_skip":
			if not _prologue_finishing:
				_finish_prologue()
		"prologue_seal":
			if not _prologue_finishing and not prologue_seal_crushed:
				_advance_prologue()
		# 08 初始契约
		"pact_back":
			_enter_world_hub(false)
			if sfx != null:
				sfx.play_ui_click()
		# 05 第零筹码：锁档后 75ms 闷响 + 180ms 退开，仅调一次 _start_wave
		"wager_confirm":
			if not _wager_confirming and phase == Phase.BOSS_WAGER:
				_wager_confirming = true
				_wager_confirm_t = 0.0
				_wager_confirm_sound_done = false
				if sfx != null:
					sfx.play_fusion()
		# 09 战后择牌：只入库一次并立即撤掉其余入场动画；22% 宽卡背飞向牌库/左下纸缝
		"pick_card_0", "pick_card_1", "pick_card_2":
			if phase != Phase.CARD_PICK or _card_pick_committing or _card_pick_skipping:
				return
			var idx_p := int(btn_id.substr(10))
			if idx_p < 0 or idx_p >= card_choices.size() or not _is_pick_card_settled(idx_p):
				return
			var chosen: String = card_choices[idx_p]
			var cr := _pick_card_rect(idx_p, card_choices.size())
			_mark_discovered(chosen, false)
			draw_pile.append(chosen) # 数据严格只入库一次
			_card_pick_committing = true
			_card_pick_chosen_idx = idx_p
			_card_pick_commit_t = 0.0
			_card_pick_commit_id = chosen
			_card_pick_commit_from = cr.get_center()
			# 若下一阶段非牌桌（如奇遇/工坊），落向左下纸缝而不落向跳过按钮
			var next_w := wave + 1
			var next_has_deck := not (next_w == 3 or next_w == 7 or next_w == 5 or next_w == 8)
			_card_pick_commit_to = _battle_button(BTN_DRAW).get_center() if next_has_deck else Vector2(48.0, 1140.0)
			# 立即撤掉其余未完成入场动画
			for ai in range(card_pick_anim.size()):
				card_pick_anim[ai]["delay"] = 0.0
				card_pick_anim[ai]["t"] = float(card_pick_anim[ai].get("dur", 0.48))
				card_pick_anim[ai]["flip_t"] = 1.0
				card_pick_anim[ai]["yaw_deg"] = 180.0
			if sfx != null:
				sfx.play_page_turn(1)
		"pick_skip":
			if phase != Phase.CARD_PICK or _card_pick_committing or _card_pick_skipping:
				return
			mana += 1
			_card_pick_skipping = true
			_card_pick_skip_t = 0.0
			if sfx != null:
				sfx.play_ui_click()
		# 10 灰雾奇遇：松手确认落秤 7° 后单次执行 _apply_event_choice
		"event_choice_0", "event_choice_1", "event_choice_2", "event_choice_3":
			if phase != Phase.EVENT_NODE or _event_confirm_id != "":
				return
			var e_idx := int(btn_id.substr(13))
			var choices: Array = current_event.get("choices", [])
			_event_hold_idx = -1
			_event_hold_t = 0.0
			if e_idx >= 0 and e_idx < choices.size():
				_event_confirm_id = str(choices[e_idx]["id"])
				_event_confirm_t = 0.0
				_event_scale_target = 7.0
				if sfx != null:
					sfx.play_unit_place()
		# 11 秘仪工坊：与绘制共用同一份权威价格与资格查询，拒绝绝不先飞钱
		"ws_buy_0", "ws_buy_1", "ws_buy_2":
			_execute_workshop_action(btn_id.substr(3))
		"ws_reroll":
			_execute_workshop_action("reroll")
		"ws_purge":
			_execute_workshop_action("purge")
		"ws_upgrade":
			_execute_workshop_action("upgrade")
		"ws_heal":
			_execute_workshop_action("heal")
		"ws_leave", "ws_back":
			if phase == Phase.WORKSHOP:
				_clear_reject_feedback()
				if sfx != null:
					sfx.play_ui_click()
				_open_chapter_or_prep("离开秘仪工坊 · 迎战第 %d 波" % wave)
		# 06 塔罗战报（仅胜利战报；防连点重入，再开只重建一次，不播「已保存」提示）
		"victory_calamity":
			if phase == Phase.VICTORY and not _victory_action_lock:
				_victory_action_lock = true
				calamity_level += 1
				_start_new_game(selected_pact_id)
				if sfx != null:
					sfx.play_fusion()
		"victory_retry":
			if phase == Phase.VICTORY and not _victory_action_lock:
				_victory_action_lock = true
				_clear_run_save()
				_start_new_game(selected_pact_id)
				if sfx != null:
					sfx.play_ui_click()
		"victory_hub":
			if phase == Phase.VICTORY and not _victory_action_lock:
				_victory_action_lock = true
				_enter_world_hub()
		# 13 缄默残章（仅线索归档与重温序章返回恢复原页，不动 15 密藏抽屉）
		"chronicle_back":
			if phase == Phase.CHRONICLE:
				_enter_world_hub(false)
				if sfx != null:
					sfx.play_ui_click()
		"chronicle_replay":
			if phase == Phase.CHRONICLE:
				_chronicle_return_page = chronicle_page
				_enter_prologue("chronicle")
		"chronicle_tab_board":
			if phase == Phase.CHRONICLE and chronicle_page != 0:
				chronicle_page = 0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, -1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(-1)
		"chronicle_tab_notes":
			if phase == Phase.CHRONICLE and chronicle_page != 1:
				chronicle_page = 1
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(1)
		"chronicle_vera":
			if phase == Phase.CHRONICLE and chronicle_page == 0:
				_enter_vera_story()
		"chronicle_bridge":
			if phase == Phase.CHRONICLE and chronicle_page == 0:
				_enter_ash_bridge("map")
		"chronicle_nav_0", "chronicle_nav_1", "chronicle_nav_2", "chronicle_nav_3", "chronicle_nav_4":
			if phase == Phase.CHRONICLE:
				var cni := int(btn_id.substr(14))
				if cni == 0:
					_enter_world_hub(false)
					hub_vault_open = true
					if sfx != null:
						sfx.play_ui_click()
				elif cni == 1:
					phase = Phase.ARCHIVE
					archive_tab = 0
					archive_page = 0
					archive_scroll_page = 0.0
					archive_reveal_t = 0.0
					if sfx != null:
						sfx.play_page_turn(1)
				elif cni == 2:
					_enter_world_hub(false)
					hub_vault_open = false
					if sfx != null:
						sfx.play_ui_click()
				elif cni == 3:
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
					if sfx != null:
						sfx.play_ui_click()
		# 15 缄默密藏
		"vault_close":
			_close_hub_vault()
		"vault_gift":
			if not hub_daily_claimed:
				hub_daily_claimed = true
				stardust += 30
				_vault_gift_sparks.clear()
				if not reduced_motion:
					for gi in range(3):
						_vault_gift_sparks.append({
							"from": BTN_HUB_VAULT_GIFT.get_center() + Vector2(60.0 + float(gi) * 14.0, 0.0),
							"to": BTN_HUB_VAULT_GIFT.get_center() + Vector2(-72.0, 0.0),
							"t": -float(gi) * 0.04,
							"dur": 0.28,
						})
				if sfx != null:
					sfx.play_fusion()
				_show_toast("烛火馈赠：已领取 +30 星屑")
			else:
				_trigger_reject_feedback(BTN_HUB_VAULT_GIFT.get_center(), 110.0, "今日馈赠已领取")
		"vault_pact":
			_vault_closing = false
			hub_vault_open = false
			_vault_ready = false
			_enter_pact_pick()
			if sfx != null:
				sfx.play_page_turn(1)
		"vault_cal_0", "vault_cal_1", "vault_cal_2":
			var c_idx_v := int(btn_id.substr(10))
			var tier_v := _vault_tier(c_idx_v)
			if tier_v <= unlocked_calamity:
				if calamity_level != tier_v:
					calamity_level = tier_v
					if sfx != null:
						sfx.play_card_tick(c_idx_v)
			else:
				var crow_v := _calamity_row(c_idx_v)
				_trigger_reject_feedback(crow_v.get_center(), crow_v.size.x * 0.42, "通关上一阶后解锁")
		"vault_theme_0", "vault_theme_1", "vault_theme_2":
			var t_idx_v := int(btn_id.substr(12))
			if hub_theme_idx != t_idx_v:
				_vault_theme_from_tint = _vault_theme_cur_tint
				hub_theme_idx = t_idx_v
				_vault_theme_blend_t = 1.0 if reduced_motion else 0.0
				if reduced_motion:
					_vault_theme_cur_tint = _vault_target_tint(hub_theme_idx)
				if sfx != null:
					sfx.play_bronze_seal_stamp(0)
				var theme_names: Array[String] = ["黑曜烛火", "深渊银月", "绯红蚀日"]
				_show_toast("密室氛围已切换为【%s】" % theme_names[t_idx_v])
		"vault_nav_0", "vault_nav_1", "vault_nav_2", "vault_nav_3", "vault_nav_4":
			var vni := int(btn_id.substr(10))
			if vni == 0 or vni == 2:
				_close_hub_vault()
			else:
				_vault_closing = false
				hub_vault_open = false
				_vault_ready = false
				if vni == 1:
					phase = Phase.ARCHIVE
					archive_tab = 0
					archive_page = 0
					archive_scroll_page = 0.0
					archive_reveal_t = 0.0
					if sfx != null:
						sfx.play_page_turn(1)
				elif vni == 3:
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
					if sfx != null:
						sfx.play_page_turn(1)
				elif vni == 4:
					_enter_chronicle(false)
					if sfx != null:
						sfx.play_page_turn(1)
		# 16 契约赐福
		"relic_skip":
			if phase == Phase.RELIC_PICK and not _relic_committing:
				stardust += 30
				_finish_blessing("放弃赐福，星屑 +30")
		"relic_reroll":
			if phase == Phase.RELIC_PICK and not _relic_committing:
				if relic_rerolled:
					_trigger_reject_feedback(BTN_RELIC_REROLL.get_center(), 84.0, "本轮已重掷")
				else:
					var reserve := _relic_reserve()
					if reserve.is_empty():
						_trigger_reject_feedback(BTN_RELIC_REROLL.get_center(), 84.0, "无更多候选赐福")
					else:
						_shuffle_strings(reserve)
						for ri in range(mini(reserve.size(), relic_choices.size())):
							relic_choices[ri] = reserve[ri]
						relic_rerolled = true
						_relic_enter_t = 0.50 if reduced_motion else 0.0
						_save_run_checkpoint()
						if sfx != null:
							sfx.play_page_turn(1)
		"relic_card_0", "relic_card_1", "relic_card_2":
			if phase == Phase.RELIC_PICK and not _relic_committing:
				var pick_i := int(btn_id.substr(11))
				if pick_i >= 0 and pick_i < relic_choices.size():
					var picked_r := relic_choices[pick_i]
					var from_c := _relic_card_rect(pick_i, relic_choices.size()).get_center()
					var new_slot := relics.size()
					relics.append(picked_r)
					_mark_discovered(picked_r, true)
					var to_c := _relic_slot_center(new_slot) if new_slot < MAX_RELICS else Vector2(654.0, 58.0 + _battle_header_y())
					_relic_pending_table_pulse_id = picked_r
					_relic_committing = true
					_relic_commit_t = 0.0
					_relic_commit_id = picked_r
					_relic_commit_idx = pick_i
					_relic_commit_from = from_c
					_relic_commit_to = to_c
					_relic_commit_slot = new_slot
					_relic_lock_sound_done = false
					# 只读飞行副本，即便切入 09 也不中断余光
					_relic_fly_copy = {"id": picked_r, "from": from_c, "to": to_c, "t": 0.0, "dur": 0.14 if reduced_motion else 0.48}
					if sfx != null:
						sfx.play_card_tick(pick_i)
		# 18 败局战报
		"defeat_hub":
			if phase == Phase.DEFEAT and not _defeat_action_lock:
				_defeat_action_lock = true
				_enter_world_hub()
		"defeat_retry":
			if phase == Phase.DEFEAT and not _defeat_action_lock:
				_defeat_action_lock = true
				_clear_run_save()
				_start_new_game(selected_pact_id)
				if sfx != null:
					sfx.play_ui_click()

func _enter_chronicle(preserve_page: bool = false) -> void:
	phase = Phase.CHRONICLE
	if preserve_page:
		chronicle_page = clampi(_chronicle_return_page, 0, 1)
	_chronicle_new_notes.clear()
	for note_id: String in unlocked_notes:
		if not _chronicle_archived_notes.has(note_id):
			_chronicle_new_notes.append(note_id)
	# 仅当 unlocked_notes 确有新增未归档记录且非减弱动态时播放 0–900 ms 线索归档
	if not _chronicle_new_notes.is_empty() and not reduced_motion:
		_chronicle_archive_fx_t = 0.0
	else:
		_chronicle_archive_fx_t = 0.90
		_mark_chronicle_notes_archived()

func _mark_chronicle_notes_archived() -> void:
	for note_id: String in unlocked_notes:
		if not _chronicle_archived_notes.has(note_id):
			_chronicle_archived_notes.append(note_id)
	_chronicle_new_notes.clear()

func _enter_victory_report() -> void:
	phase = Phase.VICTORY
	_victory_action_lock = false
	_victory_stamp_t = 0.94 if reduced_motion else 0.0
	_victory_stamp_sound_done = reduced_motion
	_victory_fibers.clear()

# ── 15 缄默密藏 helpers ───────────────────────────────────────────────────────
func _vault_target_tint(idx: int) -> Color:
	var has_art := TarotRenderer.get_tex("res://assets/ui/hub_silent_chamber_bg.png") != null
	match clampi(idx, 0, 2):
		1:
			return Color(0.76, 0.86, 1.0, 1.0) if has_art else Color(0.42, 0.48, 0.62, 1.0)
		2:
			return Color(1.0, 0.72, 0.68, 1.0) if has_art else Color(0.62, 0.38, 0.36, 1.0)
		_:
			return Color(0.96, 0.93, 0.89, 1.0) if has_art else Color(0.56, 0.50, 0.44, 1.0)

func _open_hub_vault() -> void:
	hub_vault_open = true
	_vault_closing = false
	_vault_close_t = 0.0
	_vault_open_t = 0.44 if reduced_motion else 0.0
	_vault_ready = reduced_motion
	_vault_theme_hold_idx = -1
	_vault_theme_cur_tint = _vault_target_tint(hub_theme_idx)
	_vault_theme_from_tint = _vault_theme_cur_tint
	_vault_theme_blend_t = 1.0
	_vault_gift_sparks.clear()

func _close_hub_vault() -> void:
	if not hub_vault_open or _vault_closing:
		return
	_vault_closing = true
	_vault_close_t = 0.16 if reduced_motion else 0.0
	_vault_ready = false
	_vault_theme_hold_idx = -1
	if sfx != null:
		sfx.play_ui_click()

# ── 16 契约赐福 helpers ───────────────────────────────────────────────────────
func _enter_relic_pick() -> void:
	phase = Phase.RELIC_PICK
	_relic_enter_t = 0.50 if reduced_motion else 0.0
	_relic_hold_idx = -1
	_relic_hold_t = 0.0
	_relic_committing = false
	_relic_commit_t = 0.0
	_relic_commit_id = ""
	_relic_commit_idx = -1
	_relic_lock_sound_done = false
	_relic_guard_ms = Time.get_ticks_msec() + 140

func _has_resonance(family: String) -> bool:
	return battle_context == "classic" and Eclipse.family_count(relics, family) >= 2

func _is_relic_synergy(rid: String) -> bool:
	if Eclipse.family_count(relics, Eclipse.family(rid)) == 1:
		return true
	var trap_count := 0
	var high_cost_count := 0
	for cid: String in (hand + draw_pile + discard_pile):
		if CardData.has_card(cid):
			var cdef := _card_def(cid)
			if int(cdef.get("type", -1)) == CardData.CardType.TRAP:
				trap_count += 1
			if int(cdef.get("cost", 1)) >= 3:
				high_cost_count += 1
	match rid:
		"eye", "hourglass", "keys":
			return trap_count >= 2
		"compass":
			return high_cost_count >= 2 or grid_units.size() >= 3
		"chalice", "bell":
			return hp <= int(MAX_HP * 0.72)
		"crown":
			for u: Dictionary in grid_units.values():
				if _unit_star(u) >= 2:
					return true
			return false
	return false

# ── 17 章节揭幕唯一出口 ──────────────────────────────────────────────────────
func _exit_chapter_card(from_skip: bool = false) -> void:
	if phase != Phase.CHAPTER_CARD or _chapter_exiting:
		return
	_chapter_exiting = true
	_chapter_fibers.clear()
	if sfx != null and from_skip:
		sfx.cancel_delayed_ui_sfx()
		sfx.play_ui_click()
	phase = Phase.PREP
	_flush_pending_wave_draw()
	_save_run_checkpoint()
	_chapter_exiting = false

# ── 18 败局战报入口 ──────────────────────────────────────────────────────────
func _enter_defeat_report() -> void:
	hp = 0
	phase = Phase.DEFEAT
	_clear_run_save()
	shake_timer = 0.0
	shake_strength = 0.0
	drag_hand_idx = -1
	is_dragging = false
	swipe_detonate_active = false
	swipe_detonate_trail.clear()
	if vfx != null:
		vfx.chain_stamps.clear()
	_defeat_ignore_release = true
	_defeat_action_lock = false
	_defeat_t = 0.80 if reduced_motion else 0.0
	_defeat_paper_sound_done = reduced_motion
	_defeat_debris.clear()
	_defeat_ash.clear()
	if not reduced_motion:
		for di in range(10):
			_defeat_debris.append({
				"pos": Vector2(rng.randf_range(260.0, 460.0), rng.randf_range(380.0, 560.0)),
				"vel": Vector2(rng.randf_range(-55.0, 55.0), rng.randf_range(-60.0, 40.0)),
				"r": rng.randf_range(2.5, 5.2),
			})
		for ai in range(8):
			_defeat_ash.append({
				"pos": Vector2(rng.randf_range(175.0, 545.0), rng.randf_range(420.0, 920.0)),
				"vel": Vector2(rng.randf_range(-8.0, 8.0), rng.randf_range(-34.0, -18.0)),
				"r": rng.randf_range(1.6, 3.2),
			})
	if sfx != null:
		sfx.cancel_delayed_ui_sfx()
		sfx.play_defeat()

# ── 19 日蚀终局入口与单步推进 ────────────────────────────────────────────────
func _enter_true_ending() -> void:
	phase = Phase.TRUE_ENDING
	ending_step = 0
	ending_char_t = 0.0
	_ending_step_t = 0.0
	_ending_mask_cracked = false
	_ending_crack_t = 0.0
	_ending_crack_sound_done = false
	_ending_shards.clear()
	_ending_press_down = false

func _advance_true_ending() -> void:
	_ending_shards.clear()
	ending_step += 1
	ending_char_t = 0.0
	_ending_step_t = 0.0
	if ending_step >= 2:
		_ending_mask_cracked = true
		_ending_crack_t = 0.98
	if ending_step >= CardData.TRUE_ENDING_LINES.size():
		if sfx != null:
			sfx.cancel_delayed_ui_sfx()
		_enter_victory_report()
	elif sfx != null:
		sfx.play_ui_click()

# ── 20 系统菜单与融合典籍 helpers ────────────────────────────────────────────
func _start_recipe_preview(row_idx: int, from_menu: bool) -> void:
	if row_idx < 0 or row_idx >= CardData.FUSIONS.size():
		return
	confirm_new_game = false
	_recipe_inspect_active = true
	_recipe_inspect_row = row_idx
	_recipe_inspect_from_menu = from_menu
	_recipe_inspect_t = 0.0
	if sfx != null:
		sfx.play_ui_click()

func _execute_menu_action(btn_id: String) -> void:
	match btn_id:
		"menu_close":
			menu_open = false
			confirm_new_game = false
			if sfx != null:
				sfx.play_ui_click()
		"menu_mute":
			confirm_new_game = false
			if sfx != null:
				var now_muted := sfx.toggle_mute()
				if not now_muted:
					sfx.play_ui_click()
			_menu_toggle_fx["mute"] = 0.0
			_save_meta_save()
		"menu_haptic":
			confirm_new_game = false
			if sfx != null:
				var h_on := sfx.toggle_haptics()
				if h_on:
					sfx.play_ui_click()
			_menu_toggle_fx["haptic"] = 0.0
			_save_meta_save()
		"menu_speed":
			confirm_new_game = false
			battle_speed = 2.0 if battle_speed < 1.5 else 1.0
			_menu_toggle_fx["speed"] = 0.0
			_save_meta_save()
			if sfx != null:
				sfx.play_ui_click()
		"menu_save_home":
			confirm_new_game = false
			if _is_ash_bridge_battle():
				if phase == Phase.PREP:
					if not _save_ash_bridge_checkpoint():
						menu_open = false
						_vera_checkpoint_retry_state = {"action": "bridge_exit_to_chronicle"}
						_vera_end_modal = {
							"kind": "checkpoint_fail",
							"context": AshBridgeScript.BATTLE_ID,
							"title": "进度保存失败",
							"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试。",
						}
						queue_redraw()
						return
				menu_open = false
				_exit_ash_bridge_to_chronicle()
				if sfx != null:
					sfx.play_ui_click()
				return
			if _is_vera_gate_battle():
				if phase == Phase.PREP:
					if not _save_vera_active_battle_checkpoint():
						menu_open = false
						_vera_checkpoint_retry_state = {"action": "exit_to_chronicle"}
						_vera_end_modal = {
							"kind": "checkpoint_fail",
							"title": "进度保存失败",
							"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试。",
						}
						queue_redraw()
						return
				menu_open = false
				_exit_vera_gate_to_story(true)
				if sfx != null:
					sfx.play_ui_click()
				return
			if phase != Phase.TITLE and phase != Phase.WORLD_HUB and phase != Phase.CHRONICLE:
				_save_run_checkpoint()
				_show_toast("牌局进度已保存")
			phase = Phase.WORLD_HUB
			menu_open = false
			if sfx != null:
				sfx.play_ui_click()
		"menu_restart":
			if confirm_new_game:
				# 第一次松手后留 300 ms 窗口再接受第二次确认，防误双击跳过风险提示
				if Time.get_ticks_msec() - _menu_restart_arm_ms < 300:
					_menu_restart_flash_t = 0.18
					return
				confirm_new_game = false
				menu_open = false
				if _is_ash_bridge_battle():
					_start_ash_bridge_encounter(false)
					if sfx != null:
						sfx.play_ui_click()
					return
				if _is_vera_gate_battle():
					_start_vera_gate_encounter(false)
					if sfx != null:
						sfx.play_ui_click()
					return
				_clear_run_save()
				_start_new_game(selected_pact_id)
				if sfx != null:
					sfx.play_ui_click()
			else:
				confirm_new_game = true
				_menu_restart_arm_ms = Time.get_ticks_msec()
				_menu_restart_flash_t = 0.24
				if sfx != null:
					sfx.play_deny()
	queue_redraw()

func _toggle_inspector_preview_star() -> void:
	var prev_vals := _compute_current_inspector_medal_values()
	var previous := TarotRenderer.unit_texture(inspect_card_id, inspect_preview_star)
	if previous != null and _inspector_shader_mat != null:
		# 沿 _previous_form_weight 平滑可逆过渡
		_previous_form_weight = 1.0 - _previous_form_weight
		_inspector_shader_mat.set_shader_parameter("previous_form", previous)
		_inspector_shader_mat.set_shader_parameter("previous_weight", smoothstep(0.0, 1.0, _previous_form_weight))
	inspect_preview_star = 3 if inspect_preview_star == 2 else 2
	var next_vals := _compute_current_inspector_medal_values()
	var any_changed := false
	_medal_changed_mask = [false, false, false]
	for mi in range(mini(3, mini(prev_vals.size(), next_vals.size()))):
		if prev_vals[mi] != next_vals[mi]:
			_medal_changed_mask[mi] = true
			any_changed = true
	_medal_last_values = next_vals
	if any_changed and not reduced_motion:
		_medal_anim_mode = "diff"
		_medal_started = true
		_medal_anim_t = 0.0
		_medal_sound_fired = [false, false, false]
		_medal_fiber_fired = [false, false, false]
	if grimoire_fx != null and not reduced_motion:
		grimoire_fx.trigger_star_burst(CardData.COL_GOLD_BRIGHT if inspect_preview_star >= 3 else CardData.COL_STORM)
	if sfx != null:
		if inspect_preview_star >= 3:
			sfx.play_page_turn(1)
		else:
			sfx.play_page_turn(-1)

# ── Helpers ──────────────────────────────────────────────────────────────────
func _current_max_hp() -> int:
	if _is_adventure_battle() and not _adventure_battle_stats.is_empty():
		return maxi(1, int(_adventure_battle_stats.get("max_hp", MAX_HP)))
	return MAX_HP

func _adventure_damage_mult() -> float:
	if _is_adventure_battle() and not _adventure_battle_stats.is_empty():
		return maxf(0.1, float(_adventure_battle_stats.get("damage_mult", 1.0)))
	return 1.0

func _unit_dmg_mult(u: Dictionary) -> float:
	var star := _unit_star(u)
	return (1.4 if (star >= 2 and relics.has("crown")) else 1.0) * _adventure_damage_mult()

func _find_target(origin: Vector2, range_px: float) -> Dictionary:
	var best_revealed: Dictionary = {}
	var best_lantern_rem := 999999.0
	var best_revealed_prog := -9999.0
	var best: Dictionary = {}
	var best_prog := -9999.0
	var best_y := -9999.0
	for e: Dictionary in enemies:
		if bool(e["dead"]) or _is_lantern_stealthed(e):
			continue
		if e["pos"].distance_to(origin) <= range_px:
			var e_prog: float = float(e.get("road_prog", 0.0))
			var ey: float = float(e["pos"].y)
			if LanternDefenseScript.is_enemy_revealed_raider(e):
				var l_prog: float = float(e.get(LanternDefenseScript.KEY_LANTERN_PROG, LanternDefenseScript.LANTERN_PROG_LEFT))
				var rem: float = maxf(0.0, l_prog - e_prog)
				if rem < best_lantern_rem - 0.0001 or (absf(rem - best_lantern_rem) <= 0.0001 and e_prog > best_revealed_prog):
					best_lantern_rem = rem
					best_revealed_prog = e_prog
					best_revealed = e
			else:
				if e_prog > best_prog + 0.0001 or (absf(e_prog - best_prog) <= 0.0001 and ey > best_y):
					best_prog = e_prog
					best_y = ey
					best = e
	return best_revealed if not best_revealed.is_empty() else best

func _find_nearest_excluding(origin: Vector2, max_dist: float, exclude: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for e: Dictionary in enemies:
		if bool(e["dead"]) or _is_lantern_stealthed(e) or exclude.has(e):
			continue
		var d := origin.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best

# ── M7「守灯」核心规则 helpers ──────────────────────────────────────────────
func _is_lantern_active() -> bool:
	return (battle_context == "classic" or _is_ash_bridge_battle()) and bool(lantern_state.get("active", false))

func _is_lantern_stealthed(e: Dictionary) -> bool:
	return LanternDefenseScript.is_enemy_stealthed(e)

func _check_lantern_guard_reveal(e: Dictionary) -> bool:
	if not _is_lantern_stealthed(e):
		return false
	# 一格哨位每波只照亮一只，临战升星或换守卫不能刷新次数。
	var progress := float(e.get("road_prog", 0.0))
	var posts: Dictionary = lantern_state.get("spent_posts", {})
	var lane := str(e.get(LanternDefenseScript.KEY_LANE, "left"))
	for cell in LanternDefenseScript.guard_cells_for_lane(lane):
		if not grid_units.has(cell) or posts.has(str(cell)):
			continue
		if LanternDefenseScript.is_guard_in_reveal_range(cell, U_ROAD_CELLS, progress):
			var extra := "light_" + lane
			if _has_resonance("长明") and not posts.has(extra):
				posts[extra] = true
				_add_floater(_cell_center(cell) + Vector2(0, -24), "长明 · 留灯", CardData.COL_GOLD_BRIGHT, 17)
			else:
				posts[str(cell)] = true
			lantern_state["spent_posts"] = posts
			return _reveal_lantern_raider(e, "guard")
	return false

func _reveal_lantern_raider(e: Dictionary, reason: String) -> bool:
	if not _is_lantern_stealthed(e):
		return false
	e[LanternDefenseScript.KEY_STEALTHED] = false
	e[LanternDefenseScript.KEY_REVEALED_REASON] = reason
	var e_pos: Vector2 = e.get("pos", Vector2.ZERO)
	var reason_txt := "破雾显形!"
	if reason == "trap":
		reason_txt = "暗牌破雾!"
	elif reason == "spell":
		reason_txt = "术法破雾!"
	elif reason == "guard":
		reason_txt = "贴路破雾!"
	_add_floater(e_pos + Vector2(0.0, -44.0), reason_txt, CardData.COL_GOLD_BRIGHT, 18)
	if vfx != null:
		vfx.add_ring(e_pos, 10.0, 56.0, CardData.COL_GOLD_BRIGHT, 0.32, 2.8)
		vfx.add_sparks(e_pos, CardData.COL_STORM, 8, 45.0, 145.0, 0.28)
	if sfx != null:
		sfx.play_ui_click()
	return true

func _update_lantern_lane_counter(lane: String, field: String) -> void:
	var lanes_v: Variant = lantern_state.get("lanes", {})
	if lanes_v is Dictionary:
		var lanes: Dictionary = lanes_v
		if lanes.has(lane) and (lanes[lane] is Dictionary):
			var ld: Dictionary = lanes[lane]
			ld[field] = int(ld.get(field, 0)) + 1

func _on_lantern_raider_intercepted(e: Dictionary) -> void:
	if not LanternDefenseScript.is_enemy_raider(e) or bool(e.get(LanternDefenseScript.KEY_SETTLED, false)):
		return
	e[LanternDefenseScript.KEY_SETTLED] = true
	if not bool(lantern_state.get("active", false)):
		return
	var lane: String = str(e.get(LanternDefenseScript.KEY_LANE, LanternDefenseScript.LANE_LEFT))
	lantern_state["intercepted"] = int(lantern_state.get("intercepted", 0)) + 1
	_update_lantern_lane_counter(lane, "intercepted")
	var inter: int = int(lantern_state.get("intercepted", 0))
	var tot: int = int(lantern_state.get("total", 0))
	var e_pos: Vector2 = e.get("pos", Vector2.ZERO)
	_add_floater(e_pos + Vector2(0.0, -56.0), "拦下窃灯犬 %d/%d" % [inter, tot], CardData.COL_GOLD_BRIGHT, 18)
	_try_grant_lantern_reward()

func _on_lantern_raider_breached(e: Dictionary) -> void:
	if not LanternDefenseScript.is_enemy_raider(e) or bool(e.get(LanternDefenseScript.KEY_SETTLED, false)):
		return
	e[LanternDefenseScript.KEY_SETTLED] = true
	var lane: String = str(e.get(LanternDefenseScript.KEY_LANE, LanternDefenseScript.LANE_LEFT))
	var loss_dmg: int = int(e.get(LanternDefenseScript.KEY_LOSS_DMG, LanternDefenseScript.get_loss_damage(battle_context, wave)))
	if bool(lantern_state.get("active", false)):
		lantern_state["breached"] = int(lantern_state.get("breached", 0)) + 1
		_update_lantern_lane_counter(lane, "breached")
	var l_cell: Vector2i = LanternDefenseScript.lantern_cell_for_lane(lane)
	var l_pos: Vector2 = _cell_center(l_cell)
	var l_name: String = LanternDefenseScript.lane_label(lane)
	_add_floater(l_pos + Vector2(0.0, -48.0), "%s灯失守 -%d" % [l_name, loss_dmg], CardData.COL_WAX_LIGHT, 22)
	_show_toast("%s金灯失守 · 越线损失 %d 道心" % [l_name, loss_dmg])
	if vfx != null:
		vfx.add_ring(l_pos, 14.0, 82.0, CardData.COL_WAX_LIGHT, 0.38, 3.6)
	_take_core_damage(loss_dmg)

func _try_grant_lantern_reward() -> void:
	if not _is_lantern_active():
		return
	if bool(lantern_state.get("reward_granted", false)):
		return
	if int(lantern_state.get("reward_claimed_wave", -1)) == wave:
		return
	var total: int = int(lantern_state.get("total", 0))
	var intercepted: int = int(lantern_state.get("intercepted", 0))
	var breached: int = int(lantern_state.get("breached", 0))
	if total <= 0 or breached > 0 or intercepted < total:
		return
	lantern_state["reward_granted"] = true
	lantern_state["reward_claimed_wave"] = wave
	var reward_mana: int = int(lantern_state.get("reward_mana", 0))
	if reward_mana > 0:
		mana += reward_mana
		_mana_icon_flash_t = 1.0
		_add_floater(Vector2(VIEW_W * 0.5, 290.0), "全拦窃灯犬! 灵气 +%d" % reward_mana, CardData.COL_GOLD_BRIGHT, 26)
		_show_toast("守灯全拦 (%d/%d) · 奖励灵气 +%d" % [intercepted, total, reward_mana])
	else:
		_add_floater(Vector2(VIEW_W * 0.5, 290.0), "全拦窃灯犬!", CardData.COL_GOLD_BRIGHT, 26)
		_show_toast("守灯全拦 (%d/%d)！" % [intercepted, total])
	if sfx != null:
		sfx.play_wave_clear()

func _next_lantern_spawn_countdown() -> float:
	var best: float = -1.0
	for item: Dictionary in spawn_queue:
		if bool(item.get(LanternDefenseScript.KEY_IS_RAIDER, false)):
			var rem: float = float(item.get("delay", 0.0)) - wave_timer
			if rem >= 0.0 and (best < 0.0 or rem < best):
				best = rem
	return best

func lantern_debug_snapshot() -> Dictionary:
	return lantern_state.duplicate(true)

# ── M7「守灯」局内视觉与预警绘制（使用现有颜色与 TarotRenderer，避开左右预留槽位）──
func _draw_lantern_hud_strip(boss_present: bool) -> void:
	if not _is_lantern_active() or codex_open or inspect_card_id != "":
		return
	var total: int = int(lantern_state.get("total", 0))
	if total <= 0:
		return
	var intercepted: int = int(lantern_state.get("intercepted", 0))
	var breached: int = int(lantern_state.get("breached", 0))
	var loss_dmg: int = int(lantern_state.get("loss_per_raider", 0))
	var reward_mana: int = int(lantern_state.get("reward_mana", 0))

	var bar_w: float = 444.0
	var bar_h: float = 50.0
	var bar_x: float = (VIEW_W - bar_w) * 0.5
	var bar_y := (219.0 if boss_present else 198.0) + _battle_header_y()
	var bar_r := Rect2(bar_x, bar_y, bar_w, bar_h)

	var all_done: bool = (intercepted + breached >= total)
	var rim_col: Color = CardData.COL_WAX_LIGHT if breached > 0 else (CardData.COL_GOLD_BRIGHT if all_done else CardData.COL_STORM)
	TarotRenderer.draw_sleek_pill(self, bar_r, Color(0.085, 0.068, 0.095, 0.92), Color(rim_col.r, rim_col.g, rim_col.b, 0.86), 0.96)

	var line1: String = ""
	var line2: String = ""
	if phase == Phase.PREP:
		var lanes_txt: String = LanternDefenseScript.lane_summary_text(lantern_state, grid_units)
		line1 = "守灯 · %s · 每漏 -%d" % [lanes_txt, loss_dmg]
		line2 = LanternDefenseScript.SHORT_TIP + ((" · 全拦 +%d灵" % reward_mana) if reward_mana > 0 else "")
	else:
		var cd: float = _next_lantern_spawn_countdown()
		var tail: String = ""
		if breached == 0 and intercepted >= total:
			tail = " · 全拦!"
		elif cd >= 0.0:
			tail = " · 下一只 %.1fs" % cd
		line1 = "已拦 %d/%d · 失守 %d%s" % [intercepted, total, breached, tail]
		if breached + intercepted >= total:
			line2 = ("已获灵气 +%d" % reward_mana if reward_mana > 0 else "金灯无损") if breached == 0 else "损失 %d 道心" % (breached * loss_dmg)
		else:
			line2 = "暗牌可破雾 · 守住金灯 · 每漏一只 -%d" % loss_dmg

	var top_col: Color = CardData.COL_WAX_LIGHT if breached > 0 else CardData.COL_GOLD_BRIGHT
	TarotRenderer.draw_text_fit(self, font, Vector2(bar_r.get_center().x, bar_r.position.y + 14.0), line1, bar_w - 22.0, 18, top_col, 13, 0.6)
	TarotRenderer.draw_text_fit(self, font, Vector2(bar_r.get_center().x, bar_r.position.y + 36.0), line2, bar_w - 22.0, 16, CardData.COL_IVORY_LIGHT, 12, 0.4)

func _draw_lantern_guard_outlines(has_uroad_art: bool) -> void:
	var lanes_v: Variant = lantern_state.get("lanes", {})
	if not (lanes_v is Dictionary):
		return
	var lanes: Dictionary = lanes_v
	var pulse: float = 0.65 + 0.35 * sin(global_time * 3.8)
	var drawn_cells: Dictionary = {}
	for lane_k in lanes.keys():
		var lane: String = str(lane_k)
		var ld_v: Variant = lanes[lane_k]
		if not (ld_v is Dictionary):
			continue
		var ld: Dictionary = ld_v
		if phase == Phase.BATTLE and (int(ld.get("intercepted", 0)) + int(ld.get("breached", 0))) >= int(ld.get("total", 0)):
			continue
		var cells: Array[Vector2i] = LanternDefenseScript.guard_cells_for_lane(lane)
		for g_cell: Vector2i in cells:
			if drawn_cells.has(g_cell):
				continue
			drawn_cells[g_cell] = true
			var focused: bool = LanternDefenseScript.is_focus_guard_cell(lane, g_cell)
			var occupied: bool = grid_units.has(g_cell)
			var q: PackedVector2Array = _altar_visual_quad(g_cell, 5.0) if has_uroad_art else _cell_quad(g_cell, 5.0)
			var stroke_col: Color
			var fill_a: float
			if lantern_state.get("spent_posts", {}).has(str(g_cell)):
				continue
			if occupied:
				stroke_col = Color(0.56, 0.92, 0.72, 0.72 if focused else 0.48)
				fill_a = 0.08
			elif focused:
				stroke_col = Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (0.58 + 0.30 * pulse))
				fill_a = 0.09 + 0.05 * pulse
			else:
				stroke_col = Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34 + 0.16 * pulse)
				fill_a = 0.04
			draw_colored_polygon(q, Color(stroke_col.r, stroke_col.g, stroke_col.b, fill_a))
			draw_polyline(PackedVector2Array([q[0], q[1], q[2], q[3], q[0]]), stroke_col, 2.0 if focused else 1.4, true)
			# 四角短描边角饰，提示玩家此处贴路站岗可破雾
			for corner_i in range(4):
				var p_cur: Vector2 = q[corner_i]
				var p_prev: Vector2 = q[(corner_i + 3) % 4]
				var p_next: Vector2 = q[(corner_i + 1) % 4]
				draw_line(p_cur, p_cur.lerp(p_prev, 0.22), stroke_col, 2.2, true)
				draw_line(p_cur, p_cur.lerp(p_next, 0.22), stroke_col, 2.2, true)

func _draw_lantern_route_arrows() -> void:
	var lanes_v: Variant = lantern_state.get("lanes", {})
	if not (lanes_v is Dictionary):
		return
	var lanes: Dictionary = lanes_v
	var base_a: float = 0.82 if phase == Phase.PREP else 0.56
	for lane_k in lanes.keys():
		var lane: String = str(lane_k)
		var ld_v: Variant = lanes[lane_k]
		if not (ld_v is Dictionary):
			continue
		var ld: Dictionary = ld_v
		if phase == Phase.BATTLE and (int(ld.get("intercepted", 0)) + int(ld.get("breached", 0))) >= int(ld.get("total", 0)):
			continue
		var progs: Array[int] = LanternDefenseScript.route_progs_for_lane(lane)
		for i in range(progs.size() - 1):
			var c_a: Vector2i = U_ROAD_CELLS[progs[i]]
			var c_b: Vector2i = U_ROAD_CELLS[progs[i + 1]]
			var p_a: Vector2 = _cell_center(c_a)
			var p_b: Vector2 = _cell_center(c_b)
			var dir: Vector2 = (p_b - p_a).normalized()
			var perp: Vector2 = Vector2(-dir.y, dir.x)
			var wave_u: float = 0.5 + 0.5 * sin(global_time * 4.5 - float(i) * 0.9)
			var col := Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, base_a * (0.45 + 0.55 * wave_u))
			var mid: Vector2 = p_a.lerp(p_b, 0.5)
			draw_line(p_a.lerp(p_b, 0.18), p_a.lerp(p_b, 0.82), Color(col.r, col.g, col.b, col.a * 0.65), 3.0, true)
			draw_polyline(PackedVector2Array([mid - dir * 7.0 + perp * 6.5, mid + dir * 6.0, mid - dir * 7.0 - perp * 6.5]), col, 2.2, true)

func _draw_lantern_markers() -> void:
	var lanes_v: Variant = lantern_state.get("lanes", {})
	if not (lanes_v is Dictionary):
		return
	var lanes: Dictionary = lanes_v
	for lane_k in lanes.keys():
		var lane: String = str(lane_k)
		var ld_v: Variant = lanes[lane_k]
		if not (ld_v is Dictionary):
			continue
		var ld: Dictionary = ld_v
		var l_cell: Vector2i = LanternDefenseScript.lantern_cell_for_lane(lane)
		var l_pos: Vector2 = _cell_center(l_cell)
		var breached_cnt: int = int(ld.get("breached", 0))
		var is_broken: bool = breached_cnt > 0
		var pulse: float = 0.84 + 0.16 * sin(global_time * 4.2 + (1.4 if lane == LanternDefenseScript.LANE_GATE else 0.0))

		# 金灯底座光晕
		var glow_col: Color = Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.22 * pulse) if is_broken else Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.26 * pulse)
		draw_circle(l_pos + Vector2(0.0, -4.0), 28.0 * pulse, glow_col)

		# 哥特金灯本体（位于道路外沿偏移，尽量不挡怪物中心）
		var side_off: Vector2 = Vector2(-24.0, -14.0) if lane == LanternDefenseScript.LANE_LEFT else Vector2(24.0, -14.0)
		if battle_context == "classic" and wave in [7, 8] and lane == LanternDefenseScript.LANE_LEFT:
			side_off = Vector2(-54, -8)
		var lp: Vector2 = l_pos + side_off
		var frame_c: Color = CardData.COL_WAX_LIGHT if is_broken else CardData.COL_GOLD_BRIGHT
		var body_c: Color = Color(0.22, 0.07, 0.07, 0.94) if is_broken else Color(0.24, 0.17, 0.06, 0.94)
		# 灯罩六边形轮廓 + 顶环 + 底部火焰
		var hex := PackedVector2Array([
			lp + Vector2(0.0, -14.0),
			lp + Vector2(9.0, -8.0),
			lp + Vector2(9.0, 6.0),
			lp + Vector2(0.0, 12.0),
			lp + Vector2(-9.0, 6.0),
			lp + Vector2(-9.0, -8.0),
		])
		draw_colored_polygon(hex, body_c)
		var hex_loop := PackedVector2Array(hex)
		hex_loop.append(hex[0])
		draw_polyline(hex_loop, frame_c, 2.0, true)
		draw_arc(lp + Vector2(0.0, -17.0), 3.6, 0.0, TAU, 12, frame_c, 1.6, true)
		if is_broken:
			draw_line(lp + Vector2(-5.0, -4.0), lp + Vector2(5.0, 4.0), CardData.COL_WAX_LIGHT, 2.0, true)
			draw_line(lp + Vector2(5.0, -4.0), lp + Vector2(-5.0, 4.0), CardData.COL_WAX_LIGHT, 2.0, true)
		else:
			draw_circle(lp + Vector2(0.0, -1.0), 5.2 * pulse, Color(1.0, 0.90, 0.50, 0.92))
			TarotRenderer.draw_diamond(self, lp + Vector2(0.0, -2.0), 3.8 * pulse, Color(1.0, 0.98, 0.86, 0.98))

		var l_lbl: String = ("失守×%d" % breached_cnt) if is_broken else ("雾灯" if lane == LanternDefenseScript.LANE_GATE else "左灯")
		var lbl_col: Color = CardData.COL_WAX_LIGHT if is_broken else CardData.COL_GOLD_BRIGHT
		TarotRenderer.draw_text_outlined(self, font, lp + Vector2(0.0, 22.0), l_lbl, 11, lbl_col, Color(0.04, 0.02, 0.02, 0.96), 1.6)

func _draw_lantern_raider_badge(e: Dictionary, sc: float) -> void:
	var stealthed: bool = _is_lantern_stealthed(e)
	var b_pos: Vector2 = e["pos"] + Vector2(0.0, -34.0 * sc)
	var pill_w: float = 30.0
	var pill_h: float = 18.0
	var pill_r := Rect2(b_pos.x - pill_w * 0.5, b_pos.y - pill_h * 0.5, pill_w, pill_h)
	var bg_col: Color = Color(0.14, 0.09, 0.24, 0.94) if stealthed else Color(0.24, 0.16, 0.05, 0.94)
	var rim_col: Color = CardData.COL_STORM if stealthed else CardData.COL_GOLD_BRIGHT
	var txt_str: String = "雾" if stealthed else "显"
	TarotRenderer.draw_sleek_pill(self, pill_r, bg_col, rim_col, 0.96)
	TarotRenderer.draw_text_fit(self, font, pill_r.get_center(), txt_str, pill_w - 6.0, 11, rim_col, 9, 0.6)

func _draw_classic_prep_spawn_markers() -> void:
	var pulse: float = 0.55 + 0.45 * sin(global_time * 3.8)
	var alpha: float = 0.54 + 0.34 * pulse
	var lanes_v: Variant = lantern_state.get("lanes", {})
	var lanes: Dictionary = lanes_v if lanes_v is Dictionary else {}
	var left_anchor: Vector2 = _cell_center(U_ROAD_CELLS[0])
	var has_left_raider: bool = lanes.has(LanternDefenseScript.LANE_LEFT)
	var left_ring_col: Color = Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, alpha) if has_left_raider else Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, alpha)
	draw_arc(left_anchor, 24.0 + 3.5 * pulse, 0.0, TAU, 24, left_ring_col, 2.2, true)
	var l_tri := PackedVector2Array([left_anchor + Vector2(-8.0, -24.0), left_anchor + Vector2(8.0, -24.0), left_anchor + Vector2(0.0, -13.0)])
	draw_colored_polygon(l_tri, left_ring_col)
	if has_left_raider:
		var l_cnt: int = int((lanes[LanternDefenseScript.LANE_LEFT] as Dictionary).get("total", 0))
		var l_pill := Rect2(left_anchor.x - 42.0, left_anchor.y + 22.0, 128.0, 24.0)
		TarotRenderer.draw_sleek_pill(self, l_pill, Color(0.11, 0.08, 0.16, 0.92), Color(CardData.COL_STORM, 0.88), 0.96)
		TarotRenderer.draw_text_fit(self, font, l_pill.get_center(), "窃灯×%d · %.1fs" % [l_cnt, LanternDefenseScript.FIRST_SPAWN_DELAY], l_pill.size.x - 10.0, 11, CardData.COL_GOLD_BRIGHT, 9, 0.4)
	else:
		var l_pill_n := Rect2(left_anchor.x - 32.0, left_anchor.y + 22.0, 84.0, 22.0)
		TarotRenderer.draw_sleek_pill(self, l_pill_n, Color(0.10, 0.07, 0.03, 0.88), Color(CardData.COL_GOLD_FX, 0.78), 0.92)
		TarotRenderer.draw_text_fit(self, font, l_pill_n.get_center(), "来袭入口", l_pill_n.size.x - 10.0, 11, CardData.COL_GOLD_BRIGHT, 9, 0.4)

	if lanes.has(LanternDefenseScript.LANE_GATE):
		var gd: Dictionary = lanes[LanternDefenseScript.LANE_GATE]
		var g_cnt: int = int(gd.get("total", 0))
		var g_delay: float = float(gd.get("first_delay", LanternDefenseScript.FIRST_SPAWN_DELAY))
		var g_anchor: Vector2 = _cell_center(LanternDefenseScript.SPAWN_CELL_GATE)
		var aq: PackedVector2Array = _cell_quad(LanternDefenseScript.SPAWN_CELL_GATE, 4.0)
		var g_col := Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, alpha)
		draw_colored_polygon(aq, Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.12 + 0.08 * pulse))
		draw_polyline(PackedVector2Array([aq[0], aq[1], aq[2], aq[3], aq[0]]), g_col, 2.4, true)
		draw_arc(g_anchor, 26.0 + 4.0 * pulse, 0.0, TAU, 26, g_col, 2.2, true)
		var g_pill := Rect2(g_anchor.x - 78.0, g_anchor.y - 62.0, 156.0, 26.0)
		TarotRenderer.draw_sleek_pill(self, g_pill, Color(0.11, 0.08, 0.16, 0.92), Color(CardData.COL_STORM, 0.90), 0.96)
		TarotRenderer.draw_text_fit(self, font, g_pill.get_center(), "雾门窃灯×%d · %.1fs" % [g_cnt, g_delay], g_pill.size.x - 12.0, 12, CardData.COL_GOLD_BRIGHT, 9, 0.4)

# ── M7「调防」「换牌」免费备战反制操作（仅经典模式第 2 波起 PREP）──────────────
func _is_prep_tactical_visible() -> bool:
	return battle_context == "classic" and phase == Phase.PREP and wave >= 2 and not codex_open and not menu_open and inspect_card_id == ""

func _reset_prep_tactical_charges() -> void:
	if battle_context == "classic" and wave >= 2:
		prep_reposition_left = 1
		prep_mulligan_left = 1
	else:
		prep_reposition_left = 0
		prep_mulligan_left = 0
	_cancel_prep_tactical_mode()

func _cancel_prep_tactical_mode() -> void:
	prep_tactical_mode = ""
	prep_reposition_src = Vector2i(-1, -1)

func _toggle_prep_reposition_mode() -> void:
	if not _is_prep_tactical_visible():
		return
	if prep_tactical_mode == "reposition":
		_cancel_prep_tactical_mode()
		if sfx != null:
			sfx.play_ui_click()
		queue_redraw()
		return
	if prep_reposition_left <= 0:
		_trigger_reject_feedback(BTN_PREP_REPOSITION.get_center(), 72.0, "本波已调防")
		return
	if grid_units.is_empty():
		_trigger_reject_feedback(BTN_PREP_REPOSITION.get_center(), 72.0, "场上暂无守卫")
		return
	_clear_reject_feedback()
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	prep_tactical_mode = "reposition"
	prep_reposition_src = Vector2i(-1, -1)
	if sfx != null:
		sfx.play_ui_click()
	queue_redraw()

func _toggle_prep_mulligan_mode() -> void:
	if not _is_prep_tactical_visible():
		return
	if prep_tactical_mode == "mulligan":
		_cancel_prep_tactical_mode()
		if sfx != null:
			sfx.play_ui_click()
		queue_redraw()
		return
	if prep_mulligan_left <= 0:
		_trigger_reject_feedback(BTN_PREP_MULLIGAN.get_center(), 72.0, "本波已换牌")
		return
	if draw_pile.is_empty():
		_trigger_reject_feedback(BTN_PREP_MULLIGAN.get_center(), 72.0, "牌库已空，无法换牌")
		return
	if hand.is_empty():
		_trigger_reject_feedback(BTN_PREP_MULLIGAN.get_center(), 72.0, "手牌为空")
		return
	_clear_reject_feedback()
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	prep_tactical_mode = "mulligan"
	prep_reposition_src = Vector2i(-1, -1)
	if sfx != null:
		sfx.play_ui_click()
	queue_redraw()

func _perform_prep_reposition(from_cell: Vector2i, to_cell: Vector2i) -> bool:
	if battle_context != "classic" or phase != Phase.PREP or wave < 2:
		return false
	if prep_reposition_left <= 0:
		return false
	if from_cell == to_cell:
		return false
	if not grid_units.has(from_cell):
		return false
	if not _is_altar_cell(from_cell) or not _is_altar_cell(to_cell):
		return false
	# 原样移动/互换守卫字典（装备、星级、融合属性、蓄能等原封不动，不触发合成/抽牌/返灵/成长）
	var src_unit: Dictionary = grid_units[from_cell]
	var swapped: bool = grid_units.has(to_cell)
	if swapped:
		var dst_unit: Dictionary = grid_units[to_cell]
		grid_units[from_cell] = dst_unit
		grid_units[to_cell] = src_unit
	else:
		grid_units.erase(from_cell)
		grid_units[to_cell] = src_unit
	prep_reposition_left = maxi(0, prep_reposition_left - 1)
	_cancel_prep_tactical_mode()
	if sfx != null:
		sfx.play_unit_place()
	if vfx != null:
		vfx.add_ring(_cell_center(to_cell), 12.0, 48.0, CardData.COL_GOLD_BRIGHT, 0.28, 2.6)
		if swapped:
			vfx.add_ring(_cell_center(from_cell), 12.0, 48.0, CardData.COL_GOLD_FX, 0.28, 2.2)
	_show_toast("已调防互换守卫（免费）" if swapped else "已调防移动守卫（免费）")
	_save_run_checkpoint()
	queue_redraw()
	return true

func _perform_prep_mulligan(hand_idx: int) -> bool:
	if battle_context != "classic" or phase != Phase.PREP or wave < 2:
		return false
	if prep_mulligan_left <= 0:
		return false
	if draw_pile.is_empty():
		return false
	if hand_idx < 0 or hand_idx >= hand.size():
		return false
	# 放回牌库底部，抽上方 1 张；不复制、不触发弃牌堆或任何弃牌收益
	var old_cid: String = hand[hand_idx]
	var new_cid: String = draw_pile.pop_back()
	draw_pile.push_front(old_cid)
	hand[hand_idx] = new_cid
	_mark_discovered(new_cid, false)
	if hand_idx < hand_anim.size() and (hand_anim[hand_idx] is Dictionary):
		var a: Dictionary = hand_anim[hand_idx]
		a["sheen_t"] = 1.0
		a["deal_alpha"] = 1.0
	prep_mulligan_left = maxi(0, prep_mulligan_left - 1)
	_cancel_prep_tactical_mode()
	if sfx != null:
		sfx.play_card_flip_brush(hand_idx % 6)
	var old_nm: String = str(_card_def(old_cid).get("name", old_cid))
	var new_nm: String = str(_card_def(new_cid).get("name", new_cid))
	_show_toast("已换牌：%s → %s" % [old_nm, new_nm])
	_save_run_checkpoint()
	queue_redraw()
	return true

func _handle_prep_reposition_click(pos: Vector2) -> void:
	var cell: Vector2i = _pick_board_cell(pos)
	if prep_reposition_src.x < 0:
		if cell.x >= 0 and grid_units.has(cell) and _is_altar_cell(cell):
			prep_reposition_src = cell
			_clear_reject_feedback()
			if sfx != null:
				sfx.play_card_tick(0)
			queue_redraw()
		else:
			_trigger_reject_feedback(pos, 72.0, "请先点选我方守卫")
		return
	if cell == prep_reposition_src:
		prep_reposition_src = Vector2i(-1, -1)
		if sfx != null:
			sfx.play_ui_click()
		queue_redraw()
		return
	if cell.x >= 0 and _is_altar_cell(cell):
		_perform_prep_reposition(prep_reposition_src, cell)
	else:
		_trigger_reject_feedback(pos, 78.0, "仅可移至 3×5 内坛")

func _handle_prep_mulligan_click(pos: Vector2) -> void:
	var hit_h: int = _pick_hand_card_at(pos)
	if hit_h < 0:
		_trigger_reject_feedback(pos, 72.0, "请点选 1 张手牌置换")
		return
	if draw_pile.is_empty():
		_trigger_reject_feedback(BTN_PREP_MULLIGAN.get_center(), 76.0, "牌库已空，无法换牌")
		_cancel_prep_tactical_mode()
		return
	_perform_prep_mulligan(hit_h)

func prep_tactical_snapshot() -> Dictionary:
	return {
		"visible": _is_prep_tactical_visible(),
		"mode": prep_tactical_mode,
		"reposition_src": prep_reposition_src,
		"reposition_left": prep_reposition_left,
		"mulligan_left": prep_mulligan_left,
		"mulligan_usable": _is_prep_tactical_visible() and prep_mulligan_left > 0 and not draw_pile.is_empty() and not hand.is_empty(),
	}

func try_prep_reposition(from_cell: Vector2i, to_cell: Vector2i) -> bool:
	return _perform_prep_reposition(from_cell, to_cell)

func try_prep_mulligan(hand_idx: int) -> bool:
	return _perform_prep_mulligan(hand_idx)

func _draw_prep_tactical_controls() -> void:
	if not _is_prep_tactical_visible():
		return
	var rep_active: bool = (prep_tactical_mode == "reposition")
	var mul_active: bool = (prep_tactical_mode == "mulligan")
	var rep_ok: bool = prep_reposition_left > 0 and not grid_units.is_empty()
	var mul_ok: bool = prep_mulligan_left > 0 and not draw_pile.is_empty() and not hand.is_empty()

	# 左侧「调防」按钮：Rect2(106, 250, 154, 60)
	var rep_sc: float = _button_press_scale("prep_reposition")
	var rep_bg: Color = Color(0.24, 0.17, 0.06, 0.96) if rep_active else (Color(0.11, 0.09, 0.08, 0.94) if rep_ok else Color(0.08, 0.075, 0.075, 0.72))
	var rep_rim: Color = CardData.COL_GOLD_BRIGHT if rep_active else (Color(CardData.COL_GOLD_FX, 0.88) if rep_ok else Color(CardData.COL_BRASS_DARK, 0.55))
	var rep_title: String = "取消调防" if rep_active else ("调防 (%d)" % prep_reposition_left)
	var rep_sub: String = "再点取消" if rep_active else ("暂无守卫" if (prep_reposition_left > 0 and grid_units.is_empty()) else ("免费移位/互换" if rep_ok else "本波已用"))
	var rep_txt_col: Color = CardData.COL_GOLD_BRIGHT if (rep_active or rep_ok) else Color(0.68, 0.64, 0.58, 0.82)
	draw_set_transform(BTN_PREP_REPOSITION.get_center(), 0.0, Vector2(rep_sc, rep_sc))
	var loc_rep := Rect2(-BTN_PREP_REPOSITION.size * 0.5, BTN_PREP_REPOSITION.size)
	TarotRenderer.draw_sleek_pill(self, loc_rep, rep_bg, rep_rim, 0.98)
	if rep_active:
		draw_rect(loc_rep.grow(1.5), Color(CardData.COL_GOLD_BRIGHT, 0.65), false, 2.0)
	TarotRenderer.draw_text_fit(self, font, Vector2(0.0, -9.0), rep_title, loc_rep.size.x - 18.0, 21, rep_txt_col, 13, 0.8)
	TarotRenderer.draw_text_fit(self, font, Vector2(0.0, 13.0), rep_sub, loc_rep.size.x - 18.0, 15, CardData.COL_IVORY_LIGHT if (rep_active or rep_ok) else Color(0.60, 0.56, 0.52, 0.78), 9, 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右侧「换牌」按钮：Rect2(460, 250, 154, 60)
	var mul_sc: float = _button_press_scale("prep_mulligan")
	var mul_bg: Color = Color(0.18, 0.11, 0.28, 0.96) if mul_active else (Color(0.11, 0.09, 0.11, 0.94) if mul_ok else Color(0.08, 0.075, 0.075, 0.72))
	var mul_rim: Color = CardData.COL_GOLD_BRIGHT if mul_active else (Color(CardData.COL_STORM, 0.88) if mul_ok else Color(CardData.COL_BRASS_DARK, 0.55))
	var mul_title: String = "取消换牌" if mul_active else ("换牌 (%d)" % prep_mulligan_left)
	var mul_sub: String = "再点取消" if mul_active else ("牌库空不可用" if (prep_mulligan_left > 0 and draw_pile.is_empty()) else ("沉底并抽一张" if mul_ok else "本波已用"))
	var mul_txt_col: Color = CardData.COL_GOLD_BRIGHT if mul_active else (CardData.COL_STORM if mul_ok else Color(0.68, 0.64, 0.58, 0.82))
	draw_set_transform(BTN_PREP_MULLIGAN.get_center(), 0.0, Vector2(mul_sc, mul_sc))
	var loc_mul := Rect2(-BTN_PREP_MULLIGAN.size * 0.5, BTN_PREP_MULLIGAN.size)
	TarotRenderer.draw_sleek_pill(self, loc_mul, mul_bg, mul_rim, 0.98)
	if mul_active:
		draw_rect(loc_mul.grow(1.5), Color(CardData.COL_GOLD_BRIGHT, 0.65), false, 2.0)
	TarotRenderer.draw_text_fit(self, font, Vector2(0.0, -9.0), mul_title, loc_mul.size.x - 18.0, 21, mul_txt_col, 13, 0.8)
	TarotRenderer.draw_text_fit(self, font, Vector2(0.0, 13.0), mul_sub, loc_mul.size.x - 18.0, 15, CardData.COL_IVORY_LIGHT if (mul_active or mul_ok) else Color(0.60, 0.56, 0.52, 0.78), 9, 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 选中时在按钮与棋盘之间的空白带绘制一句话引导（y∈[318,348]，不遮挡按钮与棋盘标签）
	if rep_active or mul_active:
		var guide_txt: String = ""
		if rep_active:
			guide_txt = "点选一名要移动的守卫" if prep_reposition_src.x < 0 else "点空格移动，点其他守卫互换"
		else:
			guide_txt = "点一张手牌放回牌库底，再抽一张"
		var guide_r := Rect2(106.0, 318.0, 508.0, 28.0)
		TarotRenderer.draw_sleek_pill(self, guide_r, Color(0.09, 0.065, 0.08, 0.94), CardData.COL_GOLD_BRIGHT, 0.96)
		TarotRenderer.draw_text_fit(self, font, guide_r.get_center(), guide_txt, guide_r.size.x - 20.0, 17, CardData.COL_GOLD_BRIGHT, 10, 0.4)

func _draw_prep_reposition_highlights(has_uroad_art: bool) -> void:
	var pulse: float = 0.65 + 0.35 * sin(global_time * 5.2)
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			if not _is_altar_cell(cell):
				continue
			var q: PackedVector2Array = _altar_visual_quad(cell, 4.0) if has_uroad_art else _cell_quad(cell, 4.0)
			if prep_reposition_src.x < 0:
				if grid_units.has(cell):
					var is_hov: bool = (hover_cell == cell)
					var col_s := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (0.95 if is_hov else 0.72 * pulse))
					draw_colored_polygon(q, Color(col_s.r, col_s.g, col_s.b, 0.16 if is_hov else 0.09))
					draw_polyline(PackedVector2Array([q[0], q[1], q[2], q[3], q[0]]), col_s, 2.8 if is_hov else 2.0, true)
			else:
				var is_src: bool = (cell == prep_reposition_src)
				var is_hov: bool = (hover_cell == cell)
				var has_u: bool = grid_units.has(cell)
				var col_t: Color
				if is_src:
					col_t = Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.96)
				elif has_u:
					col_t = Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 if is_hov else 0.66 * pulse)
				else:
					col_t = Color(0.56, 0.92, 0.72, 0.92 if is_hov else 0.54 * pulse)
				draw_colored_polygon(q, Color(col_t.r, col_t.g, col_t.b, 0.22 if (is_src or is_hov) else 0.08))
				draw_polyline(PackedVector2Array([q[0], q[1], q[2], q[3], q[0]]), col_t, 3.0 if (is_src or is_hov) else 1.8, true)
				if not is_src:
					var tag_lbl: String = "换" if has_u else "移"
					TarotRenderer.draw_text_outlined(self, font, _cell_center(cell) + Vector2(0.0, 26.0), tag_lbl, 13, col_t, Color(0.04, 0.02, 0.02, 0.95), 1.6)

func _find_active_boss() -> Dictionary:
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and (e["kind"] == "boss" or e["kind"] == "boss_final"):
			return e
	return {}

func _has_bg() -> bool:
	return TarotRenderer.get_tex("res://assets/ui/battle_uroad_altar_bg.png") != null

func _hud_baseline() -> float:
	return 42.0 + _battle_header_y()

func _relic_hit_rect(i: int) -> Rect2:
	# 精确对齐 hud_battle_top_frame.png 右下角 5 个石雕法器方槽（0px 贴合）
	var xs: Array[float] = [478.0, 523.0, 568.0, 613.0, 657.0]
	var idx := clampi(i, 0, MAX_RELICS - 1)
	var sy := 95.0 + _battle_header_y()
	return Rect2(xs[idx], sy, 37.0, 37.0)

func _relic_slot_center(i: int) -> Vector2:
	return _relic_hit_rect(i).get_center()

func _relic_at(pos: Vector2) -> int:
	for i in range(mini(relics.size(), MAX_RELICS)):
		if _relic_hit_rect(i).has_point(pos):
			return i
	return -1

func _inspect_relic_at(pos: Vector2) -> bool:
	var i := _relic_at(pos)
	if i < 0:
		return false
	_open_card_inspector(relics[i], true)
	return true

# ── 外环 U 形石板妖道（15 格）与内核 3×5 黑曜祭坛（15 格）几何判定 ───────────
func _is_road_cell(cell: Vector2i) -> bool:
	return cell.x == 0 or cell.x == COLS - 1 or cell.y == ROWS - 1

func _is_altar_cell(cell: Vector2i) -> bool:
	return cell.x >= 1 and cell.x <= COLS - 2 and cell.y >= 0 and cell.y <= ROWS - 2

func _road_pos_at_progress(prog: float, lane_jitter: float = 0.0) -> Vector2:
	var max_idx := U_ROAD_CELLS.size() - 1
	if prog <= 0.0:
		var p0 := _cell_center(U_ROAD_CELLS[0])
		return p0 + Vector2(lane_jitter, prog * CELL_H)
	if prog >= float(max_idx):
		var pe := _cell_center(U_ROAD_CELLS[max_idx])
		return pe + Vector2(lane_jitter, -(prog - float(max_idx)) * CELL_H)
	var i0 := clampi(int(floor(prog)), 0, max_idx - 1)
	var frac := prog - float(i0)
	var a := _cell_center(U_ROAD_CELLS[i0])
	var b := _cell_center(U_ROAD_CELLS[i0 + 1])
	var dir := (b - a).normalized()
	var perp := Vector2(-dir.y, dir.x)
	return a.lerp(b, frac) + perp * lane_jitter

func _road_progress_to_cell(prog: float) -> Vector2i:
	if prog < -0.45 or prog > float(U_ROAD_CELLS.size()) - 0.1:
		return Vector2i(-1, -1)
	return U_ROAD_CELLS[clampi(int(round(prog)), 0, U_ROAD_CELLS.size() - 1)]

func _blocker_projected_road_cell(unit_cell: Vector2i) -> Vector2i:
	if not _is_altar_cell(unit_cell):
		return Vector2i(-1, -1)
	if unit_cell.y == ROWS - 2:
		return Vector2i(unit_cell.x, ROWS - 1)
	if unit_cell.x == 1:
		return Vector2i(0, unit_cell.y)
	if unit_cell.x == COLS - 2:
		return Vector2i(COLS - 1, unit_cell.y)
	return Vector2i(-1, -1)

func _grid_x_bounds(y: float) -> Vector2:
	var t := clampf((y - ROW_YS[0]) / (ROW_YS[ROWS] - ROW_YS[0]), 0.0, 1.0)
	return Vector2(lerpf(GRID_TOP_LEFT_X, GRID_BOT_LEFT_X, t), lerpf(GRID_TOP_RIGHT_X, GRID_BOT_RIGHT_X, t))

func _lane_x(col: int, y: float) -> float:
	var b := _grid_x_bounds(y)
	return lerpf(b.x, b.y, (float(col) + 0.5) / float(COLS))

func _cell_quad(cell: Vector2i, inset: float = 0.0) -> PackedVector2Array:
	var y0 := ROW_YS[cell.y] + inset
	var y1 := ROW_YS[cell.y + 1] - inset
	var b0 := _grid_x_bounds(y0)
	var b1 := _grid_x_bounds(y1)
	var w0 := (b0.y - b0.x) / float(COLS)
	var w1 := (b1.y - b1.x) / float(COLS)
	return PackedVector2Array([
		Vector2(b0.x + float(cell.x) * w0 + inset, y0),
		Vector2(b0.x + float(cell.x + 1) * w0 - inset, y0),
		Vector2(b1.x + float(cell.x + 1) * w1 - inset, y1),
		Vector2(b1.x + float(cell.x) * w1 + inset, y1),
	])

func _cell_rect(cell: Vector2i) -> Rect2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	var bm := _grid_x_bounds(ym)
	var wm := (bm.y - bm.x) / float(COLS)
	return Rect2(bm.x + float(cell.x) * wm, y0, wm, y1 - y0)

func _cell_center(cell: Vector2i) -> Vector2:
	var y0 := ROW_YS[cell.y]
	var y1 := ROW_YS[cell.y + 1]
	var ym := (y0 + y1) * 0.5
	return Vector2(_lane_x(cell.x, ym), ym)

func _pos_to_cell(pos: Vector2) -> Vector2i:
	if pos.y < ROW_YS[0] or pos.y > ROW_YS[ROWS]:
		return Vector2i(-1, -1)
	var ry := -1
	for r in range(ROWS):
		if pos.y >= ROW_YS[r] and pos.y <= ROW_YS[r + 1]:
			ry = r
			break
	if ry < 0:
		return Vector2i(-1, -1)
	var bx := _grid_x_bounds(pos.y)
	if pos.x < bx.x or pos.x > bx.y:
		return Vector2i(-1, -1)
	var cx := clampi(int((pos.x - bx.x) / ((bx.y - bx.x) / float(COLS))), 0, COLS - 1)
	return Vector2i(cx, ry)

func _unit_figure_metrics(cell: Vector2i, u: Dictionary) -> Dictionary:
	var r := cell.y
	var row_top := ROW_YS[r]
	var row_h := ROW_YS[r + 1] - row_top
	var row_mid := row_top + row_h * 0.5
	var row_bx := _grid_x_bounds(row_mid)
	var row_cell_w := (row_bx.y - row_bx.x) / float(COLS)
	var row_ratio := float(r) / float(maxi(1, ROWS - 1))
	return TarotRenderer.board_figure_metrics(
		_cell_center(cell), row_top, row_h, row_cell_w, row_ratio,
		str(u.get("id", "")), _unit_star(u)
	)

# 守卫胸口视觉锚点：仅用于投射物、近战弧光、光束与奥义发射原点；射程与距离判定仍保持 _cell_center
func _unit_visual_anchor(cell: Vector2i) -> Vector2:
	if not grid_units.has(cell):
		return _cell_center(cell)
	var m := _unit_figure_metrics(cell, grid_units[cell])
	return m.get("chest_anchor", _cell_center(cell))

# 棋盘交互拾取：优先按底行到顶行检测角色上半身包围盒，再回退到底层透视格
func _pick_board_cell(pos: Vector2, hand_idx: int = -1) -> Vector2i:
	var ground := _pos_to_cell(pos)
	# A tall figure may extend over the tile above it. Traps always use the floor.
	if hand_idx >= 0 and hand_idx < hand.size() and int(_card_def(hand[hand_idx]).type) == CardData.CardType.TRAP:
		return ground
	if ground.x >= 0 and _cell_center(ground).distance_to(pos) <= 26.0:
		return ground
	for r in range(ROWS - 1, -1, -1):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			if not grid_units.has(cell):
				continue
			var u: Dictionary = grid_units[cell]
			if float(u.get("spawn_delay", 0.0)) > 0.0 and not u.has("prev_id"):
				continue
			var m := _unit_figure_metrics(cell, u)
			var body_rect: Rect2 = m.get("body_rect", Rect2())
			if body_rect.grow(4.0).has_point(pos):
				return cell
	return ground

func _hand_card_rect(idx: int) -> Rect2:
	if idx < 0 or idx >= hand.size():
		return Rect2()
	var center := _hand_slot_target_center(idx, hand.size())
	var sc := _hand_slot_scale(idx)
	var fold := _hand_slot_fold_sx(idx)
	if idx < hand_anim.size() and hand_anim[idx].has("pos"):
		center = hand_anim[idx]["pos"]
		sc = maxf(0.05, float(hand_anim[idx].get("scale", sc)))
		fold = float(hand_anim[idx].get("fold_sx", fold))
	else:
		sc = maxf(0.05, sc)
	# Axis-aligned hit box is intentionally a little wider than the folded art.
	# This keeps the 232x340 focus card and the two side cards comfortable to tap.
	var w := HAND_CARD_W * sc * maxf(0.82, fold) + 18.0
	var h := HAND_CARD_H * sc + 18.0
	return Rect2(center.x - w * 0.5, center.y - h * 0.5, w, h)

func _is_drag_cancel_zone(pos: Vector2) -> bool:
	return pos.y >= VIEW_H + _battle_footer_offset() - HAND_CANCEL_ZONE_H

func _relic_card_rect(idx: int, total: int) -> Rect2:
	var center := Vector2(360 + (idx - (total - 1) * 0.5) * 217, 665)
	var size := Vector2(226, 422) if total == 3 and idx == 1 else Vector2(201, 376)
	return Rect2(center - size * 0.5, size)

func _relic_reserve() -> Array[String]:
	var reserve: Array[String] = []
	for id: String in CardData.RELICS:
		if not relics.has(id) and not relic_choices.has(id):
			reserve.append(id)
	return reserve

func _finish_blessing(message: String) -> void:
	relic_choices.clear()
	hover_pick_idx = -1
	_card_pick_guard_ms = Time.get_ticks_msec() + 140
	if sfx != null:
		sfx.play_ui_click()
	if pending_card_pick_after_relic:
		pending_card_pick_after_relic = false
		_enter_card_pick(message + "，选一张牌入库")
	else:
		_advance_to_next_wave(message + "，进入第 %d 波" % (wave + 1))

func _pick_card_rect(idx: int, total: int) -> Rect2:
	var base_w := 204.0
	var base_h := 304.0
	var hover_lift := 18.0 if idx == hover_pick_idx else 0.0
	if total == 3:
		var is_mid := (idx == 1)
		var cw := 214.0 if is_mid else base_w
		var ch := 319.0 if is_mid else base_h
		var cx := 360.0
		if idx == 0:
			cx = 360.0 - 229.0
		elif idx == 2:
			cx = 360.0 + 229.0
		var center_lift := 24.0 if is_mid else 0.0
		var y := 474.0 - center_lift - hover_lift
		return Rect2(cx - cw * 0.5, y, cw, ch)
	var gap := 16.0
	var total_w := float(total) * base_w + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 474.0 - hover_lift
	return Rect2(start_x + float(idx) * (base_w + gap), y, base_w, base_h)

func _exit_urgency_ratio() -> float:
	if phase != Phase.BATTLE:
		return 0.0
	var road_last := float(maxi(1, U_ROAD_CELLS.size() - 1))
	var warn_start := maxf(0.0, float(U_ROAD_CELLS.size()) - 3.5)
	var best := 0.0
	for e: Dictionary in enemies:
		if bool(e.get("dead", false)):
			continue
		var prog := float(e.get("road_prog", 0.0))
		if prog >= warn_start:
			best = maxf(best, clampf((prog - warn_start) / maxf(0.5, road_last - warn_start), 0.0, 1.0))
	return best

func _is_exit_urgent() -> bool:
	return _exit_urgency_ratio() > 0.05

func _add_shake(duration: float, strength: float) -> void:
	# 减弱动态关闭位移震屏
	if reduced_motion:
		shake_timer = 0.0
		shake_strength = 0.0
		return
	# 连续小命中不延长大幅震动。用当前剩余振幅交接，避免继承上次妖王的震幅。
	var amplitude := minf(6.5, strength * 0.54)
	if shake_timer > 0.0 and amplitude <= shake_strength * shake_timer / _shake_duration:
		return
	_shake_duration = minf(0.21, duration)
	shake_timer = _shake_duration
	shake_strength = amplitude

func _trigger_hitstop(kind: String) -> void:
	# One entry point keeps combat punctuation legible and prevents a chain of
	# tiny effects from turning the whole board into a continuous shake.
	var duration := 0.0
	var shake_dur := 0.0
	var shake_power := 0.0
	match kind:
		"crit":
			duration = 0.025
			shake_dur = 0.055
			shake_power = 2.6
		"chain":
			duration = 0.045
			shake_dur = 0.085
			shake_power = 4.8
		"fusion", "mythic":
			duration = 0.070
			shake_dur = 0.13
			shake_power = 7.2
		"ascend":
			duration = 0.070
			shake_dur = 0.16
			shake_power = 9.0
		"boss_kill":
			duration = 0.110
			shake_dur = 0.22
			shake_power = 12.0
		_:
			return
	if hitstop_cooldown_t > 0.0 and kind != "boss_kill":
		duration *= 0.55
		shake_dur *= 0.55
		shake_power *= 0.62
	hitstop_timer = maxf(hitstop_timer, duration)
	hitstop_cooldown_t = maxf(hitstop_cooldown_t, 0.035 if duration <= 0.045 else 0.060)
	_add_shake(shake_dur, shake_power)

func _show_toast(msg: String) -> void:
	toast_text = msg
	toast_timer = 2.8

func _add_floater(pos: Vector2, text: String, col: Color, size: int) -> void:
	var spawn_pos := pos
	var is_num_only := text.is_valid_int() or (text.begins_with("-") and text.substr(1).is_valid_int()) or (text.begins_with("+") and text.substr(1).is_valid_int())
	var vx := 0.0
	var vy := 0.0
	var grav := 0.0
	if not is_num_only and size >= 26:
		for _pass in range(4):
			var collided := false
			for old_f: Dictionary in floaters:
				if not bool(old_f.get("is_num", false)) and int(old_f.get("size", 0)) >= 26 and float(old_f.get("t", 0.0)) > 0.25:
					var op: Vector2 = old_f.get("base_pos", old_f.get("pos", Vector2.ZERO))
					if absf(op.y - spawn_pos.y) < 46.0 and absf(op.x - spawn_pos.x) < 250.0:
						spawn_pos.y += 48.0
						if spawn_pos.y > 760.0:
							spawn_pos.y = 436.0
						collided = true
						break
			if not collided:
				break
	else:
		vx = rng.randf_range(-62.0, 62.0)
		if absf(vx) < 16.0:
			vx = 24.0 if rng.randf() < 0.5 else -24.0
		vy = rng.randf_range(-138.0, -96.0)
		grav = 245.0
		spawn_pos = pos + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-8.0, 4.0))
	floaters.append({
		"pos": spawn_pos,
		"base_pos": spawn_pos,
		"text": text,
		"col": col,
		"size": size,
		"is_num": is_num_only,
		"vx": vx,
		"vy": vy,
		"grav": grav,
		"t": 0.78 if is_num_only else 1.05,
		"max_t": 0.78 if is_num_only else 1.05,
		"age": 0.0
	})

func _add_damage_floater(enemy: Dictionary, damage: float, damage_kind: String) -> void:
	var enemy_pos: Vector2 = enemy.get("pos", Vector2.ZERO)
	for f: Dictionary in floaters:
		if is_same(f.get("enemy"), enemy) and f.get("damage_kind") == damage_kind and float(f.get("age", 1.0)) <= 0.15:
			var total := float(f.get("damage_total", 0.0)) + damage
			f["damage_total"] = total
			f["text"] = str(int(roundf(total)))
			f["t"] = maxf(float(f.get("t", 0.0)), 0.68)
			f["max_t"] = maxf(float(f.get("max_t", 0.0)), 0.78)
			f["age"] = 0.0
			return
	# 新的一击到来时，让上一笔迅速退场，防止反复占用相邻敌人的空间。
	for old: Dictionary in floaters:
		if is_same(old.get("enemy"), enemy):
			old.t = minf(old.t, 0.12)
	var tint := CardData.COL_UI_DANGER if damage_kind == "chain" or damage_kind == "execute" else (CardData.COL_GOLD_BRIGHT if damage_kind == "crit" else CardData.COL_IVORY_LIGHT)
	var size := 28 if damage_kind == "execute" else (24 if damage_kind == "chain" else (23 if damage_kind == "crit" else 20))
	_add_floater(enemy["pos"] + Vector2(rng.randf_range(-20, 20), -34.0), str(int(roundf(damage))), tint, size)
	if not floaters.is_empty():
		floaters[-1]["enemy"] = enemy
		# 沿无血条侧（头顶上方）平稳上浮约 32 px，绝不下坠压住脚下血条
		floaters[-1]["pos"] = enemy_pos + Vector2(rng.randf_range(-10.0, 10.0), -34.0)
		floaters[-1]["vx"] *= 0.16
		floaters[-1]["vy"] = -44.0
		floaters[-1]["grav"] = 8.0
		floaters[-1]["damage_kind"] = damage_kind
		floaters[-1]["damage_total"] = damage

func _update_fx(delta: float) -> void:
	for i in range(flip_fx.size() - 1, -1, -1):
		var remaining := float(flip_fx[i]["t"])
		flip_fx[i]["t"] = remaining - delta
		# 折到最窄一帧时破蜡，后继暗牌逐张起势。
		var edge := float(flip_fx[i]["max_t"]) * 0.80
		if remaining > edge and remaining - delta <= edge and vfx != null:
			var pos: Vector2 = flip_fx[i]["pos"]
			vfx.add_dissolve_burst(pos, 56.0, CardData.COL_GOLD_BRIGHT, CardData.COL_WAX_LIGHT, 0.25)
			vfx.add_sparks(pos, CardData.COL_BRASS_LIGHT, 9, 100.0, 245.0, 0.29)
		if float(flip_fx[i]["t"]) <= 0.0:
			flip_fx.remove_at(i)
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
		if f.has("enemy") and f.age == 0.0 and not vfx.pending_visual(f.enemy).is_empty():
			continue
		f["t"] = float(f["t"]) - delta
		var age := float(f.get("age", 0.0)) + delta
		f["age"] = age
		if bool(f.get("is_num", false)):
			var cur_p: Vector2 = f["pos"]
			var cur_vy := float(f.get("vy", -110.0)) + float(f.get("grav", 240.0)) * delta
			f["vy"] = cur_vy
			f["pos"] = cur_p + Vector2(float(f.get("vx", 0.0)) * delta, cur_vy * delta)
		else:
			var hover_t := clampf(age / 0.14, 0.0, 1.0)
			var drift_t := clampf((age - 0.14) / 0.86, 0.0, 1.0)
			var rise := 12.0 * (1.0 - pow(1.0 - hover_t, 2.0)) + 34.0 * drift_t
			var base_pos: Vector2 = f.get("base_pos", f.get("pos", Vector2.ZERO))
			f["pos"] = base_pos + Vector2(0.0, -rise)
		if float(f["t"]) <= 0.0:
			floaters.remove_at(i)

func _update_card_flight_fx(delta: float) -> void:
	for i in range(play_fly_fx.size() - 1, -1, -1):
		var fx: Dictionary = play_fly_fx[i]
		fx["t"] = float(fx["t"]) + delta
		if float(fx["t"]) >= float(fx["dur"]):
			play_fly_fx.remove_at(i)
	for i in range(deck_in_fx.size() - 1, -1, -1):
		var dx: Dictionary = deck_in_fx[i]
		dx["t"] = float(dx["t"]) + delta
		if float(dx["t"]) >= float(dx["dur"]):
			draw_btn_pulse = 1.0
			if vfx != null:
				vfx.add_ring(dx["to"], 8.0, 42.0, CardData.COL_GOLD_BRIGHT, 0.24, 2.5)
			deck_in_fx.remove_at(i)

# ── Rendering ────────────────────────────────────────────────────────────────
func _draw() -> void:
	# 标题页改用达达勒索信整块切图，彻底隐藏旧的 _wordmark Label
	if _wordmark != null:
		_wordmark.visible = false
	var shake_off := Vector2.ZERO
	if shake_timer > 0.0:
		var elapsed := _shake_duration - shake_timer
		var envelope := pow(shake_timer / maxf(0.001, _shake_duration), 2.0)
		shake_off = Vector2(0.54 * sin(93.0 * elapsed), cos(110.0 * elapsed)) * shake_strength * envelope
	_frame_shake = shake_off
	draw_set_transform(shake_off, 0.0, Vector2.ONE)

	# 1. 背景炭灰石桌（铺满全屏视口，全面屏零黑边）
	draw_rect(_screen_rect.grow(24.0), CardData.COL_BG, true)
	# 奖励与事件页仅有半透明遮罩，避免透出旧棋盘上烘焙的五个空槽。
	var show_battle_surface := phase == Phase.PREP or phase == Phase.BATTLE
	var bg_tex: Texture2D = null
	if show_battle_surface:
		bg_tex = TarotRenderer.get_tex("res://assets/ui/battle_uroad_altar_bg.png")
	else:
		bg_tex = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg_tex != null:
		var bg_tint := Color(1.0, 0.99, 0.97, 1.0) if show_battle_surface else Color(1.14, 1.10, 1.05, 1.0)
		if show_battle_surface:
			TarotRenderer.draw_stage_backdrop(self, bg_tex, _screen_rect, bg_tint, 204, 1016)
			TarotRenderer.draw_edge_texture(self, _screen_rect, TarotRenderer.get_tex("res://assets/ui/race_sanctum_bg.png"), Color(0.72, 0.82, 1.0, 0.64))
		else:
			TarotRenderer.draw_tex_aspect_fill(self, bg_tex, _screen_rect, bg_tint)
	else:
		draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	# 2. 环境动态烛火微尘（随波次演进）
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, _background_fx_particle_limit())

	# Keep the battle HUD out of title, hub and archive surfaces. It used to be
	# painted underneath every modal, which made dense text compete with cards.
	var effects_visible := show_battle_surface and not menu_open and not codex_open and codex_open_t <= 0.01 and inspect_card_id.is_empty()
	vfx.foes.sync(effects_visible, shake_off - VfxShaderLayerScript.FX_BOARD.position, reduced_motion)
	_combat_art.visible = effects_visible
	_combat_ink.visible = effects_visible
	_vfx_shader_layer.sync_from_vfx(vfx if effects_visible else null, shake_off, global_time)
	if show_battle_surface:
		_draw_grid()
		if grimoire_fx != null:
			grimoire_fx.draw_spell_rituals(self)
		_draw_play_fly_fx()
		# Cut travelling VFX at the painted rail. Health and notices never inherit camera shake.
		draw_set_transform(Vector2.ZERO)
		_draw_battle_header()
		_draw_status_strip()
		_draw_relic_bar()
		_draw_hand()
		_draw_action_bar()
		_draw_info_banner()
		_draw_tutorial_guide()
		_draw_unit_inspector()
		_draw_drag_ghost()
		_draw_fusion_tethers()

	if phase == Phase.TITLE:
		_draw_title_overlay()
	elif phase == Phase.WORLD_HUB:
		_draw_world_hub_overlay()
	elif phase == Phase.RACE_MODE:
		if race_mode != null:
			race_mode.draw(self, font, hover_pos, vfx, 0.0, _hub_nav_bottom_y(), _screen_rect)
	elif phase == Phase.CHRONICLE:
		_draw_chronicle_overlay()
	elif phase == Phase.PROLOGUE:
		_draw_prologue_overlay()
	elif phase == Phase.PACT_PICK:
		_draw_pact_pick_overlay()
	elif phase == Phase.ARCHIVE:
		_draw_archive_overlay()
	elif phase == Phase.CHAPTER_CARD:
		_draw_chapter_card_overlay()
	elif phase == Phase.EVENT_NODE:
		_draw_event_node_overlay()
	elif phase == Phase.WORKSHOP:
		_draw_workshop_overlay()
	elif phase == Phase.TRUE_ENDING:
		_draw_true_ending_overlay()
	elif phase == Phase.RELIC_PICK:
		_draw_relic_pick_overlay()
	elif phase == Phase.BOSS_WAGER:
		_draw_boss_wager_overlay()
	elif phase == Phase.CARD_PICK:
		_draw_card_pick_overlay()
	elif phase == Phase.VICTORY or phase == Phase.DEFEAT:
		_draw_end_overlay()
	elif codex_open or codex_open_t > 0.01:
		_draw_codex_overlay()
	if show_battle_surface:
		_draw_deck_in_fx()
	if inspect_card_id != "":
		_draw_card_inspector_overlay()
	if grimoire_fx != null:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		grimoire_fx.draw_dust(self)
	_sync_physical_board_layers()
	# 10 灰雾奇遇真实净变化跨屏回执（停留 ≥ 1.8 s，跳过章节牌在备战屏顶部可读处保留）
	if _event_receipt_t > 0.0 and _event_receipt_text != "" and not menu_open and inspect_card_id == "":
		var rec_a := clampf(_event_receipt_t / 0.45, 0.0, 1.0)
		var rec_w := clampf(font.get_string_size(_event_receipt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 44.0, 220.0, VIEW_W - 64.0)
		var rec_r := Rect2((VIEW_W - rec_w) * 0.5, 164.0, rec_w, 34.0)
		TarotRenderer.draw_sleek_pill(self, rec_r, Color(0.11, 0.085, 0.055, 0.94), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85), rec_a)
		TarotRenderer.draw_text_fit(self, font, rec_r.get_center(), _event_receipt_text, rec_w - 24.0, 15, Color(0.99, 0.94, 0.80, rec_a), 11, 0.5)
	# 非战斗页（如 11 秘仪工坊）统一局部拒绝反馈：双短条纹 0–120 ms 内收 3 px + 原因胶囊停留 1.2 s
	if not show_battle_surface and _reject_fx_elapsed < REJECT_FX_DUR and _reject_fx_text != "" and not menu_open:
		var rf_a := 1.0 - smoothstep(REJECT_FX_DUR - 0.22, REJECT_FX_DUR, _reject_fx_elapsed)
		TarotRenderer.draw_reject_bars(self, _reject_fx_anchor, _reject_fx_half_w, _reject_fx_elapsed, TarotRenderer.DS_WAX_BRIGHT, rf_a)
		var rp_w := clampf(font.get_string_size(_reject_fx_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0, 136.0, 280.0)
		var rp_y := clampf(_reject_fx_anchor.y - 46.0, 152.0, VIEW_H - 110.0)
		var rp_x := clampf(_reject_fx_anchor.x - rp_w * 0.5, 16.0, VIEW_W - rp_w - 16.0)
		var rp_r := Rect2(rp_x, rp_y, rp_w, 30.0)
		TarotRenderer.draw_sleek_pill(self, rp_r, Color(0.14, 0.04, 0.04, 0.94), TarotRenderer.DS_WAX_BRIGHT, rf_a)
		TarotRenderer.draw_text_fit(self, font, rp_r.get_center(), _reject_fx_text, rp_w - 18.0, 15, Color(0.99, 0.91, 0.84, rf_a), 12, 0.8)
	if menu_open:
		_draw_menu_overlay()
	elif _is_adventure_battle():
		if _is_vera_gate_battle() and vera_view != null and vera_view.is_proofread_modal_open():
			vera_view.draw_proofread_modal(self)
		elif not _vera_end_modal.is_empty():
			_draw_vera_gate_end_modal()

func _background_fx_particle_limit() -> int:
	# 非战斗页面只保留一层低密度尘埃，让纸面、文字和立绘拥有稳定焦点。
	# 战斗态继续使用完整粒子数量，避免削弱命中、波次和 Boss 的空间反馈。
	if codex_open or codex_open_t > 0.01:
		return 18
	match phase:
		Phase.TITLE:
			return 32
		Phase.WORLD_HUB:
			return 28
		Phase.CHRONICLE:
			return 20
		Phase.ARCHIVE, Phase.PACT_PICK, Phase.PROLOGUE:
			return 24
		Phase.CARD_PICK, Phase.RELIC_PICK, Phase.WORKSHOP, Phase.EVENT_NODE, Phase.CHAPTER_CARD:
			return 26
		Phase.TRUE_ENDING:
			return 28
		Phase.RACE_MODE:
			return 22
		_:
			return -1

func _ensure_hub_header_cache(top_y: float) -> void:
	var key := Vector3(_screen_rect.position.x, _screen_rect.end.x, top_y)
	if key.is_equal_approx(_hub_header_cache_key) and not _hub_header_tear_pts.is_empty():
		return
	_hub_header_cache_key = key
	_hub_header_tear_pts.clear()
	_hub_header_bar_strips.clear()
	# 使用分段竖直矩形条带 + 预缓存锯齿折线模拟手工撕纸边（零凹多边形每帧三角化开销）
	var x_left := _screen_rect.position.x - 20.0
	var x_right := _screen_rect.end.x + 20.0
	var seg_count := 28
	var seg_w := (x_right - x_left) / float(seg_count)
	for i in range(seg_count + 1):
		var sx := x_left + float(i) * seg_w
		var u := clampf(sx / VIEW_W, 0.0, 1.0)
		# 左半托住勒索信标题略低，右半穿过设置/静音方钮中下部，复刻参考图骑跨撕纸边层次
		var base_y := top_y + lerpf(170.0, 152.0, smoothstep(0.32, 0.62, u))
		var jag := sin(float(i) * 2.55 + 0.4) * 3.8 + cos(float(i) * 5.7 + 1.3) * 2.4
		var py := base_y + jag
		_hub_header_tear_pts.append(Vector2(sx, py))
		if i < seg_count:
			_hub_header_bar_strips.append(Rect2(sx, top_y - 2.0, seg_w + 1.5, py - (top_y - 2.0)))

func _draw_hub_zine_pill(rect: Rect2, fill: Color, border: Color, shadow_off: Vector2, rot_rad: float = 0.0) -> void:
	draw_set_transform(rect.get_center(), rot_rad, Vector2.ONE)
	var lr := Rect2(-rect.size * 0.5, rect.size)
	draw_rect(Rect2(lr.position + shadow_off, lr.size), Color(0.0, 0.0, 0.0, 0.88), true)
	draw_rect(lr, fill, true)
	draw_rect(lr, border, false, 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_world_hub_overlay() -> void:
	var vault_shown := hub_vault_open or _vault_closing
	var bg := TEX_HUB_CHAMBER_BG
	var has_chamber_art := (bg != null)
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg_cinematic.png")
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	var theme_tint := _vault_theme_cur_tint if _vault_theme_blend_t < 1.0 else _vault_target_tint(hub_theme_idx)
	var theme_glows: Array[Color] = [
		Color(0.86, 0.68, 0.34, 0.22),
		Color(0.48, 0.68, 0.92, 0.22),
		Color(0.86, 0.28, 0.24, 0.24),
	]
	var t_idx := clampi(hub_theme_idx, 0, 2)
	draw_rect(_screen_rect.grow(16.0), Color(0.045, 0.042, 0.048, 1.0), true)
	if bg != null:
		TarotRenderer.draw_stage_backdrop(self, bg, _screen_rect, theme_tint, 228, 1000)
		TarotRenderer.draw_edge_texture(self, _screen_rect, bg, Color(1.65, 1.43, 1.16, 0.75))
	if vault_shown:
		_draw_hub_vault_drawer()
		return

	# 暗室聚光微压暗，保留彩窗逆光与烛火木桌细节
	draw_rect(_screen_rect.grow(16.0), Color(0.02, 0.016, 0.014, 0.14 if has_chamber_art else 0.42), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 22)

	var hub_a := clampf(hub_enter_t / 0.42, 0.0, 1.0)
	var hub_ms := clampf(hub_enter_t * 1000.0, 0.0, 1040.0)
	var modal_dim := menu_open or inspect_card_id != "" or hub_vault_open or hub_intro_open
	var t := 0.0 if (reduced_motion or modal_dim) else _hub_anim_t
	var intro_window_a := sin(PI * clampf(hub_ms / 180.0, 0.0, 1.0)) if (not reduced_motion and hub_ms < 180.0) else 0.0
	var finger_lift := 5.0 * sin(PI * clampf((hub_ms - 180.0) / 240.0, 0.0, 1.0)) if (not reduced_motion and hub_ms >= 180.0 and hub_ms <= 420.0) else 0.0
	var btn_u := clampf((hub_enter_t - 0.14) / 0.46, 0.0, 1.0)
	var btn_dy := 0.0 if reduced_motion else (1.0 - (1.0 - pow(1.0 - btn_u, 3.0))) * 16.0

	# 双烛错相暖光与彩窗背光
	var candle_l := 0.86 + 0.14 * sin(t * 3.1)
	var candle_r := 0.86 + 0.14 * sin(t * 3.1 + 1.85)
	if not modal_dim:
		_soft_pool(Vector2(146.0, 728.0), Vector2(180.0, 180.0) * candle_l, Color(1.0, 0.72, 0.30, 0.15))
		_soft_pool(Vector2(574.0, 728.0), Vector2(180.0, 180.0) * candle_r, Color(1.0, 0.72, 0.30, 0.15))
	_soft_pool(Vector2(360.0, 400.0), Vector2(540.0, 600.0), theme_glows[t_idx])
	if intro_window_a > 0.01:
		_soft_pool(Vector2(340.0, 310.0), Vector2(360.0, 380.0), Color(1.0, 0.88, 0.56, 0.24 * intro_window_a))

	# ── 1. 中央庄家 / 3★ 守卫立绘层（位于背景之上、左右贴纸卡与耳语条之下） ──
	var show_uid: String = HUB_SHOWCASE_IDS[int(global_time / 14.0) % HUB_SHOWCASE_IDS.size()]
	var show_tex: Texture2D = null
	var guard_reacting := (not hub_show_dealer) and (_hub_guard_react_t > 0.0)
	var using_zine_guard := false
	if hub_show_dealer:
		show_tex = TEX_HUB_DEALER_CUTOUT
		if show_tex == null:
			show_tex = TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	else:
		show_tex = TEX_ZINE_GUARDIAN_T3_REACT if (guard_reacting and TEX_ZINE_GUARDIAN_T3_REACT != null) else TEX_ZINE_GUARDIAN_T3_IDLE
		using_zine_guard = (show_tex != null)
		if show_tex == null:
			show_tex = TarotRenderer.unit_texture(show_uid, 3)
	if show_tex == null:
		show_tex = TarotRenderer.unit_texture(show_uid)
	var show_codex: Dictionary = CharacterCodex.get_dossier(show_uid)
	var dealer_bob_y := 4.0 * sin(t * 1.2)
	if _hub_portrait_sprite != null:
		_hub_portrait_sprite.visible = false
	if show_tex != null:
		var enter_dy := (1.0 - hub_a) * 14.0
		var tint_stage := Color(theme_tint.r * 0.96 + 0.06, theme_tint.g * 0.95 + 0.05, theme_tint.b * 0.96 + 0.05, hub_a)
		if hub_show_dealer:
			# dealer_stage_cutout (640x757) 等比居中于拱门前，肩部不挤压两侧卡片，下摆落入烛火牌桌后
			var dealer_w := 560.0
			var dealer_h := dealer_w * (757.0 / 640.0)
			var dealer_c := Vector2(360.0, 514.0 + dealer_bob_y - finger_lift + enter_dy)
			draw_set_transform(dealer_c, 0.0, Vector2.ONE)
			draw_texture_rect(show_tex, Rect2(-dealer_w * 0.5, -dealer_h * 0.5, dealer_w, dealer_h), false, tint_stage)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif using_zine_guard:
			# 专属桌前漫感三阶守卫：底部桌沿钉死呼吸枢轴 + 头眼高度对齐 + 漫画 Cut-in 闪切交叉淡化
			var blend_u := clampf(_hub_guard_blend_u, 0.0, 1.0)
			var punch_u := 0.0 if reduced_motion else clampf(_hub_guard_punch_t / 0.28, 0.0, 1.0)
			var punch_bump := sin(PI * punch_u)
			var flash_u := 0.0 if reduced_motion else clampf(_hub_guard_flash_t / 0.16, 0.0, 1.0)
			var breath := 0.0 if (reduced_motion or modal_dim) else sin(t * 1.65)
			var shake_off := Vector2.ZERO
			if flash_u > 0.01:
				shake_off = Vector2(sin(_hub_guard_flash_t * 190.0) * 4.0 * flash_u, cos(_hub_guard_flash_t * 150.0) * 2.5 * flash_u)
			# 互动态绯红背光 + 点击瞬间漫画 Cut-in 闪切光带
			if blend_u > 0.01 and not modal_dim:
				_soft_pool(Vector2(360.0, 480.0), Vector2(480.0, 460.0), Color(0.96, 0.22, 0.16, 0.24 * blend_u * hub_a))
			if flash_u > 0.01 and not modal_dim:
				_soft_pool(Vector2(360.0, 465.0), Vector2(560.0, 320.0), Color(1.0, 0.78, 0.42, 0.34 * flash_u * hub_a))
				var slash_a := 0.32 * flash_u * hub_a
				draw_colored_polygon(PackedVector2Array([
					Vector2(60.0, 560.0 - 46.0 * flash_u),
					Vector2(660.0, 360.0 - 46.0 * flash_u),
					Vector2(660.0, 392.0 + 18.0 * flash_u),
					Vector2(60.0, 592.0 + 18.0 * flash_u),
				]), Color(0.98, 0.92, 0.76, slash_a))
			# 1) 待机层（双肘钉死在桌沿 y=782，仅上半身呼吸伸缩，不悬空漂浮；切换时平滑交叉淡出）
			if blend_u < 0.999 and TEX_ZINE_GUARDIAN_T3_IDLE != null:
				var idle_sz := TEX_ZINE_GUARDIAN_T3_IDLE.get_size()
				var idle_w := 632.0
				var idle_h := idle_w * (idle_sz.y / maxf(1.0, idle_sz.x))
				var idle_a := (1.0 - blend_u) * tint_stage.a
				var idle_tint := Color(tint_stage.r, tint_stage.g, tint_stage.b, idle_a)
				var idle_sc := Vector2((1.0 - 0.004 * breath) * (1.0 + 0.03 * blend_u), (1.0 + 0.014 * breath) * (1.0 + 0.03 * blend_u))
				var idle_rot := deg_to_rad(0.32 * sin(t * 0.95)) if not (reduced_motion or modal_dim) else 0.0
				var idle_pivot := Vector2(360.0, 782.0 + enter_dy) + shake_off
				draw_set_transform(idle_pivot, idle_rot, idle_sc)
				draw_texture_rect(TEX_ZINE_GUARDIAN_T3_IDLE, Rect2(-idle_w * 0.5, -idle_h, idle_w, idle_h), false, idle_tint)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				# 待机左手蚀日牌微光呼吸（活物细节）
				if not modal_dim and not reduced_motion:
					var card_glow := (0.14 + 0.09 * sin(t * 2.8)) * (1.0 - blend_u) * hub_a
					_soft_pool(Vector2(506.0, 562.0), Vector2(118.0, 138.0), Color(1.0, 0.52, 0.16, card_glow))
			# 2) 互动层（纯半身腰上构图，头眼高度与待机对齐，底边隐入木桌/耳语条后，原地前倾放大）
			if blend_u > 0.001 and TEX_ZINE_GUARDIAN_T3_REACT != null:
				var react_sz := TEX_ZINE_GUARDIAN_T3_REACT.get_size()
				var react_w := 548.0
				var react_h := react_w * (react_sz.y / maxf(1.0, react_sz.x))
				var react_a := blend_u * tint_stage.a
				var react_tint := Color(tint_stage.r, tint_stage.g, tint_stage.b, react_a)
				var base_sc := lerpf(0.95, 1.0, blend_u) + 0.045 * punch_bump
				var react_sc := Vector2(base_sc * (1.0 - 0.003 * breath), base_sc * (1.0 + 0.012 * breath))
				var react_rot := deg_to_rad(-1.2 * punch_bump)
				var react_pivot := Vector2(360.0, 834.0 + enter_dy - 6.0 * punch_bump) + shake_off
				draw_set_transform(react_pivot, react_rot, react_sc)
				draw_texture_rect(TEX_ZINE_GUARDIAN_T3_REACT, Rect2(-react_w * 0.5, -react_h, react_w, react_h), false, react_tint)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# 3) 点击互动时左侧档案卡下方砸入酸黄/绯红斜条贴纸 JUDGMENT // 终审
			if blend_u > 0.01 and TEX_ZINE_STAMP_JUDGMENT != null:
				var stamp_elapsed := 2.4 - _hub_guard_react_t
				var stamp_in := 1.0 if reduced_motion else clampf(stamp_elapsed / 0.12, 0.0, 1.0)
				var stamp_sc := lerpf(1.38, 1.0, 1.0 - pow(1.0 - stamp_in, 3.0))
				var stamp_a := blend_u * hub_a
				var st_sz := TEX_ZINE_STAMP_JUDGMENT.get_size()
				var st_w := 238.0
				var st_h := st_w * (st_sz.y / maxf(1.0, st_sz.x))
				var st_pos := Vector2(158.0, 468.0) + shake_off * 0.6
				draw_set_transform(st_pos, _hub_guard_stamp_rot, Vector2(stamp_sc, stamp_sc))
				draw_texture_rect(TEX_ZINE_STAMP_JUDGMENT, Rect2(-st_w * 0.5 + 4.0, -st_h * 0.5 + 5.0, st_w, st_h), false, Color(0.0, 0.0, 0.0, 0.65 * stamp_a))
				draw_texture_rect(TEX_ZINE_STAMP_JUDGMENT, Rect2(-st_w * 0.5, -st_h * 0.5, st_w, st_h), false, Color(1.0, 1.0, 1.0, stamp_a))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var src_r := CardShowcase.portrait_source_rect(show_tex)
			var target_h := 690.0
			var target_w := target_h * (src_r.size.x / maxf(1.0, src_r.size.y))
			# 下移让双腿自然落入耳语撕纸条身后，避免半截立绘悬在木桌表面
			var guard_c := Vector2(360.0, 566.0 + dealer_bob_y - finger_lift + enter_dy)
			draw_set_transform(guard_c, 0.0, Vector2.ONE)
			draw_texture_rect_region(show_tex, Rect2(-target_w * 0.5, -target_h * 0.5, target_w, target_h), src_r, tint_stage)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 进门 420–1040 ms 桌面三张牌高光与火漆引线
	var table_r := Rect2(_hub_table_rect().position + Vector2(0.0, btn_dy), _hub_table_rect().size)
	if not reduced_motion and not modal_dim and hub_ms >= 420.0 and hub_ms <= 1040.0:
		var table_pts: Array[Vector2] = [Vector2(246.0, 748.0), Vector2(360.0, 764.0), Vector2(474.0, 748.0)]
		for ti in range(3):
			var seg_a := sin(PI * clampf((hub_ms - (420.0 + float(ti) * 70.0)) / 95.0, 0.0, 1.0))
			if seg_a > 0.01:
				var tp := table_pts[ti]
				draw_rect(Rect2(tp - Vector2(36.0, 50.0), Vector2(72.0, 100.0)), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.55 * seg_a), false, 1.8)
		if hub_ms >= 630.0:
			var lead_u := clampf((hub_ms - 630.0) / 130.0, 0.0, 1.0)
			var lead_a := sin(PI * clampf((hub_ms - 630.0) / 360.0, 0.0, 1.0))
			var from_t := table_pts[2]
			var to_seal := Vector2(table_r.position.x + 28.0, table_r.get_center().y)
			draw_line(from_t, from_t.lerp(to_seal, lead_u), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.48 * lead_a), 1.8, true)

	# 底部边缘暗影承托（使用 4 顶点凸四边形，无缝贴边覆盖全面屏）
	var top_y := _hub_top_y()
	var nav_bottom_y := _hub_nav_bottom_y()
	var clear := Color(TarotRenderer.DS_OBSIDIAN, 0.0)
	var bot_shade := Color(TarotRenderer.DS_OBSIDIAN, 0.24)
	draw_polygon(
		PackedVector2Array([
			Vector2(_screen_rect.position.x - 16.0, 820.0),
			Vector2(_screen_rect.end.x + 16.0, 820.0),
			Vector2(_screen_rect.end.x + 16.0, _screen_rect.end.y + 24.0),
			Vector2(_screen_rect.position.x - 16.0, _screen_rect.end.y + 24.0),
		]),
		PackedColorArray([clear, clear, bot_shade, bot_shade])
	)

	var hub_black_f := TarotRenderer.font_display_black()
	var hub_bold_f := TarotRenderer.font_display_bold()
	var hub_latin_f := TarotRenderer.font_latin_caps()
	if hub_black_f == null:
		hub_black_f = font
	if hub_bold_f == null:
		hub_bold_f = font
	if hub_latin_f == null:
		hub_latin_f = font
	var acid_lime := Color(0.84, 0.95, 0.30, 1.0)
	var bone_paper := Color(0.94, 0.89, 0.78, 1.0)
	var ink_black := Color(0.06, 0.05, 0.05, 1.0)
	var zine_crimson := Color(0.76, 0.16, 0.18, 1.0)

	# ── 2. 顶部通栏贴边（无缝延伸至物理顶边 y <= 0，覆盖刘海/灵动岛） ──
	_ensure_hub_header_cache(top_y)
	TarotRenderer.draw_vertical_fade(self, Rect2(_screen_rect.position, Vector2(_screen_rect.size.x, top_y - _screen_rect.position.y + 1)),
			Color(0.08, 0.075, 0.078, 0.02), Color(0.09, 0.086, 0.088, 0.63))
	# 底部不规则撕纸竖条带阴影与深炭报纸底
	for sr: Rect2 in _hub_header_bar_strips:
		draw_rect(Rect2(sr.position.x, sr.position.y + 6.0, sr.size.x, sr.size.y), Color(0.0, 0.0, 0.0, 0.42), true)
	for sr: Rect2 in _hub_header_bar_strips:
		draw_rect(sr, Color(0.09, 0.086, 0.088, 0.98), true)
	# 标志性骨白撕纸毛边（双层 polyline 零凹多边形负担）
	if _hub_header_tear_pts.size() >= 2:
		draw_polyline(_hub_header_tear_pts, Color(0.92, 0.89, 0.82, 0.96), 6.2, true)
		draw_polyline(_hub_header_tear_pts, ink_black, 1.8, true)

	# 顶部印刷套色标与注册准星（1:1 复刻参考图顶沿印刷 Zine 细节）
	var reg_y := top_y + 4.0
	var gray_cols: Array[Color] = [
		Color(0.95, 0.95, 0.95), Color(0.76, 0.76, 0.76), Color(0.55, 0.55, 0.55),
		Color(0.36, 0.36, 0.36), Color(0.18, 0.18, 0.18), Color(0.96, 0.96, 0.96),
	]
	for gi in range(gray_cols.size()):
		draw_rect(Rect2(14.0 + float(gi) * 20.0, reg_y, 19.0, 10.0), gray_cols[gi], true)
	var cmyk_cols: Array[Color] = [
		Color(0.98, 0.92, 0.18), Color(0.16, 0.82, 0.96), Color(0.94, 0.18, 0.62),
		Color(0.88, 0.16, 0.16), Color(0.18, 0.24, 0.86), Color(0.18, 0.78, 0.32),
		Color(0.95, 0.95, 0.95), Color(0.08, 0.08, 0.08),
	]
	for ci_i in range(cmyk_cols.size()):
		draw_rect(Rect2(534.0 + float(ci_i) * 21.0, reg_y, 20.0, 10.0), cmyk_cols[ci_i], true)
	# 中央与左右小套准十字准星
	for rp: Array in [[Vector2(360.0, top_y + 12.0), zine_crimson], [Vector2(18.0, top_y + 122.0), Color(0.45, 0.88, 0.36)], [Vector2(702.0, top_y + 106.0), zine_crimson]]:
		var rpt: Vector2 = rp[0]
		var rcol: Color = rp[1]
		draw_arc(rpt, 6.0, 0.0, TAU, 16, rcol, 1.3, true)
		draw_line(rpt + Vector2(-9.0, 0.0), rpt + Vector2(9.0, 0.0), rcol, 1.2, true)
		draw_line(rpt + Vector2(0.0, -9.0), rpt + Vector2(0.0, 9.0), rcol, 1.2, true)

	# 左侧勒索信主标题 zine_title_ransom.png（微动效 1：中心呼吸缩放 + 微倾）
	var back_r := _hub_back_rect()
	var back_sc := _button_press_scale("hub_back")
	var title_sc := (1.0 + 0.012 * sin(t * 1.9)) * back_sc
	var title_rot := deg_to_rad(0.7 * sin(t * 1.3))
	draw_set_transform(back_r.get_center(), title_rot, Vector2(title_sc, title_sc))
	var lr_back := Rect2(-back_r.size * 0.5, back_r.size)
	if TEX_ZINE_TITLE_RANSOM != null:
		# 裁剪掉透明留白（opaque bbox ≈ (126,140,1254,660) / 1344x756）
		var title_src := Rect2(118.0, 134.0, 1144.0, 536.0)
		var aspect := title_src.size.x / title_src.size.y
		var draw_w := lr_back.size.x
		var draw_h := draw_w / aspect
		if draw_h > lr_back.size.y:
			draw_h = lr_back.size.y
			draw_w = draw_h * aspect
		draw_texture_rect_region(TEX_ZINE_TITLE_RANSOM, Rect2(-draw_w * 0.5, -draw_h * 0.5, draw_w, draw_h), title_src, Color(1.0, 1.0, 1.0, hub_a))
	else:
		TarotRenderer.draw_text_outlined(self, hub_black_f, Vector2.ZERO, "缄默密室", 38, bone_paper, ink_black, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右侧 Row 1：高对比漫画黑框状态胶囊（灰烬星屑 + 胜场/最高波次）
	var row1_y := top_y + 24.0
	var dust_chip := Rect2(346.0, row1_y, 170.0, 40.0)
	_draw_hub_zine_pill(dust_chip, Color(0.10, 0.09, 0.09, 0.98), Color(0.95, 0.80, 0.42, 0.92), Vector2(3.0, 4.0), -0.012)
	var dust_ic := Vector2(dust_chip.position.x + 24.0, dust_chip.get_center().y)
	draw_circle(dust_ic, 10.5, Color(0.18, 0.16, 0.12, 0.96))
	TarotRenderer.draw_icon_star(self, dust_ic, 7.0, Color(0.98, 0.84, 0.36, 1.0))
	TarotRenderer.draw_text_fit(self, hub_black_f, Vector2(dust_chip.get_center().x + 14.0, dust_chip.get_center().y + 1.0), "星屑 %d" % stardust, dust_chip.size.x - 42.0, 19, bone_paper, 14, 1.1)

	var race_chip := Rect2(528.0, row1_y, 176.0, 40.0)
	_draw_hub_zine_pill(race_chip, Color(0.10, 0.09, 0.12, 0.98), Color(0.76, 0.62, 0.98, 0.92), Vector2(3.0, 4.0), 0.010)
	var race_ic := Vector2(race_chip.position.x + 24.0, race_chip.get_center().y)
	TarotRenderer.draw_diamond(self, race_ic, 9.5, TarotRenderer.DS_ARCANA_PURPLE)
	TarotRenderer.draw_diamond(self, race_ic, 4.5, Color(0.94, 0.88, 1.0, 0.98))
	var race_txt := "%d胜" % race_wins if race_matches > 0 else "最高 %d波" % highest_wave
	TarotRenderer.draw_text_fit(self, hub_black_f, Vector2(race_chip.get_center().x + 14.0, race_chip.get_center().y + 1.0), race_txt, race_chip.size.x - 42.0, 19, bone_paper, 14, 1.1)

	# 右侧 Row 2：可点击「厄兆阶数」绯红警戒签 + 「牌典进度」酸性青黄签
	var cal_roman: Array[String] = ["0阶", "I阶", "II阶", "III阶", "IV阶", "V阶"]
	var cal_str := cal_roman[clampi(calamity_level, 0, cal_roman.size() - 1)]
	var cal_chip := _hub_calamity_chip_rect()
	var cal_sc := _button_press_scale("hub_nav_0") if cal_chip.has_point(_btn_press_rect.get_center()) else 1.0
	draw_set_transform(cal_chip.get_center(), -0.022, Vector2(cal_sc, cal_sc))
	var lcal := Rect2(-cal_chip.size * 0.5, cal_chip.size)
	draw_rect(Rect2(lcal.position + Vector2(3.0, 4.0), lcal.size), Color(0.0, 0.0, 0.0, 0.88), true)
	draw_rect(lcal, zine_crimson, true)
	draw_rect(lcal, ink_black, false, 2.4)
	draw_circle(Vector2(lcal.position.x + 24.0, 0.0), 6.8, ink_black)
	TarotRenderer.draw_diamond(self, Vector2(lcal.position.x + 24.0, 0.0), 3.3, acid_lime if calamity_level > 0 else bone_paper)
	TarotRenderer.draw_text_outlined(self, hub_black_f, Vector2(14.0, 1.0), "厄兆 %s" % cal_str, 18, acid_lime if calamity_level > 0 else Color(0.99, 0.96, 0.90, 1.0), ink_black, 1.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var codex_chip := _hub_codex_chip_rect()
	var cod_sc := _button_press_scale("hub_nav_1") if codex_chip.has_point(_btn_press_rect.get_center()) else 1.0
	var total_cards_cnt := maxi(1, CardData.CARDS.size())
	draw_set_transform(codex_chip.get_center(), 0.018, Vector2(cod_sc, cod_sc))
	var lcod := Rect2(-codex_chip.size * 0.5, codex_chip.size)
	draw_rect(Rect2(lcod.position + Vector2(3.0, 4.0), lcod.size), Color(0.0, 0.0, 0.0, 0.88), true)
	draw_rect(lcod, acid_lime, true)
	draw_rect(lcod, ink_black, false, 2.4)
	TarotRenderer.draw_text_heavy_fit(self, hub_black_f, Vector2(0.0, 1.0), "牌典 %d/%d" % [discovered_cards.size(), total_cards_cnt], lcod.size.x - 14.0, 18, ink_black, 14, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右下并排两枚木刻贴纸，点击区向外多留 7px。
	var menu_btn_r := _hub_top_menu_rect()
	var menu_sc := _button_press_scale("hub_menu")
	draw_set_transform(menu_btn_r.get_center(), -0.025, Vector2(menu_sc, menu_sc))
	var lm := Rect2(-menu_btn_r.size * 0.5, menu_btn_r.size)
	if TEX_ZINE_BTN_SETTINGS != null:
		var lm_tex := lm.grow(2.0)
		draw_texture_rect(TEX_ZINE_BTN_SETTINGS, Rect2(lm_tex.position + Vector2(3.0, 4.0), lm_tex.size), false, Color(0.0, 0.0, 0.0, 0.85 * hub_a))
		draw_texture_rect(TEX_ZINE_BTN_SETTINGS, lm_tex, false, Color(1.0, 1.0, 1.0, hub_a))
	else:
		draw_rect(Rect2(lm.position + Vector2(3.0, 4.0), lm.size), Color(0.0, 0.0, 0.0, 0.90), true)
		draw_rect(lm, bone_paper, true)
		TarotRenderer.draw_text_heavy(self, hub_black_f, Vector2(0.0, 1.0), "设", 24, ink_black, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var mute_btn_r := _hub_top_mute_rect()
	var mute_sc := _button_press_scale("hub_mute")
	draw_set_transform(mute_btn_r.get_center(), 0.022, Vector2(mute_sc, mute_sc))
	var lmu := Rect2(-mute_btn_r.size * 0.5, mute_btn_r.size)
	var is_muted_now := (sfx != null and sfx.is_muted())
	if TEX_ZINE_BTN_SOUND != null:
		var lmu_tex := lmu.grow(2.0)
		draw_texture_rect(TEX_ZINE_BTN_SOUND, Rect2(lmu_tex.position + Vector2(3.0, 4.0), lmu_tex.size), false, Color(0.0, 0.0, 0.0, 0.85 * hub_a))
		var sound_tint := Color(0.76, 0.70, 0.68, hub_a) if is_muted_now else Color(1.0, 1.0, 1.0, hub_a)
		draw_texture_rect(TEX_ZINE_BTN_SOUND, lmu_tex, false, sound_tint)
		if is_muted_now:
			# 静音态：实心绯红漫画斜条印章 + 黑边阴影（零线性细线）
			var slash_pts := PackedVector2Array([
				Vector2(-22.0, -17.0), Vector2(-15.0, -23.0),
				Vector2(22.0, 16.0), Vector2(15.0, 22.0),
			])
			var slash_sh := PackedVector2Array([
				Vector2(-20.0, -15.0), Vector2(-13.0, -21.0),
				Vector2(24.0, 18.0), Vector2(17.0, 24.0),
			])
			draw_colored_polygon(slash_sh, Color(0.04, 0.03, 0.03, 0.92 * hub_a))
			draw_colored_polygon(slash_pts, Color(zine_crimson.r, zine_crimson.g, zine_crimson.b, 0.98 * hub_a))
	else:
		draw_rect(Rect2(lmu.position + Vector2(3.0, 4.0), lmu.size), Color(0.0, 0.0, 0.0, 0.90), true)
		draw_rect(lmu, Color(0.92, 0.78, 0.74, 1.0) if is_muted_now else bone_paper, true)
		TarotRenderer.draw_text_heavy(self, hub_black_f, Vector2(0.0, 1.0), "静" if is_muted_now else "音", 24, zine_crimson if is_muted_now else ink_black, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── 3. 左中「图钉档案卡」zine_panel_dossier.png（微动效 2：绕顶部黄铜图钉钟摆晃动） ──
	var active_pact_name := "风暴誓约"
	for pd_i: Dictionary in CardData.STARTER_PACTS:
		if str(pd_i.get("id", "")) == selected_pact_id:
			active_pact_name = str(pd_i.get("name", active_pact_name))
			break
	var dossier_r := _hub_dossier_rect()
	# 按透明内容包围盒裁切 src=(44,58,780,1028)，黄铜图钉实测中心=(416.5,202.2) -> uv=(0.4776,0.1403)
	var dos_src := Rect2(44.0, 58.0, 780.0, 1028.0)
	var pin_local := Vector2(dossier_r.size.x * 0.4776, dossier_r.size.y * 0.1403)
	var pin_pivot := dossier_r.position + pin_local
	var dos_rot := deg_to_rad(-2.5 + 1.1 * sin(t * 1.45) + 1.5 * _hub_dossier_press_u)
	var dos_sc := lerpf(1.0, 0.97, _hub_dossier_press_u)
	draw_set_transform(pin_pivot, dos_rot, Vector2(dos_sc, dos_sc))
	var ld_tex := Rect2(-pin_local, dossier_r.size)
	if TEX_ZINE_PANEL_DOSSIER != null:
		# 贴图自带约 -4.1° 左倾，局部回正 +3.2° 让外框与文字平行并呈现优雅 -2.5° 视觉钟摆
		draw_set_transform(pin_pivot, dos_rot + deg_to_rad(3.2), Vector2(dos_sc, dos_sc))
		draw_texture_rect_region(TEX_ZINE_PANEL_DOSSIER, ld_tex, dos_src, Color(1.0, 1.0, 1.0, hub_a))
		draw_set_transform(pin_pivot, dos_rot, Vector2(dos_sc, dos_sc))
	else:
		draw_rect(ld_tex, bone_paper, true)
		draw_rect(ld_tex, ink_black, false, 2.4)
	# 卡片局部排版（严格置于纸面空白安全区，跟随纸张同步钟摆且与纸边平行）
	var dos_cx := ld_tex.position.x + dossier_r.size.x * 0.485
	var dos_title_y := ld_tex.position.y + dossier_r.size.y * 0.34
	var d_head := "续局 · 第%d波" % resume_wave if resume_available else "牌局简报 ·"
	TarotRenderer.draw_text_heavy_fit(self, hub_black_f, Vector2(dos_cx, dos_title_y), d_head, dossier_r.size.x * 0.72, 23, ink_black, 16, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, hub_black_f, Vector2(dos_cx, dos_title_y + 38.0), active_pact_name, dossier_r.size.x * 0.72, 21, Color(0.14, 0.10, 0.08, 1.0), 16, 0.0)
	# 模拟铅字印刷细行装饰（强化档案剪报质感）
	for li in range(3):
		var ly := dos_title_y + 70.0 + float(li) * 11.5
		var lw := dossier_r.size.x * (0.62 if li < 2 else 0.42)
		draw_rect(Rect2(dos_cx - dossier_r.size.x * 0.31, ly, lw, 3.0), Color(0.16, 0.12, 0.10, 0.36 * hub_a), true)
	# 底部状态贴条（烛火待领脉冲红条）
	var d_foot := Rect2(dos_cx - dossier_r.size.x * 0.37, ld_tex.position.y + dossier_r.size.y * 0.72, dossier_r.size.x * 0.74, 38.0)
	draw_rect(Rect2(d_foot.position + Vector2(2.0, 3.0), d_foot.size), Color(0.0, 0.0, 0.0, 0.45 * hub_a), true)
	if not hub_daily_claimed:
		var pulse_u := 0.84 + 0.16 * sin(t * 4.2)
		draw_rect(d_foot, Color(zine_crimson.r, zine_crimson.g, zine_crimson.b, pulse_u * hub_a), true)
		draw_rect(d_foot, ink_black, false, 1.8)
		TarotRenderer.draw_text_heavy_fit(self, hub_black_f, d_foot.get_center(), "烛火 +30 待领", d_foot.size.x - 10.0, 18, acid_lime, 14, 0.0)
	else:
		draw_rect(d_foot, Color(0.14, 0.12, 0.11, 0.94 * hub_a), true)
		draw_rect(d_foot, ink_black, false, 1.8)
		TarotRenderer.draw_text_heavy_fit(self, hub_bold_f, d_foot.get_center(), "烛火已纳 · 换约", d_foot.size.x - 10.0, 17, bone_paper, 13, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── 4. 右中「胶带拍立得」zine_panel_polaroid.png（微动效 3：绕右上胶带反相钟摆） ──
	var stage_r := _hub_stage_card_rect()
	# 按透明内容裁切 src=(6,76,798,996)，胶带交叉偏右上支点=(456,168) -> uv=(0.564,0.092)
	var pol_src := Rect2(6.0, 76.0, 798.0, 996.0)
	var tape_local := Vector2(stage_r.size.x * 0.564, stage_r.size.y * 0.092)
	var tape_pivot := stage_r.position + tape_local
	var pol_rot := deg_to_rad(2.8 + 1.25 * sin(t * 1.3 + 2.1))
	var pol_sc := lerpf(1.0, 0.97, _hub_polaroid_press_u)
	draw_set_transform(tape_pivot, pol_rot, Vector2(pol_sc, pol_sc))
	var lp_tex := Rect2(-tape_local, stage_r.size)
	if TEX_ZINE_PANEL_POLAROID != null:
		# 贴图底边自带约 +5.1° 右倾，局部回正 -4.5° 让外框与文字完全平行，最终呈现精准 +2.8° 摆动
		draw_set_transform(tape_pivot, pol_rot - deg_to_rad(4.5), Vector2(pol_sc, pol_sc))
		draw_texture_rect_region(TEX_ZINE_PANEL_POLAROID, lp_tex, pol_src, Color(1.0, 1.0, 1.0, hub_a))
		draw_set_transform(tape_pivot, pol_rot, Vector2(pol_sc, pol_sc))
	else:
		draw_rect(lp_tex, bone_paper, true)
		draw_rect(lp_tex, ink_black, false, 2.4)
		draw_rect(lp_tex.grow(-18.0), Color(0.08, 0.08, 0.09, 1.0), true)
	# 拍立得黑框内区 (u=0.06..0.95, v=0.19..0.75) 与底部留白区 (v=0.76..0.95)
	var pol_cx := lp_tex.position.x + stage_r.size.x * 0.50
	var photo_cy := lp_tex.position.y + stage_r.size.y * 0.455
	var stage_name := "缄默庄家" if hub_show_dealer else str(show_codex.get("name", "三阶守卫"))
	var pol_prog := "竞速 %d胜" % race_wins if race_matches > 0 else "牌典 %d/%d" % [discovered_cards.size(), total_cards_cnt]
	TarotRenderer.draw_text_heavy_fit(self, hub_bold_f, Vector2(pol_cx, photo_cy - 38.0), "厄兆 %s" % cal_str, stage_r.size.x * 0.78, 18, acid_lime, 14, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, hub_black_f, Vector2(pol_cx, photo_cy + 1.0), stage_name, stage_r.size.x * 0.78, 22, Color(0.99, 0.91, 0.64, 1.0), 16, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, hub_bold_f, Vector2(pol_cx, photo_cy + 40.0), pol_prog, stage_r.size.x * 0.78, 18, bone_paper, 14, 0.0)
	# 底部拍立得白边操作语
	var pol_foot_y := lp_tex.position.y + stage_r.size.y * 0.858
	TarotRenderer.draw_text_heavy_fit(self, hub_black_f, Vector2(pol_cx, pol_foot_y), "切换守卫 ↻" if hub_show_dealer else "切回庄家 ↻", stage_r.size.x * 0.82, 20, ink_black, 15, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── 5. 下中「撕纸耳语条」zine_whisper_strip.png（微动效 4：纵向漂浮 + 红章透明度呼吸） ──
	var whisper_src := Rect2(20.0, 204.0, 1269.0, 456.0)
	var whisper_w := 648.0
	var whisper_h := whisper_w * (whisper_src.size.y / whisper_src.size.x)
	var whisper_bob_y := 2.5 * sin(t * 1.8 + 0.8)
	# 贴合底部 CTA 锚点（16:9 维持 ~870，全面屏高屏随之收紧，消除耳语条与主按钮间空档）
	var whisper_cy := clampf(table_r.position.y - 110.0, 830.0, 986.0) + btn_dy * 0.22 + whisper_bob_y
	var line1 := "「迷雾漫过，第零牌局已至。"
	var line2 := "你，准备好揭牌了吗？」"
	if not hub_show_dealer:
		var dl := HUB_GUARDIAN_IDLE_LINE
		if (_hub_guard_react_t > 0.0 or _hub_guard_blend_u > 0.35) and _hub_guard_line_idx >= 0:
			dl = HUB_GUARDIAN_REACT_LINES[_hub_guard_line_idx % HUB_GUARDIAN_REACT_LINES.size()]
		var wrapped := TarotRenderer.wrap_cn_text(hub_bold_f, "「%s」" % dl, 21, 470.0)
		line1 = wrapped[0] if wrapped.size() > 0 else "「执牌人，请入座。」"
		line2 = wrapped[1] if wrapped.size() > 1 else ""
	# 深灰撕纸主体中心落在 src 的 v=0.379 处
	var wh_top_y := whisper_cy - whisper_h * 0.379
	draw_set_transform(Vector2(360.0, wh_top_y + whisper_h * 0.5), 0.0, Vector2.ONE)
	var wh_loc := Rect2(-whisper_w * 0.5, -whisper_h * 0.5, whisper_w, whisper_h)
	if TEX_ZINE_WHISPER_STRIP != null:
		draw_texture_rect_region(TEX_ZINE_WHISPER_STRIP, wh_loc, whisper_src, Color(1.0, 1.0, 1.0, hub_a))
		# 左侧 WHISPER 红章叠加柔和透明度呼吸（0.85 ~ 1.0，零硬边线框）
		var stamp_alpha := 0.85 + 0.15 * (0.5 + 0.5 * sin(t * 2.2))
		var wh_glow_tex := VfxTextures.soft_glow()
		if wh_glow_tex != null:
			var st_c := Vector2(wh_loc.position.x + whisper_w * 0.13, wh_loc.position.y + whisper_h * 0.17)
			draw_texture_rect(wh_glow_tex, Rect2(st_c.x - 84.0, st_c.y - 42.0, 168.0, 84.0), false, Color(0.95, 0.18, 0.16, (1.0 - stamp_alpha) * 0.70 * hub_a))
	else:
		draw_rect(Rect2(wh_loc.position.x + 36.0, wh_loc.position.y + 30.0, wh_loc.size.x - 72.0, 96.0), Color(0.10, 0.095, 0.095, 0.94 * hub_a), true)
	# 在深炭黑撕纸带正中央渲染 20-21px 粗体台词 + 高对比粗黑描边（保证深色纸带上清晰易读）
	var text_cy := wh_loc.position.y + whisper_h * 0.379
	if line2 != "":
		TarotRenderer.draw_text_outlined(self, hub_bold_f, Vector2(0.0, text_cy - 15.0), line1, 21, Color(bone_paper.r, bone_paper.g, bone_paper.b, hub_a), ink_black, 2.2)
		TarotRenderer.draw_text_outlined(self, hub_bold_f, Vector2(0.0, text_cy + 16.0), line2, 21, Color(bone_paper.r, bone_paper.g, bone_paper.b, hub_a), ink_black, 2.2)
	else:
		TarotRenderer.draw_text_outlined(self, hub_bold_f, Vector2(0.0, text_cy + 1.0), line1, 21, Color(bone_paper.r, bone_paper.g, bone_paper.b, hub_a), ink_black, 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── 6. 黄金拇指区：左右微斜撕纸票签 + 主 CTA（撕裂羊皮纸 + 独立脉冲火漆印） ──
	var off_btn := Vector2(0.0, btn_dy)
	var left_tab := Rect2(_hub_pact_tab_rect().position + off_btn, _hub_pact_tab_rect().size)
	var pact_sc := _button_press_scale("hub_pact")
	draw_set_transform(left_tab.get_center(), -0.068, Vector2(pact_sc, pact_sc))
	var lt_r := Rect2(-left_tab.size * 0.5, left_tab.size)
	draw_rect(Rect2(lt_r.position + Vector2(3.0, 5.0), lt_r.size), Color(0.0, 0.0, 0.0, 0.85 * hub_a), true)
	draw_rect(lt_r, Color(0.11, 0.095, 0.095, 0.98 * hub_a), true)
	draw_rect(lt_r, zine_crimson, false, 2.6)
	draw_rect(Rect2(lt_r.position.x, lt_r.position.y, 6.0, lt_r.size.y), zine_crimson, true)
	if TEX_HUB_MASKING_TAPE != null:
		draw_set_transform(left_tab.get_center() + Vector2(-36.0, -lt_r.size.y * 0.5), 0.16, Vector2(pact_sc, pact_sc))
		draw_texture_rect(TEX_HUB_MASKING_TAPE, Rect2(-22.0, -8.0, 44.0, 16.0), false, Color(0.95, 0.92, 0.82, 0.86 * hub_a))
		draw_set_transform(left_tab.get_center(), -0.068, Vector2(pact_sc, pact_sc))
	TarotRenderer.draw_text_outlined(self, hub_black_f, Vector2(2.0, 1.0), "牌组契约", 19, bone_paper, ink_black, 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var right_tab := Rect2(_hub_swap_tab_rect().position + off_btn, _hub_swap_tab_rect().size)
	var swap_sc := _button_press_scale("hub_swap")
	draw_set_transform(right_tab.get_center(), 0.068, Vector2(swap_sc, swap_sc))
	var rt_r := Rect2(-right_tab.size * 0.5, right_tab.size)
	draw_rect(Rect2(rt_r.position + Vector2(3.0, 5.0), rt_r.size), Color(0.0, 0.0, 0.0, 0.85 * hub_a), true)
	draw_rect(rt_r, Color(0.11, 0.095, 0.095, 0.98 * hub_a), true)
	draw_rect(rt_r, acid_lime, false, 2.6)
	draw_rect(Rect2(rt_r.end.x - 6.0, rt_r.position.y, 6.0, rt_r.size.y), acid_lime, true)
	if TEX_HUB_MASKING_TAPE != null:
		draw_set_transform(right_tab.get_center() + Vector2(36.0, -rt_r.size.y * 0.5), -0.16, Vector2(swap_sc, swap_sc))
		draw_texture_rect(TEX_HUB_MASKING_TAPE, Rect2(-22.0, -8.0, 44.0, 16.0), false, Color(0.95, 0.92, 0.82, 0.86 * hub_a))
		draw_set_transform(right_tab.get_center(), 0.068, Vector2(swap_sc, swap_sc))
	TarotRenderer.draw_text_outlined(self, hub_black_f, Vector2(-2.0, 1.0), "切换守卫" if hub_show_dealer else "切回庄家", 19, bone_paper, ink_black, 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 主 CTA：按压时整体向阴影方向位移 Vector2(3, 4)，scale=0.965，阴影同步收窄
	var table_label := "续局 · 第%d波" % resume_wave if resume_available else "开启第零牌局"
	var cta_sc := lerpf(1.0, 0.965, _hub_cta_press_u)
	var cta_shift := Vector2(3.0, 4.0) * _hub_cta_press_u
	var sh_off := Vector2(5.0, 6.0).lerp(Vector2(2.0, 2.0), _hub_cta_press_u)
	var twist_rad := 0.0 if reduced_motion else deg_to_rad(5.0) * sin(PI * clampf(_hub_seat_twist_t / 0.22, 0.0, 1.0))
	var cta_center := table_r.get_center() + cta_shift
	draw_set_transform(cta_center, twist_rad * 0.25, Vector2(cta_sc, cta_sc))
	var loc_tbl := Rect2(-table_r.size * 0.5, table_r.size)
	# 偏移实心黑影（与按钮贴合）
	draw_rect(Rect2(loc_tbl.position + sh_off + Vector2(6.0, 4.0), loc_tbl.size - Vector2(12.0, 8.0)), Color(0.0, 0.0, 0.0, 0.72 * hub_a), true)
	if TEX_HUB_CTA_PARCHMENT != null:
		var cta_tex_r := loc_tbl.grow_individual(18.0, 14.0, 18.0, 14.0)
		draw_texture_rect(TEX_HUB_CTA_PARCHMENT, cta_tex_r, false, Color(1.0, 0.98, 0.94, hub_a))
	else:
		draw_rect(loc_tbl, bone_paper, true)
		draw_rect(loc_tbl, ink_black, false, 3.0)
	# 主按钮大字号（30px 粗体暗墨实字 + 锐利 2px 绯红硬阴影，去除半透明重影发虚）
	var cta_font_sz := 30
	while cta_font_sz > 28 and hub_black_f.get_string_size(table_label, HORIZONTAL_ALIGNMENT_LEFT, -1, cta_font_sz).x > loc_tbl.size.x - 108.0:
		cta_font_sz -= 1
	var txt_c := Vector2(22.0, 2.0)
	TarotRenderer.draw_text_heavy(self, hub_black_f, txt_c + Vector2(2.0, 2.0), table_label, cta_font_sz, Color(0.54, 0.10, 0.10, 0.78 * hub_a), 0.0)
	TarotRenderer.draw_text_outlined(self, hub_black_f, txt_c, table_label, cta_font_sz, Color(0.06, 0.04, 0.03, hub_a), Color(0.03, 0.02, 0.015, hub_a), 0.6)
	# 待机 5.2 s 后仅扫一次 16 px 斜光
	if not reduced_motion and not modal_dim and _hub_idle_t >= 5.2 and _hub_idle_t <= 5.85:
		var sw_u := clampf((_hub_idle_t - 5.2) / 0.65, 0.0, 1.0)
		var sx := lerpf(loc_tbl.position.x + 24.0, loc_tbl.end.x - 24.0, sw_u)
		var sw_a := sin(PI * sw_u) * 0.24 * hub_a
		draw_colored_polygon(PackedVector2Array([
			Vector2(sx - 8.0, loc_tbl.position.y + 8.0),
			Vector2(sx + 8.0, loc_tbl.position.y + 8.0),
			Vector2(sx - 4.0, loc_tbl.end.y - 8.0),
			Vector2(sx - 20.0, loc_tbl.end.y - 8.0),
		]), Color(1.0, 0.94, 0.76, sw_a))
	# 左上压角火漆印（微动效 5：独立微脉冲 1.0 + 0.03 * sin(t * 2.6)）
	var seal_pulse := 1.0 + 0.03 * sin(t * 2.6)
	var seal_pos := cta_center + Vector2(-loc_tbl.size.x * 0.5 + 22.0, -loc_tbl.size.y * 0.5 + 20.0) * cta_sc
	draw_set_transform(seal_pos, -0.10, Vector2(cta_sc * seal_pulse, cta_sc * seal_pulse))
	if TEX_HUB_WAX_SEAL != null:
		draw_texture_rect(TEX_HUB_WAX_SEAL, Rect2(-40.0 + 3.0, -40.0 + 5.0, 80.0, 80.0), false, Color(0.0, 0.0, 0.0, 0.50 * hub_a))
		draw_texture_rect(TEX_HUB_WAX_SEAL, Rect2(-40.0, -40.0, 80.0, 80.0), false, Color(1.0, 1.0, 1.0, hub_a))
	else:
		draw_circle(Vector2.ZERO, 30.0, zine_crimson)
	# 右上角酸性青黄警戒贴纸 ZERO // NO.00
	var caut_pos := cta_center + Vector2(loc_tbl.size.x * 0.5 - 52.0, -loc_tbl.size.y * 0.5 + 2.0) * cta_sc
	draw_set_transform(caut_pos, 0.095, Vector2(cta_sc, cta_sc))
	var caut_r := Rect2(-64.0, -14.0, 128.0, 28.0)
	draw_rect(Rect2(caut_r.position + Vector2(3.0, 4.0), caut_r.size), Color(0.0, 0.0, 0.0, 0.85 * hub_a), true)
	draw_rect(caut_r, acid_lime, true)
	draw_rect(caut_r, ink_black, false, 2.2)
	TarotRenderer.draw_text_heavy_fit(self, hub_latin_f, Vector2(0.0, 1.0), "ZERO // NO.00", 116.0, 13, ink_black, 10, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if resume_available:
		var new_r := Rect2(_hub_new_rect().position + off_btn, _hub_new_rect().size)
		var new_sc := _button_press_scale("hub_new")
		var new_lbl := "再次点击 · 清档开新局" if confirm_new_game else "重 开 新 牌 局"
		draw_set_transform(new_r.get_center(), 0.0, Vector2(new_sc, new_sc))
		TarotRenderer.draw_torn_strip_button(self, Rect2(-new_r.size * 0.5, new_r.size), font, new_lbl, 20, "crimson" if confirm_new_game else "parchment", true, 0.35 if confirm_new_game else 0.0, hub_a)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── 7. 底部五槽贴边拇指导航栏（覆盖物理底边 + 选中态微浮与金晕呼吸） ──
	var nav_badges := ["" if hub_daily_claimed else "1", "", "", "", ""]
	TarotRenderer.draw_hub_nav_bar(self, font, 0 if hub_vault_open else 2, VIEW_W, nav_bottom_y, t, nav_badges, _screen_rect.end.y)
	for ni in range(5):
		if _btn_press_id == "hub_nav_%d" % ni and _btn_press_active:
			var nr := TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_y)
			var lift_px := 4.0 * CardDealMotion.ease_quad_out(_btn_press_t)
			draw_rect(Rect2(nr.position.x + 12.0, nr.position.y + 8.0 - lift_px, nr.size.x - 24.0, 3.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85), true)


func _calamity_row(i: int) -> Rect2:
	return Rect2(119, 516 + i * 98, 482, 88)

func _vault_tier(i: int) -> int:
	return maxi(0, calamity_level - 1) + i

func _hub_vault_theme_rect(i: int) -> Rect2:
	return Rect2(134 + i * 160, 864, 132, 136)

func _draw_hub_vault_drawer() -> void:
	# 15 缄默密藏：0–440 ms 推开（0–80 松扣压窗 / 80–170 上推 32 px / 170–220 惯性 4 px 归位 / 220–440 细光走选中边框）
	var slide_y := 0.0
	var dim_a := 0.30
	var drawer_a := 1.0
	var seal_dy := 0.0
	var sweep_u := 1.0
	if _vault_closing:
		var cu := clampf(_vault_close_t / 0.16, 0.0, 1.0)
		var ce := cu * cu
		slide_y = ce * 40.0
		dim_a = lerpf(0.30, 0.0, cu)
		drawer_a = 1.0 - cu
		sweep_u = 0.0
	elif not reduced_motion:
		var v_ms := _vault_open_t * 1000.0
		dim_a = lerpf(0.14, 0.30, clampf(v_ms / 80.0, 0.0, 1.0))
		if v_ms < 80.0:
			slide_y = 32.0
			drawer_a = 0.55 + 0.45 * (v_ms / 80.0)
		elif v_ms < 170.0:
			var push_u := CardDealMotion.ease_cubic_out((v_ms - 80.0) / 90.0)
			slide_y = lerpf(32.0, -4.0, push_u)
			seal_dy = lerpf(4.0, 0.0, minf(1.0, push_u * 1.4)) # 顶端火漆先停稳
		elif v_ms < 220.0:
			var set_u := CardDealMotion.ease_cubic_out((v_ms - 170.0) / 50.0)
			slide_y = lerpf(-4.0, 0.0, set_u)
		sweep_u = clampf((v_ms - 220.0) / 220.0, 0.0, 1.0)
	draw_rect(_screen_rect, Color(0.015, 0.012, 0.018, dim_a), true)
	draw_set_transform(Vector2(0.0, slide_y), 0.0, Vector2.ONE)
	UI.art(self, UI.MODAL, HUB_VAULT_RECT, Color(1.0, 1.0, 1.0, drawer_a))
	UI.seal(self, Vector2(360, 243 + seal_dy), 112)
	UI.art(self, UI.PAPER, Rect2(167, 312, 386, 124), Color(1.0, 1.0, 1.0, drawer_a))
	UI.label(self, Vector2(360, 375), "缄默密藏", 316, 72, Color(UI.INK, drawer_a), 900)
	UI.label(self, Vector2(360, 452), "SILENT VAULT", 330, 23, Color(UI.GOLD, drawer_a))
	UI.rule(self, Vector2(360, 486), 432)
	for i in range(3):
		var tier := _vault_tier(i)
		var selected := tier == calamity_level
		var locked := tier > unlocked_calamity
		var row := _calamity_row(i)
		var r_sc := _button_press_scale("vault_cal_%d" % i) if not locked else 1.0
		if r_sc < 0.999:
			draw_set_transform(row.get_center() + Vector2(0.0, slide_y), 0.0, Vector2(r_sc, r_sc))
			row = Rect2(-row.size * 0.5, row.size)
		UI.wager(self, row, selected, locked)
		var numeral := str(["0", "I", "II", "III", "IV", "V"][tier]) if tier <= 5 else str(tier)
		UI.label(self, row.position + Vector2(80, 44), "灾厄 %s 阶" % numeral, 114, 24, UI.GOLD)
		var effect := "常规" if tier == 0 else "敌人生命 +%d%%" % (tier * 22)
		UI.label(self, row.position + Vector2(282, 44), effect, 199, 26, Color("c7af91") if locked else UI.IVORY)
		if selected:
			UI.seal(self, row.position + Vector2(447, 42), 62)
			# 220–440 ms 细光沿当前选中项边框走到右端印章
			if sweep_u > 0.01 and sweep_u < 1.0 and not reduced_motion:
				var gl_x := lerpf(row.position.x + 20.0, row.end.x - 36.0, sweep_u)
				draw_line(Vector2(maxf(row.position.x + 20.0, gl_x - 68.0), row.position.y + 2.0), Vector2(gl_x, row.position.y + 2.0), Color(CardData.COL_GOLD_BRIGHT, sin(sweep_u * PI) * 0.95), 2.4, true)
		elif locked:
			UI.label(self, row.position + Vector2(420, 44), "未解锁", 66, 17, UI.GOLD)
		if r_sc < 0.999:
			draw_set_transform(Vector2(0.0, slide_y), 0.0, Vector2.ONE)
	UI.rule(self, Vector2(360, 838), 435)
	for i in range(3):
		var box := _hub_vault_theme_rect(i)
		var is_cur_t := (hub_theme_idx == i)
		var is_held_t := (_vault_theme_hold_idx == i and _btn_press_active)
		var rot_t := deg_to_rad(6.0) if (is_held_t and not reduced_motion) else 0.0
		if is_cur_t:
			UI.glow(self, box.get_center(), Vector2(210, 204), Color(1, 0.72, 0.25, 0.55 * drawer_a))
			# 双刻痕保留选择
			draw_arc(box.get_center(), 60.0, -0.35, 0.35, 10, Color(CardData.COL_GOLD_BRIGHT, 0.85 * drawer_a), 2.0, true)
			draw_arc(box.get_center(), 60.0, PI - 0.35, PI + 0.35, 10, Color(CardData.COL_GOLD_BRIGHT, 0.85 * drawer_a), 2.0, true)
		draw_set_transform(box.get_center() + Vector2(0.0, slide_y), rot_t, Vector2.ONE * _button_press_scale("vault_theme_%d" % i))
		# 60% of the star frame is open. Tuck the coin edge under its inner rim.
		var coin := Rect2(Vector2(-56, -56), Vector2(112, 112))
		var tint: Color = [Color(0.82, 0.95, 1.26, drawer_a), Color(1.18, 0.67, 0.70, drawer_a), Color(1.24, 1.11, 0.81, drawer_a)][i]
		UI.art(self, "res://assets/relics/%s.png" % ["compass", "keys", "chalice"][i], coin, tint)
		UI.art(self, "ui_relic_medallion_frame", coin.grow(17), Color(1.0, 1.0, 1.0, drawer_a))
		draw_set_transform(Vector2(0.0, slide_y), 0.0, Vector2.ONE)
	var balance := "%d 星屑" % stardust
	var gift_sc := _button_press_scale("vault_gift")
	draw_set_transform(BTN_HUB_VAULT_GIFT.get_center() + Vector2(0.0, slide_y), 0.0, Vector2(gift_sc, gift_sc))
	UI.label(self, Vector2.ZERO, (balance + "  ·  已领取") if hub_daily_claimed else (balance + "  ·  领取 +30"), 312, 26, Color(UI.GOLD, drawer_a))
	draw_set_transform(Vector2(0.0, slide_y), 0.0, Vector2.ONE)
	# 馈赠成功后 3 粒星屑沿左边缘飞向余额
	for gs: Dictionary in _vault_gift_sparks:
		var gt := float(gs["t"])
		if gt < 0.0:
			continue
		var gu := clampf(gt / maxf(0.01, float(gs["dur"])), 0.0, 1.0)
		var gp: Vector2 = Vector2(gs["from"]).lerp(Vector2(gs["to"]), CardDealMotion.ease_cubic_out(gu)) + Vector2(0.0, -sin(gu * PI) * 26.0)
		TarotRenderer.draw_icon_star(self, gp, 6.0, Color(CardData.COL_GOLD_BRIGHT, 1.0 - gu * 0.4))
	var close_sc := _button_press_scale("vault_close")
	draw_set_transform(BTN_HUB_VAULT_CLOSE.get_center() + Vector2(0.0, slide_y), 0.0, Vector2(close_sc, close_sc))
	UI.primary(self, Rect2(-BTN_HUB_VAULT_CLOSE.size * 0.5, BTN_HUB_VAULT_CLOSE.size), "收起密藏", 33)
	draw_set_transform(Vector2(0.0, slide_y), 0.0, Vector2.ONE)
	var pact_sc := _button_press_scale("vault_pact")
	draw_set_transform(BTN_HUB_VAULT_PACT.get_center() + Vector2(0.0, slide_y), 0.0, Vector2(pact_sc, pact_sc))
	UI.label(self, Vector2.ZERO, "初始契约  ›", 188, 21, Color(UI.GOLD, drawer_a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 密藏内拒绝提示胶囊（如未解锁灾厄行/已领取）
	if _reject_fx_elapsed < REJECT_FX_DUR and _reject_fx_text != "":
		var rfade := 1.0 - smoothstep(REJECT_FX_DUR - 0.22, REJECT_FX_DUR, _reject_fx_elapsed)
		TarotRenderer.draw_reject_bars(self, _reject_fx_anchor, _reject_fx_half_w, _reject_fx_elapsed, TarotRenderer.DS_WAX_BRIGHT, rfade)
		var rpw := clampf(font.get_string_size(_reject_fx_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0, 146.0, 260.0)
		var rpr := Rect2(clampf(_reject_fx_anchor.x - rpw * 0.5, 24.0, VIEW_W - rpw - 24.0), clampf(_reject_fx_anchor.y - 46.0, 160.0, VIEW_H - 160.0), rpw, 30.0)
		TarotRenderer.draw_sleek_pill(self, rpr, Color(0.14, 0.04, 0.04, 0.94), TarotRenderer.DS_WAX_BRIGHT, rfade)
		TarotRenderer.draw_text_fit(self, font, rpr.get_center(), _reject_fx_text, rpw - 18.0, 14, Color(0.99, 0.91, 0.84, rfade), 11, 0.8)
	TarotRenderer.draw_gothic_corner_flourish(self, Vector2(690, 1234), -1, -1, 0.76)

func _draw_hub_intro_modal() -> void:
	draw_rect(_screen_rect, Color(0.015, 0.011, 0.009, 0.78), true)
	var box := HUB_INTRO_RECT
	var mtex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if mtex != null:
		# 3-Slice 竖向等比绘制青石红蜡石碑（顶部红蜡火漆印 100% 正圆零拉伸！）
		var tw := float(mtex.get_width())
		var th := float(mtex.get_height())
		var s := box.size.x / maxf(1.0, tw)
		var src_top_h := 196.0
		var src_bot_h := 160.0
		var src_mid_h := th - src_top_h - src_bot_h
		var dst_top_h := src_top_h * s
		var dst_bot_h := src_bot_h * s
		var dst_mid_h := maxf(0.0, box.size.y - dst_top_h - dst_bot_h)
		draw_texture_rect_region(mtex, Rect2(box.position.x, box.position.y, box.size.x, dst_top_h), Rect2(0.0, 0.0, tw, src_top_h))
		var cut_h := minf(src_mid_h, dst_mid_h / s)
		draw_texture_rect_region(mtex, Rect2(box.position.x, box.position.y + dst_top_h, box.size.x, dst_mid_h), Rect2(0.0, src_top_h + (src_mid_h - cut_h) * 0.5, tw, cut_h))
		draw_texture_rect_region(mtex, Rect2(box.position.x, box.end.y - dst_bot_h, box.size.x, dst_bot_h), Rect2(0.0, th - src_bot_h, tw, src_bot_h))
	else:
		TarotRenderer.draw_ornate_panel(self, box, Color(0.14, 0.11, 0.075, 0.98), Color(0.05, 0.038, 0.028, 0.99), CardData.COL_GOLD_FX, true)

	var cx := VIEW_W * 0.5
	_txt_center(Vector2(cx, box.position.y + 150.0), "钟 楼 圣 殿 · 入 殿 导 览", 25, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(box.position.x + 112.0, box.end.x - 112.0, box.position.y + 178.0, 0.62, true)
	_txt_fit(Vector2(cx, box.position.y + 206.0), "执牌人，这里是你的圣殿中枢，可随时前往三处试炼：", box.size.x - 168.0, 15, CardData.COL_IVORY_LIGHT, 12)

	var entries: Array[Array] = [
		["⚔  入座开局 · 主线牌桌", "缔结初始契约，召唤神兽、升星融合并埋设暗牌抵御十波妖潮。"],
		["✦  星轨竞速 · 三轮赛马", "上/中/下三档座驾田忌博弈，以 1~13 牌型与秘仪冲刺苍穹星门。"],
		["❖  缄默法典 & 钟楼纪事", "随时翻阅全部守卫图鉴、融合配方，或重温序章与庄家手记。"],
	]
	var in_l := box.position.x + 106.0
	var in_w := box.size.x - 212.0
	for i in range(entries.size()):
		var ey := box.position.y + 244.0 + float(i) * 116.0
		TarotRenderer.draw_text_fit(self, font, Vector2(cx, ey + 18.0), str(entries[i][0]), in_w - 16.0, 19, CardData.COL_GOLD_BRIGHT, 14, 1.0)
		_draw_wrapped_lines(cx, ey + 50.0, str(entries[i][1]), 22, 24.0, 15, CardData.COL_IVORY_LIGHT)
		if i < entries.size() - 1:
			_draw_engraved_divider(in_l + 24.0, in_l + in_w - 24.0, ey + 96.0, 0.42, false)

	TarotRenderer.draw_ornate_button(self, BTN_HUB_INTRO_OK, font, "知 晓 · 步 入 圣 殿", 20, "crimson", true, 0.58 + 0.30 * sin(global_time * 3.8))


func _draw_chronicle_backdrop() -> void:
	var book := TarotRenderer.get_tex("res://assets/ui/ui_chronicle_grimoire_bg.png")
	TarotRenderer.draw_stage_backdrop(_chronicle_bg_layer, book, _screen_rect, Color.WHITE, 72, 1190)
	TarotRenderer.draw_edge_texture(_chronicle_bg_layer, _screen_rect, TarotRenderer.get_tex("res://assets/ui/ui_dossier_board_bg.png"), Color(0.90, 0.78, 0.65, 0.54))

func _draw_chronicle_overlay() -> void:
	# 所有实体底图、编织红毛线 Line2D、褶皱美纹胶布与 3D 黄铜图钉由物理分层节点承载，此处仅同步可见性与重绘
	_sync_physical_board_layers()

func _draw_chronicle_fg() -> void:
	var ci: CanvasItem = _chronicle_fg_layer
	if ci == null:
		return
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font

	var glow_tex := VfxTextures.soft_glow()

	# 顶部栏（完整落在古籍皮书上沿留黑区）：返回环 + 破译/星屑雕牌 + 重演序章雕牌
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	TarotRenderer.draw_round_tool(ci, BTN_CHRONICLE_BACK, "back", _btn_press_id == "chronicle_back")
	var pill_r := Rect2(110.0, 18.0, 362.0, 60.0)
	if tex_tag != null:
		ci.draw_texture_rect(tex_tag, Rect2(pill_r.position + Vector2(0.0, 3.0), pill_r.size), false, Color(0.0, 0.0, 0.0, 0.44))
		ci.draw_texture_rect(tex_tag, pill_r, false, Color(1.04, 0.99, 0.92, 1.0))
	else:
		TarotRenderer.draw_bordered_pill(ci, pill_r, Color(0.09, 0.08, 0.07, 0.94), TarotRenderer.DS_GILDED, 1.5, 1.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_bold, pill_r.get_center(), "破译残卷 %d/4  ·  ✦ %d 星屑" % [unlocked_notes.size(), stardust], 264.0, 17, Color(0.96, 0.90, 0.76, 1.0), 11, 0.0)

	var replay_r := BTN_CHRONICLE_REPLAY
	var replay_sc := _button_press_scale("chronicle_replay")
	ci.draw_set_transform(replay_r.get_center(), 0.0, Vector2(replay_sc, replay_sc))
	var rep_local := Rect2(-replay_r.size * 0.5, replay_r.size)
	if tex_tag != null:
		ci.draw_texture_rect(tex_tag, Rect2(rep_local.position + Vector2(0.0, 3.0), rep_local.size), false, Color(0.0, 0.0, 0.0, 0.44))
		ci.draw_texture_rect(tex_tag, rep_local.grow_individual(8.0, 4.0, 8.0, 4.0), false, Color(1.16, 1.04, 0.80, 1.0))
	else:
		TarotRenderer.draw_ornate_button(ci, rep_local, font, "", 14, "gold", true)
	TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2.ZERO, "重演序章", 134.0, 19, Color(0.99, 0.92, 0.72, 1.0), 11, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 放大贴合书页顶部的拼贴主标题「缄默残章 · CHRONICLE」（白底块复用真实粗粝旧纸条）
	var polaroid_tex := TarotRenderer.get_tex("res://assets/ui/ui_polaroid_photo_frame.png")
	var rough_strip_tex := TarotRenderer.get_tex("res://assets/ui/ui_paper_strip_rough.png")
	var ty := 128.0
	var title_blocks := [
		["缄", 92.0, 68.0, -0.055, false, false],
		["默", 162.0, 68.0, 0.042, false, false],
		["残", 234.0, 72.0, -0.032, true, false],
		["章", 306.0, 68.0, 0.038, false, false],
		["· CHRONICLE", 476.0, 252.0, -0.018, false, true],
	]
	for bi in range(title_blocks.size()):
		var b: Array = title_blocks[bi]
		var bx := float(b[1])
		var bw := float(b[2])
		var b_rot := float(b[3])
		var is_red := bool(b[4])
		var is_en := bool(b[5])
		var bh := 64.0 if not is_en else 54.0
		ci.draw_set_transform(Vector2(bx, ty + (3.0 if is_en else 0.0)), b_rot, Vector2.ONE)
		var br := Rect2(-bw * 0.5, -bh * 0.5, bw, bh)
		if rough_strip_tex != null:
			var t_tint := Color(0.92, 0.87, 0.78, 0.99) if is_red else Color(1.0, 0.98, 0.94, 0.99)
			if is_en:
				ci.draw_texture_rect(rough_strip_tex, Rect2(br.position + Vector2(2.0, 5.0), br.size), false, Color(0.0, 0.0, 0.0, 0.44))
				ci.draw_texture_rect(rough_strip_tex, br, false, t_tint)
			else:
				var sq_src := Rect2(560.0 + float(bi * 140), 14.0, 380.0, 392.0)
				ci.draw_texture_rect_region(rough_strip_tex, Rect2(br.position + Vector2(2.0, 5.0), br.size), sq_src, Color(0.0, 0.0, 0.0, 0.44))
				ci.draw_texture_rect_region(rough_strip_tex, br, sq_src, t_tint)
		else:
			var fill_c := Color(0.86, 0.80, 0.69, 0.98) if is_red else Color(0.93, 0.88, 0.78, 0.98)
			TarotRenderer.draw_torn_paper_rect(ci, br, fill_c, Color(0.36, 0.28, 0.18, 0.72), 113 + bi * 19, 2.8, Vector2(2.5, 5.0), 1.0, false)
		if is_en:
			TarotRenderer.draw_text_heavy_fit(ci, TarotRenderer.font_latin_caps(), Vector2(0.0, 1.0), str(b[0]), bw - 22.0, 28, Color(0.10, 0.08, 0.06, 1.0), 18, 0.0)
		elif is_red:
			TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 1.0), str(b[0]), bw - 10.0, 46, Color(0.56, 0.10, 0.12, 1.0), 28, 0.0)
		else:
			TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 1.0), str(b[0]), bw - 10.0, 44, Color(0.10, 0.08, 0.06, 1.0), 26, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右侧小档案邮戳铭牌
	ci.draw_set_transform(Vector2(636.0, ty + 20.0), 0.13, Vector2.ONE)
	TarotRenderer.draw_torn_paper_rect(ci, Rect2(-44.0, -22.0, 88.0, 44.0), Color(0.12, 0.11, 0.10, 0.92), Color(0.76, 0.62, 0.34, 0.80), 229, 2.0, Vector2(2.0, 4.0), 1.0, false)
	TarotRenderer.draw_text_fit(ci, TarotRenderer.font_latin_caps(), Vector2(0.0, -6.0), "ARCHIVE", 74.0, 9, Color(0.90, 0.78, 0.50, 0.90), 8, 0.2)
	TarotRenderer.draw_text_fit(ci, TarotRenderer.font_latin_caps(), Vector2(0.0, 8.0), "NO.004", 74.0, 9, Color(0.84, 0.74, 0.54, 0.86), 8, 0.2)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 副标题黑底条（紧凑贴合主标题与页签）
	var sub_r := Rect2(VIEW_W * 0.5 - 196.0, ty + 42.0, 392.0, 22.0)
	TarotRenderer.draw_bordered_pill(ci, sub_r, Color(0.04, 0.04, 0.04, 0.84), Color(0.56, 0.44, 0.24, 0.48), 1.0, 1.0)
	TarotRenderer.draw_text_fit(ci, TarotRenderer.font_latin_caps(), sub_r.get_center(), "MYSTERY CHRONICLE // LORE BOARD", 364.0, 11, Color(0.86, 0.76, 0.56, 0.92), 9, 0.4)

	# 双页签切换（复用 ui_gothic_tag_plaque.png，选中态亮金浮光）
	var tabs := [
		[BTN_CHRONICLE_TAB_BOARD, "三幕线索板", chronicle_page == 0],
		[BTN_CHRONICLE_TAB_NOTES, "庄家手记 (%d/4)" % unlocked_notes.size(), chronicle_page == 1],
	]
	for t_info in tabs:
		var tr: Rect2 = t_info[0]
		var t_lbl := str(t_info[1])
		var is_sel := bool(t_info[2])
		if is_sel and glow_tex != null:
			var gsz := tr.size * Vector2(1.18, 1.60)
			ci.draw_texture_rect(glow_tex, Rect2(tr.get_center() - gsz * 0.5, gsz), false, Color(1.0, 0.78, 0.30, 0.30))
		if tex_tag != null:
			var dr := tr.grow_individual(12.0, 6.0, 12.0, 6.0)
			ci.draw_texture_rect(tex_tag, Rect2(dr.position + Vector2(0.0, 3.0), dr.size), false, Color(0.0, 0.0, 0.0, 0.44))
			ci.draw_texture_rect(tex_tag, dr, false, Color(1.22, 1.08, 0.78, 1.0) if is_sel else Color(0.62, 0.58, 0.54, 0.90))
		else:
			TarotRenderer.draw_ornate_button(ci, tr, font, "", 15, "gold" if is_sel else "slate", true)
		if is_sel:
			ci.draw_line(Vector2(tr.position.x + 56.0, tr.position.y + 4.0), Vector2(tr.end.x - 56.0, tr.position.y + 4.0), Color(1.0, 0.90, 0.58, 0.88), 2.0)
			TarotRenderer.draw_diamond(ci, Vector2(tr.position.x + 42.0, tr.get_center().y), 4.0, Color(1.0, 0.90, 0.60, 1.0))
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, tr.get_center() + Vector2(6.0 if is_sel else 0.0, 0.0), t_lbl, tr.size.x - 56.0, 16, Color(0.99, 0.92, 0.70, 1.0) if is_sel else Color(0.76, 0.71, 0.62, 0.90), 12, 0.0)

	if chronicle_page == 0:
		var arch_active := (not _chronicle_new_notes.is_empty()) and _chronicle_archive_fx_t < 0.90 and (not reduced_motion)
		var arch_ms := _chronicle_archive_fx_t * 1000.0
		var c1_pos := Vector2(194.0, 428.0)
		var c1_rot := -0.055
		var c2_pos := Vector2(526.0, 576.0)
		var c2_rot := 0.06
		var c3_pos := Vector2(360.0, 922.0)
		var c3_rot := -0.018

		# ── 章节拍立得 1：第一章 · 钟楼灰雾 ──────────────────────────────────
		if glow_tex != null:
			ci.draw_texture_rect(glow_tex, Rect2(c1_pos.x - 216.0, c1_pos.y - 242.0, 432.0, 496.0), false, Color(0.0, 0.0, 0.0, 0.72))
		var c1_curl := (2.0 * sin(clampf(arch_ms / 120.0, 0.0, 1.0) * PI)) if (arch_active and arch_ms <= 120.0) else 0.0
		ci.draw_set_transform(c1_pos + Vector2(c1_curl * 0.5, c1_curl), c1_rot, Vector2.ONE)
		var c1_r := Rect2(-134.0, -176.0, 268.0, 352.0)
		if polaroid_tex != null:
			ci.draw_texture_rect(polaroid_tex, Rect2(c1_r.position + Vector2(4.0, 8.0), c1_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
			ci.draw_texture_rect(polaroid_tex, c1_r, false, Color(1.0, 0.98, 0.95, 1.0))
		var art1_r := Rect2(-116.0, -156.0, 232.0, 248.0)
		ci.draw_rect(art1_r.grow(2.0), Color(0.32, 0.24, 0.16, 0.48), true)
		var tex1 := TarotRenderer.get_tex("res://assets/ui/title_splash_bg.png")
		if tex1 != null:
			TarotRenderer.draw_tex_aspect_fill(ci, tex1, art1_r, Color(0.94, 0.95, 0.96, 1.0), 0.32, 1.06)
		ci.draw_rect(art1_r, Color(0.22, 0.17, 0.12, 0.86), false, 1.8)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 132.0), "第一章 · 钟楼灰雾", 232.0, 22, Color(0.11, 0.08, 0.05, 1.0), 15, 0.0)
		TarotRenderer.draw_wax_seal(ci, Vector2(106.0, 62.0), 40.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(106.0, 58.0), "已破译", 70.0, 17, Color(0.99, 0.92, 0.80, 1.0), 13, 0.0)
		ci.draw_polyline(PackedVector2Array([Vector2(97.0, 75.0), Vector2(104.0, 82.0), Vector2(116.0, 70.0)]), Color(0.99, 0.92, 0.80, 0.92), 2.4, true)
		# 《被划去的名字》支线纸签与优先级状态（照片与纸签皆可点击进入）
		if adventure_store != null:
			var vs := VeraStoryScript.resolve_entry_summary(adventure_store.data)
			var tag_r := _chronicle_vera_local_tag_rect()
			var c1_xf := Transform2D(c1_rot, c1_pos + Vector2(c1_curl * 0.5, c1_curl))
			var tag_xf := c1_xf * Transform2D(0.038, tag_r.get_center())
			ci.draw_set_transform_matrix(tag_xf)
			var t_loc := Rect2(-tag_r.size * 0.5, tag_r.size)
			if rough_strip_tex != null:
				ci.draw_texture_rect(rough_strip_tex, Rect2(t_loc.position + Vector2(2.0, 4.0), t_loc.size), false, Color(0.0, 0.0, 0.0, 0.44))
				ci.draw_texture_rect(rough_strip_tex, t_loc, false, Color(0.99, 0.93, 0.78, 1.0))
			else:
				ci.draw_rect(t_loc, Color(0.95, 0.88, 0.72, 0.98), true)
			var acc_s := str(vs.get("accent", "gold"))
			var badge_col := Color(0.56, 0.10, 0.12, 1.0) if acc_s == "crimson" else (Color(0.14, 0.42, 0.34, 1.0) if acc_s == "emerald" else Color(0.45, 0.28, 0.08, 1.0))
			TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, -9.0), "《被划去的名字》", t_loc.size.x - 16.0, 18, Color(0.10, 0.07, 0.04, 1.0), 13, 0.0)
			TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(0.0, 13.0), str(vs.get("badge", "新残章")), t_loc.size.x - 24.0, 14, badge_col, 11, 0.0)
			ci.draw_set_transform_matrix(c1_xf)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# ── 章节拍立得 2：第二章 · 逆时星官 ──────────────────────────────────
		if glow_tex != null:
			ci.draw_texture_rect(glow_tex, Rect2(c2_pos.x - 216.0, c2_pos.y - 242.0, 432.0, 496.0), false, Color(0.0, 0.0, 0.0, 0.72))
		ci.draw_set_transform(c2_pos, c2_rot, Vector2.ONE)
		var c2_r := Rect2(-134.0, -176.0, 268.0, 352.0)
		if polaroid_tex != null:
			ci.draw_texture_rect(polaroid_tex, Rect2(c2_r.position + Vector2(4.0, 8.0), c2_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
			ci.draw_texture_rect(polaroid_tex, c2_r, false, Color(1.0, 0.98, 0.95, 1.0))
		var art2_r := Rect2(-116.0, -156.0, 232.0, 248.0)
		ci.draw_rect(art2_r.grow(2.0), Color(0.32, 0.24, 0.16, 0.48), true)
		var tex2 := TarotRenderer.get_tex("res://assets/ui/boss_eclipse_card.png")
		if tex2 != null:
			TarotRenderer.draw_tex_aspect_fill(ci, tex2, art2_r, Color(0.95, 0.92, 0.88, 1.0), 0.28, 1.06)
		ci.draw_rect(art2_r, Color(0.22, 0.17, 0.12, 0.86), false, 1.8)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 132.0), "第二章 · 逆时星官", 232.0, 22, Color(0.11, 0.08, 0.05, 1.0), 15, 0.0)
		var c2_tag_a := 1.0 if (not arch_active) else clampf((arch_ms - 430.0) / 190.0, 0.25, 1.0)
		var clue_r := Rect2(-60.0, 32.0, 176.0, 54.0)
		var skip_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_skip_paper_btn.png")
		if skip_tex != null:
			ci.draw_texture_rect(skip_tex, Rect2(clue_r.position + Vector2(0.0, 4.0), clue_r.size), false, Color(0.0, 0.0, 0.0, 0.38 * c2_tag_a))
			ci.draw_texture_rect(skip_tex, clue_r, false, Color(0.96, 0.84, 0.50, 0.99 * c2_tag_a))
		elif rough_strip_tex != null:
			ci.draw_texture_rect(rough_strip_tex, clue_r, false, Color(0.96, 0.84, 0.50, 0.99 * c2_tag_a))
		TarotRenderer.draw_text_heavy_fit(ci, f_black, clue_r.get_center(), "线索 %d/3" % mini(3, maxi(1, unlocked_notes.size())), 126.0, 22, Color(0.10, 0.07, 0.04, c2_tag_a), 15, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# ── 悬疑标语 1（真实粗粝旧纸条）：「谁在操控 牌局？」 ────────────────
		var s1_pos := Vector2(514.0, 326.0)
		var s1_rot := 0.032
		ci.draw_set_transform(s1_pos, s1_rot, Vector2.ONE)
		var s1_r := Rect2(-162.0, -34.0, 324.0, 68.0)
		if rough_strip_tex != null:
			ci.draw_texture_rect(rough_strip_tex, Rect2(s1_r.position + Vector2(3.0, 6.0), s1_r.size), false, Color(0.0, 0.0, 0.0, 0.52))
			ci.draw_texture_rect(rough_strip_tex, s1_r, false, Color(1.0, 0.98, 0.94, 1.0))
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(-48.0, 1.0), "谁在操控", 184.0, 33, Color(0.08, 0.06, 0.04, 1.0), 22, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(88.0, 1.0), "牌局？", 132.0, 36, Color(0.56, 0.09, 0.11, 1.0), 24, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# ── 悬疑标语 2（真实粗粝旧纸条）：「失名者的记忆」 ───────────────────
		var s2_pos := Vector2(194.0, 686.0)
		var s2_rot := -0.048
		ci.draw_set_transform(s2_pos, s2_rot, Vector2.ONE)
		var s2_r := Rect2(-132.0, -31.0, 264.0, 62.0)
		if rough_strip_tex != null:
			ci.draw_texture_rect(rough_strip_tex, Rect2(s2_r.position + Vector2(3.0, 6.0), s2_r.size), false, Color(0.0, 0.0, 0.0, 0.52))
			ci.draw_texture_rect(rough_strip_tex, s2_r, false, Color(1.0, 0.98, 0.94, 1.0))
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 1.0), "失名者的记忆", 232.0, 31, Color(0.09, 0.07, 0.05, 1.0), 20, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# ── 主线入口卡片：灰烬桥（独立可点，与第一章维拉入口并存） ──────────
		if adventure_store != null:
			var br_sum := AshBridgeScript.resolve_entry_summary(adventure_store.data)
			var br_r := _chronicle_bridge_rect()
			var br_sc := _button_press_scale("chronicle_bridge")
			ci.draw_set_transform(br_r.get_center(), -0.028, Vector2(br_sc, br_sc))
			var br_loc := Rect2(-br_r.size * 0.5, br_r.size)
			if rough_strip_tex != null:
				ci.draw_texture_rect(rough_strip_tex, Rect2(br_loc.position + Vector2(3.0, 6.0), br_loc.size), false, Color(0.0, 0.0, 0.0, 0.52))
				ci.draw_texture_rect(rough_strip_tex, br_loc, false, Color(1.0, 0.94, 0.78, 1.0))
			else:
				TarotRenderer.draw_torn_paper_rect(ci, br_loc, Color(0.95, 0.87, 0.68, 0.98), Color(0.66, 0.48, 0.22, 0.90), 307, 3.0, Vector2(2.5, 5.0), 1.0, true)
			ci.draw_rect(br_loc.grow(-3.0), Color(0.86, 0.64, 0.24, 0.86), false, 2.0)
			TarotRenderer.draw_wax_seal(ci, Vector2(br_loc.end.x - 16.0, br_loc.position.y + 14.0), 18.0)
			TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(-4.0, -24.0), "主线 · 灰烬桥", br_loc.size.x - 26.0, 22, Color(0.16, 0.09, 0.04, 1.0), 15, 0.0)
			var br_acc := str(br_sum.get("accent", "gold"))
			var br_col := Color(0.56, 0.10, 0.12, 1.0) if br_acc == "crimson" else (Color(0.14, 0.42, 0.34, 1.0) if br_acc == "emerald" else Color(0.50, 0.30, 0.08, 1.0))
			TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(0.0, 8.0), str(br_sum.get("badge", "主线开启")), br_loc.size.x - 24.0, 17, br_col, 12, 0.0)
			TarotRenderer.draw_text_fit(ci, f_bold, Vector2(0.0, 32.0), "点击前往", br_loc.size.x - 28.0, 13, Color(0.30, 0.20, 0.10, 0.88), 11, 0.0)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# ── 章节拍立得 3（同款相纸冷灰旧化 + 实图铁链挂锁）：终章 · 第零真相 ───
		if glow_tex != null:
			ci.draw_texture_rect(glow_tex, Rect2(c3_pos.x - 226.0, c3_pos.y - 234.0, 452.0, 488.0), false, Color(0.0, 0.0, 0.0, 0.76))
		ci.draw_set_transform(c3_pos, c3_rot, Vector2.ONE)
		var c3_r := Rect2(-142.0, -172.0, 284.0, 344.0)
		if polaroid_tex != null:
			ci.draw_texture_rect(polaroid_tex, Rect2(c3_r.position + Vector2(4.0, 8.0), c3_r.size), false, Color(0.0, 0.0, 0.0, 0.50))
			ci.draw_texture_rect(polaroid_tex, c3_r, false, Color(0.56, 0.58, 0.60, 0.98))
		var art3_r := Rect2(-124.0, -154.0, 248.0, 244.0)
		ci.draw_rect(art3_r, Color(0.07, 0.07, 0.08, 1.0), true)
		var tex3 := TarotRenderer.get_tex("res://assets/ui/boss_wager_bg.png")
		if tex3 != null:
			TarotRenderer.draw_tex_aspect_fill(ci, tex3, art3_r, Color(0.34, 0.32, 0.30, 0.88), 0.35, 1.06)

		var chain_tex := TarotRenderer.get_tex("res://assets/ui/ui_iron_chains_padlock_overlay.png")
		if chain_tex != null:
			var chain_r := art3_r.grow(16.0)
			ci.draw_texture_rect(chain_tex, Rect2(chain_r.position + Vector2(2.0, 6.0), chain_r.size), false, Color(0.0, 0.0, 0.0, 0.54))
			ci.draw_texture_rect(chain_tex, chain_r, false, Color.WHITE)

		var c3_req_pos := c3_pos + Vector2(6.0, 68.0).rotated(c3_rot)
		ci.draw_set_transform(c3_req_pos, -0.035, Vector2.ONE)
		var s3_r := Rect2(-140.0, -30.0, 280.0, 60.0)
		if rough_strip_tex != null:
			ci.draw_texture_rect(rough_strip_tex, Rect2(s3_r.position + Vector2(3.0, 6.0), s3_r.size), false, Color(0.0, 0.0, 0.0, 0.54))
			ci.draw_texture_rect(rough_strip_tex, s3_r, false, Color(0.98, 0.96, 0.91, 1.0))
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(-74.0, 1.0), "需通关", 98.0, 27, Color(0.09, 0.07, 0.05, 1.0), 18, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(24.0, 1.0), "灾厄 III", 118.0, 31, Color(0.56, 0.09, 0.11, 1.0), 20, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(102.0, 1.0), "阶", 46.0, 27, Color(0.09, 0.07, 0.05, 1.0), 18, 0.0)
		ci.draw_set_transform(c3_pos, c3_rot, Vector2.ONE)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 132.0), "终章 · 第零真相", 240.0, 22, Color(0.08, 0.06, 0.05, 1.0), 15, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		# ── 庄家手记 · 残卷录（4 份浮雕横条，复用 ui_wager_bar 贴图）───────────
		var tex_bar_gold := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_golden_selected.png")
		var tex_bar_norm := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_normal.png")
		var boss_keys: Array = CardData.BOSS_INTRO_STORY.keys()
		boss_keys.sort()
		var note_romans: Array[String] = ["I", "II", "III", "IV"]
		for i in range(boss_keys.size()):
			var boss_wave := int(boss_keys[i])
			var story: Dictionary = CardData.BOSS_INTRO_STORY[boss_keys[i]]
			var y := 294.0 + float(i) * 194.0
			var row := Rect2(40.0, y, VIEW_W - 80.0, 174.0)
			var note_id := str(story.get("note", ""))
			var unlocked := unlocked_notes.has(note_id)
			var r_badge: String = note_romans[mini(i, note_romans.size() - 1)]
			var left_cx := row.position.x + row.size.x * 0.195
			var right_cx := row.position.x + row.size.x * 0.625
			var right_w := row.size.x * 0.56
			if unlocked:
				if tex_bar_gold != null:
					ci.draw_texture_rect(tex_bar_gold, Rect2(row.position + Vector2(0.0, 5.0), row.size), false, Color(0.0, 0.0, 0.0, 0.48))
					ci.draw_texture_rect(tex_bar_gold, row, false, Color(1.02, 0.99, 0.94, 1.0))
				else:
					TarotRenderer.draw_torn_paper_rect(ci, row, Color(0.90, 0.84, 0.72, 0.98), Color(0.46, 0.35, 0.20, 0.85), 501 + i * 17, 2.8, Vector2(2.0, 5.0), 1.0, true)
				TarotRenderer.draw_wax_seal(ci, Vector2(left_cx, row.get_center().y), 30.0)
				TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(left_cx, row.get_center().y), r_badge, 48.0, 22, Color(0.99, 0.92, 0.80, 1.0), 16, 0.0)
				TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(right_cx, row.position.y + 56.0), "第 %d 波 · %s" % [boss_wave, str(story.get("boss", "守关妖王"))], right_w, 19, Color(0.11, 0.08, 0.05, 1.0), 14, 0.0)
				ci.draw_line(Vector2(right_cx - right_w * 0.44, row.position.y + 73.0), Vector2(right_cx + right_w * 0.44, row.position.y + 73.0), Color(0.46, 0.34, 0.18, 0.56), 1.2)
				var note_txt := "%s  %s" % [note_id, str(story.get("quote", ""))]
				var n_lines := TarotRenderer.wrap_cn_text(f_bold, note_txt, 13, right_w - 14.0)
				var max_nl := mini(n_lines.size(), 3)
				var ny0 := row.position.y + 92.0
				for ni in range(max_nl):
					TarotRenderer.draw_text_fit(ci, f_bold, Vector2(right_cx, ny0 + float(ni) * 19.5), n_lines[ni], right_w - 14.0, 13, Color(0.22, 0.16, 0.11, 0.96), 11, 0.0)
			else:
				if tex_bar_norm != null:
					ci.draw_texture_rect(tex_bar_norm, Rect2(row.position + Vector2(0.0, 4.0), row.size), false, Color(0.0, 0.0, 0.0, 0.46))
					ci.draw_texture_rect(tex_bar_norm, row, false, Color(0.42, 0.40, 0.38, 0.94))
				else:
					TarotRenderer.draw_ornate_panel(ci, row, Color(0.12, 0.12, 0.13, 0.95), Color(0.07, 0.07, 0.08, 0.96), Color(0.44, 0.35, 0.21, 0.65), false)
				var lk := Vector2(left_cx, row.get_center().y + 4.0)
				ci.draw_arc(lk + Vector2(0.0, -10.0), 11.0, PI, TAU, 16, Color(0.68, 0.56, 0.34, 0.88), 3.4, true)
				TarotRenderer.draw_ornate_panel(ci, Rect2(lk.x - 14.0, lk.y - 10.0, 28.0, 24.0), Color(0.58, 0.46, 0.26, 0.94), Color(0.32, 0.24, 0.12, 0.96), Color(0.18, 0.13, 0.07, 0.9), false)
				ci.draw_circle(lk + Vector2(0.0, 1.0), 3.2, Color(0.09, 0.07, 0.05, 1.0))
				TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(right_cx, row.position.y + 66.0), "残卷封印 · 第 %d 波妖王" % boss_wave, right_w, 19, Color(0.92, 0.80, 0.52, 0.96), 13, 0.0)
				TarotRenderer.draw_text_fit(ci, f_bold, Vector2(right_cx, row.position.y + 108.0), "击败第 %d 波守关妖王即可撕开绯红火漆" % boss_wave, right_w, 14, Color(0.20, 0.16, 0.12, 0.90), 11, 0.0)

	if grimoire_fx != null:
		grimoire_fx.draw_page_flip_fx(ci, CHRONICLE_BOOK_RECT)

	# 底部五槽实体贴图导航栏（高亮第 5 槽「残章」，真机贴底边）
	TarotRenderer.draw_hub_nav_bar(ci, font, 4, VIEW_W, _hub_nav_bottom_y(), global_time, [], _screen_rect.end.y)

func _draw_menu_overlay() -> void:
	UI.chamber(self, 0.38)
	UI.corners(self)
	# 20 系统菜单：_process 在 BATTLE 中仍推进 _update_battle，严禁虚标「战局暂停」，保留风险提示
	var in_battle := (phase == Phase.BATTLE)
	UI.label(self, Vector2(360, 90), "SYSTEM MENU · 系统菜单" if phase != Phase.WORLD_HUB else "SILENT VAULT · 密室", 480, 26, UI.GOLD)
	if in_battle:
		UI.label(self, Vector2(360, 113), "战斗仍在推进 · 请谨慎操作", 320, 15, Color("eba596"))
	UI.rule(self, Vector2(360, 126 if in_battle else 121), 368)
	UI.art(self, UI.MODAL, MENU_RECT)
	UI.seal(self, Vector2(360, 178), 101)
	UI.art(self, UI.PAPER, Rect2(122, 240, 476, 135))
	UI.label(self, Vector2(360, 295), "缄默典籍 · 系统菜单", 409, 42, UI.INK, 900)
	UI.label(self, Vector2(360, 333), "SILENCE CODEX · SYSTEM MENU", 350, 16, UI.INK)
	var mute := sfx != null and sfx.is_muted()
	var haptic := sfx == null or sfx.is_haptics_enabled()
	# 三枚开关原槽 100 ms 翻转动画
	var toggle_specs := [
		["mute", BTN_MENU_MUTE, "音效 · " + ("关" if mute else "开"), "menu_mute"],
		["haptic", BTN_MENU_HAPTIC, "触觉 · " + ("开" if haptic else "关"), "menu_haptic"],
		["speed", BTN_MENU_SPEED, "倍速 · " + ("2×" if battle_speed > 1.5 else "1×"), "menu_speed"],
	]
	for ts: Array in toggle_specs:
		var t_key := str(ts[0])
		var t_r: Rect2 = ts[1]
		var flip_sx := 1.0
		if _menu_toggle_fx.has(t_key):
			flip_sx = maxf(0.18, absf(cos(float(_menu_toggle_fx[t_key]) * PI)))
		var bsc := _button_press_scale(str(ts[3]))
		draw_set_transform(t_r.get_center(), 0.0, Vector2(bsc * flip_sx, bsc))
		UI.brass(self, Rect2(-t_r.size * 0.5, t_r.size), str(ts[2]), 22)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	UI.rule(self, Vector2(360, 482), 455)
	UI.label(self, Vector2(360, 515), "原典融合配方", 300, 29, UI.GOLD)
	UI.label(self, Vector2(360, 544), "点击配方查阅守卫档案 · 不消耗卡牌", 390, 15, UI.GOLD)
	# 配方行以 CardData.FUSIONS 为准，接入 0–560 ms 查阅墨线 / 汇聚光点 / 返回金角
	for i in range(CardData.FUSIONS.size()):
		var pair := CardData.FUSIONS[i]
		var a: Dictionary = CardData.CARDS[pair.a]
		var b: Dictionary = CardData.CARDS[pair.b]
		var result: Dictionary = CardData.CARDS[pair.result]
		var y := 594 + i * 73
		var row := Rect2(119, y - 35, 482, 70)
		UI.wager(self, row)
		var is_rec_act := _recipe_inspect_active and _recipe_inspect_from_menu and _recipe_inspect_row == i
		var is_rec_ret := _recipe_return_row == i and _recipe_return_t > 0.0
		if is_rec_act:
			var ru := clampf(_recipe_inspect_t / 0.20, 0.0, 1.0)
			draw_line(Vector2(142.0, y + 14.0), Vector2(256.0, y + 14.0), Color(CardData.COL_GOLD_BRIGHT, 0.90), 2.0, true)
			if ru >= 0.45:
				var gl_x := lerpf(260.0, 386.0, clampf((ru - 0.45) / 0.55, 0.0, 1.0))
				draw_circle(Vector2(gl_x, y), 6.0, CardData.COL_GOLD_BRIGHT)
		elif is_rec_ret:
			var ra := clampf(_recipe_return_t / 0.22, 0.0, 1.0)
			draw_rect(row.grow(-2.0), Color(CardData.COL_GOLD_BRIGHT, ra * 0.72), false, 2.0)
		UI.label(self, Vector2(199, y), "%s × %s" % [a.name, b.name], 112, 21)
		UI.label(self, Vector2(386, y), result.name, 188, 24, UI.IVORY)
		UI.art(self, UI.MEDAL, Rect2(500, y - 35, 70, 70))
		UI.label(self, Vector2(535, y), "×%.1f" % (float(result.dmg) / maxf(1, float(a.dmg + b.dmg))), 48, 19, UI.GOLD)
	var save_sc := _button_press_scale("menu_save_home")
	draw_set_transform(BTN_MENU_SAVE_HOME.get_center(), 0.0, Vector2(save_sc, save_sc))
	var save_lbl := "返回钟楼" if phase == Phase.WORLD_HUB else ("保存并返回残章" if _is_adventure_battle() else "保存并返回钟楼")
	UI.brass(self, Rect2(-BTN_MENU_SAVE_HOME.size * 0.5, BTN_MENU_SAVE_HOME.size), save_lbl, 22, Color.WHITE, 0.65)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var rst_sc := _button_press_scale("menu_restart")
	draw_set_transform(BTN_MENU_RESTART.get_center(), 0.0, Vector2(rst_sc, rst_sc))
	var rst_local := Rect2(-BTN_MENU_RESTART.size * 0.5, BTN_MENU_RESTART.size)
	var rst_lbl := ("确认重开灰烬桥？" if _is_ash_bridge_battle() else ("确认重开门廊？" if _is_vera_gate_battle() else "确认放弃当前牌局？")) if confirm_new_game else ("重开灰烬桥" if _is_ash_bridge_battle() else ("重开旧约门廊" if _is_vera_gate_battle() else "重新开局"))
	UI.brass(self, rst_local, rst_lbl, 22, Color(1.0, 0.62, 0.58) if confirm_new_game else Color(0.78, 0.88, 1.0), 0.65)
	if confirm_new_game:
		draw_rect(rst_local.grow(-2.0), Color(TarotRenderer.DS_WAX_BRIGHT, 0.92 if _menu_restart_flash_t > 0.0 else 0.72), false, 2.4)
		# 左上暗红角标
		draw_colored_polygon(PackedVector2Array([rst_local.position, rst_local.position + Vector2(18.0, 0.0), rst_local.position + Vector2(0.0, 18.0)]), TarotRenderer.DS_WAX_BRIGHT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var cls_sc := _button_press_scale("menu_close")
	draw_set_transform(BTN_MENU_CLOSE.get_center(), 0.0, Vector2(cls_sc, cls_sc))
	UI.primary(self, Rect2(-BTN_MENU_CLOSE.size * 0.5, BTN_MENU_CLOSE.size), "返回大厅" if phase == Phase.WORLD_HUB else "继续对局", 42)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	UI.rule(self, Vector2(360, 1214), 296)

func _battle_header_y() -> float:
	return clampf(_hub_top_y(), -44.0, 0.0)

func _draw_battle_header() -> void:
	# 1:1 哥特教堂石雕浮雕顶部 HUD（双石像鬼尖拱 + 圣心 + 紫金灵晶 + 5 槽石雕法器匣）
	var top_off := _battle_header_y()
	TarotRenderer.draw_vertical_fade(self, Rect2(_screen_rect.position, Vector2(_screen_rect.size.x, top_off - _screen_rect.position.y)),
			Color(TarotRenderer.DS_OBSIDIAN, 0.03), Color(TarotRenderer.DS_OBSIDIAN, 0.48))
	TarotRenderer.draw_vertical_fade(self, Rect2(_screen_rect.position.x, top_off, _screen_rect.size.x, 130),
			Color(TarotRenderer.DS_OBSIDIAN, 0.48), Color(TarotRenderer.DS_OBSIDIAN, 0.0))
	var hud_tex := TarotRenderer.get_tex("res://assets/ui/hud_battle_top_frame.png")
	if hud_tex != null:
		draw_texture_rect(hud_tex, Rect2(0.0, top_off, VIEW_W, TOP_HUD_H), false, Color(1.0, 1.0, 1.0, 1.0))
	else:
		# 缺失贴图时的兜底矢量框架
		draw_rect(Rect2(0.0, top_off, VIEW_W, 92.0), Color(TarotRenderer.DS_OBSIDIAN, 0.94), true)
		draw_line(Vector2(0.0, 68.0 + top_off), Vector2(VIEW_W, 68.0 + top_off), TarotRenderer.DS_GILDED, 1.4)

	# 中央双石像鬼尖拱空白牌匾文字（0px 对齐石雕内窗）
	var wave_cn := "灰烬桥 · %d/2" % wave if _is_ash_bridge_battle() else ("旧约门廊 · %d/2" % wave if _is_vera_gate_battle() else "第 %d/%d 波" % [wave, MAX_WAVES])
	var phase_cn := "备战" if phase == Phase.PREP else "交战"
	var wave_en := "ASH BRIDGE %02d/02 · %s" % [wave, phase_cn] if _is_ash_bridge_battle() else ("VERA GATE %02d/02 · %s" % [wave, phase_cn] if _is_vera_gate_battle() else "WAVE %02d/%02d · %s" % [wave, MAX_WAVES, phase_cn])
	TarotRenderer.draw_text_heavy_fit(self, TarotRenderer.font_display_bold(), Vector2(360.0, 74.0 + top_off), wave_cn, 152.0, 22, TarotRenderer.DS_INK_LIGHT, 14, 0.0)
	TarotRenderer.draw_text_fit(self, TarotRenderer.font_latin_caps(), Vector2(360.0, 99.0 + top_off), wave_en, 152.0, 10, TarotRenderer.DS_GILDED_TEXT, 8, 0.35)
	if _is_adventure_battle():
		var hint_w := 436.0 if _is_ash_bridge_battle() else 312.0
		var hint_r := Rect2(360.0 - hint_w * 0.5, 126.0 + top_off, hint_w, 28.0)
		TarotRenderer.draw_sleek_pill(self, hint_r, Color(0.08, 0.07, 0.06, 0.88), Color(CardData.COL_GOLD_FX, 0.72), 1.0)
		TarotRenderer.draw_text_fit(self, font, hint_r.get_center(), wave_preview_text, hint_w - 22.0, 14, CardData.COL_GOLD_BRIGHT, 11, 0.0)
		if _is_vera_gate_battle() and phase == Phase.PREP and _vera_proofread_btn_visible():
			var pr_r := _battle_tool_rect(BTN_VERA_PROOFREAD)
			var pr_info := _vera_proofread_status()
			var pr_ok := bool(pr_info.get("ok", false))
			var pr_lbl := "校勘 · 查看顶牌" if pr_ok else ("校勘 · " + str(pr_info.get("reason", "不可用")))
			TarotRenderer.draw_ornate_button(self, pr_r, font, pr_lbl, 14, "gold" if pr_ok else "slate", pr_ok, 0.35 if pr_ok else 0.0)

func _relic_spent(rid: String) -> bool:
	return (rid == "hourglass" and hourglass_used_this_wave) or (rid == "bell" and bell_used)

func _draw_relic_bar() -> void:
	# 直接在 hud_battle_top_frame.png 自带的 5 个雕花石槽内镶嵌法器图标
	for i in range(MAX_RELICS):
		if i >= relics.size():
			continue
		var sr := _relic_hit_rect(i)
		var rc := sr.get_center()
		var active := (i == hover_relic_idx)
		var pulse := _relic_slot_pulse(i)
		var rid := relics[i]
		var data: Dictionary = CardData.RELICS[rid]
		var spent := _relic_spent(rid)
		if active or pulse > 0.01:
			_soft_pool(rc, Vector2.ONE * 54.0, Color(TarotRenderer.DS_GILDED_TEXT, 0.32 if active else 0.56 * pulse))
			draw_rect(sr.grow(1.0), TarotRenderer.DS_GILDED_TEXT, false, 1.4)
		TarotRenderer.draw_relic_icon(self, rc, 15.0 * (1.0 + 0.22 * pulse), data["symbol"], true, true)
		if spent and pulse <= 0.01:
			draw_rect(sr.grow(-1.0), Color(TarotRenderer.DS_OBSIDIAN, 0.62), true)
			draw_line(rc + Vector2(-9, 9), rc + Vector2(9, -9), TarotRenderer.DS_MUTED, 1.8, true)
	_draw_relic_resonance_links()

func _relic_slot_pulse(index: int) -> float:
	var best := 0.0
	for fx: Dictionary in relic_trigger_fx:
		if relics.find(str(fx.get("id", ""))) != index:
			continue
		var max_t := maxf(0.01, float(fx.get("max_t", 0.35)))
		var age := 1.0 - clampf(float(fx.get("t", 0.0)) / max_t, 0.0, 1.0)
		best = maxf(best, sin(age * PI))
	return best

func _draw_relic_resonance_links() -> void:
	for fx: Dictionary in relic_trigger_fx:
		var rid := str(fx.get("id", ""))
		var slot := relics.find(rid)
		if slot < 0:
			continue
		var max_t := maxf(0.01, float(fx.get("max_t", 0.35)))
		var remain := clampf(float(fx.get("t", 0.0)) / max_t, 0.0, 1.0)
		var start := _relic_slot_center(slot)
		var target: Vector2 = fx.get("target", GRID_RECT.get_center())
		var control := start.lerp(target, 0.5) + Vector2(0.0, -38.0)
		var p0 := start.lerp(control, 0.0).lerp(control.lerp(target, 0.0), 0.0)
		var p1 := start.lerp(control, 0.18).lerp(control.lerp(target, 0.18), 0.18)
		var fade := 0.78 * remain * remain
		draw_line(p0, p1, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fade * 0.88), 4.0)
		for seg in range(1, 6):
			var u0 := float(seg) / 6.0
			var u1 := float(seg + 1) / 6.0
			var a := start.lerp(control, u0).lerp(control.lerp(target, u0), u0)
			var b := start.lerp(control, u1).lerp(control.lerp(target, u1), u1)
			draw_line(a, b, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, fade * (1.0 - u0 * 0.45)), 2.0)

func _draw_audio_icon(rect: Rect2, alpha: float = 1.0) -> void:
	TarotRenderer.draw_tool_icon(self, rect, "muted" if sfx != null and sfx.is_muted() else "sound", false, alpha)

func _draw_round_tool_btn(rect: Rect2, kind: String, active: bool = false, alpha: float = 1.0) -> void:
	# 立体暗青灰石雕浮雕圆环按钮（1:1 复刻设计稿左下齿轮与右下双圆钮材质）
	var c := rect.get_center()
	var r := minf(rect.size.x, rect.size.y) * 0.5
	draw_circle(c + Vector2(0.0, 3.0), r + 1.5, Color(0.0, 0.0, 0.0, 0.68 * alpha), true, -1, true)
	draw_circle(c, r, Color(0.18, 0.19, 0.21, 0.96 * alpha), true, -1, true)
	draw_circle(c, r - 2.5, Color(0.10, 0.105, 0.125, 0.98 * alpha), true, -1, true)
	draw_circle(c + Vector2(0.0, 0.8), r - 5.0, Color(0.06, 0.065, 0.08, 0.98 * alpha), true, -1, true)
	# 外石雕斜边高光（左上冷银→右下暗铜）
	draw_arc(c, r - 1.0, PI * 0.92, PI * 2.08, 24, Color(0.62, 0.60, 0.54, (0.85 if active else 0.58) * alpha), 1.6, true)
	draw_arc(c, r - 1.0, PI * 0.08, PI * 0.92, 24, Color(0.06, 0.06, 0.07, 0.78 * alpha), 1.8, true)
	if active:
		draw_arc(c, r - 3.0, 0.0, TAU, 24, Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.78 * alpha), 1.2, true)
	TarotRenderer.draw_tool_icon(self, rect.grow(-6.0), kind, active, alpha)

func _draw_status_strip() -> void:
	var top_off := _battle_header_y()
	var hud_bold_f := TarotRenderer.font_display_bold()

	# 1. 左上八芒星金属圆框内嵌入清晰圆形肖像（优先招牌守卫半身特写，醒目且零紫窗杂色）
	var p_center := Vector2(47.5, 118.0 + top_off)
	var p_r := 25.5
	var p_tex := TarotRenderer.unit_texture("wolf", 2)
	if p_tex == null:
		p_tex = TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if p_tex != null:
		draw_circle(p_center, p_r + 1.0, Color(0.04, 0.04, 0.06, 1.0), true, -1, true)
		var seg := 28
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		for k in range(seg):
			var ang := float(k) * TAU / float(seg)
			pts.append(p_center + Vector2(cos(ang), sin(ang)) * p_r)
			uvs.append(Vector2(0.50 + cos(ang) * 0.24, 0.26 + sin(ang) * 0.19))
			cols.append(Color(1.04, 1.02, 1.0, 1.0))
		draw_polygon(pts, cols, uvs, p_tex)
		draw_arc(p_center, p_r, 0.0, TAU, seg, Color(0.08, 0.07, 0.06, 0.80), 1.6, true)

	# 2. 左上「道心」尖矛状猩红熔岩血条（饱满填满石雕左凹槽 Rect2(75, 42, 166, 15)）
	var cur_max_hp := _current_max_hp()
	var hp_r := Rect2(75.0, 42.0 + top_off, 166.0, 15.0)
	if hp <= cur_max_hp * 0.35:
		_soft_pool(hp_r.get_center(), Vector2(180, 48), Color(TarotRenderer.DS_WAX_BRIGHT, 0.28 + 0.10 * sin(global_time * 4.0)))
	draw_string_outline(hud_bold_f, Vector2(88.0, 32.0 + top_off), "道心 %d/%d" % [hp, cur_max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0.02, 0.015, 0.015, 0.95))
	draw_string(hud_bold_f, Vector2(88.0, 32.0 + top_off), "道心 %d/%d" % [hp, cur_max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, TarotRenderer.DS_INK_LIGHT)
	var hp_ratio := clampf(float(hp) / maxf(1.0, float(cur_max_hp)), 0.0, 1.0)
	var tr_ratio := clampf(hp_display / maxf(1.0, float(cur_max_hp)), hp_ratio, 1.0)
	if tr_ratio > hp_ratio + 0.004:
		var tw := hp_r.size.x * tr_ratio
		draw_rect(Rect2(hp_r.position.x, hp_r.position.y + 1.0, tw, hp_r.size.y - 2.0), Color(1.0, 0.86, 0.48, 0.88), true)
	if hp_ratio > 0.01:
		var hfw := hp_r.size.x * hp_ratio
		var tip := minf(6.0, hfw * 0.35)
		var fill_pts := PackedVector2Array([
			Vector2(hp_r.position.x, hp_r.position.y + 2.0),
			Vector2(hp_r.position.x + hfw - tip, hp_r.position.y + 2.0),
			Vector2(hp_r.position.x + hfw, hp_r.get_center().y),
			Vector2(hp_r.position.x + hfw - tip, hp_r.end.y - 2.0),
			Vector2(hp_r.position.x, hp_r.end.y - 2.0),
		])
		draw_polygon(
			fill_pts,
			PackedColorArray([Color(0.95, 0.36, 0.24, 1.0), Color(0.98, 0.44, 0.28, 1.0), Color(0.86, 0.16, 0.12, 1.0), Color(0.48, 0.06, 0.06, 1.0), Color(0.36, 0.05, 0.05, 1.0)])
		)
		# 顶部熔岩玻璃光泽丝线 + 末端亮白火花
		draw_line(Vector2(hp_r.position.x + 2.0, hp_r.position.y + 3.6), Vector2(hp_r.position.x + hfw - tip, hp_r.position.y + 3.6), Color(1.0, 0.88, 0.72, 0.65), 1.4)
		draw_circle(Vector2(hp_r.position.x + hfw - 2.0, hp_r.get_center().y), 3.0, Color(1.0, 0.90, 0.66, 0.60))

	# 3. 右上「灵气」尖矛状紫金魔力槽（精准填入石雕右凹槽 Rect2(478, 43, 156, 14)）
	var mana_cap := maxi(10, mana)
	var mana_txt := "灵气 %d/%d" % [mana, maxi(10, max_mana_per_wave)]
	var mtw := hud_bold_f.get_string_size(mana_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_string_outline(hud_bold_f, Vector2(630.0 - mtw, 32.0 + top_off), mana_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0.02, 0.015, 0.02, 0.95))
	draw_string(hud_bold_f, Vector2(630.0 - mtw, 32.0 + top_off), mana_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, TarotRenderer.DS_INK_LIGHT)
	var mana_r := Rect2(476.0, 42.0 + top_off, 162.0, 15.0)
	var mr_fill := clampf(float(mana) / float(mana_cap), 0.0, 1.0)
	if mr_fill > 0.01:
		var fw := mana_r.size.x * mr_fill
		var fx0 := mana_r.end.x - fw
		var tip := minf(6.0, fw * 0.35)
		var m_pts := PackedVector2Array([
			Vector2(fx0 + tip, mana_r.position.y + 2.0),
			Vector2(mana_r.end.x, mana_r.position.y + 2.0),
			Vector2(mana_r.end.x, mana_r.end.y - 2.0),
			Vector2(fx0 + tip, mana_r.end.y - 2.0),
			Vector2(fx0, mana_r.get_center().y),
		])
		draw_polygon(
			m_pts,
			PackedColorArray([Color(0.56, 0.36, 0.94, 1.0), Color(0.76, 0.56, 1.0, 1.0), Color(0.42, 0.22, 0.72, 1.0), Color(0.28, 0.14, 0.52, 1.0), Color(0.46, 0.28, 0.86, 1.0)])
		)
		draw_line(Vector2(fx0 + tip, mana_r.position.y + 3.6), Vector2(mana_r.end.x - 2.0, mana_r.position.y + 3.6), Color(0.95, 0.86, 1.0, 0.72), 1.4)
		_soft_pool(Vector2(mana_r.end.x + 8.0, mana_r.get_center().y), Vector2(46, 36), Color(0.78, 0.58, 1.0, 0.24))
	if _mana_icon_flash_t > 0.01:
		_soft_pool(Vector2(mana_r.end.x + 2.0, mana_r.get_center().y), Vector2(78.0, 52.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.45 * _mana_icon_flash_t))

	# 4. 八芒星框旁紧凑星屑微标 + 3 颗立体石雕圆钮（带统一按压缩放反馈）
	var dust_mini := Rect2(90.0, 106.0 + top_off, 72.0, 24.0)
	TarotRenderer.draw_sleek_pill(self, dust_mini, Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.62), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.36), 0.92)
	TarotRenderer.draw_icon_star(self, Vector2(dust_mini.position.x + 14.0, dust_mini.get_center().y), 5.0, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_fit(self, hud_bold_f, Vector2(dust_mini.get_center().x + 8.0, dust_mini.get_center().y), str(stardust), 40.0, 13, TarotRenderer.DS_INK_LIGHT, 10, 0.4)

	var tool_items := [
		["reset", _battle_tool_rect(BTN_RESET), "gear", false],
		["codex", _battle_tool_rect(BTN_CODEX), "book", codex_open],
		["mute", _battle_tool_rect(BTN_MUTE), "muted" if sfx != null and sfx.is_muted() else "sound", false],
	]
	for t_it: Array in tool_items:
		var t_rect: Rect2 = (t_it[1] as Rect2).grow(-12.0)
		var t_sc := _button_press_scale(str(t_it[0]))
		if t_sc < 0.999:
			var tc := t_rect.get_center()
			draw_set_transform(tc, 0.0, Vector2(t_sc, t_sc))
			_draw_round_tool_btn(Rect2(-t_rect.size * 0.5, t_rect.size), str(t_it[2]), bool(t_it[3]), 0.88)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_draw_round_tool_btn(t_rect, str(t_it[2]), bool(t_it[3]), 0.88)

func _boss_title() -> String:
	return str(CardData.BOSS_INTRO_STORY.get(wave, {}).get("boss", "守关妖王"))

# 路线从石板的外缘绕行，留出内坛的触控区。入口暗牌始终画在通道上层。
func _draw_shortcut() -> void:
	var route := Eclipse.shortcut(wave)
	if route.is_empty():
		return
	var open := true
	if phase == Phase.BATTLE:
		open = false
		var found := false
		for group in [spawn_queue, enemies]:
			for actor: Dictionary in group:
				if (not actor.has("shortcut_entry") and not actor.has("boss_arrival")) or actor.get("dead", false) or actor.get("shortcut_used", false):
					continue
				found = true
				open = not actor.get("shortcut_sealed", false)
				break
			if found:
				break
		if not found:
			return
	var a := _cell_center(U_ROAD_CELLS[int(route.entry)])
	var b := _cell_center(U_ROAD_CELLS[int(route.exit)])
	var t := 0.0 if reduced_motion else global_time
	var color := Eclipse.PORTAL_COLOR if open else CardData.COL_GOLD_FX
	var control_a := a + Vector2(-4, 75)
	var control_b := b + Vector2(4, 75)
	if int(route.entry) == 1:
		control_a = a + Vector2(-120, 35)
		control_b = b + Vector2(-63, -45)
	elif int(route.exit) == 10:
		control_a = a + Vector2(138, 104)
		control_b = b + Vector2(80, 204)
	if open:
		var path := PackedVector2Array()
		for k in range(33):
			path.append(a.bezier_interpolate(control_a, control_b, b, float(k) / 32.0))
		draw_polyline(path, Color("09191bde"), 7.0, true)
		draw_polyline(path, Color(color, 0.62), 1.6, true)
		for k in range(6):
			var u := fposmod(0.06 + k / 6.0 + t * 0.18, 1.0)
			var p := a.bezier_interpolate(control_a, control_b, b, u)
			var dir := a.bezier_derivative(control_a, control_b, b, u).normalized()
			var side := dir.orthogonal() * 4
			draw_polyline(PackedVector2Array([p - dir * 5 + side, p + dir * 4, p - dir * 5 - side]), color, 2.5, true)
	for origin: Vector2 in [a, b]:
		if not open and origin == b:
			continue
		draw_set_transform(origin, 0, Vector2(1, 0.73))
		draw_circle(Vector2.ZERO, 39, Color("0a1118bf"))
		draw_circle(Vector2.ZERO, 34, Color(color, 0.12 + 0.04 * cos(4 * t)))
		for k in range(4):
			var angle := k * PI * 0.5 + t * 0.45
			draw_arc(Vector2.ZERO, 36, angle + 0.1, angle + 1.46, 16, color, 2.0, true)
			TarotRenderer.draw_diamond(self, Vector2.from_angle(angle) * 36, 4.5, CardData.COL_GOLD_BRIGHT)
		draw_arc(Vector2.ZERO, 29, 0, TAU, 40, Color(color, 0.7), 1.0, true)
		draw_set_transform(Vector2.ZERO)
		if not grid_traps.has(_pos_to_cell(origin)):
			TarotRenderer.draw_text_outlined(self, font, origin, ("入" if origin == a else "出") if open else "封", 21, color, Color.BLACK, 2)
	if phase == Phase.PREP and prep_tactical_mode == "":
		var hint := "%s · %d 只走捷径    入口埋暗牌，亮金环时点燃封路" % [route.name, route.quota]
		if wave in CardData.BOSS_WAVES:
			hint = "%s · 首领从出口现身    入口暗牌亮金环时点燃封路" % route.name
		var box := Rect2(94, 315, 532, 30)
		TarotRenderer.draw_sleek_pill(self, box, Color("0a191a"), color, 0.97)
		TarotRenderer.draw_text_fit(self, font, box.get_center(), hint, 508, 17, color, 14, 0.4)

func _draw_info_banner() -> void:
	var boss := _find_active_boss()
	if boss.is_empty() and phase == Phase.BATTLE and vfx != null:
		for shot: Dictionary in vfx.projectiles:
			if shot.terminal and shot.target.get("kind") in ["boss", "boss_final"]:
				boss = shot.target
				break
	var pending := vfx.pending_visual(boss) if not boss.is_empty() and vfx != null else {}
	if not boss.has("armor_left"):
		_draw_lantern_hud_strip(not boss.is_empty())
	_draw_prep_tactical_controls()
	if battle_context == "classic" and not codex_open and not menu_open and inspect_card_id == "":
		var preparing := phase == Phase.PREP and wave_preview_is_boss
		if preparing or boss.has("armor_left"):
			var layers := int(pending.get("armor_left", boss.get("armor_left", BOSS_ARMOR_LAYERS)))
			var armor_box := Rect2(266.0, 251.0, 188.0, 58.0) if preparing else Rect2(138.0, 218.0 + _battle_header_y(), 444.0, 51.0)
			var rim := CardData.COL_GOLD_BRIGHT if layers > 0 else Color("90e1bb")
			var title := "首领护甲 ×%d" % layers if layers > 0 else "首领已破甲"
			var tip := "二星破一层 · 金环全破" if preparing else "二星及以上普攻或暗牌破一层 · 金环时点暗牌全破"
			var charging: bool = pending.get("cast_state", boss.get("cast_state", "")) == "charging"
			if preparing:
				title = "%s · 甲×%d" % [Eclipse.cast_config(wave).get("name", "首领"), layers]
				tip = "二星破甲 · 金环打断"
			elif charging:
				var seconds := float(pending.get("cast_left", boss.cast_left))
				title = "%s  %.1fs  ·  %s  ·  甲×%d" % [boss.cast_name, seconds, Eclipse.cast_effect(wave), layers]
				tip = "二星普攻破甲 · 金环时点暗牌打断"
			elif layers == 0:
				tip = "全力攻击！"
			if not preparing and _is_lantern_active():
				var status := "守灯 %d/%d · 失守 %d" % [lantern_state.intercepted, lantern_state.total, lantern_state.breached]
				tip = status + ("    金环时点暗牌打断" if charging else ("    二星或暗牌破甲" if layers > 0 else "    全力攻击"))
			TarotRenderer.draw_sleek_pill(self, armor_box, Color("201916"), rim, 0.94)
			if charging:
				var bar := Rect2(armor_box.position + Vector2(22, 48), Vector2(armor_box.size.x - 44, 4))
				draw_rect(bar, Color("1d1210"))
				bar.size.x *= clampf(float(pending.get("cast_left", boss.cast_left)) / float(boss.cast_total), 0, 1)
				draw_rect(bar, CardData.COL_WAX_LIGHT)
			TarotRenderer.draw_text_fit(self, font, armor_box.get_center() - Vector2(0, 10), title, armor_box.size.x - 12, 19, rim, 15, 0.5)
			TarotRenderer.draw_text_fit(self, font, armor_box.get_center() + Vector2(0, 11), tip, armor_box.size.x - 12, 15, CardData.COL_IVORY_LIGHT, 12, 0.3)
	if not boss.is_empty():
		var b_max := maxf(1.0, float(boss["max_hp"]))
		var b_trail := float(boss.get("hp_trail", boss["hp"])) / b_max
		TarotRenderer.draw_ornate_hp_bar(self, font, _battle_tool_rect(BOSS_BAR), ceili(pending.get("hp", boss.hp)), int(boss["max_hp"]), _boss_title(), b_trail, global_time)
		return
	if vfx != null and (not vfx.ult_cutins.is_empty() or not vfx.banners.is_empty()):
		return
	var tut := _get_tutorial_guide_info()
	if not tut.is_empty():
		TarotRenderer.draw_smoke_whisper(self, font, Vector2(248, 192 + _battle_header_y()), str(tut["tip"]), 18, 0.96, 286.0)
		TarotRenderer.draw_ornate_button(self, _battle_tool_rect(BTN_TUT_SKIP), font, "跳过指引", 14, "slate", true)
	elif toast_timer > 0.0 and toast_text != "" and not is_dragging:
		var ty_toast := (176.0 if _is_adventure_battle() else 172.0) + _battle_header_y()
		TarotRenderer.draw_smoke_whisper(self, font, Vector2(326, ty_toast), toast_text, 16, smoothstep(0.0, 0.32, toast_timer), 414.0)

func _relic_status(rid: String) -> String:
	var family := Eclipse.family(rid)
	if not family.is_empty() and rid in relics and _has_resonance(family) and not _relic_spent(rid):
		return "%s · %s" % [family, Eclipse.BONUSES[family]]
	if phase in [Phase.PREP, Phase.BATTLE] and rid in relics and _relic_spent(rid):
		return "本波已触发 · 下波恢复" if rid == "hourglass" else "本局已触发 · 无法再次免死"
	return "本局自动生效" if phase in [Phase.PREP, Phase.BATTLE] else "获得后，本局自动生效"

func _get_card_hint(cid: String) -> String:
	var cdef := _card_def(cid)
	var bid := CardData.base_card_id(cid)
	match bid:
		"spike_trap": return "定身 2 秒，易伤 35%"
		"eclipse_mirror": return "击退并重伤半血以下的敌人"
		"chain_fuse": return "引爆相邻四格的暗牌"
		"chalice_doom": return "敌人阵亡时引爆周围，斩杀回灵"
		"blood_altar": return "伤敌并回复道心"
		"time_snare": return "大范围定身与易伤"
		"mirror_curse": return "按敌人当前血量反噬"
		"fusion_pact": return "融合场上的两名守卫"
	return str(cdef.get("short", ""))

func _draw_dashed_circle(center: Vector2, radius: float, col: Color, width: float = 2.0, dash_count: int = 44, clip_rect: Rect2 = Rect2()) -> void:
	var step := TAU / float(dash_count)
	var use_clip := clip_rect.size.x > 0.0 and clip_rect.size.y > 0.0
	for i in range(dash_count):
		var a0 := float(i) * step
		var a1 := a0 + step * 0.56
		if use_clip:
			var mid := center + Vector2(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)) * radius
			if not clip_rect.has_point(mid):
				continue
		draw_arc(center, radius, a0, a1, 3, col, width)

# 仅用于视觉高亮贴合 battle_uroad_altar_bg.png 内置 3×5 金纹格透视边界（不动交互与战斗坐标）
func _altar_visual_quad(cell: Vector2i, inset: float = 2.0) -> PackedVector2Array:
	const A_YS: Array[float] = [362.0, 444.0, 526.0, 608.0, 692.0, 778.0]
	var r := clampi(cell.y, 0, 4)
	var col_idx := clampi(cell.x - 1, 0, 2)
	var y0: float = A_YS[r] + inset
	var y1: float = A_YS[r + 1] - inset
	var u0 := clampf((y0 - 362.0) / (778.0 - 362.0), 0.0, 1.0)
	var u1 := clampf((y1 - 362.0) / (778.0 - 362.0), 0.0, 1.0)
	var l0 := lerpf(230.0, 210.0, u0)
	var r0 := lerpf(490.0, 510.0, u0)
	var l1 := lerpf(230.0, 210.0, u1)
	var r1 := lerpf(490.0, 510.0, u1)
	var w0 := (r0 - l0) / 3.0
	var w1 := (r1 - l1) / 3.0
	return PackedVector2Array([
		Vector2(l0 + float(col_idx) * w0 + inset, y0),
		Vector2(l0 + float(col_idx + 1) * w0 - inset, y0),
		Vector2(l1 + float(col_idx + 1) * w1 - inset, y1),
		Vector2(l1 + float(col_idx) * w1 + inset, y1),
	])

func _draw_grid() -> void:
	_ready_seal_centers.clear()
	var has_bg := _has_bg()
	if not has_bg:
		TarotRenderer.draw_brass_frame(self, GRID_RECT.grow(8), 4.0, CardData.COL_BRASS, true)

	# 地面碎墨/焦痕贴花 + 棋盘连锁共鸣符文网
	if vfx != null:
		vfx.draw_ground_decals(self)
		vfx.draw_board_resonance(self, GRID_RECT)

	var active_idx := selected_hand_idx if selected_hand_idx >= 0 else hover_hand_idx
	var sel_cid := ""
	var sel_type := -1
	if active_idx >= 0 and active_idx < hand.size():
		sel_cid = hand[active_idx]
		sel_type = int(_card_def(sel_cid).get("type", -1))

	# 圣门濒危红光告警（有敌人逼近右上终末三格时强烈脉动）
	var danger := false
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and float(e.get("road_prog", 0.0)) >= float(U_ROAD_CELLS.size()) - 3.5:
			danger = true
			break
	if danger:
		var dp := 0.45 + 0.45 * sin(global_time * 9.0)
		var gate_c := _cell_center(U_ROAD_CELLS[U_ROAD_CELLS.size() - 1])
		_soft_pool(gate_c, Vector2(148.0, 148.0), Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.22 * dp))

	# 先绘制外环 15 格 U 形石板妖道与内核 3×5 黑曜祭坛，有高精底图时自动降为半透互动格线
	var has_uroad_art := TarotRenderer.get_tex("res://assets/ui/battle_uroad_altar_bg.png") != null
	# 预览与落子统一使用 _pick_board_cell，杜绝拖拽预览与松手跳格
	var unified_aim_cell := _pick_board_cell(drag_pos, drag_hand_idx) if (is_dragging and not drag_cancel_active) else hover_cell
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var quad := _cell_quad(cell, 3.5)
			var is_road := _is_road_cell(cell)
			var draw_quad := _altar_visual_quad(cell, 2.5) if (has_uroad_art and not is_road) else quad
			var tile_fill: Color
			var rim_col: Color
			if is_road:
				# 外环石板妖道：有高精底图时极轻透出原画石板质感
				var fa := 0.015 if has_uroad_art else 0.52
				var fb := 0.01 if has_uroad_art else 0.44
				tile_fill = Color(0.085, 0.082, 0.098, fa) if (r + c) % 2 == 0 else Color(0.11, 0.105, 0.125, fb)
				rim_col = Color(0.58, 0.50, 0.44, 0.05 if has_uroad_art else 0.36)
			else:
				# 内核 3×5 黑曜祭坛：有高精底图时透出原生鎏金花纹，仅保留微弱交互格线
				var aa := 0.012 if has_uroad_art else 0.38
				var ab := 0.008 if has_uroad_art else 0.32
				tile_fill = Color(0.14, 0.105, 0.072, aa) if (r + c) % 2 == 0 else Color(0.11, 0.082, 0.056, ab)
				rim_col = Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.05 if has_uroad_art else 0.38)
			draw_colored_polygon(draw_quad, tile_fill)
			draw_polyline(PackedVector2Array([draw_quad[0], draw_quad[1], draw_quad[2], draw_quad[3], draw_quad[0]]), rim_col, 0.8 if has_uroad_art else 1.4)

			# 悬停或选中守卫时，醒目脉动标出场上所有可融合（1阶）或可升华（2阶）的格
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell) and not drag_cancel_active:
				var u_exist: Dictionary = grid_units[cell]
				var ex_st := _unit_star(u_exist)
				if ex_st == 1:
					var fres := CardData.resolve_fusion(u_exist["id"], sel_cid)
					if not fres.is_empty():
						var is_m := bool(fres.get("is_mythic", false))
						var f_ac: Color = fres.get("accent", CardData.COL_GOLD_BRIGHT)
						var pulse := 0.65 + 0.35 * sin(global_time * 6.5)
						draw_colored_polygon(draw_quad, Color(f_ac.r, f_ac.g, f_ac.b, (0.20 if is_m else 0.12) * pulse))
						draw_polyline(PackedVector2Array([draw_quad[0], draw_quad[1], draw_quad[2], draw_quad[3], draw_quad[0]]), Color(f_ac.r, f_ac.g, f_ac.b, 0.85 * pulse), 2.8 if is_m else 2.2)
				elif ex_st == 2:
					var pulse := 0.65 + 0.35 * sin(global_time * 6.8)
					draw_colored_polygon(draw_quad, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16 * pulse))
					draw_polyline(PackedVector2Array([draw_quad[0], draw_quad[1], draw_quad[2], draw_quad[3], draw_quad[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.85 * pulse), 2.6)

			# 选中/拖拽时的分区落格高亮（守卫亮 3×5 内坛，暗牌亮 15 格 U 形外道，武器亮可装配守卫槽位）
			if selected_hand_idx >= 0 and not drag_cancel_active:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = _is_altar_cell(cell) and ((not grid_units.has(cell)) or _unit_star(grid_units[cell]) <= 2)
				elif sel_type == CardData.CardType.TRAP:
					valid = _is_road_cell(cell) and not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				elif sel_type == CardData.CardType.WEAPON:
					valid = grid_units.has(cell) and (grid_units[cell].get("weapons", []) as Array).size() < CardData.MAX_EQUIP_WEAPONS
				var is_hover_drop := (unified_aim_cell == cell)
				if valid:
					var drop_a := 0.24 if is_hover_drop else (0.10 if sel_type == CardData.CardType.WEAPON else 0.055)
					var drop_col := CardData.COL_WAX_LIGHT if sel_type == CardData.CardType.TRAP else (CardData.COL_GOLD_BRIGHT if sel_type == CardData.CardType.WEAPON else CardData.COL_GOLD_FX)
					draw_colored_polygon(draw_quad, Color(drop_col.r, drop_col.g, drop_col.b, drop_a))
					draw_polyline(PackedVector2Array([draw_quad[0], draw_quad[1], draw_quad[2], draw_quad[3], draw_quad[0]]), Color(drop_col.r, drop_col.g, drop_col.b, 0.90 if is_hover_drop else (0.56 if sel_type == CardData.CardType.WEAPON else 0.26)), 2.4 if is_hover_drop else (1.8 if sel_type == CardData.CardType.WEAPON else 1.1))
					if sel_type == CardData.CardType.WEAPON and not is_hover_drop:
						TarotRenderer.draw_ground_preview_ring(self, _cell_center(cell), 36.0, CardData.COL_GOLD_BRIGHT, true, global_time, 0.72, 0.58)
					if is_hover_drop and sel_type != CardData.CardType.SPELL:
						TarotRenderer.draw_ground_preview_ring(self, _cell_center(cell), 38.0, drop_col, true, global_time, 0.72, 0.96)
				elif is_hover_drop and sel_type != CardData.CardType.SPELL:
					TarotRenderer.draw_ground_preview_ring(self, _cell_center(cell), 38.0, TarotRenderer.DS_WAX_BRIGHT, false, global_time, 0.72, 0.88)

	# 绘制内核 3×5 黑曜祭坛鎏金边框（仅在无高精底图时绘制粗框，有底图时保留原画浮雕金边）
	if not has_uroad_art:
		var tl_q := _cell_quad(Vector2i(1, 0), 1.0)
		var tr_q := _cell_quad(Vector2i(3, 0), 1.0)
		var br_q := _cell_quad(Vector2i(3, 4), 1.0)
		var bl_q := _cell_quad(Vector2i(1, 4), 1.0)
		var altar_border := PackedVector2Array([tl_q[0], tr_q[1], br_q[2], bl_q[3], tl_q[0]])
		draw_polyline(altar_border, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72), 2.6, true)

	# U 形妖道猩红符文微光流向（灰烬桥叠加暖金路线指示，不挡操作）
	var path_a := 0.46 if phase == Phase.PREP else 0.22
	var is_bridge_route := _is_ash_bridge_battle()
	for ri in range(U_ROAD_CELLS.size() - 1):
		var p_a := _cell_center(U_ROAD_CELLS[ri])
		var p_b := _cell_center(U_ROAD_CELLS[ri + 1])
		var mid := p_a.lerp(p_b, 0.5)
		var dir := (p_b - p_a).normalized()
		var perp := Vector2(-dir.y, dir.x)
		var flow := 0.5 + 0.5 * sin(global_time * 3.0 - float(ri) * 0.6)
		var base_route_col := CardData.COL_GOLD_FX if is_bridge_route else TarotRenderer.DS_WAX_BRIGHT
		var rune_c := Color(base_route_col.r, base_route_col.g, base_route_col.b, (path_a + (0.14 if is_bridge_route else 0.0)) * (0.45 + 0.55 * flow))
		draw_line(p_a.lerp(p_b, 0.22 if is_bridge_route else 0.26), p_a.lerp(p_b, 0.78 if is_bridge_route else 0.74), Color(rune_c.r, rune_c.g, rune_c.b, rune_c.a * (0.82 if is_bridge_route else 0.62)), 2.8 if is_bridge_route else 2.0)
		draw_polyline(PackedVector2Array([mid - dir * 5.0 + perp * 4.5, mid + dir * 4.0, mid - dir * 5.0 - perp * 4.5]), rune_c, 1.8 if is_bridge_route else 1.5, true)
		TarotRenderer.draw_diamond(self, mid, 2.8 if is_bridge_route else 2.2, Color(1.0, 0.88, 0.52, rune_c.a) if is_bridge_route else Color(1.0, 0.62, 0.46, rune_c.a))

	# 左上妖潮裂隙 & 右上钟楼圣门克制微标（错开光斑中心不遮原画）；敌人逼近出口时压亮出口侧石缝，优先级高于华丽招式
	var rift_c := Vector2(142.0, 298.0) if has_uroad_art else _cell_center(U_ROAD_CELLS[0])
	var gate_pos := Vector2(556.0, 313.0) if has_uroad_art else _cell_center(U_ROAD_CELLS[U_ROAD_CELLS.size() - 1])
	var exit_urg := _exit_urgency_ratio()
	draw_circle(rift_c, 18.0 + 2.0 * sin(global_time * 3.4), Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.12))
	draw_circle(gate_pos, 18.0 + 2.0 * sin(global_time * 2.8), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.12))
	if exit_urg > 0.05:
		var pulse_u := 1.0 if reduced_motion else (0.68 + 0.32 * sin(global_time * 9.0))
		var seam_a := (0.42 + 0.50 * exit_urg) * pulse_u
		# 压亮出口侧两格石缝与钟楼圣门门槛线
		for tail_i in range(maxi(0, U_ROAD_CELLS.size() - 2), U_ROAD_CELLS.size()):
			var sq := _cell_quad(U_ROAD_CELLS[tail_i], 3.0)
			draw_colored_polygon(sq, Color(CardData.COL_UI_DANGER.r, CardData.COL_UI_DANGER.g, CardData.COL_UI_DANGER.b, 0.14 * seam_a))
			draw_polyline(PackedVector2Array([sq[0], sq[1], sq[2], sq[3], sq[0]]), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.88 * seam_a), 2.8, true)
		# 出口门柱石缝裂光
		var seam_c := gate_pos + Vector2(0.0, -8.0)
		draw_line(seam_c + Vector2(-28.0, -18.0), seam_c + Vector2(28.0, -18.0), Color(CardData.COL_WAX_LIGHT, seam_a), 3.4, true)
		draw_line(seam_c + Vector2(-20.0, -14.0), seam_c + Vector2(20.0, -14.0), Color(CardData.COL_GOLD_BRIGHT, seam_a * 0.9), 1.8, true)
	TarotRenderer.draw_text_outlined(self, self.font, rift_c + Vector2(-4.0, -86.0), "妖潮裂隙", 12, Color(1.0, 0.76, 0.60, 0.90), Color(0.03, 0.012, 0.012, 0.96), 1.8)
	var gate_lbl_col := Color(CardData.COL_WAX_LIGHT, 0.98) if exit_urg > 0.05 else Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.90)
	TarotRenderer.draw_text_outlined(self, self.font, gate_pos + Vector2(2.0, -88.0), "圣门告急!" if exit_urg > 0.35 else "钟楼圣门", 13 if exit_urg > 0.35 else 12, gate_lbl_col, Color(0.04, 0.025, 0.01, 0.96), 1.8)

	# 边缘重装守卫向相邻外环妖道投射的黄金阻挡结界
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		if int(_unit_stats(u).get("block", 0)) > 0:
			var proj := _blocker_projected_road_cell(key)
			if proj.x >= 0:
				var pq := _cell_quad(proj, 8.0)
				var bp := 0.55 + 0.35 * sin(global_time * 3.8)
				draw_colored_polygon(pq, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.11 * bp))
				draw_polyline(PackedVector2Array([pq[0], pq[1], pq[2], pq[3], pq[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.75 * bp), 2.2)
				draw_line(_cell_center(key), _cell_center(proj), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.42 * bp), 2.0)

	# M7「守灯」：可站岗相邻内坛格描边与小队突袭方向箭头（绘制在单位下方）
	if _is_lantern_active():
		_draw_lantern_guard_outlines(has_uroad_art)
		_draw_lantern_route_arrows()
	if battle_context == "classic" and phase in [Phase.PREP, Phase.BATTLE]:
		_draw_shortcut()
	if prep_tactical_mode == "reposition" and _is_prep_tactical_visible():
		_draw_prep_reposition_highlights(has_uroad_art)

	# 守卫射程虚线圆环
	if hover_cell.x >= 0:
		if selected_hand_idx >= 0 and sel_type == CardData.CardType.UNIT:
			var valid_unit_cell := _is_altar_cell(hover_cell) and ((not grid_units.has(hover_cell)) or _unit_star(grid_units[hover_cell]) <= 2)
			if valid_unit_cell:
				var range_val := float(_card_def(sel_cid)["range"])
				if grid_units.has(hover_cell):
					var ex_u: Dictionary = grid_units[hover_cell]
					var ex_st := _unit_star(ex_u)
					if ex_st == 1:
						var fr := CardData.resolve_fusion(ex_u["id"], sel_cid)
						if not fr.is_empty():
							range_val = float(fr["range"])
					elif ex_st == 2:
						range_val = float(_unit_stats(ex_u)["range"]) + (0.6 if CardData.base_card_id(sel_cid) == "owl" else 0.0)
				var range_px := range_val * CELL_H
				_draw_dashed_circle(_cell_center(hover_cell), range_px, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.55), 2.2, 56, GRID_RECT.grow(4.0))
		elif selected_hand_idx >= 0 and sel_type == CardData.CardType.TRAP and _is_road_cell(hover_cell) and not grid_traps.has(hover_cell):
			var t_meta: Dictionary = _card_def(sel_cid)
			var tr_r := float(t_meta.get("radius_cells", 1.15)) * CELL_W
			var hcenter := _cell_center(hover_cell)
			draw_circle(hcenter, tr_r, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.10))
			_draw_dashed_circle(hcenter, tr_r, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.78), 2.4, 48, GRID_RECT.grow(10.0))
			var trig_cn := "踩踏"
			match str(t_meta.get("trigger", "step")):
				"low_hp": trig_cn = "半血"
				"death": trig_cn = "亡语"
			var tip_txt := "%s触发 · %s" % [trig_cn, str(t_meta.get("short", ""))]
			var tip_w := clampf(font.get_string_size(tip_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 34.0, 156.0, 290.0)
			var tip_y := maxf(274.0, hcenter.y - (116.0 if is_dragging else 76.0))
			var tip_r := Rect2(clampf(hcenter.x - tip_w * 0.5, 16.0, VIEW_W - tip_w - 16.0), tip_y, tip_w, 28.0)
			TarotRenderer.draw_sleek_pill(self, tip_r, Color(0.18, 0.045, 0.045, 0.94), CardData.COL_WAX_LIGHT, 0.98)
			_txt_center(tip_r.get_center(), tip_txt, 14, CardData.COL_GOLD_BRIGHT)
		elif selected_hand_idx < 0 and grid_units.has(hover_cell):
			var g_range := float(_unit_stats(grid_units[hover_cell])["range"]) * CELL_H
			_draw_dashed_circle(_cell_center(hover_cell), g_range, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.36), 1.8, 56, GRID_RECT.grow(4.0))
		elif selected_hand_idx < 0 and grid_traps.has(hover_cell):
			var ht_id := str(grid_traps[hover_cell]["id"])
			var ht_r := float(CardData.CARDS.get(ht_id, {}).get("radius_cells", 1.25)) * CELL_W
			_draw_dashed_circle(_cell_center(hover_cell), ht_r, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.65), 2.2, 48, GRID_RECT.grow(4.0))

	# 绘制底层 3D 斜透视镶嵌盖卡 & 上层立体黑曜石鎏金半身浮雕棋座
	var fuse_target_cells: Dictionary = {}
	if sel_type == CardData.CardType.UNIT and sel_cid != "":
		for ft: Dictionary in _get_board_fusion_targets(sel_cid):
			fuse_target_cells[ft["cell"]] = true

	# 严格按行从上到下（r = 0..ROWS-1）绘制，保证前排（下方）守卫自然遮挡后排（上方）
	for r in range(ROWS):
		var row_ratio := float(r) / float(maxi(1, ROWS - 1))
		var row_top := ROW_YS[r]
		var row_h := ROW_YS[r + 1] - row_top
		var row_bounds := _grid_x_bounds((row_top + ROW_YS[r + 1]) * 0.5)
		var row_cell_w := (row_bounds.y - row_bounds.x) / float(COLS)
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var cc := _cell_center(cell)
			if grid_traps.has(cell):
				var tr_data: Dictionary = grid_traps[cell]
				if float(tr_data.get("place_delay", 0.0)) <= 0.0:
					var tid: String = tr_data["id"]
					var tdata: Dictionary = _card_def(tid)
					var pt := float(tr_data.get("place_t", 0.0))
					var pmax := maxf(0.01, float(tr_data.get("place_max", 0.24)))
					var p_scale := 1.0
					if pt > 0.0:
						var pu := 1.0 - pt / pmax
						p_scale = 1.0 + 0.06 * pow(1.0 - pu, 3.0)
					var pulse_t := 0.35 + sin(global_time * 4.2 + float(r + c)) * 0.25 + (0.45 if pt > 0.0 else 0.0)
					var cell_q := _cell_quad(cell, 4.0)
					TarotRenderer.draw_perspective_trap_tile(self, cell_q, pulse_t, str(tdata.get("trigger", "step")), phase == Phase.BATTLE, global_time, p_scale)
					# 点击和划动共享同一个完美封蜡半径。
					if phase == Phase.BATTLE and not is_dragging:
						var nearest_d := 99999.0
						for e_chk: Dictionary in enemies:
							if not bool(e_chk["dead"]):
								nearest_d = minf(nearest_d, cc.distance_to(e_chk["pos"]))
						var perfect_thresh := _perfect_seal_radius()
						if nearest_d <= perfect_thresh:
							var ring_r := 38.0
							if battle_context == "classic":
								_ready_seal_centers.append(cc)
							var ring_pts := PackedVector2Array()
							for rk in range(29):
								var ra := float(rk) * TAU / 28.0
								ring_pts.append(cc + Vector2(cos(ra) * ring_r, sin(ra) * ring_r * 0.72))
							draw_polyline(ring_pts, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.96), 2.4, true)
							TarotRenderer.draw_diamond(self, cc + Vector2(0.0, -ring_r * 0.72), 4.6, CardData.COL_GOLD_BRIGHT)
							TarotRenderer.draw_diamond(self, cc + Vector2(0.0, ring_r * 0.72), 4.6, CardData.COL_GOLD_BRIGHT)
						elif nearest_d <= CELL_W * 1.15:
							var prox := clampf(1.0 - (nearest_d - perfect_thresh) / maxf(1.0, CELL_W * 1.15 - perfect_thresh), 0.0, 1.0)
							var app_r := lerpf(44.0, 38.0, prox)
							var arc_span := lerpf(0.75, 1.25, prox)
							for side_k in range(2):
								var a_mid := float(side_k) * PI
								var pts := PackedVector2Array()
								for s in range(9):
									var a := a_mid - arc_span * 0.5 + arc_span * (float(s) / 8.0)
									pts.append(cc + Vector2(cos(a) * app_r, sin(a) * app_r * 0.72))
								draw_polyline(pts, Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.45 + 0.40 * prox), 2.0, true)

			if grid_units.has(cell):
				var u: Dictionary = grid_units[cell]
				var s_del := float(u.get("spawn_delay", 0.0))
				var showing_prev := (s_del > 0.0 and u.has("prev_id"))
				var draw_uid: String = str(u.get("prev_id", "")) if showing_prev else (str(u["id"]) + ("+" if bool(u.get("upgraded", false)) else ""))
				if draw_uid != "" and (s_del <= 0.0 or showing_prev):
					var u_star := 1 if showing_prev else _unit_star(u)
					var u_stats: Dictionary = _card_def(draw_uid) if showing_prev else _unit_stats(u)
					var ac: Color = u_stats.get("accent", u_stats.get("color", CardData.COL_GOLD_FX))
					var rec: Vector2 = u.get("recoil", Vector2.ZERO)
					# Only anticipate a shot if an enemy is in range. Never reserve a target.
					var windup := Vector2.ZERO
					var cd := float(u.get("cd", 0.0))
					if phase == Phase.BATTLE and not showing_prev and cd > 0.0 and cd < 0.12:
						var aim := _find_target(cc, float(u_stats["range"]) * CELL_H)
						if not aim.is_empty():
							var t := 1.0 - cd / 0.12
							windup = cc.direction_to(aim.pos) * smoothstep(0.0, 0.68, t) * (1.0 - smoothstep(0.68, 1.0, t))
					var uname := str(_card_def(draw_uid).get("name", draw_uid)) if showing_prev else _unit_display_name(u)
					var mp_max := _ultimate_charge(u)
					var mp_cur := clampi(int(u.get("mp", 0)), 0, mp_max)
					var eq_weapons: Array = [] if showing_prev else u.get("weapons", [])
					var is_fuse_target := fuse_target_cells.has(cell) and not showing_prev
					var name_t := float(u.get("name_timer", 0.0))
					var name_alpha := 0.0
					if hover_cell == cell or inspect_board_cell == cell or is_fuse_target:
						name_alpha = 1.0
					elif name_t > 0.0:
						name_alpha = clampf(name_t / 0.40, 0.0, 1.0)
					var sp_t := float(u.get("spawn_t", 0.0))
					var sp_max := maxf(0.01, float(u.get("spawn_max", 0.50)))
					var appear_t := 1.0 if (showing_prev or sp_t <= 0.0) else clampf(1.0 - sp_t / sp_max, 0.0, 1.0)
					TarotRenderer.draw_board_figure(
						self, font, cc, row_top, row_h, row_cell_w, row_ratio,
						draw_uid, u_star, float(u.get("kick", 0.0)), float(u.get("flash", 0.0)),
						global_time, rec, ac, mp_cur, mp_max, eq_weapons, uname, windup,
						name_alpha, 1.0 if is_fuse_target else 0.0,
						_frame_shake, appear_t, _cell_quad(cell, 6.0),
						bool(u.get("is_fusion", false)) and not showing_prev,
						"" if showing_prev else str(u.get("prev_id_anim", "")),
						1 if showing_prev else int(u.get("prev_star_anim", 1))
					)

	# 选中连环引信悬停空格时，绘制四邻引爆金线预览
	if sel_cid == "chain_fuse" and hover_cell.x >= 0 and not grid_traps.has(hover_cell):
		var hc := _cell_center(hover_cell)
		var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for d: Vector2i in dirs:
			var nc := hover_cell + d
			if grid_traps.has(nc):
				var tc := _cell_center(nc)
				draw_line(hc, tc, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.95), 4.0)
				TarotRenderer.draw_diamond(self, hc, 7.5, CardData.COL_GOLD_BRIGHT)
				TarotRenderer.draw_diamond(self, tc, 7.5, CardData.COL_GOLD_BRIGHT)

	# 敌方妖物（按 Y 排序 + 更大透视缩放 + 状态环 + 窃灯犬雾/显形标）
	enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["pos"].y) < float(b["pos"].y))
	for e: Dictionary in enemies:
		if not bool(e["dead"]):
			var sc := TarotRenderer.enemy_scale(e)
			var pending := vfx.pending_visual(e)
			if e.has("shortcut_entry") and not e.get("shortcut_sealed", false) and not e.get("shortcut_used", false):
				draw_arc(e.pos + Vector2(0, 15), 26.0 * sc, 0.1, PI - 0.1, 14, Eclipse.PORTAL_COLOR, 2.4, true)
				TarotRenderer.draw_diamond(self, e.pos + Vector2(0, -38.0 * sc), 6.0, Eclipse.PORTAL_COLOR)
			if _is_lantern_stealthed(e):
				var fog_p: Vector2 = e["pos"]
				var fog_pulse: float = 0.78 + 0.22 * sin(global_time * 4.4 + float(e.get("wobble", 0.0)))
				draw_circle(fog_p + Vector2(0.0, 2.0), 26.0 * sc * fog_pulse, Color(0.28, 0.20, 0.44, 0.26))
				draw_circle(fog_p + Vector2(0.0, 2.0), 17.0 * sc, Color(0.14, 0.10, 0.26, 0.22))
			TarotRenderer.draw_enemy(self, e.pos, e.kind, e.hp / e.max_hp, pending.get("flash", e.flash), e.wobble,
				pending.get("freeze", e.freeze) > 0, sc, e.root > 0, pending.get("vuln", e.vuln) > 1.05, pending.get("poison_t", e.get("poison_t", 0.0)) > 0, false, vfx.foes.pose(e))
			if LanternDefenseScript.is_enemy_raider(e):
				_draw_lantern_raider_badge(e, sc)

	# M7「守灯」：真实金灯徽记（备战与战斗均展示）
	if _is_lantern_active():
		_draw_lantern_markers()

	# 备战阶段：灰烬桥与经典模式按真实入口位置预告（消除经典顶部假 5 列预测）；旧约门廊保留原有列标
	if phase == Phase.PREP and _is_ash_bridge_battle():
		var br_pulse := 0.55 + 0.45 * sin(global_time * 3.8)
		var br_alpha := 0.52 + 0.36 * br_pulse
		var spawn_pts := AshBridgeScript.wave_spawn_points(wave)
		for sp: Dictionary in spawn_pts:
			var is_arch := str(sp.get("key", "")) == "arch"
			var sp_lbl := str(sp.get("label", ""))
			var anchor := _cell_center(AshBridgeScript.ARCH_CELL) if is_arch else _cell_center(U_ROAD_CELLS[0])
			var tint_col := Color(1.0, 0.78, 0.32, br_alpha) if is_arch else Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, br_alpha)
			if is_arch:
				var aq := _cell_quad(AshBridgeScript.ARCH_CELL, 4.0)
				draw_colored_polygon(aq, Color(1.0, 0.72, 0.24, 0.14 + 0.10 * br_pulse))
				draw_polyline(PackedVector2Array([aq[0], aq[1], aq[2], aq[3], aq[0]]), tint_col, 2.8, true)
				draw_arc(anchor, 28.0 + 4.0 * br_pulse, 0.0, TAU, 28, tint_col, 2.2, true)
				var pill_r := Rect2(anchor.x - 118.0, anchor.y - 68.0, 236.0, 28.0)
				TarotRenderer.draw_sleek_pill(self, pill_r, Color(0.12, 0.07, 0.02, 0.90), Color(CardData.COL_GOLD_BRIGHT, 0.85), 0.96)
				TarotRenderer.draw_text_fit(self, font, pill_r.get_center(), sp_lbl, pill_r.size.x - 16.0, 13, CardData.COL_GOLD_BRIGHT, 11, 0.0)
			else:
				draw_arc(anchor, 24.0 + 3.0 * br_pulse, 0.0, TAU, 24, tint_col, 2.2, true)
				var r_tri := PackedVector2Array([anchor + Vector2(-9.0, -28.0), anchor + Vector2(9.0, -28.0), anchor + Vector2(0.0, -16.0)])
				draw_colored_polygon(r_tri, tint_col)
				var r_pill := Rect2(anchor.x - 16.0, anchor.y - 58.0, 96.0, 24.0)
				TarotRenderer.draw_sleek_pill(self, r_pill, Color(0.10, 0.07, 0.03, 0.88), Color(CardData.COL_GOLD_FX, 0.78), 0.94)
				TarotRenderer.draw_text_fit(self, font, r_pill.get_center(), sp_lbl, r_pill.size.x - 12.0, 12, CardData.COL_GOLD_BRIGHT, 10, 0.0)
	elif phase == Phase.PREP and battle_context == "classic":
		_draw_classic_prep_spawn_markers()
	elif phase == Phase.PREP and not wave_preview_lanes.is_empty():
		var prep_b := _grid_x_bounds(ROW_YS[0])
		var prep_cw := (prep_b.y - prep_b.x) / float(COLS)
		var prep_pulse := 0.55 + 0.45 * sin(global_time * 3.8)
		var p_alpha := 0.36 + 0.28 * prep_pulse
		var p_col := Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, p_alpha) if wave_preview_is_boss else Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, p_alpha)
		for pcol: int in wave_preview_lanes:
			if pcol < 0 or pcol >= COLS:
				continue
			var px := prep_b.x + float(pcol) * prep_cw
			var pcx := px + prep_cw * 0.5
			draw_rect(Rect2(px + 12.0, ROW_YS[0] - 3.0, prep_cw - 24.0, 4.5), p_col, true)
			var py := ROW_YS[0] + 10.0 + sin(global_time * 3.8) * 2.0
			var ptri := PackedVector2Array([Vector2(pcx - 9.0, py - 5.0), Vector2(pcx + 9.0, py - 5.0), Vector2(pcx, py + 6.0)])
			draw_colored_polygon(ptri, p_col)
			if wave_preview_is_boss:
				draw_polyline(PackedVector2Array([ptri[0], ptri[1], ptri[2], ptri[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, p_alpha * 1.1), 1.6)

	# 灰烬桥与经典模式战斗阶段：按真实入口位置提前 1.15s 红金倒数预警；旧约门廊保持原列标预警
	if phase == Phase.BATTLE and spawn_queue.size() > 0 and (_is_ash_bridge_battle() or battle_context == "classic"):
		var bridge_warn: Dictionary = {}
		for item: Dictionary in spawn_queue:
			var rem := float(item["delay"]) - wave_timer
			if rem > 0.0 and rem <= 1.15:
				var is_raider_w: bool = bool(item.get(LanternDefenseScript.KEY_IS_RAIDER, false))
				var prog := _spawn_progress(item)
				var sp_key := "rift"
				if prog >= 1.0:
					sp_key = "arch" if is_equal_approx(prog, 7.0) else str(prog)
				if not bridge_warn.has(sp_key) or rem < float(bridge_warn[sp_key]["rem"]) or (is_raider_w and not bool(bridge_warn[sp_key]["is_raider"])):
					if not bridge_warn.has(sp_key) or (is_raider_w and not bool(bridge_warn[sp_key]["is_raider"])) or (is_raider_w == bool(bridge_warn[sp_key]["is_raider"]) and rem < float(bridge_warn[sp_key]["rem"])):
						bridge_warn[sp_key] = {"rem": rem, "kind": str(item.get("kind", "fiend")), "is_raider": is_raider_w}
		for sp_key: String in bridge_warn.keys():
			var info: Dictionary = bridge_warn[sp_key]
			var rem_s := float(info["rem"])
			var is_rw: bool = bool(info.get("is_raider", false))
			var is_b: bool = (str(info.get("kind", "")) == "boss" or str(info.get("kind", "")) == "boss_final")
			var urgency := 1.0 - clampf(rem_s / 1.15, 0.0, 1.0)
			var pulse := 0.65 + 0.35 * sin(global_time * 16.0)
			var alpha := clampf((0.55 + 0.45 * urgency) * pulse, 0.35, 1.0)
			var is_arch := (sp_key == "arch")
			var anchor := _cell_center(AshBridgeScript.ARCH_CELL) if is_arch else _cell_center(U_ROAD_CELLS[0])
			if sp_key.is_valid_float():
				anchor = _road_pos_at_progress(float(sp_key))
			var wcol := Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, alpha) if is_rw else Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha)
			var gcol := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha)
			draw_arc(anchor, 22.0 + 14.0 * (1.0 - urgency), 0.0, TAU, 24, wcol, 3.0, true)
			draw_arc(anchor, 30.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(rem_s / 1.15, 0.0, 1.0), 24, gcol, 2.4, true)
			var tag_txt := ""
			if is_rw:
				tag_txt = ("雾门窃灯 %.1fs" % rem_s) if is_arch else ("左路窃灯 %.1fs" % rem_s)
			elif is_b:
				tag_txt = "妖王来袭 %.1fs" % rem_s
			elif _is_ash_bridge_battle():
				tag_txt = ("桥拱猎犬 %.1fs" % rem_s) if is_arch else ("左上小鬼 %.1fs" % rem_s)
			else:
				tag_txt = "妖潮 %.1fs" % rem_s
			# 标签严格放在棋盘内部安全区，绝不遮挡顶部预留槽位 y=[250..310]
			var ly := (anchor.y - 46.0) if is_arch else (anchor.y + 34.0)
			var lx := anchor.x if is_arch else (anchor.x + 22.0)
			TarotRenderer.draw_text_outlined(self, font, Vector2(lx, ly), tag_txt, 13, gcol, Color(0.18, 0.03, 0.03, alpha), 1.8)
	elif phase == Phase.BATTLE and spawn_queue.size() > 0:
		var warn_rem: Dictionary = {}
		var warn_boss: Dictionary = {}
		for item: Dictionary in spawn_queue:
			var rem := float(item["delay"]) - wave_timer
			if rem > 0.0 and rem <= 1.15:
				var scol: int = int(item.get("col", 0))
				if not warn_rem.has(scol) or rem < float(warn_rem[scol]):
					warn_rem[scol] = rem
				if item["kind"] == "boss" or item["kind"] == "boss_final":
					warn_boss[scol] = true
		var top_b := _grid_x_bounds(ROW_YS[0])
		var top_cw := (top_b.y - top_b.x) / float(COLS)
		for scol: int in warn_rem.keys():
			var urgency := 1.0 - clampf(float(warn_rem[scol]) / 1.15, 0.0, 1.0)
			var pulse := 0.6 + 0.4 * sin(global_time * 16.0)
			var alpha := clampf((0.50 + 0.50 * urgency) * pulse, 0.30, 1.0)
			var cell_x := top_b.x + float(scol) * top_cw
			var cx := cell_x + top_cw * 0.5
			var is_boss := bool(warn_boss.get(scol, false))
			var wcol := Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, alpha)
			draw_rect(Rect2(cell_x + 8.0, ROW_YS[0] - 4.0, top_cw - 16.0, 7.0), wcol, true)
			var bob := sin(global_time * 14.0) * 3.0
			var ay := ROW_YS[0] + 12.0 + bob
			var tri := PackedVector2Array([Vector2(cx - 14.0, ay - 7.0), Vector2(cx + 14.0, ay - 7.0), Vector2(cx, ay + 9.0)])
			draw_colored_polygon(tri, wcol)
			if is_boss:
				draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), 2.2)
				_txt_center(Vector2(cx, ay + 24.0), "妖王来袭", 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))

func _battle_footer_offset() -> float:
	return clampf(_hub_nav_bottom_y() - VIEW_H, 0.0, 76.0)

func _battle_button(base: Rect2) -> Rect2:
	return Rect2(base.position + Vector2.DOWN * _battle_footer_offset(), base.size)

func _draw_action_bar() -> void:
	var bottom := VIEW_H + _battle_footer_offset()
	var bar_y := bottom - BOT_BAR_H
	var bot_tex := TarotRenderer.get_tex("res://assets/ui/hud_battle_bottom_bar.png")
	var c_fade0 := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.0)
	var c_fade1 := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.86)
	draw_polygon(
		PackedVector2Array([Vector2(0, bar_y - 16.0), Vector2(VIEW_W, bar_y - 16.0), Vector2(VIEW_W, bottom), Vector2(0, bottom)]),
		PackedColorArray([c_fade0, c_fade0, c_fade1, c_fade1])
	)
	if _screen_rect.end.y > bottom:
		TarotRenderer.draw_vertical_fade(self, Rect2(0, bottom, VIEW_W, _screen_rect.end.y - bottom), c_fade1, c_fade0)
	if bot_tex != null:
		draw_texture_rect(bot_tex, Rect2(0.0, bar_y, VIEW_W, BOT_BAR_H), false, Color(1.0, 1.0, 1.0, 1.0))

	var bar_bold_f := TarotRenderer.font_display_bold()
	var bar_black_f := TarotRenderer.font_display_black()
	var text_y := bar_y + 66.0

	# 左侧：牌库 %d + 小巧琥珀灵气抽牌费章嵌于牌叠右上角（带统一按压反馈，文字保持 >= 0.99 缩比）
	var can_draw := mana >= DRAW_COST and hand.size() < MAX_HAND
	var draw_sc := _button_press_scale("draw")
	var draw_txt_sc := _button_text_scale("draw")
	if draw_btn_pulse > 0.01:
		_soft_pool(Vector2(174.0, text_y), Vector2(150, 62), Color(TarotRenderer.DS_GILDED_TEXT, 0.30 * draw_btn_pulse))
	draw_set_transform(Vector2(174.0, text_y), 0.0, Vector2(draw_txt_sc, draw_txt_sc))
	TarotRenderer.draw_text_outlined(self, bar_bold_f, Vector2.ZERO, "牌库 %d" % draw_pile.size(), 19, TarotRenderer.DS_INK_LIGHT if can_draw else TarotRenderer.DS_MUTED, Color(0.02, 0.015, 0.012, 0.96), 1.6)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var fee_c := Vector2(102.0, bar_y + 38.0)
	draw_set_transform(fee_c, 0.0, Vector2(draw_sc, draw_sc))
	TarotRenderer.draw_mana_orb(self, bar_bold_f, Vector2.ZERO, 13.0, DRAW_COST)
	if not can_draw:
		draw_circle(Vector2.ZERO, 13.5, Color(TarotRenderer.DS_OBSIDIAN, 0.56))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 正中：精雕古铜双翼大按钮牌面（鸣钟迎敌 / 余敌 %d）
	var wave_txt_sc := _button_text_scale("wave")
	if phase == Phase.PREP:
		var pulse := 0.38 + 0.24 * sin(global_time * 2.6)
		_soft_pool(Vector2(360.0, text_y), Vector2(210.0, 64.0) * _button_press_scale("wave"), Color(TarotRenderer.DS_GILDED, 0.16 * pulse))
		draw_set_transform(Vector2(360.0, text_y), 0.0, Vector2(wave_txt_sc, wave_txt_sc))
		TarotRenderer.draw_text_outlined(self, bar_black_f, Vector2.ZERO, "鸣钟迎敌", 26, TarotRenderer.DS_INK_LIGHT, Color(0.04, 0.025, 0.015, 0.96), 1.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		TarotRenderer.draw_text_outlined(self, bar_black_f, Vector2(360.0, text_y), "余敌 %d" % (spawn_queue.size() + enemies.size()), 25, TarotRenderer.DS_GILDED_TEXT, Color(0.04, 0.025, 0.015, 0.96), 1.8)

	# 右侧：弃牌 %d + 古铜倍速微章 1×/2× 嵌于右牌叠左上角
	var fast := battle_speed > 1.5
	var spd_sc := _button_press_scale("speed")
	var spd_txt_sc := _button_text_scale("speed")
	draw_set_transform(Vector2(546.0, text_y), 0.0, Vector2(spd_txt_sc, spd_txt_sc))
	TarotRenderer.draw_text_outlined(self, bar_bold_f, Vector2.ZERO, "弃牌 %d" % discard_pile.size(), 19, TarotRenderer.DS_INK_LIGHT, Color(0.02, 0.015, 0.012, 0.96), 1.6)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var spd_c := Vector2(616.0, bar_y + 38.0)
	draw_set_transform(spd_c, 0.0, Vector2(spd_sc, spd_sc))
	draw_circle(Vector2(0.0, 1.5), 14.5, Color(0.0, 0.0, 0.0, 0.65), true, -1, true)
	draw_circle(Vector2.ZERO, 13.5, Color(TarotRenderer.DS_WAX.r, TarotRenderer.DS_WAX.g, TarotRenderer.DS_WAX.b, 0.95) if fast else Color(0.14, 0.12, 0.10, 0.96), true, -1, true)
	draw_arc(Vector2.ZERO, 13.5, 0.0, TAU, 20, TarotRenderer.DS_GILDED_TEXT if fast else TarotRenderer.DS_GILDED, 1.5, true)
	TarotRenderer.draw_text_heavy_fit(self, bar_bold_f, Vector2.ZERO, "2×" if fast else "1×", 24.0, 12, TarotRenderer.DS_INK_LIGHT, 10, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_hand() -> void:
	var order: Array[int] = []
	for i in range(hand.size()):
		order.append(i)
	var active_top := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if active_top < 0 and guide_fade > 0.05 and not is_dragging:
		var tut_top := _get_tutorial_guide_info()
		var tut_h_idx := int(tut_top.get("hand_idx", -1))
		if tut_h_idx >= 0 and tut_h_idx < hand.size():
			active_top = tut_h_idx
	order.sort_custom(func(a: int, b: int) -> bool:
		if a == active_top and b != active_top:
			return false
		if b == active_top and a != active_top:
			return true
		return a < b)
	_soft_pool(Vector2(360, 1108 + _battle_footer_offset()), Vector2(720, 350), Color(CardData.COL_BRASS, 0.14))
	for i: int in order:
		if is_dragging and i == drag_hand_idx:
			continue
		var a: Dictionary = hand_anim[i] if i < hand_anim.size() else {}
		if float(a.get("deal_delay", 0.0)) > 0.0:
			continue
		var cid: String = hand[i]
		var is_sel := (i == selected_hand_idx)
		var card_alpha := float(a.get("deal_alpha", 1.0))
		var first_deal_col := CardData.COL_GOLD_BRIGHT
		if i == 0 and _pact_first_deal_tint.a > 0.01:
			first_deal_col = _pact_first_deal_tint
			if _is_hand_card_settled(0):
				_pact_first_deal_tint = Color(0.0, 0.0, 0.0, 0.0)
		var board_fuses := _get_board_fusion_targets(cid)
		var can_fuse_board := board_fuses.size() > 0
		var can_fuse_hand := (not can_fuse_board) and _has_hand_fusion_pair(i)
		var affordable := (mana >= int(_card_def(cid).get("cost", 0)))
		var pos: Vector2 = a.get("pos", _hand_slot_target_center(i, hand.size()))
		var rot := float(a.get("rot", _hand_slot_fan_rot(i, hand.size())))
		var sc := float(a.get("scale", 1.0))
		var fold_sx := float(a.get("fold_sx", _hand_slot_fold_sx(i)))
		var flip_t := float(a.get("flip_t", 1.0))
		var yaw_deg := float(a.get("yaw_deg", flip_t * 180.0))
		var sheen_t := float(a.get("sheen_t", 0.0))
		# 牌下落桌光圈与 70 ms 牌角拖尾（画在牌下，不遮画心）
		if not reduced_motion:
			var ring_a := float(a.get("ring_alpha", 0.0))
			if ring_a > 0.01:
				CardDealMotion.draw_under_ring(self, pos + Vector2(0.0, HAND_CARD_H * sc * 0.42), float(a.get("ring_u", 1.0)), ring_a, first_deal_col)
			var c_trail: Array = a.get("corner_trail", [])
			if not c_trail.is_empty():
				CardDealMotion.draw_corner_trail(self, c_trail, first_deal_col, card_alpha)
		_draw_card_transformed(cid, pos, rot, sc, yaw_deg / 180.0, sheen_t, is_sel, card_alpha, false, can_fuse_board, can_fuse_hand, affordable, first_deal_col, fold_sx, _hand_depth_dim(i))
		if prep_tactical_mode == "mulligan" and _is_prep_tactical_visible() and not draw_pile.is_empty():
			var mr := Rect2(pos.x - HAND_CARD_W * sc * 0.5, pos.y - HAND_CARD_H * sc * 0.5, HAND_CARD_W * sc, HAND_CARD_H * sc)
			var mp := 0.65 + 0.35 * sin(global_time * 6.0 + float(i))
			draw_rect(mr.grow(2.5), Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.85 * mp), false, 2.4)
			var m_tag := Rect2(pos.x - 38.0, mr.position.y - 12.0, 76.0, 20.0)
			TarotRenderer.draw_sleek_pill(self, m_tag, Color(0.14, 0.09, 0.24, 0.94), CardData.COL_GOLD_BRIGHT, 0.96)
			TarotRenderer.draw_text_fit(self, font, m_tag.get_center(), "点选置换", 68.0, 11, CardData.COL_GOLD_BRIGHT, 9, 0.4)
		# 场景 12 长按呼出进度弧（120 ms 起绘，320 ms 走满打开档案）
		if inspect_card_id == "" and inspect_press_idx == i and drag_hand_idx == i and not is_dragging and inspect_press_t >= 0.12:
			var hold_u := clampf((inspect_press_t - 0.12) / 0.20, 0.0, 1.0)
			var arc_c := pos + Vector2(HAND_CARD_W * sc * 0.34, -HAND_CARD_H * sc * 0.40)
			draw_arc(arc_c, 15.0, -PI * 0.5, -PI * 0.5 + TAU, 24, Color(0.06, 0.05, 0.04, 0.72), 4.0, true)
			draw_arc(arc_c, 15.0, -PI * 0.5, -PI * 0.5 + TAU * hold_u, 24, CardData.COL_GOLD_BRIGHT, 2.4, true)

func _draw_card_transformed(cid: String, center: Vector2, rot: float, scale_val: float, flip_t: float, sheen_t: float, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool, can_fuse_hand: bool, affordable: bool, flash_col: Color = CardData.COL_GOLD_BRIGHT, _fold_sx: float = 1.0, depth_dim: float = 0.0) -> void:
	scale_val = maxf(0.05, scale_val)
	var cw := 130.0 if compact else HAND_CARD_W
	var ch := 194.0 if compact else HAND_CARD_H
	var half := Vector2(cw * 0.5, ch * 0.5)
	var yaw_deg := clampf(flip_t, 0.0, 1.0) * 180.0
	var proj := CardDealMotion.eval_yaw_projection(yaw_deg)
	var face_up := bool(proj["face_up"])
	var flip_sin := sin(clampf(flip_t, 0.0, 1.0) * PI)
	var lift_y := -flip_sin * 16.0 if (flip_t > 0.01 and flip_t < 0.99) else 0.0
	var mpos := get_local_mouse_position()
	var card_world_r := Rect2(center - half * scale_val, Vector2(cw, ch) * scale_val)
	var ptr_hovered := (not _pointer_is_touch) and (not is_dragging) and (flip_t > 0.95) and card_world_r.has_point(mpos)
	var cursor_tilt := Vector2.ZERO
	var tilt_rot := 0.0
	if ptr_hovered and not reduced_motion:
		cursor_tilt = Vector2(
			clampf((mpos.x - center.x) / maxf(1.0, half.x * scale_val), -1.0, 1.0),
			clampf((mpos.y - center.y) / maxf(1.0, half.y * scale_val), -1.0, 1.0)
		)
		tilt_rot = cursor_tilt.x * 0.032
	var draw_sx := float(proj["scale_x"]) * scale_val
	var draw_sy := scale_val
	var local_rect := Rect2(-half, Vector2(cw, ch))
	var draw_center := center + Vector2(cursor_tilt.x * 3.0, lift_y + cursor_tilt.y * 2.0)
	var edge_w := float(proj["edge_weight"])
	# 侧立区仅画 1–2 逻辑 px 金属边，越过 90° 才显示正面且文字严禁镜像
	if edge_w > 0.72:
		CardDealMotion.draw_thin_metallic_edge(self, _frame_shake + draw_center, rot + tilt_rot, ch, scale_val, edge_w, flash_col, alpha)
		return
	draw_set_transform(_frame_shake + draw_center, rot + tilt_rot, Vector2(draw_sx, draw_sy))
	if not face_up:
		TarotRenderer.draw_card_back(self, local_rect, 0.60 + flip_sin * 0.35, alpha)
	else:
		_draw_card_visual(cid, local_rect, is_sel or ptr_hovered, alpha, compact, can_fuse_board, can_fuse_hand, affordable)
		TarotRenderer.draw_card_holo_foil(self, local_rect, cursor_tilt, global_time + float(abs(cid.hash()) % 11) * 0.37, CardData.is_upgraded_id(cid), ptr_hovered or is_sel, alpha)
		if sheen_t > 0.02:
			TarotRenderer.draw_fade_rule(self, Vector2(0, local_rect.position.y), local_rect.size.x, Color(CardData.COL_UI_PRIMARY, sheen_t * alpha))
		if depth_dim > 0.001:
			draw_rect(local_rect, Color(0.018, 0.014, 0.012, clampf(depth_dim, 0.0, 0.72) * alpha), true)
	draw_set_transform(_frame_shake, 0.0, Vector2.ONE)
	if edge_w > 0.08:
		CardDealMotion.draw_thin_metallic_edge(self, _frame_shake + draw_center, rot + tilt_rot, ch, scale_val, edge_w, flash_col, alpha)

func _known_unit_ids() -> Array[String]:
	var ids: Array[String] = []
	for cell: Vector2i in grid_units.keys():
		var unit_id := CardData.base_card_id(str(grid_units[cell].get("id", "")))
		if CardData.has_card(unit_id) and int(_card_def(unit_id).get("tier", 1)) == 1 and not ids.has(unit_id):
			ids.append(unit_id)
	for pile: Array in [hand, draw_pile, discard_pile]:
		for value in pile:
			var card_id := CardData.base_card_id(str(value))
			if CardData.has_card(card_id) and int(_card_def(card_id).get("type", -1)) == CardData.CardType.UNIT and int(_card_def(card_id).get("tier", 1)) == 1 and not ids.has(card_id):
				ids.append(card_id)
	return ids

func _get_card_radar_badges(cid: String) -> Array[String]:
	var badges: Array[String] = []
	if phase != Phase.CARD_PICK and phase != Phase.WORKSHOP:
		return badges
	if not CardData.has_card(cid):
		return badges
	var cdef := _card_def(cid)
	var ctype := int(cdef.get("type", -1))
	var ctier := int(cdef.get("tier", 1))
	if ctype == CardData.CardType.UNIT and ctier == 1:
		# 优先匹配 5 条神话原典配方（包含双骑士 knight+knight -> 圣殿巨像）
		var mythic_found := ""
		for partner in _known_unit_ids():
			var m_res := CardData.find_fusion(cid, partner)
			if m_res != "" and CardData.CARDS.has(m_res):
				mythic_found = str(CardData.CARDS[m_res].get("name", ""))
				break
		if mythic_found != "":
			badges.append("可合 · %s" % mythic_found)
		else:
			# 其次若场上已有 2★ 守卫，则提示可直接冠位升华 ★★★
			for cell: Vector2i in grid_units.keys():
				if _unit_star(grid_units[cell]) == 2:
					badges.append("可升华 ★★★")
					break
	var synergy := false
	# 精确匹配各法器的真实触发机制，避免误导构筑决策
	if relics.has("hourglass") and ctype == CardData.CardType.TRAP:
		synergy = true
	if relics.has("eye") and (ctype == CardData.CardType.TRAP or cid == "trap_echo"):
		synergy = true
	if relics.has("serpent") and (cid == "fusion_pact" or (ctype == CardData.CardType.UNIT and ctier == 1)):
		synergy = true
	if relics.has("crown") and (cid == "fusion_pact" or (ctype == CardData.CardType.UNIT and ctier >= 2)):
		synergy = true
	if relics.has("keys") and cid in ["chain_fuse", "overload", "trap_echo", "spike_trap"]:
		synergy = true
	if relics.has("chalice") and cid in ["blood_altar", "knight", "gargoyle"]:
		synergy = true
	if synergy:
		badges.append("赐福协同")
	return badges

func _draw_card_radar_badges(rect: Rect2, cid: String, alpha: float) -> void:
	if phase != Phase.WORKSHOP:
		return
	var badges := _get_card_radar_badges(cid)
	if badges.is_empty():
		return
	var y := rect.position.y + 10.0
	for label in badges.slice(0, 2):
		var badge := Rect2(rect.position.x + 41, y, rect.size.x - 44, 26)
		TarotRenderer.draw_gradient_ribbon(self, badge, CardData.COL_UI_SURFACE, CardData.COL_BRASS_LIGHT, alpha)
		_txt_fit(badge.get_center(), label, badge.size.x - 8, 15, Color(CardData.COL_UI_PRIMARY, alpha), 12)
		y += 28

func _draw_play_fly_fx() -> void:
	for fx: Dictionary in play_fly_fx:
		var u := clampf(float(fx["t"]) / maxf(0.01, float(fx["dur"])), 0.0, 1.0)
		var cid: String = fx["id"]
		var mode: String = fx["mode"]
		var from_p: Vector2 = fx["from"]
		var to_p: Vector2 = fx["to"]
		if mode == "unit" or mode == "fusion":
			var e := 1.0 - pow(1.0 - u, 2.4)
			var mid_p := (from_p + to_p) * 0.5 + Vector2(0.0, -78.0 if mode == "fusion" else -58.0)
			var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
			# 让纸牌收进目标格，近距离松手不再凭空画一截粗线。
			var sc := lerpf(0.92, 0.36, e)
			var rot := clampf((from_p.x - to_p.x) * 0.001, -0.18, 0.18) * (1.0 - e)
			var alpha := 1.0 - clampf((u - 0.72) / 0.28, 0.0, 1.0)
			_draw_card_transformed(cid, cur, rot, sc, 1.0, 0.85 if mode == "fusion" else 0.35, true, alpha, true, mode == "fusion", false, true)
		elif mode == "trap":
			var e := 1.0 - pow(1.0 - u, 2.2)
			var mid_p := (from_p + to_p) * 0.5 + Vector2(0.0, -56.0)
			var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
			var sc := lerpf(0.90, 0.46, e)
			# 正面 -> 卡背 3D 横压扣牌翻转（flip_t 从 1.0 翻向 0.0）
			var flip_back := 1.0 - clampf((u - 0.16) / 0.52, 0.0, 1.0)
			var alpha := 1.0 - clampf((u - 0.82) / 0.18, 0.0, 1.0)
			_draw_card_transformed(cid, cur, lerpf(0.0, 0.14, sin(u * PI)), sc, flip_back, 0.0, false, alpha, true, false, false, true)
		elif mode == "spell":
			var enter := clampf(u / 0.34, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - enter, 3.0)
			var cur := from_p.lerp(to_p, e) + Vector2(0.0, -maxf(0.0, u - 0.55) * 40.0)
			var sc := lerpf(1.18, 0.76, e) * (1.0 - 0.45 * smoothstep(0.48, 0.92, u))
			var fade := 1.0 - smoothstep(0.46, 0.84, u)
			if fade > 0.01:
				_draw_card_transformed(cid, cur, 0.0, sc, 1.0, 0.0, false, fade, true, false, false, true)

func _draw_deck_in_fx() -> void:
	for dx: Dictionary in deck_in_fx:
		var u := clampf(float(dx["t"]) / maxf(0.01, float(dx["dur"])), 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var from_p: Vector2 = dx["from"]
		var to_p: Vector2 = dx["to"]
		var mid_p := (from_p + to_p) * 0.5 + Vector2(-60.0, -90.0)
		var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
		var sc := lerpf(1.0, 0.28, e)
		var flip_back := 1.0 - clampf((u - 0.12) / 0.46, 0.0, 1.0)
		var alpha := 1.0 - clampf((u - 0.78) / 0.22, 0.0, 1.0)
		_draw_card_transformed(dx["id"], cur, lerpf(0.0, -0.45, e), sc, flip_back, 0.35 * (1.0 - u), true, alpha, true, false, false, true)

# 悬停/选中/拖拽可融合手牌时，以分段金色牵引线连接手牌与目标石板，并在目标原位
# 浮现旋转虚线星盘环。分段线保留空间感，避免一条生硬的实线压住棋盘内容。
func _draw_fusion_tethers() -> void:
	var idx := drag_hand_idx if is_dragging else selected_hand_idx
	if idx < 0 or idx >= hand.size() or drag_cancel_active:
		return
	var cell := _pick_board_cell(drag_pos, drag_hand_idx) if is_dragging else hover_cell
	if not grid_units.has(cell):
		return
	for target in _get_board_fusion_targets(hand[idx]):
		if target["cell"] != cell:
			continue
		var name_only := str(target["result_name"]).rsplit("·", true, 1)[-1]
		var title := "%s · %d★" % [name_only, 3 if target["is_ascend"] else 2]
		_draw_target_plate(_cell_center(cell), title)
		return

func _draw_target_plate(target: Vector2, title: String) -> void:
	var width := clampf(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 78, 196, 316)
	var y := target.y + 84 if target.y < 450 else target.y - 81
	var x := clampf(target.x, 18 + width * 0.5, VIEW_W - 18 - width * 0.5)
	var rect := Rect2(x - width * 0.5, y - 22, width, 44)
	TarotRenderer.draw_inscription_banner(self, rect)
	_txt_fit(rect.get_center(), title, width - 60, 20, CardData.COL_UI_TEXT, 16)

func _is_hand_dealing(idx: int = -1) -> bool:
	if idx >= 0:
		if idx >= hand_anim.size():
			return false
		var a: Dictionary = hand_anim[idx]
		return float(a.get("deal_delay", 0.0)) > 0.0 or float(a.get("deal_t", 1.0)) < float(a.get("deal_dur", 0.36))
	for a: Dictionary in hand_anim:
		if float(a.get("deal_delay", 0.0)) > 0.0 or float(a.get("deal_t", 1.0)) < float(a.get("deal_dur", 0.36)):
			return true
	return false

func _hand_anim_rect(idx: int) -> Rect2:
	if idx >= 0 and idx < hand_anim.size() and hand_anim[idx].has("pos"):
		var p: Vector2 = hand_anim[idx]["pos"]
		var sc := float(hand_anim[idx].get("scale", _hand_slot_scale(idx)))
		return Rect2(p.x - HAND_CARD_W * sc * 0.5, p.y - HAND_CARD_H * sc * 0.5, HAND_CARD_W * sc, HAND_CARD_H * sc)
	return _hand_card_rect(idx)

func _get_tutorial_guide_info() -> Dictionary:
	if interactive_tutorial_done or phase != Phase.PREP or wave != 1 or tutorial_step >= 3 or codex_open:
		return {}
	if tutorial_step == 0:
		var w_idx := hand.find("wolf")
		if w_idx < 0:
			tutorial_step = 3
			return {}
		var hr := _hand_anim_rect(w_idx)
		return {
			"tip": "拖霜狼入黑曜祭坛",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(Vector2i(1, 3)),
			"rect": hr,
			"hand_idx": w_idx,
		}
	elif tutorial_step == 1:
		var t_idx := hand.find("spike_trap")
		if t_idx < 0 or not grid_units.has(tutorial_first_cell):
			tutorial_step = 2
			return {}
		var hr := _hand_anim_rect(t_idx)
		var road_hint := Vector2i(0, clampi(tutorial_first_cell.y, 1, 4))
		return {
			"tip": "暗牌埋入外环妖道",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(road_hint),
			"rect": hr,
			"hand_idx": t_idx,
		}
	elif tutorial_step == 2:
		var fusion_idx := -1
		var fusion_target_cell := tutorial_first_cell
		for i in range(hand.size()):
			var b_targets := _get_board_fusion_targets(hand[i])
			if not b_targets.is_empty():
				fusion_idx = i
				fusion_target_cell = b_targets[0]["cell"]
				break
		if fusion_idx >= 0:
			var hr := _hand_anim_rect(fusion_idx)
			return {
				"tip": "叠放合体",
				"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
				"to": _cell_center(fusion_target_cell),
				"rect": hr,
				"hand_idx": fusion_idx,
			}
		var wave_rect := _battle_button(BTN_WAVE)
		return {
			"tip": "鸣钟迎敌",
			"from": Vector2(wave_rect.get_center().x, wave_rect.position.y - 54.0),
			"to": Vector2(wave_rect.get_center().x, wave_rect.position.y - 6.0),
			"rect": wave_rect,
			"hand_idx": -1,
		}
	return {}

func _draw_corner_brackets(r: Rect2, arm: float, alpha: float) -> void:
	var a_len := minf(arm, minf(r.size.x, r.size.y) * 0.28)
	var glow_c := Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.24 * alpha)
	var main_c := Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 * alpha)
	var corners := [
		[r.position, Vector2(1.0, 0.0), Vector2(0.0, 1.0)],
		[Vector2(r.end.x, r.position.y), Vector2(-1.0, 0.0), Vector2(0.0, 1.0)],
		[Vector2(r.position.x, r.end.y), Vector2(1.0, 0.0), Vector2(0.0, -1.0)],
		[r.end, Vector2(-1.0, 0.0), Vector2(0.0, -1.0)],
	]
	for item: Array in corners:
		var pt: Vector2 = item[0]
		var dx: Vector2 = item[1]
		var dy: Vector2 = item[2]
		var p1 := pt + dx * a_len
		var p2 := pt + dy * a_len
		draw_line(pt, p1, glow_c, 5.2)
		draw_line(pt, p2, glow_c, 5.2)
		draw_line(pt, p1, main_c, 2.0)
		draw_line(pt, p2, main_c, 2.0)
		TarotRenderer.draw_diamond(self, pt - (dx + dy) * 1.2, 3.3, main_c)

func _draw_tutorial_guide() -> void:
	if guide_fade <= 0.01 or codex_open or inspect_card_id != "" or is_dragging:
		return
	var tut := _get_tutorial_guide_info()
	if tut.is_empty():
		return
	if _is_hand_dealing() or not play_fly_fx.is_empty():
		return
	var highlight_rect: Rect2 = tut["rect"]
	var arrow_from: Vector2 = tut["from"]
	var arrow_to: Vector2 = tut["to"]
	var h_idx := int(tut.get("hand_idx", -1))
	var breath := 0.72 + 0.28 * sin(global_time * 3.0)
	var a_base := guide_fade * breath

	# 1. 源卡牌 / 按钮四角 L 形鎏金雕花角饰（替代生硬整圈亮黄方框）
	if highlight_rect.size.x > 0.0:
		var cr := highlight_rect.grow(5.5 + 2.0 * sin(global_time * 2.8))
		_draw_corner_brackets(cr, 15.0, a_base)

	# 按钮引导阶段：仅做角饰 + 按钮上方悬浮星芒，不拉跨屏弧线
	if h_idx < 0:
		var star_p := Vector2(highlight_rect.get_center().x, highlight_rect.position.y - 18.0 + sin(global_time * 3.4) * 4.0)
		draw_circle(star_p, 13.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 * a_base))
		TarotRenderer.draw_icon_star(self, star_p, 9.5, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.94 * a_base))
		return

	_soft_pool(arrow_to, Vector2(146, 146), Color(CardData.COL_UI_PRIMARY, 0.36 * a_base))
	for k in range(4):
		var angle := float(k) * TAU / 4.0
		draw_arc(arrow_to, 47.0, angle - 0.42, angle + 0.42, 16, Color(CardData.COL_UI_PRIMARY, a_base), 2, true)
	# 3. 无实线空灵高拱贝塞尔星尘弧 + 彗尾星芒光蝶
	if arrow_from.distance_to(arrow_to) <= 80.0:
		return
	var side := 72.0 if arrow_from.x <= arrow_to.x else -72.0
	var mid := (arrow_from + arrow_to) * 0.5 + Vector2(side, -52.0)

	# 9 颗两端自然淡出的悬浮小菱形星尘
	var dust_count := 9
	for k in range(dust_count):
		var u := (float(k) + 0.5) / float(dust_count)
		var env := sin(u * PI)
		var p := arrow_from.lerp(mid, u).lerp(mid.lerp(arrow_to, u), u)
		var p_next := arrow_from.lerp(mid, minf(1.0, u + 0.02)).lerp(mid.lerp(arrow_to, minf(1.0, u + 0.02)), minf(1.0, u + 0.02))
		var tan_v := (p_next - p).normalized()
		var perp := Vector2(-tan_v.y, tan_v.x)
		var mp := p + perp * sin(global_time * 1.9 + float(k) * 1.1) * 3.2
		var tw := 0.64 + 0.36 * sin(global_time * 3.8 + float(k) * 1.7)
		var da := env * tw * guide_fade
		draw_circle(mp, 6.2 * (0.75 + 0.25 * env), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14 * da))
		TarotRenderer.draw_diamond(self, mp, (2.2 + 1.5 * env) * (0.85 + 0.15 * tw), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.74 * da))

	# 1.9 秒周期：0 -> 0.80 缓动飞行 + 5 颗彗尾星屑，0.80 -> 1.0 落点轻涟漪
	var cycle := fmod(global_time / 1.9, 1.0)
	if cycle < 0.80:
		var raw_u := cycle / 0.80
		var wisp_a := clampf(minf(raw_u / 0.14, (1.0 - raw_u) / 0.12), 0.0, 1.0) * guide_fade
		# 5 颗逐级缩小淡化的彗尾星屑
		for j in range(5, 0, -1):
			var tu := raw_u - float(j) * 0.036
			if tu <= 0.0:
				continue
			var te := tu * tu * (3.0 - 2.0 * tu)
			var tp := arrow_from.lerp(mid, te).lerp(mid.lerp(arrow_to, te), te)
			var falloff := 1.0 - float(j) / 5.6
			var ta := wisp_a * falloff * 0.72
			draw_circle(tp, 7.0 * falloff, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ta * 0.28))
			TarotRenderer.draw_diamond(self, tp, 4.6 * falloff, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ta))
		var ease_u := raw_u * raw_u * (3.0 - 2.0 * raw_u)
		var wp := arrow_from.lerp(mid, ease_u).lerp(mid.lerp(arrow_to, ease_u), ease_u)
		draw_circle(wp, 16.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 * wisp_a))
		draw_circle(wp, 9.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.34 * wisp_a))
		TarotRenderer.draw_icon_star(self, wp, 10.8, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.96 * wisp_a))
		draw_circle(wp, 2.5, Color(1.0, 0.97, 0.88, 0.95 * wisp_a))
	else:
		var rk := (cycle - 0.80) / 0.20
		var ra := (1.0 - rk) * 0.78 * guide_fade
		draw_arc(arrow_to, lerpf(14.0, 58.0, rk), 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ra), 1.8)
		for d in range(4):
			var da := float(d) * PI * 0.5 + PI * 0.25
			var dp := arrow_to + Vector2(cos(da), sin(da)) * lerpf(12.0, 42.0, rk)
			TarotRenderer.draw_diamond(self, dp, lerpf(3.4, 1.4, rk), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ra))

func _draw_drag_ghost() -> void:
	if not is_dragging or drag_hand_idx < 0 or drag_hand_idx >= hand.size():
		return
	var cid := hand[drag_hand_idx]
	var cdef := _card_def(cid)
	var drag_ctype := int(cdef["type"])
	var cancel_alpha := 1.0 if drag_cancel_active else 0.0
	if cancel_alpha > 0.0:
		var zone := Rect2(0.0, VIEW_H + _battle_footer_offset() - HAND_CANCEL_ZONE_H, VIEW_W, HAND_CANCEL_ZONE_H)
		draw_rect(zone, Color(CardData.COL_UI_SURFACE.r, CardData.COL_UI_SURFACE.g, CardData.COL_UI_SURFACE.b, 0.92), true)
		draw_line(Vector2(30.0, zone.position.y + 2.0), Vector2(VIEW_W - 30.0, zone.position.y + 2.0), Color(CardData.COL_UI_DANGER.r, CardData.COL_UI_DANGER.g, CardData.COL_UI_DANGER.b, 0.78), 2.2)
		var cancel_pill := Rect2(VIEW_W * 0.5 - 128.0, zone.position.y + 30.0, 256.0, 40.0)
		TarotRenderer.draw_sleek_pill(self, cancel_pill, Color(CardData.COL_UI_SURFACE_ALT.r, CardData.COL_UI_SURFACE_ALT.g, CardData.COL_UI_SURFACE_ALT.b, 0.96), Color(CardData.COL_UI_DANGER.r, CardData.COL_UI_DANGER.g, CardData.COL_UI_DANGER.b, 0.88), 0.96)
		# 收拢箭头提示
		for side: float in [-1.0, 1.0]:
			var ax := VIEW_W * 0.5 + side * 98.0
			var ay := cancel_pill.get_center().y
			draw_polyline(PackedVector2Array([Vector2(ax - 5.0, ay - 3.0), Vector2(ax, ay + 3.0), Vector2(ax + 5.0, ay - 3.0)]), CardData.COL_UI_DANGER, 1.8, true)
		_txt_center(cancel_pill.get_center(), "松手取消出牌", 16, CardData.COL_UI_DANGER)
	if grimoire_fx != null and not drag_cancel_active:
		grimoire_fx.draw_drag_trail(self)

	# 预览与落子 100% 共用 _pick_board_cell(drag_pos, drag_hand_idx)，不跳格
	var aim_cell := _pick_board_cell(drag_pos, drag_hand_idx)
	var use_aim_arc := (not drag_cancel_active) and (
		drag_ctype == CardData.CardType.WEAPON
		or drag_ctype == CardData.CardType.SPELL
		or (drag_ctype == CardData.CardType.UNIT and aim_cell.x >= 0 and grid_units.has(aim_cell))
	)
	if use_aim_arc:
		var anchor_p := Vector2(clampf(drag_pos.x * 0.35 + VIEW_W * 0.325, 160.0, VIEW_W - 160.0), 1024.0)
		var aim_to := _cell_center(aim_cell) if aim_cell.x >= 0 else drag_pos
		var locked := false
		var preview_tip := ""
		var arc_col: Color = cdef.get("color", CardData.COL_GOLD_BRIGHT)
		if aim_cell.x >= 0 and grid_units.has(aim_cell):
			var tu: Dictionary = grid_units[aim_cell]
			if drag_ctype == CardData.CardType.WEAPON:
				var w_list: Array = tu.get("weapons", [])
				if w_list.size() < CardData.MAX_EQUIP_WEAPONS:
					locked = true
					var cur_dmg := int(_unit_stats(tu).get("dmg", 0))
					var after_st := CardData.apply_weapons_to_stats(_unit_stats(tu), [cid])
					preview_tip = "⚔ 攻 %d → %d · %s" % [cur_dmg, int(after_st.get("dmg", cur_dmg)), str(cdef["name"])]
				else:
					preview_tip = "圣器槽已满（%d/%d）" % [w_list.size(), CardData.MAX_EQUIP_WEAPONS]
					arc_col = CardData.COL_WAX_LIGHT
			elif drag_ctype == CardData.CardType.UNIT:
				locked = _unit_star(tu) <= 2
				arc_col = CardData.COL_UI_PRIMARY
		elif drag_ctype == CardData.CardType.SPELL and aim_cell.x >= 0:
			locked = true
			preview_tip = "✦ 施放 · %s" % str(cdef["name"])
		_draw_card_transformed(cid, anchor_p, 0.0, 0.68, 1.0, 0.0, true, 0.92, false, locked, false, true)
		TarotRenderer.draw_targeting_arc(self, anchor_p + Vector2(0.0, -88.0), aim_to, arc_col, global_time, locked)
		if preview_tip != "":
			_draw_target_plate(aim_to, preview_tip)
	else:
		# 手牌虚影位于手指上方 88 px、透明度约 46%，保证手指下方落点始终清晰可见
		var ghost_pos := drag_pos + Vector2(0.0, -88.0)
		var drag_alpha := 0.30 if drag_cancel_active else 0.46
		var drag_tilt := clampf(-drag_velocity.x * 0.0018, -HAND_MAX_DRAG_TILT, HAND_MAX_DRAG_TILT)
		var drag_sc := 0.64 if (aim_cell.x >= 0 and not drag_cancel_active) else 0.74
		_draw_card_transformed(cid, ghost_pos, drag_tilt, drag_sc, 1.0, 0.0, true, drag_alpha, true, false, false, true)

func _draw_unit_inspector() -> void:
	if (phase != Phase.PREP and phase != Phase.BATTLE) or codex_open or is_dragging or selected_hand_idx >= 0:
		return
	if hover_cell.x < 0 or not grid_units.has(hover_cell):
		return
	var u: Dictionary = grid_units[hover_cell]
	if float(u.get("spawn_delay", 0.0)) > 0.0:
		return
	var st := _unit_stats(u)
	var u_star := _unit_star(u)
	var traits_arr: Array = st.get("traits", [])
	var trait_rows := maxi(1, mini(traits_arr.size(), 4))
	var iw := 228.0
	var ih := (190.0 if u_star >= 2 else 166.0) + float(trait_rows) * 32.0
	var cc := _cell_center(hover_cell)
	var ix := (cc.x + 92.0) if hover_cell.x == 0 else (cc.x - 92.0 - iw)
	ix = clampf(ix, 18.0, VIEW_W - iw - 18.0)
	var iy := clampf(cc.y - ih * 0.5, 224.0, 916.0 - ih)
	var ac: Color = st.get("accent", st.get("color", CardData.COL_GOLD_FX))
	TarotRenderer.draw_fusion_inspector(self, font, Rect2(ix, iy, iw, ih), _unit_display_name(u), u_star, _unit_sources_text(u), st, ac, _unit_dmg_mult(u))

func _draw_card_visual(cid: String, rect: Rect2, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool = false, can_fuse_hand: bool = false, affordable: bool = true, crown: bool = false) -> void:
	var data: Dictionary = _card_def(cid)
	var bid := CardData.base_card_id(cid)
	var ctype: int = int(data["type"])
	var sc := rect.size.x / 130.0
	var dim := 1.0 if affordable else 0.62

	var is_unit := (ctype == CardData.CardType.UNIT)
	var is_weapon := (ctype == CardData.CardType.WEAPON)
	var u_tier := int(data.get("tier", 1))
	var frame_path := "res://assets/ui/card_base_t2.png" if (is_unit and u_tier >= 2) else ("res://assets/ui/card_base_t1.png" if is_unit else "res://assets/ui/frame_unit.png")
	if ctype == CardData.CardType.TRAP:
		frame_path = "res://assets/ui/frame_trap.png"
	elif ctype == CardData.CardType.SPELL:
		frame_path = "res://assets/ui/frame_spell.png"
	elif is_weapon:
		# Weapons share the modern blue-black frame treatment so their card art
		# stays within the same graphite-and-gold visual system.
		frame_path = "res://assets/ui/frame_spell.png"
	var frame_tex := TarotRenderer.get_tex(frame_path)
	if frame_tex == null and is_unit:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
	var card_tex: Texture2D = null
	if not is_unit:
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % bid)

	if frame_tex != null:
		var frame_rect := rect.grow_individual(4.0 * sc, 5.0 * sc, 4.0 * sc, 4.0 * sc)
		if (can_fuse_board or can_fuse_hand or is_sel) and not compact:
			_soft_pool(rect.get_center(), rect.size * (1.56 if is_sel else 1.44), Color(1.0, 0.82, 0.38, (0.36 if is_sel else 0.22) * alpha))
			if is_sel:
				_soft_pool(rect.get_center(), rect.size * 1.18, Color(1.0, 0.94, 0.70, 0.28 * alpha))
		if is_sel and not compact:
			# 贴合卡牌真实轮廓的柔和双细金边发光 + 贴边星尘微光粒（去除外扩生硬粗框）
			draw_rect(rect.grow(3.0 * sc), Color(1.0, 0.80, 0.36, 0.24 * alpha), false, 1.8 * sc)
			draw_rect(rect.grow(1.2 * sc), Color(1.0, 0.92, 0.66, 0.85 * alpha), false, 1.5 * sc)
			for sp_i in range(6):
				var fi := float(sp_i)
				var sx := rect.position.x + rect.size.x * (0.10 + fmod(fi * 0.28, 0.82))
				var sy := rect.position.y + (-2.0 if sp_i < 3 else rect.size.y * (0.18 + fmod(fi * 0.31, 0.66)))
				var sr := (2.0 + 1.2 * sin(global_time * 5.2 + fi * 1.9)) * sc
				draw_circle(Vector2(sx, sy), sr * 1.8, Color(1.0, 0.86, 0.44, 0.28 * alpha))
				draw_circle(Vector2(sx, sy), sr * 0.75, Color(1.0, 0.98, 0.86, 0.92 * alpha))
		var sh_rect := frame_rect
		sh_rect.position += Vector2(0.0, 5.5 * sc)
		draw_texture_rect(frame_tex, sh_rect, false, Color(0.0, 0.0, 0.0, 0.56 * alpha))
		var tint_mul := dim * (1.06 if is_sel else 1.0)
		if is_unit:
			var warm_tint := Color(minf(tint_mul * 0.94, 1.02), minf(tint_mul * 0.90, 0.98), minf(tint_mul * 0.84, 0.93), alpha)
			draw_texture_rect(frame_tex, frame_rect, false, warm_tint)
		elif card_tex != null:
			# 暗牌 / 术法 / 5 件圣器武器原画本身即为 2:3 满幅哥特拱门油画！
			# 直接用无损等比 Aspect-Fill 满版铺满整张卡面，彻底消灭 40% 横向拉伸与双拱门套娃！
			var art_tint := Color(minf(tint_mul * 1.05, 1.12), minf(tint_mul * 1.03, 1.10), minf(tint_mul, 1.08), alpha)
			TarotRenderer.draw_tex_aspect_fill(self, card_tex, frame_rect, art_tint, 0.48, 1.01)
		else:
			draw_texture_rect(frame_tex, frame_rect, false, Color(minf(tint_mul * 0.88, 0.96), minf(tint_mul * 0.91, 0.98), minf(tint_mul, 1.02), alpha))

		# Layer 2 & 3: 守卫四层悬浮破框立绘
		if is_unit:
			var phase_seed := float(abs(bid.hash()) % 19) * 0.33
			var bob := sin(global_time * 1.8 + phase_seed) * 1.8
			var unit_tex := TarotRenderer.unit_texture(bid, 3 if crown else u_tier)
			if unit_tex != null:
				var art_source := CardShowcase.portrait_source_rect(unit_tex)
				var tex_aspect := art_source.size.x / maxf(1.0, art_source.size.y)
				var max_h := rect.size.y * 0.675
				var max_w := rect.size.x * 0.95
				var pop_h := minf(max_h, max_w / maxf(0.1, tex_aspect))
				var pop_w := pop_h * tex_aspect
				var pop_r := Rect2(rect.get_center().x - pop_w * 0.5, rect.position.y + rect.size.y * 0.065 + bob, pop_w, pop_h)
				var drop_r := Rect2(pop_r.position + Vector2(2.0 * sc, 3.0 * sc), pop_r.size)
				draw_texture_rect_region(unit_tex, drop_r, art_source, Color(CardData.COL_INK, 0.26 * alpha))
				draw_texture_rect_region(unit_tex, pop_r, art_source, Color(minf(tint_mul, 1.08), minf(tint_mul, 1.08), minf(tint_mul, 1.06), alpha))
			else:
				var hero_c := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.42 + bob)
				var hero_sz := (86.0 if compact else 102.0) * sc
				TarotRenderer.draw_guardian(self, hero_c, bid, u_tier, 0.0, 0.0, hero_sz, 0.0, Vector2.ZERO)
		elif is_weapon and card_tex == null:
			var w_c := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.41 + sin(global_time * 2.4) * 2.4 * sc)
			TarotRenderer.draw_weapon_emblem(self, w_c, bid, 34.0 * sc, alpha)

	else:
		TarotRenderer.draw_ui_panel(self, rect, CardData.COL_UI_SURFACE, CardData.COL_BRASS, alpha)

	# 费用、简称、机制各有固定位置。完整真名留给鉴赏页。
	var in_hand := (phase == Phase.PREP or phase == Phase.BATTLE) and not compact
	var center_x := rect.get_center().x - (23.0 if in_hand and not is_sel and hand.size() >= 5 else (13.0 if in_hand and not is_sel else 0.0))
	var name_y := rect.position.y + rect.size.y * (0.84 if compact else 0.796)
	var label_w := rect.size.x * (0.66 if in_hand and hand.size() >= 5 else (0.74 if in_hand else 0.90))
	var paper := is_unit and u_tier == 1
	var label := str(data["name"]) + (" · 3★" if crown else "")
	var label_size := clampi(roundi(18 * sc), 18, 28)
	var short_text := str(data.get("short", ""))
	var short_size := clampi(roundi(14 * sc), 15, 20)
	var detail_pos := Vector2(center_x, rect.position.y + rect.size.y * 0.902)
	var card_title_f := TarotRenderer.font_display_bold()
	if paper:
		# Leave the printed ivory paper intact and letter it with dark ink.
		var ink := Color(CardData.COL_UI_SURFACE, alpha)
		var wash := Color(CardData.COL_UI_TEXT, alpha * 0.67)
		TarotRenderer.draw_text_outlined(self, card_title_f, Vector2(center_x, name_y), label, label_size, ink, wash, 1.0)
		if not compact:
			TarotRenderer.draw_fade_rule(self, Vector2(center_x, name_y + 0.054 * rect.size.y), label_w * 0.74, Color(CardData.COL_BRASS_DARK, alpha * 0.64))
			TarotRenderer.draw_text_outlined(self, font, detail_pos, short_text, short_size, ink, wash, 0.65)
	else:
		var foot := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.847)
		_soft_pool(foot, Vector2(rect.size.x * 1.12, rect.size.y * 0.38), Color(CardData.COL_INK, 0.93 * alpha))
		TarotRenderer.draw_text_fit(self, card_title_f, Vector2(center_x, name_y), label, label_w, label_size, Color(CardData.COL_UI_PRIMARY, alpha), 15, 0.8)
		if not compact:
			_txt_fit(detail_pos, short_text, label_w, short_size, Color(CardData.COL_UI_TEXT, alpha), 13)
	var radius := clampf(14 * sc, 15, 22)
	var cost_c := rect.position + Vector2.ONE * (radius + 3)
	var rim := CardData.COL_UI_PRIMARY if affordable else CardData.COL_UI_DANGER
	draw_circle(cost_c, radius, Color(CardData.COL_BRASS_DARK, alpha), true, -1, true)
	draw_circle(cost_c, radius - 2, Color(CardData.COL_UI_SURFACE, alpha), true, -1, true)
	draw_arc(cost_c, radius - 1, PI, TAU, 24, Color(rim, alpha), 1.8, true)
	var cost_txt := "融" if u_tier >= 2 and int(data.get("cost", 0)) == 0 else str(data["cost"])
	_txt_center(cost_c, cost_txt, roundi(radius * 1.14), Color(rim, alpha))
	_draw_card_radar_badges(rect, cid, alpha)

func _draw_floater_capsule(center: Vector2, text: String, size: int, alpha: float) -> void:
	var text_w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var h := float(size) + 18.0
	var w := maxf(h + 12.0, text_w + 34.0)
	var rr := Rect2(center.x - w * 0.5, center.y - h * 0.5, w, h)
	TarotRenderer.draw_sleek_pill(_combat_ink, rr, Color(0.11, 0.055, 0.020, 0.88), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.68), alpha)

# 尽量靠近受击者。出生点多人重叠时先用两侧留白，不能排成长串跨到下一行。
func _place_damage_label(point: Vector2, half_size: Vector2, occupied: Array[Rect2]) -> Vector2:
	var size := half_size * 2
	var box := Rect2(point - half_size, size)
	for offset: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT,
			Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, -2), Vector2(0, 2)]:
		box.position = point - half_size + offset * size
		if box.position.y < VfxEngine.BOARD_TOP - 12 or box.end.y > VfxEngine.BOARD_BOTTOM or box.position.x < 4 or box.end.x > VIEW_W - 4:
			continue
		var free := true
		for other: Rect2 in occupied:
			if box.intersects(other):
				free = false
				break
		if free:
			occupied.append(box)
			return box.get_center()
	return Vector2.INF

func _draw_board_effects() -> void:
	var ci := _combat_art
	ci.draw_set_transform(_frame_shake)
	vfx.draw_combat_fx(ci, font, VIEW_W, VIEW_H, _battle_header_y(), false)
	for fx: Dictionary in flip_fx:
		var u := clampf(1.0 - float(fx["t"]) / float(fx["max_t"]), 0.0, 1.0)
		var pos: Vector2 = fx["pos"]
		var turn := smoothstep(0.0, 0.40, u)
		var lift := smoothstep(0.0, 0.34, u)
		var fade := 1.0 - smoothstep(0.59, 1.0, u)
		var raised := pos + Vector2.UP * (lift * 12 + u * u * 8)
		raised.y = clampf(raised.y, VfxEngine.BOARD_TOP + 34 + 25 * lift, VfxEngine.BOARD_BOTTOM - 34 - 25 * lift)
		var face := Vector2(64 + 13 * lift, 60 + 54 * lift) * (0.88 + 0.12 * fade)
		face.x *= maxf(0.035, absf(cos(turn * PI)))
		var r := Rect2(raised - face * 0.5, face)
		if turn < 0.5:
			TarotRenderer.draw_card_back(ci, r)
		else:
			TarotRenderer.draw_trap_card_face(ci, r, fx["id"], fx["roman"], fx["name"], font, fade, fx["chain"])
		var edge := 1.0 - smoothstep(0.0, 0.22, absf(turn - 0.5))
		if edge > 0.01:
			ci.draw_line(raised - Vector2(0, face.y * 0.5), raised + Vector2(0, face.y * 0.5), Color(CardData.COL_UI_PRIMARY, edge), 2.0, true)

# 血条、状态、伤害按此顺序排布，统一位于扭曲及光效之上。
func _draw_enemy_meters(occupied: Array[Rect2]) -> void:
	for e: Dictionary in enemies:
		if not e.dead:
			_draw_one_enemy_meter(e, vfx.pending_visual(e), occupied)
	# A lethal projectile has already retired its gameplay target. Keep its last
	# health reading visible until the sprite is struck, just like a normal hit.
	for shot: Dictionary in vfx.projectiles:
		if shot.terminal:
			_draw_one_enemy_meter(shot.target, shot.before, occupied)

func _draw_one_enemy_meter(e: Dictionary, pending: Dictionary, occupied: Array[Rect2]) -> void:
	var boss: bool = e.kind in ["boss", "boss_final"]
	var at: Vector2 = e.pos + _frame_shake
	var badges := []
	if e.kind == "golem" or (boss and int(pending.get("armor_left", e.get("armor_left", 0))) > 0):
		badges.append("甲")
	if pending.get("freeze", e.freeze) > 0:
		badges.append("冰")
	if e.root > 0:
		badges.append("定")
	if pending.get("poison_t", e.get("poison_t", 0.0)) > 0:
		badges.append("毒")
	if pending.get("vuln", e.vuln) > 1.05:
		badges.append("伤")
	var is_golem: bool = e.kind == "golem"
	var w := 88.0 if boss else (62.0 if is_golem else 54.0)
	var h := 9.5 if boss else (8.5 if is_golem else 7.5)
	var y := minf(at.y + (58 if boss else 35), VfxEngine.BOARD_BOTTOM - (38 if badges else 12))
	var slot := Rect2(roundf(at.x - w * 0.5), roundf(y), w, h)
	var max_hp_f := maxf(1.0, float(e.max_hp))
	var cur_r := clampf(float(pending.get("hp", e.hp)) / max_hp_f, 0.0, 1.0)
	var tr_r := clampf(float(e.get("hp_trail", e.hp)) / max_hp_f, cur_r, 1.0)
	var tier := 2 if boss else (1 if is_golem else 0)
	TarotRenderer.draw_enemy_hp_bar(_combat_ink, slot, cur_r, tr_r, tier, float(pending.get("flash", e.flash)))
	occupied.append(slot.grow_individual(6.0, 4.0, 6.0, 4.0))
	if badges:
		TarotRenderer.draw_enemy_status_badges(_combat_ink, font, at, badges, y + h + 6.0, 3)
		var span := 27.0 * mini(3, badges.size())
		occupied.append(Rect2(at.x - span * 0.5, y + h + 5.0, span, 27))

# The refraction pass must never sample the damage text or the fusion portrait.
func _find_ready_mythic_hint() -> Dictionary:
	for cid: String in hand:
		if int(_card_def(cid).get("type", -1)) != CardData.CardType.UNIT:
			continue
		var targets := _get_board_fusion_targets(cid)
		for ft: Dictionary in targets:
			if bool(ft.get("is_mythic", false)):
				var board_u: Dictionary = grid_units.get(ft["cell"], {})
				return {
					"hand_name": str(_card_def(cid).get("name", "")),
					"board_name": _unit_display_name(board_u),
					"result_name": str(ft.get("result_name", "原典神兽")),
					"cell": ft["cell"],
					"accent": ft.get("accent", CardData.COL_GOLD_BRIGHT),
				}
	return {}

func _draw_combat_ink() -> void:
	# 1. 原典配方微缩提示条（凑齐 1/2 场上 + 1/2 手牌时在祭坛上方亮起共鸣胶囊）
	if (phase == Phase.PREP or phase == Phase.BATTLE) and _find_active_boss().is_empty() and not codex_open and inspect_card_id == "":
		var mhint := _find_ready_mythic_hint()
		if not mhint.is_empty():
			var pulse := 0.72 + 0.28 * sin(global_time * 4.5)
			var h_rect := Rect2(162.0, 168.0, 396.0, 30.0)
			var acc: Color = mhint["accent"]
			TarotRenderer.draw_sleek_pill(_combat_ink, h_rect, Color(0.10, 0.07, 0.04, 0.94), Color(acc.r, acc.g, acc.b, pulse), 0.96)
			var h_txt := "✦ 原典合体就绪：%s + %s → %s" % [str(mhint["board_name"]), str(mhint["hand_name"]), str(mhint["result_name"])]
			TarotRenderer.draw_text_fit(_combat_ink, TarotRenderer.font_display_bold(), h_rect.get_center(), h_txt, h_rect.size.x - 18.0, 13, CardData.COL_GOLD_BRIGHT, 10, 0.6)

	# 2. 拖拽金色命运连线（聚焦当前瞄准的可融合目标：引导连线 + 34–42 px 贴地 4 段 58° 预览环）
	var fate_idx := drag_hand_idx if (is_dragging and drag_hand_idx >= 0) else selected_hand_idx
	if (phase == Phase.PREP or phase == Phase.BATTLE) and fate_idx >= 0 and fate_idx < hand.size() and not drag_cancel_active:
		var f_cid := hand[fate_idx]
		if int(_card_def(f_cid).get("type", -1)) == CardData.CardType.UNIT:
			var src_pt := (drag_pos + Vector2(0.0, -88.0)) if is_dragging else _hand_anim_rect(fate_idx).get_center()
			var focus_cell := _pick_board_cell(drag_pos, drag_hand_idx) if is_dragging else hover_cell
			var f_targets := _get_board_fusion_targets(f_cid)
			var has_focused := false
			for ft: Dictionary in f_targets:
				if ft["cell"] == focus_cell:
					has_focused = true
					break
			for ft: Dictionary in f_targets:
				var dst_cell: Vector2i = ft["cell"]
				var is_locked := (focus_cell == dst_cell)
				if has_focused and not is_locked:
					continue
				var dst_pt := _cell_center(dst_cell)
				var is_m := bool(ft.get("is_mythic", false))
				var f_col: Color = ft.get("accent", CardData.COL_GOLD_BRIGHT) if is_m else CardData.COL_GOLD_FX
				if is_locked or not is_dragging:
					TarotRenderer.draw_targeting_arc(_combat_ink, src_pt, dst_pt, f_col, global_time, is_locked or is_m)
					TarotRenderer.draw_ground_preview_ring(_combat_ink, dst_pt, 40.0 if is_locked else 36.0, f_col, true, global_time, 0.72, 0.96 if is_locked else 0.56)
				if is_locked and not is_m:
					TarotRenderer.draw_kinetic_stamp(_combat_ink, font, dst_pt + Vector2(0.0, -56.0), "★ 冠位升华", 14, Color(0.18, 0.12, 0.05, 0.94), CardData.COL_GOLD_BRIGHT, -0.04, 0.96)

	# 2.5 完美封蜡返灵金箔牵引弧（纯只读视觉反馈，不改灵气值）
	for pf: Dictionary in _perfect_return_fx:
		var u := clampf(float(pf["t"]) / maxf(0.01, float(pf["dur"])), 0.0, 1.0)
		var from_p: Vector2 = pf["from"]
		var to_p: Vector2 = pf["to"]
		var dir := (to_p - from_p)
		var perp := Vector2(-dir.y, dir.x).normalized()
		var ctrl := from_p.lerp(to_p, 0.5) + perp * minf(56.0, dir.length() * 0.12)
		var head := from_p.lerp(ctrl, u).lerp(ctrl.lerp(to_p, u), u)
		var tail_u := maxf(0.0, u - 0.24)
		var tail := from_p.lerp(ctrl, tail_u).lerp(ctrl.lerp(to_p, tail_u), tail_u)
		_combat_ink.draw_line(tail, head, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34 * (1.0 - u * 0.3)), 8.0, true)
		_combat_ink.draw_line(tail, head, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.94), 2.0, true)
		TarotRenderer.draw_diamond(_combat_ink, head, 4.5, Color(1.0, 0.96, 0.80, 0.98))

	# 2.8 局部拒绝阻滞反馈（0–120 ms 原控件 2 道短条纹内收 3 px + 原因胶囊停留 1.2 s）
	if _reject_fx_elapsed < REJECT_FX_DUR and _reject_fx_text != "":
		var fade_a := 1.0 - smoothstep(REJECT_FX_DUR - 0.22, REJECT_FX_DUR, _reject_fx_elapsed)
		TarotRenderer.draw_reject_bars(_combat_ink, _reject_fx_anchor, _reject_fx_half_w, _reject_fx_elapsed, TarotRenderer.DS_WAX_BRIGHT, fade_a)
		var pill_w := clampf(font.get_string_size(_reject_fx_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0, 128.0, 264.0)
		var pill_y := clampf(_reject_fx_anchor.y - 46.0, 174.0, VIEW_H - 138.0)
		var pill_x := clampf(_reject_fx_anchor.x - pill_w * 0.5, 16.0, VIEW_W - pill_w - 16.0)
		var pill_r := Rect2(pill_x, pill_y, pill_w, 30.0)
		TarotRenderer.draw_sleek_pill(_combat_ink, pill_r, Color(0.14, 0.04, 0.04, 0.94), TarotRenderer.DS_WAX_BRIGHT, fade_a)
		TarotRenderer.draw_text_fit(_combat_ink, font, pill_r.get_center(), _reject_fx_text, pill_w - 18.0, 15, Color(0.99, 0.91, 0.84, fade_a), 12, 0.8)

	# 3. 一指连划引爆流光轨迹 + 完美封蜡倾斜印章
	if swipe_detonate_trail.size() >= 2:
		for ti in range(1, swipe_detonate_trail.size()):
			var p0: Vector2 = swipe_detonate_trail[ti - 1]["pos"]
			var p1: Vector2 = swipe_detonate_trail[ti]["pos"]
			var ta := clampf(float(swipe_detonate_trail[ti]["t"]), 0.0, 1.0)
			_combat_ink.draw_line(p0, p1, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, ta * 0.72), 10.0 * ta, true)
			_combat_ink.draw_line(p0, p1, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ta * 0.94), 3.6 * ta, true)
	for st: Dictionary in perfect_seal_stamps:
		var max_t := maxf(0.01, float(st["max_t"]))
		var rem := clampf(float(st["t"]) / max_t, 0.0, 1.0)
		var rise := (1.0 - rem) * 28.0
		TarotRenderer.draw_kinetic_stamp(_combat_ink, font, st["pos"] - Vector2(0.0, rise), str(st["text"]), 17, Color(0.74, 0.17, 0.15, 0.96), CardData.COL_GOLD_BRIGHT, -0.08, minf(1.0, rem * 2.2))

	var compact_ult := is_dragging or selected_hand_idx >= 0 or _is_exit_urgent()
	vfx.draw_combat_notices(_combat_ink, font, VIEW_W, phase == Phase.BATTLE, compact_ult, _closing_wave())
	var occupied: Array[Rect2] = []
	_draw_enemy_meters(occupied)
	# 暗牌的引爆时机必须在首领血条和状态图标上层可读。
	for center in _ready_seal_centers:
		var seal_rect := Rect2(center + _frame_shake - Vector2(31, 14), Vector2(62, 28))
		TarotRenderer.draw_sleek_pill(_combat_ink, seal_rect, Color("381007"), CardData.COL_GOLD_BRIGHT, 0.99)
		TarotRenderer.draw_text_fit(_combat_ink, font, seal_rect.get_center(), "点燃", 54.0, 19, CardData.COL_GOLD_BRIGHT, 14, 0.4)
		occupied.append(seal_rect)
	for i in range(floaters.size() - 1, -1, -1):
		var f := floaters[i]
		if f.has("enemy") and f.age == 0.0 and not vfx.pending_visual(f.enemy).is_empty():
			continue
		var alpha := clampf(float(f["t"]) / 0.28, 0.0, 1.0)
		var col: Color = f["col"]
		var size := int(f["size"])
		var is_num := bool(f.get("is_num", false))
		var damage_kind := str(f.get("damage_kind", ""))
		var age := float(f.get("age", 0.14))
		var pop_t := clampf(age / 0.14, 0.0, 1.0)
		var pop_scale := lerpf(1.09 if is_num else 1.04, 1.0, pop_t * pop_t * (3.0 - 2.0 * pop_t))
		var fpos: Vector2 = f["pos"]
		var half_width := minf(354.0, font.get_string_size(str(f["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, size + 4).x * pop_scale * 0.5 + 12.0)
		fpos.x = clampf(fpos.x, half_width, VIEW_W - half_width)
		fpos.y = maxf(fpos.y, 184.0 + size * 0.6)
		if is_num:
			fpos = _place_damage_label(fpos, Vector2(half_width - 8, (size + 5.0) * 0.5), occupied)
			if not fpos.is_finite():
				continue
		_combat_ink.draw_set_transform(fpos, 0.0, Vector2(pop_scale, pop_scale))
		if is_num:
			var dmg_v := absi(int(str(f["text"]).to_int()))
			var is_big := damage_kind == "chain" or damage_kind == "execute" or dmg_v >= 120 or size >= 28
			var num_base: Color = CardData.COL_UI_DANGER.lerp(CardData.COL_UI_PRIMARY, 0.27) if damage_kind == "chain" or damage_kind == "execute" else (CardData.COL_GOLD_BRIGHT if damage_kind == "crit" or is_big else col)
			var num_col := Color(num_base.r, num_base.g, num_base.b, alpha)
			if is_big and age < 0.26:
				TarotRenderer.draw_icon_star(_combat_ink, Vector2(0, -2), 14.0 * (1.0 - age / 0.26), Color(1.0, 0.92, 0.55, 0.55 * alpha))
			TarotRenderer.draw_text_outlined(_combat_ink, font, Vector2.ZERO, str(f["text"]), size + (2 if is_big else 0), num_col, Color(0.04, 0.015, 0.01, 0.96 * alpha), 2.8 if is_big else 2.2)
		else:
			if size >= 26:
				_draw_floater_capsule(Vector2.ZERO, str(f["text"]), size, alpha)
			var local_col := Color(col.r, col.g, col.b, alpha)
			TarotRenderer.draw_text_outlined(_combat_ink, font, Vector2.ZERO, str(f["text"]), size, local_col, Color(CardData.COL_INK, alpha * 0.78), 1.15)
		_combat_ink.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _setup_title_art() -> void:
	_falloff = GradientTexture2D.new()
	_falloff.width = 128
	_falloff.height = 128
	_falloff.fill = GradientTexture2D.FILL_RADIAL
	_falloff.fill_from = Vector2(0.5, 0.5)
	_falloff.fill_to = Vector2(1.0, 0.5)
	_falloff.gradient = Gradient.new()
	_falloff.gradient.colors = PackedColorArray([Color.WHITE, Color(Color.WHITE, 0.0)])
	_falloff.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	# Restrained mist-white editorial wordmark (Reverse: 1999 x Lord of the Mysteries)
	_wordmark = Label.new()
	_wordmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wordmark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wordmark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wordmark.size = Vector2(VIEW_W, 116)
	_wordmark.text = "第 零 牌 局"
	_wordmark.add_theme_font_override("font", font)
	_wordmark.add_theme_font_size_override("font_size", 76)
	_wordmark.add_theme_color_override("font_color", Color(0.94, 0.93, 0.90, 1.0))
	_wordmark.add_theme_color_override("font_shadow_color", Color(0.03, 0.04, 0.05, 0.76))
	_wordmark.add_theme_constant_override("shadow_offset_y", 4)
	_wordmark.add_theme_constant_override("shadow_outline_size", 6)
	add_child(_wordmark)

func _soft_pool(center: Vector2, size: Vector2, tint: Color) -> void:
	draw_texture_rect(_falloff, Rect2(center - size * 0.5, size), false, tint)

static func _title_ease_out_back(u: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var x := clampf(u, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x

func _title_top_anchor_y() -> float:
	return _hub_top_y() + 10.0

func _title_bottom_anchor_y() -> float:
	return _hub_nav_bottom_y()

func _title_settings_rect() -> Rect2:
	var sz := 74.0
	var gap := 12.0
	var right_x := VIEW_W - 22.0
	return Rect2(right_x - sz * 2.0 - gap, _title_top_anchor_y(), sz, sz)

func _title_mute_rect() -> Rect2:
	var sz := 74.0
	var right_x := VIEW_W - 22.0
	return Rect2(right_x - sz, _title_top_anchor_y(), sz, sz)

func _title_start_tex_rect() -> Rect2:
	var w := 540.0
	var h := 240.0 # title_btn_start_primary 1306x580 (2.25)
	var bot_y := _title_bottom_anchor_y()
	var cy := (bot_y - 256.0) if resume_available else (bot_y - 210.0)
	return Rect2((VIEW_W - w) * 0.5, cy - h * 0.5, w, h)

func _title_start_rect() -> Rect2:
	# 精确覆盖中间羊皮纸主体（贴图高度 y=[75..518]/580），避开四角外扩透明边
	var tr := _title_start_tex_rect()
	return Rect2(tr.position.x + 28.0, tr.position.y + 42.0, tr.size.x - 56.0, 152.0)

func _title_continue_tex_rect() -> Rect2:
	var w := 430.0
	var h := 158.0 # title_btn_continue_strip 1239x455 (2.72)
	var start_tr := _title_start_tex_rect()
	# continue_strip 的深炭黑纸带位于上部 y=[66..266]/455，与主按钮火漆留出自然呼吸间距
	return Rect2((VIEW_W - w) * 0.5, start_tr.end.y - 38.0, w, h)

func _title_continue_rect() -> Rect2:
	if not resume_available:
		return Rect2(-1000.0, -1000.0, 0.0, 0.0)
	var cr := _title_continue_tex_rect()
	return Rect2(cr.position.x + cr.size.x * 0.06, cr.position.y + cr.size.y * 0.14, cr.size.x * 0.88, cr.size.y * 0.46)

func _draw_title_cover_rect(tex: Texture2D, target: Rect2) -> Rect2:
	if tex == null:
		return target
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 1.0 or th <= 1.0:
		return target
	var s := maxf(target.size.x / tw, target.size.y / th)
	var dw := tw * s
	var dh := th * s
	return Rect2(target.get_center().x - dw * 0.5, target.get_center().y - dh * 0.5, dw, dh)

func _draw_title_solid_strip(center: Vector2, min_size: Vector2, rot_rad: float, fill: Color, text: String, f: Font, font_sz: int, text_col: Color, alpha: float = 1.0, pad_x: float = 24.0) -> void:
	var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz).x if (f != null and text != "") else 0.0
	var final_size := Vector2(maxf(min_size.x, tw + pad_x), min_size.y)
	draw_set_transform(center, rot_rad, Vector2.ONE)
	var r := Rect2(-final_size * 0.5, final_size)
	# 硬边实心偏移投影（零细线边框）
	var sh_off := Vector2(3.0, 3.5).rotated(-rot_rad)
	draw_rect(Rect2(r.position + sh_off, r.size), Color(0.03, 0.025, 0.02, 0.88 * alpha), true)
	draw_rect(r, Color(fill.r, fill.g, fill.b, fill.a * alpha), true)
	if f != null and text != "":
		var asc := f.get_ascent(font_sz)
		var tpos := Vector2(-tw * 0.5, asc * 0.34)
		# 加粗实心印刷体（微错 0.6px 增厚字重，绝不使用空心细线描边）
		var tc := Color(text_col.r, text_col.g, text_col.b, text_col.a * alpha)
		draw_string(f, tpos + Vector2(0.6, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, tc)
		draw_string(f, tpos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, tc)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_title_overlay() -> void:
	if _wordmark != null:
		_wordmark.visible = false
		_wordmark.modulate.a = 0.0

	var t_sec := clampf(title_intro_t, 0.0, TITLE_INTRO_SECONDS)
	var anim_t := 0.0 if reduced_motion else global_time
	var bold_f := TarotRenderer.font_display_black()
	if bold_f == null:
		bold_f = TarotRenderer.font_display_bold()
	if bold_f == null:
		bold_f = font
	var latin_f := TarotRenderer.font_latin_caps()
	if latin_f == null:
		latin_f = bold_f

	# 开场分镜进度（1.2s）：背景 -> 牌环/愚者牌 -> 主标题拍贴 -> 按钮/贴纸错峰贴入
	var bg_u := 1.0 if reduced_motion else smoothstep(0.0, 0.35, t_sec)
	var mid_u := 1.0 if reduced_motion else clampf((t_sec - 0.20) / 0.55, 0.0, 1.0)
	var mid_ease := 1.0 if reduced_motion else _title_ease_out_back(mid_u)
	var mid_a := 1.0 if reduced_motion else smoothstep(0.20, 0.45, t_sec)
	var logo_u := 1.0 if reduced_motion else clampf((t_sec - 0.40) / 0.50, 0.0, 1.0)
	var logo_ease := 1.0 if reduced_motion else _title_ease_out_back(logo_u)
	var logo_a := 1.0 if reduced_motion else smoothstep(0.40, 0.62, t_sec)
	var cta_u := 1.0 if reduced_motion else clampf((t_sec - 0.65) / 0.50, 0.0, 1.0)
	var cta_ease := 1.0 if reduced_motion else _title_ease_out_back(cta_u)
	var cta_a := 1.0 if reduced_motion else smoothstep(0.65, 0.88, t_sec)
	var tool_u := 1.0 if reduced_motion else clampf((t_sec - 0.72) / 0.43, 0.0, 1.0)
	var tool_ease := 1.0 if reduced_motion else _title_ease_out_back(tool_u)
	var tool_a := 1.0 if reduced_motion else smoothstep(0.72, 0.92, t_sec)

	# ── Layer 0 — 全屏大教堂祭坛背景（无黑边 Cover 铺满 _screen_rect） ──
	draw_rect(_screen_rect.grow(24.0), Color(0.04, 0.035, 0.045, 1.0), true)
	var bg_cover := _draw_title_cover_rect(TEX_TITLE_BG_ALTAR, _screen_rect.grow(4.0))
	if TEX_TITLE_BG_ALTAR != null:
		draw_texture_rect(TEX_TITLE_BG_ALTAR, bg_cover, false, Color(1.0, 1.0, 1.0, 1.0))
	# 开场 0.00–0.35s 从暗幕柔和淡入亮起
	if bg_u < 0.995:
		draw_rect(_screen_rect.grow(24.0), Color(0.02, 0.018, 0.025, 0.92 * (1.0 - bg_u)), true)

	# 祭坛 5 根蜡烛烛芯暖金光晕（双频正弦叠加模拟烛火跳动，低开销多层半透明圆）
	for ci in range(TITLE_CANDLE_UVS.size()):
		var uv: Vector2 = TITLE_CANDLE_UVS[ci]
		var cpos := bg_cover.position + Vector2(uv.x * bg_cover.size.x, uv.y * bg_cover.size.y)
		var fi := float(ci)
		var flick := 1.0 if reduced_motion else (0.85 + 0.10 * sin(anim_t * 7.3 + fi) + 0.05 * sin(anim_t * 13.1 + fi * 2.0))
		var ca := bg_u * flick
		draw_circle(cpos, 48.0 * flick, Color(1.0, 0.62, 0.18, 0.09 * ca))
		draw_circle(cpos, 26.0 * flick, Color(1.0, 0.78, 0.34, 0.16 * ca))
		draw_circle(cpos, 11.0 * flick, Color(1.0, 0.92, 0.62, 0.24 * ca))

	# ── 布局锚点计算（同时适配 720×1280 与真机异形全面屏） ──
	var top_y := _title_top_anchor_y()
	var bot_safe := _title_bottom_anchor_y()
	var set_r := _title_settings_rect()
	var mute_r := _title_mute_rect()
	var start_tr := _title_start_tex_rect()
	var start_hit := _title_start_rect()
	var cont_tr := _title_continue_tex_rect()
	var logo_w := clampf(minf(VIEW_W, _screen_safe_rect.size.x) * 0.90, 560.0, 668.0)
	var logo_h := logo_w * (577.0 / 1288.0) # 2.23 比例不变形
	var logo_top_y := top_y + 88.0
	var logo_center := Vector2(VIEW_W * 0.5, logo_top_y + logo_h * 0.5)
	var stage_cy := clampf(lerpf(logo_top_y + logo_h + 170.0, start_hit.position.y - 210.0, 0.42), logo_top_y + logo_h + 160.0, start_hit.position.y - 196.0)

	# ── Layer 3（先画后景塔罗牌环，再画居中愚者牌） ──
	var mid_drop := (1.0 - mid_ease) * 40.0
	var mid_sc_base := lerpf(0.88, 1.0, mid_ease)

	# 扇形塔罗牌环（与愚者牌错相 +1.3 rad，水平透视呼吸缩放 + ±1.0° 倾摆）
	var ring_w := 680.0
	var ring_h := ring_w * (610.0 / 1333.0) # 2.19 比例
	var ring_bob := 0.0 if reduced_motion else sin(anim_t * 1.4 + 1.3) * 5.0
	var ring_rot := 0.0 if reduced_motion else sin(anim_t * 0.92 + 1.3) * deg_to_rad(1.0)
	var ring_sx := mid_sc_base * (1.0 if reduced_motion else (1.0 + sin(anim_t * 1.1) * 0.018))
	var ring_sy := mid_sc_base * (1.0 if reduced_motion else (1.0 - sin(anim_t * 1.1) * 0.012))
	var ring_center := Vector2(VIEW_W * 0.5, stage_cy + 46.0 + mid_drop + ring_bob)
	if TEX_TITLE_TAROT_RING != null:
		draw_set_transform(ring_center, ring_rot, Vector2(ring_sx, ring_sy))
		draw_texture_rect(TEX_TITLE_TAROT_RING, Rect2(-ring_w * 0.5, -ring_h * 0.5, ring_w, ring_h), false, Color(1.0, 1.0, 1.0, mid_a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 愚者牌（0 · THE FOOL）居中叠加 + 暖金色呼吸柔光晕 + 待机间歇 Y 轴连翻 2 圈（复用 CardDealMotion 翻牌规范）
	var fool_w := 196.0
	var fool_h := fool_w * (1230.0 / 768.0) # 0.62 比例
	var fool_bob := 0.0 if reduced_motion else sin(anim_t * 1.85) * 9.0
	var fool_rot := 0.0 if reduced_motion else sin(anim_t * 1.15) * deg_to_rad(1.8)
	var fool_yaw_deg := 0.0
	var fool_flip_lift := 0.0
	var fool_flip_sc := 1.0
	var fool_flip_ring_u := 0.0
	var fool_flip_ring_a := 0.0
	var fool_flip_glow_boost := 0.0
	if not reduced_motion and t_sec >= TITLE_INTRO_SECONDS - 0.05:
		# 每 6.8 秒一个待机周期：安静浮动 4.84s -> 0.16s 微蓄势 -> 1.55s 局部 Y 轴连翻 2 整圈（720°先快后慢）-> 0.25s 越线微回正
		var cycle_dur := 6.8
		var cycle_t := fmod(maxf(0.0, anim_t - 1.6), cycle_dur)
		var antic_start := 4.84
		var flip_start := 5.00
		var flip_dur := 1.55
		var settle_dur := 0.25
		if cycle_t >= antic_start and cycle_t < flip_start:
			var au := CardDealMotion.smoothstep01((cycle_t - antic_start) / (flip_start - antic_start))
			fool_rot -= deg_to_rad(5.0) * au
			fool_flip_lift = 6.0 * au
			fool_flip_sc = 1.0 - 0.03 * au
		elif cycle_t >= flip_start and cycle_t < flip_start + flip_dur:
			var fu := clampf((cycle_t - flip_start) / flip_dur, 0.0, 1.0)
			var fe := CardDealMotion.ease_cubic_out(fu)
			var arc := sin(PI * fu)
			fool_yaw_deg = fe * 720.0
			fool_flip_lift = -26.0 * arc
			fool_flip_sc = 1.0 + 0.075 * arc
			fool_rot += deg_to_rad(7.5) * arc
			fool_flip_glow_boost = 0.24 * arc
			if fu >= 0.80:
				fool_flip_ring_u = clampf((fu - 0.80) / 0.20, 0.0, 1.0)
				fool_flip_ring_a = sin(PI * fool_flip_ring_u) * 0.62
		elif cycle_t >= flip_start + flip_dur and cycle_t < flip_start + flip_dur + settle_dur:
			var su := clampf((cycle_t - (flip_start + flip_dur)) / settle_dur, 0.0, 1.0)
			fool_rot += deg_to_rad(-2.6) * sin(PI * su)
			fool_flip_lift = 4.0 * sin(PI * su)
	var fool_center := Vector2(VIEW_W * 0.5, stage_cy - 10.0 + mid_drop + fool_bob + fool_flip_lift)
	var glow_pulse := 1.0 if reduced_motion else (0.90 + 0.14 * sin(anim_t * 2.2) + fool_flip_glow_boost)
	# 牌背多层半透明暖金柔和光晕（低开销纯 draw_circle）
	draw_circle(fool_center, 152.0 * glow_pulse * mid_sc_base, Color(1.0, 0.80, 0.36, 0.08 * mid_a * glow_pulse))
	draw_circle(fool_center, 114.0 * glow_pulse * mid_sc_base, Color(1.0, 0.86, 0.48, 0.14 * mid_a * glow_pulse))
	draw_circle(fool_center, 78.0 * glow_pulse * mid_sc_base, Color(1.0, 0.94, 0.72, 0.16 * mid_a * glow_pulse))
	# 落稳暖金光圈（严格画在牌下，不遮挡画心）
	if fool_flip_ring_a > 0.01:
		CardDealMotion.draw_under_ring(self, fool_center + Vector2(0.0, fool_h * 0.42), fool_flip_ring_u, fool_flip_ring_a * mid_a, CardData.COL_GOLD_BRIGHT)
	if TEX_TITLE_FOOL_CARD != null:
		# 按 CardDealMotion 两轴规范计算局部 Y 轴翻面投影：scale_x 恒为正（严禁文字镜像），越过 90°/270° 切牌背，侧立区绘 1–2px 金属边
		var yaw_mod := fmod(fool_yaw_deg, 360.0)
		var yaw_cos := cos(deg_to_rad(yaw_mod))
		var abs_cos := absf(yaw_cos)
		var fool_face_up := (yaw_cos >= 0.0)
		var fool_sx := maxf(0.015, abs_cos) * mid_sc_base * fool_flip_sc
		var fool_sy := mid_sc_base * fool_flip_sc
		var fool_edge_w := clampf(1.0 - abs_cos / 0.16, 0.0, 1.0)
		var fool_edge_h := fool_h - 32.0
		if fool_edge_w > 0.72:
			CardDealMotion.draw_thin_metallic_edge(self, fool_center, fool_rot, fool_edge_h, fool_sy, fool_edge_w, CardData.COL_GOLD_BRIGHT, mid_a)
		else:
			draw_set_transform(fool_center, fool_rot, Vector2(fool_sx, fool_sy))
			var fool_loc := Rect2(-fool_w * 0.5, -fool_h * 0.5, fool_w, fool_h)
			if fool_face_up:
				# 轻微偏移硬暗影托出卡牌悬浮高度
				draw_texture_rect(TEX_TITLE_FOOL_CARD, Rect2(fool_loc.position + Vector2(4.0, 10.0), fool_loc.size), false, Color(0.0, 0.0, 0.0, 0.44 * mid_a))
				draw_texture_rect(TEX_TITLE_FOOL_CARD, fool_loc, false, Color(1.0, 1.0, 1.0, mid_a))
			else:
				# 向内收齐以匹配愚者牌贴图扣除透明发光余白后的实际卡面尺寸
				var fool_back_loc := fool_loc.grow_individual(-12.0, -16.0, -12.0, -16.0)
				draw_rect(Rect2(fool_back_loc.position + Vector2(4.0, 10.0), fool_back_loc.size), Color(0.0, 0.0, 0.0, 0.36 * mid_a), true)
				TarotRenderer.draw_card_back(self, fool_back_loc, 0.55 + (1.0 - abs_cos) * 0.35, mid_a)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if fool_edge_w > 0.08:
				CardDealMotion.draw_thin_metallic_edge(self, fool_center, fool_rot, fool_edge_h, fool_sy, fool_edge_w, CardData.COL_GOLD_BRIGHT, mid_a)

	# 22 颗暖金色星尘粒子从祭坛底部缓缓螺旋飘升，经过愚者牌周围逐渐淡出（双层 draw_circle）
	if not reduced_motion:
		var altar_y := bg_cover.position.y + bg_cover.size.y * 0.65
		var top_fade_y := stage_cy - 170.0
		for pi in range(22):
			var fp := float(pi)
			var life := fmod(anim_t * (0.11 + fmod(fp * 0.031, 0.09)) + fp * 0.173, 1.0)
			var base_x := VIEW_W * 0.5 + (fmod(fp * 97.0, 440.0) - 220.0)
			var swirl_x := sin(life * TAU * 1.15 + fp * 0.9) * (18.0 + fmod(fp * 11.0, 22.0))
			var px_d := base_x + swirl_x * (0.6 + 0.4 * life)
			var py_d := lerpf(altar_y + 24.0, top_fade_y, life)
			var da := sin(life * PI) * (0.55 + 0.35 * sin(anim_t * 2.8 + fp * 1.7)) * bg_u
			var r_core := 1.4 + fmod(fp * 0.7, 1.6)
			draw_circle(Vector2(px_d, py_d), r_core * 2.8, Color(1.0, 0.80, 0.32, 0.22 * da))
			draw_circle(Vector2(px_d, py_d), r_core, Color(1.0, 0.95, 0.76, 0.86 * da))

	# ── Layer 2 — 上部达达勒索信主标题（整块贴图拍贴砸入 + 纸片微颤） ──
	var logo_idle_rot := 0.0 if reduced_motion else sin(anim_t * 0.95) * deg_to_rad(0.9)
	var logo_idle_sc := 1.0 if reduced_motion else (1.0 + sin(anim_t * 1.6) * 0.008)
	var logo_sc := lerpf(1.14, 1.0, logo_ease) * logo_idle_sc
	if TEX_TITLE_LOGO_RANSOM != null:
		draw_set_transform(logo_center, logo_idle_rot, Vector2(logo_sc, logo_sc))
		# 贴图同形柔和暗影，增强与大教堂穹顶的层次分离
		draw_texture_rect(TEX_TITLE_LOGO_RANSOM, Rect2(-logo_w * 0.5 + 3.0, -logo_h * 0.5 + 10.0, logo_w, logo_h), false, Color(0.0, 0.0, 0.0, 0.52 * logo_a))
		draw_texture_rect(TEX_TITLE_LOGO_RANSOM, Rect2(-logo_w * 0.5, -logo_h * 0.5, logo_w, logo_h), false, Color(1.0, 1.0, 1.0, logo_a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# ── Layer 1 — 右上角胶带贴纸区（贴紧顶部安全区，错相微摇 + 按压反馈） ──
	var tool_slide := Vector2((1.0 - tool_ease) * 32.0, -(1.0 - tool_ease) * 26.0)
	var set_pressed := (_btn_press_id == "title_settings" and _btn_press_active)
	var set_press_off := Vector2(2.0, 2.0) if set_pressed else Vector2.ZERO
	var set_sh_off := Vector2(1.0, 1.0) if set_pressed else Vector2(3.0, 3.0)
	var set_sc := 0.90 if set_pressed else 1.0
	var set_rot := 0.0 if reduced_motion else sin(anim_t * 1.45 + 0.4) * deg_to_rad(1.6)
	if TEX_TITLE_BTN_SETTINGS != null:
		draw_set_transform(set_r.get_center() + tool_slide + set_press_off, set_rot, Vector2(set_sc, set_sc))
		var ls := Rect2(-set_r.size * 0.5, set_r.size)
		draw_texture_rect(TEX_TITLE_BTN_SETTINGS, Rect2(ls.position + set_sh_off, ls.size), false, Color(0.0, 0.0, 0.0, 0.85 * tool_a))
		draw_texture_rect(TEX_TITLE_BTN_SETTINGS, ls, false, Color(1.06, 1.04, 1.0, tool_a) if set_pressed else Color(1.0, 1.0, 1.0, tool_a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var is_muted_now := (sfx != null and sfx.is_muted())
	var mute_pressed := (_btn_press_id == "title_mute" and _btn_press_active)
	var mute_press_off := Vector2(2.0, 2.0) if mute_pressed else Vector2.ZERO
	var mute_sh_off := Vector2(1.0, 1.0) if mute_pressed else Vector2(3.0, 3.0)
	var mute_sc := 0.90 if mute_pressed else 1.0
	var mute_rot := 0.0 if reduced_motion else sin(anim_t * 1.32 + 2.3) * deg_to_rad(1.6)
	if TEX_TITLE_BTN_SOUND != null:
		draw_set_transform(mute_r.get_center() + tool_slide + mute_press_off, mute_rot, Vector2(mute_sc, mute_sc))
		var lmu := Rect2(-mute_r.size * 0.5, mute_r.size)
		draw_texture_rect(TEX_TITLE_BTN_SOUND, Rect2(lmu.position + mute_sh_off, lmu.size), false, Color(0.0, 0.0, 0.0, 0.85 * tool_a))
		var snd_tint := Color(0.72, 0.68, 0.65, tool_a) if is_muted_now else (Color(1.06, 1.04, 1.0, tool_a) if mute_pressed else Color(1.0, 1.0, 1.0, tool_a))
		draw_texture_rect(TEX_TITLE_BTN_SOUND, lmu, false, snd_tint)
		# 静音态严禁画细线斜杠：叠加粗实心朱红色木刻 X 印章斜条（带 3px 屏幕右下硬黑投影）
		if is_muted_now:
			var stamp_c := mute_r.get_center() + tool_slide + mute_press_off
			var bar_r := Rect2(-22.0, -5.0, 44.0, 10.0)
			for x_ang in [deg_to_rad(42.0), deg_to_rad(-42.0)]:
				var tot_rot: float = mute_rot + x_ang
				draw_set_transform(stamp_c, tot_rot, Vector2(mute_sc, mute_sc))
				draw_rect(Rect2(bar_r.position + Vector2(3.0, 3.0).rotated(-tot_rot), bar_r.size), Color(0.04, 0.02, 0.02, 0.90 * tool_a), true)
				draw_rect(bar_r, Color(0.84, 0.14, 0.12, 0.98 * tool_a), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 工具按钮正下方浅米色微倾 (-1.5°) 实心胶带条：VER 0.9 // ISSUE 00（动态撑宽绝不裁切，且右侧不越出安全区）
	var ver_txt := "VER 0.9 // ISSUE 00"
	var ver_tw := latin_f.get_string_size(ver_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x if latin_f != null else 142.0
	var ver_w := maxf(152.0, ver_tw + 26.0)
	var ver_cx := minf((set_r.position.x + mute_r.end.x) * 0.5, _screen_safe_rect.end.x - ver_w * 0.5 - 10.0)
	var ver_c := Vector2(ver_cx, mute_r.end.y + 15.0) + tool_slide
	_draw_title_solid_strip(ver_c, Vector2(ver_w, 24.0), deg_to_rad(-1.5), Color(0.92, 0.87, 0.74, 0.98), ver_txt, latin_f, 13, Color(0.11, 0.09, 0.08, 1.0), tool_a, 26.0)

	# ── Layer 4 — 祭坛底部 CTA 交互区 ──
	var cta_drop := (1.0 - cta_ease) * 44.0
	var start_pressed := (_btn_press_id == "title_start" and _btn_press_active and _btn_press_rect == start_hit)
	var start_breath := 1.0 if reduced_motion else (1.0 + sin(anim_t * 2.4) * 0.014)
	var start_sc := 0.94 if start_pressed else start_breath
	var start_off := Vector2(3.0, 3.0) if start_pressed else Vector2.ZERO
	var start_sh_off := Vector2(1.0, 1.0) if start_pressed else Vector2(5.0, 7.0)
	if TEX_TITLE_BTN_START != null:
		draw_set_transform(start_tr.get_center() + Vector2(0.0, cta_drop) + start_off, 0.0, Vector2(start_sc, start_sc))
		var lst := Rect2(-start_tr.size * 0.5, start_tr.size)
		draw_texture_rect(TEX_TITLE_BTN_START, Rect2(lst.position + start_sh_off, lst.size), false, Color(0.0, 0.0, 0.0, 0.72 * cta_a))
		var start_tint := Color(1.08, 1.06, 1.02, cta_a) if start_pressed else Color(1.0, 1.0, 1.0, cta_a)
		draw_texture_rect(TEX_TITLE_BTN_START, lst, false, start_tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 继续牌局条（仅 resume_available == true 时显示，文字居中落在黑纸带 cy=0.365 处）
	if resume_available:
		var cont_pressed := (_btn_press_id == "title_continue" and _btn_press_active)
		var cont_sc := 0.94 if cont_pressed else 1.0
		var cont_off := Vector2(3.0, 3.0) if cont_pressed else Vector2.ZERO
		var cont_sh_off := Vector2(1.0, 1.0) if cont_pressed else Vector2(4.0, 6.0)
		var cont_drop := cta_drop * 1.12
		if TEX_TITLE_BTN_CONTINUE != null:
			draw_set_transform(cont_tr.get_center() + Vector2(0.0, cont_drop) + cont_off, 0.0, Vector2(cont_sc, cont_sc))
			var lct := Rect2(-cont_tr.size * 0.5, cont_tr.size)
			draw_texture_rect(TEX_TITLE_BTN_CONTINUE, Rect2(lct.position + cont_sh_off, lct.size), false, Color(0.0, 0.0, 0.0, 0.74 * cta_a))
			var cont_tint := Color(1.08, 1.06, 1.02, cta_a) if cont_pressed else Color(1.0, 1.0, 1.0, cta_a)
			draw_texture_rect(TEX_TITLE_BTN_CONTINUE, lct, false, cont_tint)
			# 在深炭黑撕纸带正中央绘制加粗米白实心字 + 硬黑偏移投影（零细线字）
			var cont_txt := "继续牌局 · 第%d波" % resume_wave
			var c_txt_c := Vector2(lct.position.x + cont_tr.size.x * 0.496, lct.position.y + cont_tr.size.y * 0.375)
			var c_fsz := 24
			while c_fsz > 20 and bold_f.get_string_size(cont_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, c_fsz).x > cont_tr.size.x * 0.74:
				c_fsz -= 1
			var ctw := bold_f.get_string_size(cont_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, c_fsz).x
			var casc := bold_f.get_ascent(c_fsz)
			var tpos := Vector2(c_txt_c.x - ctw * 0.5, c_txt_c.y + casc * 0.34)
			draw_string(bold_f, tpos + Vector2(2.0, 2.5), cont_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, c_fsz, Color(0.02, 0.015, 0.015, 0.96 * cta_a))
			draw_string(bold_f, tpos + Vector2(0.5, 0.0), cont_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, c_fsz, Color(0.95, 0.91, 0.80, cta_a))
			draw_string(bold_f, tpos, cont_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, c_fsz, Color(0.95, 0.91, 0.80, cta_a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 底部提示条（微倾浅米色实心纸带 + 加粗深黑实心字 — PRESS ANYWHERE TO START —）
	var prompt_pulse := 1.0 if reduced_motion else (0.88 + 0.12 * sin(anim_t * 2.2))
	var prompt_c := Vector2(VIEW_W * 0.5, bot_safe - 36.0 + cta_drop * 0.45)
	_draw_title_solid_strip(prompt_c, Vector2(316.0, 26.0), deg_to_rad(-0.8), Color(0.92, 0.87, 0.74, 0.98), "— PRESS ANYWHERE TO START —", latin_f, 13, Color(0.10, 0.08, 0.07, 1.0), cta_a * prompt_pulse, 28.0)

func _draw_engraved_divider(x0: float, x1: float, y: float, alpha: float = 0.48, with_wax: bool = false) -> void:
	var mx := (x0 + x1) * 0.5
	var col := Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, alpha)
	draw_line(Vector2(x0, y), Vector2(mx - 16.0, y), col, 1.2)
	draw_line(Vector2(mx + 16.0, y), Vector2(x1, y), col, 1.2)
	if with_wax:
		TarotRenderer.draw_wax_seal(self, Vector2(mx, y), 6.2)
	else:
		TarotRenderer.draw_diamond(self, Vector2(mx, y), 4.5, col)

func _draw_modal_tablet(rect: Rect2) -> void:
	# 深色柔影托底 + 手工雕刻青石黄铜石碑底图（彻底告别 AI 线框套盒感）
	var sh := rect.grow(8.0)
	sh.position += Vector2(0.0, 10.0)
	draw_rect(sh, Color(0.0, 0.0, 0.0, 0.58), true)
	var mtex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if mtex != null:
		draw_texture_rect(mtex, rect, false)
	else:
		TarotRenderer.draw_ornate_panel(self, rect, Color("231E18"), Color("14110E"), CardData.COL_GOLD_FX, true)

func _draw_codex_overlay() -> void:
	var open_u := clampf(codex_open_t, 0.0, 1.0)
	var ease_u := 1.0 - pow(1.0 - open_u, 3.0)
	draw_rect(_screen_rect, Color(CardData.COL_UI_SURFACE.r, CardData.COL_UI_SURFACE.g, CardData.COL_UI_SURFACE.b, 0.80 * ease_u), true)
	var cc := CODEX_RECT.get_center()
	var sc := lerpf(0.965, 1.0, ease_u)
	var drift_y := lerpf(14.0, 0.0, ease_u)
	draw_set_transform(cc - cc * sc + Vector2(0.0, drift_y), 0.0, Vector2(sc, sc))
	_draw_modal_tablet(CODEX_RECT)

	# 严格对齐石碑内框安全区（避开左右卷草边框、顶部火漆印与底部花纹）
	var inner_l := CODEX_RECT.position.x + 106.0
	var inner_r := CODEX_RECT.end.x - 106.0
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 150.0), "缄 默 典 籍", 28, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, CODEX_RECT.position.y + 194.0, 0.52, false)

	var recipes := CardData.FUSIONS
	var row_start_y := CODEX_RECT.position.y + 230.0
	var row_step := 66.0
	for idx in range(recipes.size()):
		var rec: Dictionary = recipes[idx]
		# 内容按阅读顺序错峰落位，避免五行同时“闪现”。
		var row_u := clampf((open_u - float(idx) * 0.055) / 0.48, 0.0, 1.0)
		var row_e := row_u * row_u * (3.0 - 2.0 * row_u)
		var row_alpha := 0.18 + 0.82 * row_e
		var cy := row_start_y + float(idx) * row_step + lerpf(12.0, 0.0, row_e)
		if idx == hover_codex_idx or (_recipe_inspect_active and not _recipe_inspect_from_menu and _recipe_inspect_row == idx):
			_soft_pool(Vector2(360, cy), Vector2(inner_r - inner_l, 80), Color(CardData.COL_BRASS, 0.28))
		if _recipe_inspect_active and not _recipe_inspect_from_menu and _recipe_inspect_row == idx:
			var ru_c := clampf(_recipe_inspect_t / 0.20, 0.0, 1.0)
			draw_line(Vector2(160.0, cy + 16.0), Vector2(328.0, cy + 16.0), Color(CardData.COL_GOLD_BRIGHT, 0.90), 2.0, true)
			if ru_c >= 0.45:
				draw_circle(Vector2(lerpf(360.0, 476.0, clampf((ru_c - 0.45) / 0.55, 0.0, 1.0)), cy), 5.5, CardData.COL_GOLD_BRIGHT)
		elif _recipe_return_row == idx and _recipe_return_t > 0.0:
			var ra_c := clampf(_recipe_return_t / 0.22, 0.0, 1.0)
			draw_rect(Rect2(inner_l - 2.0, cy - 28.0, inner_r - inner_l + 4.0, 56.0), Color(CardData.COL_GOLD_BRIGHT, ra_c * 0.72), false, 2.0)
		var sources := "%s × %s" % [CardData.CARDS[rec.a].name, CardData.CARDS[rec.b].name]
		_txt_fit(Vector2(245, cy), sources, 184, 20, Color(CardData.COL_UI_TEXT, row_alpha), 16)
		TarotRenderer.draw_diamond(self, Vector2(360, cy), 4, Color(CardData.COL_BRASS_LIGHT, row_alpha))
		_txt_fit(Vector2(476, cy), CardData.CARDS[rec.result].name, 174, 22, Color(CardData.COL_UI_PRIMARY, row_alpha), 18)
		if idx < recipes.size() - 1:
			draw_line(Vector2(inner_l + 8.0, cy + 33.0), Vector2(inner_r - 8.0, cy + 33.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.26 * row_alpha), 1.0)

	# 翻牌连锁倍率：居中对称 4 枚星轨圆章
	var sec_y := CODEX_RECT.position.y + 544.0
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, sec_y, 0.52, true)
	_txt_center(Vector2(VIEW_W * 0.5, sec_y + 26.0), "连锁倍率", 17, CardData.COL_GOLD_BRIGHT)
	var ribbon_y := sec_y + 72.0
	var cx := VIEW_W * 0.5
	var node_xs := [cx - 156.0, cx - 52.0, cx + 52.0, cx + 156.0]
	var tiers := [["×1", "1.0倍"], ["×2", "1.5倍"], ["×3", "2.0倍"], ["×4+", "2.5倍+"]]
	draw_line(Vector2(node_xs[0], ribbon_y), Vector2(node_xs[3], ribbon_y), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.55), 2.0)
	draw_line(Vector2(node_xs[1], ribbon_y), Vector2(node_xs[3], ribbon_y), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.65), 1.5)
	for k in range(tiers.size()):
		var nc := Vector2(node_xs[k], ribbon_y)
		var fill_c := Color("3A1311") if k >= 2 else (Color("2A1B12") if k == 1 else Color("1C1916"))
		var rim_c := CardData.COL_GOLD_BRIGHT if k >= 2 else CardData.COL_BRASS_LIGHT
		draw_circle(nc, 23.0, fill_c)
		draw_arc(nc, 23.0, 0.0, TAU, 28, rim_c, 2.2 if k >= 2 else 1.5)
		if k >= 2:
			draw_arc(nc, 27.0, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.35), 1.2)
		_txt_center(nc, tiers[k][0], 15, CardData.COL_GOLD_BRIGHT)
		_txt_center(nc + Vector2(0.0, 34.0), tiers[k][1], 13, CardData.COL_GOLD_FX if k >= 2 else CardData.COL_IVORY_LIGHT)

	_txt_center(Vector2(360, ribbon_y + 87), "任意一星守卫可融合 · 二星再融可升华", 17, CardData.COL_UI_TEXT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_card_pick_overlay() -> void:
	# 1:1 商业级「战后择牌 · DRAFT」（对齐 09_card_pick_and_relic_draft.png）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font
	if f_caps == null:
		f_caps = font

	# 暖透暗幕保留教堂彩窗与烛光氛围，避免大面积死黑
	draw_rect(_screen_rect, Color(0.028, 0.018, 0.020, 0.44), true)
	_soft_pool(Vector2(360.0, 320.0), Vector2(560.0, 440.0), Color(0.98, 0.76, 0.40, 0.22))
	_soft_pool(Vector2(96.0, 740.0), Vector2(360.0, 340.0), Color(1.0, 0.64, 0.24, 0.20))
	_soft_pool(Vector2(624.0, 740.0), Vector2(360.0, 340.0), Color(1.0, 0.64, 0.24, 0.20))
	_soft_pool(Vector2(360.0, 620.0), Vector2(700.0, 580.0), Color(TarotRenderer.DS_GILDED, 0.16))
	if _card_pick_frame_overlay != null:
		if _card_pick_frame_overlay.texture == null:
			_card_pick_frame_overlay.texture = TarotRenderer.get_tex("res://assets/ui/ui_zine_corner_frame_overlay.png")
		_card_pick_frame_overlay.visible = (not menu_open and inspect_card_id == "")

	# 顶部暗血红网点撕纸横幅贴图（自带左低右高倾角与毛边纤维，左右适度出血无白边）
	var ribbon_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_red_ribbon_banner.png")
	var ribbon_r := Rect2(-26.0, 108.0, VIEW_W + 52.0, 180.0)
	if ribbon_tex != null:
		draw_texture_rect(ribbon_tex, Rect2(ribbon_r.position + Vector2(0.0, 10.0), ribbon_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(ribbon_tex, ribbon_r, false, Color.WHITE)
	else:
		draw_set_transform(Vector2(360.0, 206.0), -0.055, Vector2.ONE)
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-420.0, -37.0, 840.0, 74.0), Color(0.92, 0.88, 0.80, 0.85), Color(0.28, 0.20, 0.14, 0.22), 19, 8.4, Vector2(0.0, 8.0), 1.0, false)
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-416.0, -33.0, 832.0, 66.0), Color(0.58, 0.10, 0.11, 0.96), Color(0.86, 0.68, 0.36, 0.28), 23, 7.6, Vector2(0.0, 2.5), 1.0, false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 4字反色错落 Zine 主标题「战后择牌」（放大 ~44%、强交替倾角、粗重字重）+ 美纹胶带 + DRAFT 斜签
	TarotRenderer.draw_zine_ransom_title(self, Vector2(334.0, 178.0), ["战", "后", "择", "牌"], 78, 122.0, 67, [false, true, false, true], 1.0, 0.135, 9.0, 1.4)
	TarotRenderer.draw_masking_tape(self, Vector2(114.0, 118.0), Vector2(76.0, 20.0), -0.56, 0.80, Color(0.86, 0.80, 0.68, 0.92))
	var draft_c := Vector2(578.0, 232.0)
	draw_set_transform(draft_c, -0.075, Vector2.ONE)
	var draft_r := Rect2(-64.0, -23.0, 128.0, 46.0)
	TarotRenderer.draw_torn_paper_rect(self, draft_r, Color(0.93, 0.89, 0.80, 0.98), Color(0.42, 0.32, 0.20, 0.65), 83, 2.8, Vector2(2.0, 4.0), 1.0, false)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, "DRAFT", 110.0, 28, TarotRenderer.DS_INK_DARK, 16, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 毛边羊皮副标题纸条（与主标题拉开呼吸层次）+ 醒目白底黑字 WAVE X CLEAR 剪报贴纸
	var sub_r := Rect2(116.0, 278.0, 488.0, 48.0)
	TarotRenderer.draw_torn_paper_rect(self, sub_r, Color(0.92, 0.87, 0.77, 0.97), Color(0.48, 0.36, 0.20, 0.68), 49, 3.4, Vector2(2.0, 4.0), 1.0, false)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, sub_r.get_center(), "三选一纳入牌库 · 下波优先抽到", sub_r.size.x - 28.0, 23, TarotRenderer.DS_INK_DARK, 13, 0.0)
	var wave_c := Vector2(548.0, 342.0)
	draw_set_transform(wave_c, -0.04, Vector2.ONE)
	var wr := Rect2(-76.0, -17.0, 152.0, 34.0)
	TarotRenderer.draw_torn_paper_rect(self, wr, Color(0.95, 0.93, 0.88, 0.99), Color(0.18, 0.14, 0.10, 0.55), 112, 3.2, Vector2(3.0, 5.0), 1.0, false)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, 1.0), "WAVE %d CLEAR" % maxi(1, wave), 134.0, 15, Color(0.06, 0.05, 0.04, 1.0), 10, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var total := card_choices.size()
	var draw_order: Array[int] = []
	if total == 3:
		draw_order = [0, 2, 1]
		if hover_pick_idx >= 0 and hover_pick_idx < total and hover_pick_idx != 1:
			draw_order.erase(hover_pick_idx)
			draw_order.append(hover_pick_idx)
	else:
		for oi in range(total):
			draw_order.append(oi)
	var plaque_y := 806.0
	var deck_origin := Vector2(VIEW_W * 0.5, 790.0)
	for i in draw_order:
		var cid := card_choices[i]
		var rect := _pick_card_rect(i, total)
		var anim: Dictionary = card_pick_anim[i] if i < card_pick_anim.size() else {"delay": 0.0, "t": 0.48, "dur": 0.48, "flip_t": 1.0, "yaw_deg": 180.0, "sheen_t": 0.0}
		if float(anim.get("delay", 0.0)) > 0.0 and not _card_pick_committing and not _card_pick_skipping:
			continue
		var is_h := (i == hover_pick_idx) and _is_pick_card_settled(i)
		var is_mid := (total == 3 and i == 1)
		var fan_rot := 0.0
		if total == 3:
			fan_rot = -0.070 if i == 0 else (0.070 if i == 2 else 0.0)
		# E 节「战后揭牌」：复用 480 ms 单张 + 140 ms 错峰，错开过 90° 侧面
		var pose := CardDealMotion.eval_card_pick_reveal_pose(i, deck_origin, rect.get_center(), fan_rot, float(anim.get("t", 0.48)), float(anim.get("dur", 0.48)), reduced_motion)
		var card_center: Vector2 = Vector2(pose["pos"])
		var draw_rot := float(pose["z_rot"])
		var draw_sc := (rect.size.x / HAND_CARD_W) * float(pose["scale"])
		var card_alpha := float(pose["alpha"])
		var yaw_deg := float(pose["yaw_deg"])
		var ft := yaw_deg / 180.0
		var st := float(anim.get("sheen_t", 0.0))
		var note_alpha := 1.0
		# 按压抬高 10 px（移出 12 px 自动取消）
		if _btn_press_id == "pick_card_%d" % i and _btn_press_active:
			card_center.y -= 10.0 * CardDealMotion.ease_quad_out(_btn_press_t)
		# 择一入库（0–470 ms）：选中卡背沿左下弧线飞向牌库（缩至 22% 宽），其余两张纸签收后
		if _card_pick_committing:
			if i == _card_pick_chosen_idx:
				var ct_ms := _card_pick_commit_t * 1000.0
				if ct_ms >= 210.0:
					var fly_u := clampf((ct_ms - 210.0) / 200.0, 0.0, 1.0)
					var fly_e := CardDealMotion.ease_cubic_out(fly_u)
					var mid_p := _card_pick_commit_from.lerp(_card_pick_commit_to, 0.5) + Vector2(-72.0, -64.0)
					card_center = _card_pick_commit_from.lerp(mid_p, fly_e).lerp(mid_p.lerp(_card_pick_commit_to, fly_e), fly_e)
					draw_sc = lerpf(rect.size.x / HAND_CARD_W, (rect.size.x * 0.22) / HAND_CARD_W, fly_e)
					ft = maxf(0.0, 1.0 - clampf((ct_ms - 180.0) / 140.0, 0.0, 1.0)) # 翻回牌背飞入牌库
					draw_rot = lerpf(fan_rot, -0.42, fly_e)
					card_alpha = 1.0 - clampf((ct_ms - 400.0) / 70.0, 0.0, 1.0)
					note_alpha = 0.0
				else:
					card_center.y -= 10.0
					note_alpha = 1.0 - clampf((ct_ms - 110.0) / 100.0, 0.0, 1.0)
			else:
				var fade_other := 1.0 - clampf((_card_pick_commit_t - 0.11) / 0.12, 0.0, 1.0)
				note_alpha = fade_other
				card_alpha *= lerpf(0.35, 1.0, fade_other)
		elif _card_pick_skipping:
			card_alpha *= 1.0 - clampf(_card_pick_skip_t / 0.22, 0.0, 1.0)
			note_alpha = card_alpha
		# 牌下光圈
		if not reduced_motion and float(pose.get("ring_alpha", 0.0)) > 0.01:
			CardDealMotion.draw_under_ring(self, card_center + Vector2(0.0, rect.size.y * 0.44), float(pose.get("ring_u", 1.0)), float(pose.get("ring_alpha", 0.0)), CardData.COL_GOLD_BRIGHT)
		# 强化主次重心：中卡或悬停态叠加暖金外发光晕
		if (is_h or is_mid) and ft > 0.5 and not _card_pick_committing and not _card_pick_skipping:
			_soft_pool(card_center, rect.size * (2.10 if is_h else 1.95), Color(1.0, 0.76, 0.24, (0.46 if is_h else 0.36) * card_alpha))
			_soft_pool(card_center, rect.size * (1.52 if is_h else 1.46), Color(1.0, 0.88, 0.46, (0.42 if is_h else 0.34) * card_alpha))
			draw_set_transform(card_center, draw_rot, Vector2.ONE)
			draw_rect(Rect2(-rect.size * 0.5 - Vector2(6.5, 6.5), rect.size + Vector2(13.0, 13.0)), Color(1.0, 0.86, 0.38, (0.42 if is_h else 0.32) * card_alpha), false, 3.2)
			draw_rect(Rect2(-rect.size * 0.5 - Vector2(2.2, 2.2), rect.size + Vector2(4.4, 4.4)), Color(1.0, 0.95, 0.72, (0.86 if is_h else 0.72) * card_alpha), false, 2.2)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_set_transform(card_center + Vector2(3.0, 14.0), draw_rot, Vector2(maxf(0.15, absf(cos(ft * PI))), 1.0))
		draw_rect(Rect2(-rect.size * 0.5, rect.size), Color(0.0, 0.0, 0.0, 0.52 * card_alpha), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_card_transformed(cid, card_center, draw_rot, draw_sc, ft, st, is_h, card_alpha, false, false, false, true, TarotRenderer.DS_GILDED_TEXT)
		# 右上角美纹胶带固定中卡
		if is_mid and ft > 0.5 and note_alpha > 0.05:
			TarotRenderer.draw_masking_tape(self, rect.position + Vector2(rect.size.x - 16.0, 18.0), Vector2(46.0, 12.0), 0.72, 0.72 * note_alpha, Color(0.86, 0.80, 0.68, 0.86))

		if ft >= 0.5 and note_alpha > 0.05:
			var cdef := _card_def(cid)
			var ctype := int(cdef.get("type", -1))
			var type_label := "守卫"
			var pill_rim := Color("7AA7D9")
			var pill_hdr_col := Color("C6E2FF")
			if ctype == CardData.CardType.TRAP:
				type_label = "陷阱"
				pill_rim = Color("E0635E")
				pill_hdr_col = Color("FFB5AE")
			elif ctype == CardData.CardType.SPELL:
				type_label = "术法"
				pill_rim = Color("A894EE")
				pill_hdr_col = Color("DDD4FF")

			var sub := ""
			var badge_txt := ""
			var badge_kind := "tape" # tape / crimson / seal
			match cid:
				"owl":
					sub = "星界先知 · 远程协同"
					badge_txt = "可合体→先知"
				"wolf":
					sub = "霜冷撕咬 · 冰霜减速"
					badge_txt = "可合体→天鹰"
				"eagle":
					sub = "连锁闪电 · 疾风突袭"
					badge_txt = "可合体→天鹰"
				"knight":
					sub = "圣盾护阵 · →圣殿巨像"
					badge_txt = "可合体→巨像"
				"stag":
					sub = "灵光指引 · →星界先知"
					badge_txt = "可合体→先知"
				"scorpion":
					sub = "剧毒蚀甲 · →多头蛇"
					badge_txt = "可合体→毒蛇"
				"gargoyle":
					sub = "重击破甲 · →炽天使"
					badge_txt = "可合体→天使"
				"chain_fuse":
					sub = "连锁爆破 · 致命连环"
					badge_txt = "连爆核心!"
					badge_kind = "crimson"
				"spike_trap": sub = "定身2s · 易伤35%"
				"eclipse_mirror": sub = "半血击退 · 暗影重伤"
				"chalice_doom": sub = "击杀引爆 · 区域殉爆"
				"blood_altar": sub = "伤敌回心 · +150道心"
				"time_snare": sub = "广域定身 · 易伤减速"
				"mirror_curse": sub = "当前生命 · 22%反噬"
				"fusion_pact":
					sub = "瞬发合体 · 双守卫融合"
					badge_txt = "瞬发合体!"
					badge_kind = "crimson"
				"draw_tome":
					sub = "星穹过牌 · 资源检索"
					badge_txt = "立刻\n抽2张"
					badge_kind = "seal"
				"overload": sub = "连锁增幅 · +0.5倍率"
				"soul_harvest": sub = "全屏85伤 · 斩杀回灵"
				"trap_echo": sub = "空格自动 · 双重埋牌"
				_: sub = str(cdef.get("short", ""))

			# 卡牌边缘专属协同贴纸（置于费用数字外侧，绝不遮挡左上灵气角标）
			if badge_txt != "":
				if badge_kind == "seal":
					var sc := Vector2(rect.end.x - 16.0, rect.position.y + rect.size.y * 0.62)
					draw_circle(sc + Vector2(2.0, 4.0), 36.0, Color(0.0, 0.0, 0.0, 0.48))
					draw_circle(sc, 35.0, Color(0.46, 0.36, 0.19, 0.98))
					draw_circle(sc, 31.0, Color(0.84, 0.72, 0.46, 0.96))
					draw_circle(sc, 27.0, Color(0.62, 0.50, 0.27, 0.94))
					draw_arc(sc, 31.5, 0.0, TAU, 28, Color(0.98, 0.90, 0.66, 0.90), 1.6, true)
					var lines := badge_txt.split("\n")
					if lines.size() >= 2:
						TarotRenderer.draw_text_heavy_fit(self, f_black, sc + Vector2(0.0, -9.0), lines[0], 54.0, 15, TarotRenderer.DS_INK_DARK, 11, 0.0)
						TarotRenderer.draw_text_heavy_fit(self, f_black, sc + Vector2(0.0, 10.0), lines[1], 56.0, 15, TarotRenderer.DS_INK_DARK, 11, 0.0)
					else:
						TarotRenderer.draw_text_heavy_fit(self, f_black, sc, badge_txt, 56.0, 14, TarotRenderer.DS_INK_DARK, 10, 0.0)
				elif badge_kind == "crimson":
					var bc := Vector2(rect.position.x + 70.0, rect.position.y - 8.0)
					draw_set_transform(bc, -0.14, Vector2.ONE)
					var br := Rect2(-74.0, -18.0, 148.0, 36.0)
					TarotRenderer.draw_torn_paper_rect(self, br, Color(0.66, 0.13, 0.13, 0.98), Color(0.94, 0.78, 0.48, 0.72), 141 + i * 7, 2.8, Vector2(2.0, 4.0), 1.0, false)
					TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, 1.0), badge_txt, 134.0, 20, TarotRenderer.DS_INK_LIGHT, 13, 0.0)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					TarotRenderer.draw_safety_pin(self, rect.position + Vector2(-4.0, -10.0), -0.92, 0.86, 0.92)
				else:
					var tc := Vector2(rect.position.x + 68.0, rect.position.y - 10.0)
					draw_set_transform(tc, -0.16, Vector2.ONE)
					var tr := Rect2(-74.0, -15.0, 148.0, 30.0)
					TarotRenderer.draw_torn_paper_rect(self, tr, Color(0.76, 0.80, 0.56, 0.96), Color(0.32, 0.36, 0.20, 0.65), 119 + i * 9, 2.4, Vector2(2.0, 3.0), 1.0, false)
					TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 1.0), badge_txt, 136.0, 15, TarotRenderer.DS_INK_DARK, 11, 0.0)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# 卡下哥特雕花金属铭牌底板（统一基线、内框加深提高对比度与可读性）
			var plaque_w := 218.0
			var plaque_h := 82.0
			var plaque_r := Rect2(card_center.x - plaque_w * 0.5, plaque_y, plaque_w, plaque_h)
			var tex_tint := Color(0.94, 1.0, 1.10, 1.0)
			if ctype == CardData.CardType.TRAP:
				tex_tint = Color(1.12, 0.92, 0.92, 1.0)
			elif ctype == CardData.CardType.SPELL:
				tex_tint = Color(1.0, 0.95, 1.12, 1.0)
			_soft_pool(plaque_r.get_center(), plaque_r.size * Vector2(1.26, 1.56), Color(pill_rim.r, pill_rim.g, pill_rim.b, 0.38 if (is_h or is_mid) else 0.24))
			var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
			if tex_tag != null:
				draw_texture_rect(tex_tag, Rect2(plaque_r.position + Vector2(0.0, 4.0), plaque_r.size), false, Color(0.0, 0.0, 0.0, 0.52))
				var hov_boost := 1.08 if is_h else 1.0
				draw_texture_rect(tex_tag, plaque_r, false, Color(tex_tint.r * hov_boost, tex_tint.g * hov_boost, tex_tint.b * hov_boost, 1.0))
				draw_rect(Rect2(plaque_r.position + Vector2(24.0, 16.0), plaque_r.size - Vector2(48.0, 32.0)), Color(0.05, 0.04, 0.05, 0.54), true)
			else:
				TarotRenderer.draw_bordered_pill(self, plaque_r, Color(0.07, 0.058, 0.064, 0.92), pill_rim, 1.6, 1.0)
			var inner_tw := plaque_r.size.x - 36.0
			TarotRenderer.draw_text_fit(self, f_bold, Vector2(plaque_r.get_center().x, plaque_r.position.y + 26.0), "【%s】" % type_label, inner_tw, 19, pill_hdr_col, 15, 1.2)
			TarotRenderer.draw_text_fit(self, f_bold, Vector2(plaque_r.get_center().x, plaque_r.position.y + 54.0), sub, inner_tw, 16, Color(0.99, 0.96, 0.90, 1.0), 13, 1.1)

	# 底部做旧撕纸胶带跳过钮（套用统一按压；跳过时纸签翻向边缘 + 1 个紫光点飞入灵气方向，牌不飞入牌库）
	var skip_hover := BTN_CARD_SKIP.has_point(hover_pos)
	var skip_r := BTN_CARD_SKIP.grow(3.0) if skip_hover else BTN_CARD_SKIP
	var skip_c := skip_r.get_center()
	var skip_sc := _button_press_scale("pick_skip")
	var skip_flip_x := 1.0
	var skip_a := 1.0
	if _card_pick_skipping:
		var su := clampf(_card_pick_skip_t / 0.28, 0.0, 1.0)
		skip_flip_x = maxf(0.15, 1.0 - su * 0.85)
		skip_c.x += su * 110.0
		skip_a = 1.0 - su
		# 1 个紫光点弧线飞向灵气方向
		var orb_from := BTN_CARD_SKIP.get_center()
		var orb_to := Vector2(638.0, 49.0 + _battle_header_y())
		var orb_ctrl := orb_from.lerp(orb_to, 0.5) + Vector2(96.0, -40.0)
		var orb_p := orb_from.lerp(orb_ctrl, su).lerp(orb_ctrl.lerp(orb_to, su), su)
		draw_circle(orb_p, 14.0, Color(0.68, 0.44, 1.0, 0.32 * (1.0 - su * 0.3)))
		draw_circle(orb_p, 5.5, Color(0.92, 0.82, 1.0, 0.96))
	elif _card_pick_committing and _card_pick_commit_t >= 0.41:
		# 410–470 ms 入口压实下沉 3 px 回稳
		var pu := clampf((_card_pick_commit_t - 0.41) / 0.06, 0.0, 1.0)
		var sink_y := 3.0 * sin(PI * pu)
		var dock_p := _card_pick_commit_to + Vector2(0.0, sink_y)
		draw_line(dock_p + Vector2(-24.0, 6.0), dock_p + Vector2(24.0, 6.0), Color(CardData.COL_GOLD_BRIGHT, 0.72), 2.0, true)
		draw_line(dock_p + Vector2(-20.0, 11.0), dock_p + Vector2(20.0, 11.0), Color(CardData.COL_BRASS_LIGHT, 0.55), 1.5, true)
	var skip_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_skip_paper_btn.png")
	draw_set_transform(skip_c, -0.025, Vector2(skip_sc * skip_flip_x, skip_sc))
	var local_skip := Rect2(-skip_r.size * 0.5, skip_r.size)
	if skip_tex != null:
		draw_texture_rect(skip_tex, Rect2(local_skip.position + Vector2(3.0, 7.0), local_skip.size), false, Color(0.0, 0.0, 0.0, 0.44 * skip_a))
		draw_texture_rect(skip_tex, local_skip, false, Color(1.06, 1.04, 1.0, skip_a) if skip_hover else Color(1.0, 1.0, 1.0, skip_a))
	else:
		TarotRenderer.draw_torn_paper_rect(self, local_skip, Color(0.95, 0.91, 0.82, 0.98) if skip_hover else Color(0.90, 0.84, 0.73, 0.96), Color(0.52, 0.40, 0.24, 0.75), 153, 4.2, Vector2(3.0, 6.0), skip_a, false)
	var skip_ink := Color(0.06, 0.045, 0.03, skip_a)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, -11.0), "跳过并 +1 灵气", local_skip.size.x - 90.0, 36, skip_ink, 24, 0.8)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 19.0), "当前灵气 %d" % mana, local_skip.size.x - 96.0, 14, Color(0.24, 0.16, 0.09, 0.92 * skip_a), 11, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_relic_pick_overlay() -> void:
	UI.chamber(self, 0.26)
	UI.art(self, "ui_zine_corner_frame_overlay", UI.SCREEN)
	draw_set_transform(Vector2(360, 202), -0.10, Vector2.ONE)
	UI.art(self, "ui_zine_red_ribbon_banner", Rect2(-431, -82, 862, 164))
	draw_set_transform(Vector2.ZERO)
	UI.headline(self, "契约赐福", Vector2(360, 170), 466, -0.067)
	UI.art(self, UI.STRIP, Rect2(340, 213, 290, 67))
	UI.label(self, Vector2(485, 247), "RELIC DRAFT", 228, 26, UI.INK, 900)
	UI.art(self, UI.STRIP, Rect2(158, 269, 405, 75))
	UI.label(self, Vector2(360, 306), "集齐同系两件，点亮羁绊", 336, 26, UI.INK)
	var count := relic_choices.size()
	for i in range(count):
		if count != 3 or i != 1:
			_draw_blessing(i, _is_relic_synergy(relic_choices[i]))
	if count == 3:
		_draw_blessing(1, _is_relic_synergy(relic_choices[1]))
	# 16 脱框飞行徽记（120–480 ms 顺转 18° -> 弧线缩向实际空槽；无可见槽位时收为角标）
	if _relic_committing and _relic_commit_id != "":
		var r_ms := _relic_commit_t * 1000.0
		var lift_u := clampf(r_ms / 120.0, 0.0, 1.0)
		var fly_u := clampf((r_ms - 120.0) / 360.0, 0.0, 1.0)
		var fly_e := CardDealMotion.ease_cubic_out(fly_u)
		var ctrl_p := _relic_commit_from.lerp(_relic_commit_to, 0.5) + Vector2(0.0, -110.0)
		var pos_f := _relic_commit_from.lerp(ctrl_p, fly_e).lerp(ctrl_p.lerp(_relic_commit_to, fly_e), fly_e)
		var sz_f := lerpf(154.0, 34.0, fly_e)
		var rot_f := lerpf(deg_to_rad(18.0) * lift_u, 0.0, fly_e)
		draw_set_transform(pos_f, rot_f, Vector2.ONE)
		UI.art(self, "res://assets/relics/%s.png" % _relic_commit_id, Rect2(-sz_f * 0.5, -sz_f * 0.5, sz_f, sz_f), Color(1.25, 1.18, 1.04))
		draw_set_transform(Vector2.ZERO)
		if r_ms >= 440.0 and not reduced_motion:
			var ring_u := clampf((r_ms - 440.0) / 180.0, 0.0, 1.0)
			draw_arc(_relic_commit_to, lerpf(32.0, 18.0, ring_u), 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, 1.0 - ring_u * 0.5), 2.4, true)
	var skip_sc := _button_press_scale("relic_skip")
	draw_set_transform(BTN_RELIC_SKIP.get_center(), 0.0, Vector2(skip_sc, skip_sc))
	var loc_skip := Rect2(-BTN_RELIC_SKIP.size * 0.5, BTN_RELIC_SKIP.size)
	UI.art(self, UI.STRIP, loc_skip)
	UI.label(self, Vector2.ZERO, "跳过并 +30 星屑", 298, 36, UI.INK, 900)
	draw_set_transform(Vector2.ZERO)
	var available := not relic_rerolled and not _relic_reserve().is_empty()
	var rr_sc := _button_press_scale("relic_reroll")
	draw_set_transform(BTN_RELIC_REROLL.get_center(), 0.0, Vector2(rr_sc, rr_sc))
	var loc_rr := Rect2(-BTN_RELIC_REROLL.size * 0.5, BTN_RELIC_REROLL.size)
	UI.art(self, "ui_gothic_tag_plaque", loc_rr, Color.WHITE if available else Color(0.62, 0.58, 0.55, 0.90))
	UI.label(self, Vector2(0, -9), "剩余重掷：%d" % int(available), 119, 18)
	UI.label(self, Vector2(0, 9), "RE-ROLL", 100, 13, UI.GOLD)
	draw_set_transform(Vector2.ZERO)
	if _reject_fx_elapsed < REJECT_FX_DUR and _reject_fx_text != "":
		var rfade := 1.0 - smoothstep(REJECT_FX_DUR - 0.22, REJECT_FX_DUR, _reject_fx_elapsed)
		var rpw := clampf(font.get_string_size(_reject_fx_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0, 146.0, 260.0)
		var rpr := Rect2(clampf(_reject_fx_anchor.x - rpw * 0.5, 24.0, VIEW_W - rpw - 24.0), clampf(_reject_fx_anchor.y - 54.0, 160.0, VIEW_H - 160.0), rpw, 30.0)
		TarotRenderer.draw_sleek_pill(self, rpr, Color(0.14, 0.04, 0.04, 0.94), TarotRenderer.DS_WAX_BRIGHT, rfade)
		TarotRenderer.draw_text_fit(self, font, rpr.get_center(), _reject_fx_text, rpw - 18.0, 14, Color(0.99, 0.91, 0.84, rfade), 11, 0.8)

func _draw_blessing(i: int, core: bool) -> void:
	var id := relic_choices[i]
	var relic: Dictionary = CardData.RELICS[id]
	var rect := _relic_card_rect(i, relic_choices.size())
	var center := rect.get_center()
	var hovered := hover_pick_idx == i and not _relic_committing
	var held_other := (_relic_hold_idx >= 0 and _relic_hold_idx != i)
	var is_held := (_relic_hold_idx == i)
	if hovered or is_held:
		center.y -= 10
	# 进场：先显牌框，框内法器各转 12° 间隔 60 ms 正对玩家（区别于 09 牌背翻转）
	var icon_rot := 0.0
	if not reduced_motion:
		var rel_u := clampf((_relic_enter_t - float(i) * 0.060) / 0.24, 0.0, 1.0)
		icon_rot = lerpf(deg_to_rad(12.0), 0.0, CardDealMotion.ease_cubic_out(rel_u))
	var dim_mul := 0.72 if held_other else 1.0
	if (core or hovered or is_held) and not held_other:
		UI.glow(self, center, Vector2(388, 670), Color(1, 0.67, 0.21, 0.94 if is_held else 0.72))
	var rotation := signf(center.x - 360) * 0.097
	var p_sc := _button_press_scale("relic_card_%d" % i)
	draw_set_transform(center, rotation, Vector2(p_sc, p_sc))
	var local := Rect2(-rect.size * 0.5, rect.size)
	var tint := (Color(1.1, 0.58, 0.53) if core else Color(0.53, 0.72, 1.03)) * Color(dim_mul, dim_mul, dim_mul, 1.0)
	UI.art(self, "ui_report_card_stained_glass_bg", local.grow(-6), tint)
	UI.art(self, "ui_relic_card_frame", local, Color(1.42 * dim_mul, 1.28 * dim_mul, 1.07 * dim_mul) if core else Color(dim_mul, dim_mul, dim_mul))
	var hide_icon := (_relic_committing and _relic_commit_idx == i)
	if not hide_icon:
		var diameter := rect.size.x * 0.78
		draw_set_transform(center, rotation + icon_rot, Vector2(p_sc, p_sc))
		UI.art(self, "res://assets/relics/%s.png" % id, Rect2(-diameter / 2, -diameter / 2 + 6, diameter, diameter), Color(1.17 * dim_mul, 1.13 * dim_mul, 1.07 * dim_mul))
		draw_set_transform(center, rotation, Vector2(p_sc, p_sc))
	UI.label(self, Vector2(0, rect.size.y * 0.379), relic.name, rect.size.x * 0.68, 24, UI.INK, 900)
	if core:
		draw_set_transform(center + Vector2(-51, -198), -0.17, Vector2.ONE)
		UI.art(self, "ui_zine_red_ribbon_banner", Rect2(-103, -34, 206, 68))
		UI.label(self, Vector2.ZERO, "核心赐福", 160, 30, UI.IVORY, 900)
	draw_set_transform(Vector2.ZERO)
	if core:
		# Keep the spire and lower ornament intact while opening up the two-line inset.
		var plaque := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
		var left := center.x - 114
		draw_texture_rect_region(plaque, Rect2(left, 885, 228, 39), Rect2(0, 0, 1461, 245))
		draw_texture_rect_region(plaque, Rect2(left, 924, 228, 55), Rect2(0, 245, 1461, 170))
		draw_texture_rect_region(plaque, Rect2(left, 979, 228, 27), Rect2(0, 415, 1461, 170))
	else:
		UI.art(self, "ui_gothic_tag_plaque", Rect2(center.x - 114, 898, 228, 106))
	var family := Eclipse.family(id)
	var count := Eclipse.family_count(relics, family)
	var stage := "点亮" if count == 1 else ("已生效" if count > 1 else "1 / 2")
	UI.label(self, Vector2(center.x, 923), family + " · " + stage, 165, 18, Eclipse.PORTAL_COLOR if count == 1 else UI.GOLD)
	UI.label(self, Vector2(center.x, 948), relic.short, 172, 17)
	UI.label(self, Vector2(center.x, 971), Eclipse.BONUSES[family], 174, 15, UI.GOLD)

func _compute_mvp_guard() -> String:
	var best_id := ""
	var best_damage := -1.0
	for source_id in damage_by_guard.keys():
		var candidate := CardData.base_card_id(str(source_id))
		if not CardData.has_card(candidate):
			continue
		if int(_card_def(candidate).get("type", -1)) != CardData.CardType.UNIT:
			continue
		var amount := float(damage_by_guard[source_id])
		if amount > best_damage:
			best_damage = amount
			best_id = candidate
	if best_id == "" and not grid_units.is_empty():
		for cell: Vector2i in grid_units.keys():
			best_id = str(grid_units[cell].get("id", ""))
			break
	if best_id == "":
		best_id = "owl"
	mvp_guard_id = best_id
	return best_id

func _mvp_guard_star(mvp_id: String) -> int:
	# Damage is pooled by visual ID. Display the highest form still on the board.
	var star := 1
	for guard: Dictionary in grid_units.values():
		if CardData.base_card_id(str(guard["id"])) == mvp_id:
			star = maxi(star, _unit_star(guard))
	return star

const WAGER_VP_PAD_X := 34.0
const WAGER_VP_PAD_Y := 28.0

func _enter_boss_wager() -> void:
	boss_wager_tier = 1
	_wager_enter_t = 0.0
	_wager_chip_pos = _wager_chip_anchor(boss_wager_tier)
	_wager_chip_from = _wager_chip_pos
	_wager_chip_to = _wager_chip_pos
	_wager_chip_t = 1.0
	_wager_sparks.clear()
	_wager_confirming = false
	_wager_confirm_t = 0.0
	_wager_confirm_sound_done = false
	phase = Phase.BOSS_WAGER
	if sfx != null:
		sfx.play_boss_warning()

func _wager_chip_anchor(idx: int) -> Vector2:
	var sr := _boss_wager_slip_rect(idx)
	var sc := sr.size.y / 96.0
	return Vector2(sr.end.x - 46.0 * sc, sr.get_center().y + 2.0)

func _wager_slip_contains(idx: int, pos: Vector2) -> bool:
	var sr := _boss_wager_slip_rect(idx)
	if pos.y < sr.position.y or pos.y > sr.end.y:
		return false
	# 结合真实透视梯形收窄边界，杜绝透视边缘误触邻行
	var taper := clampf(sin(deg_to_rad(20.0)) * 0.41, 0.0, 0.38)
	var v := clampf((pos.y - sr.position.y) / maxf(1.0, sr.size.y), 0.0, 1.0)
	var half_w := sr.size.x * 0.5 * lerpf(1.0 - taper, 1.0, v)
	var cx := sr.get_center().x
	return pos.x >= cx - half_w and pos.x <= cx + half_w

func _boss_wager_slip_rect(idx: int) -> Rect2:
	# 近大远小梯次：约 72% / 80% / 88% 屏宽，行间距从上到下递增（兼做点击命中区）
	match idx:
		0:
			return Rect2(101.0, 656.0, 518.0, 86.0)
		1:
			return Rect2(72.0, 762.0, 576.0, 94.0)
		_:
			return Rect2(43.0, 882.0, 634.0, 102.0)

# ── 守卫档案（12）与缄默残章（13）物理装帧层（Line2D 编织红毛线 / 褶皱胶布 / 3D 黄铜图钉）──
func _make_sag_curve(a: Vector2, b: Vector2, sag_px: float = 6.0, steps: int = 6) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var mid := a.lerp(b, 0.5) + Vector2(0.0, sag_px)
	for i in range(steps + 1):
		var u := float(i) / float(steps)
		pts.append(a.lerp(mid, u).lerp(mid.lerp(b, u), u))
	return pts

func _set_yarn_points(info: Dictionary, pts: PackedVector2Array) -> void:
	var y_line := info.get("yarn") as Line2D
	var sh_line := info.get("shadow") as Line2D
	if y_line != null:
		y_line.points = pts
	if sh_line != null:
		var sh_pts := PackedVector2Array()
		sh_pts.resize(pts.size())
		for i in range(pts.size()):
			sh_pts[i] = pts[i] + Vector2(2.0, 4.0)
		sh_line.points = sh_pts

func _add_yarn_segment(parent: Node2D, a: Vector2, b: Vector2, sag_px: float = 6.0, yarn_width: float = 10.0) -> Dictionary:
	var sh := Line2D.new()
	sh.width = yarn_width * 0.78
	sh.default_color = Color(0.0, 0.0, 0.0, 0.45)
	sh.antialiased = true
	sh.joint_mode = Line2D.LINE_JOINT_ROUND
	sh.begin_cap_mode = Line2D.LINE_CAP_ROUND
	sh.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(sh)

	var yarn := Line2D.new()
	var yarn_tex := TarotRenderer.get_tex("res://assets/ui/ui_red_yarn_tile.png")
	if yarn_tex != null:
		yarn.texture = yarn_tex
		yarn.texture_mode = Line2D.LINE_TEXTURE_TILE
		yarn.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		yarn.default_color = Color.WHITE
	else:
		yarn.default_color = Color(0.70, 0.14, 0.13, 0.98)
	yarn.width = yarn_width
	yarn.antialiased = true
	yarn.joint_mode = Line2D.LINE_JOINT_ROUND
	yarn.begin_cap_mode = Line2D.LINE_CAP_ROUND
	yarn.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(yarn)

	var info := {"shadow": sh, "yarn": yarn, "a": a, "b": b, "sag": sag_px}
	_set_yarn_points(info, _make_sag_curve(a, b, sag_px, 6))
	return info

func _add_tape_strip(parent: Node2D, center: Vector2, sz: Vector2, rot_rad: float, tint: Color = Color(1.0, 0.98, 0.93, 0.84)) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = TarotRenderer.get_tex("res://assets/ui/ui_masking_tape_strip.png")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.size = sz
	tr.pivot_offset = sz * 0.5
	tr.position = center - sz * 0.5
	tr.rotation = rot_rad
	tr.modulate = tint
	parent.add_child(tr)
	return tr

func _add_brass_thumbtack(parent: Node2D, pin_pos: Vector2, diameter: float = 23.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = TarotRenderer.get_tex("res://assets/ui/ui_brass_thumbtack.png")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.size = Vector2(diameter, diameter)
	# ui_brass_thumbtack.png 内圆顶实体中心约在 (0.44, 0.44)
	tr.position = pin_pos - Vector2(diameter * 0.44, diameter * 0.44)
	parent.add_child(tr)
	return tr

func _setup_physical_board_layers() -> void:
	# ── 1) 守卫档案（12）四层物理节点（位于 _inspector_portrait_sprite z=20 之下）──
	_dossier_bg_layer = Node2D.new()
	_dossier_bg_layer.z_index = 14
	_dossier_bg_layer.visible = false
	var d_bg := TextureRect.new()
	d_bg.texture = TarotRenderer.get_tex("res://assets/ui/ui_dossier_board_bg.png")
	d_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d_bg.stretch_mode = TextureRect.STRETCH_SCALE
	d_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d_bg.size = Vector2(VIEW_W, VIEW_H)
	_dossier_bg_layer.add_child(d_bg)
	add_child(_dossier_bg_layer)

	_dossier_yarn_layer = Node2D.new()
	_dossier_yarn_layer.z_index = 15
	_dossier_yarn_layer.visible = false
	add_child(_dossier_yarn_layer)

	var d_pin_l := Vector2(82.0, 356.0)
	var d_pin_r := Vector2(638.0, 356.0)
	var d_pin_bl := Vector2(66.0, 772.0)
	var d_pin_br := Vector2(654.0, 822.0)
	var d_pin_mid_r := Vector2(640.0, 694.0)
	for seg in [
		[Vector2(0.0, 520.0), d_pin_l, 5.5],
		[d_pin_l, d_pin_bl, 6.0],
		[d_pin_l, Vector2(VIEW_W, 560.0), 7.5],
		[d_pin_r, Vector2(VIEW_W, 316.0), 5.0],
		[d_pin_r, Vector2(0.0, 646.0), 7.0],
		[d_pin_r, d_pin_mid_r, 6.0],
		[d_pin_mid_r, d_pin_br, 5.0],
	]:
		_add_yarn_segment(_dossier_yarn_layer, seg[0], seg[1], float(seg[2]), 10.5)

	var mc0 := Vector2(172.0, 954.0)
	var mc1 := Vector2(360.0, 954.0)
	var mc2 := Vector2(548.0, 954.0)
	for seg_m in [
		[mc0, Vector2(246.0, 1054.0), 4.5],
		[mc1, Vector2(360.0, 1054.0), 4.0],
		[mc2, Vector2(474.0, 1054.0), 4.5],
		[d_pin_bl, mc0, 6.0],
	]:
		_add_yarn_segment(_dossier_yarn_layer, seg_m[0], seg_m[1], float(seg_m[2]), 9.5)
	_dossier_adj_yarns.clear()
	_dossier_adj_yarns.append(_add_yarn_segment(_dossier_yarn_layer, mc0, mc1, 5.0, 9.5))
	_dossier_adj_yarns.append(_add_yarn_segment(_dossier_yarn_layer, mc1, mc2, 5.0, 9.5))

	_dossier_fg_layer = Node2D.new()
	_dossier_fg_layer.z_index = 16
	_dossier_fg_layer.visible = false
	_dossier_fg_layer.draw.connect(_draw_card_inspector_fg)
	add_child(_dossier_fg_layer)

	_dossier_props_layer = Node2D.new()
	_dossier_props_layer.z_index = 17
	_dossier_props_layer.visible = false
	add_child(_dossier_props_layer)

	# 顶部剪报大字与左上「原典预览」褶皱美纹胶布
	_dossier_top_tapes.clear()
	_dossier_top_tapes.append({"node": _add_tape_strip(_dossier_props_layer, Vector2(68.0, 48.0), Vector2(64.0, 18.0), -0.56, Color(0.96, 0.92, 0.80, 0.82)), "base_y": 48.0})
	_dossier_top_tapes.append({"node": _add_tape_strip(_dossier_props_layer, Vector2(666.0, 104.0), Vector2(64.0, 18.0), -0.44, Color(0.94, 0.89, 0.76, 0.82)), "base_y": 104.0})
	var badge_center := Vector2(148.0, 184.0)
	var badge_rot := -0.088
	var b_tape_p := badge_center + Vector2(-98.0, -25.0).rotated(badge_rot)
	_dossier_top_tapes.append({"node": _add_tape_strip(_dossier_props_layer, b_tape_p, Vector2(54.0, 16.0), badge_rot - 0.42, Color(0.96, 0.92, 0.80, 0.84)), "base_y": b_tape_p.y})

	# 5 枚 3D 黄铜图钉（精准压在红线交点正上方）
	for pp in [d_pin_l, d_pin_r, d_pin_bl, d_pin_br, d_pin_mid_r]:
		_add_brass_thumbtack(_dossier_props_layer, pp, 23.0)

	# ── 2) 缄默残章（13）五层物理节点 ────────────────────────────────────────
	_chronicle_bg_layer = Node2D.new()
	_chronicle_bg_layer.z_index = 2
	_chronicle_bg_layer.visible = false
	_chronicle_bg_layer.draw.connect(_draw_chronicle_backdrop)
	add_child(_chronicle_bg_layer)

	_chronicle_yarn_back_layer = Node2D.new()
	_chronicle_yarn_back_layer.z_index = 3
	_chronicle_yarn_back_layer.visible = false
	add_child(_chronicle_yarn_back_layer)

	_chronicle_fg_layer = Node2D.new()
	_chronicle_fg_layer.z_index = 4
	_chronicle_fg_layer.visible = false
	_chronicle_fg_layer.draw.connect(_draw_chronicle_fg)
	add_child(_chronicle_fg_layer)

	_chronicle_yarn_top_layer = Node2D.new()
	_chronicle_yarn_top_layer.z_index = 5
	_chronicle_yarn_top_layer.visible = false
	add_child(_chronicle_yarn_top_layer)

	_chronicle_props_layer = Node2D.new()
	_chronicle_props_layer.z_index = 6
	_chronicle_props_layer.visible = false
	add_child(_chronicle_props_layer)

	var c1_pos := Vector2(194.0, 428.0)
	var c1_rot := -0.055
	var c2_pos := Vector2(526.0, 576.0)
	var c2_rot := 0.06
	var c3_pos := Vector2(360.0, 922.0)
	var c3_rot := -0.018
	var p_tl := Vector2(12.0, 444.0)
	var p_c1 := c1_pos + Vector2(0.0, -162.0).rotated(c1_rot)
	var p_c2 := c2_pos + Vector2(0.0, -162.0).rotated(c2_rot)
	var p_c3 := c3_pos + Vector2(0.0, -158.0).rotated(c3_rot)
	var p_mid := Vector2(194.0, 646.0)
	var p_tr := Vector2(548.0, 266.0)
	var p_lm := Vector2(62.0, 692.0)
	var p_c2_bot := c2_pos + Vector2(0.0, 170.0).rotated(c2_rot)

	# 后层红线（穿过标语或照片底部之后，绝不遮挡文字）
	_chronicle_c2_yarn_links.clear()
	_chronicle_c2_yarn_links.append(_add_yarn_segment(_chronicle_yarn_back_layer, p_tr, p_c2, 6.0, 10.5))
	_add_yarn_segment(_chronicle_yarn_back_layer, p_c1, p_mid, 6.0, 10.5)
	_chronicle_c2_yarn_links.append(_add_yarn_segment(_chronicle_yarn_back_layer, p_mid, p_c2, 6.5, 10.5))

	# 前层绕钉红线（真实压在三张拍立得顶部/底边之上、低于黄铜图钉）
	_add_yarn_segment(_chronicle_yarn_top_layer, p_tl, p_c1, 7.0, 10.5)
	_add_yarn_segment(_chronicle_yarn_top_layer, p_c1, p_tr, 6.5, 10.5)
	_chronicle_c2_yarn_links.append(_add_yarn_segment(_chronicle_yarn_top_layer, p_c1, p_c2, 8.0, 10.5))
	_add_yarn_segment(_chronicle_yarn_top_layer, p_lm, p_c3, 6.5, 10.5)
	_add_yarn_segment(_chronicle_yarn_top_layer, p_c2_bot, p_c3, 6.5, 10.5)

	# 通往终章（灾厄 III 解锁）的后层补充红线（锁定态保持安静隐藏）
	_chronicle_c3_yarns.clear()
	_chronicle_c3_yarns.append(_add_yarn_segment(_chronicle_yarn_back_layer, p_mid, p_c3, 6.0, 10.5))

	# 线索归档走线金光节点
	_chronicle_glint_node = Sprite2D.new()
	_chronicle_glint_node.texture = VfxTextures.soft_glow()
	_chronicle_glint_node.scale = Vector2(0.45, 0.45)
	_chronicle_glint_node.visible = false
	_chronicle_props_layer.add_child(_chronicle_glint_node)

	# 真实褶皱美纹胶布（米黄 / 荧光黄绿 / 灰白 / 暗红色差，1:1 对齐设计稿 13）
	_add_tape_strip(_chronicle_props_layer, c1_pos + Vector2(-94.0, -158.0).rotated(c1_rot), Vector2(64.0, 19.0), c1_rot - 0.68, Color(0.98, 0.94, 0.84, 0.80))
	_add_tape_strip(_chronicle_props_layer, c2_pos + Vector2(104.0, -156.0).rotated(c2_rot), Vector2(68.0, 20.0), c2_rot + 0.62, Color(0.82, 1.0, 0.28, 0.88))
	var s1_pos := Vector2(514.0, 326.0)
	var s1_rot := 0.032
	_add_tape_strip(_chronicle_props_layer, s1_pos + Vector2(-128.0, -24.0).rotated(s1_rot), Vector2(50.0, 16.0), s1_rot - 0.52, Color(0.90, 0.88, 0.84, 0.78))
	_add_tape_strip(_chronicle_props_layer, c3_pos + Vector2(-118.0, 128.0).rotated(c3_rot), Vector2(58.0, 17.0), -0.72, Color(0.82, 0.22, 0.20, 0.76))

	# 6 枚 3D 黄铜图钉（严格压在所有红线交点正上方）
	_chronicle_pin_nodes.clear()
	for pp in [p_c1, p_c2, p_c3, p_mid, p_tr, p_lm]:
		var p_node := _add_brass_thumbtack(_chronicle_props_layer, pp, 24.0)
		_chronicle_pin_nodes.append({"node": p_node, "base": pp})

func _sync_physical_board_layers() -> void:
	if _dossier_bg_layer == null or _chronicle_bg_layer == null:
		return
	var show_dossier := (inspect_card_id != "" and not inspect_is_relic and not menu_open)
	var open_a := clampf(inspect_open_t * 1.4, 0.0, 1.0)
	for n in [_dossier_bg_layer, _dossier_yarn_layer, _dossier_fg_layer, _dossier_props_layer]:
		if n != null:
			n.visible = show_dossier
			n.modulate = Color(1.0, 1.0, 1.0, open_a)
	if show_dossier:
		for ti in range(_dossier_top_tapes.size()):
			var td: Dictionary = _dossier_top_tapes[ti]
			var tnode := td.get("node") as TextureRect
			if tnode != null:
				var by := float(td.get("base_y", 0.0))
				tnode.position.y = by - tnode.size.y * 0.5
		# 更新底部相邻古铜圆章之间两段红毛线的落章轻颤弧度
		for seg_i in range(_dossier_adj_yarns.size()):
			var yd: Dictionary = _dossier_adj_yarns[seg_i]
			var sag := float(yd.get("sag", 5.0))
			if _medal_anim_mode == "stamp" and _medal_started and not reduced_motion:
				var dt_s := maxf(0.0, _medal_anim_t - 0.105 - float(seg_i) * 0.095)
				if dt_s > 0.0:
					sag += 7.0 * sin(88.0 * dt_s) * exp(-dt_s / 0.061)
			_set_yarn_points(yd, _make_sag_curve(yd["a"], yd["b"], sag, 8))
		_dossier_fg_layer.queue_redraw()

	var show_chronicle := (phase == Phase.CHRONICLE and not menu_open and inspect_card_id == "")
	var show_board := (show_chronicle and chronicle_page == 0)
	_chronicle_bg_layer.visible = show_chronicle
	_chronicle_fg_layer.visible = show_chronicle
	_chronicle_yarn_back_layer.visible = show_board
	_chronicle_yarn_top_layer.visible = show_board
	_chronicle_props_layer.visible = show_board
	if show_chronicle:
		var c3_unlocked := calamity_level >= 3
		for yd3 in _chronicle_c3_yarns:
			var y_l := yd3.get("yarn") as Line2D
			var s_l := yd3.get("shadow") as Line2D
			if y_l != null:
				y_l.visible = c3_unlocked
			if s_l != null:
				s_l.visible = c3_unlocked
		var arch_active := (not _chronicle_new_notes.is_empty()) and _chronicle_archive_fx_t < 0.90 and (not reduced_motion)
		var arch_ms := _chronicle_archive_fx_t * 1000.0
		var settle_vib := Vector2.ZERO
		if show_board and arch_active and arch_ms >= 620.0 and arch_ms < 900.0:
			var vu := clampf((arch_ms - 620.0) / 280.0, 0.0, 1.0)
			settle_vib = Vector2(0.0, sin(vu * TAU * 3.0) * (1.0 - vu) * 2.2)
		if show_board:
			for yd2 in _chronicle_c2_yarn_links:
				_set_yarn_points(yd2, _make_sag_curve(yd2["a"], yd2["b"] + settle_vib, float(yd2.get("sag", 6.5)), 6))
			for pi in range(_chronicle_pin_nodes.size()):
				var pd: Dictionary = _chronicle_pin_nodes[pi]
				var pnode := pd.get("node") as TextureRect
				if pnode != null:
					var bp: Vector2 = pd["base"]
					var dy := 0.0
					if pi == 1 and arch_active and arch_ms >= 430.0 and arch_ms <= 660.0:
						var press_u := clampf((arch_ms - 430.0) / 190.0, 0.0, 1.0)
						dy = 3.0 * sin(press_u * PI)
					pnode.position = bp + Vector2(0.0, dy) - Vector2(pnode.size.x * 0.44, pnode.size.y * 0.44)
			if _chronicle_glint_node != null:
				if arch_active and arch_ms >= 120.0 and arch_ms <= 460.0:
					var p_c1 := Vector2(194.0, 428.0) + Vector2(0.0, -162.0).rotated(-0.055)
					var p_mid := Vector2(194.0, 646.0)
					var p_c2 := Vector2(526.0, 576.0) + Vector2(0.0, -162.0).rotated(0.06)
					var t_line := arch_ms - 120.0
					var gl_pt := p_c1
					if t_line < 137.5:
						gl_pt = p_c1.lerp(p_mid, clampf(t_line / 137.5, 0.0, 1.0))
					elif t_line < 172.5:
						gl_pt = p_mid
					else:
						gl_pt = p_mid.lerp(p_c2, clampf((t_line - 172.5) / 137.5, 0.0, 1.0))
					var gl_a := smoothstep(120.0, 145.0, arch_ms) * (1.0 - smoothstep(420.0, 460.0, arch_ms))
					_chronicle_glint_node.position = gl_pt
					_chronicle_glint_node.modulate = Color(1.0, 0.90, 0.56, gl_a)
					_chronicle_glint_node.visible = true
				else:
					_chronicle_glint_node.visible = false
		_chronicle_fg_layer.queue_redraw()

func _setup_boss_wager_slips() -> void:
	_wager_slips_layer = Node2D.new()
	_wager_slips_layer.z_index = 2
	_wager_slips_layer.visible = false
	add_child(_wager_slips_layer)
	_wager_slip_nodes.clear()
	var persp_shader := load("res://assets/shaders/ui_tabletop_perspective.gdshader") as Shader
	for wi in range(3):
		var sr := _boss_wager_slip_rect(wi)
		var log_size := Vector2(sr.size.x + WAGER_VP_PAD_X * 2.0, sr.size.y + WAGER_VP_PAD_Y * 2.0)
		var vp := SubViewport.new()
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.gui_disable_input = true
		vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
		vp.size = Vector2i(int(roundf(log_size.x * 2.0)), int(roundf(log_size.y * 2.0)))
		vp.size_2d_override = Vector2i(int(roundf(log_size.x)), int(roundf(log_size.y)))
		vp.size_2d_override_stretch = true
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var canvas := Node2D.new()
		canvas.draw.connect(_draw_boss_wager_slip_content.bind(canvas, wi))
		vp.add_child(canvas)
		_wager_slips_layer.add_child(vp)

		var tr := TextureRect.new()
		tr.texture = vp.get_texture()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.position = sr.position - Vector2(WAGER_VP_PAD_X, WAGER_VP_PAD_Y)
		tr.size = log_size
		if persp_shader != null:
			var mat := ShaderMaterial.new()
			mat.shader = persp_shader
			mat.set_shader_parameter("tilt_deg", 20.0)
			mat.set_shader_parameter("perspective_strength", 0.41)
			mat.set_shader_parameter("shade_strength", 0.08)
			tr.material = mat
		_wager_slips_layer.add_child(tr)
		_wager_slip_nodes.append({"vp": vp, "canvas": canvas, "rect": tr})

func _sync_boss_wager_slips() -> void:
	if _wager_slips_layer == null:
		return
	var show_slips := (phase == Phase.BOSS_WAGER and not menu_open)
	_wager_slips_layer.visible = show_slips
	for entry: Dictionary in _wager_slip_nodes:
		var vp := entry["vp"] as SubViewport
		var canvas := entry["canvas"] as Node2D
		if show_slips:
			vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			canvas.queue_redraw()
		else:
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _draw_wager_retro_tag(ci: CanvasItem, rect: Rect2, bg_col: Color, rim_col: Color, icon_kind: String, icon_col: Color, f_bold: Font, text: String, txt_col: Color, font_size: int) -> void:
	var r := minf(3.5, rect.size.y * 0.25)
	var pts := PackedVector2Array()
	var corners: Array[Vector2] = [
		Vector2(rect.end.x - r, rect.position.y + r),
		Vector2(rect.end.x - r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.position.y + r),
	]
	var starts: Array[float] = [-PI * 0.5, 0.0, PI * 0.5, PI]
	for ci_idx in range(4):
		var c := corners[ci_idx]
		var a0 := starts[ci_idx]
		for s in range(4):
			var ang := a0 + (PI * 0.5) * (float(s) / 3.0)
			pts.append(c + Vector2(cos(ang), sin(ang)) * r)
	ci.draw_colored_polygon(pts, bg_col)
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	ci.draw_polyline(closed, rim_col, 1.1, true)
	# 左侧 16×16 暗框微型徽记
	var pad := 3.0
	var box_s := rect.size.y - pad * 2.0
	var ib := Rect2(rect.position.x + pad, rect.position.y + pad, box_s, box_s)
	ci.draw_rect(ib, Color(0.08, 0.06, 0.05, 0.65), true)
	ci.draw_rect(ib, Color(rim_col.r, rim_col.g, rim_col.b, 0.55), false, 0.9)
	var ic := ib.get_center()
	var ir := box_s * 0.30
	match icon_kind:
		"shield":
			ci.draw_colored_polygon(PackedVector2Array([
				ic + Vector2(0.0, -ir * 1.15),
				ic + Vector2(ir * 0.95, -ir * 0.55),
				ic + Vector2(ir * 0.72, ir * 0.45),
				ic + Vector2(0.0, ir * 1.15),
				ic + Vector2(-ir * 0.72, ir * 0.45),
				ic + Vector2(-ir * 0.95, -ir * 0.55),
			]), icon_col)
		"sword":
			TarotRenderer.draw_diamond(ci, ic, ir * 1.08, icon_col)
			ci.draw_line(ic + Vector2(0.0, -ir * 1.25), ic + Vector2(0.0, ir * 1.25), Color(0.98, 0.92, 0.78, 0.85), 1.1, true)
		_:
			TarotRenderer.draw_icon_star(ci, ic, ir * 1.28, icon_col)
	var tx_left := ib.end.x + 6.0
	var tx_w := maxf(10.0, rect.end.x - tx_left - 6.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(tx_left + tx_w * 0.5, rect.get_center().y + 0.5), text, tx_w, font_size, txt_col, 9, 0.0)

func _draw_boss_wager_slip_content(ci: CanvasItem, wi: int) -> void:
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font

	var base_sr := _boss_wager_slip_rect(wi)
	var sr := Rect2(WAGER_VP_PAD_X, WAGER_VP_PAD_Y, base_sr.size.x, base_sr.size.y)
	var sc := sr.size.y / 96.0
	var sel := (boss_wager_tier == wi)

	var tex_norm := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_normal.png")
	var tex_crim := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_crimson.png")
	var tex_gold := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_golden_selected.png")
	var slips := [
		{
			"name": "稳健试探", "desc": "常规奖励", "badge": "无额外负面",
			"tag_bg": Color(0.20, 0.18, 0.16, 0.92), "tag_rim": Color(0.56, 0.50, 0.40, 0.78),
			"tag_ico": "shield", "ico_col": Color(0.76, 0.74, 0.68, 0.95), "tag_txt": Color(0.88, 0.84, 0.76, 0.96),
		},
		{
			"name": "血契加注", "desc": "敌军+20%血 · 星屑1.5倍", "badge": "奖励 1.5×",
			"tag_bg": Color(0.28, 0.13, 0.12, 0.94), "tag_rim": Color(0.68, 0.44, 0.34, 0.82),
			"tag_ico": "sword", "ico_col": Color(0.88, 0.48, 0.42, 0.95), "tag_txt": Color(0.94, 0.86, 0.72, 0.98),
		},
		{
			"name": "第零豪赌", "desc": "敌军+35%速 · 必掉神兽遗物", "badge": "必掉神兽星尘",
			"tag_bg": Color(0.27, 0.19, 0.10, 0.94), "tag_rim": Color(0.78, 0.60, 0.30, 0.88),
			"tag_ico": "star", "ico_col": Color(0.95, 0.80, 0.42, 0.98), "tag_txt": Color(0.96, 0.89, 0.68, 0.98),
		},
	]
	var s_item: Dictionary = slips[wi]

	if sel:
		var glow_p := 0.72 + 0.28 * sin(global_time * 4.2)
		if tex_gold != null:
			ci.draw_texture_rect(tex_gold, sr.grow_individual(22.0 * sc, 18.0 * sc, 22.0 * sc, 18.0 * sc), false, Color(1.0 + 0.05 * glow_p, 1.0 + 0.03 * glow_p, 0.98, 1.0))
	elif wi == 1 and tex_crim != null:
		ci.draw_texture_rect(tex_crim, sr.grow_individual(6.0 * sc, 8.0 * sc, 6.0 * sc, 8.0 * sc), false, Color.WHITE)
	elif tex_norm != null:
		var n_tint := Color(1.04, 0.98, 0.90, 1.0) if wi == 2 else Color.WHITE
		ci.draw_texture_rect(tex_norm, sr.grow_individual(6.0 * sc, 4.0 * sc, 6.0 * sc, 4.0 * sc), false, n_tint)

	# 左侧档位名严格居中落在左侧约 32% 深色区
	var left_cx := sr.position.x + sr.size.x * 0.165
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(left_cx, sr.get_center().y), str(s_item["name"]), sr.size.x * 0.27, int(roundf(25.0 * sc)), TarotRenderer.DS_GILDED_TEXT if sel else TarotRenderer.DS_INK_LIGHT, 14, 0.0)

	# 右侧描述与紧凑复古小铭牌落在右侧 68% 羊皮纸区
	var right_x := sr.position.x + sr.size.x * 0.355
	var right_pad := (96.0 * sc) if sel else (32.0 * sc)
	var max_rw := sr.end.x - right_x - right_pad
	var desc_fs := int(roundf(18.0 * sc))
	var desc_sz := f_bold.get_string_size(str(s_item["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, desc_fs)
	var desc_cx := right_x + minf(desc_sz.x * 0.5, max_rw * 0.5)
	TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(desc_cx, sr.position.y + sr.size.y * 0.35), str(s_item["desc"]), max_rw, desc_fs, TarotRenderer.DS_INK_DARK, 12, 0.0)

	var tag_fs := maxi(10, int(roundf(12.5 * sc)))
	var tag_h := 22.0 * sc
	var badge_str := str(s_item["badge"])
	var badge_tw := f_bold.get_string_size(badge_str, HORIZONTAL_ALIGNMENT_LEFT, -1, tag_fs).x
	var tag_w := clampf(badge_tw + tag_h + 18.0, 96.0 * sc, 152.0 * sc)
	var tag_r := Rect2(right_x, sr.position.y + sr.size.y * 0.54, tag_w, tag_h)
	_draw_wager_retro_tag(ci, tag_r, s_item["tag_bg"], s_item["tag_rim"], str(s_item["tag_ico"]), s_item["ico_col"], f_bold, badge_str, s_item["tag_txt"], tag_fs)

	if sel:
		var sel_h := 21.0
		var sel_w := 130.0 * clampf(sc, 0.94, 1.06)
		var sel_tag := Rect2(sr.end.x - sel_w - 8.0, sr.position.y - 12.0, sel_w, sel_h)
		ci.draw_rect(Rect2(sel_tag.position + Vector2(0.0, 2.0), sel_tag.size), Color(0.0, 0.0, 0.0, 0.42), true)
		ci.draw_rect(sel_tag, Color(0.94, 0.87, 0.69, 0.98), true)
		ci.draw_rect(sel_tag, Color(0.68, 0.50, 0.22, 0.95), false, 1.2)
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, sel_tag.get_center(), "SELECTED · 已选中", sel_tag.size.x - 10.0, 10, Color(0.14, 0.09, 0.05, 1.0), 8, 0.0)
		# 筹码正在移筹飞行中时，先在原位留暗圈，落定（>=220ms）才绘回本行实印
		if _wager_chip_t >= 0.22 or reduced_motion:
			TarotRenderer.draw_wax_seal(ci, Vector2(sr.end.x - 46.0 * sc, sr.get_center().y + 2.0), 29.0 * sc)
		else:
			ci.draw_circle(Vector2(sr.end.x - 46.0 * sc, sr.get_center().y + 2.0), 22.0 * sc, Color(0.06, 0.04, 0.04, 0.58))
	elif _wager_chip_t < 0.22 and _wager_chip_from.distance_to(_wager_chip_anchor(wi)) < 24.0:
		ci.draw_circle(Vector2(sr.end.x - 46.0 * sc, sr.get_center().y + 2.0), 22.0 * sc, Color(0.06, 0.04, 0.04, 0.45))

func _draw_boss_wager_overlay() -> void:
	# Boss 战前「第零筹码 · 血契加注」高风险博弈仪式（1:1 对齐 05_boss_zero_wager.png）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font
	if f_caps == null:
		f_caps = font

	# 确认开战退场动画（75 ms 印面内收 + 180 ms 下注单沿下沿退开露出原战场）
	var exit_u := clampf((_wager_confirm_t - 0.075) / 0.18, 0.0, 1.0) if _wager_confirming else 0.0
	var exit_y := 0.0 if reduced_motion else CardDealMotion.ease_cubic_out(exit_u) * 260.0
	var page_a := 1.0 - exit_u
	if _wager_slips_layer != null:
		_wager_slips_layer.position = Vector2(0.0, exit_y)
		_wager_slips_layer.modulate = Color(1.0, 1.0, 1.0, page_a)
	var bg := TarotRenderer.get_tex("res://assets/ui/boss_wager_bg.png")
	if bg != null:
		TarotRenderer.draw_tex_aspect_fill(self, bg, _screen_rect, Color(0.95, 0.92, 0.89, page_a))
	else:
		draw_rect(_screen_rect, Color(TarotRenderer.DS_OBSIDIAN, page_a), true)
	draw_rect(_screen_rect, Color(0.02, 0.012, 0.012, 0.24 * page_a), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, 18)

	# 顶部安全边距与圆角半透明状态胶囊（星屑 / 厄兆）+ 8 齿齿轮
	var top_y := 18.0
	var dust_pill := Rect2(296.0, top_y, 148.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, dust_pill, Color(0.07, 0.06, 0.07, 0.78), Color(TarotRenderer.DS_GILDED, 0.65), 1.3, 1.0)
	draw_circle(Vector2(dust_pill.position.x + 22.0, dust_pill.get_center().y), 9.0, Color(0.18, 0.16, 0.22, 0.95))
	TarotRenderer.draw_icon_star(self, Vector2(dust_pill.position.x + 22.0, dust_pill.get_center().y), 5.5, TarotRenderer.DS_GILDED_TEXT)
	var dust_str := "%d,%03d" % [stardust / 1000, stardust % 1000] if stardust >= 1000 else str(stardust)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(dust_pill.get_center().x + 12.0, dust_pill.get_center().y), "星屑 %s" % dust_str, dust_pill.size.x - 42.0, 14, TarotRenderer.DS_INK_LIGHT, 10, 0.0)

	var roman: Array[String] = ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
	var cal_txt: String = roman[clampi(calamity_level, 0, roman.size() - 1)]
	var cal_pill := Rect2(458.0, top_y, 174.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, cal_pill, Color(0.16, 0.06, 0.07, 0.80), Color(TarotRenderer.DS_WAX_BRIGHT, 0.72), 1.3, 1.0)
	draw_circle(Vector2(cal_pill.position.x + 22.0, cal_pill.get_center().y), 7.5, Color(0.46, 0.12, 0.14, 0.92))
	draw_circle(Vector2(cal_pill.position.x + 22.0, cal_pill.get_center().y), 3.0, TarotRenderer.DS_WAX_TEXT)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(cal_pill.get_center().x + 12.0, cal_pill.get_center().y), "厄兆：%s阶" % cal_txt, cal_pill.size.x - 42.0, 14, TarotRenderer.DS_INK_LIGHT, 10, 0.0)

	var gear_c := Vector2(664.0, top_y + 17.0)
	draw_circle(gear_c, 16.0, Color(0.07, 0.06, 0.07, 0.78))
	draw_arc(gear_c, 15.0, 0.0, TAU, 24, Color(TarotRenderer.DS_GILDED, 0.65), 1.3, true)
	for gi in range(8):
		var ga := float(gi) * TAU / 8.0
		var gp0 := gear_c + Vector2(cos(ga), sin(ga)) * 6.5
		var gp1 := gear_c + Vector2(cos(ga), sin(ga)) * 10.2
		draw_line(gp0, gp1, TarotRenderer.DS_GILDED_TEXT, 2.8, true)
	draw_circle(gear_c, 7.0, Color(0.07, 0.06, 0.07, 0.92))
	draw_arc(gear_c, 6.8, 0.0, TAU, 16, TarotRenderer.DS_GILDED_TEXT, 1.8, true)
	draw_circle(gear_c, 2.6, TarotRenderer.DS_GILDED)

	# 燕尾羊皮副标丝带（先画丝带再画牌匾，使底部尖饰自然衔接）
	var title_tex_r := Rect2(96.0, 52.0, 528.0, 188.0)
	var rib_r := Rect2(172.0, title_tex_r.position.y + 178.0, 376.0, 28.0)
	for side: float in [-1.0, 1.0]:
		var ex := rib_r.position.x if side < 0.0 else rib_r.end.x
		var tail := PackedVector2Array([
			Vector2(ex + side * 22.0, rib_r.position.y + 4.0),
			Vector2(ex + side * 12.0, rib_r.get_center().y),
			Vector2(ex + side * 22.0, rib_r.end.y - 4.0),
			Vector2(ex - side * 2.0, rib_r.end.y - 4.0),
			Vector2(ex - side * 2.0, rib_r.position.y + 4.0),
		])
		draw_colored_polygon(tail, Color(0.56, 0.46, 0.34, 0.95))
	draw_rect(Rect2(rib_r.position + Vector2(0.0, 3.0), rib_r.size), Color(0.0, 0.0, 0.0, 0.42), true)
	draw_rect(rib_r, Color(0.86, 0.79, 0.66, 0.98), true)
	draw_rect(rib_r, Color(0.32, 0.24, 0.16, 0.85), false, 1.4)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, rib_r.get_center(), "第 %d 波首领战前决断：押注筹码，直面深渊" % wave, rib_r.size.x - 18.0, 13, TarotRenderer.DS_INK_DARK, 10, 0.0)

	# 哥特雕花标题牌匾（ui_gothic_title_plaque.png · 顶冠完整露出无裁切）
	var tex_title := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
	if tex_title != null:
		draw_texture_rect(tex_title, Rect2(title_tex_r.position + Vector2(0.0, 6.0), title_tex_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(tex_title, title_tex_r, false, Color.WHITE)
	else:
		draw_rect(Rect2(114.0, title_tex_r.position.y + 62.0, 492.0, 78.0), Color(0.22, 0.06, 0.065, 0.94), true)
	TarotRenderer.draw_text_outlined(self, f_black, Vector2(360.0, title_tex_r.position.y + 96.0), "第零筹码 · 血契加注", 32, TarotRenderer.DS_GILDED_TEXT, Color(0.08, 0.02, 0.02, 0.92), 2.0)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, title_tex_r.position.y + 124.0), "ZERO CHIP · BLOOD PACT WAGER", 390.0, 11, Color(0.90, 0.76, 0.48, 0.96), 9, 0.0)

	# 中央巨幅 Boss 塔罗牌坐于暗铜牌座 + 双行暗金铭牌
	var bob := sin(global_time * 2.0) * 3.0
	var card_r := Rect2(236.0, 272.0 + bob, 248.0, 368.0)
	draw_rect(Rect2(card_r.position + Vector2(0.0, 12.0), card_r.size), Color(0.0, 0.0, 0.0, 0.62), true)
	var boss_tex := TarotRenderer.get_tex("res://assets/ui/boss_eclipse_card.png")
	if boss_tex != null:
		draw_texture_rect(boss_tex, card_r, false, Color.WHITE)
	else:
		TarotRenderer.draw_ornate_panel(self, card_r, Color(0.16, 0.05, 0.05, 0.96), Color(0.06, 0.02, 0.02, 0.98), TarotRenderer.DS_WAX_BRIGHT, true)
	draw_rect(card_r, TarotRenderer.DS_GILDED, false, 2.2)
	draw_rect(card_r.grow(-5.0), Color(TarotRenderer.DS_GILDED_TEXT, 0.55), false, 1.0)
	var boss_name := _boss_title()
	var boss_plate := Rect2(card_r.position.x + 26.0, card_r.end.y - 52.0, card_r.size.x - 52.0, 40.0)
	draw_rect(boss_plate, Color(0.08, 0.055, 0.045, 0.94), true)
	draw_rect(boss_plate, TarotRenderer.DS_GILDED, false, 1.4)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(boss_plate.get_center().x, boss_plate.position.y + 14.0), "0 · 蚀日领主", boss_plate.size.x - 16.0, 15, TarotRenderer.DS_GILDED_TEXT, 11, 0.0)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(boss_plate.get_center().x, boss_plate.position.y + 30.0), "THE ECLIPSE LORD", boss_plate.size.x - 16.0, 9, Color(TarotRenderer.DS_INK_SECONDARY, 0.85), 8, 0.0)

	# 入场 0-160 ms 首领眼窝露光 + 警示带名字斜切 180 ms（440 ms 前收稳到上三分之一）
	var w_ms := _wager_enter_t * 1000.0
	if not reduced_motion and w_ms < 440.0:
		var eye_a := sin(PI * clampf(w_ms / 180.0, 0.0, 1.0)) * 0.72 * page_a
		if eye_a > 0.02:
			_soft_pool(card_r.position + Vector2(card_r.size.x * 0.43, card_r.size.y * 0.31), Vector2(36.0, 24.0), Color(1.0, 0.34, 0.26, eye_a))
			_soft_pool(card_r.position + Vector2(card_r.size.x * 0.57, card_r.size.y * 0.31), Vector2(36.0, 24.0), Color(1.0, 0.34, 0.26, eye_a))
	var slash_u := 1.0 if reduced_motion else CardDealMotion.ease_cubic_out(clampf((w_ms - 60.0) / 180.0, 0.0, 1.0))
	var settle_u := 1.0 if reduced_motion else CardDealMotion.smoothstep01(clampf((w_ms - 240.0) / 200.0, 0.0, 1.0))
	var stamp_c := Vector2(360.0 + (1.0 - slash_u) * 140.0, lerpf(466.0, 444.0, settle_u) + bob)
	var tex_caution := TarotRenderer.get_tex("res://assets/ui/ui_zine_caution_banner.png")
	draw_set_transform(stamp_c, -0.075, Vector2.ONE)
	if tex_caution != null:
		draw_texture_rect(tex_caution, Rect2(-248.0 + 3.0, -64.0 + 7.0, 496.0, 128.0), false, Color(0.0, 0.0, 0.0, 0.44 * slash_u * page_a))
		draw_texture_rect(tex_caution, Rect2(-248.0, -64.0, 496.0, 128.0), false, Color(1.0, 1.0, 1.0, slash_u * page_a))
	else:
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-200.0, -36.0, 400.0, 72.0), Color(0.95, 0.81, 0.25, 0.99), Color(0.18, 0.12, 0.06, 0.68), 53, 4.6, Vector2(4.0, 7.0), slash_u * page_a, false)
	draw_set_transform(stamp_c + Vector2(-10.0, -2.0), -0.095, Vector2.ONE)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, "%s · 降临" % boss_name, 336.0, 38, Color(0.06, 0.04, 0.03, slash_u * page_a), 22, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3 条押注栏的桌面接触梯形柔影（实图与文字由 2.5D 透视 SubViewport 层绘制）
	var taper := clampf(sin(deg_to_rad(20.0)) * 0.41, 0.0, 0.38)
	for wi in range(3):
		var sr := _boss_wager_slip_rect(wi)
		var half_w := sr.size.x * 0.5
		var top_hw := half_w * (1.0 - taper)
		var cx_s := sr.get_center().x
		var sh_off := Vector2(0.0, 8.0 + exit_y)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx_s - top_hw, sr.position.y + 4.0) + sh_off,
			Vector2(cx_s + top_hw, sr.position.y + 4.0) + sh_off,
			Vector2(cx_s + half_w + 4.0, sr.end.y) + sh_off,
			Vector2(cx_s - half_w - 4.0, sr.end.y) + sh_off,
		]), Color(0.0, 0.0, 0.0, 0.40 * page_a))
	_sync_boss_wager_slips()

	# 移筹换档飞行中的单一筹码（0-220 ms 弧线过手 + 220-360 ms 两角弹金箔 + 360-580 ms 光线沿桌缝走到底部确认印）
	if not reduced_motion and _wager_chip_t < 0.22 and _wager_chip_pos != Vector2.ZERO:
		draw_circle(_wager_chip_pos + Vector2(4.0, 12.0), 28.0, Color(0.0, 0.0, 0.0, 0.38 * page_a))
		TarotRenderer.draw_wax_seal(self, _wager_chip_pos, 30.0)
	for sp: Dictionary in _wager_sparks:
		var su := clampf(float(sp["t"]) / maxf(0.01, float(sp["max_t"])), 0.0, 1.0)
		TarotRenderer.draw_diamond(self, Vector2(sp["pos"]), 3.5 * su, Color(CardData.COL_GOLD_BRIGHT, su * page_a))
	if not reduced_motion and _wager_chip_t >= 0.34 and _wager_chip_t < 0.58:
		var lu := clampf((_wager_chip_t - 0.34) / 0.24, 0.0, 1.0)
		var from_c := _wager_chip_to
		var to_btn := BTN_WAGER_CONFIRM.get_center()
		var cur_l := from_c.lerp(to_btn, lu)
		draw_line(from_c.lerp(to_btn, maxf(0.0, lu - 0.35)), cur_l, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65 * sin(PI * lu) * page_a), 2.2, true)

	# 底部撕纸猩红火漆主按钮（复述当前所选档名 + 按压/滑出取消 + 确认内收）
	var tier_names: Array[String] = ["稳健试探", "血契加注", "第零豪赌"]
	var confirm_lbl := "%s · 迎战" % tier_names[clampi(boss_wager_tier, 0, 2)]
	var confirm_sc := _button_press_scale("wager_confirm")
	if _wager_confirming and _wager_confirm_t < 0.075:
		confirm_sc *= lerpf(1.0, 0.94, _wager_confirm_t / 0.075)
	var btn_c := BTN_WAGER_CONFIRM.get_center() + Vector2(0.0, exit_y)
	draw_set_transform(btn_c, 0.0, Vector2(confirm_sc, confirm_sc))
	TarotRenderer.draw_torn_strip_button(self, Rect2(-BTN_WAGER_CONFIRM.size * 0.5, BTN_WAGER_CONFIRM.size), font, confirm_lbl, 26, "crimson", true, 0.65 + 0.30 * sin(global_time * 3.4), page_a, "left")
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var left_tab := Rect2(-4.0, 1094.0, 146.0, 54.0)
	var right_tab := Rect2(VIEW_W - 142.0, 1094.0, 146.0, 54.0)
	if tex_tag != null:
		draw_texture_rect(tex_tag, Rect2(left_tab.position + Vector2(0.0, 3.0), left_tab.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(tex_tag, left_tab, false, Color.WHITE)
		draw_texture_rect(tex_tag, Rect2(right_tab.position + Vector2(0.0, 3.0), right_tab.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(tex_tag, right_tab, false, Color.WHITE)
	else:
		TarotRenderer.draw_side_bevel_tab(self, left_tab, true, font, "首领情报", 16, 1.0)
		TarotRenderer.draw_side_bevel_tab(self, right_tab, false, font, "筹码说明", 16, 1.0)
	if tex_tag != null:
		TarotRenderer.draw_text_heavy_fit(self, f_bold, left_tab.get_center(), "首领情报", left_tab.size.x - 42.0, 16, TarotRenderer.DS_GILDED_TEXT, 11, 0.0)
		TarotRenderer.draw_text_heavy_fit(self, f_bold, right_tab.get_center(), "筹码说明", right_tab.size.x - 42.0, 16, TarotRenderer.DS_GILDED_TEXT, 11, 0.0)
	draw_line(Vector2(26.0, 1218.0), Vector2(VIEW_W - 26.0, 1218.0), Color(TarotRenderer.DS_GILDED, 0.52), 1.4)
	TarotRenderer.draw_diamond(self, Vector2(360.0, 1244.0), 10.0, Color(TarotRenderer.DS_GILDED, 0.68))
	TarotRenderer.draw_diamond(self, Vector2(360.0, 1244.0), 4.5, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_fade_rule(self, Vector2(360.0, 1244.0), 260.0, Color(TarotRenderer.DS_GILDED, 0.45))

func _draw_defeat_stat_icon(center: Vector2, index: int) -> void:
	var gold := Color("d5b16b")
	draw_set_transform(center, -PI * 0.25 if index == 1 else 0.0, Vector2.ONE)
	match index:
		0: # Crenellated tower and arched door
			draw_polyline(PackedVector2Array([
				Vector2(-11, 11), Vector2(-8, -3), Vector2(-11, -5), Vector2(-11, -11),
				Vector2(-6, -11), Vector2(-6, -7), Vector2(-2, -7), Vector2(-2, -11),
				Vector2(2, -11), Vector2(2, -7), Vector2(6, -7), Vector2(6, -11),
				Vector2(11, -11), Vector2(11, -5), Vector2(8, -3), Vector2(11, 11),
				Vector2(-11, 11)
			]), gold, 2.2, true)
			draw_arc(Vector2(0, 6), 3, PI, TAU, 10, gold, 2.0, true)
			for x in [-3, 3]:
				draw_line(Vector2(x, 6), Vector2(x, 11), gold, 2.0, true)
		1: # Two open links joined along the diagonal
			for side in [-1, 1]:
				var link := Vector2(side * 9, 0)
				var angle := PI if side < 0 else 0.0
				draw_arc(link, 5, angle - 2.45, angle + 2.45, 24, gold, 2.4, true)
			draw_line(Vector2(-8, 0), Vector2(8, 0), gold, 2.4, true)
		2: # Hourglass
			for y in [-11, 11]:
				draw_line(Vector2(-10, y), Vector2(10, y), gold, 2.4, true)
				draw_polyline(PackedVector2Array([
					Vector2(-7, y), Vector2(-6, y * 0.55), Vector2.ZERO,
					Vector2(6, y * 0.55), Vector2(7, y)
				]), gold, 2.0, true)
			draw_line(Vector2(-4, 8), Vector2(4, 8), gold, 2.0, true)
	draw_set_transform(Vector2.ZERO)

func _draw_defeat_report() -> void:
	if _end_fg_layer != null:
		_end_fg_layer.visible = false
	if _end_mvp_portrait_sprite != null:
		_end_mvp_portrait_sprite.visible = false
	# 18 败局战报：0–800 ms 裂塔余烬（0–140 止声安静 / 140–360 框内裂光坠石升灰 / 360–560 卷轴展开 / 560–800 铜章暗金反光）
	var d_ms := (_defeat_t * 1000.0) if not reduced_motion else 800.0
	UI.art(self, "prologue_table_bg", UI.SCREEN, Color(0.68, 0.66, 0.86))
	var edge_glow_a := 0.24 if reduced_motion else lerpf(0.28, 0.14, clampf(d_ms / 140.0, 0.0, 1.0))
	UI.glow(self, Vector2(25, 95), Vector2(652, 664), Color(1, 0.82, 0.46, edge_glow_a))
	UI.rule(self, Vector2(360, 54), 334)
	UI.label(self, Vector2(360, 92), "DEFEAT · 牌局倾覆", 428, 26, UI.GOLD)
	UI.label(self, Vector2(360, 125), "TAROT ROGUELIKE", 320, 16, UI.GOLD)
	var frame := Rect2(65, 154, 590, 936)
	var art_box := Rect2(159, 287, 402, 667)
	UI.art(self, "defeat_tower_art", art_box)
	# 140–360 ms 塔身短裂光 + 框内石屑与边缘残灰（严格裁在 art_box 内）
	if not reduced_motion and d_ms >= 140.0:
		if d_ms <= 380.0:
			var crack_u := clampf((d_ms - 140.0) / 220.0, 0.0, 1.0)
			var ca := sin(crack_u * PI)
			draw_polyline(PackedVector2Array([
				Vector2(342.0, 396.0), Vector2(364.0, 444.0), Vector2(354.0, 488.0), Vector2(378.0, 532.0),
			]), Color(CardData.COL_GOLD_BRIGHT, ca * 0.90), 2.4, true)
		for db: Dictionary in _defeat_debris:
			var dp: Vector2 = db["pos"]
			if art_box.has_point(dp):
				draw_circle(dp, float(db["r"]), Color(0.28, 0.25, 0.24, 0.86))
		for ash: Dictionary in _defeat_ash:
			var ap: Vector2 = ash["pos"]
			if art_box.has_point(ap):
				draw_circle(ap, float(ash["r"]), Color(0.76, 0.72, 0.70, 0.42))
	draw_texture_rect(TarotRenderer.get_report_card_frame_cutout(), frame, false)
	UI.label(self, Vector2(360, 270), "XVI · 坍塌高塔", 301, 34, UI.GOLD, 900)
	# 360–560 ms 评级贴纸轻贴到位（无庆功爆点）
	var patch_a := 1.0 if reduced_motion else smoothstep(360.0, 500.0, d_ms)
	if patch_a > 0.01:
		UI.art(self, "ui_rank_patch_crimson", Rect2(459, 286, 235, 226), Color(1.0, 1.0, 1.0, patch_a))
		draw_set_transform(Vector2(577, 399), -0.21, Vector2.ONE)
		UI.label(self, Vector2(0, -27), "A" if wave >= 7 else ("B" if wave >= 4 else "C"), 132, 99, Color(UI.GOLD, patch_a), 900)
		UI.label(self, Vector2(0, 47), "残局未竟", 148, 32, Color(UI.GOLD, patch_a))
	# 360–560 ms 卷轴自中心向两端展开真实波次
	var scroll_u := 1.0 if reduced_motion else smoothstep(360.0, 560.0, d_ms)
	if scroll_u > 0.01:
		draw_set_transform(Vector2(360, 803), -0.063, Vector2(maxf(0.08, scroll_u), 1.0))
		UI.art(self, UI.STRIP, Rect2(-234, -52, 468, 104))
		UI.label(self, Vector2.ZERO, "第 %d 波 · 道心失守" % wave, 368, 36, UI.INK, 900)
	draw_set_transform(Vector2.ZERO)
	# 真实口径：移除 max_chain * 120 推算数，run_max_chain_dmg > 0 显示连锁伤害，否则显示最高连锁 ×N
	var elapsed := int(run_elapsed_sec)
	var chain_lbl := "连锁伤害" if run_max_chain_dmg > 0 else "最高连锁"
	var chain_text := ("%d,%03d" % [run_max_chain_dmg / 1000, run_max_chain_dmg % 1000] if run_max_chain_dmg >= 1000 else str(run_max_chain_dmg)) if run_max_chain_dmg > 0 else ("×%d" % max_chain)
	var stats := ["%d/%d" % [wave, MAX_WAVES], chain_text, "%02d:%02d" % [elapsed / 60, elapsed % 60]]
	var labels := ["坚持波次", chain_lbl, "耗时"]
	var medal_sheen := clampf((d_ms - 560.0) / 240.0, 0.0, 1.0)
	for i in range(3):
		var center := Vector2(183 + 177 * i, 954)
		UI.art(self, UI.MEDAL, Rect2(center - Vector2(78, 78), Vector2(156, 156)), Color(0.83, 0.76, 0.73))
		if not reduced_motion and d_ms >= 560.0 and d_ms < 800.0:
			draw_arc(center, 66.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, sin(medal_sheen * PI) * 0.42), 2.0, true)
		_draw_defeat_stat_icon(center - Vector2(0, 36), i)
		UI.label(self, center - Vector2(0, 5), labels[i], 104, 20)
		UI.label(self, center + Vector2(0, 26), stats[i], 106, 30, UI.GOLD, 900)
	var hub_sc := _button_press_scale("defeat_hub")
	draw_set_transform(BTN_END_HUB_LOSE.get_center(), 0.0, Vector2(hub_sc, hub_sc))
	UI.brass(self, Rect2(-BTN_END_HUB_LOSE.size * 0.5, BTN_END_HUB_LOSE.size), "返回密室", 32)
	draw_set_transform(Vector2.ZERO)
	var rty_sc := _button_press_scale("defeat_retry")
	draw_set_transform(BTN_DEFEAT_RETRY.get_center(), 0.0, Vector2(rty_sc, rty_sc))
	UI.primary(self, Rect2(-BTN_DEFEAT_RETRY.size * 0.5, BTN_DEFEAT_RETRY.size), "重开牌局", 33)
	draw_set_transform(Vector2.ZERO)

func _draw_end_overlay() -> void:
	if phase == Phase.DEFEAT:
		_draw_defeat_report()
		return
	# 结算「塔罗命运战报卡」（1:1 对齐 06_tarot_report_card.png）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font
	if f_caps == null:
		f_caps = font

	var bg := TarotRenderer.get_tex("res://assets/ui/prologue_table_bg.png")
	if bg != null:
		TarotRenderer.draw_tex_aspect_fill(self, bg, _screen_rect, Color(0.84, 0.80, 0.78, 1.0))
	else:
		draw_rect(_screen_rect, TarotRenderer.DS_OBSIDIAN, true)
	draw_rect(_screen_rect, Color(0.016, 0.014, 0.022, 0.36), true)
	var win := (phase == Phase.VICTORY)
	var panel := END_PANEL_RECT
	var aura_c := TarotRenderer.DS_GILDED if win else TarotRenderer.DS_WAX_BRIGHT

	# 左上斜射柔和暖金光晕与大卡外围光晕，消除大面积死黑
	_soft_pool(Vector2(95.0, 110.0), Vector2(520.0, 480.0), Color(1.0, 0.86, 0.52, 0.30 if win else 0.16))
	_soft_pool(Vector2(220.0, 220.0), Vector2(580.0, 540.0), Color(1.0, 0.82, 0.44, 0.19 if win else 0.12))
	_soft_pool(Vector2(360.0, 560.0), Vector2(780.0, 1020.0), Color(aura_c, 0.22))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-30.0, -20.0), Vector2(230.0, -20.0),
		Vector2(690.0, 720.0), Vector2(160.0, 860.0),
	]), Color(1.0, 0.85, 0.50, 0.070 if win else 0.038))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-40.0, 60.0), Vector2(110.0, -20.0),
		Vector2(500.0, 560.0), Vector2(130.0, 650.0),
	]), Color(1.0, 0.88, 0.58, 0.045 if win else 0.025))

	# 大卡外侧零星金色星尘与两组极细星座连线
	var const_l := [Vector2(26.0, 94.0), Vector2(88.0, 74.0), Vector2(132.0, 116.0), Vector2(186.0, 88.0)]
	var const_r := [Vector2(548.0, 78.0), Vector2(616.0, 56.0), Vector2(674.0, 98.0), Vector2(692.0, 148.0)]
	for ci in range(const_l.size() - 1):
		draw_line(const_l[ci], const_l[ci + 1], Color(TarotRenderer.DS_GILDED_TEXT, 0.26), 0.9, true)
	for ci in range(const_r.size() - 1):
		draw_line(const_r[ci], const_r[ci + 1], Color(TarotRenderer.DS_GILDED_TEXT, 0.26), 0.9, true)
	for p: Vector2 in const_l + const_r:
		draw_circle(p, 5.2, Color(TarotRenderer.DS_GILDED, 0.16))
		draw_circle(p, 1.9, Color(1.0, 0.94, 0.72, 0.86))
	var dust_pts := [
		Vector2(44, 48), Vector2(124, 34), Vector2(204, 52), Vector2(516, 40), Vector2(598, 36), Vector2(662, 62),
		Vector2(22, 224), Vector2(38, 336), Vector2(18, 482), Vector2(34, 620), Vector2(24, 784), Vector2(40, 942),
		Vector2(694, 356), Vector2(682, 512), Vector2(698, 668), Vector2(680, 814), Vector2(694, 964),
		Vector2(64, 1084), Vector2(168, 1098), Vector2(358, 1090), Vector2(548, 1102), Vector2(656, 1086),
		Vector2(86, 1218), Vector2(248, 1244), Vector2(476, 1236), Vector2(632, 1214),
	]
	for di in range(dust_pts.size()):
		var dp: Vector2 = dust_pts[di]
		var tw := 0.42 + 0.48 * sin(global_time * (1.2 + float(di % 4) * 0.35) + float(di) * 1.7)
		var dr := 1.0 + float(di % 3) * 0.75
		if di % 3 == 0:
			draw_circle(dp, dr * 3.0, Color(TarotRenderer.DS_GILDED, 0.18 * tw))
		draw_circle(dp, dr, Color(1.0, 0.92, 0.68, 0.85 * tw))

	# 顶部思源宋体/Cinzel 眉标与细装饰线
	var hdr_y := 60.0
	TarotRenderer.draw_fade_rule(self, Vector2(360.0, hdr_y - 26.0), 220.0, Color(TarotRenderer.DS_GILDED, 0.55))
	TarotRenderer.draw_diamond(self, Vector2(360.0, hdr_y - 26.0), 4.0, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(360.0, hdr_y), "VICTORY SUMMARY · 战局结算" if win else "DEFEAT SUMMARY · 牌局终结", 580.0, 22, TarotRenderer.DS_GILDED_TEXT if win else TarotRenderer.DS_WAX_TEXT, 14, 0.0)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, hdr_y + 24.0), "TAROT ROGUELIKE", 240.0, 12, Color(TarotRenderer.DS_INK_SECONDARY, 0.78), 9, 0.0)

	# 1. 大卡阴影 + 拱门内彩绘玻璃日轮圣光底图 + 暖金背光 + 抠透鎏金塔罗海报边框
	# 06 胜利战报 0–220 ms：日轮透光与金框自上而下显影（底栏按钮保持静止；18 败局不动）
	var win_ms := (_victory_stamp_t * 1000.0) if (win and not reduced_motion) else 940.0
	var reveal_u := smoothstep(0.0, 220.0, win_ms) if win else 1.0
	var frame_slide_y := ((1.0 - reveal_u) * -10.0) if (win and not reduced_motion) else 0.0
	var draw_panel := Rect2(panel.position + Vector2(0.0, frame_slide_y), panel.size)
	draw_rect(Rect2(draw_panel.position + Vector2(0.0, 12.0), draw_panel.size), Color(0.0, 0.0, 0.0, 0.62 * reveal_u), true)
	var stained_tex := TarotRenderer.get_tex("res://assets/ui/ui_report_card_stained_glass_bg.png")
	if stained_tex != null:
		var arch_dst := Rect2(draw_panel.position.x + 100.0, draw_panel.position.y + 134.0, 408.0, 690.0)
		var arch_src := Rect2(118.0, 28.0, 604.0, 1026.0)
		draw_texture_rect_region(stained_tex, arch_dst, arch_src, Color(1.0, 1.0, 1.0, reveal_u))
		# 立绘正后方极柔和的暖金径向光晕，融合人物与金色日轮
		_soft_pool(Vector2(360.0, draw_panel.position.y + 306.0), Vector2(380.0, 380.0), Color(1.0, 0.86, 0.48, 0.30 * reveal_u))
		_soft_pool(Vector2(360.0, draw_panel.position.y + 420.0), Vector2(320.0, 440.0), Color(1.0, 0.80, 0.40, 0.16 * reveal_u))
	var frame_tex := TarotRenderer.get_report_card_frame_cutout()
	if frame_tex == null:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/report_card_frame.png")
	if frame_tex != null:
		draw_texture_rect(frame_tex, draw_panel, false, Color(1.0, 1.0, 1.0, reveal_u))
	else:
		TarotRenderer.draw_ornate_panel(self, draw_panel, Color(0.11, 0.085, 0.068, 0.98 * reveal_u), Color(0.05, 0.04, 0.032, 0.99 * reveal_u), aura_c, true)

	# 2. 顶部大阿尔卡那命理称号
	var archetype := "XVI · 高塔破局者"
	if not win:
		archetype = "XII · 倒吊试炼者" if wave >= 5 else "0 · 灰雾行者"
	elif run_perfect_seals >= 8 or max_chain >= 6:
		archetype = "XIX · 圣阳主宰"
	elif total_fusions >= 3:
		archetype = "XXI · 原典缔造者"
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(360.0, draw_panel.position.y + 108.0), archetype, 360.0, 28, Color(TarotRenderer.DS_GILDED_TEXT, reveal_u), 18, 0.0)

	# 3. 中央拱窗活体 MVP 守卫立绘（放大约 13%，头肩落在金色日轮光环前）
	var mvp_id := _compute_mvp_guard()
	var mvp_data: Dictionary = CardData.CARDS.get(mvp_id, {})
	var portrait_rect := Rect2(145.0, draw_panel.position.y + 162.0, 430.0, 560.0)
	var portrait_tex := TarotRenderer.unit_texture(mvp_id, _mvp_guard_star(mvp_id))
	if _end_mvp_portrait_sprite != null and portrait_tex != null:
		CardShowcase.configure_portrait_sprite(_end_mvp_portrait_sprite, portrait_tex, portrait_rect, _end_mvp_shader_mat, global_time, mvp_data.get("color", TarotRenderer.DS_GILDED), true)
		_end_mvp_portrait_sprite.modulate = Color(1.0, 1.0, 1.0, reveal_u)
		_end_mvp_portrait_sprite.visible = not menu_open
	elif portrait_tex != null:
		CardShowcase.draw_portrait_fallback(self, portrait_tex, portrait_rect)

	# 前景层（底部三圆章压边、弱化 MVP 胶囊、放大勋章图标数值、暗红金箔 S+ 贴片）在立绘之上绘制
	if _end_fg_layer != null:
		_end_fg_layer.visible = not menu_open
		_end_fg_layer.queue_redraw()

	# 6. 底部双按钮（底栏始终静止，胜利战报走统一按钮按压缩放；18 败局不动）
	var hub_btn_r := BTN_END_HUB_WIN if win else BTN_END_HUB_LOSE
	var hub_hov := hub_btn_r.has_point(hover_pos)
	var tex_hub_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var hub_sc := _button_press_scale("victory_hub") if win else 1.0
	var retry_sc := _button_press_scale("victory_retry") if win else 1.0
	draw_set_transform(hub_btn_r.get_center(), 0.0, Vector2(hub_sc, hub_sc))
	var hub_local := Rect2(-hub_btn_r.size * 0.5, hub_btn_r.size)
	if hub_hov:
		_soft_pool(Vector2.ZERO, hub_btn_r.size * Vector2(1.24, 1.45), Color(TarotRenderer.DS_GILDED, 0.26))
	if tex_hub_tag != null:
		draw_texture_rect(tex_hub_tag, Rect2(hub_local.position + Vector2(0.0, 5.0), hub_local.size), false, Color(0.0, 0.0, 0.0, 0.50))
		draw_texture_rect(tex_hub_tag, hub_local, false, Color(1.12, 1.08, 1.02, 1.0) if hub_hov else Color.WHITE)
	else:
		draw_rect(hub_local, Color(0.16, 0.13, 0.10, 0.98), true)
		draw_rect(hub_local, TarotRenderer.DS_BRONZE_TOP, false, 2.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, "返回密室", hub_btn_r.size.x - 74.0, 25, TarotRenderer.DS_GILDED_TEXT, 16, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_set_transform(BTN_END_RETRY.get_center(), 0.0, Vector2(retry_sc, retry_sc))
	var retry_local := Rect2(-BTN_END_RETRY.size * 0.5, BTN_END_RETRY.size)
	var retry_glow := 0.55 if (win and reduced_motion) else (0.55 + 0.25 * sin(global_time * 3.0))
	TarotRenderer.draw_torn_strip_button(self, retry_local, font, "再开牌局", 28, "crimson", true, retry_glow, 1.0, "left", " ")
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if win:
		var cal_r := BTN_END_CALAMITY
		var cal_sc := _button_press_scale("victory_calamity")
		draw_set_transform(cal_r.get_center(), 0.0, Vector2(cal_sc, cal_sc))
		var cal_local := Rect2(-cal_r.size * 0.5, cal_r.size)
		TarotRenderer.draw_bordered_pill(self, cal_local, Color(0.30, 0.08, 0.08, 0.94), TarotRenderer.DS_GILDED, 1.4, 1.0)
		TarotRenderer.draw_text_fit(self, f_bold, Vector2.ZERO, "⚔ 挑战灾厄 %d 阶 ›" % (calamity_level + 1), cal_r.size.x - 16.0, 13, TarotRenderer.DS_GILDED_TEXT, 10, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_end_overlay_fg() -> void:
	if (phase != Phase.VICTORY and phase != Phase.DEFEAT) or menu_open or _end_fg_layer == null:
		return
	var ci := _end_fg_layer
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font
	var win := (phase == Phase.VICTORY)
	var win_ms := (_victory_stamp_t * 1000.0) if (win and not reduced_motion) else 940.0
	var reveal_u := smoothstep(0.0, 220.0, win_ms) if win else 1.0
	var frame_slide_y := ((1.0 - reveal_u) * -10.0) if (win and not reduced_motion) else 0.0
	var panel := Rect2(END_PANEL_RECT.position + Vector2(0.0, frame_slide_y), END_PANEL_RECT.size)

	# 1. 金框底部三圆章前景压边，干净遮住放大立绘的下摆边缘
	var frame_tex := TarotRenderer.get_report_card_frame_cutout()
	if frame_tex != null:
		var sy := panel.size.y / 900.0
		var src_bot := Rect2(0.0, 676.0, 600.0, 224.0)
		var dst_bot := Rect2(panel.position.x, panel.position.y + 676.0 * sy, panel.size.x, 224.0 * sy)
		ci.draw_texture_rect_region(frame_tex, dst_bot, src_bot, Color(1.0, 1.0, 1.0, reveal_u))

	# 2. 弱化边框感的 MVP 渐变暗带（取消硬矩形描边）
	var mvp_id := _compute_mvp_guard()
	var mvp_data: Dictionary = CardData.CARDS.get(mvp_id, {})
	var mvp_name := str(mvp_data.get("name", mvp_id))
	var dossier := CharacterCodex.get_dossier(mvp_id)
	if not dossier.is_empty():
		mvp_name = CharacterCodex.get_display_name(mvp_id, mvp_name)
	var mvp_cy := panel.position.y + 670.0
	for band: Array in [[364.0, 0.30], [312.0, 0.34], [250.0, 0.36]]:
		var bw := float(band[0])
		ci.draw_rect(Rect2(360.0 - bw * 0.5, mvp_cy - 13.5, bw, 27.0), Color(0.035, 0.028, 0.024, float(band[1]) * reveal_u), true)
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, mvp_cy - 13.5), 290.0, Color(TarotRenderer.DS_GILDED, 0.24 * reveal_u))
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, mvp_cy + 13.5), 290.0, Color(TarotRenderer.DS_GILDED, 0.24 * reveal_u))
	TarotRenderer.draw_text_fit(ci, f_body, Vector2(360.0, mvp_cy), "MVP · %s  |  第 %d/%d 波" % [mvp_name, wave, MAX_WAVES], 336.0, 15, Color(0.98, 0.94, 0.86, 0.98 * reveal_u), 11, 1.4)

	# 3. 底部三枚圆形徽章：06 胜利战报 220–540 ms 自左至右每隔 100 ms 点亮，数字直显最终值；
	# 严格使用真实口径：run_max_chain_dmg > 0 显示「连锁伤害」，否则显示「最高连锁 ×N」，绝不用推算数
	var mins := int(run_elapsed_sec) / 60
	var secs := int(run_elapsed_sec) % 60
	var chain_lbl := "连锁伤害" if run_max_chain_dmg > 0 else "最高连锁"
	var chain_str := ("%d,%03d" % [run_max_chain_dmg / 1000, run_max_chain_dmg % 1000] if run_max_chain_dmg >= 1000 else str(run_max_chain_dmg)) if run_max_chain_dmg > 0 else ("×%d" % max_chain)
	var highlight_medal_idx := 0 if run_perfect_seals > 0 else 1  # 有完美封蜡优先照亮该章，否则连锁章；耗时章永远静止
	var med_y := panel.position.y + 784.0
	var meds := [
		{"x": panel.position.x + 126.0, "lbl": "完美封蜡", "val": "%d次" % run_perfect_seals, "ico": "wax"},
		{"x": panel.position.x + 304.0, "lbl": chain_lbl, "val": chain_str, "ico": "chain"},
		{"x": panel.position.x + 482.0, "lbl": "耗时", "val": "%02d:%02d" % [mins, secs], "ico": "clock"},
	]
	for m_i in range(meds.size()):
		var md: Dictionary = meds[m_i]
		var mx := float(md["x"])
		var m_a := 1.0 if (not win or reduced_motion) else clampf((win_ms - (220.0 + float(m_i) * 100.0)) / 120.0, 0.0, 1.0)
		if m_a <= 0.01:
			continue
		var ico_c := Vector2(mx, med_y - 38.0)
		var ico_kind := str(md["ico"])
		# 仅允许胜利战报照亮完美封蜡或连锁章之一，耗时章永远保持静止
		if win and m_i == highlight_medal_idx and m_i < 2 and m_a >= 0.5:
			var hi_a := (0.26 if reduced_motion else (0.22 + 0.14 * sin(global_time * 2.6))) * m_a
			ci.draw_arc(Vector2(mx, med_y + 2.0), 64.0, 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT, hi_a), 2.2, true)
		if ico_kind == "wax":
			ci.draw_circle(ico_c, 16.5, Color(0.84, 0.68, 0.36, 0.22 * m_a))
			ci.draw_arc(ico_c, 15.0, 0.0, TAU, 24, Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.3, true)
			ci.draw_arc(ico_c, 9.5, 0.0, TAU, 18, Color(TarotRenderer.DS_INK_LIGHT, m_a), 1.7, true)
			ci.draw_circle(ico_c, 3.2, Color(TarotRenderer.DS_GILDED_TEXT, m_a))
		elif ico_kind == "chain":
			ci.draw_set_transform(ico_c, -0.78, Vector2.ONE)
			ci.draw_arc(Vector2(-6.4, 0.0), 7.4, PI * 0.25, PI * 1.75, 16, Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.8, true)
			ci.draw_arc(Vector2(6.4, 0.0), 7.4, -PI * 0.75, PI * 0.75, 16, Color(TarotRenderer.DS_INK_LIGHT, m_a), 2.8, true)
			ci.draw_line(Vector2(-4.4, -6.6), Vector2(4.4, -6.6), Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.5, true)
			ci.draw_line(Vector2(-4.4, 6.6), Vector2(4.4, 6.6), Color(TarotRenderer.DS_INK_LIGHT, m_a), 2.5, true)
			ci.draw_line(Vector2(-4.8, 0.0), Vector2(4.8, 0.0), Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.5, true)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			ci.draw_line(ico_c + Vector2(-11.0, -13.0), ico_c + Vector2(11.0, -13.0), Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.5, true)
			ci.draw_line(ico_c + Vector2(-11.0, 13.0), ico_c + Vector2(11.0, 13.0), Color(TarotRenderer.DS_GILDED_TEXT, m_a), 2.5, true)
			ci.draw_colored_polygon(PackedVector2Array([
				ico_c + Vector2(-5.5, -10.5), ico_c + Vector2(5.5, -10.5), ico_c + Vector2(0.0, -2.0),
			]), Color(TarotRenderer.DS_GILDED_TEXT, 0.42 * m_a))
			ci.draw_colored_polygon(PackedVector2Array([
				ico_c + Vector2(-5.8, 11.2), ico_c + Vector2(5.8, 11.2), ico_c + Vector2(0.0, 4.0),
			]), Color(TarotRenderer.DS_GILDED_TEXT, 0.72 * m_a))
			ci.draw_polyline(PackedVector2Array([
				ico_c + Vector2(-9.0, -12.5), ico_c + Vector2(9.0, 12.5),
				ico_c + Vector2(-9.0, 12.5), ico_c + Vector2(9.0, -12.5),
				ico_c + Vector2(-9.0, -12.5),
			]), Color(TarotRenderer.DS_INK_LIGHT, m_a), 2.1, true)
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(mx + 1.0, med_y - 2.5), str(md["lbl"]), 122.0, 19, Color(0.14, 0.08, 0.03, 0.72 * m_a), 14, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(mx, med_y - 4.0), str(md["lbl"]), 122.0, 19, Color(0.95, 0.90, 0.80, 0.98 * m_a), 14, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(mx + 1.5, med_y + 31.5), str(md["val"]), 126.0, 34, Color(0.18, 0.09, 0.03, 0.88 * m_a), 20, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(mx, med_y + 29.0), str(md["val"]), 126.0, 34, Color(TarotRenderer.DS_GILDED_TEXT, m_a), 20, 0.4)

	# 4. 右上角暗红金箔评级贴片：06 胜利战报 540–660 ms 从 1.18->0.985 落下、接触去影并挤出纸纤维 -> 660–940 ms 回 1.0 擦一次窄反光
	var rank_grade := "S+" if (win and (run_perfect_seals >= 4 or calamity_level > 0 or boss_wager_tier >= 2)) else ("S" if win else ("A" if wave >= 7 else ("B" if wave >= 4 else "C")))
	var rank_sub := "宿命掌控" if rank_grade == "S+" else ("秘仪大师" if rank_grade == "S" else ("执牌破局" if rank_grade == "A" else ("灰雾生还" if rank_grade == "B" else "牌局折戟")))
	var stamp_pos := Vector2(panel.end.x - 66.0, panel.position.y + 240.0)
	var stamp_a := 1.0
	var stamp_sc := 1.0
	var show_shadow := true
	var sheen_u := -1.0
	if win and not reduced_motion:
		if win_ms < 540.0:
			stamp_a = 0.0
		elif win_ms < 660.0:
			var drop_u := clampf((win_ms - 540.0) / 120.0, 0.0, 1.0)
			stamp_a = smoothstep(0.0, 0.35, drop_u)
			stamp_sc = lerpf(1.18, 0.985, drop_u * drop_u)
			show_shadow = drop_u < 0.90  # 接触帧去影
		else:
			var settle_u := clampf((win_ms - 660.0) / 280.0, 0.0, 1.0)
			stamp_sc = lerpf(0.985, 1.0, 1.0 - pow(1.0 - settle_u, 3.0))
			show_shadow = settle_u > 0.25
			if settle_u < 0.85:
				sheen_u = settle_u / 0.85
	if stamp_a > 0.01:
		var patch_size := Vector2(194.0, 187.0) * stamp_sc
		var patch_rect := Rect2(stamp_pos - patch_size * 0.5, patch_size)
		var patch_tex := TarotRenderer.get_tex("res://assets/ui/ui_rank_patch_crimson.png")
		if patch_tex != null:
			if show_shadow:
				ci.draw_texture_rect(patch_tex, Rect2(patch_rect.position + Vector2(5.0, 8.0), patch_rect.size), false, Color(0.0, 0.0, 0.0, 0.45 * stamp_a))
			ci.draw_texture_rect(patch_tex, patch_rect, false, Color(1.0, 1.0, 1.0, stamp_a) if win else Color(0.62, 0.56, 0.54, stamp_a))
		else:
			ci.draw_set_transform(stamp_pos, -0.21, Vector2(stamp_sc, stamp_sc))
			TarotRenderer.draw_torn_paper_rect(ci, Rect2(-82.0, -68.0, 164.0, 136.0), Color(0.62, 0.11, 0.12, 0.98 * stamp_a) if win else Color(0.24, 0.15, 0.13, 0.97 * stamp_a), Color(0.94, 0.80, 0.50, 0.78 * stamp_a), 77, 6.2, Vector2(4.0, 6.0), stamp_a, true)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 平行于贴片红面倾角绘制超大暖金「S+」与紧贴下方的「宿命掌控」
		ci.draw_set_transform(stamp_pos, -0.235, Vector2(stamp_sc, stamp_sc))
		var grade_pos := Vector2(-5.0, -18.0)
		var grade_shadow := Color(0.22, 0.08, 0.03, 0.95 * stamp_a)
		var grade_gold := Color(0.99, 0.88, 0.58, stamp_a)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(3.5, 4.5), rank_grade, 86, grade_shadow, 1.2)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(-1.2, 0.0), rank_grade, 86, grade_shadow, 0.0)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(1.2, 0.0), rank_grade, 86, grade_shadow, 0.0)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, -1.2), rank_grade, 86, grade_shadow, 0.0)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, 1.2), rank_grade, 86, grade_shadow, 0.0)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos, rank_grade, 86, grade_gold, 1.0)
		TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, -1.5), rank_grade, 86, Color(1.0, 0.96, 0.82, 0.45 * stamp_a), 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 39.5), rank_sub, 136.0, 25, grade_shadow, 16, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(-2.0, 37.0), rank_sub, 136.0, 25, Color(0.99, 0.91, 0.68, stamp_a), 16, 0.0)
		# 660–940 ms 擦一次窄反光停稳
		if sheen_u >= 0.0 and sheen_u <= 1.0:
			var sx := lerpf(-66.0, 66.0, sheen_u)
			var sa := sin(sheen_u * PI) * 0.44
			ci.draw_line(Vector2(sx - 10.0, -56.0), Vector2(sx + 10.0, 56.0), Color(1.0, 0.96, 0.82, sa), 6.0, true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 接触帧挤出的纸纤维
	for vf: Dictionary in _victory_fibers:
		var fa := clampf(float(vf["t"]) / maxf(0.01, float(vf["max_t"])), 0.0, 1.0)
		var vp: Vector2 = vf["pos"]
		var vd := Vector2.from_angle(float(vf["rot"])) * float(vf["len"]) * 0.5
		ci.draw_line(vp - vd, vp + vd, Color(0.92, 0.85, 0.70, fa * 0.88), 1.6, true)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	TarotRenderer.draw_text_outlined(self, font, center, text, size, col, Color(0.04, 0.025, 0.018, 0.78 * col.a), 1.15)

func _txt_fit(center: Vector2, text: String, max_width: float, size: int, col: Color, min_size: int = 11) -> void:
	TarotRenderer.draw_text_fit(self, font, center, text, max_width, size, col, min_size, 0.9)

func _battle_tool_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2.DOWN * _battle_header_y(), rect.size)

func _compute_current_inspector_medal_values() -> Array[String]:
	var out: Array[String] = []
	if inspect_card_id == "" or inspect_is_relic or not CardData.has_card(inspect_card_id):
		return out
	var base_data: Dictionary = _card_def(inspect_card_id)
	var base_inspect_id := CardData.base_card_id(inspect_card_id)
	var data: Dictionary = base_data
	var inspect_visual_id := base_inspect_id
	var can_toggle_star := (inspect_custom_fusion.is_empty() and int(base_data.get("tier", 1)) >= 2)
	if not inspect_custom_fusion.is_empty():
		data = base_data.duplicate(true)
		for fusion_key in inspect_custom_fusion.keys():
			data[fusion_key] = inspect_custom_fusion[fusion_key]
		data["type"] = CardData.CardType.UNIT
		data["cost"] = base_data.get("cost", 0)
		inspect_visual_id = str(inspect_custom_fusion.get("visual_id", inspect_custom_fusion.get("id", base_inspect_id)))
	if inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
		var bw: Array = grid_units[inspect_board_cell].get("weapons", [])
		if not bw.is_empty():
			data = CardData.apply_weapons_to_stats(data, bw)
	var star_for_art := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
	var codex_d: Dictionary = CharacterCodex.get_dossier(inspect_visual_id) if int(data.get("type", 0)) == CardData.CardType.UNIT else {}
	var dossier := CardShowcase.build_dossier_summary(inspect_card_id, data, codex_d, inspect_custom_fusion, star_for_art, _get_card_hint(inspect_card_id), can_toggle_star)
	var medals: Array = dossier.get("stat_medals", [])
	for m in medals:
		if m is Array and m.size() >= 2:
			out.append(str(m[1]))
	return out

func _spawn_medal_paper_fibers(center: Vector2) -> void:
	if reduced_motion:
		return
	var count := rng.randi_range(5, 7)
	for _k in range(count):
		var ang := rng.randf() * TAU
		var spd := rng.randf_range(42.0, 90.0)
		var life := rng.randf_range(0.18, 0.32)
		_medal_fibers.append({
			"pos": center + Vector2(cos(ang), sin(ang)) * rng.randf_range(46.0, 56.0),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"len": rng.randf_range(3.0, 8.0),
			"rot": ang + rng.randf_range(-0.48, 0.48),
			"vrot": rng.randf_range(-4.5, 4.5),
			"t": life,
			"max_t": life,
		})

func _open_card_inspector(item_id: String, is_relic: bool = false, custom_fusion: Dictionary = {}, board_cell: Vector2i = Vector2i(-1, -1)) -> void:
	if is_relic and not CardData.RELICS.has(item_id):
		return
	if not is_relic and not CardData.has_card(item_id):
		return
	var now_ms := Time.get_ticks_msec()
	var is_consecutive := (inspect_card_id != "") or (now_ms - _inspect_last_close_ms <= 3500)
	if sfx != null:
		sfx.cancel_bronze_seal_audio()
	inspect_card_id = item_id
	inspect_is_relic = is_relic
	_mark_discovered(item_id, is_relic)
	inspect_custom_fusion = custom_fusion.duplicate(true)
	inspect_board_cell = board_cell
	inspect_preview_star = 2
	inspect_open_t = 0.0
	inspect_opened_ms = now_ms
	_previous_form_weight = 0.0
	if _inspector_shader_mat != null:
		_inspector_shader_mat.set_shader_parameter("previous_weight", 0.0)
	inspect_tilt = Vector2.ZERO
	inspect_tilt_target = Vector2.ZERO
	inspect_gyro_accum = Vector2.ZERO
	drag_hand_idx = -1
	is_dragging = false
	inspect_press_idx = -1
	inspect_press_t = 0.0
	# 古铜三连印模式：减弱动态直显最终属性；连看多张牌仅淡入；首次查阅卡框稳定后走三连印
	_medal_anim_t = 0.0
	_medal_started = false
	_medal_changed_mask = [false, false, false]
	_medal_sound_fired = [false, false, false]
	_medal_fiber_fired = [false, false, false]
	_medal_fibers.clear()
	_medal_last_values = _compute_current_inspector_medal_values()
	if reduced_motion:
		_medal_anim_mode = "static"
		_medal_started = true
		_medal_anim_t = 1.0
	elif is_consecutive:
		_medal_anim_mode = "fade"
	else:
		_medal_anim_mode = "stamp"
	if sfx != null:
		sfx.play_ui_click()

func _close_card_inspector() -> void:
	inspect_card_id = ""
	inspect_is_relic = false
	inspect_custom_fusion = {}
	inspect_board_cell = Vector2i(-1, -1)
	inspect_open_t = 0.0
	inspect_opened_ms = -1000
	_inspect_last_close_ms = Time.get_ticks_msec()
	# 退出立即撤销余响与残留纸纤维
	_medal_started = false
	_medal_anim_t = 0.0
	_medal_fibers.clear()
	_medal_sound_fired = [false, false, false]
	_medal_fiber_fired = [false, false, false]
	if _btn_press_id == "inspect_star" or _btn_press_id == "inspect_recall":
		_btn_press_id = ""
		_btn_press_active = false
		_btn_press_t = 0.0
		_cancel_prep_tactical_mode()
	if sfx != null:
		sfx.cancel_bronze_seal_audio()
	# 若是从 20 融合典籍/系统菜单查阅配方打开的档案，返回时保留原行金角淡去
	if _recipe_inspect_row >= 0:
		_recipe_return_row = _recipe_inspect_row
		_recipe_return_t = 0.22
		_recipe_inspect_row = -1
	if _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false
	if sfx != null:
		sfx.play_ui_click()

func _recall_board_unit(cell: Vector2i) -> void:
	if phase != Phase.PREP or not grid_units.has(cell):
		return
	var u: Dictionary = grid_units[cell]
	var u_star := _unit_star(u)
	var uname := _unit_display_name(u)
	var refund := clampi(u_star, 1, 3)
	var returned_weapons: Array = u.get("weapons", []).duplicate()
	grid_units.erase(cell)
	mana += refund
	for w in returned_weapons:
		var wid := str(w)
		if hand.size() < MAX_HAND:
			hand.append(wid)
			hand_lift.append(0.0)
			hand_lift_velocity.append(0.0)
		else:
			draw_pile.append(wid)
	var cc := _cell_center(cell)
	if vfx != null:
		vfx.add_ring(cc, 12.0, 72.0, CardData.COL_GOLD_BRIGHT, 0.32, 3.2)
		vfx.add_sparks(cc, CardData.COL_GOLD_FX, 12, 60.0, 180.0, 0.34)
	_add_floater(cc + Vector2(0.0, -36.0), "归牌回收 · +%d 灵气" % refund, CardData.COL_GOLD_BRIGHT, 24)
	var w_note := "并卸回 %d 件圣器" % returned_weapons.size() if not returned_weapons.is_empty() else ""
	_show_toast("已撤回【%s】，返还 +%d 灵气%s" % [uname, refund, w_note])
	if sfx != null:
		sfx.play_ui_click()
	_save_run_checkpoint()

func _apply_deadzone(v: float, dz: float = 0.03) -> float:
	if absf(v) <= dz:
		return 0.0
	return signf(v) * ((absf(v) - dz) / maxf(0.001, 1.0 - dz))

func _update_inspector_motion(delta: float) -> void:
	# 移动端手牌长按 0.32 秒呼出 3D 陀螺仪鉴赏（走真实时间 real_delta，不受 2× 倍速压缩）
	if inspect_card_id == "" and inspect_press_idx >= 0 and drag_hand_idx == inspect_press_idx and not is_dragging:
		if inspect_press_idx < hand.size():
			inspect_press_t += delta
			if inspect_press_t >= 0.32:
				var cid := hand[inspect_press_idx]
				_open_card_inspector(cid, false)
				return
		else:
			inspect_press_idx = -1
			inspect_press_t = 0.0

	if inspect_card_id == "" or menu_open:
		if _inspector_portrait_sprite != null:
			_inspector_portrait_sprite.visible = false
		return

	var open_speed := (1.0 / 0.12) if reduced_motion else 4.2
	inspect_open_t = minf(1.0, inspect_open_t + delta * open_speed)
	if _previous_form_weight > 0.0:
		_previous_form_weight = move_toward(_previous_form_weight, 0.0, delta / (0.10 if reduced_motion else 0.22))
		if _inspector_shader_mat != null:
			_inspector_shader_mat.set_shader_parameter("previous_weight", smoothstep(0.0, 1.0, _previous_form_weight))

	# 古铜三连印时钟推进（仅属性章展示；首次查阅等卡框稳定后按 95 ms 间隔落章）
	if not inspect_is_relic:
		if reduced_motion or _medal_anim_mode == "static":
			_medal_started = true
			_medal_anim_t = 1.0
		elif _medal_anim_mode == "stamp":
			if not _medal_started and inspect_open_t >= 0.85:
				_medal_started = true
				_medal_anim_t = 0.0
			if _medal_started:
				_medal_anim_t += delta
				for mi in range(3):
					var age := _medal_anim_t - float(mi) * 0.095
					if age >= 0.105 and not _medal_sound_fired[mi]:
						_medal_sound_fired[mi] = true
						# 三次轻重不同铜响合成一组，触感只留最后一次，不震整页
						if sfx != null:
							sfx.play_bronze_seal_stamp(mi, mi == 2, false)
					if age >= 0.105 and not _medal_fiber_fired[mi]:
						_medal_fiber_fired[mi] = true
						_spawn_medal_paper_fibers(Vector2(172.0 + float(mi) * 188.0, 954.0))
		elif _medal_anim_mode == "fade":
			if not _medal_started and inspect_open_t >= 0.55:
				_medal_started = true
				_medal_anim_t = 0.0
			if _medal_started:
				_medal_anim_t += delta
		elif _medal_anim_mode == "diff":
			_medal_anim_t += delta
			var last_changed_idx := -1
			for ci in range(3):
				if _medal_changed_mask[ci]:
					last_changed_idx = ci
			for mi in range(3):
				if _medal_changed_mask[mi] and not _medal_sound_fired[mi] and _medal_anim_t >= float(mi) * 0.04:
					_medal_sound_fired[mi] = true
					if sfx != null:
						sfx.play_bronze_seal_stamp(mi, mi == last_changed_idx, true)

	# 纸纤维物理更新（重力 260 px/s²，无辉光）
	for fi in range(_medal_fibers.size() - 1, -1, -1):
		var fb: Dictionary = _medal_fibers[fi]
		fb["t"] = float(fb["t"]) - delta
		if float(fb["t"]) <= 0.0:
			_medal_fibers.remove_at(fi)
			continue
		var v: Vector2 = fb["vel"]
		v.y += 260.0 * delta
		fb["vel"] = v
		fb["pos"] = Vector2(fb["pos"]) + v * delta
		fb["rot"] = float(fb["rot"]) + float(fb["vrot"]) * delta

	if reduced_motion:
		inspect_tilt_target = Vector2.ZERO
		inspect_tilt = Vector2.ZERO
		return

	# 1) 手机重力感应 / 陀螺仪优先
	var grav := Input.get_gravity()
	var gyro := Input.get_gyroscope()
	var target := Vector2.ZERO
	if grav.length_squared() > 0.25:
		target.x = clampf(grav.x / 5.5, -1.0, 1.0)
		target.y = clampf((grav.y + 6.5) / 5.5, -1.0, 1.0)
	elif gyro.length_squared() > 0.002:
		inspect_gyro_accum.x = clampf(inspect_gyro_accum.x + gyro.y * delta * 1.4, -1.0, 1.0)
		inspect_gyro_accum.y = clampf(inspect_gyro_accum.y + gyro.x * delta * 1.4, -1.0, 1.0)
		inspect_gyro_accum = inspect_gyro_accum.lerp(Vector2.ZERO, minf(1.0, delta * 1.5))
		target = inspect_gyro_accum
	else:
		# 2) 桌面端鼠标相对屏幕中心视差 + 克制呼吸微晃
		var rel := Vector2((hover_pos.x - VIEW_W * 0.5) / (VIEW_W * 0.42), (hover_pos.y - 560.0) / 360.0)
		target = Vector2(clampf(rel.x * 0.85, -1.0, 1.0), clampf(rel.y * 0.78, -1.0, 1.0))

	# 0.03 死区 + 90 ms 一阶低通滤波
	inspect_tilt_target = Vector2(_apply_deadzone(target.x, 0.03), _apply_deadzone(target.y, 0.03))
	var lp_alpha := 1.0 - exp(-delta / 0.09)
	inspect_tilt = inspect_tilt.lerp(inspect_tilt_target, lp_alpha)

func _draw_relic_inspector(tilt: Vector2, open_scale: float, alpha: float) -> void:
	# 法器是自动生效的被动道具。保留倾斜视差，铭文固定在屏幕上。
	if _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false
	var data: Dictionary = CardData.RELICS[inspect_card_id]
	var center := Vector2(360, 458) + tilt * 12.0
	var gold := Color(CardData.COL_UI_PRIMARY, alpha)
	var ivory := Color(CardData.COL_UI_TEXT, alpha)
	_soft_pool(center, Vector2(660, 660), Color(CardData.COL_BRASS, 0.41 * alpha))
	var size := Vector2(1.0 - absf(tilt.x) * 0.07, 1.0 - absf(tilt.y) * 0.05) * open_scale
	draw_set_transform(center, tilt.x * 0.06, size)
	draw_circle(Vector2(0, 13) - tilt * 6, 145, Color(CardData.COL_INK, 0.75 * alpha), true, -1, true)
	TarotRenderer.draw_relic_icon(self, Vector2.ZERO, 150, data["symbol"], true, false, alpha)
	draw_set_transform(Vector2.ZERO)
	_soft_pool(Vector2(360, 812), Vector2(820, 465), Color(CardData.COL_INK, alpha))
	_txt_center(Vector2(360, 684), data["name"], 40, gold)
	TarotRenderer.draw_fade_rule(self, Vector2(360, 735), 380, Color(CardData.COL_BRASS_LIGHT, alpha))
	_txt_center(Vector2(360, 789), data["when"], 24, ivory)
	_txt_center(Vector2(360, 844), data["effect"], 32, gold)
	_txt_center(Vector2(360, 939), _relic_status(inspect_card_id), 21, ivory)

func _draw_card_inspector_overlay() -> void:
	if inspect_is_relic:
		var t := inspect_open_t
		var open_a := clampf(t * 1.4, 0.0, 1.0)
		var inv := 1.0 - t
		var open_scale := 1.0 - inv * inv * inv * 0.14
		var dossier_bg := TarotRenderer.get_tex("res://assets/ui/ui_dossier_board_bg.png")
		if dossier_bg != null:
			draw_texture_rect(dossier_bg, Rect2(0.0, 0.0, VIEW_W, VIEW_H), false, Color(1.0, 1.0, 1.0, open_a))
		else:
			draw_rect(_screen_rect, Color(0.03, 0.03, 0.034, open_a), true)
		_draw_relic_inspector(inspect_tilt, open_scale, open_a)
		_sync_physical_board_layers()
		return
	# 非法器守卫档案全部分层绘制由物理装帧节点承载
	_sync_physical_board_layers()

func _draw_card_inspector_fg() -> void:
	var ci: CanvasItem = _dossier_fg_layer
	if ci == null or inspect_card_id == "" or inspect_is_relic:
		return
	var t := inspect_open_t
	var open_a := clampf(t * 1.4, 0.0, 1.0)
	var inv := 1.0 - t
	var open_scale := 1.0 - inv * inv * inv * 0.14
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font

	var glow_tex := VfxTextures.soft_glow()
	var rough_strip_tex := TarotRenderer.get_tex("res://assets/ui/ui_paper_strip_rough.png")
	var center := Vector2(VIEW_W * 0.5 + 4.0, 488.0)
	var tilt := inspect_tilt

	var base_data: Dictionary = _card_def(inspect_card_id)
	var base_inspect_id := CardData.base_card_id(inspect_card_id)
	var data: Dictionary = base_data
	var inspect_visual_id := base_inspect_id
	var can_toggle_star := (inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(base_data.get("tier", 1)) >= 2)
	if not inspect_custom_fusion.is_empty():
		data = base_data.duplicate(true)
		for fusion_key in inspect_custom_fusion.keys():
			data[fusion_key] = inspect_custom_fusion[fusion_key]
		data["type"] = CardData.CardType.UNIT
		data["cost"] = base_data.get("cost", 0)
		inspect_visual_id = str(inspect_custom_fusion.get("visual_id", inspect_custom_fusion.get("id", base_inspect_id)))
	var board_weapons: Array = []
	if inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
		board_weapons = grid_units[inspect_board_cell].get("weapons", [])
		if not board_weapons.is_empty():
			data = CardData.apply_weapons_to_stats(data, board_weapons)

	var ctype := int(data["type"])
	var is_unit_mode := (ctype == CardData.CardType.UNIT)
	var inspect_star_for_art := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
	var aura_boost := 1.24 if inspect_star_for_art >= 3 else 1.0
	var insp_acc: Color = data.get("accent", data.get("color", CardData.COL_GOLD_BRIGHT))
	if glow_tex != null:
		var g1 := Vector2(680.0, 740.0) * open_scale * aura_boost
		ci.draw_texture_rect(glow_tex, Rect2(center + tilt * 8.0 - g1 * 0.5, g1), false, Color(1.0, 0.80, 0.36, (0.26 if inspect_star_for_art >= 3 else 0.18) * open_a))
		var g2 := Vector2(440.0, 520.0) * open_scale
		ci.draw_texture_rect(glow_tex, Rect2(center + tilt * 5.0 - g2 * 0.5, g2), false, Color(insp_acc.lerp(CardData.COL_GOLD_BRIGHT, 0.55), 0.14 * open_a))

	if grimoire_fx != null:
		grimoire_fx.draw_inspector_depth_fx(ci, center, tilt, open_a, global_time, inspect_star_for_art, insp_acc)

	var card_w := 374.0
	var card_h := 542.0
	var local_rect := Rect2(-card_w * 0.5, -card_h * 0.5, card_w, card_h)
	var frame_rect := local_rect.grow_individual(18.0, 24.0, 18.0, 18.0)
	var frame_path := "res://assets/ui/frame_unit.png"
	var card_tex: Texture2D = null
	var title_str := str(data.get("name", base_data.get("name", inspect_card_id)))
	var detail_str := _get_card_hint(inspect_card_id)
	if is_unit_mode:
		frame_path = "res://assets/ui/card_base_t2.png" if (int(data.get("tier", 1)) >= 2 or inspect_star_for_art >= 2) else "res://assets/ui/card_base_t1.png"
		if not inspect_custom_fusion.is_empty():
			detail_str = " · ".join(PackedStringArray(data.get("traits", [])))
	elif ctype == CardData.CardType.WEAPON:
		frame_path = "res://assets/ui/frame_spell.png"
		detail_str = "融合时继承，撤回时归还手牌"
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
	elif ctype == CardData.CardType.TRAP:
		frame_path = "res://assets/ui/frame_trap.png"
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
	else:
		frame_path = "res://assets/ui/frame_spell.png"
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)

	var frame_tex: Texture2D = TarotRenderer.get_tex(frame_path) if frame_path != "" else null
	if frame_tex == null and is_unit_mode:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
	var unit_pop_tex: Texture2D = TarotRenderer.unit_texture(inspect_visual_id, inspect_star_for_art) if is_unit_mode else null
	var codex_d: Dictionary = CharacterCodex.get_dossier(inspect_visual_id) if is_unit_mode else {}
	if is_unit_mode and not codex_d.is_empty():
		var is_custom_omni := (not inspect_custom_fusion.is_empty() and not bool(inspect_custom_fusion.get("is_mythic", true)))
		if not is_custom_omni:
			title_str = CharacterCodex.get_display_name(inspect_visual_id, title_str)
	if is_unit_mode and CardData.is_upgraded_id(inspect_card_id) and not title_str.ends_with("+"):
		title_str += "+"
	var dossier := CardShowcase.build_dossier_summary(inspect_card_id, data, codex_d, inspect_custom_fusion, inspect_star_for_art, detail_str, can_toggle_star)
	var draw_base_rect := local_rect if is_unit_mode else frame_rect

	# 顶部黑白交错朋克剪报大字「守卫档案 · CARD DOSSIER」（胶带已迁入 _dossier_props_layer 真实贴图节点）
	TarotRenderer.draw_tool_icon(ci, Rect2(18.0, 48.0, 44.0, 44.0), "back", false, 0.78 * open_a)
	var title_y := 76.0
	ci.draw_set_transform(Vector2(VIEW_W * 0.5 + 8.0, title_y + 4.0), -0.012, Vector2.ONE)
	TarotRenderer.draw_torn_paper_rect(ci, Rect2(-316.0, -38.0, 632.0, 76.0), Color(0.08, 0.075, 0.07, 0.92), Color(0.32, 0.28, 0.22, 0.56), 31, 3.8, Vector2(2.0, 5.0), open_a, false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var zine_blocks := [
		["守", 104.0, 64.0, 66.0, -0.06, true, 44],
		["卫", 170.0, 64.0, 66.0, 0.045, false, 44],
		["档", 236.0, 64.0, 66.0, -0.035, true, 44],
		["案", 302.0, 64.0, 66.0, 0.04, false, 44],
		["CARD", 422.0, 122.0, 56.0, -0.025, false, 33],
		["DOSSIER", 574.0, 168.0, 56.0, 0.022, true, 33],
	]
	for zi in range(zine_blocks.size()):
		var zb: Array = zine_blocks[zi]
		var z_is_dark := bool(zb[5])
		var z_is_en := zi >= 4
		ci.draw_set_transform(Vector2(float(zb[1]), title_y + (2.0 if z_is_en else 0.0)), float(zb[4]), Vector2.ONE)
		var zr := Rect2(-float(zb[2]) * 0.5, -float(zb[3]) * 0.5, float(zb[2]), float(zb[3]))
		var z_fg := Color(0.97, 0.94, 0.87, open_a) if z_is_dark else Color(0.08, 0.065, 0.05, open_a)
		if z_is_dark:
			TarotRenderer.draw_torn_paper_rect(ci, zr, Color(0.06, 0.055, 0.05, 0.98), Color(0.76, 0.66, 0.46, 0.48), 101 + zi * 17, 2.5, Vector2(2.0, 4.0), open_a, false)
		elif rough_strip_tex != null:
			if z_is_en:
				var en_src := Rect2(260.0, 14.0, 880.0, 392.0)
				ci.draw_texture_rect_region(rough_strip_tex, Rect2(zr.position + Vector2(2.0, 5.0), zr.size), en_src, Color(0.0, 0.0, 0.0, 0.46 * open_a))
				ci.draw_texture_rect_region(rough_strip_tex, zr, en_src, Color(1.0, 0.98, 0.94, open_a))
			else:
				var ch_src := Rect2(620.0 + float(zi * 120), 14.0, 390.0, 392.0)
				ci.draw_texture_rect_region(rough_strip_tex, Rect2(zr.position + Vector2(2.0, 5.0), zr.size), ch_src, Color(0.0, 0.0, 0.0, 0.46 * open_a))
				ci.draw_texture_rect_region(rough_strip_tex, zr, ch_src, Color(1.0, 0.98, 0.94, open_a))
		else:
			TarotRenderer.draw_torn_paper_rect(ci, zr, Color(0.94, 0.90, 0.82, 0.99), Color(0.28, 0.22, 0.16, 0.72), 101 + zi * 17, 2.5, Vector2(2.0, 4.0), open_a, false)
		var zf: Font = TarotRenderer.font_latin_caps() if z_is_en else f_black
		TarotRenderer.draw_text_heavy_fit(ci, zf, Vector2(0.0, 1.0), str(zb[0]), float(zb[2]) - 10.0, int(zb[6]), z_fg, 18, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	ci.draw_circle(Vector2(356.0, title_y + 1.0), 5.0, Color(0.92, 0.78, 0.48, 0.95 * open_a))

	ci.draw_set_transform(Vector2(578.0, 144.0), -0.05, Vector2.ONE)
	TarotRenderer.draw_torn_paper_rect(ci, Rect2(-82.0, -14.0, 164.0, 28.0), Color(0.09, 0.085, 0.08, 0.96), Color(0.68, 0.54, 0.30, 0.78), 73, 2.0, Vector2(1.5, 3.0), open_a, false)
	TarotRenderer.draw_text_fit(ci, TarotRenderer.font_latin_caps(), Vector2.ZERO, str(dossier["dossier_no"]), 148.0, 11, Color(0.88, 0.75, 0.48, 0.92 * open_a), 9, 0.4)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 中央 3D 卡牌（水平 ±6°、垂直 ±4° 严格限幅视差；柔和模糊投影）
	var tilt_h_rad := clampf(tilt.x, -1.0, 1.0) * deg_to_rad(6.0)
	var tilt_v_rad := clampf(tilt.y, -1.0, 1.0) * deg_to_rad(4.0)
	var skew_x := cos(tilt_h_rad)
	var skew_y := cos(tilt_v_rad)
	var rot := tilt_h_rad - 0.115
	var bob := 0.0 if reduced_motion else sin(global_time * 2.4) * 3.5

	var sh_center := center - Vector2(tilt.x * 12.0, tilt.y * 8.0) + Vector2(10.0, 24.0)
	if glow_tex != null:
		ci.draw_texture_rect(glow_tex, Rect2(sh_center.x - 330.0 * open_scale, sh_center.y - 390.0 * open_scale, 660.0 * open_scale, 780.0 * open_scale), false, Color(0.0, 0.0, 0.0, 0.64 * open_a))
		ci.draw_texture_rect(glow_tex, Rect2(sh_center.x - 250.0 * open_scale, sh_center.y - 330.0 * open_scale, 500.0 * open_scale, 660.0 * open_scale), false, Color(0.0, 0.0, 0.0, 0.54 * open_a))
		ci.draw_texture_rect(glow_tex, Rect2(sh_center.x - 190.0 * open_scale, sh_center.y - 280.0 * open_scale, 380.0 * open_scale, 560.0 * open_scale), false, Color(0.0, 0.0, 0.0, 0.44 * open_a))

	var card_center := center + Vector2(tilt.x * 4.0, tilt.y * 3.0)
	ci.draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		ci.draw_texture_rect(frame_tex, draw_base_rect, false, Color(1.0, 1.0, 1.0, open_a))
	else:
		ci.draw_rect(local_rect, Color(0.12, 0.10, 0.09, open_a), true)
		TarotRenderer.draw_brass_frame(ci, local_rect, 3.0, CardData.COL_GOLD_BRIGHT, true)

	const ART_HEIGHT := 468.0
	var art_center := Vector2(0.0, -98.0 + bob * 0.65)
	var art_src := CardShowcase.portrait_source_rect(unit_pop_tex)
	if is_unit_mode and unit_pop_tex != null:
		if can_toggle_star:
			art_src = Rect2(Vector2.ZERO, unit_pop_tex.get_size())
		var shadow_off := -tilt * 5.0 + Vector2(6.0, 9.0)
		var cast_size := art_src.size * (ART_HEIGHT / art_src.size.y)
		var cast_r := Rect2(art_center + shadow_off - cast_size * 0.5, cast_size)
		var old_weight := smoothstep(0.0, 1.0, _previous_form_weight)
		var shadow_alpha := 0.24 * open_a
		if old_weight > 0.0:
			var previous := TarotRenderer.unit_texture(inspect_visual_id, 2 if inspect_preview_star == 3 else 3)
			if previous != null:
				ci.draw_texture_rect_region(previous, cast_r, art_src, Color(CardData.COL_INK, shadow_alpha * old_weight))
		ci.draw_texture_rect_region(unit_pop_tex, cast_r, art_src, Color(CardData.COL_INK, shadow_alpha * (1.0 - old_weight)))

	if card_tex != null:
		TarotRenderer.draw_tex_aspect_fill(ci, card_tex, draw_base_rect, Color(1.06, 1.04, 1.0, open_a), 0.48, 1.01)
		TarotRenderer.draw_card_holo_foil(ci, draw_base_rect, tilt, global_time, CardData.is_upgraded_id(inspect_card_id), true, open_a)

	var name_y := local_rect.position.y + card_h * 0.83
	var ban_r := Rect2(local_rect.position.x + 12.0, name_y - 25.0, card_w - 24.0, 50.0)
	var scroll_tex := TarotRenderer.get_tex("res://assets/ui/ui_banner_scroll.png")
	if scroll_tex != null:
		ci.draw_texture_rect(scroll_tex, ban_r, false, Color(1.12, 1.02, 0.88, 0.98 * open_a))
		TarotRenderer.draw_text_heavy_fit(ci, f_black, ban_r.get_center() + Vector2(1.0, 0.5), title_str, ban_r.size.x - 42.0, 24, Color(0.06, 0.03, 0.02, 0.88 * open_a), 15, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, ban_r.get_center() + Vector2(0.0, -1.0), title_str, ban_r.size.x - 42.0, 24, Color(0.99, 0.93, 0.76, open_a), 15, 0.0)
	else:
		TarotRenderer.draw_gradient_ribbon(ci, ban_r, CardData.COL_UI_SURFACE, CardData.COL_BRASS_LIGHT, open_a)
		TarotRenderer.draw_text_fit(ci, font, ban_r.get_center(), title_str, ban_r.size.x - 16.0, 25, Color(CardData.COL_UI_TEXT, open_a), 15, 0.9)

	if is_unit_mode:
		TarotRenderer.draw_poker_pip(ci, font, Vector2(0.0, 232.0), CardData.get_card_suit(inspect_card_id), CardData.get_card_rank(inspect_card_id), 1.25, open_a)
	else:
		var cost_c := local_rect.position + Vector2(36.0, 38.0)
		ci.draw_circle(cost_c, 23.0, Color(0.14, 0.10, 0.06, open_a))
		ci.draw_arc(cost_c, 23.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, open_a), 2.8)
		var insp_cost_txt := "融" if (int(data.get("tier", 1)) >= 2 and int(data.get("cost", 0)) == 0) else str(data["cost"])
		TarotRenderer.draw_text_fit(ci, font, cost_c, insp_cost_txt, 40.0, 20 if insp_cost_txt == "融" else 23, Color(CardData.COL_GOLD_BRIGHT, open_a), 14, 0.8)
		TarotRenderer.draw_poker_pip(ci, font, local_rect.position + Vector2(card_w - 40.0, 38.0), CardData.get_card_suit(inspect_card_id), CardData.get_card_rank(inspect_card_id), 1.25, open_a)

	# 破框前景层
	var fg_center := center + Vector2(tilt.x * 8.0, tilt.y * 5.0)
	ci.draw_set_transform(fg_center, rot, Vector2(skew_x, skew_y) * open_scale)
	var used_gpu_sprite := false
	if ctype == CardData.CardType.WEAPON and card_tex == null:
		var wc := Vector2(0.0, -48.0 + bob)
		TarotRenderer.draw_weapon_emblem(ci, wc, inspect_visual_id, 92.0, open_a)
	elif is_unit_mode:
		var preview_star := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
		var hc := art_center
		if unit_pop_tex != null and _inspector_portrait_sprite != null and not menu_open:
			var portrait_center := fg_center + hc * open_scale
			var portrait_size := art_src.size * (ART_HEIGHT * open_scale / art_src.size.y)
			var portrait_rect := Rect2(portrait_center - portrait_size * 0.5, portrait_size)
			CardShowcase.configure_portrait_sprite(_inspector_portrait_sprite, unit_pop_tex, portrait_rect, _inspector_shader_mat, global_time, data.get("accent", CardData.COL_GOLD_BRIGHT), true, art_src)
			_inspector_portrait_sprite.position = portrait_center
			_inspector_portrait_sprite.rotation = rot * 1.15
			_inspector_portrait_sprite.scale = _inspector_portrait_sprite.scale * Vector2(skew_x, skew_y)
			_inspector_portrait_sprite.modulate = Color(1.0, 1.0, 1.0, open_a)
			_inspector_portrait_sprite.visible = true
			CardShowcase.configure_inspector_shader(_inspector_shader_mat, global_time, tilt, data.get("accent", CardData.COL_GOLD_BRIGHT), preview_star)
			used_gpu_sprite = true
		elif unit_pop_tex != null:
			var art_size := art_src.size * (ART_HEIGHT / art_src.size.y)
			ci.draw_texture_rect_region(unit_pop_tex, Rect2(art_center - art_size * 0.5, art_size), art_src, Color(Color.WHITE, open_a))
		else:
			ci.draw_circle(hc, 114.0, Color(CardData.COL_GOLD_BRIGHT, 0.16 * open_a))
			TarotRenderer.draw_guardian(ci, hc, inspect_visual_id, int(data.get("tier", 1)), 0.0, 0.0, 256.0, 0.0, Vector2.ZERO, data.get("accent", CardData.COL_GOLD_BRIGHT), preview_star)
	if not used_gpu_sprite and _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 左上「原典预览 · 2★」（粗粝旧纸条 ui_paper_strip_rough.png；胶带已迁入 _dossier_props_layer）
	var badge_center := Vector2(148.0, 184.0)
	var badge_rot := -0.088
	ci.draw_set_transform(badge_center, badge_rot, Vector2.ONE)
	var badge_r := Rect2(-132.0, -31.0, 264.0, 62.0)
	if rough_strip_tex != null:
		ci.draw_texture_rect(rough_strip_tex, Rect2(badge_r.position + Vector2(3.0, 6.0), badge_r.size), false, Color(0.0, 0.0, 0.0, 0.50 * open_a))
		ci.draw_texture_rect(rough_strip_tex, badge_r, false, Color(1.0, 0.98, 0.94, open_a))
	else:
		TarotRenderer.draw_torn_paper_rect(ci, badge_r, Color(0.92, 0.87, 0.76, 0.98), Color(0.42, 0.34, 0.22, 0.72), 19, 3.6, Vector2(2.5, 5.0), open_a, true)
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 1.0), str(dossier["tier_badge"]), 222.0, 27, Color(0.09, 0.07, 0.05, open_a), 18, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右上「预览 3★ 冠位 / 预览 2★ 原典」哥特铭牌
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	if can_toggle_star:
		var star_btn := BTN_INSPECT_STAR
		var is_crown := inspect_preview_star >= 3
		var star_sc := _button_press_scale("inspect_star")
		var star_txt_sc := _button_text_scale("inspect_star")
		if is_crown and glow_tex != null:
			var s_gsz := star_btn.size * Vector2(1.26, 1.65)
			ci.draw_texture_rect(glow_tex, Rect2(star_btn.get_center() - s_gsz * 0.5, s_gsz), false, Color(1.0, 0.80, 0.32, 0.34 * open_a))
		ci.draw_set_transform(star_btn.get_center(), 0.0, Vector2(star_sc, star_sc))
		var local_star := Rect2(-star_btn.size * 0.5, star_btn.size)
		if tex_tag != null:
			var draw_tag := local_star.grow_individual(10.0, 6.0, 10.0, 6.0)
			ci.draw_texture_rect(tex_tag, Rect2(draw_tag.position + Vector2(0.0, 4.0), draw_tag.size), false, Color(0.0, 0.0, 0.0, 0.50 * open_a))
			var t_tint := Color(1.24, 1.10, 0.80, open_a) if is_crown else Color(1.02, 0.98, 0.90, open_a)
			ci.draw_texture_rect(tex_tag, draw_tag, false, t_tint)
		else:
			TarotRenderer.draw_ornate_button(ci, local_star, font, "", 16, "gold" if is_crown else "slate", true)
		ci.draw_set_transform(star_btn.get_center(), 0.0, Vector2(star_txt_sc, star_txt_sc))
		var star_lbl := "预览 2★ 原典" if is_crown else "预览 3★ 冠位"
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2.ZERO, star_lbl, star_btn.size.x - 28.0, 16, Color(0.99, 0.92, 0.72, open_a), 12, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 配方剪报条（升级底图已自带底部真实胶带与 3 枚金色安全别针，不再重复画手绘胶带/别针）
	var f_parts: Array = dossier["formula_parts"]
	var fy := 840.0
	if f_parts.size() == 3:
		var segs := [
			[str(f_parts[0]), false, -0.032, 146.0, Rect2(20.0, 12.0, 960.0, 396.0)],
			["×", true, 0.045, 44.0, Rect2()],
			[str(f_parts[1]), false, 0.028, 146.0, Rect2(950.0, 12.0, 960.0, 396.0)],
			["=", true, -0.035, 44.0, Rect2()],
			[str(f_parts[2]), false, -0.018, 214.0, Rect2(200.0, 12.0, 1520.0, 396.0)],
		]
		var total_w := 146.0 + 44.0 + 146.0 + 44.0 + 214.0 + 20.0
		var cur_x := VIEW_W * 0.5 - total_w * 0.5
		for si in range(segs.size()):
			var sw := float(segs[si][3])
			var is_op := bool(segs[si][1])
			var sc := Vector2(cur_x + sw * 0.5, fy + (2.0 if si % 2 == 1 else -1.0))
			ci.draw_set_transform(sc, float(segs[si][2]), Vector2.ONE)
			var sr := Rect2(-sw * 0.5, -29.0 if not is_op else -23.0, sw, 58.0 if not is_op else 46.0)
			if is_op:
				TarotRenderer.draw_torn_paper_rect(ci, sr, Color(0.09, 0.085, 0.08, 0.98), Color(0.76, 0.62, 0.36, 0.66), 61 + si * 11, 2.2, Vector2(1.5, 3.5), open_a, false)
				TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2.ZERO, str(segs[si][0]), sw - 8.0, 30, Color(0.97, 0.93, 0.82, open_a), 20, 0.0)
			else:
				if rough_strip_tex != null:
					var s_rect: Rect2 = segs[si][4]
					ci.draw_texture_rect_region(rough_strip_tex, Rect2(sr.position + Vector2(2.0, 5.0), sr.size), s_rect, Color(0.0, 0.0, 0.0, 0.48 * open_a))
					ci.draw_texture_rect_region(rough_strip_tex, sr, s_rect, Color(1.0, 0.98, 0.94, open_a))
				else:
					TarotRenderer.draw_torn_paper_rect(ci, sr, Color(0.93, 0.88, 0.78, 0.99), Color(0.42, 0.34, 0.22, 0.72), 61 + si * 11, 3.0, Vector2(2.0, 4.5), open_a, false)
				TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 1.0), str(segs[si][0]), sw - 20.0, 32, Color(0.09, 0.07, 0.05, open_a), 20, 0.0)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			cur_x += sw + 5.0
	else:
		var top_heading := str(dossier["formula_heading"])
		var h_r := Rect2(74.0, fy - 31.0, VIEW_W - 148.0, 62.0)
		if rough_strip_tex != null:
			ci.draw_texture_rect(rough_strip_tex, Rect2(h_r.position + Vector2(2.0, 5.0), h_r.size), false, Color(0.0, 0.0, 0.0, 0.48 * open_a))
			ci.draw_texture_rect(rough_strip_tex, h_r, false, Color(1.0, 0.98, 0.94, open_a))
		else:
			TarotRenderer.draw_torn_paper_rect(ci, h_r, Color(0.93, 0.88, 0.78, 0.99), Color(0.44, 0.35, 0.22, 0.72), 77, 3.2, Vector2(2.0, 4.5), open_a, true)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, h_r.get_center(), top_heading, h_r.size.x - 42.0, 28, Color(0.09, 0.07, 0.05, open_a), 16, 0.0)

	# 3 枚立体古铜浮雕属性徽章 +「古铜三连印」（编织红毛线已由 _dossier_yarn_layer 承载）
	var m_vals: Array = dossier["stat_medals"]
	var medal_y := 954.0
	var medal_tex := TarotRenderer.get_tex("res://assets/ui/ui_bronze_wax_medallion.png")
	var m_icons := ["", "✦ ", ""] if is_unit_mode else ["", "", ""]
	for mi in range(3):
		var mc := Vector2(172.0 + float(mi) * 188.0, medal_y)
		var rim_scale := 1.0
		var body_rot := 0.0
		var y_off := 0.0
		var sh_off_y := 4.0
		var sh_scale := 1.0
		var medal_a := open_a
		var text_a := open_a
		var impact_ring_u := -1.0

		if reduced_motion or _medal_anim_mode == "static":
			medal_a = open_a
			text_a = open_a
		elif _medal_anim_mode == "fade":
			var fu := clampf(_medal_anim_t / 0.14, 0.0, 1.0) if _medal_started else 0.0
			medal_a = open_a * fu
			text_a = open_a * fu
		elif _medal_anim_mode == "diff":
			if _medal_changed_mask[mi]:
				var du := clampf((_medal_anim_t - float(mi) * 0.04) / 0.14, 0.0, 1.0)
				if du > 0.0 and du < 1.0:
					var dp := sin(PI * du)
					rim_scale = 1.0 + 0.05 * dp
					y_off = 1.8 * dp
					impact_ring_u = du
		else:
			if not _medal_started:
				continue
			var age := _medal_anim_t - float(mi) * 0.095
			if age <= 0.0:
				continue
			var q := clampf(age / 0.105, 0.0, 1.0)
			var lift := 1.0 - q * q * q
			var hit := age - 0.105
			var press := sin(PI * clampf(hit / 0.078, 0.0, 1.0)) if hit >= 0.0 else 0.0
			medal_a = open_a * clampf(age / 0.042, 0.0, 1.0)
			rim_scale = 1.0 + 0.38 * lift + 0.06 * press
			var tilt_sign := -1.0 if mi == 0 else (1.0 if mi == 2 else -0.65)
			body_rot = tilt_sign * deg_to_rad(6.0) * lift
			y_off = -12.0 * lift + 1.6 * press
			sh_off_y = 4.0 + 15.0 * lift
			sh_scale = 1.0 + 0.18 * lift
			text_a = open_a * clampf(hit / 0.034, 0.0, 1.0) if hit >= 0.0 else 0.0
			if hit >= 0.0 and hit <= 0.205:
				impact_ring_u = clampf(hit / 0.205, 0.0, 1.0)

		var draw_mc := mc + Vector2(0.0, y_off)
		if glow_tex != null:
			var sh_s := 170.0 * sh_scale
			ci.draw_texture_rect(glow_tex, Rect2(draw_mc.x - sh_s * 0.5, draw_mc.y - sh_s * 0.5 + sh_off_y, sh_s, sh_s), false, Color(0.0, 0.0, 0.0, 0.64 * medal_a))
		ci.draw_set_transform(draw_mc, body_rot, Vector2(rim_scale, rim_scale))
		if medal_tex != null:
			ci.draw_texture_rect(medal_tex, Rect2(-67.0, -67.0, 134.0, 134.0), false, Color(1.0, 1.0, 1.0, medal_a))
		else:
			TarotRenderer.draw_bronze_wax_medallion(ci, Vector2.ZERO, 58.0, medal_a)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if impact_ring_u >= 0.0 and impact_ring_u < 1.0:
			var ring_r := lerpf(58.0, 74.0, CardDealMotion.ease_cubic_out(impact_ring_u))
			ci.draw_arc(draw_mc, ring_r, 0.0, TAU, 28, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65 * (1.0 - impact_ring_u) * open_a), 1.4, true)

		if text_a > 0.01:
			var lbl_txt := str(m_icons[mi]) + str(m_vals[mi][0])
			var val_txt := str(m_vals[mi][1])
			TarotRenderer.draw_text_heavy_fit(ci, f_black, draw_mc + Vector2(1.2, -19.0), lbl_txt, 76.0, 19, Color(0.08, 0.05, 0.02, 0.90 * text_a), 14, 0.0)
			TarotRenderer.draw_text_heavy_fit(ci, f_black, draw_mc + Vector2(0.0, -21.0), lbl_txt, 76.0, 19, Color(0.98, 0.90, 0.70, text_a), 14, 0.0)
			TarotRenderer.draw_text_heavy_fit(ci, f_black, draw_mc + Vector2(1.8, 16.8), val_txt, 92.0, 37, Color(0.08, 0.05, 0.02, 0.94 * text_a), 20, 0.0)
			TarotRenderer.draw_text_heavy_fit(ci, f_black, draw_mc + Vector2(0.0, 14.0), val_txt, 92.0, 37, Color(1.0, 0.96, 0.82, text_a), 20, 0.0)

	for fb: Dictionary in _medal_fibers:
		var fu := clampf(float(fb["t"]) / maxf(0.01, float(fb["max_t"])), 0.0, 1.0)
		var fpos: Vector2 = fb["pos"]
		var fdir := Vector2.from_angle(float(fb["rot"])) * (float(fb["len"]) * 0.5)
		var fcol := Color(0.84, 0.76, 0.62, 0.85 * fu * open_a).lerp(Color(0.30, 0.24, 0.18, 0.65 * fu * open_a), 1.0 - fu)
		ci.draw_line(fpos - fdir, fpos + fdir, fcol, 1.2, true)

	# 底部撕纸技能/档案条（复用 ui_zine_skip_paper_btn.png，不画重复手绘线条别针）
	var skill_r := Rect2(58.0, 1036.0, VIEW_W - 116.0, 122.0)
	var skip_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_skip_paper_btn.png")
	if skip_tex != null:
		ci.draw_texture_rect(skip_tex, Rect2(skill_r.position + Vector2(0.0, 5.0), skill_r.size), false, Color(0.0, 0.0, 0.0, 0.44 * open_a))
		ci.draw_texture_rect(skip_tex, skill_r, false, Color(1.0, 0.98, 0.93, 0.98 * open_a))
	else:
		TarotRenderer.draw_torn_paper_rect(ci, skill_r, Color(0.92, 0.87, 0.76, 0.98), Color(0.42, 0.34, 0.22, 0.72), 91, 3.6, Vector2(2.0, 5.0), open_a, true)

	var safe_w := 456.0
	var skill_line := str(dossier["skill_line"])
	var lore_line := str(dossier["lore_line"])
	var skill_sz := 16
	var s_lines := TarotRenderer.wrap_cn_text(f_black, skill_line, skill_sz, safe_w)
	if s_lines.size() > 2:
		skill_sz = 14
		s_lines = TarotRenderer.wrap_cn_text(f_black, skill_line, skill_sz, safe_w)
	var l_lines := PackedStringArray()
	if lore_line != "" and s_lines.size() <= 1:
		var clean_lore := lore_line.trim_suffix("…")
		l_lines = TarotRenderer.wrap_cn_text(f_bold, clean_lore, 13, safe_w)
		if l_lines.size() > 2:
			var l1 := l_lines[1]
			var cut_idx := maxi(1, l1.length() - 1)
			l_lines = PackedStringArray([l_lines[0], l1.left(cut_idx) + "…"])
	var total_lines := mini(s_lines.size(), 2) + mini(l_lines.size(), 2)
	var line_h := 22.0 if total_lines <= 2 else 19.5
	var y_start := skill_r.get_center().y - float(maxi(0, total_lines - 1)) * line_h * 0.5 - 2.0
	var row_idx := 0
	for si in range(mini(s_lines.size(), 2)):
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(VIEW_W * 0.5, y_start + float(row_idx) * line_h), s_lines[si], safe_w, skill_sz, Color(0.11, 0.085, 0.06, open_a), 12, 0.0)
		row_idx += 1
	for li in range(mini(l_lines.size(), 2)):
		TarotRenderer.draw_text_fit(ci, f_bold, Vector2(VIEW_W * 0.5, y_start + float(row_idx) * line_h + 2.0), l_lines[li], safe_w, 13, Color(0.28, 0.22, 0.15, 0.90 * open_a), 11, 0.0)
		row_idx += 1

	if phase == Phase.PREP and inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
		var rec_r := BTN_INSPECT_RECALL
		var rec_sc := _button_press_scale("inspect_recall")
		var rec_txt_sc := _button_text_scale("inspect_recall")
		ci.draw_set_transform(rec_r.get_center(), 0.0, Vector2(rec_sc, rec_sc))
		var local_rec := Rect2(-rec_r.size * 0.5, rec_r.size)
		if tex_tag != null:
			ci.draw_texture_rect(tex_tag, local_rec.grow_individual(12.0, 6.0, 12.0, 6.0), false, Color(1.08, 0.94, 0.80, open_a))
		else:
			TarotRenderer.draw_ornate_button(ci, local_rec, font, "", 15, "crimson", true)
		ci.draw_set_transform(rec_r.get_center(), 0.0, Vector2(rec_txt_sc, rec_txt_sc))
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2.ZERO, "归牌撤回 · 返还灵气", rec_r.size.x - 28.0, 16, Color(0.98, 0.90, 0.72, open_a), 12, 0.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var hint_y := 1232.0
	var g_gold := Color(0.84, 0.72, 0.46, 0.92 * open_a)
	var g_dim := Color(0.76, 0.62, 0.36, 0.48 * open_a)
	for side: float in [-1.0, 1.0]:
		for k in range(4):
			var bx := VIEW_W * 0.5 + side * (124.0 + float(k) * 14.0)
			ci.draw_polyline(PackedVector2Array([Vector2(bx + side * 6.0, hint_y - 6.0), Vector2(bx, hint_y), Vector2(bx + side * 6.0, hint_y + 6.0)]), g_dim if k >= 2 else g_gold, 1.8, true)
	TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(VIEW_W * 0.5, hint_y), "✦ 轻触空白处返回 ✦", 220.0, 16, g_gold, 13, 0.0)

func _transit_to(title: String, subtitle: String, on_midpoint: Callable) -> void:
	if transition_director != null and transition_director.has_method("transition_to"):
		transition_director.transition_to(title, subtitle, on_midpoint)
	else:
		on_midpoint.call()

func _enter_from_title() -> void:
	# 首次推开钟楼大门先演绎「烛火序章」世界观，老玩家则经由丝滑电影转场直入钟楼圣殿
	if not prologue_seen:
		_enter_prologue("hub")
	else:
		_transit_to("钟 楼 圣 殿", "「烛火长明，牌座已为你备好」", func() -> void:
			_enter_world_hub()
		)

func _enter_world_hub(show_welcome_if_first: bool = true) -> void:
	phase = Phase.WORLD_HUB
	hub_enter_t = 0.0
	_hub_idle_t = 0.0
	_hub_sweep_done = false
	_hub_action_lock = false
	_hub_seat_twist_t = 0.0
	_title_nav_lock = false
	hub_vault_open = false
	menu_open = false
	confirm_new_game = false
	if show_welcome_if_first and not hub_intro_seen:
		hub_intro_seen = true
		hub_intro_open = false
		if not suppress_run_save:
			_save_meta_save()
		_show_toast("欢迎步入缄默密室：点击入座开局，或切换下方五槽入口")
	queue_redraw()

func _enter_pact_pick() -> void:
	phase = Phase.PACT_PICK
	pact_enter_t = 0.0
	_pact_flip_t = 0.0
	_pact_brush_fired = [false, false, false]
	_pact_hold_idx = -1
	_pact_hold_t = 0.0
	_pact_candidate_idx = -1
	_pact_candidate_t = 0.0
	_pact_commit_lock = false
	_hub_action_lock = false
	_title_nav_lock = false
	hover_pick_idx = -1
	queue_redraw()

func _current_prologue_lines() -> Array[String]:
	return PROLOGUE_WELCOME_LINES if prologue_return_target == "hub" else PROLOGUE_LINES

func _enter_prologue(return_target: String = "pact") -> void:
	prologue_return_target = return_target
	var sub_q := "「三张秘仪暗牌，启封第零牌局」" if return_target == "hub" else "「烛火重燃，重翻命运三牌」"
	_transit_to("第 零 牌 局", sub_q, func() -> void:
		phase = Phase.PROLOGUE
		prologue_step = 0
		prologue_char_t = 0.0
		_prologue_intro_t = 0.0
		_prologue_replay_short = prologue_seen or (return_target == "chronicle")
		_prologue_top_trail.clear()
		_prologue_seal_sound_fired = false
		_prologue_wax_shards.clear()
		_prologue_finishing = false
		_title_nav_lock = false
		_hub_action_lock = false
		prologue_cards_flipped = [false, false, false]
		prologue_card_flip_t = [0.0, 0.0, 0.0]
		prologue_seal_crushed = false
		prologue_seal_t = 0.0
	)

func _finish_prologue() -> void:
	if _prologue_finishing:
		return
	_prologue_finishing = true
	prologue_seal_crushed = false
	_prologue_wax_shards.clear()
	if not prologue_seen:
		prologue_seen = true
		if not suppress_run_save:
			_save_meta_save()
	if prologue_return_target == "hub":
		_transit_to("缄 默 密 室", "「牌座已为你留出，执牌人」", func() -> void:
			_enter_world_hub(true)
		)
	elif prologue_return_target == "chronicle":
		_transit_to("钟 楼 纪 事", "", func() -> void:
			_enter_chronicle(true)
		)
	else:
		_transit_to("初 始 契 约", "「缔结旧世誓约，开启牌桌试炼」", func() -> void:
			_enter_pact_pick()
		)

func _prologue_card_rect(idx: int) -> Rect2:
	# 景深扇形三牌构图：中主牌放大居中略高，左右两牌后退微叠
	if idx == 1:
		return Rect2(224.0, 286.0, 272.0, 456.0)
	elif idx == 0:
		return Rect2(44.0, 358.0, 208.0, 354.0)
	else:
		return Rect2(468.0, 358.0, 208.0, 354.0)

func _advance_prologue() -> void:
	if _prologue_finishing:
		return
	for pi in range(3):
		if not prologue_cards_flipped[pi]:
			prologue_cards_flipped[pi] = true
			prologue_card_flip_t[pi] = 0.01
			if grimoire_fx != null and not reduced_motion:
				grimoire_fx.emit_card_dust(_prologue_card_rect(pi).get_center(), CardData.COL_GOLD_BRIGHT, 10, 60.0, 170.0, 0.44)
			if sfx != null:
				sfx.play_page_turn(1)
			return
	if not prologue_seal_crushed:
		prologue_seal_crushed = true
		prologue_seal_t = 0.0
		_prologue_seal_sound_fired = false
		_prologue_wax_shards.clear()

func _draw_wrapped_lines(center_x: float, start_y: float, text_str: String, max_chars: int, line_h: float, font_sz: int, col: Color) -> void:
	var max_w := float(maxi(6, max_chars)) * float(font_sz) * 1.04
	var lines := TarotRenderer.wrap_cn_text(font, text_str, font_sz, max_w)
	for row in range(lines.size()):
		_txt_center(Vector2(center_x, start_y + float(row) * line_h), lines[row], font_sz, col)

func _draw_prologue_overlay() -> void:
	# 零对话框三张秘仪翻牌序幕（3-Card Swipe/Flip Arcana Prologue）
	var tbg := TarotRenderer.get_tex("res://assets/ui/prologue_table_bg.png")
	var has_pro_art := (tbg != null)
	if tbg == null:
		tbg = TarotRenderer.get_tex("res://assets/ui/title_bg_cinematic.png")
	if tbg == null:
		tbg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		TarotRenderer.draw_tex_aspect_fill(self, tbg, _screen_rect, Color(0.96, 0.94, 0.90, 1.0) if has_pro_art else Color(0.52, 0.46, 0.40, 1.0))
	draw_rect(_screen_rect, Color(0.02, 0.015, 0.012, 0.20 if has_pro_art else 0.54), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 28)

	# 顶部无框双语仪式标题（贴合背景山花冠饰，移除多余分隔线与红点）
	var pro_black_f := TarotRenderer.font_display_black()
	var pro_bold_f := TarotRenderer.font_display_bold()
	var pro_latin_f := TarotRenderer.font_latin_caps()
	TarotRenderer.draw_text_outlined(self, pro_latin_f, Vector2(VIEW_W * 0.5, 92.0), "CHAPTER 0 · 序章", 17, TarotRenderer.DS_GILDED_TEXT, Color(0.03, 0.02, 0.015, 0.92), 1.3)
	TarotRenderer.draw_text_outlined(self, pro_latin_f, Vector2(VIEW_W * 0.5, 118.0), "TAROT ROGUELIKE PRELUDE", 11, Color(TarotRenderer.DS_MUTED.r, TarotRenderer.DS_MUTED.g, TarotRenderer.DS_MUTED.b, 0.90), Color(0.03, 0.02, 0.015, 0.88), 0.9)
	var skip_btn_r := BTN_PROLOGUE_SKIP
	var skip_btn_sc := _button_press_scale("prologue_skip")
	draw_set_transform(skip_btn_r.get_center(), 0.0, Vector2(skip_btn_sc, skip_btn_sc))
	TarotRenderer.draw_gothic_corner_button(self, Rect2(-skip_btn_r.size * 0.5, skip_btn_r.size), pro_bold_f, "跳 过", 14, 0.82, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var flipped_count := 0
	var last_flipped_idx := -1
	for k in range(3):
		if prologue_cards_flipped[k]:
			flipped_count += 1
			last_flipped_idx = k

	# 按 [0, 2, 1] 景深顺序绘制，接入 E 节「序章旋牌」（0-880ms 整圈累计角抛转 / 220ms 重温短版）
	var tilts := [-0.105, 0.0, 0.095]
	var draw_order: Array[int] = [0, 2, 1]
	var stack_c := Vector2(VIEW_W * 0.5, 514.0)
	for i: int in draw_order:
		var card_def: Dictionary = PROLOGUE_ARCANA[i]
		var r := _prologue_card_rect(i)
		var is_center: bool = (i == 1)
		var spin_pose := CardDealMotion.eval_prologue_spin_pose(i, stack_c, r.get_center(), tilts[i], _prologue_intro_t, _prologue_replay_short, reduced_motion)
		var intro_settled := bool(spin_pose["settled"])
		var bob := 0.0 if (reduced_motion or not intro_settled) else sin(global_time * 1.9 + float(i) * 1.3) * (4.0 if is_center else 2.5)
		var center: Vector2 = Vector2(spin_pose["pos"]) + Vector2(0.0, bob)
		var pose_scale := float(spin_pose["scale"])
		var pose_alpha := float(spin_pose["alpha"])
		var ft := prologue_card_flip_t[i]
		var yaw_deg := ft * 180.0
		var y_proj := CardDealMotion.eval_yaw_projection(yaw_deg)
		var scale_x := float(y_proj["scale_x"])
		var show_face := bool(y_proj["face_up"])
		var edge_w := float(y_proj["edge_weight"])
		var is_next: bool = (intro_settled and not prologue_cards_flipped[i] and i == flipped_count)
		var depth_tint := Color.WHITE if is_center else Color(0.84, 0.82, 0.80, 1.0)
		var dim_other_flipped := (show_face and flipped_count >= 2 and i != last_flipped_idx)
		var tilt: float = float(spin_pose["z_rot"])

		# 牌下光圈与顶牌 70 ms 金弧拖尾（画在牌下不遮画心）
		if not reduced_motion:
			var ring_a := float(spin_pose.get("ring_alpha", 0.0))
			if ring_a > 0.01:
				CardDealMotion.draw_under_ring(self, Vector2(VIEW_W * 0.5, 690.0), float(spin_pose.get("ring_u", 1.0)), ring_a, CardData.COL_GOLD_BRIGHT)
			if is_center and not _prologue_top_trail.is_empty():
				CardDealMotion.draw_corner_trail(self, _prologue_top_trail, CardData.COL_GOLD_BRIGHT, 1.0)

		# 中主牌或待翻焦点牌：暖金聚光辉光与金色星尘粒子
		if is_center or is_next:
			var g_mul := 1.15 if is_center else 0.95
			var g_r := Rect2(center - r.size * 0.72 * g_mul, r.size * 1.44 * g_mul)
			var g_alpha := ((0.28 if is_center else 0.22) + 0.10 * sin(global_time * 3.8 + float(i))) * pose_alpha
			draw_texture_rect(VfxTextures.soft_glow(), g_r, false, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, g_alpha))
			if is_center and not reduced_motion:
				for si in range(6):
					var fsi := float(si)
					var sa := fsi * TAU / 6.0 + global_time * 0.35
					var dist_x := r.size.x * 0.56 + sin(global_time * 1.4 + fsi) * 14.0
					var dist_y := r.size.y * 0.44 + cos(global_time * 1.1 + fsi * 1.7) * 20.0
					var sp := center + Vector2(cos(sa) * dist_x, sin(sa) * dist_y)
					var spar_a := (0.40 + 0.45 * sin(global_time * 3.6 + fsi * 2.1)) * pose_alpha
					draw_circle(sp, 1.8 + fmod(fsi, 2.0) * 0.8, Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, spar_a))

		# 侧立区仅画 1–2 逻辑 px 金属细边，越过 90° 才显示正面（文字绝不镜像）
		if edge_w > 0.72 and ft > 0.01 and ft < 0.99:
			CardDealMotion.draw_thin_metallic_edge(self, center, tilt, r.size.y, pose_scale, edge_w, CardData.COL_GOLD_BRIGHT, pose_alpha)
			continue

		var sh_lift := float(spin_pose.get("shadow_lift", 0.0))
		draw_set_transform(center, tilt, Vector2(scale_x * pose_scale, pose_scale))
		var local_r := Rect2(-r.size * 0.5, r.size)
		# 柔和投影随抛起留在桌面变软
		draw_rect(Rect2(local_r.position + Vector2(4.0, 12.0 + sh_lift * 0.35), local_r.size), Color(0.0, 0.0, 0.0, (0.48 if is_center else 0.40) * pose_alpha * (1.0 - clampf(sh_lift / 160.0, 0.0, 0.45))), true)
		if not show_face:
			# 保持牌背花纹纯净，不再用大红火漆或大字遮挡原画纹饰
			TarotRenderer.draw_card_back(self, local_r, 0.48 if is_next else 0.06, pose_alpha)
			if not is_center:
				draw_rect(local_r, Color(0.04, 0.03, 0.05, 0.24 * pose_alpha), true)
			if is_next:
				draw_rect(local_r.grow(1.5), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, (0.72 + 0.22 * sin(global_time * 4.2)) * pose_alpha), false, 2.4)
		else:
			var acc: Color = card_def["accent"]
			var frame_tex := TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
			if is_center:
				draw_rect(local_r.grow(2.5), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.78 * pose_alpha), false, 3.0)
			draw_rect(local_r, Color(0.08, 0.065, 0.05, 0.99 * pose_alpha), true)
			var art_r := Rect2(-local_r.size.x * 0.44, -local_r.size.y * 0.44, local_r.size.x * 0.88, local_r.size.y * 0.88)
			var art_id := str(card_def["card"])
			var ctex := TarotRenderer.get_tex("res://assets/cards/%s.png" % art_id)
			if ctex == null:
				ctex = TarotRenderer.unit_texture(art_id, 2)
			if ctex != null:
				TarotRenderer.draw_tex_aspect_fill(self, ctex, art_r, Color(depth_tint.r * 1.04, depth_tint.g * 1.01, depth_tint.b * 0.96, pose_alpha), 0.32, 1.06)
			else:
				TarotRenderer.draw_guardian(self, art_r.get_center(), art_id, 2, 0.0, 0.0, 150.0, global_time, Vector2.ZERO)
			draw_rect(art_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.86 * pose_alpha), false, 2.0)
			if frame_tex != null:
				draw_rect(local_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.88 * pose_alpha), false, 2.4)
				draw_rect(local_r.grow(-5.0), Color(acc.r, acc.g, acc.b, 0.52 * pose_alpha), false, 1.1)
			else:
				TarotRenderer.draw_brass_frame(self, local_r, 2.2, acc, true)
			var top_lbl_r := Rect2(-local_r.size.x * 0.38, -local_r.size.y * 0.468, local_r.size.x * 0.76, 26.0 if is_center else 22.0)
			draw_rect(top_lbl_r, Color(0.92, 0.87, 0.76, 0.96 * pose_alpha), true)
			draw_rect(top_lbl_r, Color(0.32, 0.24, 0.14, 0.90 * pose_alpha), false, 1.3)
			TarotRenderer.draw_text_heavy_fit(self, pro_bold_f, top_lbl_r.get_center(), "%s · %s" % [str(card_def["roman"]), str(card_def["title"]).replace(" ", "")], top_lbl_r.size.x - 10.0, 14 if is_center else 12, Color(TarotRenderer.DS_INK_DARK, pose_alpha), 10, 0.0)
			var rib_w := local_r.size.x * 0.72
			var rib_h := 36.0 if is_center else 30.0
			var rib_y := local_r.size.y * 0.335
			var rib_r := Rect2(-rib_w * 0.5, rib_y - rib_h * 0.5, rib_w, rib_h)
			var tail := 12.0
			for side: float in [-1.0, 1.0]:
				var ex := rib_r.position.x if side < 0.0 else rib_r.end.x
				var wing_pts := PackedVector2Array([
					Vector2(ex, rib_r.position.y + 3.0),
					Vector2(ex + side * tail, rib_r.position.y + 7.0),
					Vector2(ex + side * (tail * 0.45), rib_y),
					Vector2(ex + side * tail, rib_r.end.y - 7.0),
					Vector2(ex, rib_r.end.y - 3.0),
				])
				draw_colored_polygon(wing_pts, Color(0.76, 0.67, 0.50, 0.96 * pose_alpha))
				draw_polyline(PackedVector2Array([wing_pts[0], wing_pts[1], wing_pts[2], wing_pts[3], wing_pts[4]]), Color(0.32, 0.24, 0.14, 0.90 * pose_alpha), 1.2, true)
			draw_rect(Rect2(rib_r.position + Vector2(0.0, 3.0), rib_r.size), Color(0.0, 0.0, 0.0, 0.40 * pose_alpha), true)
			draw_rect(rib_r, Color(0.93, 0.88, 0.76, 0.98 * pose_alpha), true)
			draw_rect(rib_r, Color(0.42, 0.30, 0.16, 0.92 * pose_alpha), false, 1.5)
			draw_rect(rib_r.grow(-2.5), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.65 * pose_alpha), false, 0.9)
			var clean_name := str(card_def["title"]).replace(" ", "")
			TarotRenderer.draw_text_heavy_fit(self, pro_bold_f, rib_r.get_center(), clean_name, rib_r.size.x - 14.0, 20 if is_center else 16, Color(TarotRenderer.DS_INK_DARK, pose_alpha), 12, 0.0)
			# 已翻旧牌压暗 14%，突出当前刚揭开的新牌
			if dim_other_flipped:
				draw_rect(local_r, Color(0.02, 0.015, 0.012, 0.14 * pose_alpha), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if edge_w > 0.08 and ft > 0.01 and ft < 0.99:
			CardDealMotion.draw_thin_metallic_edge(self, center, tilt, r.size.y, pose_scale, edge_w, CardData.COL_GOLD_BRIGHT, pose_alpha)

	# 无框碑文语录区（居中渲染于三牌与底部羊皮卷轴之间）
	var quote_txt := "「逆命翻覆，终局将启」"
	if flipped_count > 0 and flipped_count < 3 and last_flipped_idx >= 0:
		quote_txt = "「%s」" % str(PROLOGUE_ARCANA[last_flipped_idx]["inscription"])
	var sub_txt := "PROLOGUE · THE FOOL'S RECKONING" if flipped_count >= 3 else ("PROLOGUE · THE FOOL'S RECKONING (%d/3)" % flipped_count)
	TarotRenderer.draw_text_outlined(self, pro_bold_f, Vector2(VIEW_W * 0.5, 874.0), quote_txt, 28, TarotRenderer.DS_PARCHMENT, Color(0.02, 0.015, 0.012, 0.92), 1.6)
	TarotRenderer.draw_text_outlined(self, pro_latin_f, Vector2(VIEW_W * 0.5, 914.0), sub_txt, 12, Color(TarotRenderer.DS_MUTED.r, TarotRenderer.DS_MUTED.g, TarotRenderer.DS_MUTED.b, 0.92), Color(0.02, 0.015, 0.012, 0.90), 1.0)

	# 底部全宽陈旧撕裂羊皮卷轴 + 顶部正中超大猩红火漆大章（常驻消除底部黑洞）
	var scroll_r := Rect2(-12.0, 1020.0, VIEW_W + 24.0, 272.0)
	var scroll_poly := PackedVector2Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 407
	var top_steps := 38
	for si in range(top_steps + 1):
		var u := float(si) / float(top_steps)
		var sx := lerpf(scroll_r.position.x, scroll_r.end.x, u)
		var sy := scroll_r.position.y + rng.randf_range(-10.0, 11.0)
		scroll_poly.append(Vector2(sx, sy))
	scroll_poly.append(Vector2(scroll_r.end.x, scroll_r.end.y))
	scroll_poly.append(Vector2(scroll_r.position.x, scroll_r.end.y))
	# 顶部撕裂阴影
	var sh_poly := PackedVector2Array()
	for p in scroll_poly:
		sh_poly.append(p + Vector2(0.0, -7.0))
	draw_colored_polygon(sh_poly, Color(0.0, 0.0, 0.0, 0.55))
	# 羊皮纸米白渐变填充 + 做旧纤维斑纹
	draw_colored_polygon(scroll_poly, Color("EDE3CE"))
	# 底部羊皮纸底部柔和做旧暗边 + 低调纤维斑点（消除明显大圆圈波点感）
	var c_s_top := Color(0.78, 0.69, 0.54, 0.0)
	var c_s_bot := Color(0.68, 0.56, 0.40, 0.28)
	draw_polygon(
		PackedVector2Array([Vector2(0.0, 1140.0), Vector2(VIEW_W, 1140.0), Vector2(VIEW_W, 1285.0), Vector2(0.0, 1285.0)]),
		PackedColorArray([c_s_top, c_s_top, c_s_bot, c_s_bot])
	)
	for fi in range(28):
		var fx := rng.randf_range(16.0, VIEW_W - 16.0)
		var fy := rng.randf_range(1038.0, 1265.0)
		var fr := rng.randf_range(1.2, 4.5)
		draw_circle(Vector2(fx, fy), fr, Color(0.42, 0.30, 0.16, rng.randf_range(0.06, 0.14)))
	# 内嵌双线暗金哥特装饰框 + 四角铆钉
	var inner_box := Rect2(24.0, 1054.0, VIEW_W - 48.0, 206.0)
	draw_rect(inner_box, Color(0.38, 0.28, 0.16, 0.62), false, 1.8)
	draw_rect(inner_box.grow(-6.0), Color(0.46, 0.34, 0.18, 0.42), false, 1.0)
	for rc: Vector2 in [
		Vector2(inner_box.position.x + 12.0, inner_box.position.y + 12.0),
		Vector2(inner_box.end.x - 12.0, inner_box.position.y + 12.0),
		Vector2(inner_box.position.x + 12.0, inner_box.end.y - 12.0),
		Vector2(inner_box.end.x - 12.0, inner_box.end.y - 12.0),
	]:
		draw_circle(rc, 3.6, Color(0.42, 0.32, 0.18, 0.85))
		draw_circle(rc, 1.6, Color(0.92, 0.84, 0.64, 0.85))
	# 顶部撕裂口正中超大猩红火漆大章（仅第三张真正揭开后点亮破印提示；按印后三道分叉裂纹扩至外圈 + 6 片厚蜡落边）
	var all_done := (flipped_count >= 3 and prologue_card_flip_t[0] >= 0.99 and prologue_card_flip_t[1] >= 0.99 and prologue_card_flip_t[2] >= 0.99)
	var seal_pulse := 0.6 + 0.4 * sin(global_time * 4.5)
	var seal_c := Vector2(360.0, 1024.0)
	var seal_sc := _button_press_scale("prologue_seal")
	if all_done and not prologue_seal_crushed:
		_soft_pool(seal_c, Vector2(180.0, 180.0), Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.28 * seal_pulse))
	if not prologue_seal_crushed or prologue_seal_t < 0.24:
		var seal_fade := 1.0 if not prologue_seal_crushed else clampf(1.0 - (prologue_seal_t - 0.14) / 0.10, 0.0, 1.0)
		draw_set_transform(seal_c, 0.0, Vector2(seal_sc, seal_sc))
		TarotRenderer.draw_wax_seal(self, Vector2.ZERO, 46.0)
		if prologue_seal_crushed:
			var cr_u := clampf(prologue_seal_t / 0.14, 0.0, 1.0)
			for ci in range(3):
				var theta := TAU * float(ci) / 3.0 - 0.35
				var pts := PackedVector2Array([Vector2.ZERO])
				for j in range(1, 5):
					var phi := theta + sin(float(j) * 6.9 + float(ci)) * 0.22
					pts.append(Vector2(cos(phi), sin(phi)) * (11.5 * float(j) * cr_u))
				draw_polyline(pts, Color(0.16, 0.03, 0.02, 0.92 * seal_fade), 3.2, true)
				draw_polyline(pts, Color(1.0, 0.84, 0.48, 0.90 * cr_u * seal_fade), 1.4, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for ws: Dictionary in _prologue_wax_shards:
		var wu := clampf(float(ws["t"]) / maxf(0.01, float(ws["max_t"])), 0.0, 1.0)
		var wp: Vector2 = ws["pos"]
		var wr := float(ws["size"])
		var wa := float(ws["rot"])
		var tri := PackedVector2Array([
			wp + Vector2(cos(wa), sin(wa)) * wr,
			wp + Vector2(cos(wa + 2.2), sin(wa + 2.2)) * (wr * 0.82),
			wp + Vector2(cos(wa + 4.3), sin(wa + 4.3)) * (wr * 0.92),
		])
		draw_colored_polygon(tri, Color(0.58, 0.12, 0.11, 0.92 * wu))
	# 卷轴居中大标题与英文副标
	var cta_main := "轻触翻牌 · 揭晓秘仪"
	var cta_sub := "TAP CARDS TO REVEAL · %d / 3" % flipped_count
	if all_done:
		cta_main = "火漆碎裂中..." if prologue_seal_crushed else "碾碎火漆 · 入局"
		cta_sub = "BREAK THE SEAL · ENTER THE GAME"
	TarotRenderer.draw_text_heavy_fit(self, pro_black_f, Vector2(360.0, 1144.0), cta_main, 600.0, 48, TarotRenderer.DS_INK_DARK, 28, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, pro_latin_f, Vector2(360.0, 1202.0), cta_sub, 580.0, 14, Color(0.24, 0.18, 0.12, 0.90), 10, 0.0)

func _pact_card_rect(idx: int) -> Rect2:
	var cw := 208.0
	var ch := 342.0
	var gap := 14.0
	var total_w := 3.0 * cw + 2.0 * gap
	var sx := (VIEW_W - total_w) * 0.5
	var center_lift := 14.0 if idx == 1 else 0.0
	return Rect2(sx + float(idx) * (cw + gap), 376.0 - center_lift, cw, ch)

func _pact_hit_rect(idx: int) -> Rect2:
	# 起手特色写在牌内，随契约获得的法器紧贴牌下，同属一个选择。
	return _pact_card_rect(idx).grow_individual(8, 36, 8, 174)

func _draw_pact_pick_overlay() -> void:
	# 1:1 商业级「缔结初始契约 · PACT OF ZERO」（对齐 08_pact_pick_three_oaths.png）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font
	if f_caps == null:
		f_caps = font

	var tbg := TarotRenderer.get_tex("res://assets/ui/arcana_codex_bg.png")
	if tbg == null:
		tbg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		TarotRenderer.draw_tex_aspect_fill(self, tbg, _screen_rect, Color(1.02, 0.98, 0.95, 1.0))
	draw_rect(_screen_rect, Color(0.016, 0.014, 0.018, 0.18), true)
	_soft_pool(Vector2(360.0, 580.0), Vector2(720.0, 920.0), Color(0.86, 0.68, 0.40, 0.14))
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 20)

	# 顶部左右细金装饰框 + 返回图标（套用统一按压） + 右上燕尾丝带 PACT OF ZERO
	var back_pr := BTN_ARCHIVE_BACK
	var back_ps := _button_press_scale("pact_back")
	draw_set_transform(back_pr.get_center(), 0.0, Vector2(back_ps, back_ps))
	TarotRenderer.draw_tool_icon(self, Rect2(-back_pr.size * 0.5, back_pr.size), "back")
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var ribbon_r := Rect2(506.0, 46.0, 166.0, 30.0)
	for side: float in [-1.0, 1.0]:
		var ex := ribbon_r.position.x if side < 0.0 else ribbon_r.end.x
		draw_colored_polygon(PackedVector2Array([
			Vector2(ex + side * 14.0, ribbon_r.position.y + 4.0),
			Vector2(ex + side * 6.0, ribbon_r.get_center().y),
			Vector2(ex + side * 14.0, ribbon_r.end.y - 4.0),
			Vector2(ex - side * 2.0, ribbon_r.end.y - 4.0),
			Vector2(ex - side * 2.0, ribbon_r.position.y + 4.0),
		]), Color(0.14, 0.12, 0.10, 0.92))
	draw_rect(ribbon_r, Color(0.10, 0.09, 0.09, 0.92), true)
	draw_rect(ribbon_r, Color(TarotRenderer.DS_GILDED, 0.72), false, 1.3)
	TarotRenderer.draw_text_fit(self, f_caps, ribbon_r.get_center(), "PACT OF ZERO", ribbon_r.size.x - 16.0, 11, TarotRenderer.DS_GILDED_TEXT, 9, 0.0)

	# 顶部斜切撕裂羊皮衬底 + 6字反色 Zine 主标题「缔结初始契约」+ 血渍 + 回形针
	var sheet_c := Vector2(358.0, 198.0)
	draw_set_transform(sheet_c, -0.025, Vector2.ONE)
	var sh_r := Rect2(-276.0, -78.0, 552.0, 156.0)
	TarotRenderer.draw_torn_paper_rect(self, sh_r, Color(0.76, 0.67, 0.54, 0.96), Color(0.36, 0.28, 0.18, 0.75), 31, 5.0, Vector2(3.0, 7.0), 1.0, false)
	# 左下克制血墨斑点
	draw_circle(Vector2(-214.0, 48.0), 14.0, Color(0.56, 0.10, 0.10, 0.68))
	draw_circle(Vector2(-196.0, 56.0), 6.0, Color(0.56, 0.10, 0.10, 0.62))
	draw_circle(Vector2(-228.0, 62.0), 4.2, Color(0.56, 0.10, 0.10, 0.55))
	draw_line(Vector2(-214.0, 58.0), Vector2(-214.0, 88.0), Color(0.56, 0.10, 0.10, 0.62), 2.4, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	TarotRenderer.draw_masking_tape(self, Vector2(128.0, 128.0), Vector2(96.0, 24.0), -0.42, 0.88, Color(0.11, 0.10, 0.10, 0.92))
	TarotRenderer.draw_masking_tape(self, Vector2(560.0, 124.0), Vector2(58.0, 18.0), 0.35, 0.82, Color(0.84, 0.88, 0.24, 0.78))
	TarotRenderer.draw_zine_ransom_title(self, Vector2(360.0, 178.0), ["缔", "结", "初", "始", "契", "约"], 42, 74.0, 41, [false, true, false, false, true, false], 1.0)
	TarotRenderer.draw_safety_pin(self, Vector2(568.0, 198.0), -0.82, 0.92, 0.92)
	TarotRenderer.draw_safety_pin(self, Vector2(174.0, 266.0), 0.42, 0.85, 0.90)

	# 主标题下 PACT OF ZERO 与斜贴黑底鎏金 CHOOSE YOUR OATH 签
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(326.0, 240.0), "PACT OF ZERO", 340.0, 30, TarotRenderer.DS_INK_DARK, 18, 0.0)
	var oath_c := Vector2(520.0, 286.0)
	draw_set_transform(oath_c, -0.055, Vector2.ONE)
	var or_r := Rect2(-124.0, -18.0, 248.0, 36.0)
	TarotRenderer.draw_torn_paper_rect(self, or_r, Color(0.08, 0.075, 0.07, 0.98), Color(TarotRenderer.DS_GILDED, 0.80), 93, 2.2, Vector2(2.0, 4.0), 1.0, false)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 1.0), "CHOOSE YOUR OATH", 224.0, 16, TarotRenderer.DS_GILDED_TEXT, 11, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 契约说明小签
	var hint_pill := Rect2(148.0, 316.0, 326.0, 24.0)
	TarotRenderer.draw_bordered_pill(self, hint_pill, Color(0.06, 0.05, 0.05, 0.72), Color(TarotRenderer.DS_GILDED, 0.28), 1.0, 1.0)
	TarotRenderer.draw_text_fit(self, f_body, hint_pill.get_center(), "契约决定起始牌组 · 随赠法器即刻生效", hint_pill.size.x - 18.0, 12, TarotRenderer.DS_INK_SECONDARY, 10, 0.0)

	var pact_stack_c := Vector2(VIEW_W * 0.5, 552.0)
	for i in range(CardData.STARTER_PACTS.size()):
		var pk: Dictionary = CardData.STARTER_PACTS[i]
		var pid := str(pk["id"])
		var base_rect := _pact_card_rect(i)
		var base_tilt := -0.028 if i == 0 else (0.028 if i == 2 else 0.0)
		# E 节「契约对翻」0–580 ms（替换原 pact_enter_t 位移，不在旧动画后再排一遍）
		var fp := CardDealMotion.eval_pact_flip_pose(i, pact_stack_c, base_rect.get_center(), base_tilt, _pact_flip_t, reduced_motion)
		var settled := bool(fp["settled"])
		var is_held := (_pact_hold_idx == i)
		var other_held := (_pact_hold_idx >= 0 and _pact_hold_idx != i)
		var is_hov := (i == hover_pick_idx) or is_held
		var is_center := (i == 1)
		var hold_u := clampf(_pact_hold_t / 0.10, 0.0, 1.0) if is_held else 0.0
		var lift_y := (-12.0 * CardDealMotion.ease_quad_out(hold_u)) if is_held else (-8.0 if (is_hov and settled) else 0.0)
		var center_p: Vector2 = Vector2(fp["pos"]) + Vector2(0.0, lift_y)
		var rect := Rect2(center_p - base_rect.size * 0.5, base_rect.size)
		var tilt := float(fp["z_rot"])
		var pose_scale := float(fp["scale"])
		var pose_alpha := float(fp["alpha"])
		var yaw_deg := float(fp["yaw_deg"])
		var y_proj := CardDealMotion.eval_yaw_projection(yaw_deg)
		var show_face := bool(y_proj["face_up"])
		var edge_w := float(y_proj["edge_weight"])
		var bob := 0.0 if (reduced_motion or not settled) else sin(global_time * 2.2 + float(i) * 1.1) * 2.6
		var cx := center_p.x
		var cy := center_p.y
		if grimoire_fx != null and show_face and settled:
			grimoire_fx.draw_pact_aura(self, Vector2(cx, cy), pid, global_time, is_hov or is_center)

		var ftex := TarotRenderer.get_tex(str(pk["frame"]))
		var frect := rect.grow_individual(8.0, 12.0, 8.0, 8.0)
		var is_focus := is_held or (_pact_hold_idx < 0 and (is_hov or (hover_pick_idx < 0 and is_center)))
		if is_focus and show_face:
			_soft_pool(Vector2(cx, cy), rect.size * 1.65, Color(TarotRenderer.DS_GILDED, 0.34 * pose_alpha))

		if edge_w > 0.72 and not settled:
			CardDealMotion.draw_thin_metallic_edge(self, Vector2(cx, cy), tilt, rect.size.y, pose_scale, edge_w, CardData.COL_GOLD_BRIGHT, pose_alpha)
			continue

		draw_set_transform(Vector2(cx, cy), tilt, Vector2(float(y_proj["scale_x"]) * pose_scale, pose_scale))
		var loc_r := Rect2(-rect.size * 0.5, rect.size)
		var loc_fr := Rect2(frect.position - Vector2(cx, cy), frect.size)
		if not show_face:
			TarotRenderer.draw_card_back(self, loc_r, 0.35, pose_alpha)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if edge_w > 0.08:
				CardDealMotion.draw_thin_metallic_edge(self, Vector2(cx, cy), tilt, rect.size.y, pose_scale, edge_w, CardData.COL_GOLD_BRIGHT, pose_alpha)
			continue
		if is_focus:
			# 选中/聚焦卡柔和金色外发光 + 四角复古 L 型亮金角标
			draw_rect(loc_fr.grow(7.0), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.16 * pose_alpha), true)
			draw_rect(loc_fr.grow(3.0), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.38 * pose_alpha), false, 2.0)
			var cb := 20.0
			var g_br := loc_fr.grow(5.5)
			var br_col := Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.92 * pose_alpha)
			draw_polyline(PackedVector2Array([g_br.position + Vector2(0.0, cb), g_br.position, g_br.position + Vector2(cb, 0.0)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.end.x - cb, g_br.position.y), Vector2(g_br.end.x, g_br.position.y), Vector2(g_br.end.x, g_br.position.y + cb)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.position.x, g_br.end.y - cb), Vector2(g_br.position.x, g_br.end.y), Vector2(g_br.position.x + cb, g_br.end.y)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.end.x - cb, g_br.end.y), g_br.end, Vector2(g_br.end.x, g_br.end.y - cb)]), br_col, 2.6, true)
			# 流派专属光效按 STARTER_PACTS 真实 ID 绑定（站位变化不错套）
			if not reduced_motion:
				if pid == "storm_oath":
					TarotRenderer.draw_lightning(self, Vector2(loc_fr.position.x + 8.0, loc_fr.position.y + 24.0), Vector2(loc_fr.end.x - 8.0, loc_fr.position.y + 84.0), Color(CardData.COL_STORM.r, CardData.COL_STORM.g, CardData.COL_STORM.b, 0.72 * pose_alpha), 1.8, int(global_time * 12.0) + i)
				elif pid == "wax_pact":
					var drop_p := Vector2(0.0, -34.0 + 4.0 * sin(global_time * 3.2))
					draw_circle(drop_p, 11.0, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.24 * pose_alpha))
					draw_circle(drop_p, 4.2, Color(1.0, 0.45, 0.42, 0.85 * pose_alpha))
				else:
					for rv: Vector2 in [Vector2(-loc_fr.size.x * 0.42, 0.0), Vector2(loc_fr.size.x * 0.42, 0.0)]:
						draw_circle(rv, 6.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.36 * pose_alpha))
						TarotRenderer.draw_diamond(self, rv, 4.2, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.95 * pose_alpha))
		var card_tint := Color(0.88, 0.88, 0.88, pose_alpha) if other_held else (Color(1.08, 1.06, 1.02, pose_alpha) if is_hov else Color(1.0, 1.0, 1.0, pose_alpha))
		if ftex != null:
			draw_texture_rect(ftex, Rect2(loc_fr.position + Vector2(2.0, 10.0), loc_fr.size), false, Color(0.0, 0.0, 0.0, 0.58 * pose_alpha))
			draw_texture_rect(ftex, loc_fr, false, card_tint)
		else:
			draw_rect(loc_r, Color("1A1612"), true)
			TarotRenderer.draw_brass_frame(self, loc_r, 2.4, TarotRenderer.DS_GILDED_TEXT if is_hov else TarotRenderer.DS_BRONZE_TOP, is_hov)

		# 流派主视觉
		var hero_id := str(pk["hero"])
		var ic_pos := Vector2(0.0, -22.0 + bob)
		draw_circle(ic_pos, 58.0, Color(TarotRenderer.DS_GILDED, 0.22 if is_focus else 0.10))
		if hero_id == "eclipse_mirror":
			var ctex := TarotRenderer.get_tex("res://assets/cards/eclipse_mirror.png")
			if ctex != null:
				# 哥特尖拱多边形 UV 采样：严丝合缝嵌在 frame_trap.png 雕花金拱内，彻底去除生硬细红线方框
				var hw := loc_r.size.x * 0.335
				var top_y := -loc_r.size.y * 0.325 + bob * 0.35
				var spring_y := -loc_r.size.y * 0.065 + bob * 0.35
				var bot_y := loc_r.size.y * 0.355 + bob * 0.35
				var arch_pts := PackedVector2Array()
				var arch_uvs := PackedVector2Array()
				var arch_cols := PackedColorArray()
				# 顺时针：左底 -> 左肩 -> 尖拱左弧 -> 拱顶 -> 尖拱右弧 -> 右肩 -> 右底
				var raw_pts: Array[Vector2] = [Vector2(-hw, bot_y), Vector2(-hw, spring_y)]
				for k in range(1, 7):
					var t := float(k) / 6.0
					var px := lerpf(-hw, 0.0, t)
					var py := spring_y - sin(t * PI * 0.5) * (spring_y - top_y)
					raw_pts.append(Vector2(px, py))
				for k in range(1, 7):
					var t := float(k) / 6.0
					var px := lerpf(0.0, hw, t)
					var py := top_y + (1.0 - cos(t * PI * 0.5)) * (spring_y - top_y)
					raw_pts.append(Vector2(px, py))
				raw_pts.append(Vector2(hw, bot_y))
				for pt: Vector2 in raw_pts:
					arch_pts.append(pt)
					var u := clampf(0.18 + ((pt.x + hw) / (hw * 2.0)) * 0.64, 0.0, 1.0)
					var v := clampf(0.12 + ((pt.y - top_y) / (bot_y - top_y)) * 0.74, 0.0, 1.0)
					arch_uvs.append(Vector2(u, v))
					arch_cols.append(Color(1.06, 1.02, 0.98, 1.0))
				draw_polygon(arch_pts, arch_cols, arch_uvs, ctex)
				# 柔和内拱金暗过渡边
				var closed_arch := PackedVector2Array(arch_pts)
				closed_arch.append(arch_pts[0])
				draw_polyline(closed_arch, Color(0.56, 0.22, 0.16, 0.42), 1.6, true)
				draw_polyline(closed_arch, Color(TarotRenderer.DS_GILDED, 0.42), 1.0, true)
		else:
			TarotRenderer.draw_guardian(self, ic_pos, hero_id, 2, 0.0, 0.0, 146.0, 0.0, Vector2.ZERO)

		# 干净的米色毛边撕纸名牌（移至卡底，彻底去除脏暗半透明黑底说明框）
		var ban_r := Rect2(-loc_r.size.x * 0.5 + 12.0, loc_r.size.y * 0.5 - 52.0, loc_r.size.x - 24.0, 48.0)
		var name_col := Color(0.56, 0.12, 0.12, 1.0) if is_center else TarotRenderer.DS_INK_DARK
		TarotRenderer.draw_torn_paper_rect(self, ban_r, Color(0.94, 0.89, 0.79, 0.98), Color(0.46, 0.34, 0.18, 0.72), 137 + i * 17, 2.8, Vector2(2.0, 4.0), 1.0, false)
		TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, ban_r.position.y + 18.0), str(pk["name"]), ban_r.size.x - 16.0, 22, name_col, 14, 0.0)
		TarotRenderer.draw_text_fit(self, f_bold, Vector2(0.0, ban_r.position.y + 37.0), "%s · %s" % [str(pk["tag"]), str(pk["opening"])], ban_r.size.x - 14.0, 12, Color(0.22, 0.14, 0.08, 0.98), 9, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 顶部火漆/胶带与「高风险·高收益」黄签在世界坐标绘制，避免重置卡片旋转变换
		if is_center:
			TarotRenderer.draw_wax_seal(self, Vector2(cx, frect.position.y + 4.0), 22.0)
			draw_set_transform(Vector2(cx - 24.0, rect.position.y + 42.0), -0.14, Vector2.ONE)
			var risk_r := Rect2(-78.0, -16.0, 156.0, 32.0)
			TarotRenderer.draw_torn_paper_rect(self, risk_r, Color(0.95, 0.90, 0.42, 0.98), Color(0.32, 0.28, 0.08, 0.65), 69, 2.4, Vector2(2.0, 3.0), 1.0, false)
			TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, 1.0), "高风险 · 高收益", 142.0, 16, TarotRenderer.DS_INK_DARK, 11, 0.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			TarotRenderer.draw_masking_tape(self, Vector2(cx, frect.position.y + 2.0), Vector2(72.0, 18.0), -0.06 if i == 0 else 0.06, 0.90, Color(0.11, 0.10, 0.10, 0.92))

		# 卡片下方：细金垂链 + 古铜大圆章法器（按住时铜坠下沉 5 px 并偏转 8°，权衡细线落向铜坠）+ 毛边羊皮短签
		var name_a := float(fp.get("name_alpha", 1.0))
		var rdata: Dictionary = CardData.RELICS[str(pk["relic"])]
		var sink_y := (5.0 * CardDealMotion.ease_quad_out(hold_u)) if is_held else 0.0
		var medal_rot := deg_to_rad(8.0) * clampf((_pact_hold_t - 0.10) / 0.22, 0.0, 1.0) if is_held else 0.0
		var medal_c := Vector2(cx, frect.end.y + 62.0 + sink_y)
		var chain_top := frect.end.y + 2.0
		var chain_bot := medal_c.y - 36.0
		var link_y := chain_top
		while link_y < chain_bot:
			draw_arc(Vector2(cx, link_y + 3.0), 3.0, 0.0, TAU, 10, Color(TarotRenderer.DS_BRONZE_TOP, name_a), 1.4, true)
			link_y += 7.0
		if is_held:
			draw_line(Vector2(cx, cy + 44.0), medal_c + Vector2(0.0, -34.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * hold_u), 1.8, true)
		TarotRenderer.draw_diamond(self, Vector2(cx, chain_top), 3.5, Color(TarotRenderer.DS_GILDED_TEXT, name_a))
		# 古铜雕纹圆章
		draw_set_transform(medal_c, medal_rot, Vector2.ONE)
		draw_circle(Vector2(0.0, 5.0), 38.0, Color(0.0, 0.0, 0.0, 0.54 * name_a))
		draw_circle(Vector2.ZERO, 37.0, Color(0.32, 0.26, 0.16, 0.98 * name_a))
		draw_circle(Vector2.ZERO, 32.0, Color(0.20, 0.16, 0.10, 0.98 * name_a))
		draw_arc(Vector2.ZERO, 36.0, 0.0, TAU, 36, Color(TarotRenderer.DS_GILDED_TEXT if is_hov else TarotRenderer.DS_BRONZE_TOP, name_a), 2.2, true)
		draw_arc(Vector2.ZERO, 29.0, 0.0, TAU, 32, Color(TarotRenderer.DS_GILDED, 0.55 * name_a), 1.1, true)
		TarotRenderer.draw_relic_icon(self, Vector2.ZERO, 26.0, rdata["symbol"], true, false, name_a)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 毛边羊皮短签（按住加深描边）
		var short_r := Rect2(cx - 94.0, medal_c.y + 52.0, 188.0, 42.0)
		var short_rim := TarotRenderer.DS_GILDED_TEXT if is_held else Color(0.46, 0.36, 0.22, 0.65)
		TarotRenderer.draw_torn_paper_rect(self, short_r, Color(0.92, 0.88, 0.79, 0.98), short_rim, 173 + i * 19, 3.0, Vector2(2.0, 4.0), name_a, is_held)
		TarotRenderer.draw_text_heavy_fit(self, f_black, short_r.get_center(), str(rdata["short"]), short_r.size.x - 16.0, 16, Color(TarotRenderer.DS_INK_DARK, name_a), 11, 0.0)

	# 底部状态纸签：随按住动态显示当前牌名（不伪装成二次确认按钮）
	var foot_r := Rect2(108.0, 1086.0, 504.0, 82.0)
	var foot_lbl := "轻点一张 · 缔结契约"
	if _pact_hold_idx >= 0 and _pact_hold_idx < CardData.STARTER_PACTS.size():
		foot_lbl = "松手缔结 · %s" % str(CardData.STARTER_PACTS[_pact_hold_idx]["name"])
	elif hover_pick_idx >= 0 and hover_pick_idx < CardData.STARTER_PACTS.size():
		foot_lbl = "轻点缔结 · %s" % str(CardData.STARTER_PACTS[hover_pick_idx]["name"])
	TarotRenderer.draw_torn_strip_button(self, foot_r, font, foot_lbl, 26, "crimson", true, 0.55 if _pact_hold_idx >= 0 else 0.22, 1.0, "top_center", " ")
	TarotRenderer.draw_safety_pin(self, Vector2(184.0, 1082.0), -0.68, 0.92, 0.94)
	TarotRenderer.draw_safety_pin(self, Vector2(548.0, 1088.0), 0.72, 0.92, 0.94)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, 1212.0), "PRESS TO COMPARE · RELEASE TO FORGE OATH", 540.0, 12, Color(TarotRenderer.DS_INK_SECONDARY, 0.82), 9, 0.0)

func _archive_tab_rect(idx: int) -> Rect2:
	# 1:1 对齐 04_arcana_codex.png 顶部四枚页签（全部 / 守卫 / 陷阱 / 神兽配方）
	var widths := [88.0, 88.0, 88.0, 122.0]
	var gap := 8.0
	var x := 46.0
	for i in range(idx):
		x += widths[i] + gap
	return Rect2(x, 140.0, widths[clampi(idx, 0, 3)], 44.0)

func _get_archive_items() -> Array[String]:
	var out: Array[String] = []
	if archive_tab == 3:
		for f: Dictionary in CardData.FUSIONS:
			out.append(str(f.get("a", "")) + "+" + str(f.get("b", "")) + "+" + str(f.get("result", "")))
		return out
	if archive_tab == 0:
		# 全部总览：首屏前 6 格精选展示（含居中发光原典神兽）+ 其余所有卡牌
		var featured := ["knight", "obsidian_seraph", "spike_trap", "plague_hydra", "owl", "eclipse_mirror"]
		for fid in featured:
			if CardData.has_card(fid):
				out.append(fid)
		for ck in CardData.CARDS.keys():
			var s_ck := str(ck)
			if not out.has(s_ck):
				out.append(s_ck)
		return out
	for ck in CardData.CARDS.keys():
		var c_t := int(CardData.CARDS[ck]["type"])
		if archive_tab == 1 and c_t == CardData.CardType.UNIT:
			out.append(str(ck))
		elif archive_tab == 2 and (c_t == CardData.CardType.TRAP or c_t == CardData.CardType.SPELL):
			out.append(str(ck))
	return out

func _archive_item_base_id(item_id: String) -> String:
	return item_id.trim_suffix("#3")

func _archive_card_rect(local_i: int, page: int) -> Rect2:
	# 3 列 × 3 行高密度塔罗陈列格（1:1 对齐 04_arcana_codex.png）
	var slide := (float(page) - archive_scroll_page) * ARCHIVE_BOOK_RECT.size.x
	var col := local_i % 3
	var row := local_i / 3
	var cw := 184.0
	var ch := 264.0
	var pos := Vector2(56.0 + float(col) * (cw + 28.0) + slide, 224.0 + float(row) * (ch + 22.0))
	var reveal := smoothstep(0.0, 0.26, archive_reveal_t)
	pos.y += 10.0 * (1.0 - reveal)
	if page == archive_page and not archive_touch_active and local_i == archive_hover_idx:
		pos.y -= 5.0
	return Rect2(pos, Vector2(cw, ch))

func _archive_card_hit_rect(local_i: int) -> Rect2:
	return _archive_card_rect(local_i, archive_page).grow(6.0).intersection(ARCHIVE_BOOK_RECT)

func _is_archive_card_unlocked(card_id: String, grid_idx: int) -> bool:
	if archive_tab == 3:
		return true
	if discovered_cards.has(card_id):
		return true
	# 默认展示首屏前 6 张代表卡（第 3 行未发现卡牌呈剪影铜锁态，1:1 呼应设计稿收藏探索感）
	if archive_tab == 0 and grid_idx < 6:
		return true
	var starters := ["owl", "wolf", "eagle", "knight", "spike_trap", "eclipse_mirror"]
	return starters.has(card_id)

func _draw_archive_padlock(center: Vector2, alpha: float) -> void:
	# 复古黄铜挂锁矢量图标（未解锁剪影卡中央，加强阴影与金属高光）
	var brass := Color(0.76, 0.62, 0.36, 0.96 * alpha)
	var brass_hi := Color(0.96, 0.84, 0.56, 0.98 * alpha)
	var dark := Color(0.06, 0.045, 0.035, 0.96 * alpha)
	draw_circle(center + Vector2(0.0, 4.0), 28.0, Color(0.0, 0.0, 0.0, 0.38 * alpha))
	draw_arc(center + Vector2(0.0, -14.0), 12.5, PI, TAU, 18, Color(0.0, 0.0, 0.0, 0.55 * alpha), 6.2, true)
	draw_arc(center + Vector2(0.0, -14.0), 12.0, PI, TAU, 18, brass, 4.2, true)
	draw_arc(center + Vector2(-1.0, -15.0), 10.5, PI * 1.12, PI * 1.65, 12, brass_hi, 1.4, true)
	var body := Rect2(center.x - 18.0, center.y - 12.0, 36.0, 32.0)
	draw_rect(Rect2(body.position + Vector2(1.5, 4.0), body.size), Color(0.0, 0.0, 0.0, 0.46 * alpha), true)
	draw_rect(body.grow(2.0), dark, true)
	draw_polygon(
		PackedVector2Array([body.position, Vector2(body.end.x, body.position.y), body.end, Vector2(body.position.x, body.end.y)]),
		PackedColorArray([brass_hi, brass_hi, Color(0.56, 0.42, 0.20, 0.96 * alpha), Color(0.56, 0.42, 0.20, 0.96 * alpha)])
	)
	draw_rect(body, brass_hi, false, 1.5)
	draw_rect(body.grow(-3.0), Color(0.28, 0.20, 0.09, 0.55 * alpha), false, 1.0)
	draw_circle(center + Vector2(0.0, 1.0), 4.6, dark)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-2.4, 2.0), center + Vector2(2.4, 2.0),
		center + Vector2(4.0, 12.0), center + Vector2(-4.0, 12.0),
	]), dark)

func _draw_archive_item(item: String, rect: Rect2, hovered: bool, alpha: float, global_idx: int = 0) -> void:
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	var is_fusion_recipe := item.contains("+")
	var base_id := _archive_item_base_id(item)
	var recipe_sub := ""
	if is_fusion_recipe:
		var parts := item.split("+")
		if parts.size() >= 3:
			base_id = str(parts[2])
			recipe_sub = "%s × %s" % [CardData.CARDS[parts[0]]["name"], CardData.CARDS[parts[1]]["name"]]
	if not CardData.has_card(base_id):
		return
	var cdef: Dictionary = CardData.CARDS[base_id]
	var ctype := int(cdef.get("type", CardData.CardType.UNIT))
	var ctier := int(cdef.get("tier", 1))
	var is_mythic := (ctier >= 2) or is_fusion_recipe or item.ends_with("#3")
	var unlocked := _is_archive_card_unlocked(base_id, global_idx)

	# 原典神兽双层璀璨金光外晕 / 悬停金光反馈（打开鉴赏或减弱动态时立即停止扫光）
	var allow_sheen := (inspect_card_id == "") and (not _archive_pull_active) and (not reduced_motion)
	if unlocked and is_mythic:
		var pulse := (0.76 + 0.24 * sin(global_time * 3.0 + float(global_idx))) if allow_sheen else 0.84
		_soft_pool(rect.get_center(), rect.size * 1.55, Color(1.0, 0.80, 0.30, 0.34 * pulse * alpha))
		_soft_pool(rect.get_center(), rect.size * 1.18, Color(1.0, 0.92, 0.60, 0.26 * pulse * alpha))
		draw_rect(rect.grow(5.0), Color(1.0, 0.82, 0.34, 0.32 * pulse * alpha), false, 2.8)
		draw_rect(rect.grow(2.0), Color(1.0, 0.92, 0.64, 0.90 * pulse * alpha), false, 1.8)
		for sp_off: Vector2 in [
			Vector2(-6.0, 12.0), Vector2(rect.size.x + 6.0, 26.0),
			Vector2(-5.0, rect.size.y - 24.0), Vector2(rect.size.x + 5.0, rect.size.y - 36.0),
		]:
			TarotRenderer.draw_diamond(self, rect.position + sp_off, 3.6, Color(1.0, 0.94, 0.68, 0.82 * pulse * alpha))
	elif hovered:
		_soft_pool(rect.get_center(), rect.size * 1.32, Color(TarotRenderer.DS_GILDED, 0.28 * alpha))
		draw_rect(rect.grow(2.5), Color(TarotRenderer.DS_GILDED_TEXT, 0.78 * alpha), false, 1.8)

	# 卡底投影与鎏金塔罗底框（frame_unit 裁去顶部 14px 绿边）
	draw_rect(Rect2(rect.position + Vector2(0.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.56 * alpha), true)
	draw_rect(rect, Color(0.065, 0.052, 0.048, 0.98 * alpha), true)
	var frame_path := "res://assets/ui/frame_unit.png" if ctype == CardData.CardType.UNIT else ("res://assets/ui/frame_trap.png" if ctype == CardData.CardType.TRAP else "res://assets/ui/frame_spell.png")
	var frame_tex := TarotRenderer.get_tex(frame_path)
	var frame_tint := Color(1.06, 0.96, 0.74, alpha) if (unlocked and is_mythic) else (Color(0.92, 0.86, 0.76, 0.95 * alpha) if unlocked else Color(0.38, 0.35, 0.34, 0.72 * alpha))
	if frame_tex != null:
		if ctype == CardData.CardType.UNIT:
			draw_texture_rect_region(frame_tex, rect, Rect2(0.0, 14.0, 800.0, 1172.0), frame_tint)
		else:
			draw_texture_rect(frame_tex, rect, false, frame_tint)
	else:
		TarotRenderer.draw_brass_frame(self, rect, 2.0, CardData.COL_GOLD_BRIGHT if is_mythic else CardData.COL_BRASS, unlocked)

	# 中央立绘内窗（透明抠图守卫/神兽补彩绘玻璃日轮或红金星芒圣坛底图）
	var art_r := Rect2(rect.position.x + 14.0, rect.position.y + 22.0, rect.size.x - 28.0, rect.size.y - 84.0)
	draw_rect(art_r, Color(0.045, 0.038, 0.052, 0.98 * alpha), true)
	var full_card_tex := TarotRenderer.get_tex("res://assets/cards/%s.png" % base_id)
	var is_cutout_unit := (full_card_tex == null)
	var ctex := full_card_tex
	if ctex == null:
		ctex = TarotRenderer.unit_texture(base_id, 2 if is_mythic else 1)

	if unlocked:
		if is_cutout_unit:
			if is_mythic:
				var bg_t2 := TarotRenderer.get_tex("res://assets/ui/card_base_t2.png")
				if bg_t2 != null:
					draw_texture_rect_region(bg_t2, art_r, Rect2(24.0, 24.0, 592.0, 860.0), Color(1.06, 0.98, 0.88, 0.98 * alpha))
				_soft_pool(art_r.get_center() + Vector2(0.0, -24.0), art_r.size * Vector2(1.18, 0.92), Color(1.0, 0.84, 0.44, 0.34 * alpha))
			else:
				var glass_bg := TarotRenderer.get_tex("res://assets/ui/ui_report_card_stained_glass_bg.png")
				if glass_bg != null:
					draw_texture_rect_region(glass_bg, art_r, Rect2(130.0, 44.0, 584.0, 960.0), Color(0.88, 0.86, 0.94, 0.96 * alpha))
				_soft_pool(art_r.get_center() + Vector2(0.0, -26.0), art_r.size * Vector2(1.05, 0.84), Color(1.0, 0.88, 0.56, 0.24 * alpha))
			if ctex != null:
				var src_u := CardShowcase.portrait_source_rect(ctex)
				var u_asp := src_u.size.x / maxf(1.0, src_u.size.y)
				var draw_h := minf(art_r.size.y * 0.99, (art_r.size.x * 1.04) / maxf(0.1, u_asp))
				var draw_w := draw_h * u_asp
				var dst_u := Rect2(art_r.get_center().x - draw_w * 0.5, art_r.end.y - draw_h, draw_w, draw_h)
				var shadow_u := Rect2(dst_u.position + Vector2(1.5, 2.5), dst_u.size)
				draw_texture_rect_region(ctex, shadow_u, src_u, Color(0.04, 0.02, 0.02, 0.34 * alpha))
				draw_texture_rect_region(ctex, dst_u, src_u, Color(1.04, 1.01, 0.97, alpha))
		elif ctex != null:
			TarotRenderer.draw_tex_aspect_fill(self, ctex, art_r, Color(1.05, 1.01, 0.96, alpha), 0.30, 1.03)
	else:
		draw_rect(art_r, Color(0.05, 0.055, 0.088, 0.98 * alpha), true)
		_soft_pool(art_r.get_center() + Vector2(0.0, -10.0), art_r.size * 0.98, Color(0.36, 0.34, 0.56, 0.36 * alpha))
		if ctex != null:
			if is_cutout_unit:
				var src_s := CardShowcase.portrait_source_rect(ctex)
				var s_asp := src_s.size.x / maxf(1.0, src_s.size.y)
				var sh_h := minf(art_r.size.y * 0.96, (art_r.size.x * 0.98) / maxf(0.1, s_asp))
				var sh_w := sh_h * s_asp
				draw_texture_rect_region(ctex, Rect2(art_r.get_center().x - sh_w * 0.5, art_r.end.y - sh_h, sh_w, sh_h), src_s, Color(0.11, 0.125, 0.18, 0.88 * alpha))
			else:
				TarotRenderer.draw_tex_aspect_fill(self, ctex, art_r, Color(0.11, 0.125, 0.18, 0.90 * alpha), 0.30, 1.04)
		draw_rect(art_r, Color(0.025, 0.03, 0.048, 0.28 * alpha), true)
	draw_rect(art_r, Color(CardData.COL_GOLD_BRIGHT if (unlocked and is_mythic) else CardData.COL_BRASS, (0.90 if unlocked else 0.36) * alpha), false, 1.5)

	# 顶部居中立体宝石灵气圆珠（已解锁显示费用，未解锁显示 ?）
	var orb_c := Vector2(rect.get_center().x, rect.position.y + 18.0)
	var orb_col := Color(0.68, 0.44, 0.12, 0.98 * alpha) if (unlocked and is_mythic) else (Color(0.38, 0.22, 0.58, 0.98 * alpha) if (unlocked and ctype == CardData.CardType.UNIT) else (Color(0.58, 0.16, 0.20, 0.98 * alpha) if unlocked else Color(0.15, 0.14, 0.15, 0.96 * alpha)))
	draw_circle(orb_c + Vector2(0.0, 2.5), 16.5, Color(0.0, 0.0, 0.0, 0.50 * alpha))
	draw_circle(orb_c, 16.0, Color(0.09, 0.07, 0.05, 0.96 * alpha))
	draw_circle(orb_c, 14.2, orb_col)
	draw_arc(orb_c + Vector2(-1.0, -1.0), 10.2, PI * 1.08, PI * 1.72, 12, Color(1.0, 0.96, 0.88, 0.38 * alpha), 2.2, true)
	draw_arc(orb_c, 14.8, 0.0, TAU, 24, CardData.COL_GOLD_BRIGHT if unlocked else Color(0.55, 0.48, 0.36, 0.72 * alpha), 1.7, true)
	draw_arc(orb_c, 12.2, 0.0, TAU, 20, Color(1.0, 0.92, 0.68, 0.30 * alpha), 0.9, true)
	var cost_str := str(int(cdef.get("cost", 2))) if unlocked else "?"
	TarotRenderer.draw_text_heavy_fit(self, f_black, orb_c + Vector2(0.0, 0.5), cost_str, 24.0, 16, Color(1.0, 0.96, 0.88, alpha) if unlocked else Color(0.68, 0.62, 0.50, 0.88 * alpha), 12, 0.0)

	if not unlocked:
		_draw_archive_padlock(art_r.get_center() + Vector2(0.0, 8.0), alpha)
		TarotRenderer.draw_text_fit(self, f_bold, Vector2(rect.get_center().x, rect.end.y - 34.0), "牌局遭遇解锁", rect.size.x - 24.0, 12, Color(0.76, 0.68, 0.54, 0.86 * alpha), 10, 0.8)
		return

	# 底部做旧羊皮纸铭牌条（毛边撕纸 + 双微黄铜铆钉）
	var plate_r := Rect2(rect.position.x + 12.0, rect.end.y - 54.0, rect.size.x - 24.0, 28.0)
	TarotRenderer.draw_torn_paper_rect(self, plate_r, Color(0.90, 0.84, 0.71, 0.98), Color(0.46, 0.34, 0.18, 0.88), 31 + global_idx * 7, 1.8, Vector2(1.0, 2.5), alpha, is_mythic)
	draw_circle(Vector2(plate_r.position.x + 7.5, plate_r.get_center().y), 1.8, Color(0.46, 0.34, 0.16, 0.92 * alpha))
	draw_circle(Vector2(plate_r.end.x - 7.5, plate_r.get_center().y), 1.8, Color(0.46, 0.34, 0.16, 0.92 * alpha))
	var prefix := "神兽" if is_mythic else ("守卫" if ctype == CardData.CardType.UNIT else ("陷阱" if ctype == CardData.CardType.TRAP else "术法"))
	var title_str := "%s · %s" % [prefix, str(cdef.get("name", base_id))]
	TarotRenderer.draw_text_heavy_fit(self, f_bold, plate_r.get_center(), title_str, plate_r.size.x - 20.0, 13, Color(0.11, 0.075, 0.045, alpha), 10, 0.0)

	# 底部星级或融合配方小字
	if is_fusion_recipe and recipe_sub != "":
		TarotRenderer.draw_text_fit(self, f_bold, Vector2(rect.get_center().x, rect.end.y - 14.0), recipe_sub, rect.size.x - 16.0, 11, Color(CardData.COL_GOLD_BRIGHT, alpha), 9, 0.9)
	else:
		var stars := "★★★★★" if is_mythic else "★★★★"
		TarotRenderer.draw_text_outlined(self, f_bold, Vector2(rect.get_center().x, rect.end.y - 14.0), stars, 12, Color(CardData.COL_GOLD_BRIGHT, alpha), Color(0.04, 0.02, 0.015, 0.92), 1.1)

	# 原典神兽左上倾斜做旧撕纸印签（1:1 对齐 04_arcana_codex.png）
	if is_mythic:
		var tag_c := Vector2(rect.position.x + 34.0, rect.position.y + 4.0)
		draw_set_transform(tag_c, -0.15, Vector2.ONE)
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-47.0, -14.5, 94.0, 29.0), Color(0.93, 0.87, 0.74, 0.99), Color(0.50, 0.38, 0.20, 0.82), 91 + global_idx * 11, 2.4, Vector2(2.0, 3.5), alpha, true)
		TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, 0.5), "原典神兽", 82.0, 14, Color(0.10, 0.06, 0.03, alpha), 11, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_archive_overlay() -> void:
	# 1:1 商业级「秘仪牌典 · ARCANA CODEX」（对齐 04_arcana_codex.png）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_caps := TarotRenderer.font_latin_caps()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_caps == null:
		f_caps = font

	var bg := TarotRenderer.get_tex("res://assets/ui/arcana_codex_bg.png")
	if bg != null:
		TarotRenderer.draw_stage_backdrop(self, bg, _screen_rect, Color.WHITE, 108, 1160)
		TarotRenderer.draw_edge_texture(self, _screen_rect, TarotRenderer.get_tex("res://assets/ui/workshop_forge_bg.png"), Color(1.0, 0.87, 0.74, 0.82))
	else:
		draw_rect(_screen_rect, Color(0.055, 0.048, 0.058, 1.0), true)

	# 内部陈列区柔和黑曜遮罩，彻底消除背景左上斜穿页签与卡牌的金线，保留外框四角雕花
	var inner_r := Rect2(42.0, 128.0, VIEW_W - 84.0, 1020.0)
	draw_rect(inner_r, Color(0.052, 0.048, 0.054, 0.88), true)
	draw_rect(inner_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.24), false, 1.2)
	_soft_pool(Vector2(360.0, 560.0), Vector2(680.0, 740.0), Color(TarotRenderer.DS_GILDED, 0.09))

	# 顶部左标题区（< 秘仪牌典 / ARCANA CODEX）
	var top_y := 40.0
	TarotRenderer.draw_round_tool(self, BTN_ARCHIVE_BACK, "back")
	TarotRenderer.draw_text_outlined(self, f_black, Vector2(158.0, top_y + 18.0), "秘仪牌典", 34, TarotRenderer.DS_GILDED_TEXT, Color(0.04, 0.025, 0.015, 0.95), 1.6)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(158.0, top_y + 46.0), "ARCANA CODEX", 168.0, 11, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.88), 9, 0.6)

	# 顶部右三枚圆润闭合资源状态胶囊（配微矢量图标）+ 齿轮设置
	var pill_y := top_y + 6.0
	var p1 := Rect2(254.0, pill_y, 114.0, 38.0)
	TarotRenderer.draw_bordered_pill(self, p1, Color(0.08, 0.072, 0.088, 0.94), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65), 1.2, 1.0)
	TarotRenderer.draw_diamond(self, Vector2(p1.position.x + 19.0, p1.get_center().y), 5.5, CardData.COL_IVORY_LIGHT)
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p1.get_center().x + 10.0, p1.get_center().y), "%d" % stardust, p1.size.x - 38.0, 17, CardData.COL_IVORY_LIGHT, 11, 0.8)
	var p2 := Rect2(376.0, pill_y, 102.0, 38.0)
	TarotRenderer.draw_bordered_pill(self, p2, Color(0.08, 0.072, 0.095, 0.94), Color(0.62, 0.46, 0.92, 0.72), 1.2, 1.0)
	TarotRenderer.draw_diamond(self, Vector2(p2.position.x + 18.0, p2.get_center().y), 5.5, Color(0.76, 0.58, 1.0, 1.0))
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p2.get_center().x + 10.0, p2.get_center().y), "%d" % maxi(highest_wave * 120 + race_matches * 45, 420), p2.size.x - 36.0, 17, Color(0.88, 0.80, 1.0, 1.0), 11, 0.8)
	var p3 := Rect2(486.0, pill_y, 138.0, 38.0)
	TarotRenderer.draw_bordered_pill(self, p3, Color(0.13, 0.064, 0.072, 0.94), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.72), 1.2, 1.0)
	var eye_c := Vector2(p3.position.x + 19.0, p3.get_center().y)
	draw_arc(eye_c, 5.5, 0.0, TAU, 14, Color(0.96, 0.46, 0.44, 0.95), 1.3, true)
	draw_circle(eye_c, 2.2, Color(1.0, 0.74, 0.68, 0.98))
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p3.get_center().x + 10.0, p3.get_center().y), "厄兆: %d阶" % calamity_level, p3.size.x - 34.0, 16, CardData.COL_IVORY_LIGHT, 10, 0.8)
	TarotRenderer.draw_round_tool(self, BTN_ARCHIVE_GEAR, "gear", menu_open)

	# 四枚哥特铭牌筛选页签（复用 ui_gothic_tag_plaque.png，略收窄左右扩边避免尖耳互碰）+ 120 ms 滑移铜片指示
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var tabs := ["全部", "守卫", "陷阱", "神兽配方"]
	var cur_tab_r := _archive_tab_rect(archive_tab)
	var slide_e := 1.0 - pow(1.0 - clampf(_archive_tab_slide_t, 0.0, 1.0), 3.0)
	var brass_cx := lerpf(_archive_tab_slide_from if _archive_tab_slide_from > 1.0 else cur_tab_r.get_center().x, cur_tab_r.get_center().x, slide_e)
	var brass_bar := Rect2(brass_cx - cur_tab_r.size.x * 0.42, cur_tab_r.end.y + 3.0, cur_tab_r.size.x * 0.84, 3.0)
	draw_rect(brass_bar, Color(CardData.COL_GOLD_BRIGHT, 0.94), true)
	for idx in range(tabs.size()):
		var rect := _archive_tab_rect(idx)
		var draw_r := rect.grow_individual(3.0, 5.0, 3.0, 5.0)
		var active := (archive_tab == idx)
		if active:
			_soft_pool(Vector2(brass_cx, rect.get_center().y), Vector2(rect.size.x + 36.0, 60.0), Color(TarotRenderer.DS_GILDED, 0.30))
		if tex_tag != null:
			draw_texture_rect(tex_tag, Rect2(draw_r.position + Vector2(0.0, 3.0), draw_r.size), false, Color(0.0, 0.0, 0.0, 0.42))
			draw_texture_rect(tex_tag, draw_r, false, Color(1.26, 1.10, 0.78, 1.0) if active else Color(0.72, 0.68, 0.64, 0.92))
		else:
			TarotRenderer.draw_bordered_pill(self, rect, Color(0.22, 0.16, 0.08, 0.96) if active else Color(0.085, 0.075, 0.072, 0.90), CardData.COL_GOLD_BRIGHT if active else Color(CardData.COL_BRASS, 0.55), 1.4, 1.0)
		TarotRenderer.draw_text_fit(self, f_bold, rect.get_center(), tabs[idx], rect.size.x - 10.0, 16 if active else 15, TarotRenderer.DS_GILDED_TEXT if active else TarotRenderer.DS_INK_SECONDARY, 12, 1.0)

	var total_cards := CardData.CARDS.size()
	var unlocked_cnt := maxi(mini(total_cards, discovered_cards.size()), mini(total_cards, 6))
	var prog_ratio := clampf(float(unlocked_cnt) / maxf(1.0, float(total_cards)), 0.0, 1.0)
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(574.0, 149.0), "收藏进度: %d/%d" % [unlocked_cnt, total_cards], 192.0, 14, CardData.COL_IVORY_LIGHT, 11, 0.9)
	var bar_r := Rect2(476.0, 168.0, 196.0, 12.0)
	TarotRenderer.draw_bordered_pill(self, bar_r, Color(0.06, 0.05, 0.045, 0.96), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.72), 1.2, 1.0)
	if prog_ratio > 0.01:
		var fw := maxf(10.0, (bar_r.size.x - 6.0) * prog_ratio)
		var fill_r := Rect2(bar_r.position.x + 3.0, bar_r.position.y + 3.0, fw, bar_r.size.y - 6.0)
		var c_l := Color(0.66, 0.48, 0.20, 1.0)
		var c_r := Color(1.0, 0.90, 0.56, 1.0)
		draw_polygon(
			PackedVector2Array([fill_r.position, Vector2(fill_r.end.x, fill_r.position.y), fill_r.end, Vector2(fill_r.position.x, fill_r.end.y)]),
			PackedColorArray([c_l, c_r, c_r, c_l])
		)
		draw_circle(Vector2(fill_r.end.x, fill_r.get_center().y), 4.6, Color(1.0, 0.90, 0.56, 0.34))
		draw_circle(Vector2(fill_r.end.x, fill_r.get_center().y), 2.2, Color(1.0, 0.97, 0.84, 0.94))

	# 页签下方鎏金分割线
	TarotRenderer.draw_fade_rule(self, Vector2(360.0, 202.0), 616.0, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.72))
	TarotRenderer.draw_diamond(self, Vector2(360.0, 202.0), 4.2, CardData.COL_GOLD_BRIGHT)

	# 3×3 塔罗陈列网格（支持左右滑页；切页签首排先现、后两排各晚 32 ms；书脊中线固定）
	var items := _get_archive_items()
	var pages := maxi(1, ceili(float(items.size()) / float(ARCHIVE_PER_PAGE)))
	var base_alpha := smoothstep(0.0, 0.24, archive_reveal_t)
	var row_elapsed := _archive_row_reveal_t * 0.24
	for page in range(maxi(floori(archive_scroll_page), 0), mini(ceili(archive_scroll_page) + 1, pages)):
		for idx in range(page * ARCHIVE_PER_PAGE, mini((page + 1) * ARCHIVE_PER_PAGE, items.size())):
			var local_i := idx % ARCHIVE_PER_PAGE
			var row_i := local_i / 3
			var row_u := 1.0 if reduced_motion else clampf((row_elapsed - float(row_i) * 0.032) / 0.14, 0.0, 1.0)
			var row_a := base_alpha * lerpf(0.32, 1.0, row_u)
			var rect := _archive_card_rect(local_i, page)
			if not reduced_motion and row_u < 1.0:
				rect.position.y += (1.0 - row_u) * 6.0
			if not rect.grow(12.0).intersects(ARCHIVE_BOOK_RECT):
				continue
			# 正在从书页抽出的那张牌：旧槽留压痕，卡片本体随后在顶层绘制过渡
			if _archive_pull_active and page == archive_page and local_i == _archive_pull_local_i:
				var pull_ms := _archive_pull_t * 1000.0
				if pull_ms >= 90.0:
					draw_rect(rect.grow(-4.0), Color(0.03, 0.025, 0.022, 0.68), true)
					draw_rect(rect.grow(-4.0), Color(CardData.COL_BRASS, 0.42), false, 1.4)
				else:
					_draw_archive_item(items[idx], rect, false, row_a, idx)
					# 0–90 ms 靠手指侧亮两枚角钉
					var stud_a := smoothstep(0.0, 75.0, pull_ms)
					var on_left := _archive_pull_finger.x <= rect.get_center().x
					var sx := (rect.position.x + 12.0) if on_left else (rect.end.x - 12.0)
					for sy: float in [rect.position.y + 14.0, rect.end.y - 14.0]:
						draw_circle(Vector2(sx, sy), 6.5, Color(CardData.COL_GOLD_BRIGHT, 0.36 * stud_a))
						draw_circle(Vector2(sx, sy), 3.0, Color(1.0, 0.96, 0.80, stud_a))
			else:
				_draw_archive_item(items[idx], rect, page == archive_page and local_i == archive_hover_idx and not archive_touch_active, row_a, idx)

	# 0–310 ms 从书页抽牌顶层过渡：90–180 ms 金线沿长边拉起 -> 180–310 ms 交给 12 鉴赏展示位
	if _archive_pull_active and _archive_pull_item != "":
		var pull_ms := _archive_pull_t * 1000.0
		if pull_ms >= 90.0:
			var lift_u := clampf((pull_ms - 90.0) / 90.0, 0.0, 1.0)
			var handoff_u := clampf((pull_ms - 180.0) / 130.0, 0.0, 1.0)
			var handoff_e := 1.0 - pow(1.0 - handoff_u, 3.0)
			var src_r := _archive_pull_rect
			var dst_c := Vector2(VIEW_W * 0.5, 490.0)
			var dst_sz := Vector2(308.0, 442.0)
			var cur_c := src_r.get_center().lerp(dst_c, handoff_e) + Vector2(0.0, -14.0 * lift_u * (1.0 - handoff_e))
			var cur_sz := src_r.size.lerp(dst_sz, handoff_e) * (1.0 + 0.04 * lift_u * (1.0 - handoff_e))
			var cur_r := Rect2(cur_c - cur_sz * 0.5, cur_sz)
			_draw_archive_item(_archive_pull_item, cur_r, false, 1.0, archive_page * ARCHIVE_PER_PAGE + maxi(0, _archive_pull_local_i))
			# 90–180 ms 沿长边拉起金线
			var wire_a := sin(lift_u * PI) if pull_ms < 180.0 else (1.0 - handoff_e) * 0.55
			if wire_a > 0.02:
				var wire_h := cur_r.size.y * (0.25 + 0.75 * lift_u)
				draw_line(Vector2(cur_r.position.x - 2.0, cur_r.end.y), Vector2(cur_r.position.x - 2.0, cur_r.end.y - wire_h), Color(CardData.COL_GOLD_BRIGHT, wire_a), 2.2, true)
				draw_line(Vector2(cur_r.end.x + 2.0, cur_r.end.y), Vector2(cur_r.end.x + 2.0, cur_r.end.y - wire_h), Color(CardData.COL_GOLD_BRIGHT, wire_a), 2.2, true)

	# 边界拖拉 12 px 纸背阻尼提示
	if archive_touch_active and (archive_scroll_page < -0.002 or archive_scroll_page > float(pages - 1) + 0.002):
		var over_left := archive_scroll_page < 0.0
		var paper_w := minf(12.0, absf(archive_scroll_page - clampf(archive_scroll_page, 0.0, float(pages - 1))) * ARCHIVE_BOOK_RECT.size.x)
		var back_r := Rect2(ARCHIVE_BOOK_RECT.position.x if over_left else ARCHIVE_BOOK_RECT.end.x - paper_w, ARCHIVE_BOOK_RECT.position.y + 8.0, paper_w, ARCHIVE_BOOK_RECT.size.y - 16.0)
		draw_rect(back_r, Color(0.86, 0.78, 0.62, 0.72), true)
		draw_rect(back_r, Color(CardData.COL_BRASS, 0.80), false, 1.2)

	# 牌典未解锁卡点击拒绝反馈胶囊
	if _reject_fx_elapsed < REJECT_FX_DUR and _reject_fx_text != "":
		var rfade := 1.0 - smoothstep(REJECT_FX_DUR - 0.22, REJECT_FX_DUR, _reject_fx_elapsed)
		TarotRenderer.draw_reject_bars(self, _reject_fx_anchor, _reject_fx_half_w, _reject_fx_elapsed, TarotRenderer.DS_WAX_BRIGHT, rfade)
		var rpw := clampf(font.get_string_size(_reject_fx_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0, 146.0, 260.0)
		var rpr := Rect2(clampf(_reject_fx_anchor.x - rpw * 0.5, 24.0, VIEW_W - rpw - 24.0), clampf(_reject_fx_anchor.y - 46.0, 160.0, VIEW_H - 160.0), rpw, 30.0)
		TarotRenderer.draw_sleek_pill(self, rpr, Color(0.14, 0.04, 0.04, 0.94), TarotRenderer.DS_WAX_BRIGHT, rfade)
		TarotRenderer.draw_text_fit(self, font, rpr.get_center(), _reject_fx_text, rpw - 18.0, 14, Color(0.99, 0.91, 0.84, rfade), 11, 0.8)

	# 底部紧凑翻页指示（多页时显示，复刻铭牌小托底）
	if pages > 1:
		var page_num := clampi(roundi(archive_scroll_page), 0, pages - 1)
		if tex_tag != null:
			draw_texture_rect(tex_tag, BTN_ARCHIVE_PREV.grow_individual(12.0, 2.0, 12.0, 2.0), false, Color(0.86, 0.80, 0.72, 0.90 if page_num > 0 else 0.36))
			draw_texture_rect(tex_tag, BTN_ARCHIVE_NEXT.grow_individual(12.0, 2.0, 12.0, 2.0), false, Color(0.86, 0.80, 0.72, 0.90 if page_num < pages - 1 else 0.36))
		TarotRenderer.draw_tool_icon(self, BTN_ARCHIVE_PREV, "prev", false, 1.0 if page_num > 0 else 0.35)
		TarotRenderer.draw_tool_icon(self, BTN_ARCHIVE_NEXT, "next", false, 1.0 if page_num < pages - 1 else 0.35)
		TarotRenderer.draw_text_outlined(self, f_bold, Vector2(360.0, BTN_ARCHIVE_NEXT.get_center().y), "%d / %d" % [page_num + 1, pages], 16, TarotRenderer.DS_GILDED_TEXT, Color(0.03, 0.02, 0.015, 0.94), 1.1)

	# 底部「我的冒险牌组」入口（位于翻页按钮左侧，不遮挡五槽导航栏）
	var adv_btn := BTN_ARCHIVE_ADV_DECK
	var brass_adv := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
	if brass_adv != null:
		draw_texture_rect(brass_adv, adv_btn, false, Color(1.06, 1.0, 0.92, 0.98))
	else:
		draw_rect(adv_btn, Color(0.18, 0.14, 0.10, 0.95), true)
		draw_rect(adv_btn, CardData.COL_GOLD_BRIGHT, false, 1.4)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, adv_btn.get_center(), "我的冒险牌组", adv_btn.size.x - 20.0, 17, Color(0.99, 0.93, 0.76, 1.0), 12, 0.0)

	# 底部五槽主城导航栏（高亮第 2 槽「牌典」，真机贴底边）
	var nav_badges := ["" if hub_daily_claimed else "1", "", "", "", ""]
	TarotRenderer.draw_hub_nav_bar(self, font, 1, VIEW_W, _hub_nav_bottom_y(), global_time, nav_badges, _screen_rect.end.y)

func _open_chapter_or_prep(fallback_toast: String = "") -> void:
	if CardData.CHAPTERS.has(wave):
		var ch: Dictionary = CardData.CHAPTERS[wave]
		chapter_act = str(ch["act"])
		chapter_title = str(ch["title"])
		chapter_sub = str(ch["sub"])
		chapter_quote = str(ch["quote"])
		chapter_is_boss = CardData.BOSS_INTRO_STORY.has(wave)
		if chapter_is_boss:
			chapter_quote = str(CardData.BOSS_INTRO_STORY[wave]["quote"])
		chapter_char_t = float(chapter_quote.length())
		chapter_cutin_t = 0.0
		_chapter_exiting = false
		_chapter_tear_sound_done = reduced_motion
		_chapter_boss_bell_done = reduced_motion
		_chapter_fibers.clear()
		phase = Phase.CHAPTER_CARD
		_save_run_checkpoint()
		return
	if CardData.BOSS_INTRO_STORY.has(wave):
		var bi: Dictionary = CardData.BOSS_INTRO_STORY[wave]
		chapter_act = "守 关 妖 王 预 警"
		chapter_title = str(bi["boss"])
		chapter_sub = "第 %d 波 · 缄默牌局危机" % wave
		chapter_quote = str(bi["quote"])
		chapter_is_boss = true
		chapter_char_t = float(chapter_quote.length())
		chapter_cutin_t = 0.0
		_chapter_exiting = false
		_chapter_tear_sound_done = reduced_motion
		_chapter_boss_bell_done = reduced_motion
		_chapter_fibers.clear()
		phase = Phase.CHAPTER_CARD
		_save_run_checkpoint()
		return
	phase = Phase.PREP
	_flush_pending_wave_draw()
	if fallback_toast != "":
		_show_toast(fallback_toast)
	_save_run_checkpoint()

func _open_event_node() -> void:
	var candidates: Array[Dictionary] = []
	for ev: Dictionary in CardData.STORY_EVENTS:
		if not used_events.has(str(ev["id"])):
			candidates.append(ev)
	if candidates.is_empty():
		candidates.assign(CardData.STORY_EVENTS)
	current_event = candidates[rng.randi_range(0, candidates.size() - 1)]
	used_events.append(str(current_event["id"]))
	_event_hold_idx = -1
	_event_hold_t = 0.0
	_event_scale_deg = 0.0
	_event_scale_target = 0.0
	_event_confirm_id = ""
	_event_confirm_t = 0.0
	phase = Phase.EVENT_NODE
	if sfx != null:
		sfx.play_ui_click()
	_save_run_checkpoint()

func _event_choice_rect(idx: int) -> Rect2:
	return Rect2(36.0, 868.0 + float(idx) * 106.0, VIEW_W - 72.0, 96.0)

func _purge_one_basic_card() -> String:
	for i in range(draw_pile.size() - 1, -1, -1):
		var cid := draw_pile[i]
		if CardData.has_card(cid) and int(_card_def(cid).get("tier", 1)) == 1:
			draw_pile.remove_at(i)
			return cid
	for i in range(discard_pile.size() - 1, -1, -1):
		var cid := discard_pile[i]
		if CardData.has_card(cid) and int(_card_def(cid).get("tier", 1)) == 1:
			discard_pile.remove_at(i)
			return cid
	return ""

func _apply_event_choice(choice_id: String) -> void:
	# 10 灰雾奇遇：记录执行前后真实状态快照，按「付出 → 所得」输出精确净变化回执
	var hp_before := hp
	var mana_before := mana
	var max_mana_before := max_mana_per_wave
	var dust_before := stardust
	var draw_before := draw_pile.size()
	var relics_before := relics.size()
	var msg := ""
	var gained_names: Array[String] = []
	var lost_names: Array[String] = []
	match choice_id:
		"sacrifice_fuse":
			hp = maxi(200, hp - 500)
			var t2_pool := ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"]
			var pick: String = t2_pool[rng.randi_range(0, t2_pool.size() - 1)]
			draw_pile.append(pick)
			_mark_discovered(pick, false)
			mana += 3
			gained_names.append("【%s】" % CardData.CARDS[pick]["name"])
			msg = "献祭道心换得 2 阶神兽【%s】入库 + 3 灵气！" % CardData.CARDS[pick]["name"]
		"wind_hands":
			max_mana_per_wave += 1
			msg = "星轨校准：本局每波回灵永久 +1（当前 %d）" % max_mana_per_wave
		"close_watch":
			hp = mini(MAX_HP, hp + 450)
			stardust += 40
			msg = "道心回复 +450，获得 40 星屑"
		"burn_inscribe":
			var burned := _purge_one_basic_card()
			draw_pile.append("soul_harvest")
			draw_pile.append("trap_echo")
			_mark_discovered("soul_harvest", false)
			_mark_discovered("trap_echo", false)
			var bname := str(CardData.CARDS.get(burned, {}).get("name", "旧牌")) if burned != "" else ""
			if bname != "":
				lost_names.append("焚毁【%s】" % bname)
			gained_names.append("【灵魂收割】【暗牌回响】")
			msg = "焚毁【%s】，铭刻【灵魂收割】与【暗牌回响】入库！" % (bname if bname != "" else "旧牌")
		"share_mana":
			hp = mini(MAX_HP, hp + 600)
			draw_pile.append("spike_trap")
			draw_pile.append("eclipse_mirror")
			_mark_discovered("spike_trap", false)
			_mark_discovered("eclipse_mirror", false)
			gained_names.append("暗牌×2")
			msg = "道心回复 +600，获得 2 张暗牌入库"
		"watch_silent":
			mana += 4
			stardust += 60
			msg = "蓄势待发：灵气 +4，星屑 +60"
		"blood_awaken":
			hp = maxi(200, hp - 400)
			var upgraded := false
			for cell_k: Vector2i in grid_units.keys():
				var uu: Dictionary = grid_units[cell_k]
				if _unit_star(uu) == 2:
					var base_f: Dictionary = uu.get("fusion", {})
					if base_f.is_empty():
						base_f = _card_def(str(uu["id"])).duplicate(true)
					uu["fusion"] = CardData.ascend_fusion(base_f, "wolf")
					uu["flash"] = 1.0
					upgraded = true
					gained_names.append("【%s】3★" % _unit_display_name(uu))
					msg = "血契觉醒：【%s】直接升华至 ★★★ 冠位！" % _unit_display_name(uu)
					break
			if not upgraded:
				draw_pile.append("fusion_pact")
				_mark_discovered("fusion_pact", false)
				mana += 4
				gained_names.append("【融合契约】")
				msg = "石雕回应了献祭：获得【融合契约】+ 4 灵气"
		"scrape_gold":
			stardust += 120
			msg = "刮取鎏金粉尘：星屑 +120"
		"light_candle":
			hp = mini(MAX_HP, hp + 350)
			mana += 2
			msg = "祭坛烛火微暖：道心 +350，灵气 +2"
		"bet_relic":
			hp = maxi(200, hp - 600)
			var rpool: Array[String] = []
			for rid: String in CardData.RELICS.keys():
				if not relics.has(rid):
					rpool.append(rid)
			if rpool.size() > 0:
				var won: String = rpool[rng.randi_range(0, rpool.size() - 1)]
				relics.append(won)
				_mark_discovered(won, true)
				gained_names.append("赐福「%s」" % CardData.RELICS[won]["name"])
				msg = "天平倾斜，获得赐福「%s」" % CardData.RELICS[won]["name"]
			else:
				stardust += 180
				msg = "赐福已满，天平回赠 180 星屑"
		"trade_dust":
			stardust += 140
			mana += 3
			msg = "获得 140 星屑 + 3 灵气"
		"decline_bet":
			draw_pile.append("fusion_pact")
			draw_pile.append("draw_tome")
			_mark_discovered("fusion_pact", false)
			_mark_discovered("draw_tome", false)
			gained_names.append("【融合契约】【秘典抽牌】")
			msg = "稳健补牌：【融合契约】与【秘典抽牌】已入库"

	# 按真实净变化计算「付出 → 所得」（含血量下限、回复溢出、法器替代奖励）
	var paid_parts: Array[String] = []
	var gain_parts: Array[String] = []
	var d_hp := hp - hp_before
	if d_hp < 0:
		paid_parts.append("道心 %d" % d_hp)
	elif d_hp > 0:
		gain_parts.append("道心 +%d" % d_hp)
	for ln in lost_names:
		paid_parts.append(ln)
	var d_dust := stardust - dust_before
	if d_dust < 0:
		paid_parts.append("星屑 %d" % d_dust)
	elif d_dust > 0:
		gain_parts.append("星屑 +%d" % d_dust)
	var d_mana := mana - mana_before
	if d_mana < 0:
		paid_parts.append("灵气 %d" % d_mana)
	elif d_mana > 0:
		gain_parts.append("灵气 +%d" % d_mana)
	if max_mana_per_wave > max_mana_before:
		gain_parts.append("每波回灵 +%d" % (max_mana_per_wave - max_mana_before))
	for gn in gained_names:
		gain_parts.append(gn)
	if gain_parts.is_empty() and draw_pile.size() > draw_before:
		gain_parts.append("入库 +%d 张" % (draw_pile.size() - draw_before))
	if gain_parts.is_empty() and relics.size() > relics_before:
		gain_parts.append("赐福 +1")
	var receipt := ""
	if not paid_parts.is_empty() and not gain_parts.is_empty():
		receipt = "%s → %s" % [" · ".join(PackedStringArray(paid_parts)), " · ".join(PackedStringArray(gain_parts))]
	elif not gain_parts.is_empty():
		receipt = " · ".join(PackedStringArray(gain_parts))
	elif not paid_parts.is_empty():
		receipt = " · ".join(PackedStringArray(paid_parts))
	else:
		receipt = msg
	_event_receipt_text = "奇遇回执 · " + receipt
	_event_receipt_t = 4.2 # 停留 ≥ 1.8 s 并在跳过章节牌后于备战顶栏下依然可读
	if sfx != null:
		sfx.play_chain(2)
	_open_chapter_or_prep(_event_receipt_text)

func _workshop_has_purgeable_card() -> bool:
	for pile: Array in [hand, draw_pile, discard_pile]:
		for cid_v in pile:
			var cid := str(cid_v)
			if CardData.has_card(cid) and int(_card_def(cid).get("tier", 1)) == 1:
				return true
	return false

func _workshop_has_upgradable_card() -> bool:
	for pile: Array in [hand, draw_pile, discard_pile]:
		for cid_v in pile:
			var cid := str(cid_v)
			if not CardData.is_upgraded_id(cid) and CardData.has_card(cid):
				return true
	return false

## 11 秘仪工坊：权威价格与资格查询（_open_workshop / _draw_workshop_overlay / 点击分支严格共用同一份数据）
func _workshop_action_spec(action_id: String) -> Dictionary:
	var cost := 0
	var used := false
	var has_target := true
	var anchor := Vector2(VIEW_W * 0.5, 640.0)
	var half_w := 90.0
	var preview_title := ""
	var deny_reason := ""
	if action_id.begins_with("buy_"):
		var wi := int(action_id.substr(4))
		cost = 60
		used = (wi < 0 or wi >= workshop_bought.size() or workshop_bought[wi])
		has_target = (wi >= 0 and wi < workshop_cards.size())
		var wr := _workshop_card_rect(clampi(wi, 0, 2))
		anchor = wr.get_center()
		half_w = wr.size.x * 0.42
		if has_target:
			preview_title = "购入【%s】" % str(CardData.CARDS.get(workshop_cards[wi], {}).get("name", ""))
		if used:
			deny_reason = "此残页已收归"
	elif action_id == "reroll":
		cost = 25
		used = workshop_rerolled
		anchor = BTN_WORKSHOP_REROLL.get_center()
		half_w = BTN_WORKSHOP_REROLL.size.x * 0.44
		preview_title = "刷新 3 张工坊残页"
		if used:
			deny_reason = "本轮已刷新"
	elif action_id == "purge":
		cost = 50
		used = workshop_purged
		has_target = _workshop_has_purgeable_card()
		anchor = BTN_WORKSHOP_PURGE.get_center()
		half_w = 120.0
		preview_title = "焚毁一张基础牌（1★）"
		if used:
			deny_reason = "本轮已焚毁"
		elif not has_target:
			deny_reason = "牌库无基础牌可删"
	elif action_id == "upgrade":
		cost = 55
		used = workshop_upgraded
		has_target = _workshop_has_upgradable_card()
		anchor = BTN_WORKSHOP_UPGRADE.get_center()
		half_w = 126.0
		preview_title = "强化一张符合条件的牌"
		if used:
			deny_reason = "本轮已锻造升华"
		elif not has_target:
			deny_reason = "无待升级卡牌"
	elif action_id == "heal":
		cost = 40
		used = workshop_healed
		has_target = hp < MAX_HP
		anchor = BTN_WORKSHOP_HEAL.get_center()
		half_w = BTN_WORKSHOP_HEAL.size.x * 0.44
		preview_title = "道心 %d → %d" % [hp, mini(MAX_HP, hp + 500)]
		if used:
			deny_reason = "本轮已祈愿"
		elif not has_target:
			deny_reason = "道心已满"
	var can_afford := stardust >= cost
	if deny_reason == "" and not can_afford:
		deny_reason = "需 %d · 现有 %d" % [cost, stardust]
	return {
		"cost": cost,
		"used": used,
		"has_target": has_target,
		"can_afford": can_afford,
		"valid": (not used) and has_target and can_afford,
		"deny_reason": deny_reason,
		"preview_title": preview_title,
		"anchor": anchor,
		"half_w": half_w,
	}

func _execute_workshop_action(action_id: String) -> void:
	if phase != Phase.WORKSHOP or _ws_reroll_t < 1.0:
		return
	var spec := _workshop_action_spec(action_id)
	if not bool(spec["valid"]):
		_trigger_reject_feedback(Vector2(spec["anchor"]), float(spec["half_w"]), str(spec["deny_reason"]))
		return
	_clear_reject_feedback()
	var cost := int(spec["cost"])
	if action_id.begins_with("buy_"):
		var wi := int(action_id.substr(4))
		var cid := workshop_cards[wi]
		stardust -= cost
		workshop_bought[wi] = true
		draw_pile.append(cid)
		_mark_discovered(cid, false)
		if not reduced_motion:
			_ws_buy_fly.append({
				"id": cid,
				"from": _workshop_card_rect(wi).get_center(),
				"to": Vector2(88.0, 1140.0),
				"t": 0.0,
				"dur": 0.26,
			})
		if sfx != null:
			sfx.play_page_turn(1)
		_show_toast("购入【%s】已放入牌库" % str(CardData.CARDS[cid]["name"]))
		_save_run_checkpoint()
	elif action_id == "reroll":
		stardust -= cost
		workshop_rerolled = true
		_roll_workshop_stock()
		_ws_reroll_t = 0.0
		if sfx != null:
			sfx.play_page_turn(1)
		_show_toast("星屑重铸：已刷新旧书商残页货架")
		_save_run_checkpoint()
	elif action_id == "purge":
		var purged_id := _purge_one_basic_card()
		if purged_id == "":
			_trigger_reject_feedback(Vector2(spec["anchor"]), float(spec["half_w"]), "牌库无基础牌可删")
			return
		stardust -= cost
		workshop_purged = true
		_ws_purge_t = 0.0
		_ws_purge_name = str(_card_def(purged_id).get("name", purged_id))
		_ws_purge_ash.clear()
		if not reduced_motion:
			var pc := BTN_WORKSHOP_PURGE.get_center()
			for _ai in range(12):
				_ws_purge_ash.append({
					"pos": pc + Vector2(rng.randf_range(-90.0, 90.0), rng.randf_range(-16.0, 16.0)),
					"vel": Vector2(rng.randf_range(-18.0, 18.0), rng.randf_range(-48.0, -18.0)),
					"r": rng.randf_range(1.5, 3.2),
					"t": rng.randf_range(0.26, 0.38),
					"max_t": 0.38,
				})
		if sfx != null:
			sfx.play_trap_place()
		_show_toast("已焚毁基础牌【%s】，牌组更精炼！" % _ws_purge_name)
		_save_run_checkpoint()
	elif action_id == "upgrade":
		var up_id := _upgrade_one_deck_card()
		if up_id == "":
			_trigger_reject_feedback(Vector2(spec["anchor"]), float(spec["half_w"]), "无待升级卡牌")
			return
		stardust -= cost
		workshop_upgraded = true
		var base_def := _card_def(CardData.base_card_id(up_id))
		var up_def := _card_def(up_id)
		_ws_forge_card_name = str(up_def.get("name", up_id))
		_ws_forge_prev_label = "旧 · 攻%d" % int(base_def.get("dmg", 0)) if int(base_def.get("dmg", 0)) > 0 else "旧 · %s" % str(base_def.get("name", ""))
		_ws_forge_new_label = "新 · 攻%d" % int(up_def.get("dmg", 0)) if int(up_def.get("dmg", 0)) > 0 else "新 · %s" % _ws_forge_card_name
		_ws_forge_t = 0.0
		if grimoire_fx != null and not reduced_motion:
			grimoire_fx.emit_card_dust(BTN_WORKSHOP_UPGRADE.get_center(), CardData.COL_GOLD_BRIGHT, 14, 65.0, 190.0, 0.48)
		if sfx != null:
			sfx.play_fusion()
		_show_toast("鎏金铭刻成功！【%s】已强化升级" % _ws_forge_card_name)
		_save_run_checkpoint()
	elif action_id == "heal":
		stardust -= cost
		workshop_healed = true
		var before_hp := hp
		hp = mini(MAX_HP, hp + 500)
		_ws_hp_display = float(before_hp)
		if sfx != null:
			sfx.play_ui_click()
		_show_toast("石碑祈愿：道心 +%d（当前 %d）" % [hp - before_hp, hp])
		_save_run_checkpoint()

func _roll_workshop_stock() -> void:
	var units: Array[String] = []
	var others: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if int(CardData.CARDS[cid]["type"]) == CardData.CardType.UNIT:
			units.append(cid)
		else:
			others.append(cid)
	_shuffle_strings(units)
	_shuffle_strings(others)
	workshop_cards.clear()
	if not units.is_empty():
		workshop_cards.append(units[0])
	if not others.is_empty():
		workshop_cards.append(others[0])
	var rest: Array[String] = []
	for cid: String in CardData.REWARD_POOL:
		if not workshop_cards.has(cid):
			rest.append(cid)
	_shuffle_strings(rest)
	while workshop_cards.size() < 3 and not rest.is_empty():
		workshop_cards.append(rest.pop_back())
	_shuffle_strings(workshop_cards)
	workshop_bought = [false, false, false]

func _upgrade_one_deck_card() -> String:
	# 优先升级手牌、再升级抽牌堆/弃牌堆中尚未鎏金升级的卡牌
	for pile: Array in [hand, draw_pile, discard_pile]:
		for i in range(pile.size()):
			var cid := str(pile[i])
			if not CardData.is_upgraded_id(cid) and CardData.has_card(cid):
				var up := CardData.upgrade_card_id(cid)
				pile[i] = up
				return up
	return ""

func _open_workshop() -> void:
	_roll_workshop_stock()
	workshop_purged = false
	workshop_healed = false
	workshop_rerolled = false
	workshop_upgraded = false
	_ws_hold_action = ""
	_ws_reroll_t = 1.0
	_ws_forge_t = 1.0
	_ws_purge_t = 1.0
	_ws_purge_ash.clear()
	_ws_buy_fly.clear()
	_ws_hp_display = float(hp)
	_clear_reject_feedback()
	phase = Phase.WORKSHOP
	if sfx != null:
		sfx.play_ui_click()
	_save_run_checkpoint()

func _workshop_card_rect(idx: int) -> Rect2:
	if idx == 1:
		return Rect2(246.0, 256.0, 228.0, 340.0)
	elif idx == 0:
		return Rect2(44.0, 312.0, 184.0, 274.0)
	return Rect2(492.0, 312.0, 184.0, 274.0)

func _draw_chapter_card_overlay() -> void:
	# 17 章节揭幕：0–120 窗心亮起 / 120–340 斜切拉开带 4 纸纤维 / 340–560 火漆压角金线只亮一次 / 560–2040 静止阅读 / 2040–2350 交还牌桌
	var c_ms := (chapter_cutin_t * 1000.0) if not reduced_motion else 600.0
	var win_a := smoothstep(0.0, 120.0, c_ms)
	var open_u := 1.0 if reduced_motion else CardDealMotion.ease_cubic_out(clampf((c_ms - 120.0) / 220.0, 0.0, 1.0))
	var leave_u := 0.0 if reduced_motion else smoothstep(2040.0, 2350.0, c_ms)
	var slide := 780.0 * (1.0 - open_u) - leave_u * 90.0
	var alpha := (smoothstep(0.0, 140.0, chapter_cutin_t * 1000.0) if reduced_motion else (1.0 - leave_u))
	UI.chamber(self, 0.22 + 0.14 * win_a)
	if not reduced_motion:
		_soft_pool(Vector2(360.0, 260.0), Vector2(360.0, 260.0), Color(CardData.COL_GOLD_BRIGHT, 0.18 * win_a * (1.0 - leave_u)))
	UI.corners(self)
	var act := chapter_act.replace(" ", "")
	var english := "BOSS · WAVE %d" % wave
	if CardData.CHAPTERS.has(wave):
		var index := CardData.CHAPTERS.keys().find(wave)
		act += " · ACT " + str(["I", "II", "III"][index])
		english = ["HALL OF ASHES", "ASTRAL RUINS", "TEMPLE OF ECLIPSE"][index]
	var center := Vector2(360.0 + slide, 679.0)
	UI.art(self, "ui_chapter_sash_banner", Rect2(center - Vector2(477, 245), Vector2(954, 490)), Color(1.0, 1.0, 1.0, alpha))
	UI.headline(self, chapter_title.replace(" ", ""), center - Vector2(0, 27), 493, -0.135, true)
	draw_set_transform(center, -0.135, Vector2.ONE)
	UI.label(self, Vector2(0, 65), english, 446, 24, Color(UI.GOLD, alpha))
	# 340–560 ms 标题金线只亮一次
	if not reduced_motion and c_ms >= 340.0 and c_ms <= 560.0:
		var gl_u := (c_ms - 340.0) / 220.0
		var gx := lerpf(-220.0, 220.0, gl_u)
		draw_line(Vector2(gx - 42.0, 20.0), Vector2(gx + 42.0, 20.0), Color(CardData.COL_GOLD_BRIGHT, sin(gl_u * PI) * 0.90), 2.4, true)
	UI.art(self, UI.STRIP, Rect2(-183, -204, 366, 96), Color(1.0, 1.0, 1.0, alpha))
	UI.label(self, Vector2(0, -156), act, 274, 34, Color(UI.INK, alpha), 900)
	var seal_sc := 1.0 if reduced_motion else lerpf(1.22, 1.0, smoothstep(340.0, 480.0, c_ms))
	# 守关变体仅将封口换成暗红，不叠第二条整屏警告
	draw_set_transform(center + Vector2(151, -191).rotated(-0.135), -0.135, Vector2(seal_sc, seal_sc))
	UI.seal(self, Vector2.ZERO, 67)
	if chapter_is_boss:
		draw_arc(Vector2.ZERO, 33.0, 0.0, TAU, 20, Color(TarotRenderer.DS_WAX_BRIGHT, 0.95 * alpha), 2.6, true)
	draw_set_transform(Vector2.ZERO)
	# 4 条纸纤维随斜切前缘带出
	for cf: Dictionary in _chapter_fibers:
		var fa := clampf(float(cf["t"]) / maxf(0.01, float(cf["max_t"])), 0.0, 1.0)
		var fp := center + Vector2(cf["off"])
		var fd := Vector2.from_angle(float(cf["rot"])) * float(cf["len"]) * 0.5
		draw_line(fp - fd, fp + fd, Color(0.92, 0.85, 0.70, fa * 0.88), 1.8, true)
	var quote_a := 1.0 if reduced_motion else (smoothstep(340.0, 560.0, c_ms) * (1.0 - leave_u))
	UI.glow(self, Vector2(360, 967), Vector2(972, 380), Color(0.018, 0.009, 0.029, 0.84 * quote_a))
	UI.quote(self, chapter_quote, 965, 30)
	var hint_pulse := 0.80 if reduced_motion else (0.72 + 0.28 * sin(global_time * 3.2))
	UI.rule(self, Vector2(360, 1135), 311)
	UI.label(self, Vector2(360, 1177), "轻触步入第 %d 波  ›" % wave, 424, 27, Color(UI.GOLD, hint_pulse * alpha))
	UI.rule(self, Vector2(360, 1219), 240)

func _draw_event_node_overlay() -> void:
	# 10_event_node_zine_encounter.png — 灰雾奇遇祭坛（全贴图材质 × 撕纸剪贴 Zine × 分栏零截断选项条）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	var f_body := TarotRenderer.font_body_serif()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font
	if f_body == null:
		f_body = font

	# 背景氛围与中央暖琥珀背光
	var bg := TarotRenderer.get_tex("res://assets/ui/arcana_codex_bg.png")
	if bg != null:
		TarotRenderer.draw_tex_aspect_fill(self, bg, _screen_rect, Color(0.86, 0.84, 0.86, 1.0))
	else:
		draw_rect(_screen_rect, Color(0.055, 0.058, 0.068, 1.0), true)
	draw_rect(_screen_rect, Color(0.032, 0.034, 0.042, 0.68), true)
	_soft_pool(Vector2(360.0, 420.0), Vector2(640.0, 680.0), Color(0.95, 0.72, 0.36, 0.16))
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, 18)

	# 顶部华丽哥特标题牌匾（复用 ui_gothic_title_plaque.png）
	var plaque_r := Rect2(108.0, 18.0, 504.0, 124.0)
	var title_plaque_tex := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
	if title_plaque_tex != null:
		draw_texture_rect(title_plaque_tex, Rect2(plaque_r.position + Vector2(0.0, 5.0), plaque_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(title_plaque_tex, plaque_r, false, Color.WHITE)
	else:
		TarotRenderer.draw_ornate_panel(self, plaque_r, Color(0.24, 0.08, 0.09, 0.96), Color(0.10, 0.04, 0.05, 0.98), TarotRenderer.DS_GILDED, true)
	var hdr_cy := plaque_r.position.y + plaque_r.size.y * 0.564
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(361.5, hdr_cy + 2.0), "灰雾奇遇 · ABYSSAL SHRINE", 330.0, 22, Color(0.14, 0.05, 0.03, 0.86), 15, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(360.0, hdr_cy), "灰雾奇遇 · ABYSSAL SHRINE", 330.0, 22, TarotRenderer.DS_GILDED_TEXT, 15, 0.0)

	# 中央哥特石拱插画框（暗影天平商贩，无痕修复右下石台修补块）
	var arch_outer := Rect2(114.0, 142.0, 492.0, 494.0)
	draw_rect(Rect2(arch_outer.position + Vector2(0.0, 10.0), arch_outer.size), Color(0.0, 0.0, 0.0, 0.58), true)
	TarotRenderer.draw_ornate_panel(self, arch_outer, Color(0.16, 0.14, 0.12, 0.98), Color(0.09, 0.08, 0.075, 0.99), Color(0.68, 0.56, 0.34, 0.92), true)
	var art_r := arch_outer.grow(-14.0)
	var ev_tex := TarotRenderer.get_event_peddler_clean()
	if ev_tex == null:
		ev_tex = TarotRenderer.get_tex("res://assets/ui/event_peddler_art.png")
	if ev_tex == null:
		ev_tex = TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if ev_tex != null:
		TarotRenderer.draw_tex_aspect_fill(self, ev_tex, art_r, Color(1.02, 0.98, 0.92, 1.0), 0.24, 1.04)
	# 灯笼处 4.6 s 周期柔和呼吸暖金灯晕（按住选项提亮 12%）+ 细微天平倾斜指示（3° 掂量 / 7° 落秤）
	var lantern_c := Vector2(art_r.position.x + art_r.size.x * 0.34, art_r.position.y + art_r.size.y * 0.46)
	var lantern_p := 1.0 if reduced_motion else (0.86 + 0.14 * sin(global_time * (TAU / 4.6)))
	var hold_boost := 1.12 if _event_hold_idx >= 0 else 1.0
	_soft_pool(lantern_c, Vector2(184.0, 184.0) * hold_boost, Color(1.0, 0.78, 0.34, 0.28 * lantern_p * hold_boost))
	if absf(_event_scale_deg) > 0.15:
		var scale_c := Vector2(art_r.position.x + art_r.size.x * 0.62, art_r.position.y + art_r.size.y * 0.56)
		var tilt_rad := deg_to_rad(_event_scale_deg)
		var arm := Vector2(cos(tilt_rad), sin(tilt_rad)) * 54.0
		draw_line(scale_c - arm, scale_c + arm, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72), 2.0, true)
		TarotRenderer.draw_diamond(self, scale_c - arm, 3.8, CardData.COL_GOLD_BRIGHT)
		TarotRenderer.draw_diamond(self, scale_c + arm, 3.8, CardData.COL_GOLD_BRIGHT)
		if _event_hold_idx >= 0:
			var from_opt := _event_choice_rect(_event_hold_idx).get_center()
			draw_line(from_opt + Vector2(0.0, -34.0), scale_c, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.36), 1.4, true)
	draw_polygon(
		PackedVector2Array([
			Vector2(art_r.position.x, art_r.end.y - 84.0),
			Vector2(art_r.end.x, art_r.end.y - 84.0),
			art_r.end,
			Vector2(art_r.position.x, art_r.end.y),
		]),
		PackedColorArray([Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), Color(0.03, 0.025, 0.02, 0.56), Color(0.03, 0.025, 0.02, 0.56)])
	)
	draw_rect(art_r, Color(0.76, 0.62, 0.36, 0.84), false, 1.8)
	draw_rect(art_r.grow(-4.0), Color(0.96, 0.82, 0.50, 0.30), false, 1.0)

	# 拱窗底缘微倾暗红网点撕纸事件横幅（复用 ui_zine_red_ribbon_banner.png + ui_wax_seal_crimson.png）
	var ribbon_c := Vector2(360.0, 636.0)
	var ribbon_r := Rect2(ribbon_c.x - 245.0, ribbon_c.y - 57.0, 490.0, 114.0)
	var ribbon_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_red_ribbon_banner.png")
	if ribbon_tex != null:
		draw_texture_rect(ribbon_tex, Rect2(ribbon_r.position + Vector2(2.0, 8.0), ribbon_r.size), false, Color(0.0, 0.0, 0.0, 0.50))
		draw_texture_rect(ribbon_tex, ribbon_r, false, Color.WHITE)
	else:
		draw_set_transform(ribbon_c, -0.045, Vector2.ONE)
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-190.0, -30.0, 380.0, 60.0), Color(0.56, 0.12, 0.12, 0.98), Color(0.90, 0.74, 0.44, 0.85), 43, 4.0, Vector2(3.0, 5.0), 1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_set_transform(ribbon_c, -0.045, Vector2.ONE)
	var ev_title := str(current_event.get("title", "秘仪黑市 · 暗影天平"))
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(2.0, 2.5), ev_title, 350.0, 30, Color(0.18, 0.04, 0.03, 0.90), 18, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, ev_title, 350.0, 30, Color(0.99, 0.94, 0.84, 1.0), 18, 0.4)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2(552.0, 616.0), 27.0, Color(0.06, 0.02, 0.02, 0.42))
	draw_arc(Vector2(552.0, 616.0), 24.5, 0.0, TAU, 24, Color(0.94, 0.76, 0.42, 0.45), 1.4, true)
	TarotRenderer.draw_wax_seal(self, Vector2(552.0, 616.0), 24.0)

	# 做旧撕纸胶带叙事条（复用 ui_zine_skip_paper_btn.png，避开两端胶带并优先按逗号自然断行）
	var desc_r := Rect2(44.0, 706.0, 632.0, 140.0)
	var paper_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_skip_paper_btn.png")
	if paper_tex != null:
		draw_texture_rect(paper_tex, Rect2(desc_r.position + Vector2(3.0, 7.0), desc_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(paper_tex, desc_r, false, Color.WHITE)
	else:
		TarotRenderer.draw_torn_paper_rect(self, desc_r, Color(0.89, 0.83, 0.71, 0.98), Color(0.46, 0.36, 0.22, 0.76), 57, 4.0, Vector2(3.0, 6.0), 1.0, false)
	var desc_str := str(current_event.get("desc", "天平只称量代价 · 交出筹码，换取禁断牌面"))
	var desc_sz := 18
	var desc_lines := PackedStringArray()
	var comma_idx := desc_str.find("，")
	if comma_idx > 4 and comma_idx < desc_str.length() - 3:
		desc_lines.append(desc_str.substr(0, comma_idx + 1))
		desc_lines.append(desc_str.substr(comma_idx + 1))
	else:
		desc_lines = TarotRenderer.wrap_cn_text(f_bold, desc_str, desc_sz, 412.0)
	if desc_lines.size() > 3:
		desc_sz = 16
		desc_lines = TarotRenderer.wrap_cn_text(f_bold, desc_str, desc_sz, 428.0)
	var desc_lh := float(desc_sz) * 1.48
	var desc_start_y := desc_r.get_center().y - 4.0 - float(maxi(0, desc_lines.size() - 1)) * desc_lh * 0.5
	for row in range(desc_lines.size()):
		TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(360.0, desc_start_y + float(row) * desc_lh), desc_lines[row], 456.0, desc_sz, Color(0.10, 0.075, 0.05, 1.0), 13, 0.0)

	# 三档分栏选项条（复用 ui_wager_bar_crimson / normal / golden_selected，双行自适应零截断）
	var tex_bar_normal := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_normal.png")
	var tex_bar_crimson := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_crimson.png")
	var tex_bar_gold := TarotRenderer.get_tex("res://assets/ui/ui_wager_bar_golden_selected.png")
	var choices: Array = current_event.get("choices", [])
	for ci in range(choices.size()):
		var r := _event_choice_rect(ci)
		var is_held_ev := (_event_hold_idx == ci)
		var is_h := is_held_ev or r.has_point(hover_pos)
		var ev_sc := _button_press_scale("event_choice_%d" % ci)
		var lbl := str(choices[ci].get("label", ""))
		var sub := str(choices[ci].get("sub", ""))
		var bar_tex: Texture2D = tex_bar_gold if is_h else (tex_bar_crimson if ci == 0 else tex_bar_normal)
		var draw_r := r.grow_individual(8.0, 6.0, 8.0, 6.0) if is_h else r
		var bar_tint := Color.WHITE if (is_h or ci <= 1) else Color(0.88, 0.86, 0.84, 1.0)
		if is_h:
			_soft_pool(r.get_center(), r.size * Vector2(1.16, 1.48), Color(1.0, 0.80, 0.30, 0.30))
		if ev_sc < 0.999:
			draw_set_transform(r.get_center(), 0.0, Vector2(ev_sc, ev_sc))
			draw_r = Rect2(draw_r.position - r.get_center(), draw_r.size)
			r = Rect2(-r.size * 0.5, r.size)
		if bar_tex != null:
			draw_texture_rect(bar_tex, Rect2(draw_r.position + Vector2(0.0, 5.0), draw_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
			draw_texture_rect(bar_tex, draw_r, false, bar_tint)
		else:
			TarotRenderer.draw_ornate_panel(self, r, Color(0.32, 0.09, 0.11, 0.96) if ci == 0 else Color(0.16, 0.14, 0.12, 0.96), Color(0.12, 0.06, 0.06, 0.98), TarotRenderer.DS_GILDED, is_h)
		if ci == 0 or is_held_ev:
			TarotRenderer.draw_wax_seal(self, Vector2(r.position.x + 30.0, r.get_center().y), 15.0)
		if is_held_ev:
			draw_line(Vector2(r.position.x + 56.0, r.end.y - 12.0), Vector2(r.position.x + r.size.x * 0.28, r.end.y - 12.0), Color(TarotRenderer.DS_WAX_BRIGHT, 0.90), 2.0, true)

		# 左栏（深色区）：行动 / 代价
		var left_x0 := r.position.x + (54.0 if ci == 0 else 22.0)
		var left_x1 := r.position.x + r.size.x * (0.275 if is_h else 0.302)
		var left_w := maxf(80.0, left_x1 - left_x0 - 8.0)
		var left_cx := (left_x0 + left_x1) * 0.5
		var lbl_sz := 16
		var lbl_lines := TarotRenderer.wrap_cn_text(f_bold, lbl, lbl_sz, left_w)
		if lbl_lines.size() > 2:
			lbl_sz = 14
			lbl_lines = TarotRenderer.wrap_cn_text(f_bold, lbl, lbl_sz, left_w)
		var lbl_lh := float(lbl_sz) * 1.28
		var lbl_y0 := r.get_center().y - float(maxi(0, lbl_lines.size() - 1)) * lbl_lh * 0.5
		for row in range(mini(lbl_lines.size(), 3)):
			TarotRenderer.draw_text_outlined(self, f_bold, Vector2(left_cx, lbl_y0 + float(row) * lbl_lh), lbl_lines[row], lbl_sz, Color(0.99, 0.94, 0.84, 1.0), Color(0.05, 0.03, 0.02, 0.86), 1.1)

		# 右栏（浅羊皮纸区）：效果 / 收益（优先在左括号处自然断行，零省略号截断）
		if sub != "":
			var right_x0 := r.position.x + r.size.x * (0.312 if is_h else 0.332)
			var right_x1 := r.end.x - 28.0
			var right_w := maxf(180.0, right_x1 - right_x0)
			var right_cx := (right_x0 + right_x1) * 0.5
			var sub_sz := 15 if sub.length() > 22 else 16
			var sub_lines := PackedStringArray()
			var paren_idx := sub.find("（")
			if sub.length() > 22 and paren_idx > 4:
				sub_lines.append(sub.substr(0, paren_idx))
				sub_lines.append(sub.substr(paren_idx))
			else:
				sub_lines = TarotRenderer.wrap_cn_text(f_bold, sub, sub_sz, right_w)
			if sub_lines.size() > 2:
				sub_sz = 14
				sub_lines = TarotRenderer.wrap_cn_text(f_bold, sub, sub_sz, right_w)
			var sub_lh := float(sub_sz) * 1.32
			var sub_y0 := r.get_center().y - float(maxi(0, sub_lines.size() - 1)) * sub_lh * 0.5
			for row in range(mini(sub_lines.size(), 3)):
				TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(right_cx, sub_y0 + float(row) * sub_lh), sub_lines[row], right_w, sub_sz, Color(0.11, 0.08, 0.05, 1.0), 12, 0.0)
		if ev_sc < 0.999:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 最前景叠加全屏斜切撕纸荆棘框（同一 CanvasItem 绘制，绝不拦截点击）
	var corner_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_corner_frame_overlay.png")
	if corner_tex != null:
		draw_texture_rect(corner_tex, Rect2(0.0, 0.0, VIEW_W, VIEW_H), false, Color(1.0, 1.0, 1.0, 0.90))

func _draw_workshop_overlay() -> void:
	# 11_workshop_arcane_forge.png — 秘仪工坊炼金法阵（全贴图材质 × 无痕石板 × 双烛台 × 撕纸标注签 × 绯红火漆升华钮）
	var f_black := TarotRenderer.font_display_black()
	var f_bold := TarotRenderer.font_display_bold()
	if f_black == null:
		f_black = font
	if f_bold == null:
		f_bold = font

	var bg := TarotRenderer.get_workshop_bg_clean()
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/workshop_forge_bg.png")
	if bg != null:
		TarotRenderer.draw_tex_aspect_fill(self, bg, _screen_rect, Color(0.96, 0.94, 0.90, 1.0))
	else:
		draw_rect(_screen_rect, Color(0.06, 0.065, 0.072, 1.0), true)
	draw_rect(_screen_rect, Color(0.02, 0.018, 0.016, 0.16), true)

	# 左上/右下烛台呼吸暖橙光晕 + 中央炼金法阵柔金辉光
	var c_pulse := 0.86 + 0.14 * sin(global_time * 3.2)
	_soft_pool(Vector2(72.0, 326.0), Vector2(240.0, 240.0), Color(1.0, 0.68, 0.28, 0.22 * c_pulse))
	_soft_pool(Vector2(650.0, 934.0), Vector2(240.0, 240.0), Color(1.0, 0.68, 0.28, 0.22 * c_pulse))
	_soft_pool(Vector2(360.0, 460.0), Vector2(460.0, 440.0), Color(TarotRenderer.DS_GILDED, 0.16))

	# 左上返回箭（暗金圆环托底）+ 顶部哥特标题牌匾（复用 ui_gothic_title_plaque.png）
	var back_r := BTN_WORKSHOP_BACK
	draw_circle(back_r.get_center(), 24.0, Color(0.08, 0.07, 0.065, 0.86))
	draw_arc(back_r.get_center(), 24.0, 0.0, TAU, 24, Color(TarotRenderer.DS_GILDED, 0.72), 1.5, true)
	TarotRenderer.draw_tool_icon(self, back_r, "back")

	var title_r := Rect2(104.0, 18.0, 524.0, 124.0)
	var title_plaque_tex := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
	if title_plaque_tex != null:
		draw_texture_rect(title_plaque_tex, Rect2(title_r.position + Vector2(0.0, 5.0), title_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(title_plaque_tex, title_r, false, Color.WHITE)
	else:
		TarotRenderer.draw_ornate_panel(self, title_r, Color(0.24, 0.08, 0.09, 0.96), Color(0.10, 0.04, 0.05, 0.98), TarotRenderer.DS_GILDED, true)
	var title_cy := title_r.position.y + title_r.size.y * 0.564
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(367.5, title_cy + 2.0), "秘仪工坊 · ARCANE FORGE", 340.0, 23, Color(0.14, 0.05, 0.03, 0.86), 15, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(366.0, title_cy), "秘仪工坊 · ARCANE FORGE", 340.0, 23, TarotRenderer.DS_GILDED_TEXT, 15, 0.0)

	# 右上星屑铭牌（复用 ui_gothic_tag_plaque.png）+ 按住核价预览「现有 → 剩余」
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var dust_r := Rect2(458.0, 146.0, 226.0, 58.0)
	_soft_pool(dust_r.get_center(), dust_r.size * Vector2(1.22, 1.48), Color(TarotRenderer.DS_GILDED, 0.18))
	if tex_tag != null:
		draw_texture_rect(tex_tag, Rect2(dust_r.position + Vector2(0.0, 4.0), dust_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(tex_tag, dust_r, false, Color(1.08, 1.02, 0.92, 1.0))
	else:
		TarotRenderer.draw_bordered_pill(self, dust_r, Color(0.08, 0.08, 0.09, 0.94), TarotRenderer.DS_GILDED, 1.6, 1.0)
	var dust_lbl := "✦  %d 星屑" % stardust
	if _ws_hold_action != "":
		var h_spec := _workshop_action_spec(_ws_hold_action)
		var h_cost := int(h_spec["cost"])
		if bool(h_spec["valid"]):
			dust_lbl = "%d → %d 星屑" % [stardust, stardust - h_cost]
		else:
			dust_lbl = str(h_spec["deny_reason"])
	TarotRenderer.draw_text_heavy_fit(self, f_bold, dust_r.get_center(), dust_lbl, 176.0, 16 if _ws_hold_action != "" else 18, Color(0.98, 0.91, 0.72, 1.0), 11, 0.0)

	# 炼金法阵中央三张秘藏残页（刷新 45 ms 错峰总 320 ms 重铺；已购留「已购」凹印；购买 260 ms 卡背滑向牌库）
	for wi in [0, 2, 1]:
		if wi >= workshop_cards.size():
			continue
		var cr := _workshop_card_rect(wi)
		var cid := workshop_cards[wi]
		var is_center: bool = (wi == 1)
		var buy_spec := _workshop_action_spec("buy_%d" % wi)
		var reroll_u := 1.0
		if _ws_reroll_t < 1.0 and not reduced_motion:
			var r_ms := _ws_reroll_t * 320.0
			reroll_u = CardDealMotion.ease_cubic_out(clampf((r_ms - float(wi) * 45.0) / 230.0, 0.0, 1.0))
		if workshop_bought[wi]:
			TarotRenderer.draw_torn_paper_rect(self, cr.grow(-4.0), Color(0.11, 0.095, 0.082, 0.92), Color(0.56, 0.44, 0.24, 0.78), 211 + wi * 13, 2.8, Vector2(2.0, 5.0), 1.0, false)
			TarotRenderer.draw_wax_seal(self, cr.get_center() + Vector2(0.0, -18.0), 22.0)
			TarotRenderer.draw_text_heavy_fit(self, f_bold, cr.get_center() + Vector2(0.0, 28.0), "已 购", 120.0, 18, CardData.COL_BRASS_LIGHT, 13, 0.0)
		else:
			var hov := cr.has_point(hover_pos) and _ws_reroll_t >= 1.0
			var buy_sc := _button_press_scale("ws_buy_%d" % wi)
			var cc := Vector2(VIEW_W * 0.5, 420.0).lerp(cr.get_center(), reroll_u) + (Vector2(0.0, -8.0) if hov else Vector2.ZERO)
			var rot := 0.024 if is_center else (-0.050 if wi == 0 else 0.050)
			if is_center and reroll_u >= 0.99:
				_soft_pool(cc, cr.size * 1.85, Color(1.0, 0.78, 0.30, 0.28))
			elif hov:
				_soft_pool(cc, cr.size * 1.48, Color(TarotRenderer.DS_GILDED, 0.24))
			_draw_card_transformed(cid, cc, rot, (cr.size.x / HAND_CARD_W) * buy_sc * lerpf(0.82, 1.0, reroll_u), 1.0, 0.0, hov or is_center, reroll_u, false, false, false, bool(buy_spec["can_afford"]), CardData.COL_GOLD_BRIGHT)
			var tag_r := Rect2(cc.x - 68.0, cc.y + cr.size.y * 0.5 - 4.0, 136.0, 40.0)
			if bool(buy_spec["can_afford"]):
				_soft_pool(tag_r.get_center(), tag_r.size * Vector2(1.24, 1.48), Color(TarotRenderer.DS_GILDED, 0.20 * reroll_u))
			if tex_tag != null:
				draw_texture_rect(tex_tag, Rect2(tag_r.position + Vector2(0.0, 3.0), tag_r.size), false, Color(0.0, 0.0, 0.0, 0.48 * reroll_u))
				draw_texture_rect(tex_tag, tag_r, false, Color(1.06, 1.00, 0.90, reroll_u) if bool(buy_spec["can_afford"]) else Color(0.68, 0.65, 0.62, 0.88 * reroll_u))
			else:
				TarotRenderer.draw_bordered_pill(self, tag_r, Color(0.09, 0.08, 0.07, 0.94), Color(0.72, 0.58, 0.34, 0.88), 1.4, reroll_u)
			TarotRenderer.draw_text_heavy_fit(self, f_bold, tag_r.get_center(), "%d 星屑" % int(buy_spec["cost"]), 88.0, 14, Color(TarotRenderer.DS_GILDED_TEXT, reroll_u) if bool(buy_spec["can_afford"]) else Color(0.66, 0.60, 0.54, 0.80 * reroll_u), 11, 0.0)

	# 购买后 260 ms 卡背滑向牌库
	for bf: Dictionary in _ws_buy_fly:
		var bu := clampf(float(bf["t"]) / maxf(0.01, float(bf["dur"])), 0.0, 1.0)
		var be := CardDealMotion.ease_cubic_out(bu)
		var fp: Vector2 = bf["from"]
		var tp: Vector2 = bf["to"]
		var mp := fp.lerp(tp, 0.5) + Vector2(-60.0, -40.0)
		var cp := fp.lerp(mp, be).lerp(mp.lerp(tp, be), be)
		_draw_card_transformed(str(bf["id"]), cp, lerpf(0.0, -0.45, be), lerpf(0.72, 0.24, be), 0.0, 0.0, false, 1.0 - clampf((bu - 0.78) / 0.22, 0.0, 1.0), true, false, false, true)

	# 黄铜细引线与起止锚点铆钉（从三枚「60 星屑」铭牌底缘出发，避免压字）
	var deck_total := hand.size() + draw_pile.size() + discard_pile.size()
	var mid_tag := Rect2(268.0, 718.0, 184.0, 78.0)
	var line_col := Color(0.84, 0.70, 0.42, 0.82)
	var anchors: Array[Array] = [
		[Vector2(136.0, 622.0), Vector2(BTN_WORKSHOP_HEAL.get_center().x, BTN_WORKSHOP_HEAL.position.y + 4.0)],
		[Vector2(360.0, 632.0), Vector2(mid_tag.get_center().x, mid_tag.position.y + 4.0)],
		[Vector2(584.0, 622.0), Vector2(BTN_WORKSHOP_REROLL.get_center().x, BTN_WORKSHOP_REROLL.position.y + 4.0)],
	]
	for pair: Array in anchors:
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		draw_line(a, b, line_col, 1.6, true)
		for pt: Vector2 in [a, b]:
			draw_circle(pt, 4.2, Color(0.14, 0.10, 0.05, 0.90))
			draw_arc(pt, 4.0, 0.0, TAU, 12, line_col, 1.4, true)
			draw_circle(pt, 1.8, Color(1.0, 0.92, 0.68, 0.95))

	# 左撕纸标注卡：道心祈愿 (+500 / -40 星屑，回复时血量刻度 220 ms 追至新值)
	var heal_spec := _workshop_action_spec("heal")
	var heal_sc := _button_press_scale("ws_heal")
	var heal_hov := (not workshop_healed) and BTN_WORKSHOP_HEAL.has_point(hover_pos)
	if heal_hov:
		_soft_pool(BTN_WORKSHOP_HEAL.get_center(), BTN_WORKSHOP_HEAL.size * 1.38, Color(TarotRenderer.DS_GILDED, 0.24))
	draw_set_transform(BTN_WORKSHOP_HEAL.get_center(), 0.0, Vector2(heal_sc, heal_sc))
	var loc_heal := Rect2(-BTN_WORKSHOP_HEAL.size * 0.5, BTN_WORKSHOP_HEAL.size)
	var heal_fill := Color(0.95, 0.90, 0.79, 0.99) if heal_hov else (Color(0.90, 0.84, 0.72, 0.97) if not workshop_healed else Color(0.46, 0.42, 0.37, 0.90))
	var heal_rim := TarotRenderer.DS_GILDED if heal_hov else Color(0.48, 0.36, 0.20, 0.78)
	TarotRenderer.draw_torn_paper_rect(self, loc_heal, heal_fill, heal_rim, 301, 2.8, Vector2(2.0, 5.0), 1.0, heal_hov)
	draw_circle(Vector2(0.0, loc_heal.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, -12.0), "已祈愿" if workshop_healed else "道心 +500", loc_heal.size.x - 24.0, 19, Color(0.12, 0.09, 0.06, 1.0), 13, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 17.0), "道心 %d" % int(roundf(_ws_hp_display)) if workshop_healed else ("(-%d 星屑)" % int(heal_spec["cost"])), loc_heal.size.x - 24.0, 14, Color(0.32, 0.22, 0.12, 0.94), 11, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 中撕纸标注卡：星阶与牌库总览（鎏金铭刻 490–780 ms 按先旧值后新值各亮一次并留实心铆钉）
	TarotRenderer.draw_torn_paper_rect(self, mid_tag, Color(0.91, 0.86, 0.74, 0.97), Color(0.48, 0.36, 0.20, 0.78), 317, 2.8, Vector2(2.0, 5.0), 1.0, workshop_upgraded)
	draw_circle(Vector2(mid_tag.get_center().x, mid_tag.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	if workshop_upgraded and _ws_forge_card_name != "":
		var fg_ms := _ws_forge_t * 780.0
		var show_new := fg_ms >= 610.0 or _ws_forge_t >= 1.0
		var sub_forge := _ws_forge_new_label if show_new else _ws_forge_prev_label
		TarotRenderer.draw_text_heavy_fit(self, f_black, mid_tag.get_center() + Vector2(0.0, -11.0), _ws_forge_card_name, mid_tag.size.x - 20.0, 17, Color(0.48, 0.32, 0.10, 1.0), 12, 0.0)
		TarotRenderer.draw_text_heavy_fit(self, f_bold, mid_tag.get_center() + Vector2(0.0, 16.0), sub_forge, mid_tag.size.x - 20.0, 14, Color(0.18, 0.14, 0.09, 0.96), 11, 0.0)
		# 升级项目留下实心黄铜铆钉
		draw_circle(Vector2(mid_tag.end.x - 14.0, mid_tag.position.y + 14.0), 4.2, CardData.COL_GOLD_BRIGHT)
		draw_circle(Vector2(mid_tag.end.x - 14.0, mid_tag.position.y + 14.0), 1.8, Color(0.22, 0.14, 0.06, 1.0))
	else:
		TarotRenderer.draw_text_heavy_fit(self, f_black, mid_tag.get_center() + Vector2(0.0, -11.0), "★ → ★★", mid_tag.size.x - 24.0, 20, Color(0.48, 0.32, 0.10, 1.0), 14, 0.0)
		TarotRenderer.draw_text_heavy_fit(self, f_bold, mid_tag.get_center() + Vector2(0.0, 16.0), "牌库 %d 张" % deck_total, mid_tag.size.x - 24.0, 14, Color(0.18, 0.14, 0.09, 0.94), 11, 0.0)

	# 右撕纸标注卡：刷新货架 (-25 星屑)
	var reroll_spec := _workshop_action_spec("reroll")
	var reroll_sc := _button_press_scale("ws_reroll")
	var reroll_hov := (not workshop_rerolled) and BTN_WORKSHOP_REROLL.has_point(hover_pos)
	if reroll_hov:
		_soft_pool(BTN_WORKSHOP_REROLL.get_center(), BTN_WORKSHOP_REROLL.size * 1.38, Color(TarotRenderer.DS_GILDED, 0.24))
	draw_set_transform(BTN_WORKSHOP_REROLL.get_center(), 0.0, Vector2(reroll_sc, reroll_sc))
	var loc_reroll := Rect2(-BTN_WORKSHOP_REROLL.size * 0.5, BTN_WORKSHOP_REROLL.size)
	var reroll_fill := Color(0.95, 0.90, 0.79, 0.99) if reroll_hov else (Color(0.90, 0.84, 0.72, 0.97) if not workshop_rerolled else Color(0.46, 0.42, 0.37, 0.90))
	var reroll_rim := TarotRenderer.DS_GILDED if reroll_hov else Color(0.48, 0.36, 0.20, 0.78)
	TarotRenderer.draw_torn_paper_rect(self, loc_reroll, reroll_fill, reroll_rim, 331, 2.8, Vector2(2.0, 5.0), 1.0, reroll_hov)
	draw_circle(Vector2(0.0, loc_reroll.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, -12.0), "已刷新" if workshop_rerolled else "刷新货架", loc_reroll.size.x - 24.0, 19, Color(0.12, 0.09, 0.06, 1.0), 13, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 17.0), "残页已更新" if workshop_rerolled else ("(-%d 星屑)" % int(reroll_spec["cost"])), loc_reroll.size.x - 24.0, 14, Color(0.32, 0.22, 0.12, 0.94), 11, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 主按钮：锻造升华（按压核价显示「强化一张符合条件的牌」；成功后播 0–780 ms 鎏金铭刻分镜）
	var up_spec := _workshop_action_spec("upgrade")
	var up_r := BTN_WORKSHOP_UPGRADE
	var up_sc := _button_press_scale("ws_upgrade")
	var up_hov := (not workshop_upgraded) and up_r.has_point(hover_pos)
	if up_hov:
		_soft_pool(up_r.get_center(), up_r.size * Vector2(1.18, 1.56), Color(1.0, 0.72, 0.30, 0.28))
	draw_set_transform(up_r.get_center(), 0.0, Vector2(up_sc, up_sc))
	var loc_up := Rect2(-up_r.size * 0.5, up_r.size)
	var parch_tex := TarotRenderer.get_tex("res://assets/ui/ui_torn_parchment_cta.png")
	if parch_tex != null:
		var parch_r := loc_up.grow_individual(10.0, 9.0, 10.0, 9.0)
		draw_texture_rect(parch_tex, Rect2(parch_r.position + Vector2(0.0, 5.0), parch_r.size), false, Color(0.0, 0.0, 0.0, 0.44))
		draw_texture_rect(parch_tex, parch_r, false, Color(0.88, 0.84, 0.76, 0.90))
	var btn_crim_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_crimson.png")
	var up_draw_r := loc_up.grow_individual(14.0, 6.0, 14.0, 6.0)
	if btn_crim_tex != null:
		var crim_tint := Color(0.55, 0.52, 0.50, 0.92) if workshop_upgraded else (Color(1.12, 1.06, 1.02, 1.0) if up_hov else Color.WHITE)
		draw_texture_rect(btn_crim_tex, Rect2(up_draw_r.position + Vector2(0.0, 4.0), up_draw_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(btn_crim_tex, up_draw_r, false, crim_tint)
	else:
		TarotRenderer.draw_ornate_panel(self, loc_up, Color(0.42, 0.10, 0.12, 0.98), Color(0.20, 0.06, 0.07, 0.98), TarotRenderer.DS_GILDED, up_hov)
	TarotRenderer.draw_wax_seal(self, Vector2(0.0, up_draw_r.position.y + 4.0), 20.0)
	TarotRenderer.draw_wax_seal(self, Vector2(0.0, up_draw_r.end.y - 4.0), 17.5)
	var up_lbl := ("已铭刻 · %s" % _ws_forge_card_name) if (workshop_upgraded and _ws_forge_card_name != "") else ("已锻造升华" if workshop_upgraded else ("锻造升华 (-%d 星屑)" % int(up_spec["cost"])))
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(1.5, 2.0), up_lbl, 380.0, 24, Color(0.18, 0.04, 0.03, 0.90), 16, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, up_lbl, 380.0, 24, Color(0.98, 0.92, 0.78, 1.0), 16, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 鎏金铭刻 0–780 ms 分镜（0-140ms 3颗星屑弧线落向牌框上角 -> 140-360ms 金线沿两侧下刻 + 星盘反旋 9° -> 360-490ms 下框合拢冲击）
	if _ws_forge_t < 1.0 and not reduced_motion:
		var fms := _ws_forge_t * 780.0
		var fc := up_r.get_center()
		if fms < 220.0:
			for si in range(3):
				var su := clampf((fms - float(si) * 24.0) / 130.0, 0.0, 1.0)
				if su > 0.0 and su < 1.0:
					var sp_from := dust_r.get_center()
					var sp_to := Vector2(up_r.position.x + up_r.size.x * (0.28 + float(si) * 0.22), up_r.position.y + 6.0)
					var sp_ctrl := sp_from.lerp(sp_to, 0.5) + Vector2(36.0, -48.0)
					var sp_p := sp_from.lerp(sp_ctrl, su).lerp(sp_ctrl.lerp(sp_to, su), su)
					TarotRenderer.draw_icon_star(self, sp_p, 5.5, CardData.COL_GOLD_BRIGHT)
		if fms >= 140.0 and fms <= 520.0:
			var cut_u := clampf((fms - 140.0) / 220.0, 0.0, 1.0)
			var cut_a := 1.0 - smoothstep(380.0, 520.0, fms)
			var y_to := lerpf(up_r.position.y + 6.0, up_r.end.y - 6.0, cut_u)
			draw_line(Vector2(up_r.position.x + 12.0, up_r.position.y + 6.0), Vector2(up_r.position.x + 12.0, y_to), Color(CardData.COL_GOLD_BRIGHT, 0.92 * cut_a), 2.4, true)
			draw_line(Vector2(up_r.end.x - 12.0, up_r.position.y + 6.0), Vector2(up_r.end.x - 12.0, y_to), Color(CardData.COL_GOLD_BRIGHT, 0.92 * cut_a), 2.4, true)
			# 背后星盘反旋 9°
			var dial_rot := -deg_to_rad(9.0) * cut_u
			draw_arc(fc, 64.0, dial_rot, dial_rot + PI * 1.4, 24, Color(CardData.COL_GOLD_FX, 0.45 * cut_a), 1.6, true)
		if fms >= 360.0 and fms <= 540.0:
			var imp_u := clampf((fms - 360.0) / 180.0, 0.0, 1.0)
			var bot_c := Vector2(fc.x, up_r.end.y - 4.0)
			draw_arc(bot_c, lerpf(10.0, 56.0, CardDealMotion.ease_cubic_out(imp_u)), 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, 0.82 * (1.0 - imp_u)), 2.2, true)

	# 次按钮：焚毁冗牌 · 精简牌库（确认后缺角向内灰化 360 ms，纸灰朝上）
	var pg_spec := _workshop_action_spec("purge")
	var pg_r := BTN_WORKSHOP_PURGE
	var pg_sc := _button_press_scale("ws_purge")
	var pg_hov := (not workshop_purged) and pg_r.has_point(hover_pos)
	if pg_hov:
		_soft_pool(pg_r.get_center(), pg_r.size * Vector2(1.18, 1.52), Color(TarotRenderer.DS_GILDED, 0.22))
	draw_set_transform(pg_r.get_center(), 0.0, Vector2(pg_sc, pg_sc))
	var loc_pg := Rect2(-pg_r.size * 0.5, pg_r.size)
	var btn_brass_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
	var pg_draw_r := loc_pg.grow_individual(14.0, 5.0, 14.0, 5.0)
	if btn_brass_tex != null:
		var pg_tint := Color(0.56, 0.54, 0.52, 0.88) if workshop_purged else (Color(0.98, 0.96, 0.92, 1.0) if pg_hov else Color(0.76, 0.78, 0.82, 1.0))
		draw_texture_rect(btn_brass_tex, Rect2(pg_draw_r.position + Vector2(0.0, 4.0), pg_draw_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(btn_brass_tex, pg_draw_r, false, pg_tint)
	else:
		TarotRenderer.draw_ornate_panel(self, loc_pg, Color(0.14, 0.14, 0.15, 0.97), Color(0.08, 0.08, 0.09, 0.98), Color(0.66, 0.54, 0.32, 0.88), pg_hov)
	var pg_lbl := ("已焚毁 · %s" % _ws_purge_name) if (workshop_purged and _ws_purge_name != "") else ("已焚毁冗牌" if workshop_purged else ("焚毁冗牌 · 精简牌库 (-%d 星屑)" % int(pg_spec["cost"])))
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2.ZERO, pg_lbl, 380.0, 18, Color(0.94, 0.88, 0.76, 1.0), 13, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ws_purge_t < 1.0 and not reduced_motion:
		var ash_u := _ws_purge_t
		var shrink_r := pg_r.grow(-ash_u * 18.0)
		draw_rect(shrink_r, Color(0.28, 0.24, 0.22, 0.52 * (1.0 - ash_u)), false, 2.0)
	for pa: Dictionary in _ws_purge_ash:
		var pu := clampf(float(pa["t"]) / maxf(0.01, float(pa["max_t"])), 0.0, 1.0)
		draw_circle(Vector2(pa["pos"]), float(pa["r"]), Color(0.66, 0.60, 0.56, 0.78 * pu))

	# 按住核价目标提示条（如自动升级提前写明「强化一张符合条件的牌」）
	if _ws_hold_action != "":
		var h_sp := _workshop_action_spec(_ws_hold_action)
		var h_txt := "%s · 需 %d 星屑" % [str(h_sp["preview_title"]), int(h_sp["cost"])] if bool(h_sp["valid"]) else str(h_sp["deny_reason"])
		var h_w := clampf(font.get_string_size(h_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 34.0, 180.0, 420.0)
		var h_r := Rect2((VIEW_W - h_w) * 0.5, 816.0, h_w, 30.0)
		TarotRenderer.draw_sleek_pill(self, h_r, Color(0.10, 0.08, 0.06, 0.94), CardData.COL_GOLD_BRIGHT if bool(h_sp["valid"]) else TarotRenderer.DS_WAX_BRIGHT, 0.98)
		TarotRenderer.draw_text_fit(self, f_bold, h_r.get_center(), h_txt, h_w - 20.0, 14, Color(0.99, 0.94, 0.80, 1.0), 11, 0.4)

	# 底部离场按钮（复用 ui_gothic_tag_plaque.png + 统一按压缩放）
	var lv_r := BTN_WORKSHOP_LEAVE
	var lv_sc := _button_press_scale("ws_leave")
	var lv_hov := lv_r.has_point(hover_pos)
	if lv_hov:
		_soft_pool(lv_r.get_center(), lv_r.size * Vector2(1.22, 1.48), Color(TarotRenderer.DS_GILDED, 0.26))
	draw_set_transform(lv_r.get_center(), 0.0, Vector2(lv_sc, lv_sc))
	var loc_lv := Rect2(-lv_r.size * 0.5, lv_r.size)
	if tex_tag != null:
		draw_texture_rect(tex_tag, Rect2(loc_lv.position + Vector2(0.0, 4.0), loc_lv.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(tex_tag, loc_lv, false, Color(1.14, 1.08, 0.96, 1.0) if lv_hov else Color(1.0, 0.96, 0.90, 1.0))
	else:
		TarotRenderer.draw_ornate_button(self, loc_lv, font, "离开工坊 · 迎战第 %d 波" % wave, 17, "gold", true)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2.ZERO, "离开工坊 · 迎战第 %d 波" % wave, 250.0, 17, TarotRenderer.DS_GILDED_TEXT, 12, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_true_ending_overlay() -> void:
	# 19 日蚀终局四段演出：0 指针走一格（面具不透光） / 1 面具裂开一角 0–980 ms / 2 牌面退亮 / 3 微光交继续入口
	var bg_dim := 1.0 if ending_step < 2 else 0.78
	UI.art(self, "true_ending_eclipse_bg", UI.SCREEN, Color(bg_dim, bg_dim, bg_dim, 1.0))
	if ending_step == 0:
		# 第 1 段：钟楼指针走一格（~15°），面具绝不提前透光
		var hand_ang := -PI * 0.5 + deg_to_rad(15.0) * CardDealMotion.ease_cubic_out(clampf(_ending_step_t / 0.36, 0.0, 1.0))
		var clock_c := Vector2(360.0, 316.0)
		draw_line(clock_c, clock_c + Vector2.from_angle(hand_ang) * 44.0, Color(CardData.COL_GOLD_BRIGHT, 0.78), 2.4, true)
		draw_circle(clock_c, 4.0, CardData.COL_GOLD_BRIGHT)
	elif ending_step >= 1:
		var e_ms := 980.0 if _ending_mask_cracked else (_ending_crack_t * 1000.0)
		var mask_c := Vector2(360.0, 446.0)
		if ending_step == 1 and e_ms < 400.0 and not reduced_motion:
			# 0–180 ms 牌心聚拢细线 -> 180–400 ms 金线从双手间升至眼眶
			var rise_u := clampf((e_ms - 180.0) / 220.0, 0.0, 1.0)
			if e_ms >= 180.0:
				var tip_y := lerpf(640.0, mask_c.y + 12.0, rise_u)
				draw_line(Vector2(360.0, 640.0), Vector2(360.0, tip_y), Color(CardData.COL_GOLD_BRIGHT, 0.88), 2.2, true)
		# 400–620 ms 主裂纹在前、支线晚 45 ms；此后静候保留暗金裂口不重复裂开
		if e_ms >= 400.0 or _ending_mask_cracked or reduced_motion:
			var crack_a := (smoothstep(0.0, 120.0, e_ms) if reduced_motion else (0.94 if e_ms < 620.0 else 0.56))
			var main_u := 1.0 if (_ending_mask_cracked or reduced_motion) else clampf((e_ms - 400.0) / 140.0, 0.0, 1.0)
			var br_u := 1.0 if (_ending_mask_cracked or reduced_motion) else clampf((e_ms - 445.0) / 140.0, 0.0, 1.0)
			var m_end := mask_c + Vector2(56.0, -34.0) * main_u
			draw_line(mask_c, m_end, Color(CardData.COL_GOLD_BRIGHT, crack_a), 2.6, true)
			if br_u > 0.02:
				draw_line(mask_c + Vector2(18.0, -10.0), mask_c + Vector2(18.0 + 36.0 * br_u, -10.0 + 28.0 * br_u), Color(CardData.COL_GOLD_BRIGHT, crack_a * 0.82), 1.8, true)
		# 3 片金属碎角向侧下方离开
		for es: Dictionary in _ending_shards:
			var sa := clampf(float(es["t"]) / maxf(0.01, float(es["max_t"])), 0.0, 1.0)
			var sp: Vector2 = es["pos"]
			var sr := float(es["sz"])
			var srot := float(es["rot"])
			draw_set_transform(sp, srot, Vector2.ONE)
			draw_colored_polygon(PackedVector2Array([Vector2(-sr, -sr * 0.5), Vector2(sr, 0.0), Vector2(-sr * 0.3, sr)]), Color(0.92, 0.80, 0.52, sa * 0.90))
			draw_set_transform(Vector2.ZERO)
	UI.art(self, UI.PAPER, Rect2(49, 91, 622, 141))
	UI.label(self, Vector2(360, 163), "终局 · 碎裂的日蚀面具", 526, 49, UI.INK, 900)
	UI.rule(self, Vector2(360, 252), 412)
	UI.corners(self)
	UI.glow(self, Vector2(360, 1045), Vector2(1410, 718), Color(0.017, 0.011, 0.043, 0.98))
	var final_page := ending_step >= CardData.TRUE_ENDING_LINES.size() - 1
	var line_txt := str(CardData.TRUE_ENDING_LINES[clampi(ending_step, 0, CardData.TRUE_ENDING_LINES.size() - 1)])
	UI.quote(self, line_txt, 948, 38)
	var cta_glow := 1.0 if (final_page and not reduced_motion) else 0.88
	UI.primary(self, Rect2(76, 1030, 556, 128), "TRUE ENDING · 第零真相", 34)
	UI.label(self, Vector2(360, 1201), "轻触步入尾声" if final_page else "轻触继续  ·  %d / %d" % [ending_step + 1, CardData.TRUE_ENDING_LINES.size()], 330, 24, Color(UI.GOLD, cta_glow))

# ── 《被划去的名字》支线接入（独立档案、剧情流转、双波门廊战、追射与校勘）────
func _setup_vera_adventure() -> void:
	var adv_path := override_adventure_save_path
	if adv_path == "":
		adv_path = OS.get_environment("SILENT_TABLE_ADV_SAVE")
	adventure_store = AdventureStoreScript.new(adv_path)
	adventure_store.load_store()
	vera_view = VeraViewScript.new()
	vera_view.visible = false
	vera_view.action_triggered.connect(_on_vera_action_triggered)
	add_child(vera_view)
	ash_bridge_view = preload("res://scripts/adventure/ash_bridge_view.gd").new()
	ash_bridge_view.visible = false
	ash_bridge_view.action_triggered.connect(_on_ash_bridge_action_triggered)
	add_child(ash_bridge_view)
	adventure_deck_editor = AdventureDeckEditorScript.new()
	adventure_deck_editor.visible = false
	adventure_deck_editor.close_requested.connect(_on_deck_editor_close)
	adventure_deck_editor.inspect_requested.connect(_on_deck_editor_inspect)
	adventure_deck_editor.state_changed.connect(_on_deck_editor_state_changed)
	add_child(adventure_deck_editor)
	_vera_restart_overlay = Node2D.new()
	_vera_restart_overlay.visible = false
	_vera_restart_overlay.z_index = 25
	_vera_restart_overlay.draw.connect(_draw_vera_restart_modal)
	add_child(_vera_restart_overlay)

func _open_adventure_deck_editor(return_phase: Phase, open_echo_preview: bool = false) -> void:
	if adventure_store == null or adventure_deck_editor == null:
		return
	_deck_editor_return_phase = return_phase
	if return_phase == Phase.ARCHIVE:
		_deck_editor_return_archive_page = archive_page
		_deck_editor_return_archive_tab = archive_tab
	menu_open = false
	confirm_new_game = false
	codex_open = false
	inspect_card_id = ""
	_vera_confirm_restart_modal = false
	if vera_view != null:
		vera_view.visible = false
		vera_view.cancel_pointer()
	if ash_bridge_view != null:
		ash_bridge_view.visible = false
		ash_bridge_view.cancel_pointer()
	phase = Phase.ADVENTURE_DECK_EDITOR
	_layout_adventure(adventure_deck_editor)
	adventure_deck_editor.open_with_store(adventure_store, open_echo_preview)
	adventure_deck_editor.visible = true
	var deck_warns: Array = adventure_store.consume_deck_warnings()
	if not deck_warns.is_empty():
		adventure_deck_editor.call("_set_feedback", str(deck_warns[0]), true)
	if sfx != null:
		sfx.play_page_turn(1)
	queue_redraw()

func _on_deck_editor_close() -> void:
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = false
		adventure_deck_editor.cancel_pointer()
	if _deck_editor_return_phase == Phase.ARCHIVE:
		phase = Phase.ARCHIVE
		archive_tab = _deck_editor_return_archive_tab
		archive_page = _deck_editor_return_archive_page
		archive_scroll_page = float(archive_page)
	elif _deck_editor_return_phase == Phase.VERA_STORY:
		phase = Phase.VERA_STORY
		if vera_view != null:
			vera_view.visible = true
			_layout_adventure(vera_view)
			_refresh_vera_view(false)
	elif _deck_editor_return_phase == Phase.ASH_BRIDGE:
		_enter_ash_bridge("prepare")
		return
	else:
		phase = _deck_editor_return_phase
	if sfx != null:
		sfx.play_ui_click()
	queue_redraw()

func _on_deck_editor_inspect(card_id: String) -> void:
	if card_id == "" or not CardData.has_card(card_id):
		return
	_open_card_inspector(card_id, false)
	queue_redraw()

func _on_deck_editor_state_changed() -> void:
	if phase == Phase.VERA_STORY:
		_refresh_vera_view(true)

func _draw_vera_restart_modal() -> void:
	var ci: CanvasItem = _vera_restart_overlay
	if ci == null or not _vera_confirm_restart_modal:
		return
	_vera_restart_hits.clear()
	ci.draw_rect(_screen_rect.grow(24.0), Color(0.02, 0.02, 0.03, 0.80), true)
	var mr := Rect2(64.0, 380.0, VIEW_W - 128.0, 420.0)
	ci.draw_rect(mr, Color(0.11, 0.09, 0.09, 0.98), true)
	ci.draw_rect(mr, CardData.COL_GOLD_FX, false, 2.0)
	var f_t := TarotRenderer.font_display_black()
	if f_t == null:
		f_t = font
	var active_id := str(adventure_store.call("active_deck_id")) if adventure_store != null else "A"
	var ab: Variant = adventure_store.data.get("active_battle", null) if adventure_store != null else null
	var ab_w := clampi(int((ab as Dictionary).get("wave", 1)), 1, 2) if (ab is Dictionary) else 1
	TarotRenderer.draw_text_heavy_fit(ci, f_t, Vector2(VIEW_W * 0.5, mr.position.y + 66.0), "重新挑战旧约门廊？", mr.size.x - 48.0, 30, CardData.COL_GOLD_BRIGHT, 22, 0.0)
	var body_lines := TarotRenderer.wrap_cn_text(font, "将丢弃当前第 %d 波的未完成快照，并改用方案 %s 从第 1 波重新开始。已获得的卡牌与调查记录不受影响。" % [ab_w, active_id], 20, mr.size.x - 68.0)
	var by := mr.position.y + 132.0
	for bl in body_lines:
		TarotRenderer.draw_text_fit(ci, font, Vector2(VIEW_W * 0.5, by), bl, mr.size.x - 68.0, 20, CardData.COL_IVORY_LIGHT, 15, 0.0)
		by += 30.0
	var b_ok := Rect2(mr.position.x + 48.0, mr.end.y - 160.0, mr.size.x - 96.0, 58.0)
	var b_cancel := Rect2(mr.position.x + 48.0, mr.end.y - 88.0, mr.size.x - 96.0, 54.0)
	TarotRenderer.draw_ornate_button(ci, b_ok, font, "丢弃快照并用方案 %s 重开" % active_id, 20, "crimson", true)
	TarotRenderer.draw_ornate_button(ci, b_cancel, font, "取消，保留当前进度", 20, "slate", true)
	_vera_restart_hits.append({"id": "confirm_restart", "rect": b_ok})
	_vera_restart_hits.append({"id": "cancel_restart", "rect": b_cancel})

func _handle_vera_restart_modal_click(pos: Vector2) -> void:
	for h in _vera_restart_hits:
		if (h["rect"] as Rect2).has_point(pos):
			var id := str(h["id"])
			_vera_confirm_restart_modal = false
			if _vera_restart_overlay != null:
				_vera_restart_overlay.visible = false
			if id == "confirm_restart":
				_start_vera_gate_encounter(false)
			elif sfx != null:
				sfx.play_ui_click()
			queue_redraw()
			return

func _is_vera_gate_battle() -> bool:
	return battle_context == VeraEncounterScript.BATTLE_ID

func _is_ash_bridge_battle() -> bool:
	return battle_context == AshBridgeScript.BATTLE_ID

func _is_adventure_battle() -> bool:
	return battle_context == VeraEncounterScript.BATTLE_ID or battle_context == AshBridgeScript.BATTLE_ID

func _is_vera_context() -> bool:
	return phase == Phase.VERA_STORY or phase == Phase.ASH_BRIDGE or phase == Phase.ADVENTURE_DECK_EDITOR or _is_adventure_battle()

func _chronicle_bridge_rect() -> Rect2:
	return Rect2(28.0, 760.0, 180.0, 112.0)

func _enter_ash_bridge(page: String = "map") -> void:
	if adventure_store == null or ash_bridge_view == null:
		return
	_ash_bridge_return_page = page if page != "" else "map"
	menu_open = false
	confirm_new_game = false
	codex_open = false
	inspect_card_id = ""
	drag_hand_idx = -1
	is_dragging = false
	is_swiping_hand = false
	_btn_press_id = ""
	_btn_press_active = false
	_vera_confirm_restart_modal = false
	_vera_end_modal.clear()
	if vera_view != null:
		vera_view.visible = false
		vera_view.cancel_pointer()
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = false
		adventure_deck_editor.cancel_pointer()
	phase = Phase.ASH_BRIDGE
	_layout_adventure(ash_bridge_view)
	ash_bridge_view.open_with_store(adventure_store, _ash_bridge_return_page)
	ash_bridge_view.visible = true
	if sfx != null:
		sfx.play_page_turn(1)
	queue_redraw()

func _on_ash_bridge_action_triggered(action: String) -> void:
	if adventure_store == null:
		return
	match action:
		"back":
			if ash_bridge_view != null:
				ash_bridge_view.visible = false
				ash_bridge_view.cancel_pointer()
			_enter_chronicle(true)
			if sfx != null:
				sfx.play_ui_click()
			queue_redraw()
		"edit":
			_open_adventure_deck_editor(Phase.ASH_BRIDGE, false)
		"start":
			_start_ash_bridge_encounter(false)
		"resume":
			_start_ash_bridge_encounter(true)
		"vera":
			if ash_bridge_view != null:
				ash_bridge_view.visible = false
				ash_bridge_view.cancel_pointer()
			_enter_vera_story()

func _chronicle_c1_pos() -> Vector2:
	return Vector2(194.0, 428.0)

func _chronicle_c1_rot() -> float:
	return -0.055

func _chronicle_vera_local_tag_rect() -> Rect2:
	return Rect2(-120.0, 34.0, 198.0, 54.0)

func _chronicle_c1_aabb() -> Rect2:
	return Rect2(44.0, 240.0, 300.0, 376.0)

func _chronicle_vera_hit_contains(pos: Vector2) -> bool:
	var local := (pos - _chronicle_c1_pos()).rotated(-_chronicle_c1_rot())
	var c1_rect := Rect2(-134.0, -176.0, 268.0, 352.0)
	var tag_rect := _chronicle_vera_local_tag_rect().grow(6.0)
	return c1_rect.has_point(local) or tag_rect.has_point(local)

func _enter_vera_story(forced_node: String = "") -> void:
	if adventure_store == null or vera_view == null:
		return
	_vera_entry_return_phase = Phase.CHRONICLE
	menu_open = false
	confirm_new_game = false
	codex_open = false
	inspect_card_id = ""
	drag_hand_idx = -1
	is_dragging = false
	is_swiping_hand = false
	_btn_press_id = ""
	_btn_press_active = false
	_vera_confirm_restart_modal = false
	_vera_end_modal.clear()
	vera_view.close_proofread_modal()
	vera_view.cancel_pointer()
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = false
	var summary := VeraStoryScript.resolve_entry_summary(adventure_store.data)
	var target_node := forced_node
	if target_node == "":
		var en := str(summary.get("entry_node", "opening"))
		if en == "battle_resume":
			target_node = "prepare"
		else:
			target_node = en
	if target_node != "" and target_node != str(adventure_store.vera().get("node", "opening")):
		var candidate: Dictionary = adventure_store.snapshot()
		candidate["vera"]["node"] = target_node
		adventure_store.commit(candidate)
	phase = Phase.VERA_STORY
	_layout_adventure(vera_view)
	_refresh_vera_view(false)
	vera_view.visible = true
	if adventure_store.last_error != "":
		vera_view.set_write_error(adventure_store.last_error)
	elif adventure_store.recovered_from_backup:
		vera_view.show_toast("已从备份恢复冒险存档")
	else:
		var d_warns: Array = adventure_store.consume_deck_warnings()
		if not d_warns.is_empty():
			vera_view.show_toast(str(d_warns[0]))
	if sfx != null:
		sfx.play_page_turn(1)
	queue_redraw()

func _refresh_vera_view(keep_scroll: bool = false) -> void:
	if vera_view == null or adventure_store == null:
		return
	var vm := VeraStoryScript.build_view_model(adventure_store.data, _vera_transient)
	vera_view.set_view_model(vm, keep_scroll)

func _on_vera_action_triggered(action_id: String, payload: Dictionary) -> void:
	if adventure_store == null or vera_view == null:
		return
	if action_id == "retry_save":
		if _vera_pending_retry_action != "":
			var ra := _vera_pending_retry_action
			var rp := _vera_pending_retry_payload.duplicate(true)
			_vera_pending_retry_action = ""
			_vera_pending_retry_payload = {}
			_on_vera_action_triggered(ra, rp)
		else:
			vera_view.set_write_error("")
		return

	var story_act := str(payload.get("action", action_id))
	var res := VeraStoryScript.apply_action(adventure_store.data, story_act, payload)
	var events: Array = res.get("events", [])
	for ev in events:
		var ev_s := str(ev)
		if ev_s.begins_with("claim_witness:"):
			var who := ev_s.substr(14)
			var wres: Dictionary = adventure_store.claim_stag_witness(who)
			if not bool(wres.get("ok", false)):
				_vera_pending_retry_action = action_id
				_vera_pending_retry_payload = payload.duplicate(true)
				vera_view.set_write_error(str(wres.get("error", "写入失败")))
				return
			vera_view.set_write_error("")
			if sfx != null:
				sfx.play_fusion()
			_refresh_vera_view(false)
			return
		elif ev_s == "claim_proofread":
			var bres: Dictionary = adventure_store.claim_proofread_bond()
			if not bool(bres.get("ok", false)):
				_vera_pending_retry_action = action_id
				_vera_pending_retry_payload = payload.duplicate(true)
				vera_view.set_write_error(str(bres.get("error", "写入失败")))
				return
			vera_view.set_write_error("")
			if sfx != null and bool(bres.get("newly_claimed", false)):
				sfx.play_fusion()
			_refresh_vera_view(false)
			return
		elif ev_s == "open_deck_editor":
			_open_adventure_deck_editor(Phase.VERA_STORY, false)
			return
		elif ev_s == "open_deck_editor_echo":
			_open_adventure_deck_editor(Phase.VERA_STORY, true)
			return
		elif ev_s.begins_with("slot_rejected:"):
			vera_view.show_toast(ev_s.substr(14))
			if sfx != null:
				sfx.play_deny()
			return
		elif ev_s == "start_gate":
			var ab: Variant = adventure_store.data.get("active_battle", null)
			var has_ab := ab is Dictionary and not (ab as Dictionary).is_empty()
			var deck_chk := VeraEncounterScript.build_verified_deck(adventure_store.data)
			if not bool(deck_chk.get("valid", false)):
				var errs: Array = deck_chk.get("errors", [])
				vera_view.set_write_error("当前牌组无法出战：" + (str(errs[0]) if not errs.is_empty() else "请先编辑修复。"))
				if sfx != null:
					sfx.play_deny()
				return
			if has_ab and not bool(payload.get("confirmed_restart", false)):
				_vera_confirm_restart_modal = true
				if _vera_restart_overlay != null:
					_vera_restart_overlay.visible = true
					_vera_restart_overlay.queue_redraw()
				if sfx != null:
					sfx.play_ui_click()
				return
			_start_vera_gate_encounter(false)
			return
		elif ev_s == "resume_battle":
			_start_vera_gate_encounter(true)
			return
		elif ev_s == "return_chronicle":
			vera_view.visible = false
			vera_view.set_write_error("")
			_enter_chronicle(true)
			if sfx != null:
				sfx.play_ui_click()
			return

	if bool(res.get("dirty", false)):
		var candidate: Dictionary = res["candidate"]
		if not adventure_store.commit(candidate):
			_vera_pending_retry_action = action_id
			_vera_pending_retry_payload = payload.duplicate(true)
			vera_view.set_write_error(str(adventure_store.last_error))
			return
		vera_view.set_write_error("")
		var keep_scr := (story_act == "puzzle_mark" or story_act == "puzzle_clear" or story_act == "puzzle_hint" or story_act == "puzzle_turn" or story_act == "select_slot" or story_act == "recommend_slot")
		if sfx != null:
			if events.has("puzzle_solved"):
				sfx.play_fusion()
			elif events.has("puzzle_wrong"):
				sfx.play_deny()
			else:
				sfx.play_ui_click()
		_refresh_vera_view(keep_scr)

func _capture_classic_memory_state() -> Dictionary:
	return {
		"phase": int(phase),
		"wave": wave,
		"hp": hp,
		"hp_display": hp_display,
		"mana": mana,
		"max_mana_per_wave": max_mana_per_wave,
		"stardust": stardust,
		"calamity_level": calamity_level,
		"selected_pact_id": selected_pact_id,
		"tutorial_step": tutorial_step,
		"hand": hand.duplicate(),
		"hand_lift": hand_lift.duplicate(),
		"draw_pile": draw_pile.duplicate(),
		"discard_pile": discard_pile.duplicate(),
		"card_choices": card_choices.duplicate(),
		"relics": relics.duplicate(),
		"relic_choices": relic_choices.duplicate(),
		"grid_units": _save_grid_map(grid_units),
		"grid_traps": _save_grid_map(grid_traps),
		"enemies": _save_value(enemies),
		"spawn_queue": _save_value(spawn_queue),
		"wave_timer": wave_timer,
		"wave_preview_lanes": wave_preview_lanes.duplicate(),
		"wave_preview_text": wave_preview_text,
		"wave_preview_is_boss": wave_preview_is_boss,
		"lantern_state": _save_value(lantern_state),
		"prep_reposition_left": prep_reposition_left,
		"prep_mulligan_left": prep_mulligan_left,
		"chain_count": chain_count,
		"chain_decay_timer": chain_decay_timer,
		"chain_bonus_mult": chain_bonus_mult,
		"bell_used": bell_used,
		"hourglass_used_this_wave": hourglass_used_this_wave,
		"pending_wave_draw": pending_wave_draw,
		"boss_wager_tier": boss_wager_tier,
		"boss_wager_resolved_wave": boss_wager_resolved_wave,
		"resume_available": resume_available,
		"resume_wave": resume_wave,
		"battle_speed": battle_speed,
	}

func _restore_classic_memory_state(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	wave = int(snap.get("wave", 1))
	hp = int(snap.get("hp", MAX_HP))
	hp_display = float(snap.get("hp_display", float(hp)))
	mana = int(snap.get("mana", 8))
	max_mana_per_wave = int(snap.get("max_mana_per_wave", 6))
	stardust = int(snap.get("stardust", 40))
	calamity_level = int(snap.get("calamity_level", 0))
	selected_pact_id = str(snap.get("selected_pact_id", "storm_oath"))
	tutorial_step = int(snap.get("tutorial_step", 3))
	hand.clear()
	for c in snap.get("hand", []):
		hand.append(str(c))
	hand_lift.clear()
	hand_lift_velocity.clear()
	hand_anim.clear()
	for i in range(hand.size()):
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
	draw_pile.clear()
	for c in snap.get("draw_pile", []):
		draw_pile.append(str(c))
	discard_pile.clear()
	for c in snap.get("discard_pile", []):
		discard_pile.append(str(c))
	card_choices.clear()
	for c in snap.get("card_choices", []):
		card_choices.append(str(c))
	relics.clear()
	for r in snap.get("relics", []):
		relics.append(str(r))
	relic_choices.clear()
	for r in snap.get("relic_choices", []):
		relic_choices.append(str(r))
	_restore_grid_map(grid_units, snap.get("grid_units", []))
	_restore_grid_map(grid_traps, snap.get("grid_traps", []))
	enemies.clear()
	for e in _load_value(snap.get("enemies", [])):
		if e is Dictionary:
			enemies.append(e)
	spawn_queue.clear()
	for s in _load_value(snap.get("spawn_queue", [])):
		if s is Dictionary:
			spawn_queue.append(s)
	wave_timer = float(snap.get("wave_timer", 0.0))
	wave_preview_lanes.clear()
	for ln in snap.get("wave_preview_lanes", []):
		wave_preview_lanes.append(int(ln))
	wave_preview_text = str(snap.get("wave_preview_text", ""))
	wave_preview_is_boss = bool(snap.get("wave_preview_is_boss", false))
	lantern_state = LanternDefenseScript.normalize_loaded_state(_load_value(snap.get("lantern_state", {})))
	prep_reposition_left = clampi(int(snap.get("prep_reposition_left", 0)), 0, 1)
	prep_mulligan_left = clampi(int(snap.get("prep_mulligan_left", 0)), 0, 1)
	_cancel_prep_tactical_mode()
	chain_count = int(snap.get("chain_count", 0))
	chain_decay_timer = float(snap.get("chain_decay_timer", 0.0))
	chain_bonus_mult = float(snap.get("chain_bonus_mult", 0.5))
	bell_used = bool(snap.get("bell_used", false))
	hourglass_used_this_wave = bool(snap.get("hourglass_used_this_wave", false))
	pending_wave_draw = int(snap.get("pending_wave_draw", 0))
	boss_wager_tier = int(snap.get("boss_wager_tier", 1))
	boss_wager_resolved_wave = int(snap.get("boss_wager_resolved_wave", -1))
	resume_available = bool(snap.get("resume_available", false))
	resume_wave = int(snap.get("resume_wave", 0))
	battle_speed = float(snap.get("battle_speed", 1.0))
	_snap_all_hand_deals_to_rest()

func _clear_transient_battle_fx() -> void:
	Engine.time_scale = 1.0
	bell_slowmo_elapsed = BELL_SLOWMO_SECONDS
	play_fly_fx.clear()
	deck_in_fx.clear()
	flip_fx.clear()
	floaters.clear()
	relic_trigger_fx.clear()
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	is_swiping_hand = false
	drag_cancel_active = false
	swipe_detonate_active = false
	swipe_detonate_trail.clear()
	_cancel_prep_tactical_mode()
	codex_open = false
	inspect_card_id = ""
	menu_open = false
	confirm_new_game = false
	_vera_confirm_restart_modal = false
	_vera_checkpoint_retry_state.clear()
	_vera_end_modal.clear()
	if vera_view != null:
		vera_view.close_proofread_modal()
	if vfx != null:
		vfx.reset(VIEW_W, VIEW_H)
	if grimoire_fx != null:
		grimoire_fx.reset()

func _start_vera_gate_encounter(resume_saved: bool) -> bool:
	if adventure_store == null:
		return false
	var saved_ab: Variant = adventure_store.data.get("active_battle", null)
	if resume_saved and not VeraEncounterScript.validate_active_battle(saved_ab):
		var bad_msg := "未完成快照缺失或校验失败，无法续战。请确认重新挑战（旧快照未被覆盖）。"
		if vera_view != null and phase == Phase.VERA_STORY:
			vera_view.set_write_error(bad_msg)
		else:
			_show_toast(bad_msg)
		return false
	if not resume_saved:
		var precheck := VeraEncounterScript.build_verified_deck(adventure_store.data)
		if not bool(precheck.get("valid", false)):
			var errs: Array = precheck.get("errors", [])
			var msg := "当前牌组不合法，无法出战：" + (str(errs[0]) if not errs.is_empty() else "请先编辑。")
			if vera_view != null and phase == Phase.VERA_STORY:
				vera_view.set_write_error(msg)
			else:
				_show_toast(msg)
			return false

	if not _is_adventure_battle():
		_classic_run_backup = _capture_classic_memory_state()
	battle_context = VeraEncounterScript.BATTLE_ID
	suppress_run_save = true
	_clear_transient_battle_fx()
	if vera_view != null:
		vera_view.visible = false
	if ash_bridge_view != null:
		ash_bridge_view.visible = false
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = false

	if resume_saved and VeraEncounterScript.validate_active_battle(saved_ab):
		var ab: Dictionary = saved_ab
		var snap_max_hp := maxi(VeraEncounterScript.STARTING_HP, int(ab.get("max_hp", VeraEncounterScript.STARTING_HP)))
		var snap_dmg_mult := maxf(0.1, float(ab.get("damage_mult", 1.0)))
		var snap_level := clampi(int(ab.get("level", 1)), 1, AshBridgeScript.MAX_LEVEL)
		var snap_box_rank := clampi(int(ab.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)
		var snap_power := int(ab.get("power", roundi(500.0 * (float(snap_max_hp) / 4000.0 + snap_dmg_mult))))
		_adventure_battle_stats = {
			"level": snap_level,
			"max_hp": snap_max_hp,
			"damage_mult": snap_dmg_mult,
			"power": snap_power,
			"box_rank": snap_box_rank,
		}
		phase = Phase.PREP
		wave = clampi(int(ab.get("wave", 1)), 1, VeraEncounterScript.MAX_WAVES)
		hp = clampi(int(ab.get("hp", snap_max_hp)), 1, snap_max_hp)
		hp_display = float(hp)
		mana = maxi(0, int(ab.get("mana", VeraEncounterScript.STARTING_MANA)))
		max_mana_per_wave = VeraEncounterScript.BASE_MANA_PER_WAVE
		calamity_level = 0
		tutorial_step = 3
		relics.clear()
		relic_choices.clear()
		card_choices.clear()
		enemies.clear()
		spawn_queue.clear()
		lantern_state = LanternDefenseScript.make_empty_state()
		prep_reposition_left = 0
		prep_mulligan_left = 0
		wave_timer = 0.0
		chain_count = 0
		chain_decay_timer = 0.0
		chain_bonus_mult = 0.5
		bell_used = false
		hourglass_used_this_wave = false
		pending_wave_draw = 0
		boss_wager_resolved_wave = wave

		hand.clear()
		hand_lift.clear()
		hand_lift_velocity.clear()
		hand_anim.clear()
		for c in ab.get("hand", []):
			hand.append(str(c))
			hand_lift.append(0.0)
			hand_lift_velocity.append(0.0)
		draw_pile.clear()
		for c in ab.get("draw_pile", []):
			draw_pile.append(str(c))
		discard_pile.clear()
		for c in ab.get("discard_pile", []):
			discard_pile.append(str(c))
		_restore_grid_map(grid_units, ab.get("grid_units", []))
		_restore_grid_map(grid_traps, ab.get("grid_traps", []))
		vera_deck_meta = {
			"battle_id": VeraEncounterScript.BATTLE_ID,
			"instance_id": str(ab.get("instance_id", "vera_gate_resumed")),
			"active_deck": str(ab.get("active_deck", "A")),
			"has_owl_and_stag": bool(ab.get("has_owl_and_stag", false)),
			"echo_hit": bool(ab.get("echo_hit", false)),
			"proofread_used": bool(ab.get("proofread_used", false)),
			"opening_hand": (ab.get("opening_hand", []) as Array).duplicate(),
			"reserve": (ab.get("reserve", []) as Array).duplicate(),
			"replace_slot": int(ab.get("replace_slot", -1)),
		}
		if ab.has("rng_state"):
			var raw_rng: Variant = ab["rng_state"]
			if raw_rng is String:
				var rng_s := str(raw_rng).strip_edges()
				if rng_s.is_valid_int():
					rng.state = rng_s.to_int()
			elif raw_rng is int or raw_rng is float:
				rng.state = int(raw_rng)
		# 静态重建手牌，禁止补抽或重洗
		_snap_all_hand_deals_to_rest()
		hand_scroll = maxf(0.0, float(hand.size() - 1) * 0.5)
		hand_target_scroll = hand_scroll
		hand_focus_f = hand_scroll
		hand_focus_idx = clampi(roundi(hand_scroll), 0, maxi(0, hand.size() - 1))
		_refresh_wave_preview()
		_show_toast("继续第 %d 波 · 沿用上次出战牌组（%s）" % [wave, str(vera_deck_meta.get("active_deck", "A"))])
		queue_redraw()
		return true

	# 全新开战：深拷贝 4+12 牌表，仅洗后 12 张，绝不跑默认契约或赠送法器；入场快照固定当前成长属性
	var deck := VeraEncounterScript.build_verified_deck(adventure_store.data)
	var entry_st := VeraEncounterScript.entry_stats(adventure_store.data)
	_adventure_battle_stats = entry_st.duplicate(true)
	phase = Phase.PREP
	wave = 1
	hp = int(entry_st["max_hp"])
	hp_display = float(hp)
	mana = VeraEncounterScript.STARTING_MANA
	max_mana_per_wave = VeraEncounterScript.BASE_MANA_PER_WAVE
	calamity_level = 0
	tutorial_step = 3
	relics.clear()
	relic_choices.clear()
	card_choices.clear()
	grid_units.clear()
	grid_traps.clear()
	enemies.clear()
	spawn_queue.clear()
	lantern_state = LanternDefenseScript.make_empty_state()
	prep_reposition_left = 0
	prep_mulligan_left = 0
	wave_timer = 0.0
	chain_count = 0
	chain_decay_timer = 0.0
	chain_bonus_mult = 0.5
	bell_used = false
	hourglass_used_this_wave = false
	pending_wave_draw = 0
	boss_wager_resolved_wave = 1
	hand.clear()
	hand_lift.clear()
	hand_lift_velocity.clear()
	hand_anim.clear()
	_deal_batch_id += 1
	var opening: Array = deck["opening_hand"]
	for i in range(opening.size()):
		hand.append(str(opening[i]))
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_enqueue_hand_deal(i, _battle_button(BTN_DRAW).get_center(), float(i) * 0.085, 0.36, _deal_batch_id, i == opening.size() - 1)
	draw_pile.clear()
	for c in deck["reserve"]:
		draw_pile.append(str(c))
	_shuffle_strings(draw_pile)
	discard_pile.clear()
	hand_scroll = 0.0
	hand_target_scroll = 0.0
	hand_focus_f = 0.0
	hand_focus_idx = 0
	vera_deck_meta = {
		"battle_id": VeraEncounterScript.BATTLE_ID,
		"instance_id": "vg_%d" % Time.get_ticks_msec(),
		"active_deck": str(deck.get("deck_id", "A")),
		"has_owl_and_stag": bool(deck["has_owl_and_stag"]),
		"echo_hit": false,
		"proofread_used": false,
		"opening_hand": opening.duplicate(),
		"reserve": (deck["reserve"] as Array).duplicate(),
		"replace_slot": int(deck["replace_slot"]),
	}
	_refresh_wave_preview()
	if not _save_vera_active_battle_checkpoint():
		_vera_checkpoint_retry_state = {"action": "save_only"}
		_vera_end_modal = {
			"kind": "checkpoint_fail",
			"title": "开战快照保存失败",
			"body": str(adventure_store.last_error),
		}
		queue_redraw()
		return false
	_show_toast("旧约门廊 · 方案 %s · 请布阵守住两波妖潮" % str(deck.get("deck_id", "A")))
	queue_redraw()
	return true

func _serialize_vera_battle_checkpoint() -> Dictionary:
	var st_max_hp := _current_max_hp()
	var st_dmg_mult := _adventure_damage_mult()
	var st_level := clampi(int(_adventure_battle_stats.get("level", 1)), 1, AshBridgeScript.MAX_LEVEL)
	var st_box_rank := clampi(int(_adventure_battle_stats.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)
	var st_power := int(_adventure_battle_stats.get("power", roundi(500.0 * (float(st_max_hp) / 4000.0 + st_dmg_mult))))
	return {
		"battle_id": VeraEncounterScript.BATTLE_ID,
		"instance_id": str(vera_deck_meta.get("instance_id", "vg")),
		"active_deck": str(vera_deck_meta.get("active_deck", "A")),
		"wave": wave,
		"hp": hp,
		"mana": mana,
		"max_hp": st_max_hp,
		"damage_mult": st_dmg_mult,
		"level": st_level,
		"box_rank": st_box_rank,
		"power": st_power,
		"hand": hand.duplicate(),
		"draw_pile": draw_pile.duplicate(),
		"discard_pile": discard_pile.duplicate(),
		"grid_units": _save_grid_map(grid_units),
		"grid_traps": _save_grid_map(grid_traps),
		"opening_hand": (vera_deck_meta.get("opening_hand", []) as Array).duplicate(),
		"reserve": (vera_deck_meta.get("reserve", []) as Array).duplicate(),
		"replace_slot": int(vera_deck_meta.get("replace_slot", -1)),
		"has_owl_and_stag": bool(vera_deck_meta.get("has_owl_and_stag", false)),
		"echo_hit": bool(vera_deck_meta.get("echo_hit", false)),
		"proofread_used": bool(vera_deck_meta.get("proofread_used", false)),
		"rng_state": str(rng.state),
	}

func _save_vera_active_battle_checkpoint() -> bool:
	if adventure_store == null or not _is_vera_gate_battle():
		return false
	return bool(adventure_store.save_active_battle(_serialize_vera_battle_checkpoint()))

func _start_vera_gate_wave() -> void:
	if not _vera_end_modal.is_empty():
		return
	# 开波前冻结本波 PREP 快照（写入失败阻止开波并保留现场）
	if not _save_vera_active_battle_checkpoint():
		_vera_checkpoint_retry_state = {"action": "start_wave"}
		_vera_end_modal = {
			"kind": "checkpoint_fail",
			"title": "开波存档失败",
			"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试。",
		}
		queue_redraw()
		return
	codex_open = false
	tutorial_step = 3
	phase = Phase.BATTLE
	selected_hand_idx = -1
	ult_cutin_cd = 0.0
	wave_timer = 0.0
	spawn_queue = VeraEncounterScript.get_gate_wave_enemies(wave)
	var lane_bag: Array[int] = []
	for item: Dictionary in spawn_queue:
		var v_slot := int(item.get("volley_slot", 0))
		if v_slot == 0 or lane_bag.is_empty():
			lane_bag = [0, 1, 2, 3, 4]
			for li in range(lane_bag.size() - 1, 0, -1):
				var lj := rng.randi_range(0, li)
				var ltmp := lane_bag[li]
				lane_bag[li] = lane_bag[lj]
				lane_bag[lj] = ltmp
		item["col"] = lane_bag.pop_back()
	if vfx != null:
		vfx.add_banner("旧约门廊 · %d/2" % wave, VeraEncounterScript.wave_preview_text(wave), CardData.COL_UI_PRIMARY, 1.15)
	toast_timer = 0.0

func _check_vera_prophet_echo_hit(shooter_unit: Dictionary, hit_landed: bool) -> void:
	if bool(vera_deck_meta.get("echo_hit", false)):
		return
	var ok := VeraEncounterScript.is_valid_prophet_echo_hit(
		battle_context,
		phase == Phase.BATTLE,
		bool(vera_deck_meta.get("has_owl_and_stag", false)),
		shooter_unit,
		hit_landed
	)
	if ok:
		vera_deck_meta["echo_hit"] = true
		_show_toast("纸上的墨迹松动了")

func _finish_vera_gate_wave() -> void:
	if not _vera_end_modal.is_empty():
		return
	# 道心归零优先失败，同帧不能再判胜
	if hp <= 0:
		_vera_gate_defeat()
		return
	if wave < VeraEncounterScript.MAX_WAVES:
		# 先计算候选过波状态并写入检查点；失败立即回滚，绝不重复回灵或发牌
		var prev_wave := wave
		var prev_mana := mana
		var prev_chain_bonus := chain_bonus_mult
		var prev_chain := chain_count
		var prev_hourglass := hourglass_used_this_wave
		var prev_phase := phase
		var prev_hand := hand.duplicate()
		var prev_draw := draw_pile.duplicate()
		var prev_discard := discard_pile.duplicate()
		var prev_rng_state := int(rng.state)

		var bonus_mana := 0
		for key: Vector2i in grid_units.keys():
			bonus_mana += int(_unit_stats(grid_units[key]).get("mana_gen", 0))
		mana += VeraEncounterScript.BASE_MANA_PER_WAVE + bonus_mana
		chain_bonus_mult = 0.5
		chain_count = 0
		hourglass_used_this_wave = false
		wave += 1
		phase = Phase.PREP
		_draw_cards(2)
		_snap_all_hand_deals_to_rest()

		if not _save_vera_active_battle_checkpoint():
			# 回滚内存，阻止推进并允许重试一次
			wave = prev_wave
			mana = prev_mana
			chain_bonus_mult = prev_chain_bonus
			chain_count = prev_chain
			hourglass_used_this_wave = prev_hourglass
			phase = prev_phase
			hand.clear()
			for c in prev_hand:
				hand.append(c)
			hand_lift.clear()
			hand_lift_velocity.clear()
			hand_anim.clear()
			for _i in range(hand.size()):
				hand_lift.append(0.0)
				hand_lift_velocity.append(0.0)
			draw_pile.clear()
			for c in prev_draw:
				draw_pile.append(c)
			discard_pile.clear()
			for c in prev_discard:
				discard_pile.append(c)
			rng.state = prev_rng_state
			_snap_all_hand_deals_to_rest()
			_vera_checkpoint_retry_state = {"action": "finish_wave"}
			_vera_end_modal = {
				"kind": "checkpoint_fail",
				"title": "过波保存失败",
				"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试保存后继续第 2 波。",
			}
			queue_redraw()
			return

		selected_hand_idx = -1
		drag_hand_idx = -1
		is_dragging = false
		_refresh_wave_preview()
		if sfx != null:
			sfx.play_wave_clear()
		_show_toast("第 1 波守住！灵气 +%d · 最后一拨有三头黑墨猎犬" % (VeraEncounterScript.BASE_MANA_PER_WAVE + bonus_mana))
		return

	# 第 2 波胜利：先原子写盘，成功后才退回剧情页
	var got_echo := bool(vera_deck_meta.get("echo_hit", false))
	var vres: Dictionary = adventure_store.claim_gate_victory(got_echo)
	if not bool(vres.get("ok", false)):
		_vera_end_modal = {
			"kind": "write_fail",
			"title": "结算保存失败",
			"body": str(vres.get("error", "写入存档失败，请重试保存。")),
			"echo_hit": got_echo,
		}
		queue_redraw()
		return
	_vera_transient["last_win_first"] = bool(vres.get("first_win", false))
	if sfx != null:
		sfx.play_fusion() if got_echo else sfx.play_wave_clear()
	_exit_vera_gate_to_story(false)

func _vera_gate_defeat() -> void:
	if not _vera_end_modal.is_empty():
		return
	hp = 0
	var cleared_ok := true
	if adventure_store != null:
		cleared_ok = bool(adventure_store.clear_active_battle("prepare"))
	Engine.time_scale = 1.0
	shake_timer = 0.0
	drag_hand_idx = -1
	is_dragging = false
	if sfx != null:
		sfx.play_defeat()
	if not cleared_ok:
		_vera_end_modal = {
			"kind": "defeat_save_fail",
			"title": "门廊失守（清档失败）",
			"body": "道心归零，且清除本次快照失败：\n%s\n请重试保存或稍后再试。" % str(adventure_store.last_error),
		}
	else:
		_vera_end_modal = {
			"kind": "defeat",
			"title": "旧约门廊失守",
			"body": "道心归零，本次尝试未获得首胜奖励。\n已获得的卡牌与调查记录均已保留。",
		}
	queue_redraw()

func _exit_vera_gate_to_story(return_to_chronicle: bool) -> void:
	_clear_transient_battle_fx()
	battle_context = "classic"
	_adventure_battle_stats.clear()
	suppress_run_save = false
	_restore_classic_memory_state(_classic_run_backup)
	_classic_run_backup.clear()
	_refresh_run_save_state()
	if return_to_chronicle:
		if vera_view != null:
			vera_view.visible = false
		_enter_chronicle(true)
	else:
		phase = Phase.VERA_STORY
		if vera_view != null:
			vera_view.visible = true
			_layout_adventure(vera_view)
			_refresh_vera_view(false)
	queue_redraw()

# ── M6「灰烬桥」独立快照双波遭遇战（复用同一战斗循环，绝不污染门廊 active_battle）──
func _start_ash_bridge_encounter(resume_saved: bool) -> bool:
	if adventure_store == null:
		return false
	var saved_bb: Variant = adventure_store.data.get("bridge_battle", null)
	if resume_saved and not AshBridgeScript.validate_active_battle(saved_bb):
		_show_toast("灰烬桥快照缺失或损坏，无法继续（原档保留）")
		return false
	if not resume_saved:
		if not AshBridgeScript.is_solved(adventure_store.data):
			_show_toast("请先解开灰烬桥谜题再出战")
			if sfx != null:
				sfx.play_deny()
			return false
		var precheck := AshBridgeScript.build_verified_deck(adventure_store.data)
		if not bool(precheck.get("valid", false)):
			var errs: Array = precheck.get("errors", [])
			_show_toast("当前牌组不合法，无法出战：" + (str(errs[0]) if not errs.is_empty() else "请先编辑。"))
			if sfx != null:
				sfx.play_deny()
			return false

	if not _is_adventure_battle():
		_classic_run_backup = _capture_classic_memory_state()
	battle_context = AshBridgeScript.BATTLE_ID
	suppress_run_save = true
	_clear_transient_battle_fx()
	if vera_view != null:
		vera_view.visible = false
	if ash_bridge_view != null:
		ash_bridge_view.visible = false
	if adventure_deck_editor != null:
		adventure_deck_editor.visible = false

	if resume_saved and AshBridgeScript.validate_active_battle(saved_bb):
		var ab: Dictionary = saved_bb
		var snap_max_hp := maxi(AshBridgeScript.BASE_MAX_HP, int(ab.get("max_hp", AshBridgeScript.BASE_MAX_HP)))
		var snap_dmg_mult := maxf(0.1, float(ab.get("damage_mult", 1.0)))
		var snap_level := clampi(int(ab.get("level", 1)), 1, AshBridgeScript.MAX_LEVEL)
		var snap_box_rank := clampi(int(ab.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)
		var snap_power := int(ab.get("power", roundi(500.0 * (float(snap_max_hp) / 4000.0 + snap_dmg_mult))))
		_adventure_battle_stats = {
			"level": snap_level,
			"max_hp": snap_max_hp,
			"damage_mult": snap_dmg_mult,
			"power": snap_power,
			"box_rank": snap_box_rank,
		}
		phase = Phase.PREP
		wave = clampi(int(ab.get("wave", 1)), 1, AshBridgeScript.MAX_WAVES)
		hp = clampi(int(ab.get("hp", snap_max_hp)), 1, snap_max_hp)
		hp_display = float(hp)
		mana = maxi(0, int(ab.get("mana", AshBridgeScript.STARTING_MANA)))
		max_mana_per_wave = AshBridgeScript.BASE_MANA_PER_WAVE
		calamity_level = 0
		tutorial_step = 3
		relics.clear()
		relic_choices.clear()
		card_choices.clear()
		enemies.clear()
		spawn_queue.clear()
		lantern_state = LanternDefenseScript.normalize_loaded_state(_load_value(ab.get("lantern_state", {})))
		prep_reposition_left = 0
		prep_mulligan_left = 0
		wave_timer = 0.0
		chain_count = 0
		chain_decay_timer = 0.0
		chain_bonus_mult = 0.5
		bell_used = false
		hourglass_used_this_wave = false
		pending_wave_draw = 0
		boss_wager_resolved_wave = wave

		hand.clear()
		hand_lift.clear()
		hand_lift_velocity.clear()
		hand_anim.clear()
		for c in ab.get("hand", []):
			hand.append(str(c))
			hand_lift.append(0.0)
			hand_lift_velocity.append(0.0)
		draw_pile.clear()
		for c in ab.get("draw_pile", []):
			draw_pile.append(str(c))
		discard_pile.clear()
		for c in ab.get("discard_pile", []):
			discard_pile.append(str(c))
		_restore_grid_map(grid_units, ab.get("grid_units", []))
		_restore_grid_map(grid_traps, ab.get("grid_traps", []))
		bridge_deck_meta = {
			"battle_id": AshBridgeScript.BATTLE_ID,
			"instance_id": str(ab.get("instance_id", "ab_resumed")),
			"active_deck": str(ab.get("active_deck", "A")),
			"opening_hand": (ab.get("opening_hand", []) as Array).duplicate(),
			"reserve": (ab.get("reserve", []) as Array).duplicate(),
		}
		if ab.has("rng_state"):
			var raw_rng: Variant = ab["rng_state"]
			if raw_rng is String:
				var rng_s := str(raw_rng).strip_edges()
				if rng_s.is_valid_int():
					rng.state = rng_s.to_int()
			elif raw_rng is int or raw_rng is float:
				rng.state = int(raw_rng)
		_snap_all_hand_deals_to_rest()
		hand_scroll = maxf(0.0, float(hand.size() - 1) * 0.5)
		hand_target_scroll = hand_scroll
		hand_focus_f = hand_scroll
		hand_focus_idx = clampi(roundi(hand_scroll), 0, maxi(0, hand.size() - 1))
		_refresh_wave_preview()
		_show_toast("灰烬桥 · 继续第 %d 波 · 沿用方案 %s" % [wave, str(bridge_deck_meta.get("active_deck", "A"))])
		queue_redraw()
		return true

	# 全新桥战：原样使用当前 A/B 牌组 4+12，固定入场成长属性快照
	var deck := AshBridgeScript.build_verified_deck(adventure_store.data)
	var entry_st := AshBridgeScript.stats(adventure_store.data)
	_adventure_battle_stats = entry_st.duplicate(true)
	phase = Phase.PREP
	wave = 1
	hp = int(entry_st["max_hp"])
	hp_display = float(hp)
	mana = AshBridgeScript.STARTING_MANA
	max_mana_per_wave = AshBridgeScript.BASE_MANA_PER_WAVE
	calamity_level = 0
	tutorial_step = 3
	relics.clear()
	relic_choices.clear()
	card_choices.clear()
	grid_units.clear()
	grid_traps.clear()
	enemies.clear()
	spawn_queue.clear()
	lantern_state = LanternDefenseScript.make_empty_state()
	prep_reposition_left = 0
	prep_mulligan_left = 0
	wave_timer = 0.0
	chain_count = 0
	chain_decay_timer = 0.0
	chain_bonus_mult = 0.5
	bell_used = false
	hourglass_used_this_wave = false
	pending_wave_draw = 0
	boss_wager_resolved_wave = 1
	hand.clear()
	hand_lift.clear()
	hand_lift_velocity.clear()
	hand_anim.clear()
	_deal_batch_id += 1
	var opening: Array = deck["opening_hand"]
	for i in range(opening.size()):
		hand.append(str(opening[i]))
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_enqueue_hand_deal(i, _battle_button(BTN_DRAW).get_center(), float(i) * 0.085, 0.36, _deal_batch_id, i == opening.size() - 1)
	draw_pile.clear()
	for c in deck["reserve"]:
		draw_pile.append(str(c))
	_shuffle_strings(draw_pile)
	discard_pile.clear()
	hand_scroll = 0.0
	hand_target_scroll = 0.0
	hand_focus_f = 0.0
	hand_focus_idx = 0
	bridge_deck_meta = {
		"battle_id": AshBridgeScript.BATTLE_ID,
		"instance_id": "ab_%d" % Time.get_ticks_msec(),
		"active_deck": str(deck.get("deck_id", "A")),
		"opening_hand": opening.duplicate(),
		"reserve": (deck["reserve"] as Array).duplicate(),
	}
	_refresh_wave_preview()
	if not _save_ash_bridge_checkpoint():
		_vera_checkpoint_retry_state = {"action": "bridge_save_only"}
		_vera_end_modal = {
			"kind": "checkpoint_fail",
			"context": AshBridgeScript.BATTLE_ID,
			"title": "开战快照保存失败",
			"body": str(adventure_store.last_error),
		}
		queue_redraw()
		return false
	_show_toast("灰烬桥 · 方案 %s · 战力 %d · 守住两波来敌" % [str(deck.get("deck_id", "A")), int(entry_st["power"])])
	queue_redraw()
	return true

func _serialize_ash_bridge_checkpoint() -> Dictionary:
	var st_max_hp := _current_max_hp()
	var st_dmg_mult := _adventure_damage_mult()
	var st_level := clampi(int(_adventure_battle_stats.get("level", 1)), 1, AshBridgeScript.MAX_LEVEL)
	var st_box_rank := clampi(int(_adventure_battle_stats.get("box_rank", 0)), 0, AshBridgeScript.MAX_BOX_RANK)
	var st_power := int(_adventure_battle_stats.get("power", roundi(500.0 * (float(st_max_hp) / 4000.0 + st_dmg_mult))))
	return {
		"battle_id": AshBridgeScript.BATTLE_ID,
		"instance_id": str(bridge_deck_meta.get("instance_id", "ab")),
		"active_deck": str(bridge_deck_meta.get("active_deck", "A")),
		"wave": wave,
		"hp": hp,
		"mana": mana,
		"max_hp": st_max_hp,
		"damage_mult": st_dmg_mult,
		"level": st_level,
		"box_rank": st_box_rank,
		"power": st_power,
		"hand": hand.duplicate(),
		"draw_pile": draw_pile.duplicate(),
		"discard_pile": discard_pile.duplicate(),
		"grid_units": _save_grid_map(grid_units),
		"grid_traps": _save_grid_map(grid_traps),
		"opening_hand": (bridge_deck_meta.get("opening_hand", []) as Array).duplicate(),
		"reserve": (bridge_deck_meta.get("reserve", []) as Array).duplicate(),
		"lantern_state": _save_value(lantern_state),
		"rng_state": str(rng.state),
	}

func _save_ash_bridge_checkpoint() -> bool:
	if adventure_store == null or not _is_ash_bridge_battle():
		return false
	return bool(adventure_store.save_bridge_battle(_serialize_ash_bridge_checkpoint()))

func _start_ash_bridge_wave() -> void:
	if not _vera_end_modal.is_empty():
		return
	if not _save_ash_bridge_checkpoint():
		_vera_checkpoint_retry_state = {"action": "bridge_start_wave"}
		_vera_end_modal = {
			"kind": "checkpoint_fail",
			"context": AshBridgeScript.BATTLE_ID,
			"title": "开波存档失败",
			"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试。",
		}
		queue_redraw()
		return
	codex_open = false
	tutorial_step = 3
	phase = Phase.BATTLE
	selected_hand_idx = -1
	ult_cutin_cd = 0.0
	wave_timer = 0.0
	# 灰烬桥按真实入口 road_prog 刷怪，不使用默认洗牌；第 2 波后 4 只桥拱猎犬标为雾门窃灯猎犬
	spawn_queue = AshBridgeScript.get_bridge_wave_enemies(wave)
	LanternDefenseScript.apply_ash_bridge_wave_raiders(spawn_queue, wave)
	lantern_state = LanternDefenseScript.make_wave_state("ash_bridge", wave, wave < AshBridgeScript.MAX_WAVES)
	if vfx != null:
		vfx.add_banner("灰烬桥 · %d/2" % wave, AshBridgeScript.wave_banner_subtitle(wave), CardData.COL_GOLD_FX, 1.15)
	toast_timer = 0.0

func _finish_ash_bridge_wave() -> void:
	if not _vera_end_modal.is_empty():
		return
	if hp <= 0:
		_ash_bridge_defeat()
		return
	if wave < AshBridgeScript.MAX_WAVES:
		var prev_wave := wave
		var prev_mana := mana
		var prev_chain_bonus := chain_bonus_mult
		var prev_chain := chain_count
		var prev_hourglass := hourglass_used_this_wave
		var prev_phase := phase
		var prev_hand := hand.duplicate()
		var prev_draw := draw_pile.duplicate()
		var prev_discard := discard_pile.duplicate()
		var prev_rng_state := int(rng.state)

		var bonus_mana := 0
		for key: Vector2i in grid_units.keys():
			bonus_mana += int(_unit_stats(grid_units[key]).get("mana_gen", 0))
		mana += AshBridgeScript.BASE_MANA_PER_WAVE + bonus_mana
		chain_bonus_mult = 0.5
		chain_count = 0
		hourglass_used_this_wave = false
		wave += 1
		phase = Phase.PREP
		_draw_cards(2)
		_snap_all_hand_deals_to_rest()

		if not _save_ash_bridge_checkpoint():
			wave = prev_wave
			mana = prev_mana
			chain_bonus_mult = prev_chain_bonus
			chain_count = prev_chain
			hourglass_used_this_wave = prev_hourglass
			phase = prev_phase
			hand.clear()
			for c in prev_hand:
				hand.append(c)
			hand_lift.clear()
			hand_lift_velocity.clear()
			hand_anim.clear()
			for _i in range(hand.size()):
				hand_lift.append(0.0)
				hand_lift_velocity.append(0.0)
			draw_pile.clear()
			for c in prev_draw:
				draw_pile.append(c)
			discard_pile.clear()
			for c in prev_discard:
				discard_pile.append(c)
			rng.state = prev_rng_state
			_snap_all_hand_deals_to_rest()
			_vera_checkpoint_retry_state = {"action": "bridge_finish_wave"}
			_vera_end_modal = {
				"kind": "checkpoint_fail",
				"context": AshBridgeScript.BATTLE_ID,
				"title": "过波保存失败",
				"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，请重试保存后继续第 2 波。",
			}
			queue_redraw()
			return

		selected_hand_idx = -1
		drag_hand_idx = -1
		is_dragging = false
		_refresh_wave_preview()
		if sfx != null:
			sfx.play_wave_clear()
		_show_toast("第 1 波守住！灵气 +%d · 桥拱中央前后各 4 猎犬，建议提前放陷阱" % (AshBridgeScript.BASE_MANA_PER_WAVE + bonus_mana))
		return

	# 第 2 波胜利：只结算灰烬桥，严禁发放门廊剧情或追射奖励
	var bres: Dictionary = adventure_store.claim_bridge_victory()
	if not bool(bres.get("ok", false)):
		_vera_end_modal = {
			"kind": "write_fail",
			"context": AshBridgeScript.BATTLE_ID,
			"title": "灰烬桥结算失败",
			"body": str(bres.get("error", "写入存档失败，请重试保存。")),
		}
		queue_redraw()
		return
	var is_first_win := bool(bres.get("first_win", false))
	if sfx != null:
		sfx.play_fusion() if is_first_win else sfx.play_wave_clear()
	_exit_ash_bridge_to_view("victory" if is_first_win else "replay")

func _ash_bridge_defeat() -> void:
	if not _vera_end_modal.is_empty():
		return
	hp = 0
	var cleared_ok := true
	if adventure_store != null:
		cleared_ok = bool(adventure_store.clear_bridge_battle())
	Engine.time_scale = 1.0
	shake_timer = 0.0
	drag_hand_idx = -1
	is_dragging = false
	if sfx != null:
		sfx.play_defeat()
	if not cleared_ok:
		_vera_end_modal = {
			"kind": "defeat_save_fail",
			"context": AshBridgeScript.BATTLE_ID,
			"title": "灰烬桥失守（清档失败）",
			"body": "道心归零，且清除桥战快照失败：\n%s\n请重试保存或稍后再试。" % str(adventure_store.last_error),
		}
	else:
		_vera_end_modal = {
			"kind": "defeat",
			"context": AshBridgeScript.BATTLE_ID,
			"title": "灰烬桥失守",
			"body": "道心归零，本次守桥未获得首胜奖励。\n已获得的卡牌、经验与线索均已保留。",
		}
	queue_redraw()

func _exit_ash_bridge_to_view(target_page: String = "prepare") -> void:
	_clear_transient_battle_fx()
	battle_context = "classic"
	_adventure_battle_stats.clear()
	suppress_run_save = false
	_restore_classic_memory_state(_classic_run_backup)
	_classic_run_backup.clear()
	_refresh_run_save_state()
	_enter_ash_bridge(target_page)

func _exit_ash_bridge_to_chronicle() -> void:
	_clear_transient_battle_fx()
	battle_context = "classic"
	_adventure_battle_stats.clear()
	suppress_run_save = false
	_restore_classic_memory_state(_classic_run_backup)
	_classic_run_backup.clear()
	_refresh_run_save_state()
	if ash_bridge_view != null:
		ash_bridge_view.visible = false
	_enter_chronicle(true)
	queue_redraw()

func _vera_proofread_btn_visible() -> bool:
	if adventure_store == null or not _is_vera_gate_battle():
		return false
	return VeraEncounterScript.is_proofread_equipped(adventure_store.data, bool(vera_deck_meta.get("has_owl_and_stag", false)))

func _vera_proofread_status() -> Dictionary:
	if adventure_store == null:
		return {"ok": false, "reason": "不可用"}
	return VeraEncounterScript.can_use_proofread(
		adventure_store.data,
		bool(vera_deck_meta.get("has_owl_and_stag", false)),
		bool(vera_deck_meta.get("proofread_used", false)),
		draw_pile.size()
	)

func _open_vera_proofread_modal() -> void:
	if vera_view == null:
		return
	var st := _vera_proofread_status()
	if not bool(st.get("ok", false)):
		_trigger_reject_feedback(_battle_tool_rect(BTN_VERA_PROOFREAD).get_center(), 74.0, str(st.get("reason", "不可用")))
		return
	var top_two := VeraEncounterScript.peek_top_two(draw_pile)
	vera_view.open_proofread_modal(top_two)
	if sfx != null:
		sfx.play_ui_click()
	queue_redraw()

func _apply_vera_proofread_with_save(swapped: bool) -> bool:
	var candidate_pile: Array = draw_pile.duplicate()
	if not VeraEncounterScript.apply_proofread(candidate_pile, swapped):
		return false
	var payload := _serialize_vera_battle_checkpoint()
	payload["draw_pile"] = candidate_pile.duplicate()
	payload["proofread_used"] = true
	if not adventure_store.save_active_battle(payload):
		_vera_checkpoint_retry_state = {"action": "proofread", "swapped": swapped}
		_vera_end_modal = {
			"kind": "checkpoint_fail",
			"title": "校勘保存失败",
			"body": str(adventure_store.last_error) if adventure_store != null else "无法写入存档，抽牌顺序与次数未变更，请重试。",
		}
		queue_redraw()
		return false
	draw_pile.clear()
	for c in candidate_pile:
		draw_pile.append(str(c))
	vera_deck_meta["proofread_used"] = true
	_show_toast("校勘已生效 · 已交换顶两张抽牌顺序" if swapped else "校勘已生效 · 保持原抽牌顺序")
	if sfx != null:
		sfx.play_page_turn(1 if swapped else -1)
	return true

func _handle_vera_gate_modal_click(pos: Vector2) -> void:
	if vera_view != null and vera_view.is_proofread_modal_open():
		var act: String = vera_view.handle_proofread_click(pos)
		if act == "cancel":
			vera_view.close_proofread_modal()
			if sfx != null:
				sfx.play_ui_click()
		elif act == "keep" or act == "swap":
			var swapped: bool = (act == "swap")
			vera_view.close_proofread_modal()
			_apply_vera_proofread_with_save(swapped)
		queue_redraw()
		return
	for h in _vera_fail_hit_cache:
		if (h["rect"] as Rect2).has_point(pos):
			var id := str(h["id"])
			var modal_is_bridge := (str(_vera_end_modal.get("context", "")) == AshBridgeScript.BATTLE_ID or _is_ash_bridge_battle())
			match id:
				"retry_gate":
					_vera_end_modal.clear()
					if modal_is_bridge:
						_start_ash_bridge_encounter(false)
					else:
						_start_vera_gate_encounter(false)
				"redeck":
					_vera_end_modal.clear()
					if modal_is_bridge:
						_exit_ash_bridge_to_view("prepare")
					else:
						if adventure_store != null:
							var c: Dictionary = adventure_store.snapshot()
							c["vera"]["node"] = "prepare"
							adventure_store.commit(c)
						_exit_vera_gate_to_story(false)
				"back_chronicle":
					_vera_end_modal.clear()
					if modal_is_bridge:
						_exit_ash_bridge_to_chronicle()
					else:
						_exit_vera_gate_to_story(true)
				"retry_win_save":
					var echo_h := bool(_vera_end_modal.get("echo_hit", false))
					_vera_end_modal.clear()
					if modal_is_bridge:
						_finish_ash_bridge_wave()
					else:
						vera_deck_meta["echo_hit"] = echo_h
						_finish_vera_gate_wave()
				"retry_defeat_clear":
					_vera_end_modal.clear()
					if modal_is_bridge:
						_ash_bridge_defeat()
					else:
						_vera_gate_defeat()
				"retry_checkpoint":
					var retry_info := _vera_checkpoint_retry_state.duplicate(true)
					_vera_checkpoint_retry_state.clear()
					_vera_end_modal.clear()
					var r_act := str(retry_info.get("action", "save_only"))
					if r_act == "bridge_start_wave":
						_start_ash_bridge_wave()
					elif r_act == "bridge_finish_wave":
						_finish_ash_bridge_wave()
					elif r_act == "bridge_exit_to_chronicle":
						if _save_ash_bridge_checkpoint():
							_exit_ash_bridge_to_chronicle()
						else:
							_vera_checkpoint_retry_state = {"action": "bridge_exit_to_chronicle"}
							_vera_end_modal = {
								"kind": "checkpoint_fail",
								"context": AshBridgeScript.BATTLE_ID,
								"title": "进度保存失败",
								"body": str(adventure_store.last_error),
							}
					elif r_act == "bridge_save_only":
						if not _save_ash_bridge_checkpoint():
							_vera_checkpoint_retry_state = {"action": "bridge_save_only"}
							_vera_end_modal = {
								"kind": "checkpoint_fail",
								"context": AshBridgeScript.BATTLE_ID,
								"title": "开战快照保存失败",
								"body": str(adventure_store.last_error),
							}
						else:
							_show_toast("快照已保存")
					elif r_act == "start_wave":
						_start_vera_gate_wave()
					elif r_act == "finish_wave":
						_finish_vera_gate_wave()
					elif r_act == "proofread":
						_apply_vera_proofread_with_save(bool(retry_info.get("swapped", false)))
					elif r_act == "exit_to_chronicle":
						if _save_vera_active_battle_checkpoint():
							_exit_vera_gate_to_story(true)
						else:
							_vera_checkpoint_retry_state = {"action": "exit_to_chronicle"}
							_vera_end_modal = {
								"kind": "checkpoint_fail",
								"title": "进度保存失败",
								"body": str(adventure_store.last_error),
							}
					else:
						if not _save_vera_active_battle_checkpoint():
							_vera_checkpoint_retry_state = {"action": "save_only"}
							_vera_end_modal = {
								"kind": "checkpoint_fail",
								"title": "开战快照保存失败",
								"body": str(adventure_store.last_error),
							}
						else:
							_show_toast("快照已保存")
			queue_redraw()
			return

func _draw_vera_gate_end_modal() -> void:
	_vera_fail_hit_cache.clear()
	draw_rect(Rect2(-120, -120, VIEW_W + 240, VIEW_H + 240), Color(0.02, 0.02, 0.03, 0.80), true)
	var mr := Rect2(76.0, 380.0, VIEW_W - 152.0, 480.0)
	draw_rect(mr, Color(0.10, 0.08, 0.08, 0.98), true)
	draw_rect(mr, CardData.COL_GOLD_FX, false, 2.0)
	TarotRenderer.draw_text_heavy_fit(self, TarotRenderer.font_display_black(), Vector2(VIEW_W * 0.5, mr.position.y + 68.0), str(_vera_end_modal.get("title", "提示")), mr.size.x - 64.0, 36, CardData.COL_GOLD_BRIGHT, 24, 1.0)
	var body_lines := TarotRenderer.wrap_cn_text(font, str(_vera_end_modal.get("body", "")), 22, mr.size.x - 76.0)
	var by := mr.position.y + 132.0
	for bl in body_lines:
		TarotRenderer.draw_text_fit(self, font, Vector2(VIEW_W * 0.5, by), bl, mr.size.x - 76.0, 22, CardData.COL_IVORY_LIGHT, 16, 0.0)
		by += 32.0
	var kind := str(_vera_end_modal.get("kind", "defeat"))
	var modal_is_bridge := (str(_vera_end_modal.get("context", "")) == AshBridgeScript.BATTLE_ID or _is_ash_bridge_battle())
	var retry_label := "重试灰烬桥" if modal_is_bridge else "重试旧约门廊"
	var back_label := "离开" if modal_is_bridge else "返回残章"
	if kind == "write_fail":
		var b1 := Rect2(mr.position.x + 56.0, mr.end.y - 168.0, mr.size.x - 112.0, 66.0)
		var b2 := Rect2(mr.position.x + 56.0, mr.end.y - 88.0, mr.size.x - 112.0, 56.0)
		TarotRenderer.draw_ornate_button(self, b1, font, "重试保存结算", 22, "crimson", true)
		TarotRenderer.draw_ornate_button(self, b2, font, "暂回残章", 20, "slate", true)
		_vera_fail_hit_cache.append({"id": "retry_win_save", "rect": b1})
		_vera_fail_hit_cache.append({"id": "back_chronicle", "rect": b2})
	elif kind == "checkpoint_fail":
		var bc1 := Rect2(mr.position.x + 56.0, mr.end.y - 168.0, mr.size.x - 112.0, 66.0)
		var bc2 := Rect2(mr.position.x + 56.0, mr.end.y - 88.0, mr.size.x - 112.0, 56.0)
		TarotRenderer.draw_ornate_button(self, bc1, font, "重试保存", 22, "crimson", true)
		TarotRenderer.draw_ornate_button(self, bc2, font, "暂回残章", 20, "slate", true)
		_vera_fail_hit_cache.append({"id": "retry_checkpoint", "rect": bc1})
		_vera_fail_hit_cache.append({"id": "back_chronicle", "rect": bc2})
	elif kind == "defeat_save_fail":
		var bd1 := Rect2(mr.position.x + 56.0, mr.end.y - 168.0, mr.size.x - 112.0, 66.0)
		var bd2 := Rect2(mr.position.x + 56.0, mr.end.y - 88.0, mr.size.x - 112.0, 56.0)
		TarotRenderer.draw_ornate_button(self, bd1, font, "重试清除快照", 22, "crimson", true)
		TarotRenderer.draw_ornate_button(self, bd2, font, back_label, 20, "slate", true)
		_vera_fail_hit_cache.append({"id": "retry_defeat_clear", "rect": bd1})
		_vera_fail_hit_cache.append({"id": "back_chronicle", "rect": bd2})
	else:
		var b_retry := Rect2(mr.position.x + 56.0, mr.end.y - 216.0, mr.size.x - 112.0, 60.0)
		var b_redeck := Rect2(mr.position.x + 56.0, mr.end.y - 144.0, mr.size.x - 112.0, 56.0)
		var b_back := Rect2(mr.position.x + 56.0, mr.end.y - 76.0, mr.size.x - 112.0, 52.0)
		TarotRenderer.draw_ornate_button(self, b_retry, font, retry_label, 22, "crimson", true)
		TarotRenderer.draw_ornate_button(self, b_redeck, font, "重新配牌", 20, "gold", true)
		TarotRenderer.draw_ornate_button(self, b_back, font, back_label, 19, "slate", true)
		_vera_fail_hit_cache.append({"id": "retry_gate", "rect": b_retry})
		_vera_fail_hit_cache.append({"id": "redeck", "rect": b_redeck})
		_vera_fail_hit_cache.append({"id": "back_chronicle", "rect": b_back})
