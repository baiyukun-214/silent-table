extends Node2D

const CardShowcase = preload("res://scripts/ui/card_showcase.gd")
const GrimoireFxScript = preload("res://scripts/ui/grimoire_fx.gd")
const RaceModeScript = preload("res://scripts/race_mode.gd")
const GlowLayerScript = preload("res://scripts/ui/glow_layer.gd")

# ── Layout Constants (720 x 1280 Portrait) ───────────────────────────────────
const VIEW_W := 720.0
const VIEW_H := 1280.0
const COLS := 5
const ROWS := 6
const GRID_RECT := Rect2(81.0, 354.0, 558.0, 492.0)
const ROW_YS: Array[float] = [354.0, 436.0, 518.0, 600.0, 682.0, 764.0, 846.0]
const GRID_TOP_LEFT_X := 118.0
const GRID_TOP_RIGHT_X := 602.0
const GRID_BOT_LEFT_X := 81.0
const GRID_BOT_RIGHT_X := 639.0
const CELL_W := 104.0
const CELL_H := 96.5
const MAX_HAND := 5
const MAX_RELICS := 5
const MAX_WAVES := 10
const MAX_HP := 4000
const DRAW_COST := 2
const HAND_CARD_W := 232.0
const HAND_CARD_H := 340.0
const HAND_BASE_Y := 886.0
const HAND_CANCEL_ZONE_H := 110.0
const HAND_SPRING_STIFFNESS := 210.0
const HAND_SPRING_DAMPING := 28.0
const HAND_ROT_SPRING_STIFFNESS := 260.0
const HAND_ROT_SPRING_DAMPING := 32.0
const HAND_MAX_DRAG_TILT := 0.27925268 # 16 degrees in radians

# 顶部功能小按钮（置于法器槽下沿与状态条之间，避开法器图标的 36px 触控半径）
# These controls sit below the relic row.  Their visual hit targets are tall
# enough for a thumb, with an additional six-pixel touch tolerance applied in
# the input path.
const BTN_CODEX := Rect2(486.0, 140.0, 72.0, 40.0)
const BTN_RESET := Rect2(564.0, 140.0, 56.0, 40.0)
const BTN_MUTE := Rect2(626.0, 140.0, 46.0, 40.0)
const INFO_BAR_RECT := Rect2(44.0, 224.0, 632.0, 42.0)

# 底部核心操作栏（紧贴棋盘下沿宽金框 y=852..894，与下方大尺寸折页手牌互不遮挡）
const BTN_DRAW := Rect2(38.0, 852.0, 212.0, 42.0)
const BTN_WAVE := Rect2(260.0, 852.0, 304.0, 42.0)
const BTN_SPEED := Rect2(572.0, 852.0, 110.0, 42.0)

const BTN_TITLE_START := Rect2(216.0, 804.0, 288.0, 70.0)
const BTN_TITLE_CONTINUE := Rect2(216.0, 884.0, 288.0, 56.0)
const BTN_TITLE_ARCHIVE := Rect2(246.0, 958.0, 228.0, 48.0)
const BTN_TITLE_MUTE := Rect2(626.0, 62.0, 56.0, 40.0)
const BTN_HUB_TABLE := Rect2(72.0, 626.0, 576.0, 94.0)
const BTN_HUB_ARCHIVE := Rect2(72.0, 790.0, 276.0, 76.0)
const BTN_HUB_CHRONICLE := Rect2(372.0, 790.0, 276.0, 76.0)
const BTN_HUB_PACT := Rect2(72.0, 884.0, 276.0, 76.0)
const BTN_HUB_MENU := Rect2(372.0, 884.0, 276.0, 76.0)
const BTN_HUB_RACE := Rect2(72.0, 974.0, 576.0, 68.0)
const BTN_HUB_NEW := Rect2(218.0, 730.0, 284.0, 48.0)
const BTN_HUB_BACK := Rect2(36.0, 64.0, 118.0, 42.0)
const BTN_HUB_TOP_MENU := Rect2(526.0, 61.0, 96.0, 40.0)
const BTN_HUB_TOP_MUTE := Rect2(628.0, 61.0, 54.0, 40.0)
const BTN_MENU_CLOSE := Rect2(212.0, 886.0, 296.0, 56.0)
const BTN_MENU_MUTE := Rect2(76.0, 430.0, 190.0, 58.0)
const BTN_MENU_HAPTIC := Rect2(265.0, 430.0, 190.0, 58.0)
const BTN_MENU_SPEED := Rect2(454.0, 430.0, 190.0, 58.0)
const BTN_MENU_SAVE_HOME := Rect2(112.0, 520.0, 496.0, 58.0)
const BTN_MENU_RESTART := Rect2(112.0, 598.0, 496.0, 58.0)
const MENU_RECT := Rect2(54.0, 192.0, 612.0, 806.0)
const BTN_CHRONICLE_BACK := Rect2(36.0, 64.0, 118.0, 42.0)
const BTN_CHRONICLE_REPLAY := Rect2(484.0, 64.0, 200.0, 42.0)
const BTN_PROLOGUE_SKIP := Rect2(564.0, 74.0, 118.0, 38.0)
const BTN_ARCHIVE_BACK := Rect2(568.0, 76.0, 112.0, 40.0)
const BTN_ARCHIVE_PREV := Rect2(116.0, 1098.0, 150.0, 48.0)
const BTN_ARCHIVE_NEXT := Rect2(454.0, 1098.0, 150.0, 48.0)
const BTN_CARD_SKIP := Rect2(195.0, 868.0, 330.0, 56.0)
const BTN_TUT_SKIP := Rect2(560.0, 226.0, 116.0, 38.0)
const CODEX_RECT := Rect2(28.0, 166.0, 664.0, 884.0)
const ARCHIVE_BOOK_RECT := Rect2(44.0, 214.0, 632.0, 868.0)
const CHRONICLE_BOOK_RECT := Rect2(46.0, 204.0, 628.0, 820.0)
const END_PANEL_RECT := Rect2(48.0, 214.0, 624.0, 818.0)
const BTN_END_RETRY := Rect2(230.0, 842.0, 260.0, 56.0)
const BTN_END_CALAMITY := Rect2(210.0, 908.0, 300.0, 52.0)
const BTN_END_HUB_WIN := Rect2(236.0, 968.0, 248.0, 44.0)
const BTN_END_HUB_LOSE := Rect2(230.0, 912.0, 260.0, 48.0)
const BTN_INSPECT_RECALL := Rect2(214.0, 1074.0, 292.0, 48.0)
const BTN_WORKSHOP_REROLL := Rect2(492.0, 296.0, 166.0, 38.0)
const BTN_WORKSHOP_PURGE := Rect2(48.0, 816.0, 196.0, 74.0)
const BTN_WORKSHOP_UPGRADE := Rect2(262.0, 816.0, 196.0, 74.0)
const BTN_WORKSHOP_HEAL := Rect2(476.0, 816.0, 196.0, 74.0)
const GAME_FONT_PATH := "res://assets/fonts/LXGWWenKaiLite-Medium.ttf"
const RUN_SAVE_PATH := "user://run_save.json"
const RUN_SAVE_VERSION := 1
const META_SAVE_PATH := "user://meta_save.json"
const META_SAVE_VERSION := 1

# Keep the original phase numbers stable for run_save.json. New shell screens
# are appended so an older checkpoint still resumes the same playable phase.
enum Phase { TITLE, PROLOGUE, PACT_PICK, ARCHIVE, CHAPTER_CARD, EVENT_NODE, WORKSHOP, PREP, BATTLE, CARD_PICK, RELIC_PICK, TRUE_ENDING, VICTORY, DEFEAT, WORLD_HUB, CHRONICLE, RACE_MODE }

# ── Fonts, Audio, VFX & State ────────────────────────────────────────────────
var font: Font
var sfx: TarotSfx
var vfx: VfxEngine
var grimoire_fx: RefCounted
var race_mode: RefCounted
var transition_director: Node
var codex_open_t: float = 0.0
var archive_reveal_t: float = 1.0
var pact_enter_t: float = 1.0
var phase: Phase = Phase.TITLE
var menu_open: bool = false
var confirm_new_game: bool = false
var resume_available: bool = false
var resume_wave: int = 0
var run_save_timer: float = 0.0
var suppress_run_save: bool = false
var wave: int = 1
var hp: int = MAX_HP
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
const IDLE_GUIDE_DELAY := 4.5
var tutorial_step: int = 0
var tutorial_first_cell := Vector2i(2, 3)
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
var prologue_step: int = 0
var prologue_char_t: float = 0.0
var selected_pact_id: String = "storm_oath"
var archive_tab: int = 0  # 0=守卫, 1=暗牌, 2=术法, 3=法器, 4=融合律令
var archive_page: int = 0
var archive_hover_idx: int = -1
var archive_touch_active: bool = false
var archive_touch_start := Vector2.ZERO
var archive_touch_swiped: bool = false
var archive_drag_progress: float = 0.0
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

# 3D 陀螺仪 / 视差卡牌鉴赏状态
var inspect_card_id: String = ""
var inspect_is_relic: bool = false
var inspect_custom_fusion: Dictionary = {}
var inspect_board_cell := Vector2i(-1, -1)
var inspect_preview_star: int = 2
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
var safe_area_insets := Rect2(0.0, 0.0, VIEW_W, VIEW_H)
var top_safe_lift: float = 0.0
var bottom_safe_lift: float = 0.0
var safe_area_poll_timer: float = 0.0
var mvp_guard_id: String = ""

var hitstop_timer: float = 0.0
var bell_slowmo_elapsed: float = 1.0
const BELL_SLOWMO_SECONDS := 0.45
var shake_timer: float = 0.0
var shake_strength: float = 0.0
var global_time: float = 0.0
var toast_text: String = ""
var toast_timer: float = 0.0

var flip_fx: Array[Dictionary] = []
var floaters: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var _inspector_portrait_sprite: Sprite2D = null
var _inspector_shader_mat: ShaderMaterial = null
var _hub_portrait_sprite: Sprite2D = null
var _hub_shader_mat: ShaderMaterial = null
var _end_mvp_portrait_sprite: Sprite2D = null
var _end_mvp_shader_mat: ShaderMaterial = null
var _atmosphere_rect: ColorRect = null
var _atmosphere_mat: ShaderMaterial = null
var _glow_layer: Node2D = null
var _glow_active_last: bool = false
const HUB_SHOWCASE_IDS: Array[String] = ["obsidian_seraph", "prophet", "storm_eagle", "wolf", "owl", "plague_hydra"]

func _ready() -> void:
	rng.randomize()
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
	sfx = TarotSfx.new()
	add_child(sfx)
	vfx = VfxEngine.new()
	grimoire_fx = GrimoireFxScript.new()
	race_mode = RaceModeScript.new()
	_glow_layer = GlowLayerScript.new() as Node2D
	if _glow_layer != null:
		_glow_layer.set("owner_main", self)
		add_child(_glow_layer)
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
	_update_display_safe_area()
	# Touch the high-frequency shader/texture resources once on the main thread.
	# Godot caches them after this quiet pass, avoiding the first long-press hitch.
	_prewarm_showcase_resources()
	# Build a clean in-memory shell while preserving a previous run for the
	# title-page Continue entry. A deliberate new-game action clears it later.
	suppress_run_save = true
	_start_new_game("", false)
	suppress_run_save = false
	_load_meta_save()
	phase = Phase.TITLE
	_refresh_run_save_state()

func _update_display_safe_area() -> void:
	# DisplayServer returns an empty rect on headless and desktop targets. Keep
	# the authored 720x1280 layout in those cases and only apply device insets
	# when the platform reports a real safe area.
	safe_area_insets = Rect2(0.0, 0.0, VIEW_W, VIEW_H)
	top_safe_lift = 0.0
	bottom_safe_lift = 0.0
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var screen := DisplayServer.screen_get_size()
	if screen.x <= 0 or screen.y <= 0:
		return
	var sx := VIEW_W / float(screen.x)
	var sy := VIEW_H / float(screen.y)
	safe_area_insets = Rect2(float(safe.position.x) * sx, float(safe.position.y) * sy, float(safe.size.x) * sx, float(safe.size.y) * sy)
	top_safe_lift = clampf(safe_area_insets.position.y, 0.0, 72.0)
	bottom_safe_lift = clampf(VIEW_H - safe_area_insets.end.y, 0.0, 96.0)

func _prewarm_showcase_resources() -> void:
	CardShowcase.prewarm_resources()
	# Submit one off-screen, almost-transparent draw for each high-frequency
	# shader. ResourceLoader alone only warms parsing, while this also primes the
	# first GPU material compile before a long press opens the inspector.
	var warm_tex := TarotRenderer.get_tex("res://assets/units/prophet.png")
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
	if not FileAccess.file_exists(META_SAVE_PATH):
		return
	var file := FileAccess.open(META_SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or int(parsed.get("version", 0)) != META_SAVE_VERSION:
		return
	var data: Dictionary = parsed
	if sfx != null:
		sfx.set_muted(bool(data.get("muted", false)))
		sfx.set_haptics_enabled(bool(data.get("haptics_enabled", true)))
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

func _save_meta_save() -> void:
	var data := {
		"version": META_SAVE_VERSION,
		"muted": sfx != null and sfx.is_muted(),
		"haptics_enabled": sfx == null or sfx.is_haptics_enabled(),
		"battle_speed": battle_speed,
		"unlocked_notes": unlocked_notes.duplicate(),
		"discovered_cards": discovered_cards.duplicate(),
		"discovered_relics": discovered_relics.duplicate(),
		"highest_wave": highest_wave,
	}
	var file := FileAccess.open(META_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()

func _card_def(cid: String) -> Dictionary:
	return CardData.get_card_def(cid)

func _mark_discovered(item_id: String, is_relic: bool) -> void:
	var norm_id := item_id if is_relic else CardData.base_card_id(item_id)
	var target := discovered_relics if is_relic else discovered_cards
	if not target.has(norm_id):
		target.append(norm_id)
		_save_meta_save()

func _start_new_game(pact_id: String = "", clear_save: bool = true) -> void:
	Engine.time_scale = 1.0
	bell_slowmo_elapsed = BELL_SLOWMO_SECONDS
	if clear_save:
		_clear_run_save()
	phase = Phase.PREP
	wave = 1
	hp = MAX_HP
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
	total_fusions = 0
	damage_by_guard.clear()
	kills_by_guard.clear()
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
	if not bool(chosen_pact.get("tutorial", false)):
		tutorial_step = 3
	_refresh_wave_preview()
	_open_chapter_or_prep("契约已成【%s】· 拖拽手牌布阵迎敌" % str(chosen_pact["name"]))
	queue_redraw()

# ── Run checkpoint / resume ────────────────────────────────────────────────
# Save data is deliberately made from plain JSON-compatible values. CardData
# contains Colors and the board maps use Vector2i keys, so those values carry a
# tiny type marker and are reconstructed on load.
func _save_value(value: Variant) -> Variant:
	if value is Vector2:
		return {"__type": "Vector2", "x": value.x, "y": value.y}
	if value is Vector2i:
		return {"__type": "Vector2i", "x": value.x, "y": value.y}
	if value is Color:
		return {"__type": "Color", "r": value.r, "g": value.g, "b": value.b, "a": value.a}
	if value is Dictionary:
		var out: Dictionary = {}
		for key in value.keys():
			out[str(key)] = _save_value(value[key])
		return out
	if value is Array:
		var arr: Array = []
		for item in value:
			arr.append(_save_value(item))
		return arr
	if value == null or value is String or value is bool or value is int or value is float:
		return value
	return str(value)

func _load_value(value: Variant) -> Variant:
	if value is Array:
		var arr: Array = []
		for item in value:
			arr.append(_load_value(item))
		return arr
	if value is Dictionary:
		var dict_value: Dictionary = value
		var marker := str(dict_value.get("__type", ""))
		if marker == "Vector2":
			return Vector2(float(dict_value.get("x", 0.0)), float(dict_value.get("y", 0.0)))
		if marker == "Vector2i":
			return Vector2i(int(dict_value.get("x", 0)), int(dict_value.get("y", 0)))
		if marker == "Color":
			return Color(float(dict_value.get("r", 1.0)), float(dict_value.get("g", 1.0)), float(dict_value.get("b", 1.0)), float(dict_value.get("a", 1.0)))
		var out: Dictionary = {}
		for key in dict_value.keys():
			out[str(key)] = _load_value(dict_value[key])
		return out
	return value

func _save_grid_map(source: Dictionary) -> Array:
	var out: Array = []
	for cell in source.keys():
		if not (cell is Vector2i):
			continue
		var c: Vector2i = cell
		out.append({"x": c.x, "y": c.y, "data": _save_value(source[cell])})
	return out

func _restore_grid_map(target: Dictionary, encoded: Variant) -> void:
	target.clear()
	if not encoded is Array:
		return
	for item in encoded:
		if not item is Dictionary:
			continue
		var entry: Dictionary = item
		var cell := Vector2i(int(entry.get("x", -1)), int(entry.get("y", -1)))
		if cell.x < 0 or cell.y < 0:
			continue
		target[cell] = _load_value(entry.get("data", {}))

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
	var file := FileAccess.open(RUN_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("无法写入牌局存档: " + RUN_SAVE_PATH)
		return
	file.store_string(JSON.stringify(_run_save_payload()))
	file.close()
	resume_available = true
	resume_wave = wave

func _clear_run_save() -> void:
	resume_available = false
	resume_wave = 0
	if FileAccess.file_exists(RUN_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN_SAVE_PATH))

func _refresh_run_save_state() -> void:
	resume_available = false
	resume_wave = 0
	if not FileAccess.file_exists(RUN_SAVE_PATH):
		return
	var file := FileAccess.open(RUN_SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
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
	if not FileAccess.file_exists(RUN_SAVE_PATH):
		return false
	var file := FileAccess.open(RUN_SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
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
	var base_sc := 0.70 if total >= 5 else (0.74 if total == 4 else 0.78)
	if idx == selected_hand_idx:
		return 0.86
	if idx == hover_hand_idx and not is_dragging and not is_swiping_hand:
		return 0.84
	return base_sc

func _hand_slot_target_center(idx: int, total: int) -> Vector2:
	if total <= 0:
		return Vector2(VIEW_W * 0.5, HAND_BASE_Y + HAND_CARD_H * 0.57 - bottom_safe_lift)
	var mid := float(total - 1) * 0.5
	var d := float(idx) - mid
	var step := 118.0 if total >= 5 else (136.0 if total == 4 else 156.0)
	var offset_x := d * step
	# 殿堂级邻牌自动退让弹簧（Neighbor Parting，对标《杀戮尖塔》《炉石》）
	var active_i := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if active_i >= 0 and idx != active_i:
		var side := signf(float(idx - active_i))
		var dist_i := absf(float(idx - active_i))
		var push := 42.0 if dist_i <= 1.1 else (26.0 if dist_i <= 2.1 else 16.0)
		offset_x += side * push
	var lift := hand_lift[idx] if idx < hand_lift.size() else 0.0
	var arch_dip := d * d * 7.5
	if idx == active_i:
		arch_dip = 0.0
	var x := clampf(_hand_anchor_x(total) + offset_x, 86.0, VIEW_W - 86.0)
	var y := HAND_BASE_Y + HAND_CARD_H * 0.57 - lift + arch_dip - bottom_safe_lift
	return Vector2(x, y)

func _hand_slot_fan_rot(idx: int, total: int) -> float:
	if total <= 1:
		return 0.0
	var active_i := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	if idx == active_i:
		return 0.0
	var mid := float(total - 1) * 0.5
	return (float(idx) - mid) * 0.055

func _spring_scalar(current: float, velocity: float, target: float, stiffness: float, damping: float, delta: float) -> Vector2:
	# Semi-implicit Euler keeps the hand stable on 60 Hz phones while retaining
	# the short overshoot that makes a card feel physically attached to its slot.
	var accel := (target - current) * stiffness - velocity * damping
	velocity += accel * delta
	current += velocity * delta
	return Vector2(current, velocity)

func _spring_vector(current: Vector2, velocity: Vector2, target: Vector2, stiffness: float, damping: float, delta: float) -> Array[Vector2]:
	var accel := (target - current) * stiffness - velocity * damping
	velocity += accel * delta
	current += velocity * delta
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
			a["scale"] = s_spring.x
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
	if _hub_portrait_sprite != null and (phase != Phase.WORLD_HUB or menu_open or inspect_card_id != ""):
		_hub_portrait_sprite.visible = false
	if _end_mvp_portrait_sprite != null and (phase != Phase.VICTORY and phase != Phase.DEFEAT):
		_end_mvp_portrait_sprite.visible = false
	if phase == Phase.PREP or phase == Phase.BATTLE:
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
	if phase == Phase.RACE_MODE and race_mode != null:
		race_mode.update(delta)
	if codex_open:
		codex_open_t = minf(1.0, codex_open_t + delta * 3.6)
	else:
		codex_open_t = maxf(0.0, codex_open_t - delta * 5.2)
	if archive_reveal_t < 1.0:
		archive_reveal_t = minf(1.0, archive_reveal_t + delta * 2.1)
	if pact_enter_t < 1.0:
		pact_enter_t = minf(1.0, pact_enter_t + delta * 2.0)
	if phase == Phase.PROLOGUE:
		prologue_char_t += delta * 26.0
	elif phase == Phase.CHAPTER_CARD:
		chapter_char_t += delta * 30.0
	elif phase == Phase.TRUE_ENDING:
		ending_char_t += delta * 24.0
	var can_idle_guide := (phase == Phase.PREP and wave == 1 and tutorial_step < 3 and not codex_open and inspect_card_id == "" and not is_dragging and not _is_hand_dealing() and play_fly_fx.is_empty())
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
		var s_del := float(u.get("spawn_delay", 0.0))
		if s_del > 0.0:
			s_del = maxf(0.0, s_del - delta)
			u["spawn_delay"] = s_del
			if s_del <= 0.0 and not bool(u.get("impact_done", true)):
				u["impact_done"] = true
				var prev_uid := str(u.get("prev_id", u["id"]))
				u.erase("prev_id")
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
					hitstop_timer = maxf(hitstop_timer, 0.09 if is_asc else (0.08 if is_myth else 0.065))
					_add_shake(0.32 if is_asc else 0.26, 12.0 if is_asc else 9.5)
					var prefix := "★★★ 冠位升华 · %s!" if is_asc else ("神话融合 · %s!" if is_myth else "万象融合 · %s!")
					var float_y := maxf(328.0, cc.y - 148.0)
					_add_floater(Vector2(cc.x, float_y), prefix % fused_name, ac if not is_asc else CardData.COL_GOLD_BRIGHT, 34 if is_asc else 30)
					if sfx != null:
						sfx.play_fusion()
				else:
					if vfx != null:
						vfx.add_ring(cc + Vector2(0, 12.0), 12.0, 68.0, CardData.COL_IVORY_LIGHT, 0.30, 3.4)
						vfx.add_sparks(cc + Vector2(0, 10.0), CardData.COL_IVORY, 12, 65.0, 200.0, 0.32)
					_add_shake(0.08, 3.2)
					if sfx != null:
						sfx.play_unit_place()
		elif float(u.get("spawn_t", 0.0)) > 0.0:
			u["spawn_t"] = maxf(0.0, float(u["spawn_t"]) - delta)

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
					vfx.add_ring(cc, 10.0, 60.0, CardData.COL_WAX_LIGHT, 0.28, 3.2)
					vfx.add_sparks(cc, CardData.COL_WAX_LIGHT, 10, 60.0, 175.0, 0.28)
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
	relic_trigger_fx.append({"id": relic_id, "target": target, "t": 0.35, "max_t": 0.35})
	if vfx != null:
		vfx.add_ring(_relic_slot_center(relics.find(relic_id)), 34.0, 68.0, CardData.COL_GOLD_BRIGHT, 0.24, 2.6)

func _update_relic_trigger_fx(delta: float) -> void:
	for i in range(relic_trigger_fx.size() - 1, -1, -1):
		var fx: Dictionary = relic_trigger_fx[i]
		fx["t"] = maxf(0.0, float(fx.get("t", 0.0)) - delta)
		if float(fx.get("t", 0.0)) <= 0.0:
			relic_trigger_fx.remove_at(i)

func _update_battle(delta: float) -> void:
	wave_timer += delta

	# 刷怪（沿微透视列中心进入，Boss/终局魔王降临带全屏血裂警报与震屏）
	while spawn_queue.size() > 0 and wave_timer >= float(spawn_queue[0]["delay"]):
		var item: Dictionary = spawn_queue.pop_front()
		var col: int = int(item.get("col", rng.randi_range(0, COLS - 1)))
		var spawn_y := ROW_YS[0] - 12.0
		var pos := Vector2(_lane_x(col, spawn_y), spawn_y)
		var kind: String = item["kind"]
		var is_boss := (kind == "boss" or kind == "boss_final")
		enemies.append({
			"kind": kind,
			"col": col,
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
		})
		if vfx != null:
			vfx.add_ring(pos + Vector2(0, 18.0), 8.0, 64.0 if is_boss else 34.0, CardData.COL_WAX_LIGHT, 0.32, 3.2)
		if is_boss:
			_add_shake(0.42 if kind == "boss_final" else 0.35, 13.0 if kind == "boss_final" else 11.0)
			if sfx != null:
				sfx.play_core_hit()
			if vfx != null:
				var b_title := str(item.get("boss_title", "守关妖王降临"))
				var b_sub := str(item.get("boss_sub", "第 %d 波终极压迫 · 优先叠连锁破防" % wave))
				vfx.trigger_boss_alert(pos.x, b_title, b_sub)

	# 重置骑士阻挡计数
	var blocked_by: Dictionary = {}
	for key: Vector2i in grid_units.keys():
		var u: Dictionary = grid_units[key]
		var block_cap: int = int(_unit_stats(u).get("block", 0))
		if block_cap > 0:
			blocked_by[key] = block_cap

	# 敌人移动（含猎犬突袭 / 石魔免控 / 焚咒加速 / 终局魔王裂隙召唤）& 触发盖卡
	var summoned_this_tick: Array[Dictionary] = []
	for e: Dictionary in enemies:
		if bool(e["dead"]):
			continue
		e["wobble"] = float(e["wobble"]) + delta * (8.5 if e["kind"] == "hound" else (4.2 if e["kind"] == "golem" else 6.8))
		e["flash"] = maxf(0.0, float(e["flash"]) - delta * 5.5)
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
				_damage_enemy(e, pdmg, false, str(e.get("poison_source_id", "poison")))
				if vfx != null:
					vfx.add_sparks(e["pos"] + Vector2(0, -14.0), CardData.COL_POISON, 3, 24.0, 68.0, 0.24)
			e["poison_tick"] = p_tick
			if bool(e["dead"]):
				continue

		# 终局魔王周期裂隙召唤：每 5.5 秒在邻列唤出 1 只黑墨猎犬
		if e["kind"] == "boss_final" and float(e["pos"].y) > ROW_YS[0] + 40.0:
			e["boss_skill_cd"] = float(e.get("boss_skill_cd", 5.5)) - delta
			if float(e["boss_skill_cd"]) <= 0.0:
				e["boss_skill_cd"] = 5.6
				var s_col := (int(e["col"]) + (1 if rng.randf() < 0.5 else 2)) % COLS
				var sy := maxf(ROW_YS[0] + 10.0, float(e["pos"].y) - 24.0)
				var spos := Vector2(_lane_x(s_col, sy), sy)
				summoned_this_tick.append({
					"kind": "hound", "col": s_col, "pos": spos,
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

		var cell := _pos_to_cell(e["pos"])
		var is_blocked := false
		if cell.x >= 0 and blocked_by.has(cell) and int(blocked_by[cell]) > 0:
			is_blocked = true
			blocked_by[cell] = int(blocked_by[cell]) - 1
			var knight: Dictionary = grid_units[cell]
			var b_tick := float(e.get("block_tick", 0.0)) + delta
			if b_tick >= 0.85:
				b_tick -= 0.85
				var thorn_dmg := maxf(18.0, float(_unit_stats(knight).get("dmg", 24.0)) * 0.65) * _unit_dmg_mult(knight)
				_damage_enemy(e, thorn_dmg, false, str(knight.get("id", "knight")))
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
			var ny := float(e["pos"].y) + spd * delta
			e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)

		# 检查踩到盖卡
		cell = _pos_to_cell(e["pos"])
		if cell.x >= 0 and grid_traps.has(cell):
			var tr: Dictionary = grid_traps[cell]
			var tid: String = tr["id"]
			var trigger: String = str(_card_def(tid).get("trigger", "step"))
			if trigger == "step":
				_trigger_trap(cell, e)
			elif trigger == "low_hp" and float(e["hp"]) <= float(e["max_hp"]) * 0.55:
				_trigger_trap(cell, e)

		# 抵达底线扣道心
		if float(e["pos"].y) >= ROW_YS[ROWS] + 6.0 and not bool(e["dead"]):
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
		var muzzle := u_pos + Vector2(0, -18.0)
		var uid_fx: String = str(u["id"])
		_damage_enemy(target, dmg, false, uid_fx)
		if sfx != null:
			sfx.play_attack()

		var chain_hits: int = int(data.get("chain_hits", 0))
		var aoe: float = float(data.get("aoe", 0.0))
		var w_boost := 1.4 if u_star >= 3 else (1.18 if u_star >= 2 else 1.0)
		if vfx != null:
			match uid_fx:
				"wolf":
					vfx.add_projectile(muzzle, target["pos"], CardData.COL_ICE, 0.13, 7.0 * w_boost, "ice")
					vfx.add_frost_burst(target["pos"], 44.0 * w_boost, 0.34)
					vfx.add_sparks(target["pos"], CardData.COL_ICE, 6 + u_star * 2, 65.0, 180.0, 0.24)
				"scorpion", "plague_hydra":
					vfx.add_projectile(muzzle, target["pos"], CardData.COL_POISON, 0.14, 7.0 * w_boost, "venom")
					vfx.add_venom_cloud(target["pos"], (58.0 if uid_fx == "plague_hydra" else 44.0) * w_boost, 0.56)
					vfx.add_sparks(target["pos"], CardData.COL_POISON, 6 + u_star * 2, 55.0, 160.0, 0.25)
				"owl", "stag", "prophet":
					vfx.add_projectile(muzzle, target["pos"], col, 0.13, 6.8 * w_boost, "feather")
					vfx.add_arcane_nova(target["pos"], (52.0 if uid_fx == "prophet" else 40.0) * w_boost, col, 0.36)
					vfx.add_sparks(target["pos"], CardData.COL_GOLD_BRIGHT, 6 + u_star * 2, 70.0, 190.0, 0.24)
				"knight", "gargoyle", "colossus":
					vfx.add_blade_arc(muzzle, aim_dir.angle(), (74.0 if uid_fx == "colossus" else 58.0) * w_boost, col, 0.26, 1.55)
					vfx.add_quake_slam(target["pos"], maxf(48.0, aoe * CELL_W * 0.85) * w_boost, col, 0.38)
					vfx.add_sparks(target["pos"], CardData.COL_GOLD_BRIGHT, 9 + u_star * 3, 90.0, 240.0, 0.30)
				"obsidian_seraph":
					vfx.add_blade_arc(muzzle, aim_dir.angle(), 80.0 * w_boost, CardData.COL_WAX_LIGHT, 0.28, 1.75)
					vfx.add_beam(muzzle, target["pos"], CardData.COL_GOLD_BRIGHT, 0.24, 4.2 * w_boost, true)
					vfx.add_sparks(target["pos"], CardData.COL_WAX_LIGHT, 10 + u_star * 3, 95.0, 260.0, 0.30)
				_:
					if chain_hits > 0:
						vfx.add_beam(muzzle, target["pos"], col, 0.24, 3.6 * w_boost, true)
						vfx.add_ring(target["pos"], 6.0, (44.0 if aoe > 0.0 else 36.0) * w_boost, col, 0.24, 2.6 * w_boost)
						vfx.add_sparks(target["pos"], col, 7 + (u_star - 1) * 3, 70.0, 210.0, 0.26)
					else:
						vfx.add_projectile(muzzle, target["pos"], col, 0.14, 6.5 * w_boost, "orb")
						vfx.add_sparks(target["pos"], col, 5 + (u_star - 1) * 2, 60.0, 170.0, 0.22)

		var slow_v := float(data.get("slow", 0.0))
		if slow_v > 0.0:
			if not bool(target.get("slow_immune", false)):
				target["freeze"] = maxf(float(target["freeze"]), 2.2)
				target["slow_pct"] = maxf(float(target.get("slow_pct", 0.0)), slow_v)
				if vfx != null:
					vfx.add_ring(target["pos"], 8.0, 42.0, CardData.COL_ICE, 0.28, 2.8)

		var pdps := float(data.get("poison_dps", 0.0))
		if pdps > 0.0:
			target["poison_t"] = maxf(float(target.get("poison_t", 0.0)), float(data.get("poison_dur", 3.2)))
			target["poison_dps"] = maxf(float(target.get("poison_dps", 0.0)), pdps * _unit_dmg_mult(u))
			target["poison_source_id"] = uid_fx
			if bool(data.get("poison_spread", false)):
				target["poison_spread"] = true
			if vfx != null:
				vfx.add_ring(target["pos"], 6.0, 38.0, CardData.COL_POISON, 0.26, 2.4)

		var ab := float(data.get("armor_break", 0.0))
		if ab > 1.0:
			target["vuln"] = maxf(float(target["vuln"]), ab)
			if vfx != null:
				vfx.add_ring(target["pos"], 8.0, 44.0, CardData.COL_BRASS_LIGHT, 0.24, 2.6)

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
				_damage_enemy(nxt, dmg * 0.72, false, uid_fx)
				if vfx != null:
					vfx.add_beam(prev_pos, nxt["pos"], CardData.COL_GOLD_FX, 0.24, 3.0, true)
					vfx.add_sparks(nxt["pos"], CardData.COL_GOLD_BRIGHT, 6, 70.0, 180.0, 0.24)
				prev_pos = nxt["pos"]

		if aoe > 0.0:
			for other: Dictionary in enemies:
				if other != target and not bool(other["dead"]) and other["pos"].distance_to(target["pos"]) <= aoe * CELL_W:
					_damage_enemy(other, dmg * 0.65, false, uid_fx)

		# 英雄技能蓄能：满格自动施放专属奥义技
		var max_mp := 2 if u_star >= 3 else (3 if u_star >= 2 else 4)
		u["mp"] = int(u.get("mp", 0)) + 1
		if int(u["mp"]) >= max_mp:
			u["mp"] = 0
			_cast_unit_ultimate(key, u, target, u_pos, dmg, u_star)

	# 清理死亡敌人
	for i in range(enemies.size() - 1, -1, -1):
		if bool(enemies[i]["dead"]):
			enemies.remove_at(i)

	# 波次结束判定
	if phase == Phase.BATTLE and spawn_queue.is_empty() and enemies.is_empty():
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
				vfx.add_sparks(t_pos, CardData.COL_ICE, 16, 80.0, 260.0, 0.42)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 125.0 * boost:
					_damage_enemy(e, base_dmg * 1.85, true, uid)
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
				_damage_enemy(nxt, base_dmg * 1.75, true, uid)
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
					_damage_enemy(e, base_dmg * 1.9, true, uid)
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
					_damage_enemy(e, base_dmg * 1.65, true, uid)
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
					_damage_enemy(e, base_dmg * 1.45, true, uid)
		"scorpion":
			skill_name = "奥义 · 蚀骨毒雾"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 126.0 * boost, 0.95)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 130.0 * boost:
					_damage_enemy(e, base_dmg * 1.55, true, uid)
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
					_damage_enemy(e, base_dmg * 2.05, true, uid)
		"storm_eagle":
			skill_name = "奥义 · 冰雷天罚"
			skill_col = CardData.COL_ICE
			if vfx != null:
				vfx.add_frost_burst(t_pos, 134.0 * boost, 0.60)
			var struck2: Array = []
			for _k2 in range(5):
				var nxt2 := _find_nearest_excluding(t_pos, 380.0, struck2)
				if nxt2.is_empty():
					break
				struck2.append(nxt2)
				_damage_enemy(nxt2, base_dmg * 1.95, true, uid)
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
				vfx.add_quake_slam(t_pos, 152.0 * boost, CardData.COL_GOLD_BRIGHT, 0.62)
				vfx.add_blade_arc(u_pos, (t_pos - u_pos).angle(), 110.0 * boost, CardData.COL_GOLD_BRIGHT, 0.36, 2.3)
			_add_shake(0.26, 9.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
					_damage_enemy(e, base_dmg * 2.25, true, uid)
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
					_damage_enemy(e, base_dmg * 1.85, true, uid)
					if vfx != null:
						vfx.add_projectile(u_pos + Vector2(0, -18.0), e["pos"], skill_col, 0.16, 8.8, "feather")
						vfx.add_arcane_nova(e["pos"], 56.0, skill_col, 0.38)
		"plague_hydra":
			skill_name = "奥义 · 深渊双蛇噬"
			skill_col = CardData.COL_POISON
			if vfx != null:
				vfx.add_venom_cloud(t_pos, 155.0 * boost, 1.10)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 158.0 * boost:
					_damage_enemy(e, base_dmg * 2.0, true, uid)
					e["poison_t"] = maxf(float(e.get("poison_t", 0.0)), 5.5)
					e["poison_dps"] = maxf(float(e.get("poison_dps", 0.0)), base_dmg * 0.75)
					e["poison_source_id"] = uid
					e["poison_spread"] = true
		"obsidian_seraph":
			skill_name = "奥义 · 黑曜终焉剑"
			skill_col = CardData.COL_WAX_LIGHT
			if vfx != null:
				vfx.add_blade_arc(t_pos, -PI * 0.5, 138.0 * boost, CardData.COL_WAX_LIGHT, 0.40, 2.6)
				vfx.add_quake_slam(t_pos, 148.0 * boost, CardData.COL_GOLD_BRIGHT, 0.58)
				vfx.add_beam(Vector2(t_pos.x, ROW_YS[0] - 32.0), t_pos, CardData.COL_WAX_LIGHT, 0.38, 6.2, true)
			_add_shake(0.28, 10.0)
			for e: Dictionary in enemies:
				if not bool(e["dead"]) and e["pos"].distance_to(t_pos) <= 155.0 * boost:
					e["vuln"] = maxf(float(e["vuln"]), 1.55)
					_damage_enemy(e, base_dmg * 2.45, true, uid)
		_:
			skill_name = "奥义爆发"
			_damage_enemy(target, base_dmg * 1.8, true, uid)

	var codex: Dictionary = CharacterCodex.get_dossier(uid)
	var ult_title := str(codex.get("ult_name", "")) if not codex.is_empty() else ""
	if ult_title != "":
		skill_name = "奥义 · %s" % ult_title
	var is_mythic_ult := uid in ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"] or u_star >= 3
	if is_mythic_ult:
		hitstop_timer = maxf(hitstop_timer, 0.055 if u_star >= 3 else 0.045)
		if vfx != null:
			vfx.add_signature_ult_vfx(uid, u_pos, t_pos, u_star)
			var true_nm := str(codex.get("true_name", str(CardData.CARDS.get(uid, {}).get("name", uid))))
			var ult_quote := str(codex.get("ult_line", ""))
			vfx.add_ult_cutin(uid, true_nm, ult_title if ult_title != "" else skill_name, ult_quote, skill_col, u_star)
			vfx.trigger_flash(skill_col, 0.24)

	if skill_name != "":
		_add_floater(u_pos + Vector2(0, -52.0), skill_name, skill_col, 34)

func _trigger_trap(cell: Vector2i, trigger_enemy: Dictionary) -> void:
	if not grid_traps.has(cell):
		return
	var tr: Dictionary = grid_traps[cell]
	var tid: String = tr["id"]
	grid_traps.erase(cell)

	chain_count += 1
	max_chain = maxi(max_chain, chain_count)
	var trigger_chain := chain_count
	chain_decay_timer = 2.8
	var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
	var data: Dictionary = _card_def(tid)
	var base_tid := CardData.base_card_id(tid)
	var base_dmg := float(data["dmg"])
	var trap_rad_cells := float(data.get("radius_cells", 1.10))
	var c_pos := _cell_center(cell)
	if vfx != null and trigger_chain >= 2 and last_trap_pos != Vector2.ZERO and last_trap_pos.distance_to(c_pos) > 10.0:
		vfx.add_chain_link(last_trap_pos, c_pos)
	last_trap_pos = c_pos

	for fi in range(floaters.size() - 1, -1, -1):
		if str(floaters[fi]["text"]) == "已盖牌" and floaters[fi]["pos"].distance_to(c_pos) < 80.0:
			floaters.remove_at(fi)

	flip_fx.append({
		"pos": c_pos, "t": 0.62, "max_t": 0.62,
		"id": tid, "name": data["name"], "roman": data.get("roman", ""), "chain": trigger_chain,
	})
	hitstop_timer = maxf(hitstop_timer, minf(0.04 + float(trigger_chain) * 0.025, 0.12))
	_add_shake(0.20 + float(trigger_chain) * 0.06, 6.5 + float(trigger_chain) * 3.6)
	if vfx != null:
		vfx.add_ring(c_pos, 18.0, 128.0 + float(mini(trigger_chain, 4)) * 22.0, CardData.COL_GOLD_BRIGHT, 0.44, 4.8)
		vfx.add_ring(c_pos, 10.0, 88.0, CardData.COL_WAX_LIGHT, 0.34, 3.2)
		vfx.add_sparks(c_pos, CardData.COL_GOLD_BRIGHT, 16 + mini(trigger_chain * 6, 24), 100.0, 320.0, 0.45)
		vfx.add_sparks(c_pos, CardData.COL_WAX_LIGHT, 8, 80.0, 220.0, 0.36)
		vfx.add_decal(c_pos, 46.0, Color(0.28, 0.07, 0.05, 0.42), 1.8)
		if trigger_chain >= 2:
			vfx.add_chain_stamp(trigger_chain, mult)
	if sfx != null:
		sfx.play_chain(trigger_chain)

	if chain_count <= 1:
		_add_floater(c_pos + Vector2(0, -46), "翻牌 · %s" % [data["name"]], CardData.COL_GOLD_BRIGHT, 28)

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
					_damage_enemy(tgt, 52.0 * mult, true, str(u.get("id", "prophet")))
					if vfx != null:
						vfx.add_beam(_cell_center(key) + Vector2(0, -20), tgt["pos"], CardData.COL_GOLD_BRIGHT, 0.26, 3.6, true)

	# 秘银沙漏：首张盖卡双发
	var times := 1
	if relics.has("hourglass") and not hourglass_used_this_wave:
		hourglass_used_this_wave = true
		times = 2
		_pulse_relic("hourglass", c_pos)
		_add_floater(c_pos + Vector2(0, -72), "秘银沙漏 · 双发!", CardData.COL_BRASS_LIGHT, 19)

	for _r in range(times):
		match base_tid:
			"spike_trap":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						e["root"] = 2.0
						e["vuln"] = 1.35
						_damage_enemy(e, base_dmg * mult, true, base_tid)
			"eclipse_mirror":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						var ekind := str(e.get("kind", ""))
						var is_boss_e: bool = (ekind == "boss" or ekind == "boss_final")
						var knock_px := 95.0 if is_boss_e else 210.0
						var ny := maxf(ROW_YS[0] + 10.0, float(e["pos"].y) - knock_px)
						e["pos"] = Vector2(_lane_x(int(e["col"]), ny), ny)
						if is_boss_e:
							e["vuln"] = maxf(float(e["vuln"]), 1.25)
						_damage_enemy(e, base_dmg * mult, true, base_tid)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.28, 3.8, true)
			"chain_fuse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_damage_enemy(e, base_dmg * mult, true, base_tid)
				var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
				for d: Vector2i in dirs:
					var nc := cell + d
					if grid_traps.has(nc):
						if vfx != null:
							vfx.add_beam(c_pos, _cell_center(nc), CardData.COL_GOLD_BRIGHT, 0.34, 4.4, true)
							vfx.add_chain_link(c_pos, _cell_center(nc))
						_trigger_trap(nc, trigger_enemy)
			"chalice_doom":
				var chalice_kills := 0
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_damage_enemy(e, base_dmg * mult, true, base_tid)
						if bool(e["dead"]):
							chalice_kills += 1
				if chalice_kills > 0:
					var mana_back := mini(2, chalice_kills)
					mana += mana_back
					_add_floater(c_pos + Vector2(0, -68), "亡语圣杯 · +%d 灵气" % mana_back, CardData.COL_GOLD_BRIGHT, 20)
			"blood_altar":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						_damage_enemy(e, base_dmg * mult, true, base_tid)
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
						_damage_enemy(e, base_dmg * mult, true, base_tid)
			"mirror_curse":
				for e: Dictionary in enemies:
					if not bool(e["dead"]) and e["pos"].distance_to(c_pos) <= CELL_W * trap_rad_cells:
						var pct_dmg := minf(420.0, float(e["hp"]) * (0.28 if CardData.is_upgraded_id(tid) else 0.22) * mult)
						_damage_enemy(e, maxf(base_dmg * mult, pct_dmg), true, base_tid)
						if vfx != null:
							vfx.add_beam(c_pos, e["pos"], CardData.COL_WAX_LIGHT, 0.26, 3.6, true)

	# 双匙印：连锁>=3 全屏落雷
	if relics.has("keys") and trigger_chain >= 3:
		_pulse_relic("keys", GRID_RECT.get_center())
		_add_floater(GRID_RECT.get_center(), "双匙印 · 全屏落雷!", CardData.COL_GOLD_BRIGHT, 32)
		for e: Dictionary in enemies:
			if not bool(e["dead"]):
				_damage_enemy(e, 95.0 * mult, true, tid)
				if vfx != null:
					vfx.add_beam(Vector2(e["pos"].x, ROW_YS[0] - 40.0), e["pos"], CardData.COL_GOLD_BRIGHT, 0.34, 4.5, true)
					vfx.add_ring(e["pos"], 8.0, 52.0, CardData.COL_GOLD_BRIGHT, 0.30, 3.2)

func _damage_enemy(e: Dictionary, raw_dmg: float, from_trap: bool, source_id: String = "") -> void:
	if bool(e["dead"]):
		return
	var dmg := raw_dmg * float(e["vuln"])
	var source := source_id if source_id != "" else "unknown"
	damage_by_guard[source] = float(damage_by_guard.get(source, 0.0)) + maxf(0.0, dmg)
	e["hp"] = float(e["hp"]) - dmg
	e["flash"] = 1.0
	if from_trap or dmg >= 36.0:
		_add_floater(e["pos"] + Vector2(rng.randf_range(-28, 28), rng.randf_range(-34, -20)), str(int(roundf(dmg))), CardData.COL_GOLD_BRIGHT if from_trap else CardData.COL_IVORY_LIGHT, 30 if from_trap else 24)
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
		var dust_gain := 55 if is_boss else (18 if (e["kind"] == "golem" or e["kind"] == "acolyte" or e["kind"] == "wraith") else 8)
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
					vfx.add_death_burst(e["pos"], e["kind"] == "boss")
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
				_show_toast("击败守关妖王！请先选择 1 件法器")
				_save_run_checkpoint()
				return
		else:
			stardust += 120
			mana += 2
			_add_floater(Vector2(VIEW_W * 0.5, 420.0), "法器已满5槽 · 转化 +120星屑 +2灵气", CardData.COL_GOLD_BRIGHT, 24)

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
	var kinds_seen: Array[String] = []
	for item: Dictionary in list:
		var kd := str(item.get("kind", "fiend"))
		if kd != "fiend" and kd != "boss" and kd != "boss_final" and not kinds_seen.has(kd):
			kinds_seen.append(kd)
	var tags: PackedStringArray = []
	for kd: String in kinds_seen:
		match kd:
			"hound": tags.append("猎犬[突袭]")
			"raven": tags.append("冥鸦")
			"golem": tags.append("石魔[免减速]")
			"acolyte": tags.append("侍从[亡语加速]")
			"wraith": tags.append("影魅[半血分裂]")
	var tag_str := (" · " + " / ".join(tags.slice(0, mini(3, tags.size())))) if tags.size() > 0 else ""
	if wave_preview_is_boss:
		var b_name := str(CardData.BOSS_INTRO_STORY.get(wave, {}).get("boss", "守关妖王"))
		wave_preview_text = "第 %d 波妖王战：%d 敌 ·【%s】压阵%s" % [wave, list.size(), b_name, tag_str]
	else:
		wave_preview_text = "第 %d 波预告：%d 敌%s" % [wave, list.size(), tag_str if tag_str != "" else " · 常规蚀影小鬼冲锋"]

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
	phase = Phase.BATTLE
	selected_hand_idx = -1
	wave_timer = 0.0
	spawn_queue = CardData.get_wave_enemies(wave)
	if calamity_level > 0:
		var cal_mult := 1.0 + float(calamity_level) * 0.22
		for c_item: Dictionary in spawn_queue:
			c_item["hp"] = float(c_item["hp"]) * cal_mult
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
		var sub := "守关妖王压阵 · 巧用盖牌连锁破局" if CardData.BOSS_WAVES.has(wave) else "共 %d 只妖物突进 · 可随时补埋暗牌" % spawn_queue.size()
		vfx.add_banner("第 %d 波 · 妖潮来袭" % wave, sub, CardData.COL_WAX_LIGHT if CardData.BOSS_WAVES.has(wave) else CardData.COL_GOLD_FX, 1.55)
	_show_toast("第 %d 波开始！盖卡将在触发时自动翻开" % wave)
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
			grimoire_fx.spawn_spell_ritual(to_pos, sp_col, maxf(0.72, dur + 0.26))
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
		var card_tier := int(data.get("tier", 1))
		if not grid_units.has(cell):
			mana -= cost
			var origin := _consume_hand_card(idx)
			discard_pile.append(cid)
			selected_hand_idx = -1
			var fly_dur := 0.16 if from_drag else 0.25
			_enqueue_play_fly(cid, "fusion" if card_tier >= 2 else "unit", origin, _cell_center(cell), fly_dur)
			if vfx != null:
				vfx.add_card_slam(_cell_center(cell), data.get("color", CardData.COL_GOLD_FX))
			var u_entry := {
				"id": base_cid, "upgraded": is_up, "weapons": [],
				"cd": 0.25, "kick": 1.0, "flash": 0.8, "recoil": Vector2.ZERO,
				"spawn_delay": fly_dur * 0.72, "spawn_t": 0.30, "spawn_max": 0.30,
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
					if tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": res["visual_id"], "prev_id": prev_id, "fusion": res, "weapons": carried_weapons,
						"cd": 0.2, "kick": 1.3, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.38, "spawn_max": 0.38,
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
					if tutorial_step <= 1:
						tutorial_step = 2
					var fly_dur := 0.18 if from_drag else 0.27
					_enqueue_play_fly(cid, "fusion", origin, _cell_center(cell), fly_dur)
					grid_units[cell] = {
						"id": asc["visual_id"], "prev_id": prev_id, "fusion": asc, "weapons": carried_weapons,
						"cd": 0.15, "kick": 1.45, "flash": 1.0, "recoil": Vector2.ZERO,
						"spawn_delay": fly_dur * 0.76, "spawn_t": 0.42, "spawn_max": 0.42,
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
		if vfx != null:
			vfx.add_card_slam(_cell_center(cell), CardData.COL_WAX_LIGHT)
		grid_traps[cell] = {
			"id": cid, "place_delay": fly_dur * 0.85, "place_t": 0.24, "place_max": 0.24,
			"impact_done": false,
		}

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
					if tutorial_step <= 1:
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
				_add_floater(Vector2(VIEW_W * 0.5, 520.0), "%s · 立刻抽 %d 张!" % [str(data["name"]), draw_n], CardData.COL_GOLD_BRIGHT, 28)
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
				_add_floater(Vector2(VIEW_W * 0.5, 520.0), "%s · 连锁倍率 +%d%%!" % [str(data["name"]), int(roundf(add_m * 100.0))], CardData.COL_GOLD_BRIGHT, 28)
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
					_add_floater(GRID_RECT.get_center(), "%s · 斩杀回灵 +%d!" % [str(data["name"]), harvested], CardData.COL_GOLD_BRIGHT, 28)
				else:
					_add_floater(GRID_RECT.get_center(), "%s · 全屏 %d 伤!" % [str(data["name"]), int(sh_dmg)], CardData.COL_WAX_LIGHT, 28)
				if vfx != null:
					vfx.trigger_flash(CardData.COL_WAX_LIGHT, 0.18)
				if sfx != null:
					sfx.play_chain(2)
				_show_toast("%s：全屏 %d 伤，斩杀回灵 +%d" % [str(data["name"]), int(sh_dmg), harvested])
			"trap_echo":
				var empty_cells: Array[Vector2i] = []
				for rr in [2, 3, 4, 1, 5, 0]:
					for cc_i in range(COLS):
						var c_try := Vector2i(cc_i, rr)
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
				_add_floater(Vector2(VIEW_W * 0.5, 520.0), "%s · 自动埋设 %d 暗牌!" % [str(data["name"]), placed], CardData.COL_WAX_LIGHT, 28)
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
	_add_floater(pa + Vector2(0, -64), "契约融合 · %s!" % str(pick_res["name"]), CardData.COL_GOLD_BRIGHT, 26)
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

func _has_hand_mythic_pair(idx: int) -> bool:
	if idx < 0 or idx >= hand.size():
		return false
	var cid := hand[idx]
	if not CardData.has_card(cid) or int(_card_def(cid)["type"]) != CardData.CardType.UNIT:
		return false
	for j in range(hand.size()):
		if j == idx:
			continue
		if CardData.find_fusion(cid, hand[j]) != "":
			return true
	return false

# ── Input ────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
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
		var mouse_touch := InputEventMouseButton.new()
		mouse_touch.button_index = MOUSE_BUTTON_LEFT
		mouse_touch.pressed = touch.pressed
		mouse_touch.position = touch.position
		mouse_touch.global_position = touch.position
		_input(mouse_touch)
		return
	if event is InputEventScreenDrag:
		var screen_drag := event as InputEventScreenDrag
		var mouse_drag := InputEventMouseMotion.new()
		mouse_drag.position = screen_drag.position
		mouse_drag.global_position = screen_drag.position
		mouse_drag.relative = screen_drag.relative
		mouse_drag.velocity = screen_drag.velocity
		_input(mouse_drag)
		return
	if event is InputEventMouseMotion:
		_update_hover(event.position)
		if phase == Phase.ARCHIVE and archive_touch_active and inspect_card_id == "":
			var archive_dx: float = event.position.x - archive_touch_start.x
			archive_drag_progress = clampf(-archive_dx / 240.0, -1.0, 1.0)
			if absf(archive_dx) >= 56.0:
				archive_touch_swiped = true
				var archive_items := _get_archive_items()
				var archive_pages := maxi(1, int(ceil(float(archive_items.size()) / 4.0)))
				var archive_dir := -1 if archive_dx > 0.0 else 1
				var new_page := clampi(archive_page + archive_dir, 0, archive_pages - 1)
				if new_page != archive_page:
					archive_page = new_page
					archive_reveal_t = 0.0
					if grimoire_fx != null:
						grimoire_fx.trigger_page_flip(ARCHIVE_BOOK_RECT, archive_dir, CardData.COL_GOLD_BRIGHT)
					if sfx != null:
						sfx.play_page_turn(archive_dir)
				archive_touch_active = false
				archive_drag_progress = 0.0
			return
		if inspect_card_id == "" and not codex_open:
			if swipe_blank_active:
				var dx_b: float = event.position.x - drag_start_pos.x
				if absf(dx_b) >= 8.0 and hand.size() > 1:
					is_swiping_hand = true
					hand_scroll = clampf(swipe_start_scroll - dx_b / 150.0, 0.0, float(maxi(0, hand.size() - 1)))
					hand_target_scroll = float(roundi(hand_scroll))
					var snap_b := roundi(hand_scroll)
					if snap_b != swipe_last_snap:
						swipe_last_snap = snap_b
						if sfx != null:
							sfx.play_card_tick(snap_b % 6)
			elif drag_hand_idx >= 0 and drag_hand_idx < hand.size():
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
				if not is_dragging and not is_swiping_hand:
					# 横向滑动主导 -> 翻阅立体折页手牌
					if hand.size() > 1 and absf(dp.x) >= 14.0 and absf(dp.x) > absf(dp.y) * 1.15:
						is_swiping_hand = true
						idle_timer = 0.0
						inspect_press_idx = -1
						inspect_press_t = 0.0
						swipe_last_snap = roundi(hand_scroll)
					# 向上拖出主导 -> 抽出卡牌上阵
					elif dp.y <= -14.0 and absf(dp.y) >= absf(dp.x):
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
				if is_swiping_hand:
					hand_scroll = clampf(swipe_start_scroll - dp.x / 150.0, 0.0, float(maxi(0, hand.size() - 1)))
					hand_target_scroll = float(roundi(hand_scroll))
					var snap_i := roundi(hand_scroll)
					if snap_i != swipe_last_snap:
						swipe_last_snap = snap_i
						if sfx != null:
							sfx.play_card_tick(snap_i % 6)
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
			_enter_world_hub()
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
			for i in range(mini(MAX_RELICS, relics.size())):
				if event.position.distance_to(_relic_slot_center(i)) <= 40.0:
					_open_card_inspector(relics[i], true)
					return
			var rcell := _pos_to_cell(event.position)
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
		if event.pressed:
			if phase == Phase.ARCHIVE and inspect_card_id == "":
				archive_touch_active = true
				archive_touch_start = event.position
				archive_touch_swiped = false
				archive_drag_progress = 0.0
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
					if Rect2(VIEW_W * 0.5 - 118.0, 214.0, 236.0, 38.0).has_point(event.position):
						inspect_preview_star = 3 if inspect_preview_star == 2 else 2
						if grimoire_fx != null:
							grimoire_fx.trigger_star_burst(CardData.COL_GOLD_BRIGHT if inspect_preview_star >= 3 else CardData.COL_STORM)
							grimoire_fx.emit_card_dust(Vector2(VIEW_W * 0.5, 540.0), CardData.COL_GOLD_BRIGHT, 22, 85.0, 260.0, 0.65)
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
				if _expanded_rect(_top_safe_rect(BTN_CODEX), 6.0).has_point(event.position) or not CODEX_RECT.has_point(event.position):
					codex_open = false
					if sfx != null:
						sfx.play_ui_click()
				return
			if phase == Phase.PREP or phase == Phase.BATTLE:
				if tutorial_step < 3 and _top_safe_rect(BTN_TUT_SKIP).has_point(event.position):
					tutorial_step = 3
					if sfx != null:
						sfx.play_ui_click()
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
				elif event.position.y >= HAND_BASE_Y:
					swipe_blank_active = true
					drag_start_pos = event.position
					swipe_start_scroll = hand_scroll
					swipe_last_snap = roundi(hand_scroll)
					return
			_handle_click(event.position)
		else:
			if phase == Phase.ARCHIVE and archive_touch_active:
				archive_touch_active = false
				archive_drag_progress = 0.0
				if not archive_touch_swiped:
					_handle_click(event.position)
				return
			inspect_press_idx = -1
			inspect_press_t = 0.0
			if swipe_blank_active:
				swipe_blank_active = false
				if is_swiping_hand:
					is_swiping_hand = false
					var snapped_b := clampi(roundi(hand_scroll), 0, maxi(0, hand.size() - 1))
					hand_target_scroll = float(snapped_b)
					if hand.size() > 0:
						selected_hand_idx = snapped_b
				return
			if drag_hand_idx >= 0:
				var idx := drag_hand_idx
				var was_drag := is_dragging
				var was_swipe := is_swiping_hand
				var was_cancelled := drag_cancel_active or _is_drag_cancel_zone(event.position)
				drag_hand_idx = -1
				is_dragging = false
				is_swiping_hand = false
				drag_cancel_active = false
				drag_velocity = Vector2.ZERO
				if grimoire_fx != null:
					grimoire_fx.clear_drag_trail()
				if was_swipe:
					var snapped := clampi(roundi(hand_scroll), 0, maxi(0, hand.size() - 1))
					hand_target_scroll = float(snapped)
					if hand.size() > 0:
						selected_hand_idx = snapped
					return
				if idx < hand.size():
					var is_spell := int(_card_def(hand[idx])["type"]) == CardData.CardType.SPELL
					if was_drag and not was_cancelled:
						var cell := _pos_to_cell(event.position)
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
						# 轻点侧边折页 -> 丝滑翻折到中心并选中！
						if absf(float(idx) - hand_target_scroll) > 0.35:
							hand_target_scroll = float(idx)
							selected_hand_idx = idx
							if sfx != null:
								sfx.play_card_tick(idx % 6)
						elif is_spell and selected_hand_idx == idx:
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
			if _pact_card_rect(i).has_point(pos):
				hover_pick_idx = i
				break
		return
	if phase == Phase.ARCHIVE:
		var items := _get_archive_items()
		var page_start := archive_page * 4
		for i in range(4):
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
	hover_cell = _pos_to_cell(pos)
	hover_hand_idx = _pick_hand_card_at(pos)
	hover_relic_idx = -1
	for i in range(5):
		if pos.distance_to(_relic_slot_center(i)) <= 38.0:
			hover_relic_idx = i
			break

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
		if _top_safe_rect(BTN_TITLE_MUTE).has_point(pos):
			if sfx != null:
				sfx.toggle_mute()
			_save_meta_save()
			return
		if BTN_TITLE_START.has_point(pos):
			_enter_world_hub()
			return
		if resume_available and BTN_TITLE_CONTINUE.has_point(pos):
			if _load_run_save():
				if sfx != null:
					sfx.play_ui_click()
				return
		return

	if phase == Phase.WORLD_HUB:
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
		if BTN_HUB_TABLE.has_point(pos):
			if resume_available and _load_run_save():
				if sfx != null:
					sfx.play_ui_click()
			else:
				_enter_prologue()
			return
		if resume_available and BTN_HUB_NEW.has_point(pos):
			confirm_new_game = not confirm_new_game
			if confirm_new_game:
				_show_toast("再次点击以清除旧牌局并开启新局")
			else:
				_clear_run_save()
				_enter_prologue()
			return
		if BTN_HUB_ARCHIVE.has_point(pos):
			phase = Phase.ARCHIVE
			archive_tab = 0
			archive_page = 0
			archive_reveal_t = 0.0
			if grimoire_fx != null:
				grimoire_fx.trigger_page_flip(ARCHIVE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if BTN_HUB_CHRONICLE.has_point(pos):
			phase = Phase.CHRONICLE
			if grimoire_fx != null:
				grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_FX)
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if BTN_HUB_PACT.has_point(pos):
			phase = Phase.PACT_PICK
			pact_enter_t = 0.0
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if BTN_HUB_MENU.has_point(pos):
			menu_open = true
			if sfx != null:
				sfx.play_ui_click()
			return
		if BTN_HUB_RACE.has_point(pos):
			phase = Phase.RACE_MODE
			if race_mode != null:
				race_mode.enter_setup()
			if sfx != null:
				sfx.play_page_turn(1)
			return
		if BTN_HUB_BACK.has_point(pos):
			phase = Phase.TITLE
			return
		return

	if phase == Phase.RACE_MODE:
		if race_mode != null:
			var r_act: String = str(race_mode.handle_click(pos, sfx, top_safe_lift))
			if r_act == "back_hub":
				phase = Phase.WORLD_HUB
				if sfx != null:
					sfx.play_ui_click()
		return

	if phase == Phase.CHRONICLE:
		if _top_safe_rect(BTN_CHRONICLE_BACK).has_point(pos):
			phase = Phase.WORLD_HUB
			return
		if _top_safe_rect(BTN_CHRONICLE_REPLAY).has_point(pos):
			_enter_prologue()
			return
		if Rect2(76.0, 132.0, 272.0, 46.0).has_point(pos):
			if chronicle_page != 0:
				chronicle_page = 0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, -1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if Rect2(372.0, 132.0, 272.0, 46.0).has_point(pos):
			if chronicle_page != 1:
				chronicle_page = 1
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(CHRONICLE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(1)
			return
		return

	if phase == Phase.PROLOGUE:
		if _top_safe_rect(BTN_PROLOGUE_SKIP).has_point(pos):
			phase = Phase.PACT_PICK
			pact_enter_t = 0.0
			hover_pick_idx = -1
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
			if _pact_card_rect(i).has_point(pos):
				var pid := str(CardData.STARTER_PACTS[i]["id"])
				if sfx != null:
					sfx.play_ui_click()
				_start_new_game(pid)
				return
		return

	if phase == Phase.ARCHIVE:
		if _top_safe_rect(BTN_ARCHIVE_BACK).has_point(pos):
			phase = Phase.WORLD_HUB
			if sfx != null:
				sfx.play_ui_click()
			return
		for t_i in range(5):
			if _archive_tab_rect(t_i).has_point(pos):
				var t_dir := 1 if t_i >= archive_tab else -1
				archive_tab = t_i
				archive_page = 0
				archive_reveal_t = 0.0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(ARCHIVE_BOOK_RECT, t_dir, CardData.COL_WAX_LIGHT if t_i == 1 else CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(t_dir)
				return
		var items_page := _get_archive_items()
		var pages := maxi(1, int(ceil(float(items_page.size()) / 4.0)))
		if BTN_ARCHIVE_PREV.has_point(pos):
			var prev_p := clampi(archive_page - 1, 0, pages - 1)
			if prev_p != archive_page:
				archive_page = prev_p
				archive_reveal_t = 0.0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(ARCHIVE_BOOK_RECT, -1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(-1)
			return
		if BTN_ARCHIVE_NEXT.has_point(pos):
			var next_p := clampi(archive_page + 1, 0, pages - 1)
			if next_p != archive_page:
				archive_page = next_p
				archive_reveal_t = 0.0
				if grimoire_fx != null:
					grimoire_fx.trigger_page_flip(ARCHIVE_BOOK_RECT, 1, CardData.COL_GOLD_BRIGHT)
				if sfx != null:
					sfx.play_page_turn(1)
			return
		for i in range(4):
			var item_i := archive_page * 4 + i
			if item_i < items_page.size() and _archive_card_hit_rect(i).has_point(pos):
				if archive_tab == 4:
					var fusion_parts := str(items_page[item_i]).split("+")
					if fusion_parts.size() >= 3:
						_open_card_inspector(str(fusion_parts[2]), false)
					return
				var archive_id := _archive_item_base_id(str(items_page[item_i]))
				_open_card_inspector(archive_id, archive_tab == 3)
				if archive_tab == 0 and str(items_page[item_i]).ends_with("#3"):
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
					_enter_card_pick("获得法器【%s】，请择 1 张牌入库" % rname)
				else:
					_advance_to_next_wave("获得法器【%s】，进入第 %d 波" % [rname, wave + 1])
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
		if int(chapter_char_t) < chapter_quote.length():
			chapter_char_t = float(chapter_quote.length())
		else:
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
		if Rect2(200.0, 932.0, 320.0, 62.0).has_point(pos):
			if sfx != null:
				sfx.play_ui_click()
			_open_chapter_or_prep("离开星屑工坊 · 迎战第 %d 波" % wave)
			return
		return

	if phase == Phase.TRUE_ENDING:
		var fl := CardData.TRUE_ENDING_LINES[clampi(ending_step, 0, CardData.TRUE_ENDING_LINES.size() - 1)]
		if int(ending_char_t) < fl.length():
			ending_char_t = float(fl.length())
		else:
			ending_step += 1
			ending_char_t = 0.0
			if sfx != null:
				sfx.play_ui_click()
			if ending_step >= CardData.TRUE_ENDING_LINES.size():
				phase = Phase.VICTORY
		return

	if phase == Phase.VICTORY or phase == Phase.DEFEAT:
		var win_end := (phase == Phase.VICTORY)
		if win_end and BTN_END_CALAMITY.has_point(pos):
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

	if _expanded_rect(_top_safe_rect(BTN_CODEX), 6.0).has_point(pos):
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

	if _expanded_rect(_top_safe_rect(BTN_MUTE), 6.0).has_point(pos):
		if sfx != null:
			var now_muted := sfx.toggle_mute()
			_save_meta_save()
			if not now_muted:
				sfx.play_ui_click()
			_show_toast("已开启音效" if not now_muted else "已静音")
		return

	if _expanded_rect(_top_safe_rect(BTN_RESET), 6.0).has_point(pos):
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
		var cell := _pos_to_cell(pos)
		if cell.x >= 0:
			_try_play_card(selected_hand_idx, cell)
			return
	elif phase == Phase.BATTLE:
		var bcell := _pos_to_cell(pos)
		if bcell.x >= 0 and grid_units.has(bcell):
			var bu: Dictionary = grid_units[bcell]
			_open_card_inspector(str(bu["id"]), false, bu.get("fusion", {}), bcell)
			return
	elif phase == Phase.PREP:
		var pcell := _pos_to_cell(pos)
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
	return TarotRenderer.get_tex("res://assets/ui/board_bg.png") != null

func _relic_slot_center(i: int) -> Vector2:
	if _has_bg():
		return Vector2(148.0 + float(i) * 105.9, 78.0 + top_safe_lift)
	return Vector2(124.0 + float(i) * 118.0, 80.0 + top_safe_lift)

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

func _hand_card_rect(idx: int) -> Rect2:
	if idx < 0 or idx >= hand.size():
		return Rect2()
	var center := _hand_slot_target_center(idx, hand.size())
	var sc := _hand_slot_scale(idx)
	var fold := _hand_slot_fold_sx(idx)
	if idx < hand_anim.size() and hand_anim[idx].has("pos"):
		center = hand_anim[idx]["pos"]
		sc = float(hand_anim[idx].get("scale", sc))
		fold = float(hand_anim[idx].get("fold_sx", fold))
	# Axis-aligned hit box is intentionally a little wider than the folded art.
	# This keeps the 232x340 focus card and the two side cards comfortable to tap.
	var w := HAND_CARD_W * sc * maxf(0.82, fold) + 18.0
	var h := HAND_CARD_H * sc + 18.0
	return Rect2(center.x - w * 0.5, center.y - h * 0.5, w, h)

func _is_drag_cancel_zone(pos: Vector2) -> bool:
	return pos.y >= VIEW_H - HAND_CANCEL_ZONE_H

func _relic_card_rect(idx: int, total: int) -> Rect2:
	var cw := 206.0
	var ch := 302.0
	var gap := 12.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	return Rect2(start_x + float(idx) * (cw + gap), 456.0, cw, ch)

func _pick_card_rect(idx: int, total: int) -> Rect2:
	var cw := 206.0
	var ch := 302.0
	var gap := 12.0
	var total_w := float(total) * cw + float(maxi(0, total - 1)) * gap
	var start_x := (VIEW_W - total_w) * 0.5
	var y := 464.0 - (16.0 if idx == hover_pick_idx else 0.0)
	return Rect2(start_x + float(idx) * (cw + gap), y, cw, ch)

func _add_shake(duration: float, strength: float) -> void:
	shake_timer = maxf(shake_timer, duration)
	shake_strength = maxf(shake_strength, strength)

func _show_toast(msg: String) -> void:
	toast_text = msg
	toast_timer = 2.8

func _expanded_rect(rect: Rect2, margin: float) -> Rect2:
	return Rect2(rect.position - Vector2(margin, margin), rect.size + Vector2(margin * 2.0, margin * 2.0))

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

func _update_fx(delta: float) -> void:
	for i in range(flip_fx.size() - 1, -1, -1):
		flip_fx[i]["t"] = float(flip_fx[i]["t"]) - delta
		if float(flip_fx[i]["t"]) <= 0.0:
			flip_fx.remove_at(i)
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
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
	var shake_off := Vector2.ZERO
	if shake_timer > 0.0:
		shake_off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake_strength
	_frame_shake = shake_off
	draw_set_transform(shake_off, 0.0, Vector2.ONE)

	# 1. 背景炭灰石桌
	draw_rect(Rect2(-20, -20, VIEW_W + 40, VIEW_H + 40), CardData.COL_BG, true)
	var bg_tex := TarotRenderer.get_tex("res://assets/ui/board_bg.png")
	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(1.14, 1.10, 1.05, 1.0))
	else:
		draw_rect(Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), CardData.COL_SLATE_DARK, true)
		TarotRenderer.draw_brass_frame(self, Rect2(24, 18, VIEW_W - 48, VIEW_H - 36), 2.5, CardData.COL_BRASS_DARK, true)

	# 2. 环境动态烛火微尘（随波次演进）
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave)

	# Keep the battle HUD out of title, hub and archive surfaces. It used to be
	# painted underneath every modal, which made dense text compete with cards.
	var show_battle_surface := phase == Phase.PREP or phase == Phase.BATTLE
	if show_battle_surface:
		_draw_relic_bar()
		_draw_status_strip()
		_draw_grid()
		_draw_action_bar()
		_draw_hand()
		_draw_fusion_tethers()
		if grimoire_fx != null:
			grimoire_fx.draw_spell_rituals(self)
		_draw_play_fly_fx()
		_draw_fx()
		_draw_info_banner()
		_draw_tutorial_guide()
		_draw_unit_inspector()
		_draw_drag_ghost()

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

func _draw_world_hub_overlay() -> void:
	var bg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(1.12, 1.07, 1.00, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.015, 0.16), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)

	# 全屏大画幅活体看板守卫（多层柔焦暖金背光辉晕 + GPU 镜面流光）
	var show_uid: String = HUB_SHOWCASE_IDS[int(global_time / 14.0) % HUB_SHOWCASE_IDS.size()]
	var show_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % show_uid)
	var show_codex: Dictionary = CharacterCodex.get_dossier(show_uid)
	var bob := sin(global_time * 1.45) * 6.0
	var halo_c := Vector2(VIEW_W * 0.5, 336.0)
	for hi in range(5):
		var hr := 255.0 - float(hi) * 38.0
		var ha := 0.045 + float(hi) * 0.028
		draw_circle(halo_c, hr, Color(1.0, 0.84, 0.52, ha))
	draw_arc(halo_c, 214.0, global_time * 0.22, global_time * 0.22 + TAU * 0.78, 56, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.34), 1.6)
	if _hub_portrait_sprite != null and show_tex != null and not menu_open and inspect_card_id == "":
		var show_source := CardShowcase.portrait_source_rect(show_tex)
		var current_hub_atlas := _hub_portrait_sprite.texture as AtlasTexture
		if current_hub_atlas == null or current_hub_atlas.atlas != show_tex:
			_hub_portrait_sprite.texture = CardShowcase.make_portrait_atlas(show_tex)
		_hub_portrait_sprite.position = Vector2(VIEW_W * 0.5, 326.0 + bob)
		var sc_h := 430.0 / maxf(1.0, show_source.size.y)
		_hub_portrait_sprite.scale = Vector2(sc_h, sc_h)
		_hub_portrait_sprite.modulate = Color(1.06, 1.04, 1.01, 0.99)
		_hub_portrait_sprite.visible = true
		if _hub_shader_mat != null:
			_hub_shader_mat.set_shader_parameter("time_sec", global_time)
			_hub_shader_mat.set_shader_parameter("glint_pos", sin(global_time * 0.7) * 0.75)
			_hub_shader_mat.set_shader_parameter("mirror_strength", 0.78)
			_hub_shader_mat.set_shader_parameter("sparkle_strength", 0.68)
			_hub_shader_mat.set_shader_parameter("glint_color", CardData.COL_GOLD_BRIGHT)
	elif _hub_portrait_sprite != null:
		_hub_portrait_sprite.visible = false

	# 轻透暖金景深柔化（保留下方教堂烛火与紫绒塔罗桌面的通透高级感）
	for si in range(6):
		var fy := 548.0 + float(si) * 120.0
		draw_rect(Rect2(0.0, fy, VIEW_W, 130.0), Color(0.025, 0.018, 0.014, 0.08 + float(si) * 0.075), true)

	# 顶部极简安全区状态条
	var top := Rect2(34.0, 56.0 + top_safe_lift, VIEW_W - 68.0, 48.0)
	TarotRenderer.draw_ui_panel(self, top, Color(0.095, 0.075, 0.058, 0.90), CardData.COL_BRASS_DARK, 0.96, false)
	var total_codex := CardData.CARDS.size() + CardData.RELICS.size()
	var owned_codex := discovered_cards.size() + discovered_relics.size()
	var total_notes := CardData.BOSS_INTRO_STORY.size()
	_txt_fit(Vector2(190.0, top.get_center().y), "法典 %d/%d  ·  纪事 %d/%d" % [owned_codex, total_codex, unlocked_notes.size(), total_notes], 330.0, 14, CardData.COL_UI_TEXT, 11)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_HUB_TOP_MENU), font, "菜单", 15, "slate", true)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_HUB_TOP_MUTE), font, "静" if (sfx != null and sfx.is_muted()) else "音", 14, "crimson" if (sfx != null and sfx.is_muted()) else "slate", true)

	# 角色铭牌与神秘学低语
	var show_name := "%s · %s" % [str(show_codex.get("true_name", "")), str(show_codex.get("title", ""))] if not show_codex.is_empty() else "钟楼圣殿 · 主厅"
	var show_quote := str(show_codex.get("deploy_line", "牌桌已为你留座，执牌人。")) if not show_codex.is_empty() else "牌桌已为你留座，执牌人。"
	TarotRenderer.draw_ui_section_label(self, font, Rect2(64.0, 548.0, VIEW_W - 128.0, 34.0), "今日的牌桌", "主厅")
	_txt_fit(Vector2(VIEW_W * 0.5, 594.0), show_name, 500.0, 20, CardData.COL_UI_PRIMARY, 13)
	_txt_fit(Vector2(VIEW_W * 0.5, 618.0), show_quote, 520.0, 13, CardData.COL_UI_TEXT, 11)

	var table_label := "继续牌局 · 第 %d 波" % resume_wave if resume_available else "入 座 开 局"
	TarotRenderer.draw_ornate_button(self, BTN_HUB_TABLE, font, table_label, 25, "crimson" if resume_available else "gold", true, 0.52 + 0.28 * sin(global_time * 3.0))
	if resume_available:
		TarotRenderer.draw_ornate_button(self, BTN_HUB_NEW, font, "开启新牌局", 16, "slate", true)

	TarotRenderer.draw_ornate_button(self, BTN_HUB_ARCHIVE, font, "《缄默法典》", 19, "gold", true)
	TarotRenderer.draw_ornate_button(self, BTN_HUB_CHRONICLE, font, "《钟楼纪事》", 19, "gold", true)
	TarotRenderer.draw_ornate_button(self, BTN_HUB_PACT, font, "初始契约", 18, "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_HUB_MENU, font, "系统菜单", 18, "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_HUB_RACE, font, "♠ 星轨竞速 · 扑克赛局 ♦", 20, "gold", true, 0.36 + 0.24 * sin(global_time * 2.6 + 1.1))
	_txt_center(Vector2(VIEW_W * 0.5, 1068.0), "法典收录 %d/%d · 最高抵达第 %d 波" % [owned_codex, total_codex, highest_wave], 15, CardData.COL_BRASS_LIGHT)

func _draw_chronicle_overlay() -> void:
	var bg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.96, 0.92, 0.86, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.015, 0.42), true)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_CHRONICLE_BACK), font, "返回", 16, "slate", true)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_CHRONICLE_REPLAY), font, "重演序章", 15, "gold", true)
	_txt_center(Vector2(VIEW_W * 0.5, 90.0), "钟 楼 纪 事", 31, CardData.COL_GOLD_BRIGHT)
	var tab_a := Rect2(76.0, 132.0, 272.0, 46.0)
	var tab_b := Rect2(372.0, 132.0, 272.0, 46.0)
	TarotRenderer.draw_ornate_button(self, tab_a, font, "三幕编年", 17, "gold" if chronicle_page == 0 else "slate", true)
	TarotRenderer.draw_ornate_button(self, tab_b, font, "庄家手记", 17, "gold" if chronicle_page == 1 else "slate", true)
	var paper := CHRONICLE_BOOK_RECT
	if grimoire_fx != null:
		grimoire_fx.draw_grimoire_binding(self, paper, chronicle_page, 2, global_time, false)
	else:
		TarotRenderer.draw_ornate_panel(self, paper, Color(0.16, 0.12, 0.075, 0.98), Color(0.055, 0.038, 0.024, 0.98), CardData.COL_GOLD_FX, true)
	if chronicle_page == 0:
		TarotRenderer.draw_gradient_ribbon(self, Rect2(144.0, 232.0, 432.0, 38.0), Color(0.11, 0.08, 0.052, 0.92), CardData.COL_GOLD_FX, 1.0)
		_txt_center(Vector2(VIEW_W * 0.5, 251.0), "序章 · 灰烬回廊 · 蚀日终局", 20, CardData.COL_GOLD_BRIGHT)
		_draw_wrapped_lines(VIEW_W * 0.5, 304.0, PROLOGUE_LINES[0], 24, 30.0, 17, CardData.COL_IVORY_LIGHT)
		_draw_engraved_divider(110.0, VIEW_W - 110.0, 396.0, 0.55, true)
		var chapter_keys: Array = CardData.CHAPTERS.keys()
		chapter_keys.sort()
		var romans := ["I", "II", "III"]
		for i in range(mini(3, chapter_keys.size())):
			var y := 424.0 + float(i) * 168.0
			var ch: Dictionary = CardData.CHAPTERS[chapter_keys[i]]
			var row := Rect2(78.0, y, 564.0, 140.0)
			var act_title := str(ch.get("act", "")) + " · " + str(ch.get("title", ""))
			var act_desc := str(ch.get("quote", ch.get("sub", "")))
			TarotRenderer.draw_choice_card(self, font, row, romans[i], act_title, act_desc, row.has_point(hover_pos), CardData.COL_GOLD_FX, false)
	else:
		TarotRenderer.draw_gradient_ribbon(self, Rect2(180.0, 232.0, 360.0, 38.0), Color(0.11, 0.08, 0.052, 0.92), CardData.COL_GOLD_FX, 1.0)
		_txt_center(Vector2(VIEW_W * 0.5, 251.0), "庄 家 手 记 · 残 卷 录", 20, CardData.COL_GOLD_BRIGHT)
		_draw_engraved_divider(110.0, VIEW_W - 110.0, 290.0, 0.55, true)
		var boss_keys: Array = CardData.BOSS_INTRO_STORY.keys()
		boss_keys.sort()
		var note_romans: Array[String] = ["I", "II", "III", "IV"]
		for i in range(boss_keys.size()):
			var boss_wave := int(boss_keys[i])
			var story: Dictionary = CardData.BOSS_INTRO_STORY[boss_keys[i]]
			var y := 314.0 + float(i) * 144.0
			var row := Rect2(78.0, y, 564.0, 122.0)
			var note_id := str(story.get("note", ""))
			var unlocked := unlocked_notes.has(note_id)
			var r_badge: String = note_romans[mini(i, note_romans.size() - 1)]
			if unlocked:
				TarotRenderer.draw_choice_card(self, font, row, r_badge, "第 %d 波 · %s" % [boss_wave, str(story.get("boss", "守关妖王"))], "%s  %s" % [note_id, str(story.get("quote", ""))], row.has_point(hover_pos), CardData.COL_GOLD_BRIGHT, false)
			else:
				TarotRenderer.draw_choice_card(self, font, row, "封", "残卷封印 · 第 %d 波妖王" % boss_wave, "击败第 %d 波守关妖王即可撕开红蜡封印" % boss_wave, false, CardData.COL_BRASS_DARK, true)
	if grimoire_fx != null:
		grimoire_fx.draw_page_flip_fx(self, CHRONICLE_BOOK_RECT)

func _draw_menu_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.01, 0.008, 0.006, 0.78), true)
	var modal_tex := TarotRenderer.get_tex("res://assets/ui/modal_bg.png")
	if modal_tex != null:
		draw_texture_rect(modal_tex, MENU_RECT, false)
	else:
		TarotRenderer.draw_ornate_panel(self, MENU_RECT, Color(0.08, 0.06, 0.045, 0.98), Color(0.025, 0.018, 0.012, 0.98), CardData.COL_GOLD_FX, true)
	_txt_center(Vector2(VIEW_W * 0.5, 264.0), "系 统 菜 单", 30, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 304.0), "设置会保存在本机，下次进入仍然有效", 15, CardData.COL_BRASS_LIGHT)
	var muted := sfx != null and sfx.is_muted()
	var haptic := sfx == null or sfx.is_haptics_enabled()
	TarotRenderer.draw_ornate_button(self, BTN_MENU_MUTE, font, "音效 · " + ("关" if muted else "开"), 16, "crimson" if muted else "gold", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_HAPTIC, font, "触觉 · " + ("开" if haptic else "关"), 16, "gold" if haptic else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_SPEED, font, "默认倍速 · " + ("2×" if battle_speed > 1.5 else "1×"), 16, "gold" if battle_speed > 1.5 else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_SAVE_HOME, font, "保存并返回钟楼大厅", 18, "gold", true)
	var restart_label := "再次点击确认重新开始本局" if confirm_new_game else "重新开始本局"
	TarotRenderer.draw_ornate_button(self, BTN_MENU_RESTART, font, restart_label, 17, "crimson" if confirm_new_game else "slate", true)
	TarotRenderer.draw_ornate_button(self, BTN_MENU_CLOSE, font, "继续对局", 19, "gold", true)

func _draw_relic_bar() -> void:
	var has_bg := _has_bg()
	if not has_bg:
		var bar_rect := Rect2(56, 32 + top_safe_lift, VIEW_W - 112, 92)
		draw_rect(bar_rect, Color(0.09, 0.08, 0.07, 0.84), true)
		TarotRenderer.draw_brass_frame(self, bar_rect, 2.2, CardData.COL_BRASS, true)
	var unlock_tags := ["", "3波", "5波", "8波", "法器"]
	for i in range(5):
		var rc := _relic_slot_center(i)
		var pulse := _relic_slot_pulse(i)
		var icon_scale := 1.0 + 0.35 * pulse
		if i < relics.size():
			var sym: String = CardData.RELICS[relics[i]]["symbol"]
			TarotRenderer.draw_relic_icon(self, rc, (36.5 if has_bg else 34.0) * icon_scale, sym, true, has_bg)
			if pulse > 0.01:
				draw_circle(rc, (43.0 if has_bg else 40.0) * icon_scale, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.14 * pulse))
				draw_arc(rc, (43.0 if has_bg else 40.0) * icon_scale, -PI * 0.5, PI * 1.5, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.82 * pulse), 2.2)
		else:
			TarotRenderer.draw_relic_icon(self, rc, 36.5 if has_bg else 34.0, "", false, has_bg)
			if i > 0 and i < unlock_tags.size():
				_txt_center(rc, unlock_tags[i], 14, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.58))
		if i == hover_relic_idx:
			draw_arc(rc, 40.5 if has_bg else 37.5, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.95), 2.6)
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
		var fade := remain * (0.72 + 0.28 * sin(global_time * 18.0))
		draw_line(p0, p1, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, fade * 0.88), 4.0)
		for seg in range(1, 6):
			var u0 := float(seg) / 6.0
			var u1 := float(seg + 1) / 6.0
			var a := start.lerp(control, u0).lerp(control.lerp(target, u0), u0)
			var b := start.lerp(control, u1).lerp(control.lerp(target, u1), u1)
			draw_line(a, b, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, fade * (1.0 - u0 * 0.45)), 2.0)

func _draw_status_strip() -> void:
	# Compact top rail with one clear reading order: health, wave, mana, actions.
	# Every element moves below the reported safe-area inset on iPhone.
	var top := top_safe_lift
	var hp_rect := Rect2(40.0, 132.0 + top, 180.0, 34.0)
	if float(hp) / float(MAX_HP) <= 0.35:
		var hp_pulse := 0.45 + 0.45 * sin(global_time * 7.5)
		draw_rect(hp_rect.grow(5.0), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.32 * hp_pulse), false, 3.0)
	TarotRenderer.draw_ornate_hp_bar(self, font, hp_rect, hp, MAX_HP)

	var wave_chip := Rect2(230.0, 132.0 + top, 106.0, 34.0)
	TarotRenderer.draw_ui_panel(self, wave_chip, CardData.COL_UI_SURFACE, CardData.COL_BRASS, 0.96, false)
	var w_c := wave_chip.get_center()
	var w_txt := "第 %d/%d 波" % [wave, MAX_WAVES]
	var w_col := CardData.COL_GOLD_BRIGHT if CardData.BOSS_WAVES.has(wave) else CardData.COL_IVORY_LIGHT
	_txt_fit(w_c, w_txt, wave_chip.size.x - 14.0, 15, w_col, 12)
	var dust_chip := Rect2(344.0, 132.0 + top, 74.0, 34.0)
	TarotRenderer.draw_ui_panel(self, dust_chip, CardData.COL_UI_SURFACE, CardData.COL_BRASS_DARK, 0.96, false)
	_txt_fit(dust_chip.get_center(), "✦ %d" % stardust, dust_chip.size.x - 10.0, 14, CardData.COL_UI_PRIMARY, 11)
	var mana_chip := Rect2(426.0, 132.0 + top, 56.0, 34.0)
	TarotRenderer.draw_ui_panel(self, mana_chip, CardData.COL_UI_SURFACE, CardData.COL_UI_CYAN, 0.96, false)
	_txt_fit(mana_chip.get_center(), "灵气 %d" % mana, mana_chip.size.x - 8.0, 14, CardData.COL_UI_CYAN, 11)

	var codex_rect := _top_safe_rect(BTN_CODEX)
	var reset_rect := _top_safe_rect(BTN_RESET)
	var mute_rect := _top_safe_rect(BTN_MUTE)
	TarotRenderer.draw_ornate_button(self, codex_rect, font, "配方", 15, "gold" if codex_open else "slate", true)
	TarotRenderer.draw_ornate_button(self, reset_rect, font, "菜单", 14, "slate", true)
	var is_muted := (sfx != null and sfx.is_muted())
	TarotRenderer.draw_ornate_button(self, mute_rect, font, "静" if is_muted else "音", 14, "crimson" if is_muted else "slate", true)

func _draw_info_banner() -> void:
	var bar := _top_safe_rect(INFO_BAR_RECT)

	# 1. Boss 在场时优先显示醒目妖王血条
	var boss := _find_active_boss()
	if not boss.is_empty():
		var bratio := clampf(float(boss["hp"]) / maxf(1.0, float(boss["max_hp"])), 0.0, 1.0)
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.18, 0.72, 0.68, 1.0), 1.0)
		var fw := (bar.size.x - 6.0) * bratio
		if fw > 1.0:
			draw_rect(Rect2(bar.position.x + 3, bar.position.y + 3, fw, (bar.size.y - 6) * 0.5), Color("C43030"), true)
			draw_rect(Rect2(bar.position.x + 3, bar.position.y + 3 + (bar.size.y - 6) * 0.5, fw, (bar.size.y - 6) * 0.5), Color("7E1717"), true)
		var b_label := "终局魔王·蚀日之主" if boss["kind"] == "boss_final" else "守关妖王"
		_txt_fit(bar.get_center(), "%s  %d / %d" % [b_label, int(ceilf(float(boss["hp"]))), int(boss["max_hp"])], bar.size.x - 24.0, 20, CardData.COL_GOLD_BRIGHT, 14)
		return

	# 2. 连锁中
	if chain_count >= 2:
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.22, 0.85, 0.70, 1.0), 1.0)
		var mult := 1.0 + float(chain_count - 1) * chain_bonus_mult
		var ctxt := "CHAIN ×%d  ·  %.1f倍伤害" % [chain_count, mult]
		var tw := font.get_string_size(ctxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		TarotRenderer.draw_icon_bolt(self, Vector2(bar.get_center().x - tw * 0.5 - 14.0, bar.get_center().y), 9.0, CardData.COL_GOLD_BRIGHT)
		_txt_fit(bar.get_center() + Vector2(8.0, 0.0), ctxt, bar.size.x - 36.0, 20, CardData.COL_GOLD_BRIGHT, 14)
		return

	# 3. 第 1 波新手引导直接整合在顶部信息栏（绝不遮挡棋盘或被箭头穿过！）
	var tut := _get_tutorial_guide_info()
	if not tut.is_empty():
		var tut_bar := Rect2(46.0, INFO_BAR_RECT.position.y + top_safe_lift, 500.0, INFO_BAR_RECT.size.y)
		TarotRenderer.draw_inscription_banner(self, tut_bar, Color(1.12, 1.04, 0.90, 1.0), 1.0)
		_txt_fit(tut_bar.get_center(), str(tut["tip"]), tut_bar.size.x - 18.0, 16, CardData.COL_GOLD_BRIGHT, 12)
		TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_TUT_SKIP), font, "跳过指引", 14, "slate", true)
		return

	# 4. Toast 提示
	if toast_timer > 0.0 and toast_text != "":
		var alpha := clampf(toast_timer / 0.45, 0.0, 1.0)
		TarotRenderer.draw_inscription_banner(self, bar, Color(1.06, 1.02, 0.96, 1.0), alpha)
		_txt_fit(bar.get_center(), toast_text, bar.size.x - 20.0, 18, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), 12)
		return

	if phase != Phase.PREP and phase != Phase.BATTLE:
		return

	# 5. 悬停详情 / 波次预告
	var hint := ""
	var hint_col := CardData.COL_IVORY_LIGHT
	if hover_relic_idx >= 0:
		if hover_relic_idx < relics.size():
			hint = _get_relic_hint(relics[hover_relic_idx])
			hint_col = CardData.COL_GOLD_BRIGHT
		else:
			hint = "空法器槽 · 击败第 3 / 5 / 8 波妖王解锁强力被动"
			hint_col = CardData.COL_BRASS_LIGHT
	elif hover_hand_idx >= 0 and hover_hand_idx < hand.size():
		hint = _get_card_hint(hand[hover_hand_idx])
		hint_col = CardData.COL_GOLD_BRIGHT
	elif selected_hand_idx >= 0 and selected_hand_idx < hand.size():
		hint = _get_card_hint(hand[selected_hand_idx])
		hint_col = CardData.COL_GOLD_BRIGHT
	elif hover_cell.x >= 0:
		var has_u := grid_units.has(hover_cell)
		var has_t := grid_traps.has(hover_cell)
		if has_u and has_t:
			hint = "上层【%s】 + 底层暗牌【%s】" % [_unit_display_name(grid_units[hover_cell]), str(_card_def(str(grid_traps[hover_cell]["id"])).get("name", ""))]
		elif has_u:
			var hu: Dictionary = grid_units[hover_cell]
			if _unit_star(hu) >= 2:
				var st_data := _unit_stats(hu)
				var tr_arr: Array = st_data.get("traits", [])
				hint = "%s（%d★）· %s | %s" % [_unit_display_name(hu), _unit_star(hu), _unit_sources_text(hu), " / ".join(PackedStringArray(tr_arr.slice(0, mini(2, tr_arr.size()))))]
			else:
				hint = _get_card_hint(hu["id"])
		elif has_t:
			hint = _get_card_hint(grid_traps[hover_cell]["id"])

	if hint == "" and phase == Phase.PREP and wave_preview_text != "":
		hint = wave_preview_text
		hint_col = CardData.COL_GOLD_BRIGHT if wave_preview_is_boss else CardData.COL_BRASS_LIGHT

	if hint != "":
		var is_boss_bar := (hint == wave_preview_text and wave_preview_is_boss)
		if is_boss_bar:
			TarotRenderer.draw_inscription_banner(self, bar, Color(1.18, 0.78, 0.72, 1.0), 0.98)
		else:
			TarotRenderer.draw_inscription_banner(self, bar, Color(0.96, 0.94, 0.92, 1.0), 0.96)
		_txt_fit(bar.get_center(), hint, bar.size.x - 22.0, 16, hint_col, 11)

func _get_relic_hint(rid: String) -> String:
	match rid:
		"eye": return "【全知之眼】每次翻牌回复 +1 灵气"
		"hourglass": return "【秘银沙漏】每波首张暗牌触发双倍"
		"serpent": return "【衔尾蛇】每次融合或献祭抽 2 张牌"
		"crown": return "【骸骨王冠】上位融合神兽伤害 +40%"
		"keys": return "【双匙印】连锁≥3 时降下全屏落雷"
		"bell": return "【黑金金钟】致命伤免死 1 次并清屏"
		"chalice": return "【圣血圣杯】每波结束回复 +400 道心"
		"compass": return "【星盘罗盘】每波额外 +2 灵气且多抽 1 张牌"
	var r: Dictionary = CardData.RELICS.get(rid, {})
	return "【%s】%s" % [r.get("name", rid), r.get("short", "")]

func _get_card_hint(cid: String) -> String:
	var cdef := _card_def(cid)
	var bid := CardData.base_card_id(cid)
	var p_lbl := CardData.get_poker_label(cid)
	var up_tag := "【鎏金+】" if CardData.is_upgraded_id(cid) else ""
	if int(cdef.get("type", -1)) == CardData.CardType.WEAPON:
		return "%s %s%s（圣器武装）· %s | 拖到守卫身上穿戴（融合可继承）" % [p_lbl, str(cdef["name"]), up_tag, str(cdef["short"])]
	match bid:
		"owl": return "%s 夜枭%s · 远程快射 | 叠【三眼鹿】融合→星界先知" % [p_lbl, up_tag]
		"wolf": return "%s 霜狼%s · 寒霜减速 | 叠【雷鹰】→风暴天鹰 / 【毒蝎】→多头蛇" % [p_lbl, up_tag]
		"eagle": return "%s 雷鹰%s · 连锁闪电 | 叠【霜狼】→风暴天鹰 / 【石像鬼】→炽天使" % [p_lbl, up_tag]
		"knight": return "%s 重甲骑%s · 阻挡反伤 | 双骑叠放融合→圣殿巨像" % [p_lbl, up_tag]
		"stag": return "%s 三眼鹿%s · 每波+2灵气 | 叠【夜枭】融合→星界先知" % [p_lbl, up_tag]
		"scorpion": return "%s 毒蝎%s · 剧毒蚀甲持续伤 | 叠【霜狼】融合→蚀毒多头蛇" % [p_lbl, up_tag]
		"gargoyle": return "%s 石像鬼%s · 高伤重击破甲 | 叠【雷鹰】融合→黑曜炽天使" % [p_lbl, up_tag]
		"storm_eagle": return "%s 风暴天鹰（2阶）· 冰霜减速 + 3段连锁闪电" % p_lbl
		"colossus": return "%s 圣殿巨像（2阶）· 阻挡4敌 + 广域震击" % p_lbl
		"prophet": return "%s 星界先知（2阶）· 每波+2灵气 + 翻牌射双箭" % p_lbl
		"plague_hydra": return "%s 蚀毒多头蛇（2阶）· 冰毒双蚀 + 亡语剧毒传染" % p_lbl
		"obsidian_seraph": return "%s 黑曜炽天使（2阶）· 破甲易伤 + 2段天雷连锁" % p_lbl
		"spike_trap": return "%s 尖刺阵%s（暗牌）· 踩踏定身2秒 + 易伤35%%" % [p_lbl, up_tag]
		"eclipse_mirror": return "%s 日蚀镜%s（暗牌）· 敌半血以下击退重伤" % [p_lbl, up_tag]
		"chain_fuse": return "%s 连环引信%s（暗牌）· 踩踏引爆四邻暗牌叠连锁" % [p_lbl, up_tag]
		"chalice_doom": return "%s 亡语圣杯%s（暗牌）· 敌死于此格时引爆周边并斩杀回灵" % [p_lbl, up_tag]
		"blood_altar": return "%s 血祭祭坛%s（暗牌）· 踩踏伤敌并回复道心" % [p_lbl, up_tag]
		"time_snare": return "%s 时停沙网%s（暗牌）· 大范围定身 + 易伤" % [p_lbl, up_tag]
		"mirror_curse": return "%s 镜咒反噬%s（暗牌）· 按敌当前血量反噬重伤" % [p_lbl, up_tag]
		"fusion_pact": return "%s 融合契约%s（术法）· 双击/拖出直接合体场上灵兽" % [p_lbl, up_tag]
		"draw_tome": return "%s 秘典抽牌%s（术法）· %s" % [p_lbl, up_tag, str(cdef.get("short", "立刻抽牌"))]
		"overload": return "%s 黑金超载%s（术法）· %s" % [p_lbl, up_tag, str(cdef.get("short", "连锁倍率提升"))]
		"soul_harvest": return "%s 灵魂收割%s（术法）· %s" % [p_lbl, up_tag, str(cdef.get("short", "全屏斩杀回灵"))]
		"trap_echo": return "%s 暗牌回响%s（术法）· %s" % [p_lbl, up_tag, str(cdef.get("short", "自动埋雷"))]
	return "%s %s · %s" % [p_lbl, cdef.get("name", cid), cdef.get("short", "")]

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

	# 底线濒危红光告警（有敌人进入最后 2 行时强烈脉动）
	var danger := false
	for e: Dictionary in enemies:
		if not bool(e["dead"]) and float(e["pos"].y) >= ROW_YS[ROWS - 2]:
			danger = true
			break
	if danger:
		var dp := 0.45 + 0.45 * sin(global_time * 9.0)
		draw_rect(Rect2(GRID_BOT_LEFT_X, ROW_YS[ROWS] - 12.0, GRID_BOT_RIGHT_X - GRID_BOT_LEFT_X, 16.0), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.55 * dp), true)
		draw_line(Vector2(GRID_BOT_LEFT_X, ROW_YS[ROWS]), Vector2(GRID_BOT_RIGHT_X, ROW_YS[ROWS]), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, dp), 4.0)
		# 左右下缘呼吸心跳红光，强化底线危急感且不遮挡操作
		draw_rect(Rect2(0.0, ROW_YS[ROWS - 2], 14.0, ROW_YS[ROWS] - ROW_YS[ROWS - 2] + 18.0), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.30 * dp), true)
		draw_rect(Rect2(VIEW_W - 14.0, ROW_YS[ROWS - 2], 14.0, ROW_YS[ROWS] - ROW_YS[ROWS - 2] + 18.0), Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, 0.30 * dp), true)

	var fuse_targets: Array[Dictionary] = []
	for r in range(ROWS):
		for c in range(COLS):
			var cell := Vector2i(c, r)
			var quad := _cell_quad(cell, 4.0)
			var tile_fill := Color(0.08, 0.075, 0.07, 0.10) if (r + c) % 2 == 0 else Color(0.12, 0.11, 0.10, 0.06)
			if not has_bg:
				tile_fill = CardData.COL_SLATE_MID if (r + c) % 2 == 0 else CardData.COL_SLATE_ALT
			draw_colored_polygon(quad, tile_fill)
			draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.24 if has_bg else 0.42), 1.25)

			# 悬停或选中守卫时，醒目脉动标出场上所有可融合（1阶）或可升华（2阶）的格
			if sel_type == CardData.CardType.UNIT and grid_units.has(cell):
				var u_exist: Dictionary = grid_units[cell]
				var ex_st := _unit_star(u_exist)
				if ex_st == 1:
					var fres := CardData.resolve_fusion(u_exist["id"], sel_cid)
					if not fres.is_empty():
						var is_m := bool(fres.get("is_mythic", false))
						var f_ac: Color = fres.get("accent", CardData.COL_GOLD_BRIGHT)
						fuse_targets.append({"cell": cell, "result": fres["visual_id"], "result_name": fres["name"], "is_mythic": is_m, "is_ascend": false, "accent": f_ac, "preview_star": int(fres.get("star", 2)), "preview_traits": fres.get("traits", [])})
						var pulse := 0.65 + 0.35 * sin(global_time * 6.5)
						draw_colored_polygon(quad, Color(f_ac.r, f_ac.g, f_ac.b, (0.26 if is_m else 0.16) * pulse))
						draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(f_ac.r, f_ac.g, f_ac.b, pulse), 3.8 if is_m else 2.8)
				elif ex_st == 2:
					fuse_targets.append({"cell": cell, "result": u_exist["id"], "result_name": _unit_display_name(u_exist), "is_mythic": false, "is_ascend": true, "accent": CardData.COL_GOLD_BRIGHT, "preview_star": 3, "preview_traits": _unit_stats(u_exist).get("traits", [])})
					var pulse := 0.65 + 0.35 * sin(global_time * 6.8)
					draw_colored_polygon(quad, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.22 * pulse))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, pulse), 3.6)

			# 选中/拖拽时的有效落格高亮。所有可落格保持低亮，悬停格再加一层高亮。
			if selected_hand_idx >= 0:
				var valid := false
				if sel_type == CardData.CardType.UNIT:
					valid = (not grid_units.has(cell)) or _unit_star(grid_units[cell]) <= 2
				elif sel_type == CardData.CardType.TRAP:
					valid = not grid_traps.has(cell)
				elif sel_type == CardData.CardType.SPELL:
					valid = true
				elif sel_type == CardData.CardType.WEAPON:
					valid = grid_units.has(cell) and (grid_units[cell].get("weapons", []) as Array).size() < CardData.MAX_EQUIP_WEAPONS
				if valid:
					var is_hover_drop := hover_cell == cell or (is_dragging and _pos_to_cell(drag_pos) == cell)
					var drop_a := 0.28 if is_hover_drop else 0.085
					var drop_col := CardData.COL_POISON if sel_type == CardData.CardType.WEAPON else CardData.COL_GOLD_FX
					draw_colored_polygon(quad, Color(drop_col.r, drop_col.g, drop_col.b, drop_a))
					draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.95 if is_hover_drop else 0.36), 3.2 if is_hover_drop else 1.25)

	# 守卫射程虚线圆环
	if hover_cell.x >= 0:
		if selected_hand_idx >= 0 and sel_type == CardData.CardType.UNIT:
			var valid_unit_cell := (not grid_units.has(hover_cell)) or _unit_star(grid_units[hover_cell]) <= 2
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
		elif selected_hand_idx >= 0 and sel_type == CardData.CardType.TRAP and not grid_traps.has(hover_cell):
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
	for r in range(ROWS):
		var row_ratio := float(r) / float(maxi(1, ROWS - 1))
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
						p_scale = 1.0 + sin(pu * PI) * 0.14 * (1.0 - pu)
					var pulse_t := 0.35 + sin(global_time * 4.2 + float(r + c)) * 0.25 + (0.45 if pt > 0.0 else 0.0)
					var cell_q := _cell_quad(cell, 4.0)
					TarotRenderer.draw_perspective_trap_tile(self, cell_q, pulse_t, str(tdata.get("trigger", "step")), phase == Phase.BATTLE, global_time, p_scale)

			if grid_units.has(cell):
				var u: Dictionary = grid_units[cell]
				var s_del := float(u.get("spawn_delay", 0.0))
				var showing_prev := (s_del > 0.0 and u.has("prev_id"))
				var draw_uid: String = str(u.get("prev_id", "")) if showing_prev else (str(u["id"]) + ("+" if bool(u.get("upgraded", false)) else ""))
				if draw_uid != "":
					var u_star := 1 if showing_prev else _unit_star(u)
					var u_stats: Dictionary = _card_def(draw_uid) if showing_prev else _unit_stats(u)
					var ac: Color = u_stats.get("accent", u_stats.get("color", CardData.COL_GOLD_FX))
					var rec: Vector2 = u.get("recoil", Vector2.ZERO)
					var st := float(u.get("spawn_t", 0.0))
					var smax := maxf(0.01, float(u.get("spawn_max", 0.30)))
					var uname := str(_card_def(draw_uid).get("name", draw_uid)) if showing_prev else _unit_display_name(u)
					var mp_max := 2 if u_star >= 3 else (3 if u_star >= 2 else 4)
					var mp_cur := clampi(int(u.get("mp", 0)), 0, mp_max)
					var eq_weapons: Array = [] if showing_prev else u.get("weapons", [])
					if s_del <= 0.0 and st > 0.0:
						var su := clampf(1.0 - st / smax, 0.0, 1.0)
						var drop_y := -32.0 * pow(maxf(0.0, 1.0 - su * 2.4), 2.0)
						var sq_wave := sin(clampf((su - 0.18) / 0.82, 0.0, 1.0) * PI * 1.4) * exp(-su * 3.0)
						var sx := 1.0 + sq_wave * 0.18
						var sy := 1.0 - sq_wave * 0.14
						draw_set_transform(_frame_shake + cc + Vector2(0.0, drop_y), 0.0, Vector2(sx, sy))
						TarotRenderer.draw_board_medallion_guardian(self, font, Vector2.ZERO, row_ratio, draw_uid, u_star, float(u.get("kick", 0.0)), float(u.get("flash", 0.0)), global_time, rec, ac, mp_cur, mp_max, eq_weapons, uname)
						draw_set_transform(_frame_shake, 0.0, Vector2.ONE)
					else:
						TarotRenderer.draw_board_medallion_guardian(self, font, cc, row_ratio, draw_uid, u_star, float(u.get("kick", 0.0)), float(u.get("flash", 0.0)), global_time, rec, ac, mp_cur, mp_max, eq_weapons, uname)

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
			var ty := clampf((float(e["pos"].y) - ROW_YS[0]) / (ROW_YS[ROWS] - ROW_YS[0]), 0.0, 1.0)
			var sc := lerpf(0.90, 1.15, ty) * float(e.get("scale_extra", 1.0))
			TarotRenderer.draw_enemy(
				self, e["pos"], e["kind"],
				float(e["hp"]) / float(e["max_hp"]),
				float(e["flash"]), float(e["wobble"]),
				float(e["freeze"]) > 0.0, sc,
				float(e["root"]) > 0.0, float(e["vuln"]) > 1.05,
				float(e.get("poison_t", 0.0)) > 0.0
			)
			var enemy_badges: Array = []
			if e["kind"] == "golem" or e["kind"] == "boss" or e["kind"] == "boss_final":
				enemy_badges.append("甲")
			if float(e["freeze"]) > 0.0:
				enemy_badges.append("冰")
			if float(e["root"]) > 0.0:
				enemy_badges.append("定")
			if float(e.get("poison_t", 0.0)) > 0.0:
				enemy_badges.append("毒")
			if float(e["vuln"]) > 1.05:
				enemy_badges.append("伤")
			var badge_y := float(e["pos"].y) + (84.0 if (e["kind"] == "boss" or e["kind"] == "boss_final") else 50.0)
			TarotRenderer.draw_enemy_status_badges(self, font, e["pos"], enemy_badges, badge_y)

	# 醒目的融合/升华雕花铭牌（任意双守卫皆可融合！）
	for ft: Dictionary in fuse_targets:
		var fc: Vector2i = ft["cell"]
		var res_name: String = str(ft["result_name"])
		var is_m := bool(ft.get("is_mythic", false))
		var is_asc := bool(ft.get("is_ascend", false))
		var f_ac: Color = ft.get("accent", CardData.COL_GOLD_BRIGHT)
		var frect := _cell_rect(fc)
		var pill := Rect2(frect.get_center().x - 96.0, frect.position.y + 4.0, 192.0, 30.0)
		var top_c := Color("4C1B17") if is_asc else (Color("4A3414") if is_m else Color("2E2417"))
		var bot_c := Color("220B09") if is_asc else (Color("261A0A") if is_m else Color("18120B"))
		TarotRenderer.draw_ornate_panel(self, pill, top_c, bot_c, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else f_ac, false)
		TarotRenderer.draw_icon_star(self, Vector2(pill.position.x + 14.0, pill.get_center().y), 5.8, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else f_ac)
		var preview_star := int(ft.get("preview_star", 3 if is_asc else 2))
		var preview_traits: Array = ft.get("preview_traits", [])
		var trait_text := str(preview_traits[0]) if preview_traits.size() > 0 else "核心特性已继承"
		var p_label := "%s · %d★ · %s" % [res_name, preview_star, trait_text]
		TarotRenderer.draw_text_fit(self, font, pill.get_center() + Vector2(6.0, 0.0), p_label, pill.size.x - 30.0, 13, CardData.COL_GOLD_BRIGHT if (is_m or is_asc) else CardData.COL_IVORY_LIGHT, 10, 0.5)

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
	var can_draw := (mana >= DRAW_COST and hand.size() < MAX_HAND)
	TarotRenderer.draw_ornate_button(self, BTN_DRAW, font, "抽牌 (%d灵气)·余%d" % [DRAW_COST, draw_pile.size()], 16, "gold" if can_draw else "slate", can_draw, draw_btn_pulse * 0.95, "cards")
	if draw_btn_pulse > 0.02:
		var exp_r := 26.0 + (1.0 - draw_btn_pulse) * 26.0
		draw_arc(BTN_DRAW.get_center(), exp_r, 0.0, TAU, 32, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, draw_btn_pulse * 0.55), 2.0)

	# 主按钮：备战时呼吸发光 + 矢量双剑图标
	if phase == Phase.PREP:
		var pulse := 0.55 + 0.45 * sin(global_time * 4.5)
		var should_glow := (grid_units.size() > 0 or mana < 2)
		TarotRenderer.draw_ornate_button(self, BTN_WAVE, font, "开启第 %d 波" % wave, 21, "crimson", true, pulse if should_glow else 0.0, "swords")
	else:
		var left_enemies := spawn_queue.size() + enemies.size()
		TarotRenderer.draw_ornate_button(self, BTN_WAVE, font, "战斗中 · 剩余 %d 敌" % left_enemies, 18, "slate", false)

	var fast := battle_speed > 1.5
	TarotRenderer.draw_ornate_button(self, BTN_SPEED, font, "2×快" if fast else "1×速", 16, "gold" if fast else "slate", true, 0.0, "bolt")

func _draw_button(rect: Rect2, label: String, enabled: bool, accent: Color, font_size: int = 17) -> void:
	var style := "gold" if accent == CardData.COL_GOLD_BRIGHT or accent == CardData.COL_GOLD_FX else "slate"
	TarotRenderer.draw_ornate_button(self, rect, font, label, font_size, style, enabled)

func _draw_hand() -> void:
	var order: Array[int] = []
	for i in range(hand.size()):
		order.append(i)
	var active_top := selected_hand_idx if selected_hand_idx >= 0 else (hover_hand_idx if (hover_hand_idx >= 0 and not is_dragging and not is_swiping_hand) else -1)
	order.sort_custom(func(a: int, b: int) -> bool:
		if a == active_top and b != active_top:
			return false
		if b == active_top and a != active_top:
			return true
		return a < b)
	# Warm table light under the card rail. It keeps the hand separated from the
	# board without adding a heavy opaque panel over the lower safe area.
	draw_circle(Vector2(VIEW_W * 0.5, 1108.0), 192.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.045))
	draw_arc(Vector2(VIEW_W * 0.5, 1108.0), 192.0, PI * 0.08, PI * 0.92, 48, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.20), 2.0)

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
		var has_mythic_hand := (not can_fuse_board) and _has_hand_mythic_pair(i)
		var affordable := (mana >= int(_card_def(cid).get("cost", 0)))
		var pos: Vector2 = a.get("pos", _hand_slot_target_center(i, hand.size()))
		var rot := float(a.get("rot", _hand_slot_fan_rot(i, hand.size())))
		var sc := float(a.get("scale", 1.0))
		var fold_sx := float(a.get("fold_sx", _hand_slot_fold_sx(i)))
		var flip_t := float(a.get("flip_t", 1.0))
		var sheen_t := float(a.get("sheen_t", 0.0))
		_draw_card_transformed(cid, pos, rot, sc, flip_t, sheen_t, is_sel, card_alpha, false, can_fuse_board, can_fuse_hand, affordable, has_mythic_hand, CardData.COL_GOLD_BRIGHT, fold_sx, _hand_depth_dim(i))

	# Page dots make the current focus obvious even when the side cards are
	# partially folded behind the center card.
	if not hand.is_empty():
		# 决策条下移至 y=1232 紧贴底边，页面圆点 y=1266，让焦点卡底部关键词胶囊 100% 完整露出
		var dots_y := 1265.0 - bottom_safe_lift
		var dots_w := float(hand.size() - 1) * 16.0
		for di in range(hand.size()):
			var dp := Vector2(VIEW_W * 0.5 - dots_w * 0.5 + float(di) * 16.0, dots_y)
			var active := di == hand_focus_idx
			if active:
				TarotRenderer.draw_diamond(self, dp, 5.2, CardData.COL_GOLD_BRIGHT)
			else:
				draw_circle(dp, 2.8, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.62))
		var focus_cid := hand[hand_focus_idx]
		var fdef := _card_def(focus_cid)
		var summary := "%s · %s" % [CardData.get_poker_label(focus_cid), str(fdef.get("short", ""))]
		if int(fdef.get("type", -1)) == CardData.CardType.WEAPON:
			summary = "%s 拖至己方守卫穿戴 · %s" % [CardData.get_poker_label(focus_cid), str(fdef.get("short", ""))]
		var board_targets := _get_board_fusion_targets(focus_cid)
		if not board_targets.is_empty():
			summary = "%s · 可与场上【%s】融合" % [CardData.get_poker_label(focus_cid), str(board_targets[0].get("result_name", "目标"))]
		# Keep the decision summary below the card body so it never trims the
		# keyword capsules on the focused card.
		var summary_r := Rect2(VIEW_W * 0.5 - 204.0, 1230.0 - bottom_safe_lift, 408.0, 28.0)
		TarotRenderer.draw_sleek_pill(self, summary_r, Color(0.095, 0.075, 0.058, 0.96), CardData.COL_BRASS, 0.98)
		TarotRenderer.draw_text_fit(self, font, summary_r.get_center(), summary, summary_r.size.x - 18.0, 13, CardData.COL_UI_TEXT, 10, 0.5)

func _draw_card_transformed(cid: String, center: Vector2, rot: float, scale_val: float, flip_t: float, sheen_t: float, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool, can_fuse_hand: bool, affordable: bool, is_mythic_pair: bool = false, flash_col: Color = CardData.COL_GOLD_BRIGHT, _fold_sx: float = 1.0, depth_dim: float = 0.0) -> void:
	var cw := 130.0 if compact else HAND_CARD_W
	var ch := 194.0 if compact else HAND_CARD_H
	var half := Vector2(cw * 0.5, ch * 0.5)
	var flip_sin := sin(clampf(flip_t, 0.0, 1.0) * PI)
	var lift_y := -flip_sin * 22.0 if (flip_t > 0.01 and flip_t < 0.99) else 0.0
	var flip_sx := absf(cos(flip_t * PI))
	var mpos := get_local_mouse_position()
	var card_world_r := Rect2(center - half * scale_val, Vector2(cw, ch) * scale_val)
	var ptr_hovered := (not is_dragging) and (flip_t > 0.95) and card_world_r.has_point(mpos)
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
		TarotRenderer.draw_card_back(self, local_rect, 0.60 + flip_sin * 0.35)
	else:
		_draw_card_visual(cid, local_rect, is_sel or ptr_hovered, alpha, compact, can_fuse_board, can_fuse_hand, affordable, is_mythic_pair)
		TarotRenderer.draw_card_holo_foil(self, local_rect, cursor_tilt, global_time + float(abs(cid.hash()) % 11) * 0.37, CardData.is_upgraded_id(cid), ptr_hovered or is_sel, alpha)
		if is_sel and not compact:
			TarotRenderer.draw_focus_card_frame(self, local_rect, 0.5 + 0.5 * sin(global_time * 4.2), alpha)
		if not compact and grimoire_fx != null and (is_sel or depth_dim < 0.05):
			grimoire_fx.draw_ambient_card_glint(self, local_rect, global_time + float(abs(cid.hash()) % 7) * 0.35, alpha)
		if sheen_t > 0.02:
			var sp := 1.0 - sheen_t
			var cx0 := lerpf(-half.x - 10.0, half.x + 10.0, sp)
			var w_band := 34.0
			var tilt := 24.0
			var x_tl := clampf(cx0, -half.x, half.x)
			var x_tr := clampf(cx0 + w_band, -half.x, half.x)
			var x_br := clampf(cx0 + w_band - tilt, -half.x, half.x)
			var x_bl := clampf(cx0 - tilt, -half.x, half.x)
			if x_tr > x_tl or x_br > x_bl:
				var sheen_poly := PackedVector2Array([
					Vector2(x_tl, -half.y),
					Vector2(x_tr, -half.y),
					Vector2(x_br, half.y),
					Vector2(x_bl, half.y),
				])
				draw_colored_polygon(sheen_poly, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.44 * sheen_t * alpha))
			draw_rect(local_rect, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.72 * sheen_t * alpha), false, 3.0)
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
			badges.append("原典 · %s" % mythic_found)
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
		badges.append("法器协同")
	return badges

func _draw_card_radar_badges(rect: Rect2, cid: String, alpha: float) -> void:
	var badges := _get_card_radar_badges(cid)
	if badges.is_empty():
		return
	var y := rect.position.y + 31.0
	var badge_i := 0
	for label in badges.slice(0, 2):
		var badge_col := CardData.COL_GOLD_BRIGHT if badge_i == 0 else CardData.COL_UI_CYAN
		var width := clampf(font.get_string_size(str(label), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 18.0, 72.0, rect.size.x - 48.0)
		var badge := Rect2(rect.end.x - width - 7.0, y, width, 17.0)
		draw_rect(badge, Color(0.095, 0.075, 0.058, 0.94 * alpha), true)
		draw_rect(badge, Color(badge_col.r, badge_col.g, badge_col.b, 0.86 * alpha), false, 1.0)
		TarotRenderer.draw_text_fit(self, font, badge.get_center(), str(label), badge.size.x - 6.0, 10, Color(badge_col.r, badge_col.g, badge_col.b, alpha), 9, 0.4)
		y += 19.0
		badge_i += 1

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
			var tail := from_p.lerp(mid_p, maxf(0.0, e - 0.24)).lerp(mid_p.lerp(to_p, maxf(0.0, e - 0.24)), maxf(0.0, e - 0.24))
			var trail_col := CardData.COL_GOLD_BRIGHT if mode == "fusion" else CardData.COL_IVORY_LIGHT
			draw_line(tail, cur, Color(trail_col.r, trail_col.g, trail_col.b, 0.36 * (1.0 - u * 0.4)), 18.0 if mode == "fusion" else 12.0)
			draw_line(tail, cur, Color(trail_col.r, trail_col.g, trail_col.b, 0.78 * (1.0 - u * 0.4)), 6.0 if mode == "fusion" else 4.0)
			var sc := lerpf(0.92, 0.36, e)
			var rot := lerpf(0.0, 0.52 if mode == "fusion" else 0.28, e)
			var alpha := 1.0 - clampf((u - 0.72) / 0.28, 0.0, 1.0)
			_draw_card_transformed(cid, cur, rot, sc, 1.0, 0.85 if mode == "fusion" else 0.35, true, alpha, true, mode == "fusion", false, true)
		elif mode == "trap":
			var e := 1.0 - pow(1.0 - u, 2.2)
			var mid_p := (from_p + to_p) * 0.5 + Vector2(0.0, -56.0)
			var cur := from_p.lerp(mid_p, e).lerp(mid_p.lerp(to_p, e), e)
			var sc := lerpf(0.90, 0.62, e)
			# 正面 -> 卡背 3D 横压扣牌翻转（flip_t 从 1.0 翻向 0.0）
			var flip_back := 1.0 - clampf((u - 0.16) / 0.52, 0.0, 1.0)
			var alpha := 1.0 - clampf((u - 0.82) / 0.18, 0.0, 1.0)
			_draw_card_transformed(cid, cur, lerpf(0.0, 0.14, sin(u * PI)), sc, flip_back, 0.0, false, alpha, true, false, false, true)
		elif mode == "spell":
			var enter := clampf(u / 0.34, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - enter, 3.0)
			var cur := from_p.lerp(to_p, e) + Vector2(0.0, -maxf(0.0, u - 0.55) * 40.0)
			var sc := lerpf(0.86, 1.18, e) * (1.0 + maxf(0.0, u - 0.55) * 0.32)
			var fade := 1.0 - clampf((u - 0.58) / 0.42, 0.0, 1.0)
			draw_arc(cur, 58.0 + u * 88.0, 0.0, TAU, 36, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.65 * fade), 2.8)
			draw_arc(cur, 34.0 + u * 62.0, 0.0, TAU, 28, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.45 * fade), 1.8)
			_draw_card_transformed(cid, cur, 0.0, sc, 1.0, fade * 0.75, true, fade, false, false, false, true)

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
	if (phase != Phase.PREP and phase != Phase.BATTLE) or codex_open or inspect_card_id != "":
		return
	var idx := drag_hand_idx if is_dragging else (selected_hand_idx if selected_hand_idx >= 0 else hover_hand_idx)
	if idx < 0 or idx >= hand.size():
		return
	var cid := hand[idx]
	var targets := _get_board_fusion_targets(cid)
	if targets.is_empty():
		return
	var pulse := 0.55 + 0.45 * sin(global_time * 4.0)
	var source := drag_pos if is_dragging else _hand_card_rect(idx).get_center()
	if source.y < 900.0:
		source = Vector2(VIEW_W * 0.5, HAND_BASE_Y + 12.0 - bottom_safe_lift)
	for t: Dictionary in targets:
		var tc := _cell_center(t["cell"])
		var ac: Color = t.get("accent", CardData.COL_GOLD_FX)
		var near_slot := drag_pos.distance_to(tc) <= 52.0 if is_dragging else (hover_cell == Vector2i(t["cell"]))
		# A fusion contract only becomes active in the 52px magnetic radius.
		# Other board cells keep their placement affordance without a misleading
		# fusion line.
		if is_dragging and not near_slot:
			continue
		var is_hi: bool = near_slot
		var rim_col := ac.lerp(CardData.COL_GOLD_BRIGHT, 0.55)
		var outer_r := 62.0 if is_hi else 57.0
		# 轻拱形分段牵引线。悬停目标会提高亮度与粗细，直接传达当前融合落点。
		var control := source.lerp(tc, 0.5) + Vector2(0.0, -52.0)
		var tether_segments := 10
		for seg in range(tether_segments):
			var u0 := float(seg) / float(tether_segments)
			var u1 := float(seg + 1) / float(tether_segments)
			var p0 := source.lerp(control, u0).lerp(control.lerp(tc, u0), u0)
			var p1 := source.lerp(control, u1).lerp(control.lerp(tc, u1), u1)
			var fade := sin((u0 + 0.05) * PI)
			var tether_col := Color(rim_col.r, rim_col.g, rim_col.b, (0.74 if is_hi else 0.34) * fade * (0.78 + 0.22 * pulse))
			draw_line(p0, p1, tether_col, 3.0 if is_hi else 1.35)
		if is_hi:
			# A moving highlight gives the contract line a live current while the
			# wider glow remains readable on a small mobile display.
			var flow_u := fmod(global_time * 0.9, 1.0)
			var flow_p := source.lerp(control, flow_u).lerp(control.lerp(tc, flow_u), flow_u)
			draw_circle(flow_p, 8.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.18))
			draw_circle(flow_p, 3.2, Color(1.0, 0.93, 0.68, 0.92))
		if is_hi:
			TarotRenderer.draw_diamond(self, source, 5.0 + pulse * 1.5, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88))
		# 外层柔光晕
		draw_arc(tc, outer_r, 0.0, TAU, 36, Color(ac.r, ac.g, ac.b, (0.30 if is_hi else 0.16) * (0.72 + 0.28 * pulse)), 5.0)
		# 外圈缓慢顺时针旋转的 12 段虚线星盘环
		var rot_out := global_time * 0.55
		var segs := 12
		var seg_span := (TAU / float(segs)) * 0.56
		for s in range(segs):
			var a0 := rot_out + float(s) * (TAU / float(segs))
			draw_arc(tc, outer_r, a0, a0 + seg_span, 5, Color(rim_col.r, rim_col.g, rim_col.b, (0.90 if is_hi else 0.64) * (0.78 + 0.22 * pulse)), 2.5 if is_hi else 1.8)
		# 内圈逆向微转纤细虚线环
		var rot_in := -global_time * 0.36
		var in_segs := 8
		var in_span := (TAU / float(in_segs)) * 0.48
		for s in range(in_segs):
			var a0 := rot_in + float(s) * (TAU / float(in_segs))
			draw_arc(tc, outer_r - 11.0, a0, a0 + in_span, 4, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, (0.58 if is_hi else 0.36) * (0.7 + 0.3 * pulse)), 1.2)
		# 4 枚环绕微星
		var star_r := outer_r + (3.0 if is_hi else 1.5)
		for m in range(4):
			var ang := rot_out * 1.25 + float(m) * (TAU * 0.25)
			var mp := tc + Vector2(cos(ang), sin(ang)) * star_r
			TarotRenderer.draw_diamond(self, mp, (4.0 if is_hi else 3.1) * (0.85 + 0.15 * pulse), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.92 if is_hi else 0.72))
		if is_hi:
			_draw_fusion_preview_capsule(tc, cid, t, ac)

func _fusion_true_name(card_id: String) -> String:
	var bid := CardData.base_card_id(card_id)
	if CharacterCodex.DOSSIERS.has(bid):
		return str(CharacterCodex.DOSSIERS[bid].get("true_name", card_id))
	if CardData.has_card(card_id):
		return str(_card_def(card_id).get("name", card_id))
	return card_id

func _draw_fusion_preview_capsule(target_center: Vector2, card_id: String, target: Dictionary, accent: Color) -> void:
	var partner_id := str(target.get("partner", ""))
	var result_id := str(target.get("result", ""))
	var is_myth := bool(target.get("is_mythic", false))
	var is_asc := bool(target.get("is_ascend", false))
	var result_name := str(target.get("result_name", _fusion_true_name(result_id)))
	if is_myth and CharacterCodex.DOSSIERS.has(result_id):
		result_name = "%s·%s" % [_fusion_true_name(result_id), str(CardData.CARDS.get(result_id, {}).get("name", result_name))]
	var traits: Array = []
	if is_asc:
		traits = ["★★★ 冠位升华"]
	elif is_myth and result_id != "" and CardData.CARDS.has(result_id):
		traits = CharacterCodex.get_keywords(result_id)
	else:
		var preview_f := CardData.resolve_fusion(partner_id, card_id)
		var f_traits: Array = preview_f.get("traits", [])
		if not f_traits.is_empty():
			traits = [str(f_traits[0])]
	if traits.is_empty():
		traits = ["万象融合"]
	var kw := " · ".join(PackedStringArray(traits.slice(0, mini(2, traits.size()))))
	var line_a := "%s × %s → %s" % [_fusion_true_name(partner_id), _fusion_true_name(card_id), result_name]
	var line_b := "关键词  %s" % kw
	var cap_w := minf(560.0, maxf(286.0, 54.0 + font.get_string_size(line_a, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x))
	var cap := Rect2(clampf(target_center.x - cap_w * 0.5, 12.0, VIEW_W - cap_w - 12.0), maxf(264.0, target_center.y - 112.0), cap_w, 54.0)
	TarotRenderer.draw_ui_panel(self, cap, Color(0.095, 0.075, 0.058, 0.97), Color(accent.r, accent.g, accent.b, 0.96), 0.98, true)
	TarotRenderer.draw_text_fit(self, font, Vector2(cap.get_center().x, cap.position.y + 18.0), line_a, cap.size.x - 20.0, 14, CardData.COL_UI_PRIMARY, 11, 0.6)
	TarotRenderer.draw_text_fit(self, font, Vector2(cap.get_center().x, cap.position.y + 39.0), line_b, cap.size.x - 20.0, 12, CardData.COL_UI_CYAN, 10, 0.4)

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
	if phase != Phase.PREP or wave != 1 or tutorial_step >= 3 or codex_open:
		return {}
	if tutorial_step == 0:
		var w_idx := hand.find("wolf")
		if w_idx < 0:
			tutorial_step = 3
			return {}
		var hr := _hand_anim_rect(w_idx)
		return {
			"tip": "指引 1/3：拖动【霜狼】放到中央石板（上层放守卫）",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(Vector2i(2, 3)),
			"rect": hr,
			"hand_idx": w_idx,
		}
	elif tutorial_step == 1:
		var e_idx := hand.find("eagle")
		if e_idx < 0 or not grid_units.has(tutorial_first_cell):
			tutorial_step = 2
			return {}
		var hr := _hand_anim_rect(e_idx)
		return {
			"tip": "指引 2/3：把【雷鹰】叠到霜狼身上 → 融合【风暴天鹰】！",
			"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
			"to": _cell_center(tutorial_first_cell),
			"rect": hr,
			"hand_idx": e_idx,
		}
	elif tutorial_step == 2:
		var t_idx := hand.find("spike_trap")
		if t_idx >= 0 and grid_traps.is_empty():
			var hr := _hand_anim_rect(t_idx)
			return {
				"tip": "指引 3/3：把【尖刺阵】埋到棋盘下层，再点【开启第 1 波】",
				"from": Vector2(hr.get_center().x, hr.position.y - 6.0),
				"to": _cell_center(Vector2i(2, 2)),
				"rect": hr,
				"hand_idx": t_idx,
			}
		return {
			"tip": "阵型已就绪！点击下方【开启第 1 波】迎战妖潮",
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

	# 2. 目标石板原位召唤星阵（旋转虚线金环 + 向内收缩召唤波纹 + 4 向微星）
	var rot_t := global_time * 0.45
	var segs := 10
	var seg_span := (TAU / float(segs)) * 0.50
	for s in range(segs):
		var ang := rot_t + float(s) * (TAU / float(segs))
		draw_arc(arrow_to, 52.0, ang, ang + seg_span, 4, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.58 * a_base), 1.6)
	var ring_k := fmod(global_time / 1.8, 1.0)
	var ring_r := lerpf(66.0, 20.0, ring_k)
	var ring_a := sin(ring_k * PI) * 0.48 * guide_fade
	draw_arc(arrow_to, ring_r, 0.0, TAU, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ring_a), 1.5)
	for m in range(4):
		var ma := -rot_t * 0.6 + float(m) * PI * 0.5
		TarotRenderer.draw_diamond(self, arrow_to + Vector2(cos(ma), sin(ma)) * 52.0, 2.8 + 0.8 * sin(global_time * 3.6 + float(m)), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.78 * a_base))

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
		draw_rect(zone, Color(0.035, 0.022, 0.018, 0.42), true)
		draw_line(Vector2(30.0, zone.position.y + 2.0), Vector2(VIEW_W - 30.0, zone.position.y + 2.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.66), 1.6)
		TarotRenderer.draw_sleek_pill(self, Rect2(VIEW_W * 0.5 - 108.0, zone.position.y + 34.0, 216.0, 38.0), Color(0.12, 0.055, 0.04, 0.86), CardData.COL_GOLD_BRIGHT, 0.96)
		_txt_center(Vector2(VIEW_W * 0.5, zone.position.y + 53.0), "松手取消 · 回到原槽位", 17, CardData.COL_GOLD_BRIGHT)
	if grimoire_fx != null:
		grimoire_fx.draw_drag_trail(self)

	var aim_cell := _pos_to_cell(drag_pos)
	if aim_cell.x < 0:
		aim_cell = hover_cell
	var use_aim_arc := (not drag_cancel_active) and (
		drag_ctype == CardData.CardType.WEAPON
		or drag_ctype == CardData.CardType.SPELL
		or (drag_ctype == CardData.CardType.UNIT and aim_cell.x >= 0 and grid_units.has(aim_cell))
	)
	if aim_cell.x >= 0 and not drag_cancel_active:
		var hc := _cell_center(aim_cell)
		if grimoire_fx != null:
			grimoire_fx.draw_card_drop_circle(self, hc, drag_ctype, global_time)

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
				var ust := _unit_star(tu)
				if ust <= 2:
					locked = true
					var ex_id := str(tu["id"]) + ("+" if bool(tu.get("upgraded", false)) else "")
					var fr := CardData.resolve_fusion(ex_id, cid) if ust == 1 else {}
					preview_tip = ("✦ 融合 → %s" % str(fr.get("name", "二阶神兽"))) if not fr.is_empty() else "★★★ 冠位升华！"
		elif drag_ctype == CardData.CardType.SPELL and aim_cell.x >= 0:
			locked = true
			preview_tip = "✦ 施放 · %s" % str(cdef["name"])
		_draw_card_transformed(cid, anchor_p, 0.0, 0.68, 1.0, 0.45, true, 0.96, false, locked, false, true)
		TarotRenderer.draw_targeting_arc(self, anchor_p + Vector2(0.0, -88.0), aim_to, arc_col, global_time, locked)
		if preview_tip != "":
			var pw := clampf(font.get_string_size(preview_tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 34.0, 150.0, 310.0)
			var pr := Rect2(clampf(aim_to.x - pw * 0.5, 16.0, VIEW_W - pw - 16.0), maxf(268.0, aim_to.y - 76.0), pw, 30.0)
			TarotRenderer.draw_sleek_pill(self, pr, Color(0.14, 0.09, 0.035, 0.95), CardData.COL_GOLD_BRIGHT if locked else CardData.COL_WAX_LIGHT, 1.0)
			_txt_center(pr.get_center(), preview_tip, 14, CardData.COL_GOLD_BRIGHT if locked else CardData.COL_IVORY_LIGHT)
	else:
		var drag_alpha := 0.42 if drag_cancel_active else 0.94
		var drag_tilt := clampf(-drag_velocity.x * 0.0018, -HAND_MAX_DRAG_TILT, HAND_MAX_DRAG_TILT)
		var drag_sc := 0.62 if (hover_cell.x >= 0 and not drag_cancel_active) else 0.78
		_draw_card_transformed(cid, drag_pos, drag_tilt, drag_sc, 1.0, 0.0, true, drag_alpha, true, false, false, true)

func _draw_unit_inspector() -> void:
	if (phase != Phase.PREP and phase != Phase.BATTLE) or codex_open or is_dragging:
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

func _draw_card_visual(cid: String, rect: Rect2, is_sel: bool, alpha: float, compact: bool, can_fuse_board: bool = false, can_fuse_hand: bool = false, affordable: bool = true, is_mythic_pair: bool = false) -> void:
	var data: Dictionary = _card_def(cid)
	var bid := CardData.base_card_id(cid)
	var is_upgraded := CardData.is_upgraded_id(cid)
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
			var pulse := 0.58 + 0.42 * sin(global_time * 5.6)
			var gcol := CardData.COL_GOLD_BRIGHT if (can_fuse_board or is_sel) else CardData.COL_GOLD_FX
			var halo_a := (0.34 if (can_fuse_board or is_sel) else 0.19) * pulse * alpha
			draw_circle(rect.get_center(), rect.size.x * 0.62, Color(gcol.r, gcol.g, gcol.b, halo_a * 0.55))
			draw_circle(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.36), rect.size.x * 0.48, Color(gcol.r, gcol.g, gcol.b, halo_a * 0.68))

		var sh_rect := frame_rect
		sh_rect.position += Vector2(0.0, 5.5 * sc)
		draw_texture_rect(frame_tex, sh_rect, false, Color(0.0, 0.0, 0.0, 0.56 * alpha))
		var tint_mul := dim * (1.06 if is_sel else 1.0)
		if is_unit:
			var warm_tint := Color(minf(tint_mul * 0.94, 1.02), minf(tint_mul * 0.90, 0.98), minf(tint_mul * 0.84, 0.93), alpha)
			draw_texture_rect(frame_tex, frame_rect, false, warm_tint)
			var u_rim := CardData.COL_GOLD_BRIGHT if (u_tier >= 2 or is_sel or can_fuse_board or is_upgraded) else CardData.COL_BRASS_LIGHT
			draw_rect(frame_rect, Color(u_rim.r, u_rim.g, u_rim.b, 0.92 * alpha), false, 1.8 * sc)
			draw_rect(frame_rect.grow(-3.5 * sc), Color(u_rim.r, u_rim.g, u_rim.b, 0.42 * alpha), false, 0.9 * sc)
			for cp: Vector2 in [frame_rect.position, Vector2(frame_rect.end.x, frame_rect.position.y), Vector2(frame_rect.position.x, frame_rect.end.y), frame_rect.end]:
				TarotRenderer.draw_diamond(self, cp, 3.4 * sc, Color(u_rim.r, u_rim.g, u_rim.b, alpha))
		elif card_tex != null:
			# 暗牌 / 术法 / 5 件圣器武器原画本身即为 2:3 满幅哥特拱门油画！
			# 直接用无损等比 Aspect-Fill 满版铺满整张卡面，彻底消灭 40% 横向拉伸与双拱门套娃！
			var art_tint := Color(minf(tint_mul * 1.05, 1.12), minf(tint_mul * 1.03, 1.10), minf(tint_mul, 1.08), alpha)
			TarotRenderer.draw_tex_aspect_fill(self, card_tex, frame_rect, art_tint, 0.48, 1.01)
			var c_rim: Color = CardData.COL_GOLD_BRIGHT if (is_sel or is_upgraded) else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else (data.get("color", CardData.COL_GOLD_FX) if is_weapon else CardData.COL_BRASS_LIGHT))
			draw_rect(frame_rect, Color(c_rim.r, c_rim.g, c_rim.b, 0.92 * alpha), false, 1.8 * sc)
			draw_rect(frame_rect.grow(-3.5 * sc), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.42 * alpha), false, 0.9 * sc)
			for cp: Vector2 in [frame_rect.position, Vector2(frame_rect.end.x, frame_rect.position.y), Vector2(frame_rect.position.x, frame_rect.end.y), frame_rect.end]:
				TarotRenderer.draw_diamond(self, cp, 3.2 * sc, Color(c_rim.r, c_rim.g, c_rim.b, alpha))
		else:
			draw_texture_rect(frame_tex, frame_rect, false, Color(minf(tint_mul * 0.88, 0.96), minf(tint_mul * 0.91, 0.98), minf(tint_mul, 1.02), alpha))

		# Layer 2 & 3: 守卫四层悬浮破框立绘
		if is_unit:
			var phase_seed := float(abs(bid.hash()) % 19) * 0.33
			var bob := sin(global_time * 2.4 + phase_seed) * (1.8 if compact else 3.2) * sc
			var unit_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % bid)
			if unit_tex != null:
				var art_source := CardShowcase.portrait_source_rect(unit_tex)
				var tex_aspect := art_source.size.x / maxf(1.0, art_source.size.y)
				var max_h := rect.size.y * (0.68 if not compact else 0.62)
				var max_w := rect.size.x * (0.92 if not compact else 0.88)
				var pop_h := minf(max_h, max_w / maxf(0.1, tex_aspect))
				var pop_w := pop_h * tex_aspect
				var pop_r := Rect2(rect.get_center().x - pop_w * 0.5, rect.position.y + rect.size.y * 0.10 + bob, pop_w, pop_h)
				var drop_r := Rect2(pop_r.position + Vector2(5.5 * sc, 7.5 * sc), pop_r.size)
				draw_texture_rect_region(unit_tex, drop_r, art_source, Color(0.03, 0.02, 0.02, 0.42 * alpha))
				draw_texture_rect_region(unit_tex, pop_r, art_source, Color(minf(tint_mul, 1.08), minf(tint_mul, 1.08), minf(tint_mul, 1.06), alpha))
			else:
				var hero_c := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.42 + bob)
				var hero_sz := (86.0 if compact else 102.0) * sc
				TarotRenderer.draw_guardian(self, hero_c, bid, u_tier, 0.0, 0.0, hero_sz, 0.0, Vector2.ZERO)
		elif is_weapon and card_tex == null:
			var w_c := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.41 + sin(global_time * 2.4) * 2.4 * sc)
			TarotRenderer.draw_weapon_emblem(self, w_c, bid, 34.0 * sc, alpha)

		# Layer 4: 现代切角暗绒鎏金名牌丝带（含角色真名） + 圆角彩色关键词胶囊
		var name_y := rect.position.y + rect.size.y * (0.83 if compact else 0.79)
		var banner_r := Rect2(rect.position.x + 8.0 * sc, name_y - 12.0 * sc, rect.size.x - 16.0 * sc, 23.0 * sc)
		var trim_c := CardData.COL_GOLD_BRIGHT if (can_fuse_board or is_sel) else CardData.COL_BRASS_LIGHT
		TarotRenderer.draw_gradient_ribbon(self, banner_r, Color(0.06, 0.048, 0.038, 0.90), trim_c, alpha)
		var name_fg := CardData.COL_GOLD_BRIGHT if (can_fuse_board or is_sel or is_upgraded) else CardData.COL_IVORY_LIGHT
		var display_nm := str(data["name"])
		if is_unit:
			var cd := CharacterCodex.get_dossier(bid)
			if not cd.is_empty():
				display_nm = (str(cd.get("true_name", display_nm)) + ("+" if is_upgraded else "")) if compact else CharacterCodex.get_display_name(bid, display_nm)
		var name_sz := clampi(int(roundf((15.5 if (is_unit and not compact) else 18.0) * sc)), 12, 21)
		TarotRenderer.draw_text_fit(self, font, Vector2(rect.get_center().x, name_y), display_nm, banner_r.size.x - 10.0 * sc, name_sz, Color(name_fg.r, name_fg.g, name_fg.b, alpha), 11, 0.8)
		if not compact:
			var kws: Array = CharacterCodex.get_keywords(bid) if is_unit else []
			if is_unit and not kws.is_empty():
				var pill_cnt := mini(kws.size(), 3)
				var pill_gap := 5.0 * sc
				var total_w := rect.size.x - 24.0 * sc
				var pill_w := (total_w - pill_gap * float(pill_cnt - 1)) / float(pill_cnt)
				var pill_h := 17.0 * sc
				var pill_y := rect.end.y - 24.0 * sc
				for ki in range(pill_cnt):
					var kw := str(kws[ki])
					var kc := CharacterCodex.get_keyword_color(kw)
					var pr := Rect2(rect.position.x + 12.0 * sc + float(ki) * (pill_w + pill_gap), pill_y, pill_w, pill_h)
					TarotRenderer.draw_sleek_pill(self, pr, Color(0.07, 0.055, 0.045, 0.88), Color(kc.r, kc.g, kc.b, 0.78), alpha)
					_txt_center(pr.get_center(), kw, clampi(int(roundf(11.0 * sc)), 11, 14), Color(kc.r, kc.g, kc.b, alpha))
			else:
				var tag_r := Rect2(rect.position.x + 13.0 * sc, rect.end.y - 25.0 * sc, rect.size.x - 26.0 * sc, 17.5 * sc)
				TarotRenderer.draw_sleek_pill(self, tag_r, Color(0.07, 0.055, 0.045, 0.88), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.72), alpha)
				var prefix_t := "圣器" if is_weapon else ("暗牌" if ctype == CardData.CardType.TRAP else "术法")
				var sub_txt := str(data["short"]) if is_unit else ("%s·%s" % [prefix_t, str(data["short"])])
				TarotRenderer.draw_text_fit(self, font, tag_r.get_center(), sub_txt, tag_r.size.x - 8.0 * sc, clampi(int(roundf(11.5 * sc)), 11, 16), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha), 10, 0.6)
	else:
		# 兼容回退：未加载异形框时的原版绘制
		if (can_fuse_board or can_fuse_hand) and not compact:
			var pulse := 0.55 + 0.45 * sin(global_time * 6.0)
			var gcol := CardData.COL_GOLD_BRIGHT if can_fuse_board else CardData.COL_GOLD_FX
			draw_rect(rect.grow(5.0 * sc), Color(gcol.r, gcol.g, gcol.b, (0.42 if can_fuse_board else 0.22) * pulse * alpha), true)
		var shadow_rect := rect.grow(2.5 * sc)
		shadow_rect.position += Vector2(0, 6.0 * sc)
		draw_rect(shadow_rect, Color(0, 0, 0, 0.58 * alpha), true)
		var bg_base := CardData.COL_IVORY_LIGHT if ctype == CardData.CardType.UNIT else (Color("241C1A") if ctype == CardData.CardType.TRAP else Color("1E2024"))
		draw_rect(rect, Color(bg_base.r * dim, bg_base.g * dim, bg_base.b * dim, alpha), true)
		if card_tex != null:
			draw_texture_rect(card_tex, rect.grow(-3.0 * sc), false, Color(dim, dim, dim, alpha))
		elif ctype == CardData.CardType.UNIT:
			TarotRenderer.draw_guardian(self, Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.43), cid, int(data["tier"]), 0.0, 0.0, 82.0 * sc, 0.0, Vector2.ZERO)
		var rim_base := CardData.COL_GOLD_BRIGHT if (is_sel or can_fuse_board) else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_BRASS_LIGHT)
		TarotRenderer.draw_brass_frame(self, rect, (3.4 if (is_sel or can_fuse_board) else 2.4) * sc, Color(rim_base.r, rim_base.g, rim_base.b, alpha), false)
		_txt_center(Vector2(rect.get_center().x, rect.end.y - (22.0 if compact else 44.0) * sc), data["name"], clampi(int(roundf(18.0 * sc)), 18, 26), Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, alpha))

	# 左上鎏金费用宝珠（灵气不足时变红提醒）+ 复古扑克花色点数角标（♠ ♥ ♣ ♦ + A~K）
	var cost_c := rect.position + Vector2(18.0 * sc, 18.0 * sc)
	draw_circle(cost_c + Vector2(0, 1.5 * sc), 15.0 * sc, Color(0, 0, 0, 0.58 * alpha))
	draw_circle(cost_c, 14.5 * sc, Color(0.16, 0.12, 0.07, alpha) if affordable else Color(0.24, 0.07, 0.07, alpha))
	var cost_rim := CardData.COL_GOLD_BRIGHT if affordable else CardData.COL_WAX_LIGHT
	draw_arc(cost_c, 14.5 * sc, 0.0, TAU, 20, Color(cost_rim.r, cost_rim.g, cost_rim.b, alpha), 2.1 * sc)
	_txt_center(cost_c, str(data["cost"]), clampi(int(roundf(17.0 * sc)), 15, 22), Color(cost_rim.r, cost_rim.g, cost_rim.b, alpha))
	if not compact:
		TarotRenderer.draw_poker_pip(self, font, rect.position + Vector2(22.0 * sc, 45.0 * sc), CardData.get_card_suit(cid), CardData.get_card_rank(cid), sc * 0.84, alpha)
	if is_upgraded and not compact:
		TarotRenderer.draw_icon_star(self, rect.position + Vector2(rect.size.x - 16.0 * sc, 16.0 * sc), 7.2 * sc, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, alpha))

	# 可融合徽标内嵌在卡牌顶部栏内（绝不伸出卡外遮挡抽牌按钮）
	if (can_fuse_board or can_fuse_hand) and not compact:
		var badge := Rect2(rect.position.x + 36.0 * sc, rect.position.y + 6.0 * sc, rect.size.x - 42.0 * sc, 21.0 * sc)
		draw_rect(badge, Color(0.20, 0.12, 0.03, 0.94 * alpha), true)
		draw_rect(badge, CardData.COL_GOLD_BRIGHT, false, 1.5)
		TarotRenderer.draw_icon_star(self, Vector2(badge.position.x + 10.5 * sc, badge.get_center().y), 5.4 * sc, CardData.COL_GOLD_BRIGHT)
		var b_lbl := "可融合" if can_fuse_board else ("原典" if is_mythic_pair else "可合")
		_txt_center(badge.get_center() + Vector2(5.0 * sc, 0.0), b_lbl, clampi(int(roundf(12.5 * sc)), 14, 18), CardData.COL_GOLD_BRIGHT)
	elif not compact and frame_tex == null:
		TarotRenderer.draw_wax_seal(self, Vector2(rect.end.x - 16.0 * sc, rect.position.y + 18.0 * sc), 8.2 * sc)
	_draw_card_radar_badges(rect, cid, alpha)

func _draw_floater_capsule(center: Vector2, text: String, size: int, alpha: float) -> void:
	var text_w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var h := float(size) + 18.0
	var w := maxf(h + 12.0, text_w + 34.0)
	var rr := Rect2(center.x - w * 0.5, center.y - h * 0.5, w, h)
	TarotRenderer.draw_sleek_pill(self, rr, Color(0.11, 0.055, 0.020, 0.88), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.68), alpha)

func _draw_fx() -> void:
	# 翻牌 3D 立体反转动画（八角法阵 + 鎏金厚卡边 + 破光十字剑芒 + 金属扫光）
	for fx: Dictionary in flip_fx:
		var prog := clampf(1.0 - float(fx["t"]) / float(fx["max_t"]), 0.0, 1.0)
		var fpos: Vector2 = fx["pos"]
		var chain_lv: int = int(fx.get("chain", 1))
		var fade := 1.0 - clampf((prog - 0.58) / 0.42, 0.0, 1.0)
		var flip_t := clampf((prog - 0.06) / 0.42, 0.0, 1.0)
		var flip_sin := sin(flip_t * PI)
		var base_w := 92.0 * (1.0 + mini(chain_lv - 1, 2) * 0.08)
		var base_h := 138.0 * (1.0 + mini(chain_lv - 1, 2) * 0.08)
		var lift := sin(minf(prog * 1.6, 1.0) * PI * 0.5) * 20.0 + flip_sin * 16.0
		var c_draw := fpos + Vector2(0, -lift)
		# 旋转八角暗金法阵
		var ring_r := 32.0 + prog * (118.0 + float(mini(chain_lv, 4)) * 16.0)
		var ring_a := (1.0 - prog) * 0.90
		draw_arc(fpos, ring_r, 0.0, TAU, 36, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ring_a * 0.85), 3.2 * (1.0 - prog * 0.5))
		draw_arc(fpos, ring_r * 0.65, 0.0, TAU, 28, Color(CardData.COL_WAX_LIGHT.r, CardData.COL_WAX_LIGHT.g, CardData.COL_WAX_LIGHT.b, ring_a * 0.78), 2.2)
		for rot_dir: float in [1.0, -0.82]:
			var oct := PackedVector2Array()
			var r_oct := ring_r * (0.78 if rot_dir > 0.0 else 0.54)
			for k in range(5):
				var ang := prog * PI * rot_dir + float(k) * (PI * 0.5)
				oct.append(fpos + Vector2(cos(ang), sin(ang)) * r_oct)
			draw_polyline(oct, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, ring_a * 0.65), 1.5)
		var sx := maxf(0.05, absf(cos(flip_t * PI)))
		var w := base_w * sx
		var h := base_h * (1.0 + flip_sin * 0.10)
		var card_r := Rect2(c_draw.x - w * 0.5, c_draw.y - h * 0.5, w, h)
		if flip_t < 0.5:
			TarotRenderer.draw_card_back(self, card_r, 0.70 + flip_sin * 0.30)
		else:
			TarotRenderer.draw_trap_card_face(self, card_r, str(fx.get("id", "")), str(fx.get("roman", "")), str(fx.get("name", "")), font, fade, chain_lv)
			if prog < 0.72:
				var sp := clampf((prog - 0.27) / 0.45, 0.0, 1.0)
				var sa := (1.0 - sp) * 0.55 * fade
				var slx := lerpf(card_r.position.x, card_r.end.x - 10.0, sp)
				draw_line(Vector2(slx, card_r.position.y), Vector2(slx - 18.0 * sx, card_r.end.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, sa), 10.0 * sx + 2.0)
		if flip_t > 0.34 and flip_t < 0.66:
			var edge_a := 1.0 - absf(flip_t - 0.5) / 0.16
			draw_rect(Rect2(c_draw.x - 3.0, c_draw.y - h * 0.5, 6.0, h), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, edge_a), true)
			TarotRenderer.draw_flip_flash(self, c_draw, h * (1.0 + mini(chain_lv - 1, 2) * 0.14), edge_a, CardData.COL_GOLD_BRIGHT if chain_lv >= 2 else CardData.COL_WAX_LIGHT)

	# 高质感战斗特效层（光柱/震荡波/多层闪电/弹道/火花/闪屏/连锁印记/横幅）
	if vfx != null:
		vfx.draw_combat_fx(self, font, VIEW_W, VIEW_H)

	for f: Dictionary in floaters:
		var alpha := clampf(float(f["t"]) / 0.30, 0.0, 1.0)
		var col: Color = f["col"]
		var size := int(f["size"])
		var is_num := bool(f.get("is_num", false))
		var age := float(f.get("age", 0.14))
		var pop_t := clampf(age / 0.14, 0.0, 1.0)
		var pop_scale := lerpf(1.46 if is_num else 1.32, 1.0, pop_t * pop_t * (3.0 - 2.0 * pop_t))
		var fpos: Vector2 = f["pos"]
		draw_set_transform(_frame_shake + fpos, 0.0, Vector2(pop_scale, pop_scale))
		if is_num:
			var dmg_v := absi(int(str(f["text"]).to_int()))
			var is_big := dmg_v >= 120 or size >= 28
			var num_col := Color(1.0, 0.90, 0.45, alpha) if is_big else Color(col.r, col.g, col.b, alpha)
			if is_big and age < 0.26:
				TarotRenderer.draw_icon_star(self, Vector2(0, -2), 14.0 * (1.0 - age / 0.26), Color(1.0, 0.92, 0.55, 0.55 * alpha))
			TarotRenderer.draw_text_outlined(self, font, Vector2.ZERO, str(f["text"]), size + (4 if is_big else 0), num_col, Color(0.04, 0.015, 0.01, 0.96 * alpha), 2.8 if is_big else 2.2)
		else:
			if size >= 26:
				_draw_floater_capsule(Vector2.ZERO, str(f["text"]), size, alpha)
			var local_col := Color(col.r, col.g, col.b, alpha)
			_txt_center(Vector2.ZERO, str(f["text"]), size, local_col)
		draw_set_transform(_frame_shake, 0.0, Vector2.ONE)

func _draw_title_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(1.12, 1.08, 1.02, 1.0))
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.04, 0.03, 0.02, 0.14), true)
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.07, 0.064, 0.055, 0.92), true)
		var frame := Rect2(34, 38, VIEW_W - 68, VIEW_H - 76)
		draw_rect(frame, Color(0.105, 0.094, 0.080, 0.92), true)
		TarotRenderer.draw_brass_frame(self, frame, 3.4, CardData.COL_BRASS, true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_TITLE_MUTE), font, "静" if (sfx != null and sfx.is_muted()) else "音", 15, "crimson" if (sfx != null and sfx.is_muted()) else "slate", true)

	var bob := sin(global_time * 1.8) * 7.0
	var emb_center := Vector2(VIEW_W * 0.5, 412.0 + bob)
	var glow_p := 0.55 + 0.45 * sin(global_time * 2.2)
	draw_circle(emb_center, 152.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.08 * glow_p))
	draw_arc(emb_center, 166.0 + sin(global_time * 2.2) * 4.0, 0.0, TAU, 48, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.34), 2.4)
	var emb := TarotRenderer.get_tex("res://assets/ui/title_emblem.png")
	if emb != null:
		var esz := 326.0
		draw_texture_rect(emb, Rect2(emb_center.x - esz * 0.5, emb_center.y - esz * 0.5, esz, esz), false)
	else:
		TarotRenderer.draw_diamond(self, emb_center, 96.0, CardData.COL_WAX)

	_txt_center(Vector2(VIEW_W * 0.5, 646.0), "缄 默 牌 桌", 58, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 698.0), "SILENT TABLE", 18, CardData.COL_BRASS_LIGHT)
	draw_line(Vector2(168, 726), Vector2(VIEW_W - 168, 726), Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.72), 1.6)
	TarotRenderer.draw_wax_seal(self, Vector2(164, 726), 7.0)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W - 164, 726), 7.0)
	_txt_center(Vector2(VIEW_W * 0.5, 762.0), "盖牌设伏 · 连锁破阵 · 献祭合体", 22, CardData.COL_IVORY_LIGHT)

	var btn_hover := BTN_TITLE_START.has_point(hover_pos)
	var bp := 0.55 + 0.45 * sin(global_time * 4.0)
	TarotRenderer.draw_ornate_button(self, BTN_TITLE_START, font, "推 开 钟 楼 大 门", 27, "crimson", true, bp if btn_hover else bp * 0.65)
	if resume_available:
		var resume_hover := BTN_TITLE_CONTINUE.has_point(hover_pos)
		TarotRenderer.draw_ornate_button(self, BTN_TITLE_CONTINUE, font, "继续牌局 · 第 %d 波" % resume_wave, 21, "gold" if resume_hover else "slate", true, 0.58 if resume_hover else 0.18)
		_txt_center(Vector2(VIEW_W * 0.5, 950.0), "检测到第 %d 波未竟牌局" % resume_wave, 15, CardData.COL_GOLD_FX)
	_txt_center(Vector2(VIEW_W * 0.5, 1036.0), "蚀日长夜三幕试炼 · 点击或按 Enter 进入钟楼", 16, Color(CardData.COL_IVORY_LIGHT.r, CardData.COL_IVORY_LIGHT.g, CardData.COL_IVORY_LIGHT.b, 0.84))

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
	# 法典采用“落桌-摊页”的短促缓入，避免整块界面像图片一样压扁出现。
	var ease_u := open_u * open_u * (3.0 - 2.0 * open_u)
	var settle_u := clampf(ease_u + sin(ease_u * PI) * 0.035, 0.0, 1.0)
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.015, 0.018, 0.024, 0.78 * ease_u), true)
	# 背景只保留两道低亮度仪轨，给书页留出阅读焦点。
	var cc := CODEX_RECT.get_center()
	var orbit_a := 0.11 * ease_u * (0.92 + sin(global_time * 0.8) * 0.08)
	draw_arc(cc, 346.0, global_time * 0.10, global_time * 0.10 + TAU * 0.72, 56, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, orbit_a), 1.3)
	draw_arc(cc, 322.0, -global_time * 0.14, -global_time * 0.14 + TAU * 0.56, 48, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, orbit_a * 0.72), 1.0)
	# 书页轻微上浮后归位，保留纸张重量，避免弹簧果冻感。
	var sx := lerpf(0.975, 1.0, settle_u)
	var sy := lerpf(0.982, 1.0, settle_u)
	var drift_y := lerpf(18.0, 0.0, settle_u)
	draw_set_transform(cc - Vector2(cc.x * sx, cc.y * sy) + Vector2(0.0, drift_y), 0.0, Vector2(sx, sy))
	_draw_modal_tablet(CODEX_RECT)

	# 严格对齐石碑内框安全区（避开左右卷草边框、顶部火漆印与底部花纹）
	var inner_l := CODEX_RECT.position.x + 106.0
	var inner_r := CODEX_RECT.end.x - 106.0
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 150.0), "缄 默 典 籍", 28, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.position.y + 178.0), "上古融合配方与翻牌连锁律令", 13, CardData.COL_BRASS_LIGHT)
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, CODEX_RECT.position.y + 194.0, 0.52, false)

	var recipes := [
		{"a": "wolf", "b": "eagle", "res": "storm_eagle", "title": "霜狼 + 雷鹰 → 风暴天鹰", "desc": "寒霜减速 + 3 段连锁闪电"},
		{"a": "knight", "b": "knight", "res": "colossus", "title": "双骑 / 任意双1阶 → 圣殿巨像", "desc": "阻挡 4 敌 + 广域震击"},
		{"a": "owl", "b": "stag", "res": "prophet", "title": "夜枭 + 三眼鹿 → 星界先知", "desc": "每波 +2 灵气 + 翻牌射双箭"},
		{"a": "wolf", "b": "scorpion", "res": "plague_hydra", "title": "霜狼 + 毒蝎 → 蚀毒多头蛇", "desc": "冰毒双蚀 + 亡语剧毒传染"},
		{"a": "gargoyle", "b": "eagle", "res": "obsidian_seraph", "title": "石像鬼 + 雷鹰 → 黑曜炽天使", "desc": "重击破甲 + 2 段天雷连锁"},
	]
	var row_start_y := CODEX_RECT.position.y + 230.0
	var row_step := 66.0
	for idx in range(recipes.size()):
		var rec: Dictionary = recipes[idx]
		# 内容按阅读顺序错峰落位，避免五行同时“闪现”。
		var row_u := clampf((open_u - float(idx) * 0.055) / 0.48, 0.0, 1.0)
		var row_e := row_u * row_u * (3.0 - 2.0 * row_u)
		var row_alpha := 0.18 + 0.82 * row_e
		var cy := row_start_y + float(idx) * row_step + lerpf(12.0, 0.0, row_e)
		var row_bg_r := Rect2(inner_l - 4.0, cy - 29.0, (inner_r - inner_l) + 8.0, 58.0)
		if idx == hover_codex_idx:
			var hover_pulse := 0.5 + 0.5 * sin(global_time * 4.2)
			draw_rect(row_bg_r, Color(0.88, 0.70, 0.32, (0.07 + hover_pulse * 0.035) * row_alpha), true)
			draw_line(row_bg_r.position, Vector2(row_bg_r.end.x, row_bg_r.position.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.52 * row_alpha), 1.1)
			draw_line(Vector2(row_bg_r.position.x, row_bg_r.end.y), row_bg_r.end, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.52 * row_alpha), 1.1)
			_txt_center(Vector2(inner_r - 20.0, cy), "查看", 12, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, row_alpha))
		elif idx % 2 == 1:
			draw_rect(row_bg_r, Color(0.84, 0.76, 0.62, 0.035 * row_alpha), true)
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 26.0, cy + 3.0), rec["a"], 1, 0.0, 0.0, 42.0 * (0.96 + row_e * 0.04))
		_txt_center(Vector2(inner_l + 55.0, cy), "+", 16, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, row_alpha))
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 84.0, cy + 3.0), rec["b"], 1, 0.0, 0.0, 42.0 * (0.96 + row_e * 0.04))
		_txt_center(Vector2(inner_l + 113.0, cy), "→", 16, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, row_alpha))
		TarotRenderer.draw_guardian(self, Vector2(inner_l + 145.0, cy + 3.0), rec["res"], 2, 0.0, 0.0, 48.0 * (0.96 + row_e * 0.04))
		var recipe_text_center := Vector2((inner_l + 180.0 + inner_r) * 0.5, cy - 5.0)
		TarotRenderer.draw_text_outlined(self, font, recipe_text_center, rec["title"], 15, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, row_alpha), Color(0.04, 0.025, 0.015, 0.96 * row_alpha), 1.5)
		TarotRenderer.draw_text_outlined(self, font, recipe_text_center + Vector2(0.0, 21.0), rec["desc"], 13, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, row_alpha), Color(0.04, 0.025, 0.015, 0.96 * row_alpha), 1.3)
		if idx < recipes.size() - 1:
			draw_line(Vector2(inner_l + 8.0, cy + 33.0), Vector2(inner_r - 8.0, cy + 33.0), Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.26 * row_alpha), 1.0)

	# 翻牌连锁倍率：居中对称 4 枚星轨圆章
	var sec_y := CODEX_RECT.position.y + 544.0
	_draw_engraved_divider(inner_l + 6.0, inner_r - 6.0, sec_y, 0.52, true)
	_txt_center(Vector2(VIEW_W * 0.5, sec_y + 26.0), "翻牌连锁倍率 · CHAIN", 17, CardData.COL_GOLD_BRIGHT)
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

	_txt_center(Vector2(VIEW_W * 0.5, ribbon_y + 60.0), "万象融合：任意双1阶皆可继承双特性 · 2阶再融可升华★★★", 12, CardData.COL_GOLD_BRIGHT)

	# 底部牌库状态与操作提示（留足底部边距，彻底避开花纹下框）
	var total_deck := hand.size() + draw_pile.size() + discard_pile.size()
	_draw_engraved_divider(inner_l + 18.0, inner_r - 18.0, CODEX_RECT.end.y - 178.0, 0.38, false)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.end.y - 154.0), "总牌库 %d 张 · 抽牌堆 %d  |  手牌 %d  |  弃牌堆 %d" % [total_deck, draw_pile.size(), hand.size(), discard_pile.size()], 14, CardData.COL_GOLD_FX)
	_txt_center(Vector2(VIEW_W * 0.5, CODEX_RECT.end.y - 128.0), "点击任意配方可陀螺仪鉴赏 · 点击空白处或按 ESC 归卷", 12, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.78))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_card_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.86), true)
	TarotRenderer.draw_ui_panel(self, Rect2(28.0, 286.0, VIEW_W - 56.0, 786.0), CardData.COL_UI_SURFACE, CardData.COL_BRASS_DARK, 0.97, true)
	_txt_center(Vector2(VIEW_W * 0.5, 324.0), "选择奖励", 32, CardData.COL_UI_PRIMARY)
	_txt_fit(Vector2(VIEW_W * 0.5, 364.0), "三选一加入牌库 · 下波优先抽到", 520.0, 16, CardData.COL_UI_TEXT, 13)
	_txt_fit(Vector2(VIEW_W * 0.5, 392.0), "跳过会立刻获得 1 点灵气", 360.0, 13, CardData.COL_UI_MUTED, 11)
	for i in range(card_choices.size()):
		var cid := card_choices[i]
		var rect := _pick_card_rect(i, card_choices.size())
		var anim: Dictionary = card_pick_anim[i] if i < card_pick_anim.size() else {"flip_t": 1.0, "sheen_t": 0.0}
		var ft := float(anim.get("flip_t", 1.0))
		var st := float(anim.get("sheen_t", 0.0))
		_draw_card_transformed(cid, rect.get_center(), 0.0, rect.size.x / HAND_CARD_W, ft, st, i == hover_pick_idx, 1.0, false, false, false, true, false, CardData.COL_GOLD_BRIGHT)
		var base_rect := Rect2(rect.position.x, 464.0, rect.size.x, rect.size.y)
		if ft >= 0.5:
			var sub := ""
			match cid:
				"owl": sub = "+【三眼鹿】→星界先知"
				"wolf": sub = "+【雷鹰】/【毒蝎】融合"
				"eagle": sub = "+【霜狼】/【石像鬼】融合"
				"knight": sub = "+【重甲骑】→圣殿巨像"
				"stag": sub = "+【夜枭】→星界先知"
				"scorpion": sub = "剧毒蚀甲 · +霜狼→多头蛇"
				"gargoyle": sub = "重击破甲 · +雷鹰→炽天使"
				"spike_trap": sub = "定身2s + 易伤35%"
				"eclipse_mirror": sub = "半血击退并重伤"
				"chain_fuse": sub = "踩踏连爆四邻暗牌"
				"chalice_doom": sub = "击杀引爆周边区域"
				"blood_altar": sub = "伤敌并回 +150 道心"
				"time_snare": sub = "广域定身 2.6s + 易伤"
				"mirror_curse": sub = "按敌当前血量 22% 反噬"
				"fusion_pact": sub = "自动合体任意双守卫"
				"draw_tome": sub = "立刻抽 2 张卡牌"
				"overload": sub = "本波连锁再 +0.5 倍"
				"soul_harvest": sub = "全屏 85 伤·斩杀回灵"
				"trap_echo": sub = "2 空格自动埋下暗牌"
				_: sub = str(_card_def(cid).get("short", ""))
			TarotRenderer.draw_text_fit(self, font, Vector2(base_rect.get_center().x, base_rect.end.y + 34.0), sub, rect.size.x - 10.0, 14, CardData.COL_UI_PRIMARY if i == hover_pick_idx else CardData.COL_UI_TEXT, 11, 0.7)

	var skip_hover := BTN_CARD_SKIP.has_point(hover_pos)
	TarotRenderer.draw_ornate_button(self, BTN_CARD_SKIP, font, "跳过并 +1 灵气（当前 %d）" % mana, 19, "gold" if skip_hover else "slate", true)

func _draw_relic_pick_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.86), true)
	TarotRenderer.draw_ui_panel(self, Rect2(28.0, 300.0, VIEW_W - 56.0, 548.0), CardData.COL_UI_SURFACE, CardData.COL_BRASS, 0.97, true)
	_txt_center(Vector2(VIEW_W * 0.5, 338.0), "选择法器", 32, CardData.COL_UI_PRIMARY)
	_txt_fit(Vector2(VIEW_W * 0.5, 374.0), "永久改写牌局规则 · 选择一件带走", 420.0, 14, CardData.COL_UI_TEXT, 11)
	_draw_engraved_divider(168.0, VIEW_W - 168.0, 400.0, 0.52, true)
	# 法器选择页使用与主厅一致的石墨卡面，图标承担唯一的材质焦点。
	# 旧式满版雕花框会在三张卡并排时制造过多亮边。
	var rframe: Texture2D = null
	for i in range(relic_choices.size()):
		var rid := relic_choices[i]
		var rdata: Dictionary = CardData.RELICS[rid]
		var rect := _relic_card_rect(i, relic_choices.size())
		var is_hov := (i == hover_pick_idx)
		if is_hov:
			rect.position.y -= 12.0
		var bob := sin(global_time * 2.2 + float(i) * 1.1) * 3.0
		if rframe != null:
			var frect := rect.grow_individual(10.0, 12.0, 10.0, 10.0)
			if is_hov:
				draw_circle(rect.get_center(), rect.size.x * 0.64, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16))
			var sh := frect
			sh.position += Vector2(0.0, 8.0)
			draw_texture_rect(rframe, sh, false, Color(0.0, 0.0, 0.0, 0.55))
			draw_texture_rect(rframe, frect, false, Color(1.08, 1.06, 1.02, 1.0) if is_hov else Color.WHITE)
			var ic_pos := Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.37 + bob)
			draw_circle(ic_pos, 56.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.16 if is_hov else 0.08))
			TarotRenderer.draw_relic_icon(self, ic_pos, 50.0, rdata["symbol"], true)
			_draw_engraved_divider(rect.position.x + 26.0, rect.end.x - 26.0, rect.end.y - 98.0, 0.52, false)
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 72.0), str(rdata["name"]), rect.size.x - 28.0, 19, CardData.COL_UI_PRIMARY if is_hov else CardData.COL_UI_TEXT, 12)
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 38.0), str(rdata["short"]), rect.size.x - 24.0, 12, CardData.COL_UI_CYAN if is_hov else CardData.COL_UI_MUTED, 10)
		else:
			var sh := rect.grow(4.0)
			sh.position += Vector2(0.0, 8.0)
			draw_rect(sh, Color(0, 0, 0, 0.52), true)
			TarotRenderer.draw_ui_panel(self, rect, Color("2E231A") if is_hov else Color("1F1812"), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.82 if is_hov else 0.38), 1.0, false)
			draw_rect(Rect2(rect.position.x + 2.0, rect.get_center().y, rect.size.x - 4.0, rect.size.y * 0.5 - 2.0), Color("140F0B"), true)
			var icon_center := Vector2(rect.get_center().x, rect.position.y + 92.0 + bob)
			draw_circle(icon_center, 62.0, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, 0.08 if not is_hov else 0.15))
			draw_circle(icon_center, 49.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.05 if not is_hov else 0.10))
			TarotRenderer.draw_relic_icon(self, icon_center, 48.0, rdata["symbol"], true)
			_draw_engraved_divider(rect.position.x + 22.0, rect.end.x - 22.0, rect.end.y - 88.0, 0.45 if not is_hov else 0.70, false)
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 62.0), str(rdata["name"]), rect.size.x - 24.0, 19, CardData.COL_UI_PRIMARY if is_hov else CardData.COL_UI_TEXT, 12)
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 32.0), str(rdata["short"]), rect.size.x - 22.0, 12, CardData.COL_UI_CYAN if is_hov else CardData.COL_UI_MUTED, 10)
	_txt_fit(Vector2(VIEW_W * 0.5, 814.0), "点击收归法器 · 右键可陀螺仪鉴赏", 360.0, 13, CardData.COL_UI_MUTED, 10)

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

func _draw_end_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.015, 0.012, 0.010, 0.88), true)
	var win := (phase == Phase.VICTORY)
	var panel := END_PANEL_RECT
	var aura_c := CardData.COL_GOLD_FX if win else CardData.COL_WAX_LIGHT
	draw_circle(Vector2(VIEW_W * 0.5, panel.position.y + 88.0), 260.0, Color(aura_c.r, aura_c.g, aura_c.b, 0.10))
	TarotRenderer.draw_ui_panel(self, panel, CardData.COL_UI_SURFACE if win else Color("24191C"), CardData.COL_GOLD_BRIGHT if win else CardData.COL_UI_DANGER, 0.98, true)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W * 0.5, panel.position.y), 14.0)
	var cal_tag := " · 蚀日灾厄 %d 阶" % calamity_level if calamity_level > 0 else ""
	_txt_center(Vector2(VIEW_W * 0.5, 268.0), ("牌桌已定 · 长夜破晓" if win else "道心破碎 · 坠入牌堆"), 30, CardData.COL_UI_PRIMARY if win else CardData.COL_UI_DANGER)
	TarotRenderer.draw_sleek_pill(self, Rect2(VIEW_W * 0.5 - 168.0, 294.0, 336.0, 28.0), Color(0.08, 0.06, 0.042, 0.88), Color(aura_c.r, aura_c.g, aura_c.b, 0.55), 1.0)
	_txt_center(Vector2(VIEW_W * 0.5, 308.0), "第 %d / %d 波 · 持有法器 %d 件%s" % [wave, MAX_WAVES, relics.size(), cal_tag], 14, CardData.COL_IVORY_LIGHT)
	_draw_engraved_divider(78.0, VIEW_W - 78.0, 338.0, 0.56, true)

	# 左侧羊皮暗绒战绩卡
	var stats := Rect2(76.0, 366.0, 278.0, 322.0)
	TarotRenderer.draw_ui_panel(self, stats, CardData.COL_UI_SURFACE_ALT, CardData.COL_BRASS, 0.98, false)
	var style_name := "星界连锁宗师" if max_chain >= 5 else ("暗牌策士" if total_fusions >= 2 else "缄默执牌人")
	TarotRenderer.draw_ui_section_label(self, font, Rect2(stats.position.x + 14.0, stats.position.y + 16.0, stats.size.x - 28.0, 32.0), "本局战绩", style_name)
	var stat_rows := [
		["最大 Chain", "×%d" % max_chain],
		["融合次数", "%d" % total_fusions],
		["击杀总数", "%d" % total_kills],
		["纪事残页", "%d/%d" % [unlocked_notes.size(), CardData.BOSS_INTRO_STORY.size()]],
		["星屑结算", "%d" % stardust],
	]
	for ri in range(stat_rows.size()):
		var yy := stats.position.y + 92.0 + float(ri) * 42.0
		var row_r := Rect2(stats.position.x + 16.0, yy - 15.0, stats.size.x - 32.0, 30.0)
		if ri % 2 == 0:
			draw_rect(row_r, Color(0.92, 0.80, 0.56, 0.055), true)
		_txt_fit(Vector2(stats.position.x + 76.0, yy), str(stat_rows[ri][0]), 124.0, 14, CardData.COL_UI_MUTED, 11)
		_txt_fit(Vector2(stats.end.x - 48.0, yy), str(stat_rows[ri][1]), 78.0, 18, CardData.COL_UI_PRIMARY if ri == 0 else CardData.COL_UI_TEXT, 12)

	# 右侧 2:3 破框 MVP 立绘与角色台词
	var mvp_id := _compute_mvp_guard()
	var mvp_data: Dictionary = CardData.CARDS.get(mvp_id, {})
	var mvp_name := str(mvp_data.get("name", mvp_id))
	var dossier := CharacterCodex.get_dossier(mvp_id)
	if not dossier.is_empty():
		mvp_name = CharacterCodex.get_display_name(mvp_id, mvp_name)
	# 结算页给 MVP 留出完整的 2:3 破框舞台，让角色成为右栏的视觉
	# 主体，战绩数字退到左栏承担信息密度。
	var portrait_rect := Rect2(382.0, 338.0, 240.0, 360.0)
	draw_circle(portrait_rect.get_center() + Vector2(0.0, 4.0), 122.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.10))
	var portrait_tex := TarotRenderer.get_tex("res://assets/units/%s.png" % mvp_id)
	if _end_mvp_portrait_sprite != null and portrait_tex != null:
		CardShowcase.configure_portrait_sprite(_end_mvp_portrait_sprite, portrait_tex, portrait_rect, _end_mvp_shader_mat, global_time, mvp_data.get("color", CardData.COL_GOLD_BRIGHT))
		_end_mvp_portrait_sprite.position += Vector2(0.0, -2.0)
		_end_mvp_portrait_sprite.modulate = Color.WHITE
		_end_mvp_portrait_sprite.visible = not menu_open
	elif portrait_tex != null:
		draw_texture_rect_region(portrait_tex, portrait_rect, CardShowcase.portrait_source_rect(portrait_tex))
	TarotRenderer.draw_brass_frame(self, portrait_rect.grow(8.0), 2.2, CardData.COL_GOLD_BRIGHT, true)
	_txt_fit(Vector2(portrait_rect.get_center().x, 706.0), "MVP · %s" % mvp_name, portrait_rect.size.x + 24.0, 16, CardData.COL_UI_PRIMARY, 12)
	var mvp_damage := int(roundf(float(damage_by_guard.get(mvp_id, 0.0))))
	var mvp_kills := int(kills_by_guard.get(mvp_id, 0))
	_txt_fit(Vector2(portrait_rect.get_center().x, 730.0), "伤害 %d  ·  击杀 %d" % [mvp_damage, mvp_kills], portrait_rect.size.x, 14, CardData.COL_UI_MUTED, 11)
	var quote := str(dossier.get("ult_line", dossier.get("deploy_line", ""))) if not dossier.is_empty() else "「静默牌桌记住了这一次出牌。」"
	if quote == "":
		quote = "「静默牌桌记住了这一次出牌。」"
	elif not quote.begins_with("「"):
		quote = "「%s」" % quote
	var quote_panel := Rect2(374.0, 750.0, 252.0, 76.0)
	TarotRenderer.draw_ui_panel(self, quote_panel, Color("16110D"), CardData.COL_BRASS_DARK, 0.96, false)
	_draw_wrapped_lines(quote_panel.get_center().x, quote_panel.position.y + 24.0, quote, 16, 21.0, 13, CardData.COL_UI_TEXT)

	TarotRenderer.draw_ornate_button(self, BTN_END_RETRY, font, "再来一局", 20, "gold", true, 0.55 if BTN_END_RETRY.has_point(hover_pos) else 0.15)
	if win:
		TarotRenderer.draw_ornate_button(self, BTN_END_CALAMITY, font, "挑战 · 蚀日灾厄 %d 阶" % (calamity_level + 1), 17, "crimson", true, 0.65 if BTN_END_CALAMITY.has_point(hover_pos) else 0.25)
		TarotRenderer.draw_ornate_button(self, BTN_END_HUB_WIN, font, "返回钟楼圣殿", 16, "slate", true)
	else:
		TarotRenderer.draw_ornate_button(self, BTN_END_HUB_LOSE, font, "返回钟楼圣殿", 17, "slate", true)

func _txt_center(center: Vector2, text: String, size: int, col: Color) -> void:
	TarotRenderer.draw_text_outlined(self, font, center, text, size, col, Color(0.04, 0.025, 0.018, 0.78 * col.a), 1.15)

func _txt_fit(center: Vector2, text: String, max_width: float, size: int, col: Color, min_size: int = 11) -> void:
	TarotRenderer.draw_text_fit(self, font, center, text, max_width, size, col, min_size, 0.9)

func _top_safe_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2(0.0, top_safe_lift), rect.size)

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
	# 移动端手牌长按 0.42 秒呼出 3D 陀螺仪鉴赏
	if inspect_card_id == "" and inspect_press_idx >= 0 and drag_hand_idx == inspect_press_idx and not is_dragging:
		if inspect_press_idx < hand.size():
			inspect_press_t += delta
			if inspect_press_t >= 0.42:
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

func _draw_card_inspector_overlay() -> void:
	var t := inspect_open_t
	var open_a := clampf(t * 1.4, 0.0, 1.0)
	var inv := 1.0 - t
	var open_scale := 1.0 - inv * inv * 0.22 + sin(t * PI) * 0.04

	# 暗金虚空背景
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.015, 0.013, 0.011, 0.88 * open_a), true)
	var center := Vector2(VIEW_W * 0.5, 540.0)
	var tilt := inspect_tilt

	# 背后微光星轨 + 分层视差景深星尘与冠位爆光波
	draw_circle(center + tilt * 10.0, 238.0 * open_scale, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.09 * open_a))
	draw_arc(center - tilt * 6.0, 214.0 * open_scale, global_time * 0.3, global_time * 0.3 + TAU * 0.72, 48, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.26 * open_a), 1.4)
	if grimoire_fx != null:
		var insp_star_bg := inspect_preview_star if (not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2) else int(inspect_custom_fusion.get("star", 1))
		var insp_acc: Color = inspect_custom_fusion.get("accent", _card_def(inspect_card_id).get("color", CardData.COL_GOLD_BRIGHT)) if not inspect_is_relic else CardData.COL_GOLD_BRIGHT
		grimoire_fx.draw_inspector_depth_fx(self, center, tilt, open_a, global_time, insp_star_bg, insp_acc)

	var card_w := 320.0
	var card_h := 478.0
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
	var can_toggle_star := (not inspect_is_relic and inspect_custom_fusion.is_empty() and CardData.has_card(inspect_card_id) and int(_card_def(inspect_card_id).get("tier", 1)) >= 2)

	if inspect_is_relic:
		data = CardData.RELICS[inspect_card_id]
		# Relics use the same graphite card surface as the archive panel. Keep
		# the old frame out of the inspector so the archive and 3D view match.
		frame_path = ""
		title_str = str(data["name"])
		subtitle_str = "上古法器 · " + str(data["short"])
		detail_str = _get_relic_hint(inspect_card_id)
		stat_str = "被动秘宝 · 永久生效"
	else:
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
		var poker_tag := "%s %s%s" % [CardData.get_poker_label(inspect_card_id), CardData.suit_name(CardData.get_card_suit(inspect_card_id)), CardData.rank_label(CardData.get_card_rank(inspect_card_id))]
		var is_unit_inspect := (ctype == CardData.CardType.UNIT)
		if is_unit_inspect:
			var display_star := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
			frame_path = "res://assets/ui/card_base_t2.png" if (int(data.get("tier", 1)) >= 2 or display_star >= 2) else "res://assets/ui/card_base_t1.png"
			var star_txt := "三星冠位神兽" if display_star >= 3 else ("二阶融合神兽" if display_star >= 2 else "一阶守卫")
			var short_txt := str(base_data.get("short", ""))
			if not inspect_custom_fusion.is_empty():
				var fusion_traits: Array = data.get("traits", [])
				short_txt = " / ".join(PackedStringArray(fusion_traits.slice(0, mini(2, fusion_traits.size())))) if not fusion_traits.is_empty() else short_txt
				detail_str = " · ".join(PackedStringArray(fusion_traits)) if not fusion_traits.is_empty() else detail_str
			subtitle_str = "%s · %s · %s" % [poker_tag, star_txt, short_txt]
			var eq_str := ""
			if not board_weapons.is_empty():
				var wnames: PackedStringArray = []
				for bw in board_weapons:
					wnames.append(str(_card_def(str(bw)).get("name", str(bw))))
				eq_str = " | 武装:" + "+".join(wnames)
			stat_str = "%s | 灵 %d | 攻 %d | 程 %.1f | 阻 %d%s" % [CardData.get_poker_label(inspect_card_id), int(data["cost"]), int(data.get("dmg", data.get("atk", 0))), float(data.get("range", 0.0)), int(data.get("block", 0)), eq_str]
		elif ctype == CardData.CardType.WEAPON:
			frame_path = "res://assets/ui/frame_spell.png"
			subtitle_str = "%s · 圣器武装 · %s" % [poker_tag, str(data["short"])]
			stat_str = "灵气 %d  |  拖至场上守卫穿戴（上限 2 件）" % int(data["cost"])
			detail_str = "穿戴立即赋予守卫强化效果 · 融合与升华时自动继承，撤回时退还手牌"
			card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
		elif ctype == CardData.CardType.TRAP:
			frame_path = "res://assets/ui/frame_trap.png"
			subtitle_str = "%s · 暗牌陷阱 · %s" % [poker_tag, str(data["short"])]
			stat_str = "灵气 %d  |  盖放于下层暗牌区触发连锁" % int(data["cost"])
			card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)
		else:
			frame_path = "res://assets/ui/frame_spell.png"
			subtitle_str = "%s · 星象术法 · %s" % [poker_tag, str(data["short"])]
			stat_str = "灵气 %d  |  立即施放" % int(data["cost"])
			card_tex = TarotRenderer.get_tex("res://assets/cards/%s.png" % base_inspect_id)

	var is_unit_mode := (not inspect_is_relic and ctype == CardData.CardType.UNIT)
	var frame_tex: Texture2D = TarotRenderer.get_tex(frame_path) if frame_path != "" else null
	if frame_tex == null and is_unit_mode:
		frame_tex = TarotRenderer.get_tex("res://assets/ui/frame_unit.png")
	var inspect_star_for_art := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
	var unit_pop_tex: Texture2D = null
	if is_unit_mode:
		if inspect_star_for_art >= 3:
			unit_pop_tex = TarotRenderer.get_tex("res://assets/units/%s_t3.png" % inspect_visual_id)
		if unit_pop_tex == null:
			unit_pop_tex = TarotRenderer.get_tex("res://assets/units/%s.png" % inspect_visual_id)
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
	var rot := tilt.x * 0.055
	var bob := sin(global_time * 2.4) * 5.0

	# Layer 1: 动态偏移剪影投影（随倾斜反向移动）
	var sh_center := center - tilt * 22.0 + Vector2(0.0, 24.0)
	draw_set_transform(sh_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, draw_base_rect, false, Color(0.0, 0.0, 0.0, 0.56 * open_a))
	else:
		draw_rect(local_rect, Color(0.0, 0.0, 0.0, 0.56 * open_a), true)

	# Layer 2: 3D 透视中世纪羊皮烫金卡底 + 卡底投射人物阴影
	var card_center := center + tilt * 8.0
	draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	if frame_tex != null:
		draw_texture_rect(frame_tex, draw_base_rect, false, Color(1.0, 1.0, 1.0, open_a))
	else:
		draw_rect(local_rect, Color(0.12, 0.10, 0.09, open_a), true)
		TarotRenderer.draw_brass_frame(self, local_rect, 3.0, CardData.COL_GOLD_BRIGHT, true)

	# 守卫悬浮投影直接落在羊皮圣环卡底上（随倾斜反向错位，强化裸眼浮空景深）
	if is_unit_mode and unit_pop_tex != null:
		var shadow_off := -tilt * 10.0 + Vector2(10.0, 14.0)
		var pop_w := 318.0
		var pop_h := 476.0
		var cast_r := Rect2(-pop_w * 0.5 + shadow_off.x, -pop_h * 0.5 - 48.0 + bob * 0.4 + shadow_off.y, pop_w, pop_h)
		draw_texture_rect_region(unit_pop_tex, cast_r, CardShowcase.portrait_source_rect(unit_pop_tex), Color(0.03, 0.02, 0.02, 0.42 * open_a))

	if not inspect_is_relic and card_tex != null:
		TarotRenderer.draw_tex_aspect_fill(self, card_tex, draw_base_rect, Color(1.06, 1.04, 1.0, open_a), 0.48, 1.01)
		var inner_rim: Color = CardData.COL_GOLD_BRIGHT if CardData.is_upgraded_id(inspect_card_id) else (CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else data.get("color", CardData.COL_GOLD_FX))
		draw_rect(draw_base_rect, Color(0.05, 0.035, 0.025, 0.88 * open_a), false, 6.0)
		draw_rect(draw_base_rect, Color(inner_rim.r, inner_rim.g, inner_rim.b, 0.92 * open_a), false, 3.0)
		draw_rect(draw_base_rect.grow(-6.0), Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.45 * open_a), false, 1.2)
		TarotRenderer.draw_card_holo_foil(self, draw_base_rect, tilt, global_time, CardData.is_upgraded_id(inspect_card_id), true, open_a)

	# 卡面名牌丝带
	var name_y := local_rect.position.y + card_h * 0.83
	var ban_r := Rect2(local_rect.position.x + 22.0, name_y - 23.0, card_w - 44.0, 44.0)
	draw_rect(ban_r, Color(0.08, 0.06, 0.045, 0.92 * open_a), true)
	draw_line(ban_r.position, Vector2(ban_r.end.x, ban_r.position.y), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88 * open_a), 1.6)
	draw_line(Vector2(ban_r.position.x, ban_r.end.y), ban_r.end, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.88 * open_a), 1.6)
	TarotRenderer.draw_text_outlined(self, font, Vector2(0.0, name_y), title_str, 24 if is_unit_mode else 30, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a), Color(0.03, 0.02, 0.01, 0.95 * open_a), 2.0)

	if not inspect_is_relic:
		var cost_c := local_rect.position + Vector2(36.0, 38.0)
		draw_circle(cost_c, 25.0, Color(0.14, 0.10, 0.06, open_a))
		draw_arc(cost_c, 25.0, 0.0, TAU, 24, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a), 3.0)
		_txt_center(cost_c, str(data["cost"]), 25, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, open_a))
		TarotRenderer.draw_poker_pip(self, font, local_rect.position + Vector2(card_w - 42.0, 38.0), CardData.get_card_suit(inspect_card_id), CardData.get_card_rank(inspect_card_id), 1.35, open_a)

	# Layer 3: 破框前景层（独立高位移视差 + GPU 镜面流光着色器 Sprite2D）
	var fg_center := center + tilt * 28.0
	draw_set_transform(fg_center, rot * 1.15, Vector2(skew_x, skew_y) * open_scale)
	var used_gpu_sprite := false
	if inspect_is_relic:
		var rc := Vector2(0.0, -56.0 + bob)
		draw_circle(rc, 94.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.18 * open_a))
		TarotRenderer.draw_relic_icon(self, rc, 92.0, data["symbol"], true)
	elif ctype == CardData.CardType.WEAPON and card_tex == null:
		var wc := Vector2(0.0, -48.0 + bob)
		TarotRenderer.draw_weapon_emblem(self, wc, inspect_visual_id, 94.0, open_a)
	elif is_unit_mode:
		var preview_star := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
		var hc := Vector2(0.0, -70.0 + bob)
		if preview_star >= 3:
			draw_arc(hc + Vector2(0.0, -18.0), 138.0, global_time * 0.7, global_time * 0.7 + TAU * 0.85, 40, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.55 * open_a), 2.8)
		if unit_pop_tex != null and _inspector_portrait_sprite != null and not menu_open:
			var inspect_source := CardShowcase.portrait_source_rect(unit_pop_tex)
			var current_inspector_atlas := _inspector_portrait_sprite.texture as AtlasTexture
			if current_inspector_atlas == null or current_inspector_atlas.atlas != unit_pop_tex:
				_inspector_portrait_sprite.texture = CardShowcase.make_portrait_atlas(unit_pop_tex)
			_inspector_portrait_sprite.position = fg_center + hc * open_scale
			_inspector_portrait_sprite.rotation = rot * 1.15
			var portrait_scale := 444.0 / maxf(1.0, inspect_source.size.y)
			_inspector_portrait_sprite.scale = Vector2(portrait_scale, portrait_scale) * Vector2(skew_x, skew_y) * open_scale
			_inspector_portrait_sprite.modulate = Color(1.0, 1.0, 1.0, open_a)
			_inspector_portrait_sprite.visible = true
			if _inspector_shader_mat != null:
				_inspector_shader_mat.set_shader_parameter("time_sec", global_time)
				_inspector_shader_mat.set_shader_parameter("glint_pos", clampf(tilt.x * 0.90 + tilt.y * 0.45, -1.4, 1.4))
				_inspector_shader_mat.set_shader_parameter("mirror_strength", 0.82 if preview_star >= 2 else 0.62)
				_inspector_shader_mat.set_shader_parameter("sparkle_strength", 0.76 if preview_star >= 3 else 0.54)
				_inspector_shader_mat.set_shader_parameter("glint_color", data.get("accent", CardData.COL_GOLD_BRIGHT))
			used_gpu_sprite = true
		elif unit_pop_tex != null:
			draw_texture_rect_region(unit_pop_tex, Rect2(-178.0, -267.0 - 28.0 + bob, 356.0, 534.0), CardShowcase.portrait_source_rect(unit_pop_tex), Color(1.0, 1.0, 1.0, open_a))
		else:
			draw_circle(hc, 118.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16 * open_a))
			TarotRenderer.draw_guardian(self, hc, inspect_visual_id, int(data.get("tier", 1)), 0.0, 0.0, 268.0, 0.0, Vector2.ZERO, data.get("accent", CardData.COL_GOLD_BRIGHT), preview_star)
	else:
		var ring_c := Vector2(0.0, -34.0 + bob * 0.5)
		var ring_col := CardData.COL_WAX_LIGHT if ctype == CardData.CardType.TRAP else CardData.COL_GOLD_BRIGHT
		draw_arc(ring_c, 92.0, global_time * 0.9, global_time * 0.9 + PI * 1.35, 32, Color(ring_col.r, ring_col.g, ring_col.b, 0.24 * open_a), 1.8)
	if not used_gpu_sprite and _inspector_portrait_sprite != null:
		_inspector_portrait_sprite.visible = false

	# Layer 4: 全息鎏金扫光带（严格裁切在卡面以内，随倾斜角实时掠过卡底）
	draw_set_transform(card_center, rot, Vector2(skew_x, skew_y) * open_scale)
	var glint_pos := (tilt.x * 0.65 + tilt.y * 0.35) * 165.0
	var g_a := (0.14 + 0.12 * clampf(tilt.length(), 0.0, 1.0)) * open_a
	var gx_lim := card_w * 0.47
	var gy_lim := card_h * 0.46
	var x1 := clampf(glint_pos - 42.0, -gx_lim, gx_lim)
	var x2 := clampf(glint_pos + 24.0, -gx_lim, gx_lim)
	var x3 := clampf(glint_pos - 52.0, -gx_lim, gx_lim)
	var x4 := clampf(glint_pos - 118.0, -gx_lim, gx_lim)
	if x2 > x1 or x3 > x4:
		draw_colored_polygon(PackedVector2Array([Vector2(x1, -gy_lim), Vector2(x2, -gy_lim), Vector2(x3, gy_lim), Vector2(x4, gy_lim)]), Color(1.0, 0.93, 0.72, g_a))

	# 重置变换并绘制底部典籍铭文栏（守卫显示神秘学角色档案，暗牌/术法/法器沿用经典铭文）
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if can_toggle_star:
		var star_btn := Rect2(VIEW_W * 0.5 - 118.0, 214.0, 236.0, 38.0)
		var star_lbl := "当前：★★★ 冠位 · 点切 ★★" if inspect_preview_star >= 3 else "当前：★★ 原典 · 点切 ★★★"
		TarotRenderer.draw_ornate_button(self, star_btn, font, star_lbl, 14, "gold" if inspect_preview_star >= 3 else "slate", true)
	if is_unit_mode and not codex_d.is_empty():
		var preview_star2 := inspect_preview_star if can_toggle_star else int(data.get("star", data.get("tier", 1)))
		var panel_r := Rect2(48.0, 792.0, VIEW_W - 96.0, 266.0)
		# 鉴赏信息使用独立石墨阅读栏，避免立绘下方再叠一层高对比雕花边框。
		TarotRenderer.draw_ui_panel(self, panel_r, Color(0.095, 0.075, 0.058, 0.97), Color(0.48, 0.38, 0.24, 0.88), open_a, true)
		var is_custom_omni_panel := (not inspect_custom_fusion.is_empty() and not bool(inspect_custom_fusion.get("is_mythic", true)))
		var header_line := "万象融合体 · 继承双核特性" if is_custom_omni_panel else ("%s  ·  %s  ·  %s" % [str(codex_d.get("no", "")), str(codex_d.get("title", "")), str(codex_d.get("affiliation", ""))])
		TarotRenderer.draw_sleek_pill(self, Rect2(panel_r.position.x + 28.0, panel_r.position.y + 12.0, panel_r.size.x - 56.0, 28.0), Color(0.14, 0.105, 0.078, 0.96), Color(0.56, 0.44, 0.28, 0.84), open_a)
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 26.0), header_line, panel_r.size.x - 64.0, 14, Color(CardData.COL_UI_PRIMARY.r, CardData.COL_UI_PRIMARY.g, CardData.COL_UI_PRIMARY.b, open_a), 11)
		# 彩色圆角关键词胶囊行
		var kws_i: Array = inspect_custom_fusion.get("badges", []) if is_custom_omni_panel else CharacterCodex.get_keywords(inspect_visual_id)
		if not kws_i.is_empty():
			var pw := 74.0
			var pgap := 10.0
			var total_pw := float(kws_i.size()) * pw + float(kws_i.size() - 1) * pgap
			var px0 := VIEW_W * 0.5 - total_pw * 0.5
			for ki in range(kws_i.size()):
				var kw := str(kws_i[ki])
				var kc: Color = CardData.BADGE_COLORS.get(kw, CharacterCodex.get_keyword_color(kw))
				var pr := Rect2(px0 + float(ki) * (pw + pgap), panel_r.position.y + 46.0, pw, 22.0)
				TarotRenderer.draw_sleek_pill(self, pr, Color(0.10, 0.075, 0.055, 0.92), Color(kc.r, kc.g, kc.b, 0.88), open_a)
				_txt_center(pr.get_center(), kw, 13, Color(kc.r, kc.g, kc.b, open_a))
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 84.0), stat_str, panel_r.size.x - 64.0, 15, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, open_a), 11)
		var med_line := detail_str if is_custom_omni_panel else ("媒介：%s" % str(codex_d.get("medium", "")))
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 109.0), med_line, panel_r.size.x - 64.0, 12, Color(CardData.COL_UI_MUTED.r, CardData.COL_UI_MUTED.g, CardData.COL_UI_MUTED.b, 0.92 * open_a), 10)
		_draw_engraved_divider(panel_r.position.x + 42.0, panel_r.end.x - 42.0, panel_r.position.y + 124.0, 0.42 * open_a, false)
		var quote_txt := str(codex_d.get("ult_line", "")) if preview_star2 >= 3 else str(codex_d.get("deploy_line", ""))
		TarotRenderer.draw_sleek_pill(self, Rect2(panel_r.position.x + 32.0, panel_r.position.y + 134.0, panel_r.size.x - 64.0, 28.0), Color(0.10, 0.08, 0.055, 0.86), Color(0.62, 0.48, 0.28, 0.58), open_a)
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 148.0), quote_txt, panel_r.size.x - 84.0, 13, Color(0.96, 0.86, 0.62, 0.96 * open_a), 10)
		var body_txt := str(codex_d.get("crown_note", "")) if preview_star2 >= 3 else str(codex_d.get("dossier", ""))
		_draw_wrapped_lines(VIEW_W * 0.5, panel_r.position.y + 178.0, body_txt, 24, 18.0, 13, Color(CardData.COL_UI_TEXT.r, CardData.COL_UI_TEXT.g, CardData.COL_UI_TEXT.b, 0.90 * open_a))
		_txt_center(Vector2(VIEW_W * 0.5, panel_r.end.y - 18.0), "晃动手机或移动鼠标体验 3D 镜面流光 · 点击任意处 / ESC 关闭", 12, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.72 * open_a))
	else:
		var lore_str := str(CardData.CARD_LORE.get(inspect_card_id, ""))
		var panel_r := Rect2(56.0, 810.0, VIEW_W - 112.0, 224.0)
		TarotRenderer.draw_ui_panel(self, panel_r, Color(0.095, 0.075, 0.058, 0.97), Color(0.48, 0.38, 0.24, 0.88), open_a, true)
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 30.0), subtitle_str, panel_r.size.x - 72.0, 15, Color(CardData.COL_UI_PRIMARY.r, CardData.COL_UI_PRIMARY.g, CardData.COL_UI_PRIMARY.b, open_a), 11)
		_draw_engraved_divider(panel_r.position.x + 36.0, panel_r.end.x - 36.0, panel_r.position.y + 50.0, 0.52 * open_a, false)
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 76.0), stat_str, panel_r.size.x - 64.0, 16, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, open_a), 11)
		_txt_fit(Vector2(VIEW_W * 0.5, panel_r.position.y + 110.0), detail_str, panel_r.size.x - 64.0, 14, Color(CardData.COL_UI_MUTED.r, CardData.COL_UI_MUTED.g, CardData.COL_UI_MUTED.b, open_a), 11)
		if lore_str != "":
			_draw_engraved_divider(panel_r.position.x + 76.0, panel_r.end.x - 76.0, panel_r.position.y + 132.0, 0.32 * open_a, false)
			_draw_wrapped_lines(VIEW_W * 0.5, panel_r.position.y + 158.0, "「%s」" % lore_str, 30, 17.0, 13, Color(0.88, 0.78, 0.58, 0.92 * open_a))
		_txt_center(Vector2(VIEW_W * 0.5, panel_r.end.y - 22.0), "晃动手机或移动鼠标体验 3D 视差 · 点击任意处 / ESC 关闭", 12, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.72 * open_a))
	if phase == Phase.PREP and inspect_board_cell.x >= 0 and grid_units.has(inspect_board_cell):
		var rec_star := _unit_star(grid_units[inspect_board_cell])
		var rec_refund := clampi(rec_star, 1, 3)
		TarotRenderer.draw_ornate_button(self, BTN_INSPECT_RECALL, font, "撤回格位 · 返还 +%d 灵气" % rec_refund, 17, "crimson", true, 0.45 if BTN_INSPECT_RECALL.has_point(hover_pos) else 0.12)


# ── 序章入座演出 · 三流派初始契约 · 钟楼藏经阁 ────────────────────────────────
func _enter_world_hub() -> void:
	phase = Phase.WORLD_HUB
	menu_open = false
	confirm_new_game = false
	if sfx != null:
		sfx.play_ui_click()
	queue_redraw()

func _enter_prologue() -> void:
	phase = Phase.PROLOGUE
	prologue_step = 0
	prologue_char_t = 0.0
	if sfx != null:
		sfx.play_ui_click()

func _advance_prologue() -> void:
	var full_line := PROLOGUE_LINES[prologue_step]
	if int(prologue_char_t) < full_line.length():
		prologue_char_t = float(full_line.length())
		return
	prologue_step += 1
	prologue_char_t = 0.0
	if sfx != null:
		sfx.play_ui_click()
	if prologue_step >= PROLOGUE_LINES.size():
		phase = Phase.PACT_PICK
		pact_enter_t = 0.0
		hover_pick_idx = -1
		if sfx != null:
			sfx.play_page_turn(1)

func _draw_wrapped_lines(center_x: float, start_y: float, text_str: String, max_chars: int, line_h: float, font_sz: int, col: Color) -> void:
	var max_w := float(maxi(6, max_chars)) * float(font_sz) * 1.04
	var lines := TarotRenderer.wrap_cn_text(font, text_str, font_sz, max_w)
	for row in range(lines.size()):
		_txt_center(Vector2(center_x, start_y + float(row) * line_h), lines[row], font_sz, col)

func _draw_prologue_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.98, 0.94, 0.88, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.016, 0.38), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)

	# 顶部章节标识与跳过按钮
	_txt_center(Vector2(VIEW_W * 0.5, 92.0), "序 章 · 缄 默 钟 楼", 22, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(184.0, VIEW_W - 184.0, 114.0, 0.55, true)
	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_PROLOGUE_SKIP), font, "跳过序章", 15, "slate", true)

	# 缄默庄家肖像（微浮呼吸 + 烛火晕光）
	var bob := sin(global_time * 1.4) * 5.0
	var port_w := 430.0
	var port_h := 574.0
	var port_r := Rect2((VIEW_W - port_w) * 0.5, 148.0 + bob, port_w, port_h)
	draw_circle(port_r.get_center(), 265.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.10))
	draw_rect(port_r.grow(6.0), Color(0.0, 0.0, 0.0, 0.58), true)
	var dealer_tex := TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if dealer_tex != null:
		draw_texture_rect(dealer_tex, port_r, false)
	TarotRenderer.draw_brass_frame(self, port_r, 3.0, CardData.COL_GOLD_FX, true)

	# 底部庄家羊皮暗绒雕花对白匣
	var box_r := Rect2(54.0, 774.0, VIEW_W - 108.0, 290.0)
	TarotRenderer.draw_ornate_panel(self, box_r, Color(0.14, 0.105, 0.068, 0.96), Color(0.052, 0.038, 0.026, 0.98), CardData.COL_GOLD_FX, true)
	TarotRenderer.draw_inscription_banner(self, Rect2(228.0, 754.0, 264.0, 38.0), Color(1.08, 1.0, 0.9, 1.0), 1.0)
	_txt_center(Vector2(VIEW_W * 0.5, 773.0), "缄 默 庄 家", 18, CardData.COL_GOLD_BRIGHT)

	var full_line := PROLOGUE_LINES[clampi(prologue_step, 0, PROLOGUE_LINES.size() - 1)]
	var vis_len := mini(full_line.length(), int(prologue_char_t))
	var shown := full_line.substr(0, vis_len)
	_draw_wrapped_lines(VIEW_W * 0.5, 856.0, shown, 19, 36.0, 22, CardData.COL_IVORY_LIGHT)

	# 底部菱形星点页码与继续提示
	for k in range(PROLOGUE_LINES.size()):
		var dx := VIEW_W * 0.5 + (float(k) - 1.0) * 26.0
		if k == prologue_step:
			TarotRenderer.draw_diamond(self, Vector2(dx, 996.0), 5.8, CardData.COL_GOLD_BRIGHT)
		else:
			draw_circle(Vector2(dx, 996.0), 3.2, Color(CardData.COL_BRASS.r, CardData.COL_BRASS.g, CardData.COL_BRASS.b, 0.52))
	var hint_a := 0.58 + 0.36 * sin(global_time * 3.6)
	var tip_str := "点击任意处继续 (%d/%d)" % [prologue_step + 1, PROLOGUE_LINES.size()] if prologue_step < PROLOGUE_LINES.size() - 1 else "点击任意处 · 缔结初始契约"
	_txt_center(Vector2(VIEW_W * 0.5, 1034.0), tip_str, 15, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, hint_a))

func _pact_card_rect(idx: int) -> Rect2:
	var cw := 204.0
	var ch := 348.0
	var gap := 18.0
	var total_w := 3.0 * cw + 2.0 * gap
	var sx := (VIEW_W - total_w) * 0.5
	return Rect2(sx + float(idx) * (cw + gap), 388.0, cw, ch)

func _draw_pact_pick_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.98, 0.94, 0.88, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.016, 0.40), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)

	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_ARCHIVE_BACK), font, "返回", 16, "slate", true)
	_txt_center(Vector2(VIEW_W * 0.5, 224.0), "缔 结 初 始 契 约", 38, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(142.0, VIEW_W - 142.0, 260.0, 0.62, true)
	_txt_center(Vector2(VIEW_W * 0.5, 294.0), "择一份流派遗契入座 · 决定开局牌组与传家法器", 17, CardData.COL_IVORY_LIGHT)

	for i in range(CardData.STARTER_PACTS.size()):
		var pk: Dictionary = CardData.STARTER_PACTS[i]
		var rect := _pact_card_rect(i)
		var enter_u := clampf((pact_enter_t - float(i) * 0.14) / 0.52, 0.0, 1.0)
		var enter_e := 1.0 - pow(1.0 - enter_u, 3.0)
		var is_hov := (i == hover_pick_idx)
		rect.position.y += lerpf(46.0, 0.0, enter_e)
		if is_hov:
			rect.position.y -= 16.0
		var bob := sin(global_time * 2.2 + float(i) * 1.1) * 3.5
		if grimoire_fx != null and enter_e > 0.15:
			grimoire_fx.draw_pact_aura(self, rect.get_center(), str(pk["id"]), global_time, is_hov)
		var ftex := TarotRenderer.get_tex(str(pk["frame"]))
		var frect := rect.grow_individual(10.0, 14.0, 10.0, 10.0)
		if is_hov:
			draw_circle(rect.get_center(), rect.size.x * 0.68, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.16))
		if ftex != null:
			var sh := frect
			sh.position += Vector2(0.0, 8.0)
			draw_texture_rect(ftex, sh, false, Color(0.0, 0.0, 0.0, 0.56))
			draw_texture_rect(ftex, frect, false, Color(1.08, 1.06, 1.02, 1.0) if is_hov else Color.WHITE)
		else:
			draw_rect(rect, Color("1A1612"), true)
			TarotRenderer.draw_brass_frame(self, rect, 2.4, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_BRASS, is_hov)

		# 流派主视觉（破框神兽或暗牌彩绘）
		var hero_id := str(pk["hero"])
		var ic_pos := Vector2(rect.get_center().x, rect.position.y + 126.0 + bob)
		draw_circle(ic_pos, 58.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.18 if is_hov else 0.09))
		if hero_id == "eclipse_mirror":
			var ctex := TarotRenderer.get_tex("res://assets/cards/eclipse_mirror.png")
			if ctex != null:
				var ar := Rect2(rect.position.x + 32.0, rect.position.y + 52.0 + bob * 0.5, rect.size.x - 64.0, 142.0)
				draw_texture_rect(ctex, ar, false)
				draw_rect(ar, CardData.COL_WAX_LIGHT, false, 1.6)
		else:
			TarotRenderer.draw_guardian(self, ic_pos, hero_id, 2, 0.0, 0.0, 134.0, 0.0, Vector2.ZERO)

		# 契约名与流派标签
		var ban := Rect2(rect.position.x + 16.0, rect.end.y - 126.0, rect.size.x - 32.0, 30.0)
		draw_rect(ban, Color(0.08, 0.06, 0.045, 0.92), true)
		draw_line(ban.position, Vector2(ban.end.x, ban.position.y), CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_BRASS_LIGHT, 1.2)
		draw_line(Vector2(ban.position.x, ban.end.y), ban.end, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_BRASS_LIGHT, 1.2)
		TarotRenderer.draw_text_fit(self, font, ban.get_center(), str(pk["name"]), ban.size.x - 14.0, 19, CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_IVORY_LIGHT, 12, 0.7)

		var rdata: Dictionary = CardData.RELICS[str(pk["relic"])]
		TarotRenderer.draw_text_fit(self, font, Vector2(rect.get_center().x, rect.end.y - 76.0), "法器 · " + str(rdata["name"]), rect.size.x - 26.0, 13, CardData.COL_GOLD_FX, 10, 0.5)
		TarotRenderer.draw_text_fit(self, font, Vector2(rect.get_center().x, rect.end.y - 50.0), str(pk["tag"]), rect.size.x - 24.0, 11, CardData.COL_UI_TEXT, 10, 0.4)
		TarotRenderer.draw_text_fit(self, font, Vector2(rect.get_center().x, rect.end.y - 24.0), str(pk["motto"]), rect.size.x - 24.0, 10, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.92), 9, 0.3)

	_txt_center(Vector2(VIEW_W * 0.5, 816.0), "点击任意契约落座开局 · 第一幕「灰烬回廊」即将开启", 16, Color(CardData.COL_IVORY.r, CardData.COL_IVORY.g, CardData.COL_IVORY.b, 0.82))

func _archive_tab_rect(idx: int) -> Rect2:
	var tw := 124.0
	var gap := 8.0
	var total_w := 5.0 * tw + 4.0 * gap
	var sx := (VIEW_W - total_w) * 0.5
	return Rect2(sx + float(idx) * (tw + gap), 152.0, tw, 42.0)

func _get_archive_items() -> Array[String]:
	var out: Array[String] = []
	if archive_tab == 4:
		for f: Dictionary in CardData.FUSIONS:
			out.append(str(f.get("a", "")) + "+" + str(f.get("b", "")) + "+" + str(f.get("result", "")))
		return out
	if archive_tab == 3:
		for rk in CardData.RELICS.keys():
			out.append(str(rk))
		return out
	var target_t := CardData.CardType.UNIT
	if archive_tab == 1:
		target_t = CardData.CardType.TRAP
	elif archive_tab == 2:
		target_t = CardData.CardType.SPELL
	for ck in CardData.CARDS.keys():
		var c_t := int(CardData.CARDS[ck]["type"])
		if c_t == target_t:
			out.append(str(ck))
	# The five existing 2★ fusion guardians also have a 3★ crown form. They
	# share the same card IDs and mechanics, so the archive exposes those
	# already-supported crown previews without adding new units or balance data.
	if archive_tab == 0:
		for crown_id in ["storm_eagle", "colossus", "prophet", "plague_hydra", "obsidian_seraph"]:
			out.append(crown_id + "#3")
	return out

func _archive_item_base_id(item_id: String) -> String:
	return item_id.trim_suffix("#3")

func _archive_cell_rect(idx: int) -> Rect2:
	var cols := 2
	var cw := 236.0
	var ch := 344.0
	var gx := 20.0
	var gy := 18.0
	var total_w := float(cols) * cw + float(cols - 1) * gx
	var sx := (VIEW_W - total_w) * 0.5
	var sy := 226.0
	var col := idx % cols
	var row := idx / cols
	return Rect2(sx + float(col) * (cw + gx), sy + float(row) * (ch + gy), cw, ch)

func _archive_reveal_ease(local_i: int) -> float:
	var rev_u := clampf((archive_reveal_t - float(local_i) * 0.09) / 0.42, 0.0, 1.0)
	return 1.0 - pow(1.0 - rev_u, 3.0)

func _archive_card_rect(local_i: int, include_hover_lift: bool = false) -> Rect2:
	var rect := _archive_cell_rect(local_i)
	var rev_e := _archive_reveal_ease(local_i)
	rect.position.y += lerpf(24.0, 0.0, rev_e)
	if include_hover_lift and local_i == archive_hover_idx:
		rect.position.y -= 8.0
	return rect

func _archive_card_hit_rect(local_i: int) -> Rect2:
	# The hit target follows the animated card and keeps a small thumb-safe
	# cushion around the paper edge during the 24 px reveal lift.
	return _archive_card_rect(local_i).grow_individual(10.0, 12.0, 10.0, 12.0)

func _draw_archive_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.94, 0.90, 0.84, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.020, 0.016, 0.44), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time)

	TarotRenderer.draw_ornate_button(self, _top_safe_rect(BTN_ARCHIVE_BACK), font, "返回", 16, "slate", true)
	_txt_center(Vector2(VIEW_W * 0.5, 88.0), "缄 默 法 典", 32, CardData.COL_GOLD_BRIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 120.0), "ARCHIVE  /  FUSION INDEX", 11, CardData.COL_BRASS_LIGHT)
	_txt_center(Vector2(VIEW_W * 0.5, 138.0), "拖动页面翻卷 · 点击卡牌进入鉴赏", 13, CardData.COL_UI_TEXT)

	var tab_names := ["守卫", "暗牌", "术法", "法器", "融合律令"]
	var tab_strip := Rect2(48.0, 150.0, VIEW_W - 96.0, 48.0)
	TarotRenderer.draw_ui_panel(self, tab_strip, Color(0.045, 0.055, 0.070, 0.92), Color(0.20, 0.24, 0.30, 0.88), 0.96, false)
	for t_i in range(5):
		var tab_rect := _archive_tab_rect(t_i).grow_individual(0.0, -4.0, 0.0, -4.0)
		var tab_active := archive_tab == t_i
		var tab_bg := Color(0.16, 0.19, 0.24, 0.96) if tab_active else Color(0.07, 0.085, 0.11, 0.62)
		var tab_rim := CardData.COL_GOLD_BRIGHT if tab_active else Color(0.30, 0.34, 0.40, 0.62)
		TarotRenderer.draw_sleek_pill(self, tab_rect, tab_bg, tab_rim, 1.0)
		if tab_active:
			draw_line(Vector2(tab_rect.position.x + 18.0, tab_rect.end.y - 2.0), Vector2(tab_rect.end.x - 18.0, tab_rect.end.y - 2.0), CardData.COL_GOLD_BRIGHT, 2.0)
		_txt_fit(tab_rect.get_center(), tab_names[t_i], tab_rect.size.x - 10.0, 15 if tab_active else 14, CardData.COL_UI_PRIMARY if tab_active else CardData.COL_UI_MUTED, 11)

	var items := _get_archive_items()
	var page_count := maxi(1, int(ceil(float(items.size()) / 4.0)))
	archive_page = clampi(archive_page, 0, page_count - 1)
	var page_start := archive_page * 4
	var page_end := mini(items.size(), page_start + 4)
	if grimoire_fx != null:
		grimoire_fx.draw_grimoire_binding(self, ARCHIVE_BOOK_RECT, archive_page, page_count, global_time, true)
	for i in range(page_start, page_end):
		var local_i := i - page_start
		var rev_u := clampf((archive_reveal_t - float(local_i) * 0.09) / 0.42, 0.0, 1.0)
		var rev_e := _archive_reveal_ease(local_i)
		# Cards enter as a restrained paper lift. The old reveal only moved the
		# cards vertically, which made a page turn feel like a hard redraw.
		var card_alpha := clampf(rev_u * 1.35, 0.0, 1.0)
		var reveal_scale := lerpf(0.965, 1.0, rev_e) + sin(rev_e * PI) * 0.018
		var is_hov := (local_i == archive_hover_idx)
		var rect := _archive_card_rect(local_i, is_hov)
		# Keep the transform local to each card so the book frame and page chrome
		# remain stable while the new page settles in.
		draw_set_transform(rect.get_center() - rect.get_center() * reveal_scale, 0.0, Vector2(reveal_scale, reveal_scale))
		if archive_tab == 4:
			var parts := items[i].split("+")
			var box := rect.grow(-12.0)
			draw_rect(box, Color(0.08, 0.065, 0.05, 0.96 * card_alpha), true)
			TarotRenderer.draw_brass_frame(self, box, 2.2, Color((CardData.COL_GOLD_BRIGHT if is_hov else CardData.COL_BRASS), card_alpha), is_hov)
			if parts.size() >= 3:
				var a_id := str(parts[0])
				var b_id := str(parts[1])
				var r_id := str(parts[2])
				var source_y := box.position.y + 72.0
				TarotRenderer.draw_guardian(self, Vector2(box.get_center().x - 46.0, source_y), a_id, 1, 0.0, 0.0, 62.0)
				TarotRenderer.draw_guardian(self, Vector2(box.get_center().x + 46.0, source_y), b_id, 1, 0.0, 0.0, 62.0)
				_txt_center(Vector2(box.get_center().x, source_y + 8.0), "+", 18, CardData.COL_UI_PRIMARY)
				TarotRenderer.draw_guardian(self, Vector2(box.get_center().x, box.position.y + 152.0), r_id, 2, 0.0, 0.0, 88.0, 0.0, Vector2.ZERO)
				_txt_center(Vector2(box.get_center().x, box.position.y + 206.0), "融合律令", 16, Color(CardData.COL_UI_PRIMARY, card_alpha))
				_txt_fit(Vector2(box.get_center().x, box.position.y + 238.0), "%s + %s" % [CardData.CARDS[a_id]["name"], CardData.CARDS[b_id]["name"]], box.size.x - 22.0, 13, Color(CardData.COL_UI_TEXT, card_alpha), 10)
				_txt_fit(Vector2(box.get_center().x, box.position.y + 270.0), "→ %s" % CardData.CARDS[r_id]["name"], box.size.x - 22.0, 17, Color(CardData.COL_UI_PRIMARY, card_alpha), 11)
				_txt_fit(Vector2(box.get_center().x, box.position.y + 306.0), "点击结果卡进行鉴赏", box.size.x - 22.0, 12, Color(CardData.COL_UI_MUTED, card_alpha), 10)
		elif archive_tab == 3:
			var rid := items[i]
			var rdata: Dictionary = CardData.RELICS[rid]
			var relic_fill := Color(0.075, 0.105, 0.14, 0.98) if is_hov else Color(0.045, 0.065, 0.092, 0.96)
			var relic_rim := CardData.COL_GOLD_BRIGHT if is_hov else Color(0.28, 0.36, 0.45, 0.92)
			TarotRenderer.draw_ui_panel(self, rect, relic_fill, Color(relic_rim.r, relic_rim.g, relic_rim.b, card_alpha), card_alpha, true)
			var accent_band := Rect2(rect.position.x + 2.0, rect.position.y + 2.0, rect.size.x - 4.0, 7.0)
			draw_rect(accent_band, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, 0.24 * card_alpha), true)
			var icon_center := Vector2(rect.get_center().x, rect.position.y + 96.0)
			draw_circle(icon_center, 64.0, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, (0.10 if not is_hov else 0.18) * card_alpha))
			draw_arc(icon_center, 58.0 + sin(global_time * 2.4) * 2.0, -PI * 0.5, PI * 1.5, 32, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, (0.36 if not is_hov else 0.72) * card_alpha), 1.6)
			TarotRenderer.draw_relic_icon(self, icon_center, 40.0, rdata["symbol"], true, true)
			var type_pill := Rect2(rect.position.x + 18.0, rect.position.y + 174.0, rect.size.x - 36.0, 24.0)
			TarotRenderer.draw_sleek_pill(self, type_pill, Color(0.08, 0.12, 0.16, 0.90), Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, 0.52 * card_alpha), card_alpha)
			_txt_center(type_pill.get_center(), "法器 · 永久规则", 12, Color(CardData.COL_UI_CYAN.r, CardData.COL_UI_CYAN.g, CardData.COL_UI_CYAN.b, card_alpha))
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 54.0), str(rdata["name"]), rect.size.x - 24.0, 16, Color((CardData.COL_UI_PRIMARY if is_hov else CardData.COL_UI_TEXT), card_alpha), 11)
			_txt_fit(Vector2(rect.get_center().x, rect.end.y - 26.0), str(rdata["short"]), rect.size.x - 22.0, 11, Color(CardData.COL_UI_MUTED, card_alpha), 10)
		else:
			var visual_id := _archive_item_base_id(str(items[i]))
			_draw_card_visual(visual_id, rect, is_hov, card_alpha, false, false, false, true, false)
			if str(items[i]).ends_with("#3"):
				var crown_tag := Rect2(rect.position.x + 18.0, rect.end.y - 54.0, rect.size.x - 36.0, 30.0)
				TarotRenderer.draw_text_outlined(self, font, crown_tag.get_center(), "冠 位 形 态 · ★★★", 16, Color(CardData.COL_GOLD_BRIGHT, card_alpha), Color(0.03, 0.02, 0.01, 0.95 * card_alpha), 1.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if grimoire_fx != null:
		grimoire_fx.draw_page_flip_fx(self, ARCHIVE_BOOK_RECT)
		if archive_touch_active and archive_drag_progress != 0.0:
			grimoire_fx.draw_page_drag_preview(self, ARCHIVE_BOOK_RECT, archive_drag_progress, CardData.COL_GOLD_BRIGHT)
	var page_chip := Rect2(250.0, 1050.0, 220.0, 34.0)
	TarotRenderer.draw_sleek_pill(self, page_chip, Color(0.095, 0.075, 0.058, 0.92), Color(0.56, 0.44, 0.28, 0.76), 1.0)
	_txt_center(page_chip.get_center(), "第 %d / %d 页" % [archive_page + 1, page_count], 14, CardData.COL_UI_PRIMARY)
	TarotRenderer.draw_ornate_button(self, BTN_ARCHIVE_PREV, font, "‹ 上一页", 16, "gold" if archive_page > 0 else "slate", archive_page > 0)
	TarotRenderer.draw_ornate_button(self, BTN_ARCHIVE_NEXT, font, "下一页 ›", 16, "gold" if archive_page < page_count - 1 else "slate", archive_page < page_count - 1)


# ── 阶段二 & 三：三幕转场、Boss 独白、庄家奇遇、星屑工坊与真结局演出 ──────────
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
		chapter_char_t = 0.0
		phase = Phase.CHAPTER_CARD
		if sfx != null:
			sfx.play_ui_click()
		_save_run_checkpoint()
		return
	if CardData.BOSS_INTRO_STORY.has(wave):
		var bi: Dictionary = CardData.BOSS_INTRO_STORY[wave]
		chapter_act = "守 关 妖 王 预 警"
		chapter_title = str(bi["boss"])
		chapter_sub = "第 %d 波 · 缄默庄家的低语" % wave
		chapter_quote = str(bi["quote"])
		chapter_is_boss = true
		chapter_char_t = 0.0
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
	return Rect2(74.0, 692.0 + float(idx) * 108.0, VIEW_W - 148.0, 92.0)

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
				msg = "天平倾覆！夺得上古法器【%s】" % CardData.RELICS[won]["name"]
			else:
				stardust += 180
				msg = "法器已满，天平回赠 180 星屑"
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
	var cw := 206.0
	var ch := 302.0
	var gap := 12.0
	var sx := (VIEW_W - (3.0 * cw + 2.0 * gap)) * 0.5
	return Rect2(sx + float(idx) * (cw + gap), 420.0, cw, ch)

func _draw_chapter_card_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.018, 0.015, 0.88), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave)
	var panel := Rect2(56.0, 210.0, VIEW_W - 112.0, 820.0)
	TarotRenderer.draw_ui_panel(self, panel, Color("24191C") if chapter_is_boss else CardData.COL_UI_SURFACE, CardData.COL_UI_DANGER if chapter_is_boss else CardData.COL_BRASS, 0.98, true)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W * 0.5, panel.position.y), 14.0)
	_txt_fit(Vector2(VIEW_W * 0.5, 286.0), chapter_act, 430.0, 17, CardData.COL_UI_DANGER if chapter_is_boss else CardData.COL_UI_PRIMARY, 12)
	_txt_fit(Vector2(VIEW_W * 0.5, 344.0), chapter_title, 520.0, 32, CardData.COL_UI_PRIMARY, 18)
	_txt_fit(Vector2(VIEW_W * 0.5, 388.0), chapter_sub, 460.0, 14, CardData.COL_UI_MUTED, 11)
	_draw_engraved_divider(126.0, VIEW_W - 126.0, 418.0, 0.65, true)

	var dealer_tex := TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if dealer_tex != null:
		var pr := Rect2(VIEW_W * 0.5 - 124.0, 444.0 + sin(global_time * 1.5) * 4.0, 248.0, 326.0)
		draw_circle(pr.get_center(), 175.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.10))
		draw_texture_rect(dealer_tex, pr, false)
		TarotRenderer.draw_brass_frame(self, pr, 2.2, CardData.COL_GOLD_FX, true)

	var vis_n := mini(chapter_quote.length(), int(chapter_char_t))
	_draw_wrapped_lines(VIEW_W * 0.5, 826.0, chapter_quote.substr(0, vis_n), 22, 30.0, 18, CardData.COL_UI_TEXT)
	var ha := 0.55 + 0.40 * sin(global_time * 4.0)
	_txt_fit(Vector2(VIEW_W * 0.5, 984.0), "点击任意处 · 步入第 %d 波" % wave, 360.0, 15, Color(CardData.COL_UI_PRIMARY.r, CardData.COL_UI_PRIMARY.g, CardData.COL_UI_PRIMARY.b, ha), 11)

func _draw_event_node_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.016, 0.013, 0.88), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave)
	var panel := Rect2(40.0, 118.0, VIEW_W - 80.0, 944.0)
	TarotRenderer.draw_ui_panel(self, panel, CardData.COL_UI_SURFACE, CardData.COL_BRASS, 0.98, true)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W * 0.5, panel.position.y), 14.0)
	_txt_fit(Vector2(VIEW_W * 0.5, 165.0), "钟楼星图 · 庄家奇遇", 360.0, 15, CardData.COL_UI_MUTED, 11)
	_txt_fit(Vector2(VIEW_W * 0.5, 218.0), "《%s》" % str(current_event.get("title", "未知奇遇")), 520.0, 28, CardData.COL_UI_PRIMARY, 17)
	_draw_engraved_divider(112.0, VIEW_W - 112.0, 250.0, 0.60, true)

	var dealer_tex := TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if dealer_tex != null:
		var pr := Rect2(VIEW_W * 0.5 - 104.0, 272.0 + sin(global_time * 1.6) * 3.0, 208.0, 268.0)
		draw_circle(pr.get_center(), 156.0, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, 0.11))
		draw_arc(pr.get_center(), 152.0, global_time * 0.25, global_time * 0.25 + TAU * 0.78, 44, Color(CardData.COL_BRASS_LIGHT.r, CardData.COL_BRASS_LIGHT.g, CardData.COL_BRASS_LIGHT.b, 0.26), 1.4)
		draw_texture_rect(dealer_tex, pr, false)
		TarotRenderer.draw_brass_frame(self, pr, 2.2, CardData.COL_GOLD_FX, true)

	_draw_wrapped_lines(VIEW_W * 0.5, 586.0, str(current_event.get("desc", "")), 24, 27.0, 16, CardData.COL_UI_TEXT)

	var choices: Array = current_event.get("choices", [])
	var choice_badges: Array[String] = ["I", "II", "III"]
	var choice_accents: Array[Color] = [CardData.COL_WAX_LIGHT, CardData.COL_GOLD_BRIGHT, CardData.COL_BRASS_LIGHT]
	for ci in range(choices.size()):
		var r := _event_choice_rect(ci)
		var is_h := r.has_point(hover_pos)
		var b_txt: String = choice_badges[mini(ci, choice_badges.size() - 1)]
		var acc_c: Color = choice_accents[mini(ci, choice_accents.size() - 1)]
		TarotRenderer.draw_choice_card(self, font, r, b_txt, str(choices[ci]["label"]), str(choices[ci]["sub"]), is_h, acc_c, false)

func _draw_workshop_overlay() -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.016, 0.013, 0.88), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, wave)
	var panel := Rect2(26.0, 144.0, VIEW_W - 52.0, 892.0)
	TarotRenderer.draw_ui_panel(self, panel, CardData.COL_UI_SURFACE, CardData.COL_BRASS, 0.98, true)
	TarotRenderer.draw_wax_seal(self, Vector2(VIEW_W * 0.5, panel.position.y), 14.0)
	_txt_center(Vector2(VIEW_W * 0.5, 198.0), "星屑工坊", 30, CardData.COL_UI_PRIMARY)
	_txt_fit(Vector2(VIEW_W * 0.5, 228.0), "调整构筑 · 保留 10 波主线", 360.0, 13, CardData.COL_UI_MUTED, 11)
	var deck_total := hand.size() + draw_pile.size() + discard_pile.size()
	TarotRenderer.draw_ui_panel(self, Rect2(112.0, 252.0, 496.0, 34.0), CardData.COL_UI_SURFACE_ALT, CardData.COL_BRASS_DARK, 0.96, false)
	_txt_fit(Vector2(VIEW_W * 0.5, 269.0), "星屑 %d   ·   道心 %d/%d   ·   牌库 %d 张" % [stardust, hp, MAX_HP, deck_total], 470.0, 14, CardData.COL_UI_TEXT, 11)
	_draw_engraved_divider(82.0, VIEW_W - 82.0, 280.0, 0.52, true)
	_txt_fit(Vector2(262.0, 315.0), "旧书商秘藏残页", 260.0, 15, CardData.COL_UI_TEXT, 12)
	_txt_fit(Vector2(262.0, 339.0), "点击卡牌收归牌库", 220.0, 12, CardData.COL_UI_MUTED, 10)
	TarotRenderer.draw_ornate_button(self, BTN_WORKSHOP_REROLL, font, "已刷新" if workshop_rerolled else "刷新货架 (25星屑)", 14, "slate" if workshop_rerolled else ("gold" if stardust >= 25 else "slate"), not workshop_rerolled and stardust >= 25)

	# 商铺货架柔光衬底
	var shelf_bg := Rect2(38.0, 378.0, VIEW_W - 76.0, 404.0)
	TarotRenderer.draw_ui_panel(self, shelf_bg, CardData.COL_UI_SURFACE_ALT, CardData.COL_BRASS_DARK, 0.94, false)
	for wi in range(workshop_cards.size()):
		var cr := _workshop_card_rect(wi)
		var cid := workshop_cards[wi]
		if workshop_bought[wi]:
			TarotRenderer.draw_ui_panel(self, cr, Color("18120E"), CardData.COL_BRASS_DARK, 0.82, false)
			TarotRenderer.draw_wax_seal(self, cr.get_center() + Vector2(0.0, -18.0), 18.0)
			_txt_center(cr.get_center() + Vector2(0.0, 22.0), "已 收 归", 18, CardData.COL_BRASS_LIGHT)
			TarotRenderer.draw_shelf_pedestal(self, font, cr, "60 星屑", false, true)
		else:
			_draw_card_transformed(cid, cr.get_center(), 0.0, cr.size.x / HAND_CARD_W, 1.0, 0.0, cr.has_point(hover_pos), 1.0, false, false, false, stardust >= 60, false, CardData.COL_GOLD_BRIGHT)
			TarotRenderer.draw_shelf_pedestal(self, font, cr, "60 星屑", stardust >= 60, false)

	TarotRenderer.draw_ornate_button(self, BTN_WORKSHOP_PURGE, font, "已焚毁" if workshop_purged else "焚毁废牌(50)", 15, "slate" if workshop_purged else "crimson", not workshop_purged)
	TarotRenderer.draw_ornate_button(self, BTN_WORKSHOP_UPGRADE, font, "已铭刻" if workshop_upgraded else "鎏金升级+(55)", 15, "slate" if workshop_upgraded else "gold", not workshop_upgraded)
	TarotRenderer.draw_ornate_button(self, BTN_WORKSHOP_HEAL, font, "已祈愿" if workshop_healed else "回道心500(40)", 15, "slate" if workshop_healed else "gold", not workshop_healed)
	TarotRenderer.draw_ornate_button(self, Rect2(200.0, 932.0, 320.0, 62.0), font, "离开工坊 · 迎战第 %d 波" % wave, 18, "gold", true)

func _draw_true_ending_overlay() -> void:
	var tbg := TarotRenderer.get_tex("res://assets/ui/title_bg.png")
	if tbg != null:
		draw_texture_rect(tbg, Rect2(0, 0, VIEW_W, VIEW_H), false, Color(0.96, 0.90, 0.84, 1.0))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.025, 0.018, 0.014, 0.42), true)
	if vfx != null:
		vfx.draw_background_fx(self, VIEW_W, VIEW_H, global_time, 10)
	_txt_center(Vector2(VIEW_W * 0.5, 96.0), "终 局 · 碎 裂 的 日 蚀 面 具", 24, CardData.COL_GOLD_BRIGHT)
	_draw_engraved_divider(150.0, VIEW_W - 150.0, 124.0, 0.65, true)

	var bob := sin(global_time * 1.4) * 5.0
	var port_r := Rect2(VIEW_W * 0.5 - 205.0, 154.0 + bob, 410.0, 548.0)
	var dealer_tex := TarotRenderer.get_tex("res://assets/ui/dealer_portrait.png")
	if dealer_tex != null:
		draw_texture_rect(dealer_tex, port_r, false)
	if ending_step >= 1:
		var glow_a := 0.65 + 0.35 * sin(global_time * 5.0)
		draw_line(port_r.get_center() + Vector2(-18.0, -96.0), port_r.get_center() + Vector2(28.0, -52.0), Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, glow_a), 3.4)
		draw_circle(port_r.get_center() + Vector2(8.0, -72.0), 16.0, Color(CardData.COL_GOLD_BRIGHT.r, CardData.COL_GOLD_BRIGHT.g, CardData.COL_GOLD_BRIGHT.b, 0.25 * glow_a))
	TarotRenderer.draw_brass_frame(self, port_r, 3.0, CardData.COL_GOLD_BRIGHT, true)

	var box_r := Rect2(54.0, 756.0, VIEW_W - 108.0, 310.0)
	TarotRenderer.draw_ornate_panel(self, box_r, Color(0.14, 0.102, 0.066, 0.96), Color(0.050, 0.036, 0.024, 0.98), CardData.COL_GOLD_FX, true)
	TarotRenderer.draw_inscription_banner(self, Rect2(228.0, 738.0, 264.0, 38.0), Color(1.08, 1.0, 0.9, 1.0), 1.0)
	_txt_center(Vector2(VIEW_W * 0.5, 756.0), "缄 默 庄 家" if ending_step >= 2 else "钟 楼 终 幕", 18, CardData.COL_GOLD_BRIGHT)

	var fl := CardData.TRUE_ENDING_LINES[clampi(ending_step, 0, CardData.TRUE_ENDING_LINES.size() - 1)]
	_draw_wrapped_lines(VIEW_W * 0.5, 838.0, fl.substr(0, mini(fl.length(), int(ending_char_t))), 19, 36.0, 21, CardData.COL_IVORY_LIGHT)
	var ha := 0.58 + 0.36 * sin(global_time * 3.8)
	var tip := "点击继续 (%d/%d)" % [ending_step + 1, CardData.TRUE_ENDING_LINES.size()] if ending_step < CardData.TRUE_ENDING_LINES.size() - 1 else "点击查看通关结算与蚀日灾厄"
	_txt_center(Vector2(VIEW_W * 0.5, 1028.0), tip, 15, Color(CardData.COL_GOLD_FX.r, CardData.COL_GOLD_FX.g, CardData.COL_GOLD_FX.b, ha))
