extends Node2D

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")
const GrimoireFxScript = preload("res://scripts/ui/grimoire_fx.gd")
const RaceModeScript = preload("res://scripts/race_mode.gd")
const GlowLayerScript = preload("res://scripts/ui/glow_layer.gd")
const VfxShaderLayerScript = preload("res://scripts/ui/vfx_shader_layer.gd")
const SaveManagerScript = preload("res://scripts/core/save_manager.gd")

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
const BTN_CODEX := Rect2(604.0, 166.0, 44.0, 44.0)
const BTN_RESET := Rect2(24.0, 166.0, 44.0, 44.0)
const BTN_MUTE := Rect2(656.0, 166.0, 44.0, 44.0)
const BOSS_BAR := Rect2(138.0, 162.0, 444.0, 34.0)
const BTN_INSPECT_STAR := Rect2(486.0, 210.0, 194.0, 54.0)

# 底部哥特锻铁操作栏（hud_battle_bottom_bar.png，贴底 y = 1149..1280）
const BTN_DRAW := Rect2(14.0, 1166.0, 222.0, 96.0)
const BTN_WAVE := Rect2(242.0, 1164.0, 236.0, 98.0)
const BTN_SPEED := Rect2(484.0, 1166.0, 222.0, 96.0)

const BTN_TITLE_START := Rect2(148.0, 1008.0, 424.0, 96.0)
const BTN_TITLE_CONTINUE := Rect2(48.0, 1176.0, 148.0, 44.0)
const BTN_TITLE_MUTE := Rect2(612.0, 62.0, 64.0, 58.0)
const BTN_HUB_TABLE := Rect2(166.0, 992.0, 388.0, 108.0)
const BTN_HUB_NEW := Rect2(234.0, 1112.0, 252.0, 40.0)
const BTN_HUB_CHAPTER_SCROLL := Rect2(0.0, 1044.0, 120.0, 54.0)
const BTN_HUB_STAGE_SWAP := Rect2(600.0, 1044.0, 120.0, 54.0)
const BTN_HUB_VAULT_GIFT := Rect2(110.0, 454.0, 500.0, 74.0)
const BTN_HUB_VAULT_CLOSE := Rect2(220.0, 944.0, 280.0, 56.0)
const BTN_HUB_BACK := Rect2(20.0, 16.0, 210.0, 84.0)
const BTN_HUB_TOP_MENU := Rect2(630.0, 20.0, 42.0, 42.0)
const BTN_HUB_TOP_MUTE := Rect2(674.0, 20.0, 38.0, 42.0)
const BTN_MENU_CLOSE := Rect2(208.0, 748.0, 304.0, 72.0)
const BTN_MENU_MUTE := Rect2(148.0, 412.0, 134.0, 60.0)
const BTN_MENU_HAPTIC := Rect2(293.0, 412.0, 134.0, 60.0)
const BTN_MENU_SPEED := Rect2(438.0, 412.0, 134.0, 60.0)
const BTN_MENU_SAVE_HOME := Rect2(148.0, 522.0, 424.0, 60.0)
const BTN_MENU_RESTART := Rect2(148.0, 612.0, 424.0, 60.0)
const MENU_RECT := Rect2(54.0, 192.0, 612.0, 806.0)
const BTN_CHRONICLE_BACK := Rect2(40.0, 56.0, 60.0, 56.0)
const BTN_CHRONICLE_REPLAY := Rect2(492.0, 60.0, 178.0, 50.0)
const BTN_PROLOGUE_SKIP := Rect2(560.0, 70.0, 122.0, 50.0)
const BTN_ARCHIVE_BACK := Rect2(16.0, 36.0, 58.0, 58.0)
const BTN_ARCHIVE_GEAR := Rect2(654.0, 40.0, 50.0, 44.0)
const BTN_ARCHIVE_PREV := Rect2(226.0, 1094.0, 64.0, 48.0)
const BTN_ARCHIVE_NEXT := Rect2(430.0, 1094.0, 64.0, 48.0)
const ARCHIVE_PER_PAGE := 9
const BTN_CARD_SKIP := Rect2(142.0, 1018.0, 436.0, 104.0)
const BTN_TUT_SKIP := Rect2(548.0, 132.0, 126.0, 40.0)
const CODEX_RECT := Rect2(28.0, 166.0, 664.0, 884.0)
const ARCHIVE_BOOK_RECT := Rect2(40.0, 214.0, 640.0, 874.0)
const CHRONICLE_BOOK_RECT := Rect2(46.0, 204.0, 628.0, 820.0)
const END_PANEL_RECT := Rect2(56.0, 146.0, 608.0, 912.0)
const BTN_END_RETRY := Rect2(374.0, 1114.0, 278.0, 76.0)
const BTN_END_CALAMITY := Rect2(244.0, 108.0, 232.0, 28.0)
const BTN_END_HUB_WIN := Rect2(54.0, 1106.0, 276.0, 92.0)
const BTN_END_HUB_LOSE := Rect2(54.0, 1106.0, 276.0, 92.0)
const BTN_WAGER_CONFIRM := Rect2(166.0, 1054.0, 388.0, 92.0)
const BTN_INSPECT_RECALL := Rect2(214.0, 1074.0, 292.0, 48.0)
const BTN_WORKSHOP_REROLL := Rect2(480.0, 676.0, 184.0, 86.0)
const BTN_WORKSHOP_PURGE := Rect2(114.0, 990.0, 492.0, 68.0)
const BTN_WORKSHOP_UPGRADE := Rect2(96.0, 868.0, 528.0, 92.0)
const BTN_WORKSHOP_HEAL := Rect2(56.0, 676.0, 184.0, 86.0)
const BTN_WORKSHOP_LEAVE := Rect2(174.0, 1082.0, 372.0, 74.0)
const BTN_WORKSHOP_BACK := Rect2(32.0, 56.0, 58.0, 52.0)
const GAME_FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"
const RUN_SAVE_PATH := "user://run_save.json"
const RUN_SAVE_VERSION := 1
const META_SAVE_PATH := "user://meta_save.json"
const META_SAVE_VERSION := 1

# Keep the original phase numbers stable for run_save.json. New shell screens
# are appended so an older checkpoint still resumes the same playable phase.
enum Phase { TITLE, PROLOGUE, PACT_PICK, ARCHIVE, CHAPTER_CARD, EVENT_NODE, WORKSHOP, PREP, BOSS_WAGER, BATTLE, CARD_PICK, RELIC_PICK, TRUE_ENDING, VICTORY, DEFEAT, WORLD_HUB, CHRONICLE, RACE_MODE }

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
var chronicle_page: int = 0

# 阶段二 & 三：星屑、三幕章节转场、庄家奇遇、星屑工坊、真结局与蚀日灾厄
var stardust: int = 40
var calamity_level: int = 0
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
var safe_area_insets := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var top_safe_lift: float = 0.0
var bottom_safe_lift: float = 0.0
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
# 交互钩子：一指连划引爆外环暗牌 + 完美封蜡 0.6s 黄金窗印章
var swipe_detonate_active: bool = false
var swipe_detonate_trail: Array[Dictionary] = []
var perfect_seal_stamps: Array[Dictionary] = []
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
var _atmosphere_rect: ColorRect = null
var _atmosphere_mat: ShaderMaterial = null
var _glow_layer: Node2D = null
var _vfx_shader_layer: VfxShaderLayerScript
var _combat_art: Node2D
var _combat_ink: Node2D
var _glow_active_last: bool = false
const HUB_SHOWCASE_IDS: Array[String] = ["obsidian_seraph", "prophet", "storm_eagle", "wolf", "owl", "plague_hydra"]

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
	# With stretch/aspect=keep the black bars can absorb some or all of a notch.
	safe_area_insets = Rect2(0.0, 0.0, VIEW_W, VIEW_H)
	top_safe_lift = 0.0
	bottom_safe_lift = 0.0
	if not OS.has_feature("mobile"):
		return
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var screen := DisplayServer.screen_get_size()
	if screen.x <= 0 or screen.y <= 0:
		return
	var scale_factor := minf(float(screen.x) / VIEW_W, float(screen.y) / VIEW_H)
	var bars := (Vector2(screen) - Vector2(VIEW_W, VIEW_H) * scale_factor) * 0.5
	safe_area_insets = safe_area_insets.intersection(Rect2((Vector2(safe.position) - bars) / scale_factor, Vector2(safe.size) / scale_factor))
	top_safe_lift = clampf(safe_area_insets.position.y, 0.0, 72.0)
	bottom_safe_lift = clampf(VIEW_H - safe_area_insets.end.y, 0.0, 96.0)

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
	var parsed: Variant = SaveManagerScript.read_json_variant(META_SAVE_PATH)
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
	highest_wave = maxi(0, int(data.get("highest_wave", 0)))
	race_matches = maxi(0, int(data.get("race_matches", 0)))
	race_wins = maxi(0, int(data.get("race_wins", 0)))
	race_best_time = maxf(0.0, float(data.get("race_best_time", 0.0)))
	if race_mode != null:
		race_mode.career_stats = {"matches": race_matches, "wins": race_wins, "best_time": race_best_time}

func _save_meta_save() -> void:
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
		"race_matches": race_matches,
		"race_wins": race_wins,
		"race_best_time": race_best_time,
	}
	SaveManagerScript.write_json_file(META_SAVE_PATH, data)

func _complete_interactive_tutorial() -> void:
	if interactive_tutorial_done:
		return
	interactive_tutorial_done = true
	_save_meta_save()

func _card_def(cid: String) -> Dictionary:
	return CardData.get_card_def(cid)

func _mark_discovered(item_id: String, is_relic: bool) -> void:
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
	var chosen_pact: Dictionary = CardData.STARTER_PACTS[0]
	for pk: Dictionary in CardData.STARTER_PACTS:
		if str(pk["id"]) == selected_pact_id:
			chosen_pact = pk
			break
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
	for i in range(hand.size()):
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_enqueue_hand_deal(i, BTN_DRAW.get_center(), float(i) * 0.085, 0.36)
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
	if suppress_run_save:
		return
	highest_wave = maxi(highest_wave, wave)
	_save_meta_save()
	if not SaveManagerScript.write_json_file(RUN_SAVE_PATH, _run_save_payload()):
		push_warning("无法写入牌局存档: " + RUN_SAVE_PATH)
		return
	resume_available = true
	resume_wave = wave

func _clear_run_save() -> void:
	resume_available = false
	resume_wave = 0
	SaveManagerScript.remove_file(RUN_SAVE_PATH)

func _refresh_run_save_state() -> void:
	resume_available = false
	resume_wave = 0
	if not SaveManagerScript.file_exists(RUN_SAVE_PATH):
		return
	var parsed: Variant = SaveManagerScript.read_json_variant(RUN_SAVE_PATH)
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
	if not SaveManagerScript.file_exists(RUN_SAVE_PATH):
		return false
	var parsed: Variant = SaveManagerScript.read_json_variant(RUN_SAVE_PATH)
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
		return Vector2(VIEW_W * 0.5, HAND_BASE_Y + HAND_CARD_H * 0.56 - bottom_safe_lift)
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
	var y := HAND_BASE_Y + HAND_CARD_H * 0.56 - lift + arch_dip - bottom_safe_lift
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

func _enqueue_hand_deal(idx: int, from_pos: Vector2, delay: float, dur: float = 0.36) -> void:
	while hand_anim.size() <= idx:
		hand_anim.append({})
	_deal_seq += 1
	hand_anim[idx] = {
		"pos": from_pos,
		"pos_velocity": Vector2.ZERO,
		"from_pos": from_pos,
		"rot": -0.34,
		"rot_velocity": 0.0,
		"scale": 0.42,
		"scale_velocity": 0.0,
		"fold_velocity": 0.0,
		"deal_delay": delay,
		"deal_t": 0.0,
		"deal_dur": dur,
		"flip_t": 0.0,
		"sheen_t": 0.0,
		"sheen_fired": false,
		"sound_played": false,
		"seq": _deal_seq,
	}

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
			"deal_delay": 0.0, "deal_t": 1.0, "deal_dur": 0.36, "flip_t": 1.0,
			"sheen_t": 0.0, "sheen_fired": true, "sound_played": true, "seq": 0,
		})
	while hand_anim.size() > n:
		hand_anim.pop_back()

	for i in range(n):
		var a: Dictionary = hand_anim[i]
		var target_c := _hand_slot_target_center(i, n)
		var target_rot := _hand_slot_fan_rot(i, n)
		var target_sc := _hand_slot_scale(i)
		var target_fsx := _hand_slot_fold_sx(i)
		if is_dragging and i == drag_hand_idx:
			# The dragged card is still spring-bound to the pointer. Horizontal
			# velocity becomes a capped physical tilt instead of a linear rotate.
			target_c = drag_pos
			target_rot = clampf(-drag_velocity.x * 0.0018, -HAND_MAX_DRAG_TILT, HAND_MAX_DRAG_TILT)
			target_sc = 0.78 if drag_cancel_active else 1.04
			target_fsx = 1.0
		var delay := float(a.get("deal_delay", 0.0))
		if delay > 0.0:
			# 仅在进入牌桌主界面（PREP / BATTLE）后才推进发牌飞行，避免过场遮罩下偷偷发完牌
			if phase == Phase.PREP or phase == Phase.BATTLE:
				delay = maxf(0.0, delay - delta)
				a["deal_delay"] = delay
			continue
		var dur := float(a.get("deal_dur", 0.36))
		var dt := float(a.get("deal_t", dur))
		if dt < dur:
			if phase != Phase.PREP and phase != Phase.BATTLE:
				continue
			if not bool(a.get("sound_played", true)):
				a["sound_played"] = true
				draw_btn_pulse = 1.0
				var fp: Vector2 = a.get("from_pos", BTN_DRAW.get_center())
				if vfx != null:
					vfx.add_sparks(fp, CardData.COL_GOLD_FX, 5, 45.0, 125.0, 0.22)
					vfx.add_ring(fp, 8.0, 36.0, CardData.COL_GOLD_BRIGHT, 0.22, 2.2)
				if sfx != null:
					sfx.play_card_deal(int(a.get("seq", 0)) % 6)
			dt = minf(dur, dt + delta)
			a["deal_t"] = dt
			var u := clampf(dt / maxf(0.01, dur), 0.0, 1.0)
			var e := 1.0 - pow(1.0 - u, 3.0)
			var from_p: Vector2 = a.get("from_pos", BTN_DRAW.get_center())
			var mid_p := (from_p + target_c) * 0.5 + Vector2(0.0, -145.0)
			a["pos"] = from_p.lerp(mid_p, e).lerp(mid_p.lerp(target_c, e), e)
			if grimoire_fx != null and rng.randf() < 0.48:
				grimoire_fx.emit_card_dust(a["pos"], CardData.COL_GOLD_FX, 1, 18.0, 62.0, 0.34)
			var c1 := 1.70158
			var c3 := c1 + 1.0
			var eb := 1.0 + c3 * pow(u - 1.0, 3.0) + c1 * pow(u - 1.0, 2.0)
			a["scale"] = lerpf(0.36, target_sc, eb)
			a["fold_sx"] = lerpf(1.0, target_fsx, e)
			a["rot"] = lerpf(-0.36, target_rot, e)
			var flip_t := clampf((u - 0.28) / 0.56, 0.0, 1.0)
			a["flip_t"] = flip_t
			if flip_t >= 0.5 and not bool(a.get("sheen_fired", false)):
				a["sheen_fired"] = true
				a["sheen_t"] = 1.0
				if grimoire_fx != null:
					grimoire_fx.emit_card_dust(a["pos"], CardData.COL_GOLD_BRIGHT, 6, 42.0, 130.0, 0.42)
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
			a["flip_t"] = 1.0
		a["sheen_t"] = maxf(0.0, float(a.get("sheen_t", 0.0)) - delta * 2.1)

func _process(delta: float) -> void:
	global_time += delta
	safe_area_poll_timer += delta
	if safe_area_poll_timer >= 1.0:
		safe_area_poll_timer = 0.0
		_update_display_safe_area()
	# The bell clutch uses real-time compensation because Engine.time_scale also
	# scales this callback. This keeps the 0.45 s recovery stable on mobile.
	if bell_slowmo_elapsed < BELL_SLOWMO_SECONDS:
		var real_delta := delta / maxf(Engine.time_scale, 0.01)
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
	if _hub_portrait_sprite != null and (phase != Phase.WORLD_HUB or menu_open or inspect_card_id != "" or hub_intro_open or hub_vault_open):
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
	if phase == Phase.PREP or phase == Phase.BATTLE:
		run_elapsed_sec += delta
		run_save_timer += delta
		if run_save_timer >= 2.5:
			run_save_timer = 0.0
			_save_run_checkpoint()
	else:
		run_save_timer = 0.0
	_sync_hand_lift(delta)
	_sync_hand_anim(delta)
	_update_inspector_motion(delta)
	if grimoire_fx != null:
		grimoire_fx.update(delta)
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
	if phase == Phase.RACE_MODE and race_mode != null:
		race_mode.update(delta, sfx)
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
	if phase == Phase.TITLE:
		title_intro_t = minf(TITLE_INTRO_SECONDS, title_intro_t + delta)
	if codex_open:
		codex_open_t = minf(1.0, codex_open_t + delta * 3.6)
	else:
		codex_open_t = maxf(0.0, codex_open_t - delta * 5.2)
	if archive_reveal_t < 1.0:
		archive_reveal_t = minf(1.0, archive_reveal_t + delta * 4.5)
	if phase == Phase.ARCHIVE and not archive_touch_active:
		var diff_p := float(archive_page) - archive_scroll_page
		if absf(diff_p) > 0.002:
			archive_scroll_page = lerpf(archive_scroll_page, float(archive_page), 1.0 - exp(-15.0 * delta))
		else:
			archive_scroll_page = float(archive_page)
	if pact_enter_t < 1.0:
		pact_enter_t = minf(1.0, pact_enter_t + delta * 2.0)
	if phase == Phase.WORLD_HUB and hub_enter_t < 1.2:
		hub_enter_t = minf(1.2, hub_enter_t + delta)
		queue_redraw()
	if phase == Phase.PROLOGUE:
		prologue_char_t += delta * 26.0
		for pi in range(3):
			if prologue_cards_flipped[pi] and prologue_card_flip_t[pi] < 1.0:
				prologue_card_flip_t[pi] = minf(1.0, prologue_card_flip_t[pi] + delta * 3.8)
		if prologue_seal_crushed:
			prologue_seal_t += delta
			if prologue_seal_t >= 0.42:
				prologue_seal_crushed = false
				_finish_prologue()
	elif phase == Phase.CHAPTER_CARD:
		chapter_cutin_t += delta
		chapter_char_t = float(chapter_quote.length())
		if chapter_cutin_t >= 2.35:
			phase = Phase.PREP
			_flush_pending_wave_draw()
			_save_run_checkpoint()
	elif phase == Phase.EVENT_NODE:
		var target_tilt := clampf((hover_pos.x - VIEW_W * 0.5) / 240.0, -1.0, 1.0) if hover_pos.x > 0.0 else 0.0
		event_tilt_x = lerpf(event_tilt_x, target_tilt, 1.0 - exp(-10.0 * delta))
	elif phase == Phase.TRUE_ENDING:
		ending_char_t += delta * 32.0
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
		draw_btn_pulse = maxf(0.0, draw_btn_pulse - delta * 3.2)
	if toast_timer > 0.0:
		toast_timer = maxf(0.0, toast_timer - delta)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
	if hitstop_cooldown_t > 0.0:
		hitstop_cooldown_t = maxf(0.0, hitstop_cooldown_t - delta)
	for si in range(swipe_detonate_trail.size() - 1, -1, -1):
		swipe_detonate_trail[si]["t"] = float(swipe_detonate_trail[si]["t"]) - delta * 3.8
		if float(swipe_detonate_trail[si]["t"]) <= 0.0:
			swipe_detonate_trail.remove_at(si)
	for pi in range(perfect_seal_stamps.size() - 1, -1, -1):
		perfect_seal_stamps[pi]["t"] = float(perfect_seal_stamps[pi]["t"]) - delta
		if float(perfect_seal_stamps[pi]["t"]) <= 0.0:
			perfect_seal_stamps.remove_at(pi)
	if ult_cutin_cd > 0.0:
		ult_cutin_cd = maxf(0.0, ult_cutin_cd - delta)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		if vfx != null:
			vfx.update(0.0, delta, VIEW_W, VIEW_H)
		_update_card_flight_fx(delta)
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
	_update_card_flight_fx(delta)
	_update_relic_trigger_fx(delta)
	_update_card_pick_anim(delta)
	if vfx != null:
		vfx.update(sim_delta, delta, VIEW_W, VIEW_H)

	if phase == Phase.BATTLE:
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

func _update_battle(delta: float) -> void:
	# Only visual time advances during the last impact. No extra attacks or draws.
	if _closing_wave():
		if not vfx.foes.finishing():
			_finish_wave()
		return
	wave_timer += delta

	# 刷怪（从左上灰雾裂隙 (0,0) 沿 15 格外环 U 形石板妖道行军，总路径 ~1800px，滞留 20~26s）
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", 0))
		var jitter := rng.randf_range(-13.0, 13.0)
		var pos := _road_pos_at_progress(-0.22, jitter)
		var kind: String = item["kind"]
		var is_boss := (kind == "boss" or kind == "boss_final")
		enemies.append({
			"kind": kind,
			"col": col,
			"road_prog": -0.22,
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
		})
		if vfx != null:
			vfx.add_ring(pos + Vector2(0, 12.0), 8.0, 64.0 if is_boss else 34.0, CardData.COL_WAX_LIGHT, 0.32, 3.2)
		if is_boss:
			_add_shake(0.42 if kind == "boss_final" else 0.35, 13.0 if kind == "boss_final" else 11.0)
			if sfx != null:
				sfx.play_core_hit()
			if vfx != null:
				vfx.trigger_boss_alert(pos.x, _boss_title(), "")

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
					"speed": 72.0, "dmg": 190, "slow_immune": false,
					"haste_t": 0.0, "split_done": false, "scale_extra": 0.88,
					"flash": 0.5, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
					"wobble": rng.randf() * TAU, "dash_t": 1.2, "dead": false,
				})
				if vfx != null:
					vfx.add_beam(e["pos"], spos, CardData.COL_WAX_LIGHT, 0.36, 4.0, true)
					vfx.add_ring(spos, 10.0, 62.0, CardData.COL_WAX_LIGHT, 0.35, 3.2)
				_add_floater(e["pos"] + Vector2(0, -56.0), "蚀日裂隙 · 召唤!", CardData.COL_WAX_LIGHT, 20)

		var cell := _road_progress_to_cell(cur_prog)
		var is_blocked := false
		if cell.x >= 0 and blocked_by.has(cell) and int(blocked_by[cell]["cap"]) > 0:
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
			cur_prog += (spd / CELL_H) * delta
			e["road_prog"] = cur_prog
			e["pos"] = _road_pos_at_progress(cur_prog, float(e.get("lane_jitter", 0.0)))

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
		var before := {"hp": target.hp, "freeze": target.freeze, "poison_t": target.poison_t, "flash": target.flash}
		_damage_enemy(target, dmg, false, uid_fx, muzzle)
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
				if other != target and not bool(other["dead"]) and other["pos"].distance_to(target["pos"]) <= aoe * CELL_W:
					_damage_enemy(other, dmg * 0.65, false, uid_fx, target.pos)

		# 英雄技能蓄能：满格自动施放专属奥义技
		var max_mp := 2 if u_star >= 3 else (3 if u_star >= 2 else 4)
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

func _cast_unit_ultimate(cell: Vector2i, u: Dictionary, target: Dictionary, u_pos: Vector2, base_dmg: float, u_star: int) -> void:
	var uid := str(u["id"])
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
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 125.0 * boost:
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
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 125.0 * boost:
					_damage_enemy(e, base_dmg * 1.9, true, uid, u_pos)
					e["root"] = maxf(float(e["root"]), 1.6)
		"owl":
			skill_name = "奥义 · 星羽齐射"
			skill_col = Color(0.70, 0.80, 1.0, 1.0)
			if vfx != null:
				vfx.add_arcane_nova(u_pos, 86.0 * boost, skill_col, 0.48)
			var hits := 0
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and hits < 4:
					hits += 1
					_damage_enemy(e, base_dmg * 1.65, true, uid, u_pos)
					if vfx != null:
						vfx.add_projectile(u_pos + Vector2(0, -16.0), e["pos"], skill_col, 0.16, 8.0, "feather")
		"stag":
			skill_name = "奥义 · 灵鹿圣祝"
			skill_col = Color(0.54, 0.94, 0.72, 1.0)
			hp = mini(MAX_HP, hp + 120)
			mana += 1
			if vfx != null:
				vfx.add_arcane_nova(u_pos, 108.0 * boost, skill_col, 0.54)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 115.0:
					_damage_enemy(e, base_dmg * 1.45, true, uid, u_pos)
		"scorpion":
			skill_name = "奥义 · 蚀骨毒雾"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 126.0 * boost, 0.95)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 130.0 * boost:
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
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 132.0 * boost:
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
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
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
				if not bool(e["dead"]) and hits2 < 5:
					hits2 += 1
					_damage_enemy(e, base_dmg * 1.85, true, uid, u_pos)
					if vfx != null:
						vfx.add_projectile(u_pos + Vector2(0, -18.0), e["pos"], skill_col, 0.16, 8.8, "feather")
		"plague_hydra":
			skill_name = "奥义 · 深渊双蛇噬"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 129.0 * boost, 0.63)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 158.0 * boost:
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
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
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
		var show_cutin := (not bool(u.get("ult_cutin_shown", false))) or (ult_cutin_cd <= 0.0 and (not _find_active_boss().is_empty() or u_star >= 3))
		if show_cutin:
			u["ult_cutin_shown"] = true
			ult_cutin_cd = 8.0
			_trigger_hitstop("ascend" if u_star >= 3 else "mythic")
			if vfx != null:
				var true_nm := str(codex.get("true_name", str(CardData.CARDS.get(uid, {}).get("name", uid))))
				var ult_quote := str(codex.get("ult_line", ""))
				vfx.add_ult_cutin(uid, true_nm, ult_title if ult_title != "" else skill_name, ult_quote, skill_col, u_star)
				vfx.trigger_flash(skill_col, 0.24)

	if skill_name != "" and (vfx == null or vfx.ult_cutins.is_empty()):
		_add_floater(u_pos + Vector2(0, -52.0), skill_name, skill_col, 34)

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
	# 完美封蜡 0.6s 黄金窗：敌人位于暗牌中心 0.58 格内手动引爆 -> +35% 伤害、重置连锁、+1 灵气
	var is_perfect := (not best_e.is_empty()) and best_dist <= CELL_W * 0.58
	if is_perfect:
		mana += 1
		run_perfect_seals += 1
		perfect_seal_stamps.append({
			"pos": c_pos + Vector2(0.0, -44.0),
			"text": "完美封蜡 +1灵",
			"t": 0.95,
			"max_t": 0.95,
		})
		if grimoire_fx != null:
			grimoire_fx.emit_card_dust(c_pos, CardData.COL_GOLD_BRIGHT, 22, 85.0, 240.0, 0.52)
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
	var base_dmg := float(data["dmg"])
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
					_damage_enemy(tgt, 52.0 * mult, true, str(u.get("id", "prophet")), _unit_visual_anchor(key))
					if vfx != null:
						u["recoil"] = _cell_center(key).direction_to(tgt.pos) * 8.0
						vfx.add_beam(_unit_visual_anchor(key), tgt.pos, CardData.COL_GOLD_BRIGHT, 0.26, 3.6, true)

	# 秘银沙漏：首张盖卡双发
	var times := 1
	if relics.has("hourglass") and not hourglass_used_this_wave:
		hourglass_used_this_wave = true
		times = 2
		_pulse_relic("hourglass", c_pos)

	for _r in range(times):
		match base_tid:
			"spike_trap":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						e["root"] = 2.0
						e["vuln"] = 1.35
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
			"eclipse_mirror":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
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
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
				hp = mini(MAX_HP, hp + (200 if CardData.is_upgraded_id(tid) else 150))
				_add_floater(c_pos + Vector2(0, -68), "+%d 道心" % (200 if CardData.is_upgraded_id(tid) else 150), CardData.COL_WAX_LIGHT, 21)
			"time_snare":
				if vfx != null:
					vfx.add_ring(c_pos, 16.0, CELL_W * trap_rad_cells, CardData.COL_ICE, 0.42, 3.8)
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						e["root"] = maxf(float(e["root"]), 3.2 if CardData.is_upgraded_id(tid) else 2.6)
						if not bool(e.get("slow_immune", false)):
							e["freeze"] = maxf(float(e["freeze"]), 3.2 if CardData.is_upgraded_id(tid) else 2.6)
						e["vuln"] = maxf(float(e["vuln"]), 1.25)
						_damage_enemy(e, base_dmg * mult, true, base_tid, c_pos)
			"mirror_curse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						var pct_dmg := minf(420.0, float(e["hp"]) * (0.28 if CardData.is_upgraded_id(tid) else 0.22) * mult)
						_damage_enemy(e, maxf(base_dmg * mult, pct_dmg), true, base_tid, c_pos)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.26, 3.6, true)

	# 双匙印：连锁>=3 全屏落雷
	if relics.has("keys") and trigger_chain >= 3:
		_pulse_relic("keys", GRID_RECT.get_center())
		for e: Dictionary in enemies:
			if not bool(e["dead"]):
				_damage_enemy(e, 95.0 * mult, true, tid)
				if vfx != null:
					vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 40.0), e["pos"], CardData.COL_GOLD_BRIGHT, 0.34, 4.5, true)
					vfx.add_ring(e["pos"], 8.0, 52.0, CardData.COL_GOLD_BRIGHT, 0.30, 3.2)

func _damage_enemy(e: Dictionary, raw_dmg: float, from_trap: bool, source_id: String = "", origin := Vector2.INF, periodic := false) -> void:
	if bool(e["dead"]):
		return
	var dmg := raw_dmg * float(e["vuln"])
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
	if damage_kind == "execute":
		_trigger_hitstop("chain" if from_trap and chain_count >= 3 else "crit")
	elif damage_kind == "chain" and chain_count >= 3:
		_trigger_hitstop("chain")
	elif damage_kind == "crit":
		_trigger_hitstop("crit")
	var is_boss_target := (str(e.get("kind", "")) == "boss" or str(e.get("kind", "")) == "boss_final")
	if is_boss_target and not bool(e.get("boss_half_warned", false)) and previous_hp > float(e["max_hp"]) * 0.5 and float(e["hp"]) <= float(e["max_hp"]) * 0.5:
		e["boss_half_warned"] = true
		if vfx != null:
			vfx.trigger_boss_phase_warning(e["pos"])
		if sfx != null:
			sfx.play_boss_warning()
		_add_floater(Vector2(VIEW_W * 0.5, maxf(386.0 + top_safe_lift, float(e["pos"].y) - 68.0)), "妖王半血 · 裂隙苏醒", CardData.COL_WAX_LIGHT, 22)
	# 影魅分身半血分裂：拆出 1 只小型高速分身
	if e["kind"] == "wraith" and not bool(e.get("split_done", false)) and float(e["hp"]) > 0.0 and float(e["hp"]) <= float(e["max_hp"]) * 0.50:
		e["split_done"] = true
		e["scale_extra"] = 0.78
		var alt_col := (int(e["col"]) + (1 if rng.randf() < 0.5 else 2)) % COLS
		var ny := float(e["pos"].y)
		var clone_pos := Vector2(_lane_x(alt_col, ny), ny)
		var clone_hp := maxf(32.0, float(e["hp"]))
		enemies.append({
			"kind": "wraith", "col": alt_col, "pos": clone_pos,
			"hp": clone_hp, "max_hp": clone_hp, "speed": float(e["speed"]) * 1.15,
			"dmg": 150, "slow_immune": false, "haste_t": 0.0, "split_done": true,
			"scale_extra": 0.74, "flash": 0.6, "freeze": 0.0, "root": 0.0, "vuln": 1.0,
			"wobble": rng.randf() * TAU, "dash_t": 1.0, "dead": false,
		})
		if vfx != null:
			vfx.add_beam(e["pos"], clone_pos, CardData.COL_STORM, 0.28, 3.0, true)
			vfx.add_ring(clone_pos, 8.0, 48.0, CardData.COL_STORM, 0.30, 2.8)
		_add_floater(e["pos"] + Vector2(0, -40), "影魅分裂!", CardData.COL_STORM, 18)
	if float(e["hp"]) <= 0.0:
		e["dead"] = true
		total_kills += 1
		kills_by_guard[source] = int(kills_by_guard.get(source, 0)) + 1
		var is_boss: bool = (e["kind"] == "boss" or e["kind"] == "boss_final")
		if is_boss:
			_trigger_hitstop("boss_kill")
		var dust_gain := 55 if is_boss else (18 if (e["kind"] == "golem" or e["kind"] == "acolyte" or e["kind"] == "wraith") else 8)
		if is_boss and boss_wager_resolved_wave == wave:
			if boss_wager_tier == 1:
				dust_gain = int(roundf(float(dust_gain) * 1.5))
			elif boss_wager_tier == 2:
				dust_gain = dust_gain * 2 + 65
				_show_toast("第零豪赌兑现：星屑翻倍 + 额外神兽星尘！")
		stardust += dust_gain
		if is_boss:
			_add_shake(0.36, 13.0)
		# 蚀毒多头蛇剧毒传染：宿敌毙命时向周边扩散剧毒
		if bool(e.get("poison_spread", false)) and float(e.get("poison_t", 0.0)) > 0.0:
			var spread_cnt := 0
			for ally: Dictionary in enemies:
				if ally != e and not bool(ally["dead"]) and ally["pos"].distance_to(e["pos"]) <= 220.0:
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
				if ally != e and not bool(ally["dead"]) and ally["pos"].distance_to(e["pos"]) <= 260.0:
					ally["haste_t"] = maxf(float(ally.get("haste_t", 0.0)), 2.4)
					boosted += 1
			if boosted > 0:
				if vfx != null:
					vfx.add_ring(e["pos"], 12.0, 160.0, CardData.COL_WAX_LIGHT, 0.42, 4.2)
				_add_floater(e["pos"] + Vector2(0, -34), "焚咒狂热!", CardData.COL_WAX_LIGHT, 19)
		if sfx != null:
			sfx.play_enemy_kill()
		if vfx != null:
			vfx.add_death_burst(e["pos"], is_boss)
		# 圣器「噬魂血刃」击杀回道心触发
		if source != "unknown":
			for u_cell: Vector2i in grid_units.keys():
				var gu: Dictionary = grid_units[u_cell]
				if str(gu.get("id", "")) == source:
					var life_gain := int(_unit_stats(gu).get("life_on_kill", 0))
					if life_gain > 0:
						hp = mini(MAX_HP, hp + life_gain)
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
			hp = 0
			phase = Phase.DEFEAT
			_clear_run_save()

func _finish_wave() -> void:
	if wave >= MAX_WAVES:
		if CardData.BOSS_INTRO_STORY.has(10):
			var n10 := str(CardData.BOSS_INTRO_STORY[10]["note"])
			if not unlocked_notes.has(n10):
				unlocked_notes.append(n10)
		_save_meta_save()
		phase = Phase.TRUE_ENDING
		_clear_run_save()
		ending_step = 0
		ending_char_t = 0.0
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
			relic_choices = pool.slice(0, mini(3, pool.size()))
			if relic_choices.size() > 0:
				pending_card_pick_after_relic = true
				phase = Phase.RELIC_PICK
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
			"delay": float(i) * 0.14, "t": 0.0, "dur": 0.48,
			"flip_t": 0.0, "sheen_t": 0.0, "sheen_fired": false, "sound_played": false,
		})
	phase = Phase.CARD_PICK
	hover_pick_idx = -1
	selected_hand_idx = -1
	drag_hand_idx = -1
	is_dragging = false
	_show_toast(msg)
	_save_run_checkpoint()

func _update_card_pick_anim(delta: float) -> void:
	if phase != Phase.CARD_PICK:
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
			var u := t / maxf(0.01, dur)
			var ft := clampf((u - 0.10) / 0.72, 0.0, 1.0)
			a["flip_t"] = ft
			if ft >= 0.5 and not bool(a["sheen_fired"]):
				a["sheen_fired"] = true
				a["sheen_t"] = 1.0
				if sfx != null:
					sfx.play_ui_click()
		else:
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
	var list := CardData.get_wave_enemies(wave)
	wave_preview_is_boss = CardData.BOSS_WAVES.has(wave)
	wave_preview_lanes.clear()
	for k in range(mini(5, list.size())):
		var ln := (wave * 2 + k) % COLS
		if not wave_preview_lanes.has(ln):
			wave_preview_lanes.append(ln)
	# Keep the v1 save field, with the same short caption as the HUD.
	wave_preview_text = _boss_title() if wave_preview_is_boss else "第 %d 波" % wave

func _shuffle_strings(arr: Array[String]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

func _start_wave() -> void:
	if phase != Phase.PREP:
		return
	codex_open = false
	tutorial_step = 3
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
	var lane_bag: Array[int] = []
	for item: Dictionary in spawn_queue:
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
	var start_pt := BTN_DRAW.get_center()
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
				var fallback: String = CardData.DRAW_POOL[rng.randi_range(0, CardData.DRAW_POOL.size() - 1)]
				draw_pile.append(fallback)
		var cid: String = draw_pile.pop_back()
		hand.append(cid)
		hand_lift.append(0.0)
		hand_lift_velocity.append(0.0)
		_mark_discovered(cid, false)
		_enqueue_hand_deal(hand.size() - 1, start_pt, float(drawn) * 0.095, 0.36)
		drawn += 1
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
	if mana < cost:
		_last_play_origin = Vector2.ZERO
		_last_play_from_drag = false
		_show_toast("灵气不足（需要 %d）" % cost)
		if sfx != null:
			sfx.play_deny()
		return

	var from_drag := _last_play_from_drag
	_last_play_from_drag = false
	var ctype: int = int(data["type"])
	if ctype == CardData.CardType.WEAPON:
		if not grid_units.has(cell):
			_last_play_origin = Vector2.ZERO
			_show_toast("请将圣器武器拖到场上任意守卫身上穿戴")
			if sfx != null:
				sfx.play_deny()
			return
		var target_u: Dictionary = grid_units[cell]
		var eq_list: Array = target_u.get("weapons", [])
		if eq_list.size() >= CardData.MAX_EQUIP_WEAPONS:
			_last_play_origin = Vector2.ZERO
			_show_toast("该守卫已装备 %d 件圣器（已达上限）" % CardData.MAX_EQUIP_WEAPONS)
			if sfx != null:
				sfx.play_deny()
			return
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
			_show_toast("守卫须部署于中央黑曜祭坛（3×5）")
			if sfx != null:
				sfx.play_deny()
			return
		var card_tier := int(data.get("tier", 1))
		if not grid_units.has(cell):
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
						_draw_cards(2)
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
						_draw_cards(2)
						_pulse_relic("serpent", _cell_center(cell))
			else:
				_last_play_origin = Vector2.ZERO
				_show_toast("此处已达 ★★★ 冠位巅峰")
				if sfx != null:
					sfx.play_deny()

	elif ctype == CardData.CardType.TRAP:
		if not _is_road_cell(cell):
			_last_play_origin = Vector2.ZERO
			_show_toast("封蜡暗牌须埋设于外环石板妖道")
			if sfx != null:
				sfx.play_deny()
			return
		if grid_traps.has(cell):
			_last_play_origin = Vector2.ZERO
			_show_toast("此格已埋有暗牌")
			if sfx != null:
				sfx.play_deny()
			return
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
						_draw_cards(2)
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
		ui_touch_pos = touch.position if touch.pressed else Vector2(-999, -999)
		_pointer_is_touch = true
		var mouse_touch := InputEventMouseButton.new()
		mouse_touch.button_index = MOUSE_BUTTON_LEFT
		mouse_touch.pressed = touch.pressed
		mouse_touch.position = touch.position
		mouse_touch.global_position = touch.position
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
		ui_touch_pos = screen_drag.position
		_pointer_is_touch = true
		var mouse_drag := InputEventMouseMotion.new()
		mouse_drag.position = screen_drag.position
		mouse_drag.global_position = screen_drag.position
		mouse_drag.relative = screen_drag.relative
		mouse_drag.velocity = screen_drag.velocity
		_dispatching_touch = true
		_input(mouse_drag)
		_dispatching_touch = false
		return
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not _dispatching_touch:
		# 触屏抓住的牌只跟随手指，接入触控板时也不会被鼠标移入取消区。
		if _pointer_is_touch and drag_hand_idx >= 0 and event is InputEventMouseMotion:
			return
		_pointer_is_touch = false
	if menu_open and (event is InputEventMouseMotion or event is InputEventMouseButton):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_handle_click(event.position)
		return
	if event is InputEventMouseMotion:
		_update_hover(event.position)
		if phase == Phase.RACE_MODE and race_mode != null:
			race_mode.handle_pointer_move(event.position, sfx, top_safe_lift)
			return
		if phase == Phase.ARCHIVE and archive_touch_active and inspect_card_id == "":
			var archive_dx: float = event.position.x - archive_touch_start.x
			if absf(archive_dx) >= 10.0:
				archive_touch_swiped = true
			var archive_items := _get_archive_items()
			var archive_pages := maxi(1, int(ceil(float(archive_items.size()) / float(ARCHIVE_PER_PAGE))))
			var max_p := float(archive_pages - 1)
			var raw_p := archive_drag_start_page - archive_dx / ARCHIVE_BOOK_RECT.size.x
			if raw_p < 0.0:
				raw_p = raw_p * 0.28
			elif raw_p > max_p:
				raw_p = max_p + (raw_p - max_p) * 0.28
			archive_scroll_page = raw_p
			archive_drag_progress = clampf(-archive_dx / 240.0, -1.0, 1.0)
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
		if (phase == Phase.ARCHIVE or phase == Phase.PACT_PICK or phase == Phase.PROLOGUE or phase == Phase.RACE_MODE) and event.keycode == KEY_ESCAPE:
			phase = Phase.WORLD_HUB if (phase == Phase.ARCHIVE or phase == Phase.PACT_PICK or phase == Phase.RACE_MODE) else Phase.TITLE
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
				var r_act: String = str(race_mode.handle_pointer_down(event.position, sfx, top_safe_lift))
				if r_act == "back_hub":
					phase = Phase.WORLD_HUB
					if sfx != null:
						sfx.play_ui_click()
			else:
				race_mode.handle_pointer_up(event.position, sfx, top_safe_lift)
			return
		if event.pressed:
			if phase == Phase.TITLE and title_intro_t < TITLE_INTRO_SECONDS:
				title_intro_t = TITLE_INTRO_SECONDS
				queue_redraw()
				return
			if phase == Phase.ARCHIVE and inspect_card_id == "":
				archive_touch_active = true
				archive_touch_start = event.position
				archive_touch_swiped = false
				archive_drag_progress = 0.0
				archive_drag_start_page = archive_scroll_page
				return
			if inspect_card_id != "":
				# A touch can arrive as a second release/click on the same frame as
				# opening the inspector. Keep the freshly opened view stable for a
				# short settle window on every platform.
				if Time.get_ticks_msec() - inspect_opened_ms < 180:
					get_viewport().set_input_as_handled()
					return
				# 备战期查看场上己方守卫时，支持「撤回格位（返还灵气）」以重构阵型
				if phase == Phase.PREP and inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell) and BTN_INSPECT_RECALL.has_point(event.position):
					_recall_board_unit(inspect_board_cell)
					_close_card_inspector()
					return
				# 在 3D 鉴赏中，若是 2 阶融合神兽且非场上锁定实例，点击星阶切换按钮可预览 2★/3★ 冠位形态
				if not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2:
					if BTN_INSPECT_STAR.has_point(event.position):
						var previous := TarotRenderer.unit_texture(inspect_card_id, inspect_preview_star)
						if previous != null and _inspector_shader_mat != null:
							# Reverse smoothly even if tapped again mid-transition.
							_previous_form_weight = 1.0 - _previous_form_weight
							_inspector_shader_mat.set_shader_parameter("previous_form", previous)
							_inspector_shader_mat.set_shader_parameter("previous_weight", smoothstep(0.0, 1.0, _previous_form_weight))
						inspect_preview_star = 3 if inspect_preview_star == 2 else 2
						if grimoire_fx != null:
							grimoire_fx.trigger_star_burst(CardData.COL_GOLD_BRIGHT if inspect_preview_star >= 3 else CardData.COL_STORM)
						if sfx != null:
							if inspect_preview_star >= 3:
								sfx.play_fusion()
							else:
								sfx.play_page_turn(-1)
						return
				_close_card_inspector()
				return
			if codex_open:
				var codex_res := ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"]
				var inner_l := CODEX_RECT.position.x + 106.0
				var inner_r := CODEX_RECT.end.x - 106.0
				var row_start_y := CODEX_RECT.position.y + 230.0
				for r_i in range(codex_res.size()):
					var cy := row_start_y + float(r_i) * 66.0
					var row_r := Rect2(inner_l - 4.0, cy - 30.0, (inner_r - inner_l) + 8.0, 60.0)
					if row_r.has_point(event.position):
						_open_card_inspector(codex_res[r_i], false)
						return
				if _top_safe_rect(BTN_CODEX).has_point(event.position) or not CODEX_RECT.has_point(event.position):
					codex_open = false
					if sfx != null:
						sfx.play_ui_click()
				return
			if phase == Phase.PREP or phase == Phase.BATTLE:
				if _inspect_relic_at(event.position):
					return
				if tutorial_step < 3 and _top_safe_rect(BTN_TUT_SKIP).has_point(event.position):
					tutorial_step = 3
					_complete_interactive_tutorial()
					if sfx != null:
						sfx.play_ui_click()
					return
				if BTN_DRAW.has_point(event.position) or BTN_WAVE.has_point(event.position) or BTN_SPEED.has_point(event.position):
					_handle_click(event.position)
					return
				var hit_h := _pick_hand_card_at(event.position)
				if hit_h >= 0:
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
			if phase == Phase.ARCHIVE and archive_touch_active:
				archive_touch_active = false
				archive_drag_progress = 0.0
				if archive_touch_swiped:
					var dx_rel: float = event.position.x - archive_touch_start.x
					var archive_items := _get_archive_items()
					var archive_pages := maxi(1, int(ceil(float(archive_items.size()) / float(ARCHIVE_PER_PAGE))))
					var target_p := archive_page
					if absf(dx_rel) >= 52.0:
						target_p = clampi(archive_page + (-1 if dx_rel > 0.0 else 1), 0, archive_pages - 1)
					else:
						target_p = clampi(roundi(archive_scroll_page), 0, archive_pages - 1)
					if target_p != archive_page:
						var s_dir := 1 if target_p > archive_page else -1
						archive_page = target_p
						if sfx != null:
							sfx.play_page_turn(s_dir)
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
		if _top_safe_rect(BTN_TITLE_MUTE).has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			return
		if resume_available:
			if BTN_TITLE_START.has_point(pos):
				if _load_run_save():
					if sfx != null:
						sfx.play_ui_click()
					return
			if BTN_TITLE_CONTINUE.has_point(pos):
				_enter_prologue("pact")
				return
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
		var nav_bottom_y := VIEW_H - bottom_safe_lift
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_y).has_point(pos):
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
					phase = Phase.CHRONICLE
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
				var tr := Rect2(92.0 + float(ti) * 184.0, 624.0, 168.0, 108.0)
				if tr.has_point(pos):
					hub_theme_idx = ti
					if sfx != null:
						sfx.play_ui_click()
					var theme_names: Array[String] = ["黑曜烛火", "深渊银月", "绯红蚀日"]
					_show_toast("密室氛围已切换为【%s】" % theme_names[ti])
					return
			var pact_btn := Rect2(110.0, 774.0, 500.0, 66.0)
			if pact_btn.has_point(pos):
				hub_vault_open = false
				phase = Phase.PACT_PICK
				pact_enter_t = 0.0
				if sfx != null:
					sfx.play_page_turn(1)
				return
			if BTN_HUB_VAULT_CLOSE.has_point(pos) or not Rect2(56.0, 290.0, 608.0, 730.0).has_point(pos):
				hub_vault_open = false
				if sfx != null:
					sfx.play_ui_click()
			return
		if _top_safe_rect(BTN_HUB_TOP_MENU).has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			return
		if _top_safe_rect(BTN_HUB_TOP_MUTE).has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			return
		if _top_safe_rect(BTN_HUB_STAGE_SWAP).has_point(pos):
			hub_show_dealer = not hub_show_dealer
			if sfx != null:
				sfx.play_ui_click()
			return
		if BTN_HUB_CHAPTER_SCROLL.has_point(pos):
			phase = Phase.PACT_PICK
			pact_enter_t = 0.0
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if BTN_HUB_TABLE.has_point(pos):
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
		if resume_available and BTN_HUB_NEW.has_point(pos):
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
		if _top_safe_rect(BTN_HUB_BACK).has_point(pos):
			phase = Phase.TITLE
			return
		return

	if phase == Phase.RACE_MODE:
		if race_mode != null:
			var r_act: String = str(race_mode.handle_click(pos, sfx, top_safe_lift))
			if r_act == "back_hub" or r_act == "nav_2":
				phase = Phase.WORLD_HUB
				hub_vault_open = false
				if sfx != null:
					sfx.play_ui_click()
			elif r_act == "nav_0":
				phase = Phase.WORLD_HUB
				hub_vault_open = true
				if sfx != null:
					sfx.play_ui_click()
			elif r_act == "nav_1":
				phase = Phase.ARCHIVE
				archive_tab = 0
				archive_page = 0
				archive_scroll_page = 0.0
				archive_reveal_t = 0.0
				if sfx != null:
					sfx.play_page_turn(1)
			elif r_act == "nav_4":
				phase = Phase.CHRONICLE
				chronicle_page = 0
				if sfx != null:
					sfx.play_page_turn(1)
		return

	if phase == Phase.CHRONICLE:
		var nav_bottom_c := VIEW_H - bottom_safe_lift
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, nav_bottom_c).has_point(pos):
				if ni == 0:
					phase = Phase.WORLD_HUB
					hub_vault_open = true
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 1:
					phase = Phase.ARCHIVE
					archive_tab = 0
					archive_page = 0
					archive_scroll_page = 0.0
					archive_reveal_t = 0.0
					if sfx != null:
						sfx.play_page_turn(1)
				elif ni == 2:
					phase = Phase.WORLD_HUB
					hub_vault_open = false
					if sfx != null:
						sfx.play_ui_click()
				elif ni == 3:
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
					if sfx != null:
						sfx.play_ui_click()
				return
		if _top_safe_rect(BTN_CHRONICLE_BACK).has_point(pos):
			phase = Phase.WORLD_HUB
			return
		if _top_safe_rect(BTN_CHRONICLE_REPLAY).has_point(pos):
			_enter_prologue("chronicle")
			return
		if Rect2(106.0, 196.0, 242.0, 40.0).has_point(pos):
			if chronicle_page != 0:
				chronicle_page = 0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, -1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if Rect2(372.0, 196.0, 242.0, 40.0).has_point(pos):
			if chronicle_page != 1:
				chronicle_page = 1
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(1)
			return
		return

	if phase == Phase.PROLOGUE:
		if transition_director != null and transition_director.has_method("is_busy") and transition_director.is_busy():
			return
		if _top_safe_rect(BTN_PROLOGUE_SKIP).has_point(pos):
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
		if _top_safe_rect(BTN_ARCHIVE_BACK).has_point(pos):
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
		var arch_nav_y := VIEW_H - bottom_safe_lift
		for ni in range(5):
			if TarotRenderer.hub_nav_slot_rect(ni, VIEW_W, arch_nav_y).has_point(pos):
				if ni == 0:
					phase = Phase.WORLD_HUB
					hub_vault_open = true
				elif ni == 1:
					pass
				elif ni == 2:
					phase = Phase.WORLD_HUB
					hub_vault_open = false
				elif ni == 3:
					phase = Phase.RACE_MODE
					if race_mode != null:
						race_mode.enter_setup()
				elif ni == 4:
					phase = Phase.CHRONICLE
					if grimoire_fx != null:
						grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
				if sfx != null:
					sfx.play_ui_click()
				return
		if _top_safe_rect(BTN_ARCHIVE_BACK).has_point(pos):
			phase = Phase.WORLD_HUB
			if sfx != null:
				sfx.play_ui_click()
			return
		if _top_safe_rect(BTN_ARCHIVE_GEAR).has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			return
		for t_i in range(4):
			if _archive_tab_rect(t_i).has_point(pos):
				var t_dir := 1 if t_i >= archive_tab else -1
				archive_tab = t_i
				archive_page = 0
				archive_scroll_page = 0.0
				archive_reveal_t = 0.0
				if sfx != null:
					sfx.play_page_turn(t_dir)
				return
		var items_page := _get_archive_items()
		var pages := maxi(1, int(ceil(float(items_page.size()) / float(ARCHIVE_PER_PAGE))))
		if BTN_ARCHIVE_PREV.has_point(pos):
			var prev_p := clampi(archive_page - 1, 0, pages - 1)
			if prev_p != archive_page:
				archive_page = prev_p
				archive_reveal_t = 1.0
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if BTN_ARCHIVE_NEXT.has_point(pos):
			var next_p := clampi(archive_page + 1, 0, pages - 1)
			if next_p != archive_page:
				archive_page = next_p
				archive_reveal_t = 1.0
				if sfx != null:
					sfx.play_page_turn(1)
			return
		for i in range(ARCHIVE_PER_PAGE):
			var item_i := archive_page * ARCHIVE_PER_PAGE + i
			if item_i < items_page.size() and _archive_card_hit_rect(i).has_point(pos):
				var raw_item := str(items_page[item_i])
				if raw_item.contains("+"):
					var fusion_parts := raw_item.split("+")
					if fusion_parts.size() >= 3:
						_open_card_inspector(str(fusion_parts[2]), false)
					return
				var archive_id := _archive_item_base_id(raw_item)
				_open_card_inspector(archive_id, false)
				if raw_item.ends_with("#3"):
					inspect_preview_star = 3
				return
		return

	if phase == Phase.RELIC_PICK:
		for i in range(relic_choices.size()):
			var r := _relic_card_rect(i, relic_choices.size())
			if r.has_point(pos):
				var picked_relic := relic_choices[i]
				relics.append(picked_relic)
				_mark_discovered(picked_relic, true)
				var rname: String = CardData.RELICS[picked_relic]["name"]
				relic_choices.clear()
				hover_pick_idx = -1
				if sfx != null:
					sfx.play_ui_click()
				if pending_card_pick_after_relic:
					pending_card_pick_after_relic = false
					_enter_card_pick("获得赐福「%s」，选一张牌入库" % rname)
				else:
					_advance_to_next_wave("获得赐福「%s」，进入第 %d 波" % [rname, wave + 1])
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
					"id": chosen, "from": cr.get_center(), "to": BTN_DRAW.get_center(),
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
		if BTN_WORKSHOP_LEAVE.has_point(pos) or _top_safe_rect(BTN_WORKSHOP_BACK).has_point(pos):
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
			phase = Phase.VICTORY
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
		if win_end and _top_safe_rect(BTN_END_CALAMITY).has_point(pos):
			calamity_level += 1
			_start_new_game(selected_pact_id)
			if sfx != null:
				sfx.play_fusion()
			return
		if BTN_END_RETRY.has_point(pos):
			_clear_run_save()
			_start_new_game(selected_pact_id)
			if sfx != null:
				sfx.play_ui_click()
			return
		var hub_btn := BTN_END_HUB_WIN if win_end else BTN_END_HUB_LOSE
		if hub_btn.has_point(pos):
			_enter_world_hub()
		return

	if _top_safe_rect(BTN_CODEX).has_point(pos):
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

	if BTN_SPEED.has_point(pos):
		battle_speed = 2.0 if battle_speed < 1.5 else 1.0
		_save_meta_save()
		if sfx != null:
			sfx.play_ui_click()
		_show_toast("已切换至 2× 战斗倍速" if battle_speed > 1.5 else "已恢复 1× 常速")
		return

	if _top_safe_rect(BTN_MUTE).has_point(pos):
		if sfx != null:
			var now_muted := sfx.toggle_mute()
			_save_meta_save()
			if not now_muted:
				sfx.play_ui_click()
			_show_toast("已开启音效" if not now_muted else "已静音")
		return

	if _top_safe_rect(BTN_RESET).has_point(pos):
		menu_open = true
		if sfx != null:
			sfx.play_ui_click()
		queue_redraw()
		return

	if BTN_DRAW.has_point(pos):
		if hand.size() >= MAX_HAND:
			_show_toast("手牌已满（上限 5 张）")
			if sfx != null:
				sfx.play_deny()
		elif mana < DRAW_COST:
			_show_toast("灵气不足（抽牌需要 %d）" % DRAW_COST)
			if sfx != null:
				sfx.play_deny()
		else:
			mana -= DRAW_COST
			_draw_cards(1)
			if sfx != null:
				sfx.play_ui_click()
		return

	if BTN_WAVE.has_point(pos) and phase == Phase.PREP:
		if wave_preview_is_boss and boss_wager_resolved_wave != wave:
			boss_wager_tier = 1
			phase = Phase.BOSS_WAGER
			if sfx != null:
				sfx.play_boss_warning()
			return
		_start_wave()
		if sfx != null:
			sfx.play_ui_click()
		return

	# 战斗中的暗牌整格都是主动引爆热区。优先于手牌选中状态处理，避免玩家
	# 选中下一张牌后点击场上盖卡却被误判为再次出牌。
	var direct_battle_cell := _pos_to_cell(pos)
	if phase == Phase.BATTLE and direct_battle_cell.x >= 0 and grid_traps.has(direct_battle_cell):
		_trigger_trap(direct_battle_cell, {})
		_show_toast("主动发动盖卡！")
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

# ── Helpers ──────────────────────────────────────────────────────────────────
func _unit_dmg_mult(u: Dictionary) -> float:
	var star := _unit_star(u)
	return 1.4 if (star >= 2 and relics.has("crown")) else 1.0

func _find_target(origin: Vector2, range_px: float) -> Dictionary:
	var best: Dictionary = {}
	var best_y := -9999.0
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and e["pos"].distance_to(origin) <= range_px:
			if float(e["pos"].y) > best_y:
				best_y = float(e["pos"].y)
				best = e
	return best

func _find_nearest_excluding(origin: Vector2, max_dist: float, exclude: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for e: Dictionary in enemies:
		if bool(e["dead"]) or exclude.has(e):
			continue
		var d := origin.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best

func _find_active_boss() -> Dictionary:
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and (e["kind"] == "boss" or e["kind"] == "boss_final"):
			return e
	return {}

func _has_bg() -> bool:
	return TarotRenderer.get_tex("res://assets/ui/battle_uroad_altar_bg.png") != null

func _hud_baseline() -> float:
	return 42.0 + top_safe_lift

func _relic_hit_rect(i: int) -> Rect2:
	# 精确对齐 hud_battle_top_frame.png 右下角 5 个石雕法器方槽（0px 贴合）
	var xs: Array[float] = [478.0, 523.0, 568.0, 613.0, 657.0]
	var idx := clampi(i, 0, MAX_RELICS - 1)
	var sy := 95.0 + top_safe_lift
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
	return pos.y >= VIEW_H - HAND_CANCEL_ZONE_H

func _relic_card_rect(idx: int, total: int) -> Rect2:
	var cw := 206.0
	var ch := 342.0
	var gap := 12.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	return Rect2(start_x + float(idx) * (cw + gap), 472.0, cw, ch)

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

func _add_shake(duration: float, strength: float) -> void:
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
	_add_floater(enemy["pos"] + Vector2(rng.randf_range(-28, 28), rng.randf_range(-34, -20)), str(int(roundf(damage))), tint, size)
	if not floaters.is_empty():
		floaters[-1]["enemy"] = enemy
		floaters[-1]["pos"] = enemy_pos + Vector2.UP * 36
		floaters[-1]["vx"] *= 0.22
		floaters[-1]["vy"] = -76.0
		floaters[-1]["grav"] = 78.0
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
	_wordmark.visible = phase == Phase.TITLE and not menu_open
	var shake_off := Vector2.ZERO
	if shake_timer > 0.0:
		var elapsed := _shake_duration - shake_timer
		var envelope := pow(shake_timer / maxf(0.001, _shake_duration), 2.0)
		shake_off = Vector2(0.54 * sin(93.0 * elapsed), cos(110.0 * elapsed)) * shake_strength * envelope
	_frame_shake = shake_off
	draw_set_transform(shake_off, 0.0, Vector2.ONE)

	# 1. 背景炭灰石桌
	draw_rect(Rect2(-20, -20, VIEW_W + 40, VIEW_H + 40), CardData.COL_BG, true)
	# 奖励与事件页仅有半透明遮罩，避免透出旧棋盘上烘焙的五个空槽。
	var show_battle_surface := phase == Phase.PREP or phase == Phase.BATTLE
	var bg_tex: Texture2D = null
	if show_battle_surface:
		bg_tex = TarotRenderer.get_tex("res://assets/ui/battle_uroad_altar_bg.png")
	else:
		bg_tex = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg_tex != null:
		var bg_tint := Color(1.0, 0.99, 0.97, 1.0) if show_battle_surface else Color(1.14, 1.10, 1.05, 1.0)
		draw_texture_rect(bg_tex, Rect2(0, 0, VIEW_W, VIEW_H), false, bg_tint)
	else:
		draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	# 2. 环境动态烛火微尘（随波次演进）
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, _background_fx_particle_limit())

	# Keep the battle HUD out of title, hub and archive surfaces. It used to be
	# painted underneath every modal, which made dense text compete with cards.
	var effects_visible := show_battle_surface and not menu_open and not codex_open and codex_open_t <= 0.01 and inspect_card_id.is_empty()
	vfx.foes.sync(effects_visible, shake_off - VfxShaderLayerScript.FX_BOARD.position)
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
			race_mode.draw(self, font, hover_pos, vfx, top_safe_lift)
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
	if menu_open:
		_draw_menu_overlay()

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

func _draw_world_hub_overlay() -> void:
	var bg := TarotRenderer.get_tex("res://assets/ui/hub_silent_chamber_bg.png")
	var has_chamber_art := (bg != null)
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg_cinematic.png")
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	var theme_tints: Array[Color] = [
		Color(0.96, 0.93, 0.89, 1.0) if has_chamber_art else Color(0.56, 0.50, 0.44, 1.0),
		Color(0.76, 0.86, 1.0, 1.0) if has_chamber_art else Color(0.42, 0.48, 0.62, 1.0),
		Color(1.0, 0.72, 0.68, 1.0) if has_chamber_art else Color(0.62, 0.38, 0.36, 1.0),
	]
	var theme_glows: Array[Color] = [
		Color(0.86, 0.68, 0.34, 0.22),
		Color(0.48, 0.68, 0.92, 0.22),
		Color(0.86, 0.28, 0.24, 0.24),
	]
	var t_idx := clampi(hub_theme_idx, 0, 2)
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, theme_tints[t_idx])
	# 暗室聚光灯微压暗，保留彩窗逆光与烛火木桌细节，同时让前景立绘与按钮清晰跳出
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.016, 0.014, 0.16 if has_chamber_art else 0.42), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 26)

	# 中央 65% 活体舞台：默认「缄默庄家」无框透明立绘立于彩窗与烛火牌桌之间，可一键切换 3★ 守卫看板
	var show_uid: String = HUB_SHOWCASE_IDS[int(global_time / 14.0) % HUB_SHOWCASE_IDS.size()]
	var show_tex: Texture2D = null
	if hub_show_dealer:
		show_tex = TarotRenderer.get_tex("res://assets/ui/dealer_stage_cutout.png")
		if show_tex == null:
			show_tex = TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	else:
		show_tex = TarotRenderer.unit_texture(show_uid, 3)
	if show_tex == null:
		show_tex = TarotRenderer.unit_texture(show_uid)
	var show_codex: Dictionary = CharacterCodex.get_dossier(show_uid)
	var bob := sin(global_time * 1.25) * 3.5
	_soft_pool(Vector2(360.0, 370.0), Vector2(560.0, 620.0), theme_glows[t_idx])
	var hub_a := clampf(hub_enter_t / 0.42, 0.0, 1.0)
	var btn_u := clampf((hub_enter_t - 0.14) / 0.46, 0.0, 1.0)
	var btn_dy := (1.0 - (1.0 - pow(1.0 - btn_u, 3.0))) * 20.0
	if _hub_portrait_sprite != null and show_tex != null and not menu_open and inspect_card_id == "" and not hub_intro_open and not hub_vault_open:
		var hub_rect := Rect2(138.0, 174.0 + bob + (1.0 - hub_a) * 14.0, 444.0, 540.0) if hub_show_dealer else Rect2(174.0, 152.0 + bob + (1.0 - hub_a) * 14.0, 372.0, 520.0)
		CardShowcase.configure_portrait_sprite(_hub_portrait_sprite, show_tex, hub_rect, _hub_shader_mat, global_time, CardData.COL_GOLD_BRIGHT, true)
		_hub_portrait_sprite.modulate = Color(1.0, 1.0, 1.0, hub_a)
		_hub_portrait_sprite.visible = true
	elif _hub_portrait_sprite != null:
		_hub_portrait_sprite.visible = false

	# 顶部与底部柔和暗影承托（完整露出木桌牌阵，仅压暗底部前景文字/按钮区）
	var clear := Color(TarotRenderer.DS_OBSIDIAN, 0.0)
	var top_shade := Color(TarotRenderer.DS_OBSIDIAN, 0.86)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(VIEW_W, 0), Vector2(VIEW_W, 118), Vector2(0, 118)]), PackedColorArray([top_shade, top_shade, clear, clear]))
	draw_line(Vector2(0.0, 102.0 + top_safe_lift), Vector2(VIEW_W, 102.0 + top_safe_lift), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.24), 1.0)
	var bot_shade := Color(TarotRenderer.DS_OBSIDIAN, 0.84)
	draw_polygon(PackedVector2Array([Vector2(0, 820), Vector2(VIEW_W, 820), Vector2(VIEW_W, VIEW_H), Vector2(0, VIEW_H)]), PackedColorArray([clear, clear, bot_shade, bot_shade]))

	# 左上主城品牌铭牌（点击可返回标题页，复用 BTN_HUB_BACK 热区）
	var brand_x := 28.0
	var top_off := top_safe_lift
	var hub_black_f := TarotRenderer.font_display_black()
	var hub_bold_f := TarotRenderer.font_display_bold()
	var hub_latin_f := TarotRenderer.font_latin_caps()
	draw_string(font, Vector2(brand_x, 36.0 + top_off), "灰雾之上：第零牌局", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, TarotRenderer.DS_MUTED)
	draw_string_outline(hub_black_f, Vector2(brand_x, 73.0 + top_off), "缄默密室", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 4, Color(0.03, 0.02, 0.015, 0.92))
	draw_string(hub_black_f, Vector2(brand_x, 73.0 + top_off), "缄默密室", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, TarotRenderer.DS_GILDED_TEXT)
	draw_string(hub_latin_f, Vector2(brand_x, 95.0 + top_off), "THE SILENT CHAMBER", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.78))

	# 右上紧凑三资源胶囊（圆角半透明深曜石胶囊 + 细鎏金/猩红描边）
	var pill_y := 28.0 + top_off
	var cal_roman: Array[String] = ["0阶", "I阶", "II阶", "III阶", "IV阶", "V阶"]
	var cal_str := cal_roman[clampi(calamity_level, 0, cal_roman.size() - 1)]
	var pill_bg := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.78)
	var pill_rim := Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.54)

	var dust_pill := Rect2(290.0, pill_y, 106.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, dust_pill, pill_bg, pill_rim, 1.2, 0.96)
	draw_circle(Vector2(dust_pill.position.x + 17.0, dust_pill.get_center().y), 7.5, Color(0.20, 0.24, 0.34, 0.95))
	draw_arc(Vector2(dust_pill.position.x + 17.0, dust_pill.get_center().y), 7.5, 0.0, TAU, 16, TarotRenderer.DS_GILDED, 1.2)
	TarotRenderer.draw_icon_star(self, Vector2(dust_pill.position.x + 17.0, dust_pill.get_center().y), 4.8, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_fit(self, hub_bold_f, Vector2(dust_pill.get_center().x + 10.0, dust_pill.get_center().y), "%d" % stardust, 66.0, 14, TarotRenderer.DS_INK_LIGHT, 11, 0.5)

	var race_pill := Rect2(404.0, pill_y, 96.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, race_pill, pill_bg, pill_rim, 1.2, 0.96)
	TarotRenderer.draw_diamond(self, Vector2(race_pill.position.x + 17.0, race_pill.get_center().y), 7.2, TarotRenderer.DS_ARCANA_PURPLE)
	TarotRenderer.draw_diamond(self, Vector2(race_pill.position.x + 17.0, race_pill.get_center().y), 3.6, Color(0.86, 0.76, 1.0, 0.95))
	var race_txt := "%d胜" % race_wins if race_matches > 0 else "%d波" % highest_wave
	TarotRenderer.draw_text_fit(self, hub_bold_f, Vector2(race_pill.get_center().x + 9.0, race_pill.get_center().y), race_txt, 58.0, 14, TarotRenderer.DS_INK_LIGHT, 11, 0.5)

	var cal_pill := Rect2(508.0, pill_y, 112.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, cal_pill, pill_bg, Color(TarotRenderer.DS_WAX.r, TarotRenderer.DS_WAX.g, TarotRenderer.DS_WAX.b, 0.78) if calamity_level > 0 else pill_rim, 1.2, 0.96)
	draw_circle(Vector2(cal_pill.position.x + 17.0, cal_pill.get_center().y), 6.2, Color(TarotRenderer.DS_WAX.r, TarotRenderer.DS_WAX.g, TarotRenderer.DS_WAX.b, 0.92))
	TarotRenderer.draw_diamond(self, Vector2(cal_pill.position.x + 17.0, cal_pill.get_center().y), 3.2, Color(0.10, 0.04, 0.04, 0.96))
	TarotRenderer.draw_text_fit(self, hub_bold_f, Vector2(cal_pill.get_center().x + 10.0, cal_pill.get_center().y), "厄兆: %s" % cal_str, 74.0, 13, TarotRenderer.DS_INK_LIGHT if calamity_level == 0 else TarotRenderer.DS_WAX_TEXT, 10, 0.5)

	TarotRenderer.draw_tool_icon(self, _top_safe_rect(BTN_HUB_TOP_MENU), "gear", false, 0.92)
	_draw_audio_icon(BTN_HUB_TOP_MUTE, 0.62)

	# 无框双行烟雾低语（精准落于木桌前裙板处，移除横条与冗余副标）
	var off_btn := Vector2(0.0, btn_dy)
	var whisper_alpha := hub_a * (0.90 + 0.10 * sin(global_time * 1.8))
	var line1 := "「迷雾漫过，第零牌局已至。"
	var line2 := "你，准备好揭牌了吗？」"
	if not hub_show_dealer:
		var dl := str(show_codex.get("deploy_line", "牌桌已为你留座，执牌人。"))
		var wrapped := TarotRenderer.wrap_cn_text(font, "「%s」" % dl, 21, 520.0)
		line1 = wrapped[0] if wrapped.size() > 0 else "「执牌人，请入座。」"
		line2 = wrapped[1] if wrapped.size() > 1 else ""
	TarotRenderer.draw_text_outlined(self, font, Vector2(360.0, 892.0 + btn_dy * 0.25), line1, 22, Color(TarotRenderer.DS_PARCHMENT.r, TarotRenderer.DS_PARCHMENT.g, TarotRenderer.DS_PARCHMENT.b, whisper_alpha), Color(0.02, 0.015, 0.012, 0.95), 1.6)
	if line2 != "":
		TarotRenderer.draw_text_outlined(self, font, Vector2(360.0, 926.0 + btn_dy * 0.25), line2, 22, Color(TarotRenderer.DS_PARCHMENT.r, TarotRenderer.DS_PARCHMENT.g, TarotRenderer.DS_PARCHMENT.b, whisper_alpha), Color(0.02, 0.015, 0.012, 0.95), 1.6)

	# 左右对称深曜石斜切次级牌（左：牌组契约；右：切换守卫 / 切回庄家）
	var left_tab := Rect2(BTN_HUB_CHAPTER_SCROLL.position + off_btn, BTN_HUB_CHAPTER_SCROLL.size)
	var lt_pts := PackedVector2Array([
		left_tab.position,
		Vector2(left_tab.end.x - 16.0, left_tab.position.y),
		Vector2(left_tab.end.x, left_tab.get_center().y),
		Vector2(left_tab.end.x - 16.0, left_tab.end.y),
		Vector2(left_tab.position.x, left_tab.end.y),
	])
	draw_colored_polygon(lt_pts, Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.92 * hub_a))
	draw_polyline(lt_pts, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.72 * hub_a), 1.4, true)
	TarotRenderer.draw_text_fit(self, hub_bold_f, left_tab.get_center() + Vector2(-4.0, 0.0), "牌组契约", left_tab.size.x - 24.0, 16, Color(TarotRenderer.DS_INK_LIGHT.r, TarotRenderer.DS_INK_LIGHT.g, TarotRenderer.DS_INK_LIGHT.b, hub_a), 12, 0.5)

	var right_tab := Rect2(BTN_HUB_STAGE_SWAP.position + off_btn, BTN_HUB_STAGE_SWAP.size)
	var rt_pts := PackedVector2Array([
		Vector2(right_tab.end.x, right_tab.position.y),
		Vector2(right_tab.position.x + 16.0, right_tab.position.y),
		Vector2(right_tab.position.x, right_tab.get_center().y),
		Vector2(right_tab.position.x + 16.0, right_tab.end.y),
		right_tab.end,
	])
	draw_colored_polygon(rt_pts, Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.92 * hub_a))
	draw_polyline(rt_pts, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.72 * hub_a), 1.4, true)
	TarotRenderer.draw_text_fit(self, hub_bold_f, right_tab.get_center() + Vector2(4.0, 0.0), "切换守卫" if hub_show_dealer else "切回庄家", right_tab.size.x - 24.0, 16, Color(TarotRenderer.DS_INK_LIGHT.r, TarotRenderer.DS_INK_LIGHT.g, TarotRenderer.DS_INK_LIGHT.b, hub_a), 12, 0.5)

	# 黄金拇指区大号撕裂羊皮主 CTA（单枚大红火漆印在左上压角 + 厚重深墨大字 + 英文副标）
	var table_label := "续局 · 第 %d 波" % resume_wave if resume_available else "开启第零牌局"
	var table_r := Rect2(BTN_HUB_TABLE.position + off_btn, BTN_HUB_TABLE.size)
	TarotRenderer.draw_torn_strip_button(self, table_r, font, table_label, 38, "crimson", true, 0.56 + 0.30 * sin(global_time * 3.0), hub_a, "left", "START THE ZERO HAND")
	if resume_available:
		TarotRenderer.draw_torn_strip_button(self, Rect2(BTN_HUB_NEW.position + off_btn, BTN_HUB_NEW.size), font, "重 开 新 牌 局", 15, "parchment", true, 0.0, hub_a)

	# 密藏抽屉浮层（在底部导航栏之下渲染）
	if hub_vault_open:
		_draw_hub_vault_drawer()

	# 底部五槽拇指导航栏（密藏 / 牌典 / 牌局 / 竞速 / 残章）
	var nav_badges := ["" if hub_daily_claimed else "1", "", "", "", ""]
	TarotRenderer.draw_hub_nav_bar(self, font, 0 if hub_vault_open else 2, VIEW_W, VIEW_H - bottom_safe_lift, global_time, nav_badges)


func _draw_hub_vault_drawer() -> void:
	draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), Color(0.015, 0.011, 0.009, 0.74), true)
	var box := Rect2(56.0, 290.0, 608.0, 730.0)
	TarotRenderer.draw_ornate_panel(self, box, Color(0.13, 0.095, 0.068, 0.98), Color(0.055, 0.040, 0.028, 0.99), CardData.COL_GOLD_FX, true)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W * 0.5, box.position.y), 16.0)
	_txt_center(Vector2(VIEW_W * 0.5, box.position.y + 52.0), "缄 默 密 藏", 28, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(box.position.x + 90.0, box.end.x - 90.0, box.position.y + 80.0, 0.62, true)
	_txt_center(Vector2(VIEW_W * 0.5, box.position.y + 112.0), "每日烛火馈赠 · 密室氛围 · 誓约捷径", 15, CardData.COL_IVORY_LIGHT)

	# 每日烛火馈赠
	var gift_lbl := "今日已领取烛火馈赠" if hub_daily_claimed else "领取今日烛火馈赠  （+30 星屑）"
	TarotRenderer.draw_torn_strip_button(self, BTN_HUB_VAULT_GIFT, font, gift_lbl, 19, "gold" if not hub_daily_claimed else "parchment", not hub_daily_claimed, 0.6 if not hub_daily_claimed else 0.0)

	# 密室氛围三选一
	_txt_center(Vector2(VIEW_W * 0.5, 588.0), "密 室 光 影 氛 围", 17, CardData.COL_GOLD_BRIGHT)
	var t_names: Array[String] = ["黑曜烛火", "深渊银月", "绯红蚀日"]
	var t_swatches: Array[Color] = [Color(0.84, 0.64, 0.30, 1.0), Color(0.46, 0.68, 0.92, 1.0), Color(0.84, 0.24, 0.22, 1.0)]
	for ti in range(3):
		var tr := Rect2(92.0 + float(ti) * 184.0, 624.0, 168.0, 108.0)
		var sel := (hub_theme_idx == ti)
		TarotRenderer.draw_ui_panel(self, tr, Color(0.16, 0.12, 0.08, 0.95) if sel else Color(0.08, 0.065, 0.05, 0.90), CardData.COL_GOLD_BRIGHT if sel else CardData.COL_BRASS_DARK, 0.98, sel)
		draw_circle(Vector2(tr.get_center().x, tr.position.y + 38.0), 16.0, t_swatches[ti])
		draw_arc(Vector2(tr.get_center().x, tr.position.y + 38.0), 18.0, 0.0, TAU, 24, CardData.COL_GOLD_BRIGHT if sel else CardData.COL_BRASS, 1.8)
		TarotRenderer.draw_text_fit(self, font, Vector2(tr.get_center().x, tr.end.y - 24.0), t_names[ti], tr.size.x - 16.0, 15, CardData.COL_GOLD_BRIGHT if sel else CardData.COL_IVORY_LIGHT, 12, 0.8)

	# 初始契约捷径
	TarotRenderer.draw_torn_strip_button(self, Rect2(110.0, 774.0, 500.0, 66.0), font, "预览并缔结初始契约", 18, "gold", true, 0.25)
	TarotRenderer.draw_torn_strip_button(self, BTN_HUB_VAULT_CLOSE, font, "收 起 密 藏", 18, "parchment", true)

func _draw_hub_intro_modal() -> void:
	draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), Color(0.015, 0.011, 0.009, 0.78), true)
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


func _draw_chronicle_overlay() -> void:
	# 13_chronicle_and_hub_vault.png — 缄默残章线索板（85/15 黑曜皮面典籍 × 侦探红线与羊皮纸拼贴）
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.055, 0.058, 0.064, 1.0), true)
	var board_r := Rect2(18.0, 92.0, VIEW_W - 36.0, VIEW_H - 216.0)
	draw_rect(board_r, Color(0.088, 0.092, 0.098, 1.0), true)
	draw_rect(board_r, Color(0.46, 0.36, 0.21, 0.72), false, 2.2)
	draw_rect(board_r.grow(-7.0), Color(0.32, 0.25, 0.15, 0.45), false, 1.1)

	# 顶部状态条 + 返回 / 重演序章
	TarotRenderer.draw_tool_icon(self, _top_safe_rect(BTN_CHRONICLE_BACK), "back")
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_CHRONICLE_REPLAY), font, "重演序章", 14, "gold", true)
	# 中央小徽章条
	var top_pill := Rect2(204.0, 26.0 + top_safe_lift, 268.0, 38.0)
	draw_rect(top_pill, Color(0.09, 0.08, 0.07, 0.92), true)
	draw_rect(top_pill, Color(0.54, 0.43, 0.25, 0.72), false, 1.4)
	_txt_center(top_pill.get_center(), "破译残卷  %d / 4   ·   星屑 %d" % [unlocked_notes.size(), stardust], 14, CardData.COL_IVORY_LIGHT)

	# 拼贴标题栏：缄默残章 · CHRONICLE
	var title_bg := Rect2(64.0, 110.0, VIEW_W - 128.0, 56.0)
	draw_rect(title_bg, Color(0.90, 0.85, 0.74, 0.94), true)
	draw_rect(title_bg, Color(0.28, 0.22, 0.14, 0.85), false, 1.8)
	draw_rect(Rect2(198.0, 113.0, 118.0, 50.0), Color(0.46, 0.11, 0.13, 0.95), true)
	_txt_center(Vector2(132.0, 138.0), "缄 默", 30, Color(0.11, 0.09, 0.07, 1.0))
	_txt_center(Vector2(257.0, 138.0), "残 章", 30, Color(0.95, 0.90, 0.80, 1.0))
	_txt_center(Vector2(476.0, 138.0), "· CHRONICLE", 26, Color(0.12, 0.10, 0.08, 1.0))
	_txt_center(Vector2(VIEW_W * 0.5, 180.0), "MYSTERY CHRONICLE // LORE BOARD", 12, Color(0.76, 0.68, 0.52, 0.85))

	# 克制双页签（三幕线索板 / 庄家手记）
	var tab_a := Rect2(106.0, 196.0, 242.0, 40.0)
	var tab_b := Rect2(372.0, 196.0, 242.0, 40.0)
	TarotRenderer.draw_ornate_button(self, tab_a, font, "三幕线索板", 15, "gold" if chronicle_page == 0 else "slate", true)
	TarotRenderer.draw_ornate_button(self, tab_b, font, "庄家手记 (%d/4)" % unlocked_notes.size(), 15, "gold" if chronicle_page == 1 else "slate", true)

	if chronicle_page == 0:
		# 红线侦探线索网（先画暗红棉线，再画钉住的章节拍立得）
		var p_tl := Vector2(28.0, 392.0)
		var p_c1 := Vector2(196.0, 272.0)
		var p_c2 := Vector2(522.0, 412.0)
		var p_c3 := Vector2(360.0, 742.0)
		var p_mid := Vector2(218.0, 622.0)
		var p_tr := Vector2(506.0, 258.0)
		var yarn_col := Color(0.62, 0.14, 0.14, 0.88)
		var yarn_sh := Color(0.0, 0.0, 0.0, 0.45)
		for seg in [[p_tl, p_c1], [p_c1, p_tr], [p_tr, p_c2], [p_c1, p_c2], [p_c1, p_mid], [p_mid, p_c2], [p_mid, p_c3], [p_c2, p_c3], [Vector2(98.0, 668.0), p_c3]]:
			draw_line(seg[0] + Vector2(0, 3), seg[1] + Vector2(0, 3), yarn_sh, 3.2)
			draw_line(seg[0], seg[1], yarn_col, 2.4)

		# 零散贴纸 1：右上「谁在操控牌局？」
		draw_set_transform(Vector2(516.0, 314.0), 0.035, Vector2.ONE)
		draw_rect(Rect2(-148.0, -24.0, 296.0, 48.0), Color(0.89, 0.83, 0.72, 0.96), true)
		draw_rect(Rect2(-148.0, -24.0, 296.0, 48.0), Color(0.32, 0.25, 0.16, 0.65), false, 1.2)
		_txt_center(Vector2(-32.0, 0.0), "谁在操控", 21, Color(0.12, 0.10, 0.08, 1.0))
		_txt_center(Vector2(76.0, 0.0), "牌局？", 23, Color(0.56, 0.11, 0.12, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 零散贴纸 2：中左「失名者的记忆」
		draw_set_transform(Vector2(204.0, 666.0), -0.05, Vector2.ONE)
		draw_rect(Rect2(-118.0, -22.0, 236.0, 44.0), Color(0.88, 0.82, 0.71, 0.95), true)
		draw_rect(Rect2(-118.0, -22.0, 236.0, 44.0), Color(0.32, 0.25, 0.16, 0.65), false, 1.2)
		_txt_center(Vector2(0.0, 0.0), "失名者的记忆", 20, Color(0.14, 0.11, 0.09, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 章节卡片 1（左上倾斜）：第一章 · 钟楼灰雾
		draw_set_transform(Vector2(196.0, 424.0), -0.055, Vector2.ONE)
		var c1_r := Rect2(-118.0, -156.0, 236.0, 312.0)
		draw_rect(c1_r.grow(5.0), Color(0.0, 0.0, 0.0, 0.48), true)
		draw_rect(c1_r, Color(0.88, 0.83, 0.72, 0.98), true)
		var art1_r := Rect2(-104.0, -142.0, 208.0, 224.0)
		var tex1 := TarotRenderer.get_tex("res://assets/ui/title_splash_bg.png")
		if tex1 != null:
			TarotRenderer.draw_tex_aspect_fill(self, tex1, art1_r, Color(0.92, 0.94, 0.96, 1.0), 0.35, 1.05)
		else:
			draw_rect(art1_r, Color(0.12, 0.14, 0.16, 1.0), true)
		draw_rect(art1_r, Color(0.24, 0.20, 0.16, 0.85), false, 1.6)
		_txt_center(Vector2(0.0, 118.0), "第一章 · 钟楼灰雾", 19, Color(0.12, 0.10, 0.08, 1.0))
		# 绯红火漆印「已破译」
		TarotRenderer.draw_wax_seal(self, Vector2(96.0, 62.0), 34.0)
		_txt_center(Vector2(96.0, 60.0), "已破译", 14, Color(0.98, 0.90, 0.78, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 章节卡片 2（中右倾斜）：第二章 · 逆时星官
		draw_set_transform(Vector2(522.0, 568.0), 0.065, Vector2.ONE)
		var c2_r := Rect2(-118.0, -156.0, 236.0, 312.0)
		draw_rect(c2_r.grow(5.0), Color(0.0, 0.0, 0.0, 0.48), true)
		draw_rect(c2_r, Color(0.88, 0.83, 0.72, 0.98), true)
		var art2_r := Rect2(-104.0, -142.0, 208.0, 224.0)
		var tex2 := TarotRenderer.get_tex("res://assets/ui/boss_eclipse_card.png")
		if tex2 != null:
			TarotRenderer.draw_tex_aspect_fill(self, tex2, art2_r, Color(0.95, 0.92, 0.88, 1.0), 0.28, 1.06)
		else:
			draw_rect(art2_r, Color(0.10, 0.11, 0.14, 1.0), true)
		draw_rect(art2_r, Color(0.24, 0.20, 0.16, 0.85), false, 1.6)
		_txt_center(Vector2(0.0, 118.0), "第二章 · 逆时星官", 19, Color(0.12, 0.10, 0.08, 1.0))
		# 克制古金羊皮胶带标签「线索 3/3」（杜绝荧光酸绿）
		var tape_r := Rect2(-44.0, 42.0, 146.0, 38.0)
		draw_rect(tape_r, Color(0.84, 0.73, 0.48, 0.96), true)
		draw_rect(tape_r, Color(0.36, 0.27, 0.14, 0.85), false, 1.5)
		_txt_center(tape_r.get_center(), "线索 %d/3" % mini(3, maxi(1, unlocked_notes.size())), 18, Color(0.12, 0.09, 0.06, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 章节卡片 3（下方居中封印）：终章 · 第零真相
		draw_set_transform(Vector2(360.0, 892.0), -0.02, Vector2.ONE)
		var c3_r := Rect2(-124.0, -152.0, 248.0, 304.0)
		draw_rect(c3_r.grow(5.0), Color(0.0, 0.0, 0.0, 0.56), true)
		draw_rect(c3_r, Color(0.56, 0.52, 0.45, 0.95), true)
		var art3_r := Rect2(-110.0, -138.0, 220.0, 220.0)
		draw_rect(art3_r, Color(0.08, 0.08, 0.09, 1.0), true)
		var tex3 := TarotRenderer.get_tex("res://assets/ui/boss_wager_bg.png")
		if tex3 != null:
			TarotRenderer.draw_tex_aspect_fill(self, tex3, art3_r, Color(0.36, 0.34, 0.32, 0.85), 0.35, 1.05)
		# 交叉铁链 + 古铜挂锁
		draw_line(art3_r.position + Vector2(6, 10), art3_r.end - Vector2(6, 10), Color(0.34, 0.29, 0.24, 0.95), 7.0)
		draw_line(Vector2(art3_r.end.x - 6, art3_r.position.y + 10), Vector2(art3_r.position.x + 6, art3_r.end.y - 10), Color(0.34, 0.29, 0.24, 0.95), 7.0)
		var lk_c := Vector2(0.0, -28.0)
		draw_arc(lk_c + Vector2(0.0, -16.0), 16.0, PI, TAU, 16, Color(0.76, 0.62, 0.36, 0.96), 4.5)
		draw_rect(Rect2(lk_c.x - 22.0, lk_c.y - 16.0, 44.0, 38.0), Color(0.58, 0.46, 0.26, 0.98), true)
		draw_rect(Rect2(lk_c.x - 22.0, lk_c.y - 16.0, 44.0, 38.0), Color(0.22, 0.16, 0.09, 0.95), false, 2.0)
		draw_circle(lk_c + Vector2(0.0, 2.0), 5.0, Color(0.10, 0.08, 0.06, 1.0))
		# 封印条件羊皮条
		var req_r := Rect2(-98.0, 44.0, 224.0, 36.0)
		draw_rect(req_r, Color(0.90, 0.85, 0.75, 0.96), true)
		draw_rect(req_r, Color(0.28, 0.22, 0.14, 0.75), false, 1.2)
		_txt_center(req_r.get_center(), "需通关灾厄 III 阶", 17, Color(0.48, 0.10, 0.11, 1.0))
		_txt_center(Vector2(0.0, 118.0), "终章 · 第零真相", 19, Color(0.10, 0.08, 0.07, 1.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 黄铜图钉
		for pin_p in [p_c1, p_c2, p_c3, p_mid, p_tr]:
			draw_circle(pin_p + Vector2(0, 2), 7.0, Color(0.0, 0.0, 0.0, 0.55))
			draw_circle(pin_p, 6.5, Color(0.76, 0.60, 0.32, 1.0))
			draw_circle(pin_p - Vector2(1.5, 1.5), 2.2, Color(0.96, 0.88, 0.68, 0.90))
	else:
		# 庄家手记 · 残卷录（4 份钉在黑曜板上的羊皮密档）
		var boss_keys: Array = CardData.BOSS_INTRO_STORY.keys()
		boss_keys.sort()
		var note_romans: Array[String] = ["I", "II", "III", "IV"]
		for i in range(boss_keys.size()):
			var boss_wave := int(boss_keys[i])
			var story: Dictionary = CardData.BOSS_INTRO_STORY[boss_keys[i]]
			var y := 274.0 + float(i) * 196.0
			var row := Rect2(54.0, y, VIEW_W - 108.0, 168.0)
			var note_id := str(story.get("note", ""))
			var unlocked := unlocked_notes.has(note_id)
			var r_badge: String = note_romans[mini(i, note_romans.size() - 1)]
			if unlocked:
				draw_rect(row.grow(4.0), Color(0.0, 0.0, 0.0, 0.45), true)
				draw_rect(row, Color(0.88, 0.82, 0.70, 0.96), true)
				draw_rect(row, Color(0.46, 0.35, 0.20, 0.85), false, 1.8)
				TarotRenderer.draw_wax_seal(self, Vector2(row.position.x + 36.0, row.get_center().y), 22.0)
				_txt_center(Vector2(row.position.x + 36.0, row.get_center().y), r_badge, 16, Color(0.98, 0.90, 0.78, 1.0))
				_txt_fit(Vector2(row.position.x + 320.0, row.position.y + 44.0), "第 %d 波 · %s" % [boss_wave, str(story.get("boss", "守关妖王"))], 460.0, 20, Color(0.14, 0.10, 0.07, 1.0), 14)
				_draw_wrapped_lines(row.position.x + 320.0, row.position.y + 88.0, "%s  %s" % [note_id, str(story.get("quote", ""))], 24, 24.0, 15, Color(0.24, 0.19, 0.14, 0.95))
			else:
				draw_rect(row, Color(0.12, 0.12, 0.13, 0.94), true)
				draw_rect(row, Color(0.44, 0.35, 0.21, 0.65), false, 1.6)
				_txt_center(Vector2(row.get_center().x, row.position.y + 56.0), "残卷封印 · 第 %d 波妖王" % boss_wave, 19, CardData.COL_GOLD_BRIGHT)
				_txt_center(Vector2(row.get_center().x, row.position.y + 106.0), "击败第 %d 波守关妖王即可撕开绯红火漆" % boss_wave, 14, Color(0.74, 0.68, 0.58, 0.82))

	if grimoire_fx != null:
		grimoire_fx.draw_page_flip_fx(self, CHRONICLE_BOOK_RECT)

	# 底部五槽主城导航栏（高亮第 5 槽「残章」）
	TarotRenderer.draw_hub_nav_bar(self, font, 4, VIEW_W, VIEW_H - bottom_safe_lift, global_time)

func _draw_menu_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.01, 0.008, 0.006, 0.78), true)
	var modal_tex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if modal_tex != null:
		draw_texture_rect(modal_tex, MENU_RECT, false)
	else:
		TarotRenderer.draw_ornate_panel(self, MENU_RECT, Color(0.08, 0.06, 0.045, 0.98), Color(0.025, 0.018, 0.012, 0.98), CardData.COL_GOLD_FX, true)
	_txt_center(Vector2(VIEW_W * 0.5, 348.0), "系 统 菜 单", 32, CardData.COL_GOLD_BRIGHT)
	var muted := sfx != null and sfx.is_muted()
	var haptic := sfx == null or sfx.is_haptics_enabled()
	TarotRenderer.draw_ornate_button(self, BTN_MENU_MUTE, font, "音效 · " + ("关" if muted else "开"), 16, "crimson" if muted else "gold", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_HAPTIC, font, "触觉 · " + ("开" if haptic else "关"), 16, "gold" if haptic else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_SPEED, font, "倍速  " + ("2×" if battle_speed > 1.5 else "1×"), 16, "gold" if battle_speed > 1.5 else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_SAVE_HOME, font, "保存并返回钟楼" if phase != Phase.WORLD_HUB else "返回钟楼", 20, "gold", true)
	var restart_label := "确认放弃当前牌局？" if confirm_new_game else "重新开局"
	TarotRenderer.draw_ornate_button(self, BTN_MENU_RESTART, font, restart_label, 19, "crimson" if confirm_new_game else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_CLOSE, font, "返回大厅" if phase == Phase.WORLD_HUB else "继续对局", 23, "crimson", true)

func _draw_battle_header() -> void:
	# 1:1 哥特教堂石雕浮雕顶部 HUD（双石像鬼尖拱 + 圣心 + 紫金灵晶 + 5 槽石雕法器匣）
	var top_off := top_safe_lift
	var c_top := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.78)
	var c_end := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.0)
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(VIEW_W, 0), Vector2(VIEW_W, 130.0 + top_off), Vector2(0, 130.0 + top_off)]),
		PackedColorArray([c_top, c_top, c_end, c_end])
	)
	var hud_tex := TarotRenderer.get_tex("res://assets/ui/hud_battle_top_frame.png")
	if hud_tex != null:
		draw_texture_rect(hud_tex, Rect2(0.0, top_off, VIEW_W, TOP_HUD_H), false, Color(1.0, 1.0, 1.0, 1.0))
	else:
		# 缺失贴图时的兜底矢量框架
		draw_rect(Rect2(0.0, 0.0, VIEW_W, 92.0 + top_off), Color(TarotRenderer.DS_OBSIDIAN, 0.94), true)
		draw_line(Vector2(0.0, 68.0 + top_off), Vector2(VIEW_W, 68.0 + top_off), TarotRenderer.DS_GILDED, 1.4)

	# 中央双石像鬼尖拱空白牌匾文字（0px 对齐石雕内窗）
	var wave_cn := "第 %d/%d 波" % [wave, MAX_WAVES]
	var phase_cn := "备战" if phase == Phase.PREP else "交战"
	var wave_en := "WAVE %02d/%02d · %s" % [wave, MAX_WAVES, phase_cn]
	TarotRenderer.draw_text_heavy_fit(self, TarotRenderer.font_display_bold(), Vector2(360.0, 74.0 + top_off), wave_cn, 146.0, 22, TarotRenderer.DS_INK_LIGHT, 15, 0.0)
	TarotRenderer.draw_text_fit(self, TarotRenderer.font_latin_caps(), Vector2(360.0, 99.0 + top_off), wave_en, 150.0, 10, TarotRenderer.DS_GILDED_TEXT, 8, 0.35)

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
	TarotRenderer.draw_tool_icon(self, _top_safe_rect(rect), "muted" if sfx != null and sfx.is_muted() else "sound", false, alpha)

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
	var top_off := top_safe_lift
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
	var hp_r := Rect2(75.0, 42.0 + top_off, 166.0, 15.0)
	if hp <= MAX_HP * 0.35:
		_soft_pool(hp_r.get_center(), Vector2(180, 48), Color(TarotRenderer.DS_WAX_BRIGHT, 0.28 + 0.10 * sin(global_time * 4.0)))
	draw_string_outline(hud_bold_f, Vector2(88.0, 32.0 + top_off), "道心 %d/%d" % [hp, MAX_HP], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0.02, 0.015, 0.015, 0.95))
	draw_string(hud_bold_f, Vector2(88.0, 32.0 + top_off), "道心 %d/%d" % [hp, MAX_HP], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, TarotRenderer.DS_INK_LIGHT)
	var hp_ratio := clampf(float(hp) / maxf(1.0, float(MAX_HP)), 0.0, 1.0)
	var tr_ratio := clampf(hp_display / maxf(1.0, float(MAX_HP)), hp_ratio, 1.0)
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

	# 4. 八芒星框旁紧凑星屑微标 + 3 颗立体石雕圆钮
	var dust_mini := Rect2(90.0, 106.0 + top_off, 72.0, 24.0)
	TarotRenderer.draw_sleek_pill(self, dust_mini, Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.62), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.36), 0.92)
	TarotRenderer.draw_icon_star(self, Vector2(dust_mini.position.x + 14.0, dust_mini.get_center().y), 5.0, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_fit(self, hud_bold_f, Vector2(dust_mini.get_center().x + 8.0, dust_mini.get_center().y), str(stardust), 40.0, 13, TarotRenderer.DS_INK_LIGHT, 10, 0.4)

	_draw_round_tool_btn(_top_safe_rect(BTN_RESET), "gear", false, 0.88)
	_draw_round_tool_btn(_top_safe_rect(BTN_CODEX), "book", codex_open, 0.88)
	_draw_round_tool_btn(_top_safe_rect(BTN_MUTE), "muted" if sfx != null and sfx.is_muted() else "sound", false, 0.88)

func _boss_title() -> String:
	return str(CardData.BOSS_INTRO_STORY.get(wave, {}).get("boss", "守关妖王"))

func _draw_info_banner() -> void:
	var boss := _find_active_boss()
	if not boss.is_empty():
		var b_max := maxf(1.0, float(boss["max_hp"]))
		var b_trail := float(boss.get("hp_trail", boss["hp"])) / b_max
		TarotRenderer.draw_ornate_hp_bar(self, font, BOSS_BAR, ceili(boss["hp"]), int(boss["max_hp"]), _boss_title(), b_trail, global_time)
		return
	if vfx != null and (not vfx.ult_cutins.is_empty() or not vfx.banners.is_empty()):
		return
	var tut := _get_tutorial_guide_info()
	if not tut.is_empty():
		TarotRenderer.draw_smoke_whisper(self, font, Vector2(360, 150), str(tut["tip"]), 18, 0.96, 360.0)
		TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_TUT_SKIP), font, "跳过指引", 14, "slate", true)
	elif toast_timer > 0.0 and toast_text != "" and not is_dragging:
		TarotRenderer.draw_smoke_whisper(self, font, Vector2(360, 152), toast_text, 16, smoothstep(0.0, 0.32, toast_timer), 560.0)

func _relic_status(rid: String) -> String:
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
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell):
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

			# 选中/拖拽时的分区落格高亮（守卫仅亮内坛，暗牌仅亮外道）
			if selected_hand_idx >= 0:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = _is_altar_cell(cell) and ((not grid_units.has(cell)) or _unit_star(grid_units[cell]) <= 2)
				elif sel_type == CardData.CardType.TRAP:
					valid = _is_road_cell(cell) and not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				elif sel_type == CardData.CardType.WEAPON:
					valid = grid_units.has(cell) and (grid_units[cell].get("weapons", []) as Array).size() < CardData.MAX_EQUIP_WEAPONS
				if valid:
					var is_hover_drop := hover_cell == cell or (is_dragging and _pick_board_cell(drag_pos, drag_hand_idx) == cell)
					var drop_a := 0.24 if is_hover_drop else 0.035
					var drop_col := CardData.COL_WAX_LIGHT if sel_type == CardData.CardType.TRAP else (CardData.COL_POISON if sel_type == CardData.CardType.WEAPON else CardData.COL_GOLD_FX)
					draw_colored_polygon(draw_quad, Color(drop_col.r, drop_col.g, drop_col.b, drop_a))
					draw_polyline(PackedVector2Array([draw_quad[0], draw_quad[1], draw_quad[2], draw_quad[3], draw_quad[0]]), Color(drop_col.r, drop_col.g, drop_col.b, 0.85 if is_hover_drop else 0.22), 2.4 if is_hover_drop else 1.0)

	# 绘制内核 3×5 黑曜祭坛鎏金边框（仅在无高精底图时绘制粗框，有底图时保留原画浮雕金边）
	if not has_uroad_art:
		var tl_q := _cell_quad(Vector2i(1, 0), 1.0)
		var tr_q := _cell_quad(Vector2i(3, 0), 1.0)
		var br_q := _cell_quad(Vector2i(3, 4), 1.0)
		var bl_q := _cell_quad(Vector2i(1, 4), 1.0)
		var altar_border := PackedVector2Array([tl_q[0], tr_q[1], br_q[2], bl_q[3], tl_q[0]])
		draw_polyline(altar_border, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72), 2.6, true)

	# U 形妖道猩红符文微光流向（备战期更清晰，交战期收敛为幽光）
	var path_a := 0.46 if phase == Phase.PREP else 0.22
	for ri in range(U_ROAD_CELLS.size() - 1):
		var p_a := _cell_center(U_ROAD_CELLS[ri])
		var p_b := _cell_center(U_ROAD_CELLS[ri + 1])
		var mid := p_a.lerp(p_b, 0.5)
		var dir := (p_b - p_a).normalized()
		var perp := Vector2(-dir.y, dir.x)
		var flow := 0.5 + 0.5 * sin(global_time * 3.0 - float(ri) * 0.6)
		var rune_c := Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, path_a * (0.45 + 0.55 * flow))
		draw_line(p_a.lerp(p_b, 0.26), p_a.lerp(p_b, 0.74), Color(rune_c.r, rune_c.g, rune_c.b, rune_c.a * 0.62), 2.0)
		draw_polyline(PackedVector2Array([mid - dir * 5.0 + perp * 4.5, mid + dir * 4.0, mid - dir * 5.0 - perp * 4.5]), rune_c, 1.5, true)
		TarotRenderer.draw_diamond(self, mid, 2.2, Color(1.0, 0.62, 0.46, rune_c.a))

	# 左上妖潮裂隙 & 右上钟楼圣门克制微标（错开光斑中心不遮原画）
	var rift_c := Vector2(142.0, 298.0) if has_uroad_art else _cell_center(U_ROAD_CELLS[0])
	var gate_pos := Vector2(556.0, 313.0) if has_uroad_art else _cell_center(U_ROAD_CELLS[U_ROAD_CELLS.size() - 1])
	draw_circle(rift_c, 18.0 + 2.0 * sin(global_time * 3.4), Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.12))
	draw_circle(gate_pos, 18.0 + 2.0 * sin(global_time * 2.8), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.12))
	TarotRenderer.draw_text_outlined(self, self.font, rift_c + Vector2(-4.0, -86.0), "妖潮裂隙", 12, Color(1.0, 0.76, 0.60, 0.90), Color(0.03, 0.012, 0.012, 0.96), 1.8)
	TarotRenderer.draw_text_outlined(self, self.font, gate_pos + Vector2(2.0, -88.0), "钟楼圣门", 12, Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.90), Color(0.04, 0.025, 0.01, 0.96), 1.8)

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
						range_val = float(_unit_stats(ex_u)["range"]) + 0.35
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
					var mp_max := 2 if u_star >= 3 else (3 if u_star >= 2 else 4)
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

	# 敌方妖物（按 Y 排序 + 更大透视缩放 + 状态环）
	enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["pos"].y) < float(b["pos"].y))
	for e: Dictionary in enemies:
		if not bool(e["dead"]):
			var sc := TarotRenderer.enemy_scale(e)
			var pending := vfx.pending_visual(e)
			TarotRenderer.draw_enemy(self, e.pos, e.kind, e.hp / e.max_hp, pending.get("flash", e.flash), e.wobble,
				pending.get("freeze", e.freeze) > 0, sc, e.root > 0, e.vuln > 1.05, pending.get("poison_t", e.poison_t) > 0, false, vfx.foes.pose(e))

	# 备战阶段：提前标出下一波来袭列，辅助玩家布阵
	if phase == Phase.PREP and not wave_preview_lanes.is_empty():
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

	# 出怪列提前 1.15s 醒目红金预警
	if phase == Phase.BATTLE and spawn_queue.size() > 0:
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

func _draw_action_bar() -> void:
	# 1:1 哥特锻铁古铜底部操作栏（贴底 y = 1149..1280，覆盖左右斜倾牌叠与中央双翼大按钮）
	var bar_y := VIEW_H - BOT_BAR_H
	var bot_tex := TarotRenderer.get_tex("res://assets/ui/hud_battle_bottom_bar.png")
	var c_fade0 := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.0)
	var c_fade1 := Color(TarotRenderer.DS_OBSIDIAN.r, TarotRenderer.DS_OBSIDIAN.g, TarotRenderer.DS_OBSIDIAN.b, 0.86)
	draw_polygon(
		PackedVector2Array([Vector2(0, bar_y - 16.0), Vector2(VIEW_W, bar_y - 16.0), Vector2(VIEW_W, VIEW_H), Vector2(0, VIEW_H)]),
		PackedColorArray([c_fade0, c_fade0, c_fade1, c_fade1])
	)
	if bot_tex != null:
		draw_texture_rect(bot_tex, Rect2(0.0, bar_y, VIEW_W, BOT_BAR_H), false, Color(1.0, 1.0, 1.0, 1.0))

	var bar_bold_f := TarotRenderer.font_display_bold()
	var bar_black_f := TarotRenderer.font_display_black()
	var text_y := bar_y + 66.0

	# 左侧：牌库 %d + 小巧琥珀灵气抽牌费章嵌于牌叠右上角
	var can_draw := mana >= DRAW_COST and hand.size() < MAX_HAND
	if draw_btn_pulse > 0.01:
		_soft_pool(Vector2(174.0, text_y), Vector2(150, 62), Color(TarotRenderer.DS_GILDED_TEXT, 0.30 * draw_btn_pulse))
	TarotRenderer.draw_text_outlined(self, bar_bold_f, Vector2(174.0, text_y), "牌库 %d" % draw_pile.size(), 19, TarotRenderer.DS_INK_LIGHT if can_draw else TarotRenderer.DS_MUTED, Color(0.02, 0.015, 0.012, 0.96), 1.6)
	var fee_c := Vector2(102.0, bar_y + 38.0)
	TarotRenderer.draw_mana_orb(self, bar_bold_f, fee_c, 13.0, DRAW_COST)
	if not can_draw:
		draw_circle(fee_c, 13.5, Color(TarotRenderer.DS_OBSIDIAN, 0.56))

	# 正中：精雕古铜双翼大按钮牌面（鸣钟迎敌 / 余敌 %d）
	if phase == Phase.PREP:
		var pulse := 0.38 + 0.24 * sin(global_time * 2.6)
		_soft_pool(Vector2(360.0, text_y), Vector2(210.0, 64.0), Color(TarotRenderer.DS_GILDED, 0.16 * pulse))
		TarotRenderer.draw_text_outlined(self, bar_black_f, Vector2(360.0, text_y), "鸣钟迎敌", 26, TarotRenderer.DS_INK_LIGHT, Color(0.04, 0.025, 0.015, 0.96), 1.8)
	else:
		TarotRenderer.draw_text_outlined(self, bar_black_f, Vector2(360.0, text_y), "余敌 %d" % (spawn_queue.size() + enemies.size()), 25, TarotRenderer.DS_GILDED_TEXT, Color(0.04, 0.025, 0.015, 0.96), 1.8)

	# 右侧：弃牌 %d + 古铜倍速微章 1×/2× 嵌于右牌叠左上角
	var fast := battle_speed > 1.5
	TarotRenderer.draw_text_outlined(self, bar_bold_f, Vector2(546.0, text_y), "弃牌 %d" % discard_pile.size(), 19, TarotRenderer.DS_INK_LIGHT, Color(0.02, 0.015, 0.012, 0.96), 1.6)
	var spd_c := Vector2(616.0, bar_y + 38.0)
	draw_circle(spd_c + Vector2(0.0, 1.5), 14.5, Color(0.0, 0.0, 0.0, 0.65), true, -1, true)
	draw_circle(spd_c, 13.5, Color(TarotRenderer.DS_WAX.r, TarotRenderer.DS_WAX.g, TarotRenderer.DS_WAX.b, 0.95) if fast else Color(0.14, 0.12, 0.10, 0.96), true, -1, true)
	draw_arc(spd_c, 13.5, 0.0, TAU, 20, TarotRenderer.DS_GILDED_TEXT if fast else TarotRenderer.DS_GILDED, 1.5, true)
	TarotRenderer.draw_text_heavy_fit(self, bar_bold_f, spd_c, "2×" if fast else "1×", 24.0, 12, TarotRenderer.DS_INK_LIGHT, 10, 0.0)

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
	_soft_pool(Vector2(360, 1108), Vector2(720, 350), Color(CardData.COL_BRASS, 0.14))
	for i: int in order:
		if is_dragging and i == drag_hand_idx:
			continue
		var a: Dictionary = hand_anim[i] if i < hand_anim.size() else {}
		if float(a.get("deal_delay", 0.0)) > 0.0:
			continue
		var cid: String = hand[i]
		var is_sel := (i == selected_hand_idx)
		var card_alpha := 1.0
		var board_fuses := _get_board_fusion_targets(cid)
		var can_fuse_board := board_fuses.size() > 0
		var can_fuse_hand := (not can_fuse_board) and _has_hand_fusion_pair(i)
		var affordable := (mana >= int(_card_def(cid).get("cost", 0)))
		var pos: Vector2 = a.get("pos", _hand_slot_target_center(i, hand.size()))
		var rot := float(a.get("rot", _hand_slot_fan_rot(i, hand.size())))
		var sc := float(a.get("scale", 1.0))
		var fold_sx := float(a.get("fold_sx", _hand_slot_fold_sx(i)))
		var flip_t := float(a.get("flip_t", 1.0))
		var sheen_t := float(a.get("sheen_t", 0.0))
		_draw_card_transformed(cid, pos, rot, sc, flip_t, sheen_t, is_sel, card_alpha, false, can_fuse_board, can_fuse_hand, affordable, CardData.COL_GOLD_BRIGHT, fold_sx, _hand_depth_dim(i))

func _draw_card_transformed(cid: String, center: Vector2, rot: float, scale_val: float, flip_t: float, sheen_t: float, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool, can_fuse_hand: bool, affordable: bool, flash_col: Color = CardData.COL_GOLD_BRIGHT, _fold_sx: float = 1.0, depth_dim: float = 0.0) -> void:
	scale_val = maxf(0.05, scale_val)
	var cw := 130.0 if compact else HAND_CARD_W
	var ch := 194.0 if compact else HAND_CARD_H
	var half := Vector2(cw * 0.5, ch * 0.5)
	var flip_sin := sin(clampf(flip_t, 0.0, 1.0) * PI)
	var lift_y := -flip_sin * 22.0 if (flip_t > 0.01 and flip_t < 0.99) else 0.0
	var flip_sx := absf(cos(flip_t * PI))
	var mpos := get_local_mouse_position()
	var card_world_r := Rect2(center - half * scale_val, Vector2(cw, ch) * scale_val)
	var ptr_hovered := (not _pointer_is_touch) and (not is_dragging) and (flip_t > 0.95) and card_world_r.has_point(mpos)
	var cursor_tilt := Vector2.ZERO
	var tilt_rot := 0.0
	if ptr_hovered:
		cursor_tilt = Vector2(
			clampf((mpos.x - center.x) / maxf(1.0, half.x * scale_val), -1.0, 1.0),
			clampf((mpos.y - center.y) / maxf(1.0, half.y * scale_val), -1.0, 1.0)
		)
		tilt_rot = cursor_tilt.x * 0.032
	var draw_sx := maxf(0.05, flip_sx) * scale_val
	var draw_sy := scale_val * (1.0 + flip_sin * 0.08 if (flip_t > 0.01 and flip_t < 0.99) else 1.0)
	var local_rect := Rect2(-half, Vector2(cw, ch))
	var draw_center := center + Vector2(cursor_tilt.x * 3.0, lift_y + cursor_tilt.y * 2.0)
	draw_set_transform(_frame_shake + draw_center, rot + tilt_rot, Vector2(draw_sx, draw_sy))
	if flip_t < 0.5:
		TarotRenderer.draw_card_back(self, local_rect, 0.60 + flip_sin * 0.35, alpha)
	else:
		_draw_card_visual(cid, local_rect, is_sel or ptr_hovered, alpha, compact, can_fuse_board, can_fuse_hand, affordable)
		TarotRenderer.draw_card_holo_foil(self, local_rect, cursor_tilt, global_time + float(abs(cid.hash()) % 11) * 0.37, CardData.is_upgraded_id(cid), ptr_hovered or is_sel, alpha)
		if sheen_t > 0.02:
			TarotRenderer.draw_fade_rule(self, Vector2(0, local_rect.position.y), local_rect.size.x, Color(CardData.COL_UI_PRIMARY, sheen_t * alpha))
		if depth_dim > 0.001:
			draw_rect(local_rect, Color(0.018, 0.014, 0.012, clampf(depth_dim, 0.0, 0.72) * alpha), true)
	draw_set_transform(_frame_shake, 0.0, Vector2.ONE)
	# 3D 反转过零点：鎏金厚卡边 + 破光十字剑芒
	if flip_t > 0.36 and flip_t < 0.64:
		var edge_a := (1.0 - absf(flip_t - 0.5) / 0.14) * alpha
		draw_rect(Rect2(draw_center.x - 3.0 * scale_val, draw_center.y - half.y * draw_sy, 6.0 * scale_val, ch * draw_sy), Color(flash_col.r, flash_col.g, flash_col.b, edge_a), true)
		TarotRenderer.draw_flip_flash(self, draw_center, ch * scale_val, edge_a, flash_col)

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
		return {
			"tip": "鸣钟迎敌",
			"from": Vector2(BTN_WAVE.get_center().x, BTN_WAVE.position.y - 54.0),
			"to": Vector2(BTN_WAVE.get_center().x, BTN_WAVE.position.y - 6.0),
			"rect": BTN_WAVE,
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
		var zone := Rect2(0.0, VIEW_H - HAND_CANCEL_ZONE_H, VIEW_W, HAND_CANCEL_ZONE_H)
		draw_rect(zone, Color(CardData.COL_UI_SURFACE.r, CardData.COL_UI_SURFACE.g, CardData.COL_UI_SURFACE.b, 0.90), true)
		draw_line(Vector2(30.0, zone.position.y + 2.0), Vector2(VIEW_W - 30.0, zone.position.y + 2.0), Color(CardData.COL_UI_DANGER.r, CardData.COL_UI_DANGER.g, CardData.COL_UI_DANGER.b, 0.72), 2.2)
		var cancel_pill := Rect2(VIEW_W * 0.5 - 118.0, zone.position.y + 34.0, 236.0, 38.0)
		TarotRenderer.draw_sleek_pill(self, cancel_pill, Color(CardData.COL_UI_SURFACE_ALT.r, CardData.COL_UI_SURFACE_ALT.g, CardData.COL_UI_SURFACE_ALT.b, 0.96), Color(CardData.COL_UI_DANGER.r, CardData.COL_UI_DANGER.g, CardData.COL_UI_DANGER.b, 0.88), 0.96)
		_txt_center(cancel_pill.get_center(), "松手取消出牌", 16, CardData.COL_UI_DANGER)
	if grimoire_fx != null:
		grimoire_fx.draw_drag_trail(self)

	var aim_cell := _pick_board_cell(drag_pos, drag_hand_idx)
	if aim_cell.x < 0:
		aim_cell = hover_cell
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
					preview_tip = "已装满 2 件圣器"
					arc_col = CardData.COL_WAX_LIGHT
			elif drag_ctype == CardData.CardType.UNIT:
				locked = _unit_star(tu) <= 2
				arc_col = CardData.COL_UI_PRIMARY
		elif drag_ctype == CardData.CardType.SPELL and aim_cell.x >= 0:
			locked = true
			preview_tip = "✦ 施放 · %s" % str(cdef["name"])
		_draw_card_transformed(cid, anchor_p, 0.0, 0.68, 1.0, 0.0, true, 0.96, false, locked, false, true)
		TarotRenderer.draw_targeting_arc(self, anchor_p + Vector2(0.0, -88.0), aim_to, arc_col, global_time, locked)
		if preview_tip != "":
			_draw_target_plate(aim_to, preview_tip)
	else:
		var drag_alpha := 0.42 if drag_cancel_active else 0.94
		var drag_tilt := clampf(-drag_velocity.x * 0.0018, -HAND_MAX_DRAG_TILT, HAND_MAX_DRAG_TILT)
		var drag_sc := 0.62 if (hover_cell.x >= 0 and not drag_cancel_active) else 0.78
		_draw_card_transformed(cid, drag_pos, drag_tilt, drag_sc, 1.0, 0.0, true, drag_alpha, true, false, false, true)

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
	vfx.draw_combat_fx(ci, font, VIEW_W, VIEW_H, top_safe_lift, false)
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
	if e.kind == "golem" or boss:
		badges.append("甲")
	if pending.get("freeze", e.freeze) > 0:
		badges.append("冰")
	if e.root > 0:
		badges.append("定")
	if pending.get("poison_t", e.poison_t) > 0:
		badges.append("毒")
	if e.vuln > 1.05:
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

	# 2. 拖拽金色命运连线（拉出守卫牌时，与祭坛上所有可融合/升华目标连起鎏金弧线）
	var fate_idx := drag_hand_idx if (is_dragging and drag_hand_idx >= 0) else selected_hand_idx
	if (phase == Phase.PREP or phase == Phase.BATTLE) and fate_idx >= 0 and fate_idx < hand.size():
		var f_cid := hand[fate_idx]
		if int(_card_def(f_cid).get("type", -1)) == CardData.CardType.UNIT:
			var src_pt := drag_pos if is_dragging else _hand_anim_rect(fate_idx).get_center()
			var f_targets := _get_board_fusion_targets(f_cid)
			for ft: Dictionary in f_targets:
				var dst_cell: Vector2i = ft["cell"]
				var dst_pt := _cell_center(dst_cell)
				var is_m := bool(ft.get("is_mythic", false))
				var f_col: Color = ft.get("accent", CardData.COL_GOLD_BRIGHT) if is_m else CardData.COL_GOLD_FX
				var is_locked := (hover_cell == dst_cell)
				TarotRenderer.draw_targeting_arc(_combat_ink, src_pt, dst_pt, f_col, global_time, is_locked or is_m)
				if is_locked and not is_m:
					TarotRenderer.draw_kinetic_stamp(_combat_ink, font, dst_pt + Vector2(0.0, -56.0), "★ 冠位升华", 14, Color(0.18, 0.12, 0.05, 0.94), CardData.COL_GOLD_BRIGHT, -0.04, 0.96)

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

	vfx.draw_combat_notices(_combat_ink, font, VIEW_W, phase == Phase.BATTLE)
	var occupied: Array[Rect2] = []
	_draw_enemy_meters(occupied)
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

func _draw_title_overlay() -> void:
	# 1:1 商业级「启动标题页」（对齐 07_title_splash_zine.png · 85% 黑曜哥特 + 15% 克制撕纸拼贴）
	var ui_a := smoothstep(0.10, 0.60, title_intro_t)
	var title_a := smoothstep(0.24, 0.80, title_intro_t)
	var cta_a := smoothstep(0.62, TITLE_INTRO_SECONDS, title_intro_t)
	if _wordmark != null:
		_wordmark.modulate.a = 0.0

	var bg := TarotRenderer.get_tex("res://assets/ui/title_splash_bg.png")
	if bg == null:
		bg = TarotRenderer.get_tex("res://assets/ui/title_bg_cinematic.png")
	var px := 0.0
	var py := 0.0
	if hover_pos.x >= 0.0 and hover_pos.x <= VIEW_W and hover_pos.y >= 0.0 and hover_pos.y <= VIEW_H:
		px = clampf((hover_pos.x / VIEW_W - 0.5) * -8.0, -5.0, 5.0)
		py = clampf((hover_pos.y / VIEW_H - 0.5) * -6.0, -4.0, 4.0)
	var breath := 1.010 + 0.006 * sin(global_time * 0.28)
	var bw := VIEW_W * breath
	var bh := VIEW_H * breath
	var bg_rect := Rect2((VIEW_W - bw) * 0.5 + px, (VIEW_H - bh) * 0.5 + py, bw, bh)
	if bg != null:
		draw_texture_rect(bg, bg_rect, false)
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.05, 0.04, 0.06, 1.0), true)

	var intro_veil := 0.90 - 0.90 * smoothstep(0.0, 0.54, title_intro_t)
	if intro_veil > 0.005:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.03, 0.025, 0.035, intro_veil), true)

	# 实时烛火呼吸光（锚定左侧五头黄铜烛台 + 庄家手牌暖金光晕）
	var candle_pos := bg_rect.position + Vector2(114.0 * breath, 710.0 * breath)
	var flicker := 0.88 + 0.08 * sin(global_time * 7.3) + 0.04 * sin(global_time * 16.7 + 1.1)
	_soft_pool(candle_pos, Vector2(240.0, 220.0) * flicker, Color(0.98, 0.74, 0.36, 0.16 * ui_a))
	_soft_pool(bg_rect.position + Vector2(360.0 * breath, 768.0 * breath), Vector2(260.0, 180.0) * flicker, Color(1.0, 0.82, 0.44, 0.14 * ui_a))

	# 细微浮尘粒子与银雾氛围（避开斗篷兜帽黑脸区域，避免脸部中央出现浅色小点）
	var face_void := Rect2(290.0, 520.0, 140.0, 180.0)
	for i in range(16):
		var fi := float(i)
		var phase_t := fmod(global_time * (0.045 + fmod(fi * 0.017, 0.035)) + fi * 0.23, 1.0)
		var mx := lerpf(90.0 + fmod(fi * 43.0, 540.0), 110.0 + fmod(fi * 61.0, 500.0), phase_t) + sin(global_time * 0.8 + fi) * 8.0
		var my := lerpf(160.0 + fmod(fi * 37.0, 140.0), 820.0 + fmod(fi * 53.0, 160.0), phase_t)
		if face_void.has_point(Vector2(mx, my)):
			continue
		var ma := sin(phase_t * PI) * (0.22 + 0.12 * sin(global_time * 1.9 + fi * 2.1)) * ui_a
		draw_circle(Vector2(mx, my), 1.1 + fmod(fi, 2.0) * 0.5, Color(0.92, 0.86, 0.72, ma))

	_draw_audio_icon(_top_safe_rect(BTN_TITLE_MUTE), 0.48 * ui_a)

	# 1:1 克制达达撕纸拼贴主标题：「灰雾之上 / 第零牌局」（古旧羊皮毛边纸 + 暗血红锯齿底衬 + 局部烫金）
	var title_black_f := TarotRenderer.font_display_black()
	var title_bold_f := TarotRenderer.font_display_bold()
	var title_latin_f := TarotRenderer.font_latin_caps()
	var drift_y := (1.0 - title_a) * 12.0
	var top_chars := ["灰", "雾", "之", "上"]
	var tile_tilts := [-0.035, 0.028, -0.024, 0.032]
	var tile_centers := [Vector2(164.0, 196.0), Vector2(294.0, 206.0), Vector2(426.0, 190.0), Vector2(556.0, 202.0)]
	var base_ty := 198.0 + drift_y
	# 底层暗血红不规则撕裂衬纸
	draw_set_transform(Vector2(360.0, base_ty + 4.0), -0.016, Vector2.ONE)
	TarotRenderer.draw_torn_paper_rect(self, Rect2(-273.0, -71.0, 546.0, 142.0), Color(0.46, 0.11, 0.11, 0.88), Color(0.28, 0.06, 0.06, 0.65), 71, 6.2, Vector2(3.0, 6.0), title_a, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for ci in range(4):
		var tc: Vector2 = tile_centers[ci] + Vector2(0.0, drift_y)
		draw_set_transform(tc, tile_tilts[ci], Vector2.ONE)
		var tr := Rect2(-67.0, -73.0, 134.0, 146.0)
		var paper_c := Color(0.92, 0.86, 0.74, 0.98) if (ci % 2 == 0) else Color(0.87, 0.80, 0.66, 0.98)
		TarotRenderer.draw_torn_paper_rect(self, tr, paper_c, Color(0.56, 0.44, 0.24, 0.72), 103 + ci * 29, 4.6, Vector2(3.0, 5.5), title_a, ci >= 2)
		TarotRenderer.draw_text_heavy(self, title_black_f, Vector2(0.0, 2.0), top_chars[ci], 92, Color(TarotRenderer.DS_INK_DARK.r, TarotRenderer.DS_INK_DARK.g, TarotRenderer.DS_INK_DARK.b, title_a), 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 左上与右下克制半透明美纹胶带角
	TarotRenderer.draw_masking_tape(self, Vector2(102.0, 128.0 + drift_y), Vector2(82.0, 23.0), -0.64, 0.72 * title_a)
	TarotRenderer.draw_masking_tape(self, Vector2(622.0, 250.0 + drift_y), Vector2(82.0, 23.0), -0.64, 0.72 * title_a)

	# 第二行古旧羊皮撕纸铭牌：「第零牌局」（紧凑思源宋黑 + 右底缘局部烫金）
	var sub_r := Rect2(194.0, 286.0 + drift_y, 332.0, 82.0)
	TarotRenderer.draw_torn_paper_rect(self, sub_r, Color(0.93, 0.88, 0.78, 0.98), Color(0.64, 0.50, 0.26, 0.80), 217, 4.2, Vector2(2.0, 5.0), title_a, true)
	TarotRenderer.draw_text_heavy(self, title_black_f, sub_r.get_center() + Vector2(0.0, 1.0), "第零牌局", 56, Color(TarotRenderer.DS_INK_DARK.r, TarotRenderer.DS_INK_DARK.g, TarotRenderer.DS_INK_DARK.b, title_a), 0.0)

	# 副标题古铜羊皮卷轴铭牌：ARCANA ZERO · 塔罗×肉鸽塔防
	var rib_r := Rect2(174.0, 386.0 + drift_y, 372.0, 38.0)
	TarotRenderer.draw_gothic_scroll_plaque(self, rib_r, title_bold_f, "ARCANA ZERO · 塔罗×肉鸽塔防", 15, title_a)

	# 底部焦点：撕纸羊皮主按钮（单枚底边正中大红火漆印 + 两条烫金斜贴带，彻底消除双火漆穿帮）
	var pulse := 0.55 + 0.35 * sin(global_time * 2.8)
	var main_lbl := "继续牌局 · 第 %d 波" % resume_wave if resume_available else "轻触入座 · 开启牌局"
	TarotRenderer.draw_torn_strip_button(self, BTN_TITLE_START, title_black_f, main_lbl, 32, "crimson", true, pulse, cta_a, "bottom_center")

	# 底部左右对称低调哥特暗金切耳方框按钮 + 屏幕底角卷草 + 版本号尾标
	var left_lbl := "开启新牌局" if resume_available else "继续牌局"
	TarotRenderer.draw_gothic_corner_button(self, BTN_TITLE_CONTINUE, title_bold_f, left_lbl, 16, cta_a, true)
	var right_r := Rect2(524.0, 1176.0, 148.0, 44.0)
	TarotRenderer.draw_gothic_corner_button(self, right_r, title_bold_f, "设 置", 16, cta_a, true)
	TarotRenderer.draw_gothic_corner_flourish(self, Vector2(20.0, 1260.0), 1.0, -1.0, 0.56 * cta_a)
	TarotRenderer.draw_gothic_corner_flourish(self, Vector2(700.0, 1260.0), -1.0, -1.0, 0.56 * cta_a)
	TarotRenderer.draw_text_outlined(self, title_latin_f, Vector2(360.0, 1250.0), "v0.9.1 · ARCANA ZERO STUDIO", 11, Color(TarotRenderer.DS_MUTED.r, TarotRenderer.DS_MUTED.g, TarotRenderer.DS_MUTED.b, 0.88 * cta_a), Color(0.02, 0.015, 0.012, 0.86), 0.9)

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
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(CardData.COL_UI_SURFACE.r, CardData.COL_UI_SURFACE.g, CardData.COL_UI_SURFACE.b, 0.80 * ease_u), true)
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
		if idx == hover_codex_idx:
			_soft_pool(Vector2(360, cy), Vector2(inner_r - inner_l, 80), Color(CardData.COL_BRASS, 0.28))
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
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.028, 0.018, 0.020, 0.44), true)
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
	for i in draw_order:
		var cid := card_choices[i]
		var rect := _pick_card_rect(i, total)
		var anim: Dictionary = card_pick_anim[i] if i < card_pick_anim.size() else {"flip_t": 1.0, "sheen_t": 0.0}
		var ft := float(anim.get("flip_t", 1.0))
		var st := float(anim.get("sheen_t", 0.0))
		var is_h := (i == hover_pick_idx)
		var is_mid := (total == 3 and i == 1)
		var fan_rot := 0.0
		if total == 3:
			fan_rot = -0.070 if i == 0 else (0.070 if i == 2 else 0.0)
		var card_center := rect.get_center()
		# 强化主次重心：中卡或悬停态叠加多层暖金色外发光晕与少量火星粒子
		if is_h or is_mid:
			_soft_pool(card_center, rect.size * (2.20 if is_h else 2.15), Color(1.0, 0.76, 0.24, 0.50 if is_h else 0.44))
			_soft_pool(card_center, rect.size * (1.58 if is_h else 1.52), Color(1.0, 0.88, 0.46, 0.46 if is_h else 0.40))
			draw_set_transform(card_center, fan_rot, Vector2.ONE)
			draw_rect(Rect2(-rect.size * 0.5 - Vector2(12.0, 12.0), rect.size + Vector2(24.0, 24.0)), Color(1.0, 0.74, 0.22, 0.20 if is_h else 0.16), true)
			draw_rect(Rect2(-rect.size * 0.5 - Vector2(6.5, 6.5), rect.size + Vector2(13.0, 13.0)), Color(1.0, 0.86, 0.38, 0.42 if is_h else 0.35), false, 3.6)
			draw_rect(Rect2(-rect.size * 0.5 - Vector2(2.2, 2.2), rect.size + Vector2(4.4, 4.4)), Color(1.0, 0.95, 0.72, 0.86 if is_h else 0.76), false, 2.4)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# 火星粒子（沿卡缘与上方漂浮，不遮挡卡面中心）
			var ember_cnt := 16 if is_mid else 8
			for sp_i in range(ember_cnt):
				var ang := TAU * float(sp_i) / float(ember_cnt) + global_time * 0.22 + float(i) * 0.9
				var rx := rect.size.x * (0.56 + 0.10 * sin(float(sp_i) * 2.7 + global_time * 1.3))
				var ry := rect.size.y * (0.55 + 0.09 * cos(float(sp_i) * 1.9 + global_time * 1.1))
				var px := card_center.x + cos(ang) * rx
				var py := card_center.y + sin(ang) * ry - fmod(global_time * (10.0 + float(sp_i % 4) * 3.0) + float(sp_i) * 11.0, 22.0)
				var pulse := 0.58 + 0.40 * sin(global_time * 3.4 + float(sp_i) * 1.8)
				var ember_r := 1.6 + float(sp_i % 3) * 0.5
				var glow_col := Color(1.0, 0.62, 0.18, 0.32 * pulse) if (sp_i % 2 == 0) else Color(1.0, 0.80, 0.34, 0.30 * pulse)
				draw_circle(Vector2(px, py), ember_r * 2.8, glow_col)
				draw_circle(Vector2(px, py), ember_r, Color(1.0, 0.94, 0.72, 0.90 * pulse))
			if is_mid:
				for dm_off: Vector2 in [
					Vector2(-rect.size.x * 0.56, -rect.size.y * 0.44),
					Vector2(rect.size.x * 0.58, -rect.size.y * 0.38),
					Vector2(-rect.size.x * 0.57, rect.size.y * 0.36),
					Vector2(rect.size.x * 0.56, rect.size.y * 0.42),
				]:
					TarotRenderer.draw_diamond(self, card_center + dm_off, 4.2, Color(1.0, 0.92, 0.64, 0.82))
		draw_set_transform(card_center + Vector2(3.0, 14.0), fan_rot, Vector2.ONE)
		draw_rect(Rect2(-rect.size * 0.5, rect.size), Color(0.0, 0.0, 0.0, 0.58), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_card_transformed(cid, card_center, fan_rot, rect.size.x / HAND_CARD_W, ft, st, is_h or is_mid, 1.0, false, false, false, true, TarotRenderer.DS_GILDED_TEXT)
		# 右上角美纹胶带固定中卡，加强 Zine 手作感
		if is_mid:
			TarotRenderer.draw_masking_tape(self, rect.position + Vector2(rect.size.x - 16.0, 18.0), Vector2(46.0, 12.0), 0.72, 0.72, Color(0.86, 0.80, 0.68, 0.86))

		if ft >= 0.5:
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

	# 底部做旧撕纸胶带跳过钮（贴图自带左右美纹胶带，不再叠画程序胶带）
	var skip_hover := BTN_CARD_SKIP.has_point(hover_pos)
	var skip_r := BTN_CARD_SKIP.grow(3.0) if skip_hover else BTN_CARD_SKIP
	var skip_c := skip_r.get_center()
	var skip_tex := TarotRenderer.get_tex("res://assets/ui/ui_zine_skip_paper_btn.png")
	draw_set_transform(skip_c, -0.025, Vector2.ONE)
	var local_skip := Rect2(-skip_r.size * 0.5, skip_r.size)
	if skip_tex != null:
		draw_texture_rect(skip_tex, Rect2(local_skip.position + Vector2(3.0, 7.0), local_skip.size), false, Color(0.0, 0.0, 0.0, 0.44))
		draw_texture_rect(skip_tex, local_skip, false, Color(1.06, 1.04, 1.0, 1.0) if skip_hover else Color.WHITE)
	else:
		TarotRenderer.draw_torn_paper_rect(self, local_skip, Color(0.95, 0.91, 0.82, 0.98) if skip_hover else Color(0.90, 0.84, 0.73, 0.96), Color(0.52, 0.40, 0.24, 0.75), 153, 4.2, Vector2(3.0, 6.0), 1.0, false)
	var skip_ink := Color(0.06, 0.045, 0.03, 1.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(0.0, -11.0), "跳过并 +1 灵气", local_skip.size.x - 90.0, 36, skip_ink, 24, 0.8)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(0.0, 19.0), "当前灵气 %d" % mana, local_skip.size.x - 96.0, 14, Color(0.24, 0.16, 0.09, 0.92), 11, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_relic_pick_overlay() -> void:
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

	var bg := TarotRenderer.get_tex("res://assets/ui/arcana_codex_bg.png")
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.58, 0.54, 0.50, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.018, 0.014, 0.020, 0.78), true)
	_soft_pool(Vector2(360, 560), Vector2(680, 560), Color(TarotRenderer.DS_GILDED, 0.14))

	# 顶部暗血红斜切带 + 撕纸羊皮标题匾
	draw_set_transform(Vector2(360.0, 290.0), -0.04, Vector2.ONE)
	TarotRenderer.draw_torn_paper_rect(self, Rect2(-380.0, -28.0, 760.0, 56.0), Color(0.52, 0.12, 0.12, 0.86), Color(0.86, 0.68, 0.36, 0.30), 61, 4.4, Vector2(0.0, 4.0), 1.0, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var hdr_r := Rect2(148.0, 246.0, 424.0, 86.0)
	TarotRenderer.draw_torn_paper_rect(self, hdr_r, Color(0.92, 0.87, 0.76, 0.98), Color(0.48, 0.36, 0.20, 0.75), 37, 3.8, Vector2(3.0, 6.0), 1.0, true)
	TarotRenderer.draw_masking_tape(self, hdr_r.position + Vector2(22.0, 8.0), Vector2(54.0, 15.0), -0.52, 0.80, Color(0.14, 0.13, 0.12, 0.86))
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(360.0, hdr_r.position.y + 36.0), "契 约 赐 福", 360.0, 40, TarotRenderer.DS_INK_DARK, 24, 0.0)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, hdr_r.position.y + 68.0), "RELIC DRAFT", 240.0, 13, Color(0.42, 0.12, 0.10, 0.92), 10, 0.0)
	TarotRenderer.draw_fade_rule(self, Vector2(360, 366), 420, TarotRenderer.DS_GILDED)
	TarotRenderer.draw_text_fit(self, f_body, Vector2(360, 402), "择其一，本局自动生效", 460.0, 19, TarotRenderer.DS_INK_LIGHT, 13, 0.8)

	for i in range(relic_choices.size()):
		var data: Dictionary = CardData.RELICS[relic_choices[i]]
		var rect := _relic_card_rect(i, relic_choices.size())
		var active := i == hover_pick_idx
		if active:
			rect.position.y -= 12.0
			_soft_pool(rect.get_center(), rect.size * 1.45, Color(TarotRenderer.DS_GILDED, 0.26))
		var rim := TarotRenderer.DS_GILDED_TEXT if active else TarotRenderer.DS_BRONZE_TOP
		draw_rect(Rect2(rect.position + Vector2(2.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.56), true)
		var c_top := Color(0.16, 0.13, 0.10, 0.98) if active else Color(0.10, 0.09, 0.10, 0.96)
		var c_bot := Color(0.09, 0.07, 0.06, 0.99) if active else Color(0.06, 0.055, 0.065, 0.98)
		TarotRenderer.draw_ornate_panel(self, rect, c_top, c_bot, rim, active)
		draw_rect(rect.grow(-6.0), Color(rim.r, rim.g, rim.b, 0.42), false, 1.0)
		var center := rect.get_center()
		var icon := center - Vector2.DOWN * 76.0
		_soft_pool(icon, Vector2(180, 170), Color(TarotRenderer.DS_GILDED, 0.44 if active else 0.24))
		draw_circle(icon, 62.0, Color(0.12, 0.095, 0.07, 0.92))
		draw_arc(icon, 62.0, 0.0, TAU, 36, Color(rim.r, rim.g, rim.b, 0.85), 2.0, true)
		draw_arc(icon, 55.0, 0.0, TAU, 32, Color(rim.r, rim.g, rim.b, 0.38), 1.0, true)
		TarotRenderer.draw_relic_icon(self, icon, 52.0, data["symbol"], true)
		TarotRenderer.draw_text_heavy_fit(self, f_black, center + Vector2.DOWN * 16.0, data["name"], 182.0, 24, TarotRenderer.DS_GILDED_TEXT if active else TarotRenderer.DS_INK_LIGHT, 15, 0.0)
		TarotRenderer.draw_fade_rule(self, center + Vector2.DOWN * 46.0, 148.0, rim)
		TarotRenderer.draw_text_fit(self, f_body, center + Vector2.DOWN * 74.0, data["when"], 178.0, 15, TarotRenderer.DS_INK_SECONDARY, 12, 0.0)
		var eff_r := Rect2(rect.position.x + 12.0, center.y + 98.0, rect.size.x - 24.0, 44.0)
		TarotRenderer.draw_torn_paper_rect(self, eff_r, Color(0.91, 0.86, 0.75, 0.96), Color(0.48, 0.36, 0.20, 0.72), 181 + i * 11, 2.2, Vector2(1.5, 3.0), 1.0, false)
		TarotRenderer.draw_text_heavy_fit(self, f_bold, eff_r.get_center(), data["effect"], eff_r.size.x - 16.0, 17, TarotRenderer.DS_INK_DARK, 12, 0.0)

	TarotRenderer.draw_gothic_corner_flourish(self, Vector2(18.0, VIEW_H - 18.0), 1.0, -1.0, 0.60)
	TarotRenderer.draw_gothic_corner_flourish(self, Vector2(VIEW_W - 18.0, VIEW_H - 18.0), -1.0, -1.0, 0.60)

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

func _boss_wager_slip_rect(idx: int) -> Rect2:
	# 近大远小梯次：约 72% / 80% / 88% 屏宽，行间距从上到下递增（兼做点击命中区）
	match idx:
		0:
			return Rect2(101.0, 656.0, 518.0, 86.0)
		1:
			return Rect2(72.0, 762.0, 576.0, 94.0)
		_:
			return Rect2(43.0, 882.0, 634.0, 102.0)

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
		TarotRenderer.draw_wax_seal(ci, Vector2(sr.end.x - 46.0 * sc, sr.get_center().y + 2.0), 29.0 * sc)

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

	var bg := TarotRenderer.get_tex("res://assets/ui/boss_wager_bg.png")
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.95, 0.92, 0.89, 1.0))
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), TarotRenderer.DS_OBSIDIAN, true)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.012, 0.012, 0.24), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, 22)

	# 顶部安全边距与圆角半透明状态胶囊（星屑 / 厄兆）+ 8 齿齿轮
	var top_y := 18.0 + top_safe_lift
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
	var title_tex_r := Rect2(96.0, 52.0 + top_safe_lift, 528.0, 188.0)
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

	# 撕纸警戒横幅（ui_zine_caution_banner.png · 彻底替换程序绘制黄色波浪条）
	var stamp_c := Vector2(360.0, 448.0 + bob)
	var tex_caution := TarotRenderer.get_tex("res://assets/ui/ui_zine_caution_banner.png")
	draw_set_transform(stamp_c, -0.075, Vector2.ONE)
	if tex_caution != null:
		draw_texture_rect(tex_caution, Rect2(-248.0 + 3.0, -64.0 + 7.0, 496.0, 128.0), false, Color(0.0, 0.0, 0.0, 0.44))
		draw_texture_rect(tex_caution, Rect2(-248.0, -64.0, 496.0, 128.0), false, Color.WHITE)
	else:
		TarotRenderer.draw_torn_paper_rect(self, Rect2(-200.0, -36.0, 400.0, 72.0), Color(0.95, 0.81, 0.25, 0.99), Color(0.18, 0.12, 0.06, 0.68), 53, 4.6, Vector2(4.0, 7.0), 1.0, false)
	draw_set_transform(stamp_c + Vector2(-10.0, -2.0), -0.095, Vector2.ONE)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2.ZERO, "%s · 降临" % boss_name, 336.0, 38, Color(0.06, 0.04, 0.03, 1.0), 22, 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3 条押注栏的桌面接触梯形柔影（实图与文字由 2.5D 透视 SubViewport 层绘制）
	var taper := clampf(sin(deg_to_rad(20.0)) * 0.41, 0.0, 0.38)
	for wi in range(3):
		var sr := _boss_wager_slip_rect(wi)
		var half_w := sr.size.x * 0.5
		var top_hw := half_w * (1.0 - taper)
		var cx_s := sr.get_center().x
		var sh_off := Vector2(0.0, 8.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx_s - top_hw, sr.position.y + 4.0) + sh_off,
			Vector2(cx_s + top_hw, sr.position.y + 4.0) + sh_off,
			Vector2(cx_s + half_w + 4.0, sr.end.y) + sh_off,
			Vector2(cx_s - half_w - 4.0, sr.end.y) + sh_off,
		]), Color(0.0, 0.0, 0.0, 0.40))
	_sync_boss_wager_slips()

	# 底部撕纸猩红火漆主按钮（押下筹码 · 迎战）+ 左右哥特雕花次级铭牌
	TarotRenderer.draw_torn_strip_button(self, BTN_WAGER_CONFIRM, font, "押下筹码 · 迎战", 28, "crimson", true, 0.65 + 0.30 * sin(global_time * 3.4), 1.0, "left")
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

func _draw_end_overlay() -> void:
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
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.84, 0.80, 0.78, 1.0))
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), TarotRenderer.DS_OBSIDIAN, true)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.016, 0.014, 0.022, 0.36), true)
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
	var hdr_y := 60.0 + top_safe_lift * 0.4
	TarotRenderer.draw_fade_rule(self, Vector2(360.0, hdr_y - 26.0), 220.0, Color(TarotRenderer.DS_GILDED, 0.55))
	TarotRenderer.draw_diamond(self, Vector2(360.0, hdr_y - 26.0), 4.0, TarotRenderer.DS_GILDED_TEXT)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, Vector2(360.0, hdr_y), "VICTORY SUMMARY · 战局结算" if win else "DEFEAT SUMMARY · 牌局终结", 580.0, 22, TarotRenderer.DS_GILDED_TEXT if win else TarotRenderer.DS_WAX_TEXT, 14, 0.0)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, hdr_y + 24.0), "TAROT ROGUELIKE", 240.0, 12, Color(TarotRenderer.DS_INK_SECONDARY, 0.78), 9, 0.0)

	# 1. 大卡阴影 + 拱门内彩绘玻璃日轮圣光底图 + 暖金背光 + 抠透鎏金塔罗海报边框
	draw_rect(Rect2(panel.position + Vector2(0.0, 12.0), panel.size), Color(0.0, 0.0, 0.0, 0.62), true)
	var stained_tex := TarotRenderer.get_tex("res://assets/ui/ui_report_card_stained_glass_bg.png")
	if stained_tex != null:
		var arch_dst := Rect2(panel.position.x + 100.0, panel.position.y + 134.0, 408.0, 690.0)
		var arch_src := Rect2(118.0, 28.0, 604.0, 1026.0)
		draw_texture_rect_region(stained_tex, arch_dst, arch_src, Color.WHITE)
		# 立绘正后方极柔和的暖金径向光晕，融合人物与金色日轮
		_soft_pool(Vector2(360.0, panel.position.y + 306.0), Vector2(380.0, 380.0), Color(1.0, 0.86, 0.48, 0.30))
		_soft_pool(Vector2(360.0, panel.position.y + 420.0), Vector2(320.0, 440.0), Color(1.0, 0.80, 0.40, 0.16))
	var frame_tex := TarotRenderer.get_report_card_frame_cutout()
	if frame_tex == null:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/report_card_frame.png")
	if frame_tex != null:
		draw_texture_rect(frame_tex, panel, false, Color.WHITE)
	else:
		TarotRenderer.draw_ornate_panel(self, panel, Color(0.11, 0.085, 0.068, 0.98), Color(0.05, 0.04, 0.032, 0.99), aura_c, true)

	# 2. 顶部大阿尔卡那命理称号
	var archetype := "XVI · 高塔破局者"
	if not win:
		archetype = "XII · 倒吊试炼者" if wave >= 5 else "0 · 灰雾行者"
	elif run_perfect_seals >= 8 or max_chain >= 6:
		archetype = "XIX · 圣阳主宰"
	elif total_fusions >= 3:
		archetype = "XXI · 原典缔造者"
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(360.0, panel.position.y + 108.0), archetype, 360.0, 28, TarotRenderer.DS_GILDED_TEXT, 18, 0.0)

	# 3. 中央拱窗活体 MVP 守卫立绘（放大约 13%，头肩落在金色日轮光环前）
	var mvp_id := _compute_mvp_guard()
	var mvp_data: Dictionary = CardData.CARDS.get(mvp_id, {})
	var portrait_rect := Rect2(145.0, panel.position.y + 162.0, 430.0, 560.0)
	var portrait_tex := TarotRenderer.unit_texture(mvp_id, _mvp_guard_star(mvp_id))
	if _end_mvp_portrait_sprite != null and portrait_tex != null:
		CardShowcase.configure_portrait_sprite(_end_mvp_portrait_sprite, portrait_tex, portrait_rect, _end_mvp_shader_mat, global_time, mvp_data.get("color", TarotRenderer.DS_GILDED), true)
		_end_mvp_portrait_sprite.modulate = Color.WHITE
		_end_mvp_portrait_sprite.visible = not menu_open
	elif portrait_tex != null:
		CardShowcase.draw_portrait_fallback(self, portrait_tex, portrait_rect)

	# 前景层（底部三圆章压边、弱化 MVP 胶囊、放大勋章图标数值、暗红金箔 S+ 贴片）在立绘之上绘制
	if _end_fg_layer != null:
		_end_fg_layer.visible = not menu_open
		_end_fg_layer.queue_redraw()

	# 6. 底部双按钮（左：ui_gothic_tag_plaque.png「返回密室」，右：火漆撕纸居中大字「再开牌局」）
	var hub_btn_r := BTN_END_HUB_WIN if win else BTN_END_HUB_LOSE
	var hub_hov := hub_btn_r.has_point(hover_pos)
	var tex_hub_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	if hub_hov:
		_soft_pool(hub_btn_r.get_center(), hub_btn_r.size * Vector2(1.24, 1.45), Color(TarotRenderer.DS_GILDED, 0.26))
	if tex_hub_tag != null:
		draw_texture_rect(tex_hub_tag, Rect2(hub_btn_r.position + Vector2(0.0, 5.0), hub_btn_r.size), false, Color(0.0, 0.0, 0.0, 0.50))
		draw_texture_rect(tex_hub_tag, hub_btn_r, false, Color(1.12, 1.08, 1.02, 1.0) if hub_hov else Color.WHITE)
	else:
		draw_rect(hub_btn_r, Color(0.16, 0.13, 0.10, 0.98), true)
		draw_rect(hub_btn_r, TarotRenderer.DS_BRONZE_TOP, false, 2.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, hub_btn_r.get_center(), "返回密室", hub_btn_r.size.x - 74.0, 25, TarotRenderer.DS_GILDED_TEXT, 16, 0.0)

	TarotRenderer.draw_torn_strip_button(self, BTN_END_RETRY, font, "再开牌局", 28, "crimson", true, 0.55 + 0.25 * sin(global_time * 3.0), 1.0, "left", " ")
	if win:
		var cal_r := _top_safe_rect(BTN_END_CALAMITY)
		TarotRenderer.draw_bordered_pill(self, cal_r, Color(0.30, 0.08, 0.08, 0.94), TarotRenderer.DS_GILDED, 1.4, 1.0)
		TarotRenderer.draw_text_fit(self, f_bold, cal_r.get_center(), "⚔ 挑战灾厄 %d 阶 ›" % (calamity_level + 1), cal_r.size.x - 16.0, 13, TarotRenderer.DS_GILDED_TEXT, 10, 0.0)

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
	var panel := END_PANEL_RECT

	# 1. 金框底部三圆章前景压边，干净遮住放大立绘的下摆边缘
	var frame_tex := TarotRenderer.get_report_card_frame_cutout()
	if frame_tex != null:
		var sy := panel.size.y / 900.0
		var src_bot := Rect2(0.0, 676.0, 600.0, 224.0)
		var dst_bot := Rect2(panel.position.x, panel.position.y + 676.0 * sy, panel.size.x, 224.0 * sy)
		ci.draw_texture_rect_region(frame_tex, dst_bot, src_bot, Color.WHITE)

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
		ci.draw_rect(Rect2(360.0 - bw * 0.5, mvp_cy - 13.5, bw, 27.0), Color(0.035, 0.028, 0.024, float(band[1])), true)
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, mvp_cy - 13.5), 290.0, Color(TarotRenderer.DS_GILDED, 0.24))
	TarotRenderer.draw_fade_rule(ci, Vector2(360.0, mvp_cy + 13.5), 290.0, Color(TarotRenderer.DS_GILDED, 0.24))
	TarotRenderer.draw_text_fit(ci, f_body, Vector2(360.0, mvp_cy), "MVP · %s  |  第 %d/%d 波" % [mvp_name, wave, MAX_WAVES], 336.0, 15, Color(0.98, 0.94, 0.86, 0.98), 11, 1.4)

	# 3. 底部三枚圆形徽章：放大图标、标签与主数值（带深棕立体投影）
	var mins := int(run_elapsed_sec) / 60
	var secs := int(run_elapsed_sec) % 60
	var chain_num := maxi(run_max_chain_dmg, max_chain * 120)
	var chain_str := "%d,%03d" % [chain_num / 1000, chain_num % 1000] if chain_num >= 1000 else str(chain_num)
	var med_y := panel.position.y + 784.0
	var meds := [
		{"x": panel.position.x + 126.0, "lbl": "完美封蜡", "val": "%d次" % run_perfect_seals, "ico": "wax"},
		{"x": panel.position.x + 304.0, "lbl": "最高连锁", "val": chain_str, "ico": "chain"},
		{"x": panel.position.x + 482.0, "lbl": "耗时", "val": "%02d:%02d" % [mins, secs], "ico": "clock"},
	]
	for md: Dictionary in meds:
		var mx := float(md["x"])
		var ico_c := Vector2(mx, med_y - 38.0)
		var ico_kind := str(md["ico"])
		if ico_kind == "wax":
			ci.draw_circle(ico_c, 16.5, Color(0.84, 0.68, 0.36, 0.22))
			ci.draw_arc(ico_c, 15.0, 0.0, TAU, 24, TarotRenderer.DS_GILDED_TEXT, 2.3, true)
			ci.draw_arc(ico_c, 9.5, 0.0, TAU, 18, TarotRenderer.DS_INK_LIGHT, 1.7, true)
			ci.draw_circle(ico_c, 3.2, TarotRenderer.DS_GILDED_TEXT)
		elif ico_kind == "chain":
			ci.draw_set_transform(ico_c, -0.78, Vector2.ONE)
			ci.draw_arc(Vector2(-6.4, 0.0), 7.4, PI * 0.25, PI * 1.75, 16, TarotRenderer.DS_GILDED_TEXT, 2.8, true)
			ci.draw_arc(Vector2(6.4, 0.0), 7.4, -PI * 0.75, PI * 0.75, 16, TarotRenderer.DS_INK_LIGHT, 2.8, true)
			ci.draw_line(Vector2(-4.4, -6.6), Vector2(4.4, -6.6), TarotRenderer.DS_GILDED_TEXT, 2.5, true)
			ci.draw_line(Vector2(-4.4, 6.6), Vector2(4.4, 6.6), TarotRenderer.DS_INK_LIGHT, 2.5, true)
			ci.draw_line(Vector2(-4.8, 0.0), Vector2(4.8, 0.0), TarotRenderer.DS_GILDED_TEXT, 2.5, true)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			ci.draw_line(ico_c + Vector2(-11.0, -13.0), ico_c + Vector2(11.0, -13.0), TarotRenderer.DS_GILDED_TEXT, 2.5, true)
			ci.draw_line(ico_c + Vector2(-11.0, 13.0), ico_c + Vector2(11.0, 13.0), TarotRenderer.DS_GILDED_TEXT, 2.5, true)
			ci.draw_colored_polygon(PackedVector2Array([
				ico_c + Vector2(-5.5, -10.5), ico_c + Vector2(5.5, -10.5), ico_c + Vector2(0.0, -2.0),
			]), Color(TarotRenderer.DS_GILDED_TEXT, 0.42))
			ci.draw_colored_polygon(PackedVector2Array([
				ico_c + Vector2(-5.8, 11.2), ico_c + Vector2(5.8, 11.2), ico_c + Vector2(0.0, 4.0),
			]), Color(TarotRenderer.DS_GILDED_TEXT, 0.72))
			ci.draw_polyline(PackedVector2Array([
				ico_c + Vector2(-9.0, -12.5), ico_c + Vector2(9.0, 12.5),
				ico_c + Vector2(-9.0, 12.5), ico_c + Vector2(9.0, -12.5),
				ico_c + Vector2(-9.0, -12.5),
			]), TarotRenderer.DS_INK_LIGHT, 2.1, true)
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(mx + 1.0, med_y - 2.5), str(md["lbl"]), 122.0, 19, Color(0.14, 0.08, 0.03, 0.72), 14, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_bold, Vector2(mx, med_y - 4.0), str(md["lbl"]), 122.0, 19, Color(0.95, 0.90, 0.80, 0.98), 14, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(mx + 1.5, med_y + 31.5), str(md["val"]), 126.0, 34, Color(0.18, 0.09, 0.03, 0.88), 20, 0.0)
		TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(mx, med_y + 29.0), str(md["val"]), 126.0, 34, TarotRenderer.DS_GILDED_TEXT, 20, 0.4)

	# 4. 右上角暗红金箔评级贴片（贴图自带约 -14° 倾角，不叠二次旋转）
	var rank_grade := "S+" if (win and (run_perfect_seals >= 4 or calamity_level > 0 or boss_wager_tier >= 2)) else ("S" if win else ("A" if wave >= 7 else ("B" if wave >= 4 else "C")))
	var rank_sub := "宿命掌控" if rank_grade == "S+" else ("秘仪大师" if rank_grade == "S" else ("执牌破局" if rank_grade == "A" else ("灰雾生还" if rank_grade == "B" else "牌局折戟")))
	var stamp_pos := Vector2(panel.end.x - 66.0, panel.position.y + 240.0)
	var patch_size := Vector2(194.0, 187.0)
	var patch_rect := Rect2(stamp_pos - patch_size * 0.5, patch_size)
	var patch_tex := TarotRenderer.get_tex("res://assets/ui/ui_rank_patch_crimson.png")
	if patch_tex != null:
		ci.draw_texture_rect(patch_tex, Rect2(patch_rect.position + Vector2(5.0, 8.0), patch_rect.size), false, Color(0.0, 0.0, 0.0, 0.45))
		ci.draw_texture_rect(patch_tex, patch_rect, false, Color.WHITE if win else Color(0.62, 0.56, 0.54, 1.0))
	else:
		ci.draw_set_transform(stamp_pos, -0.21, Vector2.ONE)
		TarotRenderer.draw_torn_paper_rect(ci, Rect2(-82.0, -68.0, 164.0, 136.0), Color(0.62, 0.11, 0.12, 0.98) if win else Color(0.24, 0.15, 0.13, 0.97), Color(0.94, 0.80, 0.50, 0.78), 77, 6.2, Vector2(4.0, 6.0), 1.0, true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 平行于贴片红面倾角绘制超大暖金「S+」与紧贴下方的「宿命掌控」
	ci.draw_set_transform(stamp_pos, -0.235, Vector2.ONE)
	var grade_pos := Vector2(-5.0, -18.0)
	var grade_shadow := Color(0.22, 0.08, 0.03, 0.95)
	var grade_gold := Color(0.99, 0.88, 0.58, 1.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(3.5, 4.5), rank_grade, 86, grade_shadow, 1.2)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(-1.2, 0.0), rank_grade, 86, grade_shadow, 0.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(1.2, 0.0), rank_grade, 86, grade_shadow, 0.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, -1.2), rank_grade, 86, grade_shadow, 0.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, 1.2), rank_grade, 86, grade_shadow, 0.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos, rank_grade, 86, grade_gold, 1.0)
	TarotRenderer.draw_text_heavy(ci, f_black, grade_pos + Vector2(0.0, -1.5), rank_grade, 86, Color(1.0, 0.96, 0.82, 0.45), 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(0.0, 39.5), rank_sub, 136.0, 25, grade_shadow, 16, 0.0)
	TarotRenderer.draw_text_heavy_fit(ci, f_black, Vector2(-2.0, 37.0), rank_sub, 136.0, 25, Color(0.99, 0.91, 0.68, 1.0), 16, 0.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	TarotRenderer.draw_text_outlined(self, font, center, text, size, col, Color(0.04, 0.025, 0.018, 0.78 * col.a), 1.15)

func _txt_fit(center: Vector2, text: String, max_width: float, size: int, col: Color, min_size: int = 11) -> void:
	TarotRenderer.draw_text_fit(self, font, center, text, max_width, size, col, min_size, 0.9)

func _top_safe_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position.x, maxf(rect.position.y, top_safe_lift + 6.0), rect.size.x, rect.size.y)

func _open_card_inspector(item_id: String, is_relic: bool = false, custom_fusion: Dictionary = {}, board_cell: Vector2i = Vector2i(-1, -1)) -> void:
	if is_relic and not CardData.RELICS.has(item_id):
		return
	if not is_relic and not CardData.has_card(item_id):
		return
	inspect_card_id = item_id
	inspect_is_relic = is_relic
	_mark_discovered(item_id, is_relic)
	inspect_custom_fusion = custom_fusion.duplicate(true)
	inspect_board_cell = board_cell
	inspect_preview_star = 2
	inspect_open_t = 0.0
	inspect_opened_ms = Time.get_ticks_msec()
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
	if sfx != null:
		sfx.play_ui_click()

func _close_card_inspector() -> void:
	inspect_card_id = ""
	inspect_is_relic = false
	inspect_custom_fusion = {}
	inspect_board_cell = Vector2i(-1, -1)
	inspect_open_t = 0.0
	inspect_opened_ms = -1000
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

func _update_inspector_motion(delta: float) -> void:
	# 移动端手牌长按 0.32 秒呼出 3D 陀螺仪鉴赏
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

	inspect_open_t = minf(1.0, inspect_open_t + delta * 4.2)
	if _previous_form_weight > 0.0:
		_previous_form_weight = move_toward(_previous_form_weight, 0.0, delta / 0.22)
		_inspector_shader_mat.set_shader_parameter("previous_weight", smoothstep(0.0, 1.0, _previous_form_weight))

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
		# 2) 桌面端鼠标相对屏幕中心视差 + 呼吸微晃
		var rel := Vector2((hover_pos.x - VIEW_W * 0.5) / (VIEW_W * 0.42), (hover_pos.y - 560.0) / 360.0)
		var idle := Vector2(sin(global_time * 1.35) * 0.16, cos(global_time * 1.05) * 0.12)
		target = Vector2(clampf(rel.x * 0.85 + idle.x, -1.0, 1.0), clampf(rel.y * 0.78 + idle.y, -1.0, 1.0))

	inspect_tilt_target = target
	inspect_tilt = inspect_tilt.lerp(inspect_tilt_target, minf(1.0, delta * 9.0))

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
	# 12_card_inspector_3d_dossier.png — 3D 守卫档案与卡牌鉴赏（黑曜丝绒 × 侦探红线 × 羊皮卷宗）
	var t := inspect_open_t
	var open_a := clampf(t * 1.4, 0.0, 1.0)
	var inv := 1.0 - t
	var open_scale := 1.0 - inv * inv * inv * 0.16

	# 深黑曜石底幕 + 暗金角饰 + 微妙红线侦探背景
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.032, 0.034, 0.038, 0.94 * open_a), true)
	var outer_f := Rect2(18.0, 20.0, VIEW_W - 36.0, VIEW_H - 40.0)
	draw_rect(outer_f, Color(0.56, 0.45, 0.25, 0.52 * open_a), false, 1.6)
	var center := Vector2(VIEW_W * 0.5, 486.0)
	var tilt := inspect_tilt

	if inspect_is_relic:
		_draw_relic_inspector(tilt, open_scale, open_a)
		return

	# 背景侦探红线与黄铜图钉（将卡面与下方档案卷宗视觉串联）
	var pin_l := Vector2(90.0, 368.0)
	var pin_r := Vector2(648.0, 368.0)
	var pin_bl := Vector2(178.0, 804.0)
	var pin_br := Vector2(630.0, 998.0)
	var yarn_c := Color(0.60, 0.13, 0.13, 0.72 * open_a)
	draw_line(Vector2(0.0, 326.0), pin_l, yarn_c, 2.2)
	draw_line(pin_l, pin_bl, yarn_c, 2.2)
	draw_line(pin_l, pin_r, Color(0.60, 0.13, 0.13, 0.42 * open_a), 1.8)
	draw_line(pin_r, Vector2(VIEW_W, 332.0), yarn_c, 2.2)
	draw_line(pin_r, Vector2(0.0, 668.0), Color(0.60, 0.13, 0.13, 0.52 * open_a), 1.8)
	draw_line(Vector2(VIEW_W, 646.0), pin_bl, Color(0.60, 0.13, 0.13, 0.58 * open_a), 2.0)
	for pp in [pin_l, pin_r, pin_bl, pin_br]:
		draw_circle(pp, 5.5, Color(0.76, 0.60, 0.32, open_a))

	# 顶部拼贴标题条：守卫档案 · CARD DOSSIER
	var top_bar := Rect2(88.0, 56.0 + top_safe_lift, VIEW_W - 176.0, 58.0)
	draw_rect(top_bar, Color(0.08, 0.08, 0.09, 0.96 * open_a), true)
	draw_rect(top_bar, Color(0.76, 0.66, 0.48, 0.78 * open_a), false, 1.8)
	_txt_center(top_bar.get_center(), "守卫档案 · CARD DOSSIER", 25, Color(0.95, 0.91, 0.82, open_a))
	_txt_center(Vector2(544.0, 132.0 + top_safe_lift), "DOSSIER NO. 042", 12, Color(0.72, 0.62, 0.42, 0.78 * open_a))

	_soft_pool(center + tilt * 10.0, Vector2(680, 760) * open_scale, Color(CardData.COL_UI_PRIMARY, 0.20 * open_a))
	if grimoire_fx != null:
		var insp_star_bg := inspect_preview_star if (inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2) else int(inspect_custom_fusion.get("star", 1))
		var insp_acc: Color = inspect_custom_fusion.get("accent", _card_def(inspect_card_id).get("color", CardData.COL_GOLD_BRIGHT))
		grimoire_fx.draw_inspector_depth_fx(self, center, tilt, open_a, global_time, insp_star_bg, insp_acc)

	var card_w := 304.0
	var card_h := 452.0
	var local_rect := Rect2(-card_w * 0.5, -card_h * 0.5, card_w, card_h)
	var frame_rect := local_rect.grow_individual(18.0, 24.0, 18.0, 18.0)

	var title_str := ""
	var subtitle_str := ""
	var detail_str := ""
	var stat_str := ""
	var frame_path := "res://assets/ui/frame_unit.png"
	var ctype := CardData.CardType.UNIT
	var card_tex: Texture2D = null
	var data: Dictionary = {}
	var inspect_visual_id := inspect_card_id
	var can_toggle_star := (inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2)

	var base_data: Dictionary = _card_def(inspect_card_id)
	var base_inspect_id := CardData.base_card_id(inspect_card_id)
	data = base_data
	if not inspect_custom_fusion.is_empty():
		data = base_data.duplicate(true)
		for fusion_key in inspect_custom_fusion.keys():
			data[fusion_key] = inspect_custom_fusion[fusion_key]
		data["type"] = CardData.CardType.UNIT
		data["cost"] = base_data.get("cost", 0)
		inspect_visual_id = str(inspect_custom_fusion.get("visual_id", inspect_custom_fusion.get("id", base_inspect_id)))
	else:
		inspect_visual_id = base_inspect_id
	var board_weapons: Array = []
	if inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
		board_weapons = grid_units[inspect_board_cell].get("weapons", [])
		if not board_weapons.is_empty():
			data = CardData.apply_weapons_to_stats(data, board_weapons)
	ctype = int(data["type"])
	title_str = str(data.get("name", base_data.get("name", inspect_card_id)))
	detail_str = _get_card_hint(inspect_card_id)
	var poker_tag := CardData.get_poker_label(inspect_card_id)
	var is_unit_inspect := (ctype == CardData.CardType.UNIT)
	if is_unit_inspect:
		var display_star := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
		frame_path = "res://assets/ui/card_base_t2.png" if (int(data.get("tier", 1)) >= 2 or display_star >= 2) else "res://assets/ui/card_base_t1.png"
		if not inspect_custom_fusion.is_empty():
			detail_str = " · ".join(PackedStringArray(data.get("traits", [])))
		stat_str = "攻 %d   ·   费 %d   ·   射程 %.1f格" % [int(data.get("dmg", data.get("atk", 0))), int(data["cost"]), float(data.get("range", 0.0))]
	elif ctype == CardData.CardType.WEAPON:
		frame_path = "res://assets/ui/frame_spell.png"
		subtitle_str = "%s · 圣器武装 · %s" % [poker_tag, str(data["short"])]
		stat_str = "灵气 %d    每位守卫至多两件" % int(data["cost"])
		detail_str = "融合时继承，撤回时归还手牌"
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
	elif ctype == CardData.CardType.TRAP:
		frame_path = "res://assets/ui/frame_trap.png"
		subtitle_str = "%s · 暗牌陷阱" % poker_tag
		stat_str = "灵气 %d    盖放触发连锁" % int(data["cost"])
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
	else:
		frame_path = "res://assets/ui/frame_spell.png"
		subtitle_str = "%s · 星象术法" % poker_tag
		stat_str = "灵气 %d    立即施放" % int(data["cost"])
		card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)

	var is_unit_mode := (ctype == CardData.CardType.UNIT)
	var frame_tex: Texture2D = TarotRenderer.get_tex(frame_path) if frame_path != "" else null
	if frame_tex == null and is_unit_mode:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
	var inspect_star_for_art := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
	var unit_pop_tex: Texture2D = null
	if is_unit_mode:
		unit_pop_tex = TarotRenderer.unit_texture(inspect_visual_id, inspect_star_for_art)
	var codex_d: Dictionary = CharacterCodex.get_dossier(inspect_visual_id) if is_unit_mode else {}
	if is_unit_mode and not codex_d.is_empty():
		var is_custom_omni := (not inspect_custom_fusion.is_empty() and not bool(inspect_custom_fusion.get("is_mythic", true)))
		if not is_custom_omni:
			title_str = CharacterCodex.get_display_name(inspect_visual_id, title_str)
	if is_unit_mode and CardData.is_upgraded_id(inspect_card_id) and not title_str.ends_with("+"):
		title_str += "+"
	var draw_base_rect := local_rect if is_unit_mode else frame_rect

	var skew_x := 1.0 - absf(tilt.x) * 0.065
	var skew_y := 1.0 - absf(tilt.y) * 0.045
	var rot := tilt.x * 0.055 - 0.035
	var bob := sin(global_time * 2.4) * 4.5

	# Layer 1: 动态阴影
	var sh_center := center - tilt * 22.0 + Vector2(0.0, 22.0)
	draw_set_transform(sh_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, draw_base_rect, false, Color(0.0, 0.0, 0.0, 0.56 * open_a))
	else:
		draw_rect(local_rect, Color(0.0, 0.0, 0.0, 0.56 * open_a), true)

	# Layer 2: 3D 卡底
	var card_center := center + tilt * 8.0
	draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, draw_base_rect, false, Color(1.0, 1.0, 1.0, open_a))
	else:
		draw_rect(local_rect, Color(0.12, 0.10, 0.09, open_a), true)
		TarotRenderer.draw_brass_frame(self, local_rect, 3.0, CardData.COL_GOLD_BRIGHT, true)

	const ART_HEIGHT := 386.0
	var art_center := Vector2(0, -84.0 + bob * 0.65)
	var art_src := CardShowcase.portrait_source_rect(unit_pop_tex)
	if is_unit_mode and unit_pop_tex != null:
		if can_toggle_star:
			art_src = Rect2(Vector2.ZERO, unit_pop_tex.get_size())
		var shadow_off := -tilt * 5.0 + Vector2(6.0, 9.0)
		var cast_size := art_src.size * (ART_HEIGHT / art_src.size.y)
		var cast_r := Rect2(art_center + shadow_off - cast_size * 0.5, cast_size)
		var old_weight := smoothstep(0.0, 1.0, _previous_form_weight)
		var shadow_alpha := 0.23 * open_a
		if old_weight > 0.0:
			var previous := TarotRenderer.unit_texture(inspect_visual_id, 2 if inspect_preview_star == 3 else 3)
			if previous != null:
				draw_texture_rect_region(previous, cast_r, art_src, Color(CardData.COL_INK, shadow_alpha * old_weight))
		draw_texture_rect_region(unit_pop_tex, cast_r, art_src, Color(CardData.COL_INK, shadow_alpha * (1.0 - old_weight)))

	if card_tex != null:
		TarotRenderer.draw_tex_aspect_fill(self, card_tex, draw_base_rect, Color(1.06, 1.04, 1.0, open_a), 0.48, 1.01)
		TarotRenderer.draw_card_holo_foil(self, draw_base_rect, tilt, global_time, CardData.is_upgraded_id(inspect_card_id), true, open_a)

	# 卡面名牌丝带
	var name_y := local_rect.position.y + card_h * 0.83
	var ban_r := Rect2(local_rect.position.x + 20.0, name_y - 22.0, card_w - 40.0, 42.0)
	TarotRenderer.draw_gradient_ribbon(self, ban_r, CardData.COL_UI_SURFACE, CardData.COL_BRASS_LIGHT, open_a)
	_txt_fit(ban_r.get_center(), title_str, ban_r.size.x - 16, 23 if is_unit_mode else 26, Color(CardData.COL_UI_TEXT, open_a), 15)

	if is_unit_mode:
		TarotRenderer.draw_poker_pip(self, font, Vector2(0, 192), CardData.get_card_suit(inspect_card_id), CardData.get_card_rank(inspect_card_id), 1.15, open_a)
	else:
		var cost_c := local_rect.position + Vector2(34.0, 36.0)
		draw_circle(cost_c, 23.0, Color(0.14, 0.10, 0.06, open_a))
		draw_arc(cost_c, 23.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT, open_a), 2.8)
		var insp_cost_txt := "融" if (int(data.get("tier", 1)) >= 2 and int(data.get("cost", 0)) == 0) else str(data["cost"])
		_txt_center(cost_c, insp_cost_txt, 20 if insp_cost_txt == "融" else 23, Color(CardData.COL_GOLD_BRIGHT, open_a))
		TarotRenderer.draw_poker_pip(self, font, local_rect.position + Vector2(card_w - 38.0, 36.0), CardData.get_card_suit(inspect_card_id), CardData.get_card_rank(inspect_card_id), 1.25, open_a)

	# Layer 3: 破框前景层
	var fg_center := center + tilt * Vector2(24.0, 12.0) if is_unit_mode else center + tilt * 28.0
	draw_set_transform(fg_center, rot * 1.15, Vector2(skew_x, skew_y) * open_scale)
	var used_gpu_sprite := false
	if ctype == CardData.CardType.WEAPON and card_tex == null:
		var wc := Vector2(0.0, -48.0 + bob)
		TarotRenderer.draw_weapon_emblem(self, wc, inspect_visual_id, 90.0, open_a)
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
			CardShowcase.configure_portrait_shader(_inspector_shader_mat, global_time, tilt, data.get("accent", CardData.COL_GOLD_BRIGHT), 0.82 if preview_star >= 2 else 0.62, 0.76 if preview_star >= 3 else 0.54)
			used_gpu_sprite = true
		elif unit_pop_tex != null:
			var art_size := art_src.size * (ART_HEIGHT / art_src.size.y)
			draw_texture_rect_region(unit_pop_tex, Rect2(art_center - art_size * 0.5, art_size), art_src, Color(Color.WHITE, open_a))
		else:
			draw_circle(hc, 112.0, Color(CardData.COL_GOLD_BRIGHT, 0.16 * open_a))
			TarotRenderer.draw_guardian(self, hc, inspect_visual_id, int(data.get("tier", 1)), 0.0, 0.0, 252.0, 0.0, Vector2.ZERO, data.get("accent", CardData.COL_GOLD_BRIGHT), preview_star)
	if not used_gpu_sprite and _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 左上倾斜撕纸品阶标签（原典合体 · 2★ 等）
	var tier_lbl := "原典合体 · %d★" % inspect_star_for_art if (is_unit_mode and int(data.get("tier", 1)) >= 2) else ("守卫档案 · %d★" % inspect_star_for_art if is_unit_mode else subtitle_str)
	draw_set_transform(Vector2(182.0, 206.0), -0.10, Vector2.ONE)
	draw_rect(Rect2(-132.0, -26.0, 264.0, 52.0), Color(0.89, 0.84, 0.73, 0.96 * open_a), true)
	draw_rect(Rect2(-132.0, -26.0, 264.0, 52.0), Color(0.28, 0.22, 0.14, 0.82 * open_a), false, 1.5)
	_txt_fit(Vector2.ZERO, tier_lbl, 240.0, 21, Color(0.11, 0.09, 0.07, open_a), 14)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 右上角切换冠位/原典胶囊（对齐 12 设计稿）
	if can_toggle_star:
		var star_btn := BTN_INSPECT_STAR
		var star_lbl := "切换 2★ 原典" if inspect_preview_star >= 3 else "切换 3★ 冠位"
		TarotRenderer.draw_ornate_button(self, star_btn, font, star_lbl, 16, "gold" if inspect_preview_star >= 3 else "slate", true)

	# 底部档案拼贴板（羊皮纸主标题 + 三枚黄铜蜡封属性圆章 + 底部撕纸技能条）
	var board_r := Rect2(56.0, 764.0, VIEW_W - 112.0, 356.0)
	draw_rect(board_r.grow(5.0), Color(0.0, 0.0, 0.0, 0.52 * open_a), true)
	draw_rect(board_r, Color(0.11, 0.105, 0.098, 0.96 * open_a), true)
	draw_rect(board_r, Color(0.50, 0.40, 0.23, 0.72 * open_a), false, 1.8)

	# 顶部拼贴白底条（配方或称号）
	var strip_top := Rect2(84.0, 788.0, VIEW_W - 168.0, 54.0)
	draw_rect(strip_top, Color(0.89, 0.84, 0.74, 0.96 * open_a), true)
	draw_rect(strip_top, Color(0.26, 0.20, 0.14, 0.75 * open_a), false, 1.4)
	var top_heading := title_str
	if is_unit_mode and not codex_d.is_empty():
		var omni := not inspect_custom_fusion.is_empty() and not bool(inspect_custom_fusion.get("is_mythic", true))
		top_heading = detail_str if omni else (str(codex_d.get("title", title_str)) + " · " + title_str)
	elif not subtitle_str.is_empty():
		top_heading = subtitle_str
	_txt_fit(strip_top.get_center(), top_heading, strip_top.size.x - 24.0, 22, Color(0.11, 0.09, 0.07, open_a), 14)

	# 三枚黄铜浮雕属性圆章
	var m_vals: Array = []
	if is_unit_mode:
		m_vals = [
			["攻", str(int(data.get("dmg", data.get("atk", 0))))],
			["灵气", str(int(data.get("cost", 0)))],
			["射程", "%.1f格" % float(data.get("range", 0.0))]
		]
	else:
		m_vals = [
			["灵气", str(int(data.get("cost", 0)))],
			["牌点", poker_tag],
			["品阶", "秘仪"]
		]
	for mi in range(3):
		var mc := Vector2(180.0 + float(mi) * 180.0, 916.0)
		draw_circle(mc + Vector2(0, 4), 48.0, Color(0.0, 0.0, 0.0, 0.50 * open_a))
		draw_circle(mc, 46.0, Color(0.46, 0.36, 0.19, 0.96 * open_a))
		draw_circle(mc, 40.0, Color(0.26, 0.20, 0.11, 0.98 * open_a))
		draw_arc(mc, 46.0, 0.0, TAU, 32, Color(0.84, 0.69, 0.39, 0.92 * open_a), 2.4)
		draw_arc(mc, 38.0, 0.0, TAU, 28, Color(0.68, 0.54, 0.29, 0.65 * open_a), 1.2)
		_txt_center(mc + Vector2(0.0, -15.0), str(m_vals[mi][0]), 15, Color(0.86, 0.76, 0.54, open_a))
		_txt_fit(mc + Vector2(0.0, 12.0), str(m_vals[mi][1]), 72.0, 24, Color(0.98, 0.92, 0.78, open_a), 14)

	# 底部撕纸技能/档案条
	var skill_strip := Rect2(82.0, 994.0, VIEW_W - 164.0, 102.0)
	draw_rect(skill_strip, Color(0.90, 0.85, 0.74, 0.96 * open_a), true)
	draw_rect(skill_strip, Color(0.28, 0.22, 0.15, 0.75 * open_a), false, 1.4)
	var body_txt := detail_str
	if is_unit_mode and not codex_d.is_empty():
		var preview_star2 := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
		var quote := str(codex_d.get("ult_line" if preview_star2 >= 3 else "deploy_line", ""))
		var d_body := str(codex_d.get("crown_note" if preview_star2 >= 3 else "dossier", ""))
		body_txt = (quote + " " + d_body).strip_edges()
	elif str(CardData.CARD_LORE.get(inspect_card_id, "")) != "":
		body_txt = detail_str + " · " + str(CardData.CARD_LORE.get(inspect_card_id, ""))
	_draw_wrapped_lines(VIEW_W * 0.5, skill_strip.position.y + 32.0, body_txt, 28, 22.0, 16, Color(0.13, 0.10, 0.08, open_a))

	# 底部退场提示
	_txt_center(Vector2(VIEW_W * 0.5, 1184.0), "««   ✦  轻触空白处返回  ✦   »»", 16, Color(0.82, 0.72, 0.50, 0.90 * open_a))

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
	hub_vault_open = false
	menu_open = false
	confirm_new_game = false
	if show_welcome_if_first and not hub_intro_seen:
		hub_intro_seen = true
		hub_intro_open = false
		if not suppress_run_save:
			_save_meta_save()
		_show_toast("欢迎步入缄默密室：点击入座开局，或切换下方五槽入口")
	if sfx != null:
		sfx.play_ui_click()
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
		prologue_cards_flipped = [false, false, false]
		prologue_card_flip_t = [0.0, 0.0, 0.0]
		prologue_seal_crushed = false
		prologue_seal_t = 0.0
		if sfx != null:
			sfx.play_ui_click()
	)

func _finish_prologue() -> void:
	if not prologue_seen:
		prologue_seen = true
		if not suppress_run_save:
			_save_meta_save()
	if sfx != null:
		sfx.play_page_turn(1)
	if prologue_return_target == "hub":
		_transit_to("缄 默 密 室", "「牌座已为你留出，执牌人」", func() -> void:
			_enter_world_hub(true)
		)
	elif prologue_return_target == "chronicle":
		_transit_to("钟 楼 纪 事", "", func() -> void:
			phase = Phase.CHRONICLE
		)
	else:
		_transit_to("初 始 契 约", "「缔结旧世誓约，开启牌桌试炼」", func() -> void:
			phase = Phase.PACT_PICK
			pact_enter_t = 0.0
			hover_pick_idx = -1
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
	for pi in range(3):
		if not prologue_cards_flipped[pi]:
			prologue_cards_flipped[pi] = true
			prologue_card_flip_t[pi] = 0.01
			if grimoire_fx != null:
				grimoire_fx.emit_card_dust(_prologue_card_rect(pi).get_center(), CardData.COL_GOLD_BRIGHT, 16, 60.0, 180.0, 0.48)
			if sfx != null:
				sfx.play_page_turn(1)
			return
	if not prologue_seal_crushed:
		prologue_seal_crushed = true
		prologue_seal_t = 0.0
		if grimoire_fx != null:
			grimoire_fx.emit_card_dust(Vector2(VIEW_W * 0.5, 962.0), CardData.COL_WAX_LIGHT, 28, 90.0, 280.0, 0.56)
		if sfx != null:
			sfx.play_fusion()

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
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.96, 0.94, 0.90, 1.0) if has_pro_art else Color(0.52, 0.46, 0.40, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.015, 0.012, 0.20 if has_pro_art else 0.54), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 28)

	# 顶部无框双语仪式标题（贴合背景山花冠饰，移除多余分隔线与红点）
	var pro_black_f := TarotRenderer.font_display_black()
	var pro_bold_f := TarotRenderer.font_display_bold()
	var pro_latin_f := TarotRenderer.font_latin_caps()
	TarotRenderer.draw_text_outlined(self, pro_latin_f, Vector2(VIEW_W * 0.5, 92.0 + top_safe_lift), "CHAPTER 0 · 序章", 17, TarotRenderer.DS_GILDED_TEXT, Color(0.03, 0.02, 0.015, 0.92), 1.3)
	TarotRenderer.draw_text_outlined(self, pro_latin_f, Vector2(VIEW_W * 0.5, 118.0 + top_safe_lift), "TAROT ROGUELIKE PRELUDE", 11, Color(TarotRenderer.DS_MUTED.r, TarotRenderer.DS_MUTED.g, TarotRenderer.DS_MUTED.b, 0.90), Color(0.03, 0.02, 0.015, 0.88), 0.9)
	TarotRenderer.draw_gothic_corner_button(self, _top_safe_rect(BTN_PROLOGUE_SKIP), pro_bold_f, "跳 过", 14, 0.82, true)

	var flipped_count := 0
	var last_flipped_idx := -1
	for k in range(3):
		if prologue_cards_flipped[k]:
			flipped_count += 1
			last_flipped_idx = k

	# 按 [0, 2, 1] 景深顺序绘制，保证中主牌永远叠压左右后景牌前方
	var tilts := [-0.105, 0.115, 0.095]
	var draw_order: Array[int] = [0, 2, 1]
	for i: int in draw_order:
		var card_def: Dictionary = PROLOGUE_ARCANA[i]
		var r := _prologue_card_rect(i)
		var is_center: bool = (i == 1)
		var bob := sin(global_time * 1.9 + float(i) * 1.3) * (4.0 if is_center else 2.5)
		var center := r.get_center() + Vector2(0.0, bob)
		var ft := prologue_card_flip_t[i]
		var cos_x := absf(cos(ft * PI))
		var scale_x := maxf(0.06, cos_x)
		var show_face := (ft >= 0.5)
		var is_next: bool = (not prologue_cards_flipped[i] and i == flipped_count)
		var depth_tint := Color.WHITE if is_center else Color(0.84, 0.82, 0.80, 1.0)

		var tilt: float = tilts[i]
		# 中主牌或待翻焦点牌：暖金聚光辉光与金色星尘粒子
		if is_center or is_next:
			var g_mul := 1.15 if is_center else 0.95
			var g_r := Rect2(center - r.size * 0.72 * g_mul, r.size * 1.44 * g_mul)
			var g_alpha := (0.28 if is_center else 0.22) + 0.10 * sin(global_time * 3.8 + float(i))
			draw_texture_rect(VfxTextures.soft_glow(), g_r, false, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, g_alpha))
			if is_center:
				for si in range(10):
					var fsi := float(si)
					var sa := fsi * TAU / 10.0 + global_time * 0.35
					var dist_x := r.size.x * 0.56 + sin(global_time * 1.4 + fsi) * 14.0
					var dist_y := r.size.y * 0.44 + cos(global_time * 1.1 + fsi * 1.7) * 20.0
					var sp := center + Vector2(cos(sa) * dist_x, sin(sa) * dist_y)
					var spar_a := (0.40 + 0.50 * sin(global_time * 3.6 + fsi * 2.1))
					draw_circle(sp, 1.8 + fmod(fsi, 2.0) * 0.8, Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, spar_a))

		draw_set_transform(center, tilt, Vector2(scale_x, 1.0))
		var local_r := Rect2(-r.size * 0.5, r.size)
		# 柔和投影增强立体层次
		draw_rect(Rect2(local_r.position + Vector2(4.0, 12.0), local_r.size), Color(0.0, 0.0, 0.0, 0.52 if is_center else 0.44), true)
		if not show_face:
			# 保持牌背花纹纯净，不再用大红火漆或大字遮挡原画纹饰
			TarotRenderer.draw_card_back(self, local_r, 0.48 if is_next else 0.06, 1.0)
			if not is_center:
				draw_rect(local_r, Color(0.04, 0.03, 0.05, 0.24), true)
			if is_next:
				draw_rect(local_r.grow(1.5), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.72 + 0.22 * sin(global_time * 4.2)), false, 2.4)
		else:
			var acc: Color = card_def["accent"]
			var frame_tex := TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
			# 外层鎏金辉光边
			if is_center:
				draw_rect(local_r.grow(2.5), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.78), false, 3.0)
			draw_rect(local_r, Color(0.08, 0.065, 0.05, 0.99), true)
			# 高清原画大比例铺展（贴合卡面比例消除上下黑边）
			var art_r := Rect2(-local_r.size.x * 0.44, -local_r.size.y * 0.44, local_r.size.x * 0.88, local_r.size.y * 0.88)
			var art_id := str(card_def["card"])
			var ctex := TarotRenderer.get_tex("res://assets/cards/%s.png" % art_id)
			if ctex == null:
				ctex = TarotRenderer.unit_texture(art_id, 2)
			if ctex != null:
				TarotRenderer.draw_tex_aspect_fill(self, ctex, art_r, Color(depth_tint.r * 1.04, depth_tint.g * 1.01, depth_tint.b * 0.96, 1.0), 0.32, 1.06)
			else:
				TarotRenderer.draw_guardian(self, art_r.get_center(), art_id, 2, 0.0, 0.0, 150.0, global_time, Vector2.ZERO)
			# 叠加新艺术鎏金花框（仅作为装饰边）
			draw_rect(art_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.86), false, 2.0)
			if frame_tex != null:
				draw_rect(local_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.88), false, 2.4)
				draw_rect(local_r.grow(-5.0), Color(acc.r, acc.g, acc.b, 0.52), false, 1.1)
			else:
				TarotRenderer.draw_brass_frame(self, local_r, 2.2, acc, true)
			# 顶部窄羊皮金边名条：罗马数字 · 牌名
			var top_lbl_r := Rect2(-local_r.size.x * 0.38, -local_r.size.y * 0.468, local_r.size.x * 0.76, 26.0 if is_center else 22.0)
			draw_rect(top_lbl_r, Color(0.92, 0.87, 0.76, 0.96), true)
			draw_rect(top_lbl_r, Color(0.32, 0.24, 0.14, 0.90), false, 1.3)
			TarotRenderer.draw_text_heavy_fit(self, pro_bold_f, top_lbl_r.get_center(), "%s · %s" % [str(card_def["roman"]), str(card_def["title"]).replace(" ", "")], top_lbl_r.size.x - 10.0, 14 if is_center else 12, TarotRenderer.DS_INK_DARK, 10, 0.0)
			# 底部典雅羊皮米白燕尾缎带铭牌（彻底移除丑陋黑底三行小字）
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
				draw_colored_polygon(wing_pts, Color(0.76, 0.67, 0.50, 0.96))
				draw_polyline(PackedVector2Array([wing_pts[0], wing_pts[1], wing_pts[2], wing_pts[3], wing_pts[4]]), Color(0.32, 0.24, 0.14, 0.90), 1.2, true)
			draw_rect(Rect2(rib_r.position + Vector2(0.0, 3.0), rib_r.size), Color(0.0, 0.0, 0.0, 0.40), true)
			draw_rect(rib_r, Color(0.93, 0.88, 0.76, 0.98), true)
			draw_rect(rib_r, Color(0.42, 0.30, 0.16, 0.92), false, 1.5)
			draw_rect(rib_r.grow(-2.5), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.65), false, 0.9)
			var clean_name := str(card_def["title"]).replace(" ", "")
			TarotRenderer.draw_text_heavy_fit(self, pro_bold_f, rib_r.get_center(), clean_name, rib_r.size.x - 14.0, 20 if is_center else 16, TarotRenderer.DS_INK_DARK, 12, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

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
	# 顶部撕裂口正中超大猩红火漆大章
	var all_done := (flipped_count >= 3)
	var seal_pulse := 0.6 + 0.4 * sin(global_time * 4.5)
	if all_done and not prologue_seal_crushed:
		_soft_pool(Vector2(360.0, 1024.0), Vector2(180.0, 180.0), Color(TarotRenderer.DS_WAX_BRIGHT.r, TarotRenderer.DS_WAX_BRIGHT.g, TarotRenderer.DS_WAX_BRIGHT.b, 0.28 * seal_pulse))
	TarotRenderer.draw_wax_seal(self, Vector2(360.0, 1024.0), 46.0)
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
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(1.02, 0.98, 0.95, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.016, 0.014, 0.018, 0.18), true)
	_soft_pool(Vector2(360.0, 580.0), Vector2(720.0, 920.0), Color(0.86, 0.68, 0.40, 0.14))
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 1, 20)

	# 顶部左右细金装饰框 + 返回图标 + 右上燕尾丝带 PACT OF ZERO
	TarotRenderer.draw_tool_icon(self, _top_safe_rect(BTN_ARCHIVE_BACK), "back")
	var ribbon_r := Rect2(506.0, 46.0 + top_safe_lift, 166.0, 30.0)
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

	for i in range(CardData.STARTER_PACTS.size()):
		var pk: Dictionary = CardData.STARTER_PACTS[i]
		var rect := _pact_card_rect(i)
		var enter_u := clampf((pact_enter_t - float(i) * 0.14) / 0.52, 0.0, 1.0)
		var enter_e := 1.0 - pow(1.0 - enter_u, 3.0)
		var is_hov := (i == hover_pick_idx)
		var is_center := (i == 1)
		rect.position.y += lerpf(42.0, 0.0, enter_e)
		if is_hov:
			rect.position.y -= 14.0
		var tilt := -0.028 if i == 0 else (0.028 if i == 2 else 0.0)
		var bob := sin(global_time * 2.2 + float(i) * 1.1) * 3.0
		var cx := rect.get_center().x
		var cy := rect.get_center().y
		if grimoire_fx != null and enter_e > 0.15:
			grimoire_fx.draw_pact_aura(self, Vector2(cx, cy), str(pk["id"]), global_time, is_hov or is_center)

		var ftex := TarotRenderer.get_tex(str(pk["frame"]))
		var frect := rect.grow_individual(8.0, 12.0, 8.0, 8.0)
		var is_focus := is_hov or (hover_pick_idx < 0 and is_center)
		if is_focus:
			_soft_pool(Vector2(cx, cy), rect.size * 1.75, Color(TarotRenderer.DS_GILDED, 0.36))
			for sp_i in range(6):
				var sx := cx + sin(global_time * 1.5 + float(sp_i) * 2.3 + float(i)) * (rect.size.x * 0.54)
				var sy := cy + cos(global_time * 1.2 + float(sp_i) * 1.9 + float(i)) * (rect.size.y * 0.48)
				draw_circle(Vector2(sx, sy), 2.1, Color(TarotRenderer.DS_GILDED_TEXT, 0.68))

		draw_set_transform(Vector2(cx, cy), tilt, Vector2.ONE)
		var loc_r := Rect2(-rect.size * 0.5, rect.size)
		var loc_fr := Rect2(frect.position - Vector2(cx, cy), frect.size)
		if is_focus:
			# 选中/聚焦卡柔和金色外发光 + 四角复古 L 型亮金角标
			draw_rect(loc_fr.grow(7.0), Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.16), true)
			draw_rect(loc_fr.grow(3.0), Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.38), false, 2.0)
			var cb := 20.0
			var g_br := loc_fr.grow(5.5)
			var br_col := Color(TarotRenderer.DS_GILDED_TEXT.r, TarotRenderer.DS_GILDED_TEXT.g, TarotRenderer.DS_GILDED_TEXT.b, 0.92)
			draw_polyline(PackedVector2Array([g_br.position + Vector2(0.0, cb), g_br.position, g_br.position + Vector2(cb, 0.0)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.end.x - cb, g_br.position.y), Vector2(g_br.end.x, g_br.position.y), Vector2(g_br.end.x, g_br.position.y + cb)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.position.x, g_br.end.y - cb), Vector2(g_br.position.x, g_br.end.y), Vector2(g_br.position.x + cb, g_br.end.y)]), br_col, 2.6, true)
			draw_polyline(PackedVector2Array([Vector2(g_br.end.x - cb, g_br.end.y), g_br.end, Vector2(g_br.end.x, g_br.end.y - cb)]), br_col, 2.6, true)
		if ftex != null:
			draw_texture_rect(ftex, Rect2(loc_fr.position + Vector2(2.0, 10.0), loc_fr.size), false, Color(0.0, 0.0, 0.0, 0.58))
			draw_texture_rect(ftex, loc_fr, false, Color(1.08, 1.06, 1.02, 1.0) if is_hov else Color.WHITE)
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

		# 卡片下方：细金垂链 + 古铜大圆章法器（去大黑框）+ 毛边羊皮短签
		var rdata: Dictionary = CardData.RELICS[str(pk["relic"])]
		var medal_c := Vector2(cx, frect.end.y + 62.0)
		var chain_top := frect.end.y + 2.0
		var chain_bot := medal_c.y - 36.0
		var link_y := chain_top
		while link_y < chain_bot:
			draw_arc(Vector2(cx, link_y + 3.0), 3.0, 0.0, TAU, 10, TarotRenderer.DS_BRONZE_TOP, 1.4, true)
			link_y += 7.0
		TarotRenderer.draw_diamond(self, Vector2(cx, chain_top), 3.5, TarotRenderer.DS_GILDED_TEXT)
		# 古铜雕纹圆章
		draw_circle(medal_c + Vector2(0.0, 5.0), 38.0, Color(0.0, 0.0, 0.0, 0.54))
		draw_circle(medal_c, 37.0, Color(0.32, 0.26, 0.16, 0.98))
		draw_circle(medal_c, 32.0, Color(0.20, 0.16, 0.10, 0.98))
		draw_arc(medal_c, 36.0, 0.0, TAU, 36, TarotRenderer.DS_GILDED_TEXT if is_hov else TarotRenderer.DS_BRONZE_TOP, 2.2, true)
		draw_arc(medal_c, 29.0, 0.0, TAU, 32, Color(TarotRenderer.DS_GILDED, 0.55), 1.1, true)
		TarotRenderer.draw_relic_icon(self, medal_c, 26.0, rdata["symbol"], true)

		# 毛边羊皮短签
		var short_r := Rect2(cx - 94.0, medal_c.y + 52.0, 188.0, 42.0)
		TarotRenderer.draw_torn_paper_rect(self, short_r, Color(0.92, 0.88, 0.79, 0.98), Color(0.46, 0.36, 0.22, 0.65), 173 + i * 19, 3.0, Vector2(2.0, 4.0), 1.0, false)
		TarotRenderer.draw_text_heavy_fit(self, f_black, short_r.get_center(), str(rdata["short"]), short_r.size.x - 16.0, 16, TarotRenderer.DS_INK_DARK, 11, 0.0)

	# 底部撕纸火漆仪式条（火漆顶置居中）+ 英文副标
	var foot_r := Rect2(108.0, 1086.0, 504.0, 82.0)
	TarotRenderer.draw_torn_strip_button(self, foot_r, font, "按碎火漆 · 缔结誓约", 28, "crimson", true, 0.45 + 0.25 * sin(global_time * 3.0), 1.0, "top_center", " ")
	TarotRenderer.draw_safety_pin(self, Vector2(184.0, 1082.0), -0.68, 0.92, 0.94)
	TarotRenderer.draw_safety_pin(self, Vector2(548.0, 1088.0), 0.72, 0.92, 0.94)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(360.0, 1212.0), "TAP TO BREAK SEAL & FORGE THE OATH", 540.0, 12, Color(TarotRenderer.DS_INK_SECONDARY, 0.82), 9, 0.0)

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

	# 原典神兽双层璀璨金光外晕 / 悬停金光反馈
	if unlocked and is_mythic:
		var pulse := 0.76 + 0.24 * sin(global_time * 3.0 + float(global_idx))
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
		_draw_archive_padlock(art_r.get_center() + Vector2(0.0, 16.0), alpha)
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
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color.WHITE)
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.055, 0.048, 0.058, 1.0), true)

	# 内部陈列区柔和黑曜遮罩，彻底消除背景左上斜穿页签与卡牌的金线，保留外框四角雕花
	var inner_r := Rect2(42.0, 128.0, VIEW_W - 84.0, 1020.0)
	draw_rect(inner_r, Color(0.052, 0.048, 0.054, 0.88), true)
	draw_rect(inner_r, Color(TarotRenderer.DS_GILDED.r, TarotRenderer.DS_GILDED.g, TarotRenderer.DS_GILDED.b, 0.24), false, 1.2)
	_soft_pool(Vector2(360.0, 560.0), Vector2(680.0, 740.0), Color(TarotRenderer.DS_GILDED, 0.09))

	# 顶部左标题区（< 秘仪牌典 / ARCANA CODEX）
	var top_y := 40.0 + top_safe_lift * 0.4
	var back_c := _top_safe_rect(BTN_ARCHIVE_BACK).get_center()
	TarotRenderer.draw_text_outlined(self, f_black, back_c, "‹", 34, CardData.COL_GOLD_BRIGHT, Color(0.03, 0.02, 0.02, 0.94), 1.4)
	TarotRenderer.draw_text_outlined(self, f_black, Vector2(148.0, top_y + 18.0), "秘仪牌典", 34, TarotRenderer.DS_GILDED_TEXT, Color(0.04, 0.025, 0.015, 0.95), 1.6)
	TarotRenderer.draw_text_fit(self, f_caps, Vector2(148.0, top_y + 46.0), "ARCANA CODEX", 168.0, 11, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.88), 9, 0.6)

	# 顶部右三枚圆润闭合资源状态胶囊（配微矢量图标）+ 齿轮设置
	var pill_y := top_y + 6.0
	var p1 := Rect2(292.0, pill_y, 114.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, p1, Color(0.08, 0.072, 0.088, 0.94), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.65), 1.2, 1.0)
	TarotRenderer.draw_diamond(self, Vector2(p1.position.x + 19.0, p1.get_center().y), 5.5, CardData.COL_IVORY_LIGHT)
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p1.get_center().x + 10.0, p1.get_center().y), "%d" % stardust, p1.size.x - 38.0, 14, CardData.COL_IVORY_LIGHT, 11, 0.8)
	var p2 := Rect2(414.0, pill_y, 102.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, p2, Color(0.08, 0.072, 0.095, 0.94), Color(0.62, 0.46, 0.92, 0.72), 1.2, 1.0)
	TarotRenderer.draw_diamond(self, Vector2(p2.position.x + 18.0, p2.get_center().y), 5.5, Color(0.76, 0.58, 1.0, 1.0))
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p2.get_center().x + 10.0, p2.get_center().y), "%d" % maxi(highest_wave * 120 + race_matches * 45, 420), p2.size.x - 36.0, 14, Color(0.88, 0.80, 1.0, 1.0), 11, 0.8)
	var p3 := Rect2(524.0, pill_y, 124.0, 34.0)
	TarotRenderer.draw_bordered_pill(self, p3, Color(0.13, 0.064, 0.072, 0.94), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.72), 1.2, 1.0)
	var eye_c := Vector2(p3.position.x + 19.0, p3.get_center().y)
	draw_arc(eye_c, 5.5, 0.0, TAU, 14, Color(0.96, 0.46, 0.44, 0.95), 1.3, true)
	draw_circle(eye_c, 2.2, Color(1.0, 0.74, 0.68, 0.98))
	TarotRenderer.draw_text_fit(self, f_bold, Vector2(p3.get_center().x + 10.0, p3.get_center().y), "厄兆: %d阶" % calamity_level, p3.size.x - 34.0, 13, CardData.COL_IVORY_LIGHT, 10, 0.8)
	TarotRenderer.draw_tool_icon(self, _top_safe_rect(BTN_ARCHIVE_GEAR), "menu", menu_open)

	# 四枚哥特铭牌筛选页签（复用 ui_gothic_tag_plaque.png，略收窄左右扩边避免尖耳互碰）+ 右侧收藏进度条
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var tabs := ["全部", "守卫", "陷阱", "神兽配方"]
	for idx in range(tabs.size()):
		var rect := _archive_tab_rect(idx)
		var draw_r := rect.grow_individual(3.0, 5.0, 3.0, 5.0)
		var active := (archive_tab == idx)
		if active:
			_soft_pool(rect.get_center(), Vector2(rect.size.x + 36.0, 60.0), Color(TarotRenderer.DS_GILDED, 0.30))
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

	# 3×3 塔罗陈列网格（支持左右滑页）
	var items := _get_archive_items()
	var pages := maxi(1, ceili(float(items.size()) / float(ARCHIVE_PER_PAGE)))
	var alpha := smoothstep(0.0, 0.24, archive_reveal_t)
	for page in range(maxi(floori(archive_scroll_page), 0), mini(ceili(archive_scroll_page) + 1, pages)):
		for idx in range(page * ARCHIVE_PER_PAGE, mini((page + 1) * ARCHIVE_PER_PAGE, items.size())):
			var local_i := idx % ARCHIVE_PER_PAGE
			var rect := _archive_card_rect(local_i, page)
			if rect.grow(12.0).intersects(ARCHIVE_BOOK_RECT):
				_draw_archive_item(items[idx], rect, page == archive_page and local_i == archive_hover_idx and not archive_touch_active, alpha, idx)

	# 底部紧凑翻页指示（多页时显示，复刻铭牌小托底）
	if pages > 1:
		var page_num := clampi(roundi(archive_scroll_page), 0, pages - 1)
		if tex_tag != null:
			draw_texture_rect(tex_tag, BTN_ARCHIVE_PREV.grow_individual(12.0, 2.0, 12.0, 2.0), false, Color(0.86, 0.80, 0.72, 0.90 if page_num > 0 else 0.36))
			draw_texture_rect(tex_tag, BTN_ARCHIVE_NEXT.grow_individual(12.0, 2.0, 12.0, 2.0), false, Color(0.86, 0.80, 0.72, 0.90 if page_num < pages - 1 else 0.36))
		TarotRenderer.draw_tool_icon(self, BTN_ARCHIVE_PREV, "prev", false, 1.0 if page_num > 0 else 0.35)
		TarotRenderer.draw_tool_icon(self, BTN_ARCHIVE_NEXT, "next", false, 1.0 if page_num < pages - 1 else 0.35)
		TarotRenderer.draw_text_outlined(self, f_bold, Vector2(360.0, BTN_ARCHIVE_NEXT.get_center().y), "%d / %d" % [page_num + 1, pages], 16, TarotRenderer.DS_GILDED_TEXT, Color(0.03, 0.02, 0.015, 0.94), 1.1)

	# 底部五槽主城导航栏（高亮第 2 槽「牌典」）
	var nav_badges := ["" if hub_daily_claimed else "1", "", "", "", ""]
	TarotRenderer.draw_hub_nav_bar(self, font, 1, VIEW_W, VIEW_H - bottom_safe_lift, global_time, nav_badges)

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
		phase = Phase.CHAPTER_CARD
		if sfx != null:
			sfx.play_ui_click()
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
		phase = Phase.CHAPTER_CARD
		if sfx != null:
			sfx.play_ui_click()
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
	var msg := ""
	match choice_id:
		"sacrifice_fuse":
			hp = maxi(200, hp - 500)
			var t2_pool := ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"]
			var pick: String = t2_pool[rng.randi_range(0, t2_pool.size() - 1)]
			draw_pile.append(pick)
			_mark_discovered(pick, false)
			mana += 3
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
			var bname := str(CardData.CARDS.get(burned, {}).get("name", "旧牌")) if burned != "" else "旧牌"
			msg = "焚毁【%s】，铭刻【灵魂收割】与【暗牌回响】入库！" % bname
		"share_mana":
			hp = mini(MAX_HP, hp + 600)
			draw_pile.append("spike_trap")
			draw_pile.append("eclipse_mirror")
			_mark_discovered("spike_trap", false)
			_mark_discovered("eclipse_mirror", false)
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
					msg = "血契觉醒：【%s】直接升华至 ★★★ 冠位！" % _unit_display_name(uu)
					break
			if not upgraded:
				draw_pile.append("fusion_pact")
				_mark_discovered("fusion_pact", false)
				mana += 4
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
			msg = "稳健补牌：【融合契约】与【秘典抽牌】已入库"
	if sfx != null:
		sfx.play_chain(2)
	_open_chapter_or_prep(msg)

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
	# 斜切电影海报 Cut-in（零对话框，零打字机，2.35s 自动入场或轻触跳过）
	var intro_e := 1.0 - pow(1.0 - clampf(chapter_cutin_t / 0.34, 0.0, 1.0), 3.0)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.018, 0.014, 0.012, 0.84 * intro_e), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, 24)

	# 全宽斜切深红/黑金海报条幅
	var band_col := Color(0.32, 0.07, 0.07, 0.96) if chapter_is_boss else Color(0.11, 0.082, 0.056, 0.96)
	var rim_col := Color(0.92, 0.30, 0.26, 0.95) if chapter_is_boss else CardData.COL_GOLD_BRIGHT
	var slide_x := (1.0 - intro_e) * 180.0
	var slash_poly := PackedVector2Array([
		Vector2(-40.0 + slide_x, 470.0),
		Vector2(VIEW_W + 40.0 + slide_x, 386.0),
		Vector2(VIEW_W + 40.0 - slide_x, 742.0),
		Vector2(-40.0 - slide_x, 826.0),
	])
	draw_colored_polygon(slash_poly, band_col)
	draw_line(slash_poly[0], slash_poly[1], rim_col, 3.2)
	draw_line(slash_poly[3], slash_poly[2], rim_col, 3.2)

	# 倾斜撕纸印章 + 电影级巨幅章节标题
	TarotRenderer.draw_kinetic_stamp(self, font, Vector2(VIEW_W * 0.5, 486.0), chapter_act, 18, Color(0.72, 0.16, 0.15, 0.96) if chapter_is_boss else Color(0.22, 0.16, 0.09, 0.96), CardData.COL_GOLD_BRIGHT, -0.06, intro_e)
	_txt_fit(Vector2(VIEW_W * 0.5, 578.0), chapter_title, 620.0, 44, Color(1.0, 0.95, 0.84, intro_e), 22)
	_txt_fit(Vector2(VIEW_W * 0.5, 636.0), chapter_sub, 540.0, 16, Color(rim_col.r, rim_col.g, rim_col.b, 0.92 * intro_e), 12)
	TarotRenderer.draw_smoke_whisper(self, font, Vector2(VIEW_W * 0.5, 718.0), "「%s」" % chapter_quote, 17, intro_e * 0.92, 580.0)
	var ha := 0.55 + 0.40 * sin(global_time * 4.5)
	_txt_fit(Vector2(VIEW_W * 0.5, 886.0), "轻触步入第 %d 波  ›" % wave, 360.0, 15, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ha * intro_e), 12)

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
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.86, 0.84, 0.86, 1.0))
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.055, 0.058, 0.068, 1.0), true)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.032, 0.034, 0.042, 0.68), true)
	_soft_pool(Vector2(360.0, 420.0), Vector2(640.0, 680.0), Color(0.95, 0.72, 0.36, 0.16))
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave, 18)

	# 顶部华丽哥特标题牌匾（复用 ui_gothic_title_plaque.png）
	var plaque_r := Rect2(108.0, 18.0 + top_safe_lift * 0.4, 504.0, 124.0)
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
	# 灯笼处呼吸暖金灯晕 + 底缘暗影过渡
	var lantern_c := Vector2(art_r.position.x + art_r.size.x * 0.34, art_r.position.y + art_r.size.y * 0.46)
	var lantern_p := 0.82 + 0.18 * sin(global_time * 3.1)
	_soft_pool(lantern_c, Vector2(180.0, 180.0), Color(1.0, 0.78, 0.34, 0.28 * lantern_p))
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
		var is_h := r.has_point(hover_pos)
		var lbl := str(choices[ci].get("label", ""))
		var sub := str(choices[ci].get("sub", ""))
		var bar_tex: Texture2D = tex_bar_gold if is_h else (tex_bar_crimson if ci == 0 else tex_bar_normal)
		var draw_r := r.grow_individual(8.0, 6.0, 8.0, 6.0) if is_h else r
		var bar_tint := Color.WHITE if (is_h or ci <= 1) else Color(0.88, 0.86, 0.84, 1.0)
		if is_h:
			_soft_pool(r.get_center(), r.size * Vector2(1.16, 1.48), Color(1.0, 0.80, 0.30, 0.30))
		if bar_tex != null:
			draw_texture_rect(bar_tex, Rect2(draw_r.position + Vector2(0.0, 5.0), draw_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
			draw_texture_rect(bar_tex, draw_r, false, bar_tint)
		else:
			TarotRenderer.draw_ornate_panel(self, r, Color(0.32, 0.09, 0.11, 0.96) if ci == 0 else Color(0.16, 0.14, 0.12, 0.96), Color(0.12, 0.06, 0.06, 0.98), TarotRenderer.DS_GILDED, is_h)
		if ci == 0:
			TarotRenderer.draw_wax_seal(self, Vector2(r.position.x + 30.0, r.get_center().y), 15.0)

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
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.96, 0.94, 0.90, 1.0))
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.06, 0.065, 0.072, 1.0), true)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.016, 0.16), true)

	# 左上/右下烛台呼吸暖橙光晕 + 中央炼金法阵柔金辉光
	var c_pulse := 0.86 + 0.14 * sin(global_time * 3.2)
	_soft_pool(Vector2(72.0, 326.0), Vector2(240.0, 240.0), Color(1.0, 0.68, 0.28, 0.22 * c_pulse))
	_soft_pool(Vector2(650.0, 934.0), Vector2(240.0, 240.0), Color(1.0, 0.68, 0.28, 0.22 * c_pulse))
	_soft_pool(Vector2(360.0, 460.0), Vector2(460.0, 440.0), Color(TarotRenderer.DS_GILDED, 0.16))

	# 左上返回箭（暗金圆环托底）+ 顶部哥特标题牌匾（复用 ui_gothic_title_plaque.png）
	var back_r := _top_safe_rect(BTN_WORKSHOP_BACK)
	draw_circle(back_r.get_center(), 24.0, Color(0.08, 0.07, 0.065, 0.86))
	draw_arc(back_r.get_center(), 24.0, 0.0, TAU, 24, Color(TarotRenderer.DS_GILDED, 0.72), 1.5, true)
	TarotRenderer.draw_tool_icon(self, back_r, "back")

	var title_r := Rect2(104.0, 18.0 + top_safe_lift * 0.4, 524.0, 124.0)
	var title_plaque_tex := TarotRenderer.get_tex("res://assets/ui/ui_gothic_title_plaque.png")
	if title_plaque_tex != null:
		draw_texture_rect(title_plaque_tex, Rect2(title_r.position + Vector2(0.0, 5.0), title_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(title_plaque_tex, title_r, false, Color.WHITE)
	else:
		TarotRenderer.draw_ornate_panel(self, title_r, Color(0.24, 0.08, 0.09, 0.96), Color(0.10, 0.04, 0.05, 0.98), TarotRenderer.DS_GILDED, true)
	var title_cy := title_r.position.y + title_r.size.y * 0.564
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(367.5, title_cy + 2.0), "秘仪工坊 · ARCANE FORGE", 340.0, 23, Color(0.14, 0.05, 0.03, 0.86), 15, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, Vector2(366.0, title_cy), "秘仪工坊 · ARCANE FORGE", 340.0, 23, TarotRenderer.DS_GILDED_TEXT, 15, 0.0)

	# 右上星屑铭牌（复用 ui_gothic_tag_plaque.png）
	var tex_tag := TarotRenderer.get_tex("res://assets/ui/ui_gothic_tag_plaque.png")
	var dust_r := Rect2(458.0, 146.0 + top_safe_lift, 226.0, 58.0)
	_soft_pool(dust_r.get_center(), dust_r.size * Vector2(1.22, 1.48), Color(TarotRenderer.DS_GILDED, 0.18))
	if tex_tag != null:
		draw_texture_rect(tex_tag, Rect2(dust_r.position + Vector2(0.0, 4.0), dust_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(tex_tag, dust_r, false, Color(1.08, 1.02, 0.92, 1.0))
	else:
		TarotRenderer.draw_bordered_pill(self, dust_r, Color(0.08, 0.08, 0.09, 0.94), TarotRenderer.DS_GILDED, 1.6, 1.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, dust_r.get_center(), "✦  %d 星屑" % stardust, 152.0, 18, Color(0.98, 0.91, 0.72, 1.0), 13, 0.0)

	# 炼金法阵中央三张秘藏残页（左右托举，中卡居中放大配双层暖金光晕与火星星尘）
	for wi in [0, 2, 1]:
		if wi >= workshop_cards.size():
			continue
		var cr := _workshop_card_rect(wi)
		var cid := workshop_cards[wi]
		var is_center: bool = (wi == 1)
		if workshop_bought[wi]:
			TarotRenderer.draw_torn_paper_rect(self, cr.grow(-4.0), Color(0.11, 0.095, 0.082, 0.92), Color(0.56, 0.44, 0.24, 0.78), 211 + wi * 13, 2.8, Vector2(2.0, 5.0), 1.0, false)
			TarotRenderer.draw_wax_seal(self, cr.get_center() + Vector2(0.0, -18.0), 22.0)
			TarotRenderer.draw_text_heavy_fit(self, f_bold, cr.get_center() + Vector2(0.0, 28.0), "已 收 归", 120.0, 18, CardData.COL_BRASS_LIGHT, 13, 0.0)
		else:
			var hov := cr.has_point(hover_pos)
			var cc := cr.get_center() + (Vector2(0.0, -8.0) if hov else Vector2.ZERO)
			var rot := 0.024 if is_center else (-0.050 if wi == 0 else 0.050)
			if is_center:
				_soft_pool(cc, cr.size * 1.92, Color(1.0, 0.78, 0.30, 0.30))
				_soft_pool(cc, cr.size * 1.38, Color(1.0, 0.90, 0.56, 0.24))
				for sp_i in range(8):
					var ang := TAU * float(sp_i) / 8.0 + global_time * 0.24
					var sx := cc.x + cos(ang) * (cr.size.x * 0.58)
					var sy := cc.y + sin(ang) * (cr.size.y * 0.54)
					var pulse_s := 0.55 + 0.40 * sin(global_time * 3.0 + float(sp_i) * 1.9)
					draw_circle(Vector2(sx, sy), 4.0, Color(1.0, 0.76, 0.28, 0.26 * pulse_s))
					draw_circle(Vector2(sx, sy), 1.7, Color(1.0, 0.96, 0.78, 0.88 * pulse_s))
			elif hov:
				_soft_pool(cc, cr.size * 1.50, Color(TarotRenderer.DS_GILDED, 0.26))
			_draw_card_transformed(cid, cc, rot, cr.size.x / HAND_CARD_W, 1.0, 0.0, hov or is_center, 1.0, false, false, false, stardust >= 60, CardData.COL_GOLD_BRIGHT)
			var tag_r := Rect2(cr.get_center().x - 68.0, cr.end.y - 4.0, 136.0, 40.0)
			if stardust >= 60:
				_soft_pool(tag_r.get_center(), tag_r.size * Vector2(1.24, 1.48), Color(TarotRenderer.DS_GILDED, 0.20))
			if tex_tag != null:
				draw_texture_rect(tex_tag, Rect2(tag_r.position + Vector2(0.0, 3.0), tag_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
				draw_texture_rect(tex_tag, tag_r, false, Color(1.06, 1.00, 0.90, 1.0) if stardust >= 60 else Color(0.68, 0.65, 0.62, 0.88))
			else:
				TarotRenderer.draw_bordered_pill(self, tag_r, Color(0.09, 0.08, 0.07, 0.94), Color(0.72, 0.58, 0.34, 0.88), 1.4, 1.0)
			TarotRenderer.draw_text_heavy_fit(self, f_bold, tag_r.get_center(), "60 星屑", 88.0, 14, TarotRenderer.DS_GILDED_TEXT if stardust >= 60 else Color(0.66, 0.60, 0.54, 0.80), 11, 0.0)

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

	# 左撕纸标注卡：道心祈愿 (+500 / -40 星屑)
	var heal_hov := (not workshop_healed) and BTN_WORKSHOP_HEAL.has_point(hover_pos)
	if heal_hov:
		_soft_pool(BTN_WORKSHOP_HEAL.get_center(), BTN_WORKSHOP_HEAL.size * 1.38, Color(TarotRenderer.DS_GILDED, 0.24))
	var heal_fill := Color(0.95, 0.90, 0.79, 0.99) if heal_hov else (Color(0.90, 0.84, 0.72, 0.97) if not workshop_healed else Color(0.46, 0.42, 0.37, 0.90))
	var heal_rim := TarotRenderer.DS_GILDED if heal_hov else Color(0.48, 0.36, 0.20, 0.78)
	TarotRenderer.draw_torn_paper_rect(self, BTN_WORKSHOP_HEAL, heal_fill, heal_rim, 301, 2.8, Vector2(2.0, 5.0), 1.0, heal_hov)
	draw_circle(Vector2(BTN_WORKSHOP_HEAL.get_center().x, BTN_WORKSHOP_HEAL.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	TarotRenderer.draw_text_heavy_fit(self, f_black, BTN_WORKSHOP_HEAL.get_center() + Vector2(0.0, -12.0), "已祈愿" if workshop_healed else "道心 +500", BTN_WORKSHOP_HEAL.size.x - 24.0, 19, Color(0.12, 0.09, 0.06, 1.0), 13, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, BTN_WORKSHOP_HEAL.get_center() + Vector2(0.0, 17.0), "道心 %d" % hp if workshop_healed else "(-40 星屑)", BTN_WORKSHOP_HEAL.size.x - 24.0, 14, Color(0.32, 0.22, 0.12, 0.94), 11, 0.0)

	# 中撕纸标注卡：星阶与牌库总览
	TarotRenderer.draw_torn_paper_rect(self, mid_tag, Color(0.91, 0.86, 0.74, 0.97), Color(0.48, 0.36, 0.20, 0.78), 317, 2.8, Vector2(2.0, 5.0), 1.0, false)
	draw_circle(Vector2(mid_tag.get_center().x, mid_tag.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	TarotRenderer.draw_text_heavy_fit(self, f_black, mid_tag.get_center() + Vector2(0.0, -11.0), "★ → ★★", mid_tag.size.x - 24.0, 20, Color(0.48, 0.32, 0.10, 1.0), 14, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, mid_tag.get_center() + Vector2(0.0, 16.0), "牌库 %d 张" % deck_total, mid_tag.size.x - 24.0, 14, Color(0.18, 0.14, 0.09, 0.94), 11, 0.0)

	# 右撕纸标注卡：刷新货架 (-25 星屑)
	var reroll_hov := (not workshop_rerolled) and BTN_WORKSHOP_REROLL.has_point(hover_pos)
	if reroll_hov:
		_soft_pool(BTN_WORKSHOP_REROLL.get_center(), BTN_WORKSHOP_REROLL.size * 1.38, Color(TarotRenderer.DS_GILDED, 0.24))
	var reroll_fill := Color(0.95, 0.90, 0.79, 0.99) if reroll_hov else (Color(0.90, 0.84, 0.72, 0.97) if not workshop_rerolled else Color(0.46, 0.42, 0.37, 0.90))
	var reroll_rim := TarotRenderer.DS_GILDED if reroll_hov else Color(0.48, 0.36, 0.20, 0.78)
	TarotRenderer.draw_torn_paper_rect(self, BTN_WORKSHOP_REROLL, reroll_fill, reroll_rim, 331, 2.8, Vector2(2.0, 5.0), 1.0, reroll_hov)
	draw_circle(Vector2(BTN_WORKSHOP_REROLL.get_center().x, BTN_WORKSHOP_REROLL.position.y + 8.0), 3.0, Color(0.44, 0.32, 0.16, 0.92))
	TarotRenderer.draw_text_heavy_fit(self, f_black, BTN_WORKSHOP_REROLL.get_center() + Vector2(0.0, -12.0), "已刷新" if workshop_rerolled else "刷新货架", BTN_WORKSHOP_REROLL.size.x - 24.0, 19, Color(0.12, 0.09, 0.06, 1.0), 13, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, BTN_WORKSHOP_REROLL.get_center() + Vector2(0.0, 17.0), "残页已更新" if workshop_rerolled else "(-25 星屑)", BTN_WORKSHOP_REROLL.size.x - 24.0, 14, Color(0.32, 0.22, 0.12, 0.94), 11, 0.0)

	# 主按钮：锻造升华（复用 ui_torn_parchment_cta.png + ui_btn_crimson.png + 双 ui_wax_seal_crimson.png）
	var up_r := BTN_WORKSHOP_UPGRADE
	var up_hov := (not workshop_upgraded) and up_r.has_point(hover_pos)
	if up_hov:
		_soft_pool(up_r.get_center(), up_r.size * Vector2(1.18, 1.56), Color(1.0, 0.72, 0.30, 0.28))
	var parch_tex := TarotRenderer.get_tex("res://assets/ui/ui_torn_parchment_cta.png")
	if parch_tex != null:
		var parch_r := up_r.grow_individual(10.0, 9.0, 10.0, 9.0)
		draw_texture_rect(parch_tex, Rect2(parch_r.position + Vector2(0.0, 5.0), parch_r.size), false, Color(0.0, 0.0, 0.0, 0.44))
		draw_texture_rect(parch_tex, parch_r, false, Color(0.88, 0.84, 0.76, 0.90))
	var btn_crim_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_crimson.png")
	var up_draw_r := up_r.grow_individual(14.0, 6.0, 14.0, 6.0)
	if btn_crim_tex != null:
		var crim_tint := Color(0.55, 0.52, 0.50, 0.92) if workshop_upgraded else (Color(1.12, 1.06, 1.02, 1.0) if up_hov else Color.WHITE)
		draw_texture_rect(btn_crim_tex, Rect2(up_draw_r.position + Vector2(0.0, 4.0), up_draw_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(btn_crim_tex, up_draw_r, false, crim_tint)
	else:
		TarotRenderer.draw_ornate_panel(self, up_r, Color(0.42, 0.10, 0.12, 0.98), Color(0.20, 0.06, 0.07, 0.98), TarotRenderer.DS_GILDED, up_hov)
	TarotRenderer.draw_wax_seal(self, Vector2(up_r.get_center().x, up_draw_r.position.y + 4.0), 20.0)
	TarotRenderer.draw_wax_seal(self, Vector2(up_r.get_center().x, up_draw_r.end.y - 4.0), 17.5)
	var up_lbl := "已锻造升华" if workshop_upgraded else "锻造升华 (-55 星屑)"
	TarotRenderer.draw_text_heavy_fit(self, f_black, up_r.get_center() + Vector2(1.5, 2.0), up_lbl, 380.0, 24, Color(0.18, 0.04, 0.03, 0.90), 16, 0.0)
	TarotRenderer.draw_text_heavy_fit(self, f_black, up_r.get_center(), up_lbl, 380.0, 24, Color(0.98, 0.92, 0.78, 1.0), 16, 0.0)

	# 次按钮：焚毁冗牌 · 精简牌库（复用 ui_btn_brass.png，去掉突兀直角衬底凸显金属雕花尖耳）
	var pg_r := BTN_WORKSHOP_PURGE
	var pg_hov := (not workshop_purged) and pg_r.has_point(hover_pos)
	if pg_hov:
		_soft_pool(pg_r.get_center(), pg_r.size * Vector2(1.18, 1.52), Color(TarotRenderer.DS_GILDED, 0.22))
	var btn_brass_tex := TarotRenderer.get_tex("res://assets/ui/ui_btn_brass.png")
	var pg_draw_r := pg_r.grow_individual(14.0, 5.0, 14.0, 5.0)
	if btn_brass_tex != null:
		var pg_tint := Color(0.56, 0.54, 0.52, 0.88) if workshop_purged else (Color(0.98, 0.96, 0.92, 1.0) if pg_hov else Color(0.76, 0.78, 0.82, 1.0))
		draw_texture_rect(btn_brass_tex, Rect2(pg_draw_r.position + Vector2(0.0, 4.0), pg_draw_r.size), false, Color(0.0, 0.0, 0.0, 0.46))
		draw_texture_rect(btn_brass_tex, pg_draw_r, false, pg_tint)
	else:
		TarotRenderer.draw_ornate_panel(self, pg_r, Color(0.14, 0.14, 0.15, 0.97), Color(0.08, 0.08, 0.09, 0.98), Color(0.66, 0.54, 0.32, 0.88), pg_hov)
	var pg_lbl := "已焚毁冗牌" if workshop_purged else "焚毁冗牌 · 精简牌库 (-50 星屑)"
	TarotRenderer.draw_text_heavy_fit(self, f_bold, pg_r.get_center(), pg_lbl, 380.0, 18, Color(0.94, 0.88, 0.76, 1.0), 13, 0.0)

	# 底部离场按钮（复用 ui_gothic_tag_plaque.png）
	var lv_r := BTN_WORKSHOP_LEAVE
	var lv_hov := lv_r.has_point(hover_pos)
	if lv_hov:
		_soft_pool(lv_r.get_center(), lv_r.size * Vector2(1.22, 1.48), Color(TarotRenderer.DS_GILDED, 0.26))
	if tex_tag != null:
		draw_texture_rect(tex_tag, Rect2(lv_r.position + Vector2(0.0, 4.0), lv_r.size), false, Color(0.0, 0.0, 0.0, 0.48))
		draw_texture_rect(tex_tag, lv_r, false, Color(1.14, 1.08, 0.96, 1.0) if lv_hov else Color(1.0, 0.96, 0.90, 1.0))
	else:
		TarotRenderer.draw_ornate_button(self, lv_r, font, "离开工坊 · 迎战第 %d 波" % wave, 17, "gold", true)
	TarotRenderer.draw_text_heavy_fit(self, f_bold, lv_r.get_center(), "离开工坊 · 迎战第 %d 波" % wave, 250.0, 17, TarotRenderer.DS_GILDED_TEXT, 12, 0.0)

func _draw_true_ending_overlay() -> void:
	# 无对话框终局揭示（碎裂日蚀面具 + 无框鎏金烟雾铭文）
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg_cinematic.png")
	if tbg == null:
		tbg = TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.55, 0.48, 0.42, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.015, 0.012, 0.56), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 10, 32)
	_txt_center(Vector2(VIEW_W * 0.5, 114.0 + top_safe_lift), "终 局 · 碎 裂 的 日 蚀 面 具", 26, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(142.0, VIEW_W - 142.0, 146.0 + top_safe_lift, 0.65, true)

	var bob := sin(global_time * 1.4) * 5.0
	var port_r := Rect2(VIEW_W * 0.5 - 210.0, 184.0 + bob, 420.0, 560.0)
	draw_circle(port_r.get_center(), 256.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.14))
	var dealer_tex := TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if dealer_tex != null:
		draw_texture_rect(dealer_tex, port_r, false)
	if ending_step >= 1:
		var glow_a := 0.65 + 0.35 * sin(global_time * 5.0)
		draw_line(port_r.get_center() + Vector2(-18.0, -96.0), port_r.get_center() + Vector2(28.0, -52.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, glow_a), 3.6)
		draw_circle(port_r.get_center() + Vector2(8.0, -72.0), 18.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.28 * glow_a))
	TarotRenderer.draw_brass_frame(self, port_r, 2.6, CardData.COL_GOLD_BRIGHT, true)

	var fl := CardData.TRUE_ENDING_LINES[clampi(ending_step, 0, CardData.TRUE_ENDING_LINES.size() - 1)]
	TarotRenderer.draw_smoke_whisper(self, font, Vector2(VIEW_W * 0.5, 846.0), "「%s」" % fl, 19, 0.96, 600.0)
	var ha := 0.58 + 0.36 * sin(global_time * 3.8)
	var tip := "轻触继续  (%d / %d)  ›" % [ending_step + 1, CardData.TRUE_ENDING_LINES.size()] if ending_step < CardData.TRUE_ENDING_LINES.size() - 1 else "步入牌局结算  ›"
	_txt_center(Vector2(VIEW_W * 0.5, 962.0), tip, 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ha))
