class_name TarotSfx
extends Node

const SAMPLE_RATE := 44100
const AMBIENT_RATE := 22050
const POOL_SIZE := 8
# D minor pentatonic ladder used by Chain x1..x6. Keeping the notes explicit
# makes the musical contract readable and avoids drift from equal-temperament
# ratio rounding on different audio backends.
const CHAIN_NOTES: Array[float] = [293.66, 349.23, 392.0, 440.0, 523.25, 587.33] # D4/F4/G4/A4/C5/D5

var muted: bool = false
## Haptics are an independent accessibility preference. They default to on for
## existing installs and can be restored from the meta save by the main scene.
var haptics_enabled: bool = true
var _players: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _bgm_player: AudioStreamPlayer = null
var _bgm_alt_player: AudioStreamPlayer = null
var _bgm_stream: AudioStream = null
var _headless: bool = false
var _cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _last_attack_ms: int = 0
var _last_kill_ms: int = 0
var _last_tick_ms: int = 0
var _last_deny_ms: int = 0
var _deny_haptic2_t: float = 0.0
const HAPTIC_THROTTLE_MS := 80
var _haptic_source_last_ms: Dictionary = {}
var _haptic_last_global_ms: int = -1000
var _haptic_last_global_prio: int = 0
var _bronze_seal_players: Array[AudioStreamPlayer] = []
var _ambient_state: String = "sanctum"
var _ambient_requested: String = "sanctum"
var _ambient_blending_to: String = "sanctum"
var _ambient_blend: float = 1.0
var _ambient_clock: float = 0.0
const AMBIENT_BLEND_SECONDS := 1.15
const BGM_VOLUME_DB := -11.5
const BGM_FALLBACK_DB := -21.0
const BGM_PATHS := {
	"sanctum": "res://assets/audio/bgm_sanctum.ogg",
	"battle": "res://assets/audio/bgm_battle.ogg",
	"boss": "res://assets/audio/bgm_boss.ogg",
	"race": "res://assets/audio/bgm_race.ogg",
}

func _ready() -> void:
	_rng.seed = 20261224
	_headless = DisplayServer.get_name() == "headless"
	if _headless:
		return
	for _i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.volume_db = -3.0
		add_child(p)
		_players.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = BGM_VOLUME_DB
	add_child(_bgm_player)
	_bgm_alt_player = AudioStreamPlayer.new()
	_bgm_alt_player.volume_db = -60.0
	add_child(_bgm_alt_player)
	_pregenerate_all()
	_bgm_stream = _get_environment_loop(_ambient_state)
	_bgm_player.stream = _bgm_stream
	_bgm_player.volume_db = _target_bgm_db(_bgm_stream)
	if not muted and _bgm_stream != null:
		_bgm_player.play()

func _target_bgm_db(stream: AudioStream) -> float:
	if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		return BGM_VOLUME_DB
	return BGM_FALLBACK_DB

func _process(delta: float) -> void:
	if _headless:
		return
	var real_delta := clampf(delta / maxf(Engine.time_scale, 0.01), 0.0, 0.05)
	if _deny_haptic2_t > 0.0:
		_deny_haptic2_t = maxf(0.0, _deny_haptic2_t - real_delta)
		if _deny_haptic2_t <= 0.0:
			haptic(10, 0.45, "deny_echo", 2)
	_update_environment_from_parent()
	if _ambient_blend >= 1.0 or _bgm_alt_player == null:
		return
	_ambient_blend = minf(1.0, _ambient_blend + real_delta / AMBIENT_BLEND_SECONDS)
	var eased := _ambient_blend * _ambient_blend * (3.0 - 2.0 * _ambient_blend)
	var from_db := _target_bgm_db(_bgm_player.stream)
	var to_db := _target_bgm_db(_bgm_alt_player.stream)
	_bgm_player.volume_db = lerpf(from_db, -60.0, eased)
	_bgm_alt_player.volume_db = lerpf(-60.0, to_db, eased)
	if _ambient_blend >= 1.0:
		_bgm_player.stop()
		var old_player := _bgm_player
		_bgm_player = _bgm_alt_player
		_bgm_alt_player = old_player
		_bgm_stream = _bgm_player.stream
		_ambient_state = _ambient_blending_to
		_bgm_alt_player.volume_db = -60.0
		if _ambient_requested != _ambient_state:
			set_environment_state(_ambient_requested)

func _update_environment_from_parent() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var phase_value: Variant = parent.get("phase")
	var wave_value: Variant = parent.get("wave")
	var phase_num := int(phase_value) if phase_value != null else -1
	var wave_num := int(wave_value) if wave_value != null else 1
	var wanted := "sanctum"
	if phase_num == 16:
		wanted = "race"
	elif phase_num == 8:
		wanted = "boss" if [3, 5, 8, 10].has(wave_num) else "battle"
	set_environment_state(wanted)

func _load_bgm_file(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var res := load(path)
	if res is AudioStreamOggVorbis:
		(res as AudioStreamOggVorbis).loop = true
		return res
	if res is AudioStreamMP3:
		(res as AudioStreamMP3).loop = true
		return res
	if res is AudioStream:
		return res as AudioStream
	return null

func _get_environment_loop(state: String) -> AudioStream:
	var wanted := state if BGM_PATHS.has(state) else "sanctum"
	var key := "env_" + wanted
	if _cache.has(key):
		return _cache[key]
	var stream := _load_bgm_file(String(BGM_PATHS[wanted]))
	if stream == null and wanted != "sanctum":
		# If dedicated battle/boss/race track is not yet added, keep the sanctum soundtrack playing continuously
		stream = _load_bgm_file(String(BGM_PATHS["sanctum"]))
	if stream == null:
		var fallback_state := "boss" if wanted == "boss" else ("battle" if wanted == "battle" else "prep")
		stream = _gen_environment_loop(fallback_state)
	_cache[key] = stream
	return stream

func set_environment_state(state: String) -> void:
	var wanted := state if BGM_PATHS.has(state) else "sanctum"
	_ambient_requested = wanted
	if _headless or wanted == _ambient_state or _ambient_blend < 1.0:
		return
	var stream := _get_environment_loop(wanted)
	if stream == null or _bgm_alt_player == null:
		return
	if stream == _bgm_stream:
		_ambient_state = wanted
		return
	_bgm_alt_player.stop()
	_bgm_alt_player.stream = stream
	_bgm_alt_player.volume_db = -60.0
	if not muted:
		_bgm_alt_player.play()
	_ambient_blending_to = wanted
	_ambient_blend = 0.0

func _exit_tree() -> void:
	if _bgm_player != null:
		if _bgm_player.playing:
			_bgm_player.stop()
		_bgm_player.stream = null
		_bgm_player = null
	if _bgm_alt_player != null:
		if _bgm_alt_player.playing:
			_bgm_alt_player.stop()
		_bgm_alt_player.stream = null
		_bgm_alt_player = null
	for p: AudioStreamPlayer in _players:
		if p != null:
			if p.playing:
				p.stop()
			p.stream = null
	_players.clear()
	_bgm_stream = null
	_cache.clear()

func _load_sfx_or_fallback(key: String, fallback: Callable) -> AudioStream:
	var path := "res://assets/audio/sfx/%s.wav" % key
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is AudioStream:
			return res as AudioStream
	return fallback.call()

func _pregenerate_all() -> void:
	_cache["unit_place"] = _load_sfx_or_fallback("unit_place", _gen_unit_place)
	_cache["trap_place"] = _load_sfx_or_fallback("trap_place", _gen_trap_place)
	_cache["fusion"] = _load_sfx_or_fallback("fusion", _gen_fusion)
	_cache["core_hit"] = _load_sfx_or_fallback("core_hit", _gen_core_hit)
	_cache["ui_click"] = _load_sfx_or_fallback("ui_click", _gen_ui_click)
	_cache["attack"] = _load_sfx_or_fallback("attack", _gen_attack)
	_cache["attack_ice"] = _load_sfx_or_fallback("attack_ice", _gen_attack_ice)
	_cache["attack_lightning"] = _load_sfx_or_fallback("attack_lightning", _gen_attack_lightning)
	_cache["attack_poison"] = _load_sfx_or_fallback("attack_poison", _gen_attack_poison)
	_cache["attack_heavy"] = _load_sfx_or_fallback("attack_heavy", _gen_attack_heavy)
	_cache["enemy_kill"] = _load_sfx_or_fallback("enemy_kill", _gen_enemy_kill)
	_cache["card_deal"] = _load_sfx_or_fallback("card_deal", _gen_card_deal)
	_cache["card_flip_brush"] = _load_sfx_or_fallback("card_flip_brush", _gen_card_flip_brush)
	_cache["card_tick"] = _load_sfx_or_fallback("card_tick", _gen_card_tick)
	_cache["bronze_seal_0"] = _load_sfx_or_fallback("bronze_seal_0", func(): return _gen_bronze_seal(0))
	_cache["bronze_seal_1"] = _load_sfx_or_fallback("bronze_seal_1", func(): return _gen_bronze_seal(1))
	_cache["bronze_seal_2"] = _load_sfx_or_fallback("bronze_seal_2", func(): return _gen_bronze_seal(2))
	_cache["ultimate_2"] = _load_sfx_or_fallback("ultimate_2", func(): return _gen_ultimate(2))
	_cache["ultimate_3"] = _load_sfx_or_fallback("ultimate_3", func(): return _gen_ultimate(3))
	_cache["wave_clear"] = _load_sfx_or_fallback("wave_clear", _gen_wave_clear)
	_cache["deny"] = _load_sfx_or_fallback("deny", _gen_deny)
	_cache["bell_clutch"] = _load_sfx_or_fallback("bell_clutch", _gen_bell_clutch)
	_cache["page_turn"] = _load_sfx_or_fallback("page_turn", _gen_page_turn)
	for lvl in range(1, 7):
		var c_lvl := lvl
		_cache["chain_%d" % lvl] = _load_sfx_or_fallback("chain_%d" % lvl, func(): return _gen_chain(c_lvl))
	# 星轨飞升专属立体声音效
	_cache["race_sonic_sm"] = _load_sfx_or_fallback("race_sonic_sm", func(): return _gen_race_sonic(false))
	_cache["race_sonic_big"] = _load_sfx_or_fallback("race_sonic_big", func(): return _gen_race_sonic(true))
	_cache["race_thunder"] = _load_sfx_or_fallback("race_thunder", _gen_race_thunder)
	_cache["race_shackle"] = _load_sfx_or_fallback("race_shackle", _gen_race_shackle)
	_cache["race_aegis_on"] = _load_sfx_or_fallback("race_aegis_on", func(): return _gen_race_aegis(false))
	_cache["race_aegis_break"] = _load_sfx_or_fallback("race_aegis_break", func(): return _gen_race_aegis(true))
	_cache["race_gate"] = _load_sfx_or_fallback("race_gate", _gen_race_gate)
	_cache["race_finish"] = _load_sfx_or_fallback("race_finish", func(): return _gen_race_finish(false))
	_cache["race_finish_win"] = _load_sfx_or_fallback("race_finish_win", func(): return _gen_race_finish(true))
	_cache["race_chest_charge"] = _load_sfx_or_fallback("race_chest_charge", func(): return _gen_race_chest(0))
	_cache["race_chest_open"] = _load_sfx_or_fallback("race_chest_open", func(): return _gen_race_chest(1))
	_cache["title_enter"] = _load_sfx_or_fallback("title_enter", _gen_wave_clear)
	_cache["victory_fanfare"] = _load_sfx_or_fallback("victory_fanfare", _gen_wave_clear)
	_cache["defeat_toll"] = _load_sfx_or_fallback("defeat_toll", _gen_bell_clutch)
	_cache["metal_tension"] = _load_sfx_or_fallback("metal_tension", _gen_metal_tension)

func is_muted() -> bool:
	return muted

func set_muted(v: bool) -> void:
	muted = v
	if muted:
		for p: AudioStreamPlayer in _players:
			if p.playing:
				p.stop()
		if _bgm_player != null and _bgm_player.playing:
			_bgm_player.stop()
		if _bgm_alt_player != null and _bgm_alt_player.playing:
			_bgm_alt_player.stop()
	else:
		if _bgm_player != null and _bgm_stream != null and not _bgm_player.playing:
			_bgm_player.play()
		if _bgm_alt_player != null and _bgm_alt_player.stream != null and _ambient_blend < 1.0 and not _bgm_alt_player.playing:
			_bgm_alt_player.play()

func toggle_mute() -> bool:
	set_muted(not muted)
	return muted

func is_haptics_enabled() -> bool:
	return haptics_enabled

func set_haptics_enabled(v: bool) -> void:
	haptics_enabled = v

func toggle_haptics() -> bool:
	haptics_enabled = not haptics_enabled
	return haptics_enabled

func haptic(duration_ms: int, amplitude: float = -1.0, source_tag: String = "default", priority: int = 1) -> void:
	if not haptics_enabled or not OS.has_feature("mobile"):
		return
	var now := Time.get_ticks_msec()
	# 80 ms 同源节流去重；高优先伤害预警（priority >= 3）不受低级同窗压制
	if priority < 3:
		var last_src := int(_haptic_source_last_ms.get(source_tag, -1000))
		if now - last_src < HAPTIC_THROTTLE_MS:
			return
		if now - _haptic_last_global_ms < HAPTIC_THROTTLE_MS and priority <= _haptic_last_global_prio:
			return
	_haptic_source_last_ms[source_tag] = now
	_haptic_last_global_ms = now
	_haptic_last_global_prio = priority
	Input.vibrate_handheld(duration_ms, amplitude)

func play_unit_place() -> void:
	_play_key("unit_place", -2.5, _rng.randf_range(0.96, 1.04))
	haptic(12, 0.45, "place", 1)

func play_trap_place() -> void:
	_play_key("trap_place", -4.0, _rng.randf_range(0.95, 1.06))
	haptic(12, 0.35, "place", 1)

func play_card_deal(seq_idx: int = 0) -> void:
	var pitch := clampf(0.98 + float(seq_idx) * 0.035 + _rng.randf_range(-0.015, 0.015), 0.92, 1.24)
	_play_key("card_deal", -6.5, pitch)

func play_card_flip_brush(seq_idx: int = 0) -> void:
	var pitch := clampf(0.96 + float(seq_idx % 5) * 0.025 + _rng.randf_range(-0.015, 0.015), 0.90, 1.18)
	_play_key("card_flip_brush", -9.0, pitch)

func play_deal_settle_haptic() -> void:
	haptic(8, 0.24, "deal_settle", 1)

func play_bronze_seal_stamp(idx: int, with_haptic: bool = false, light_press: bool = false) -> void:
	var key := "bronze_seal_%d" % clampi(idx, 0, 2)
	var vol := -8.5 if light_press else (-5.2 + float(clampi(idx, 0, 2)) * 0.6)
	var pitch := 1.04 if light_press else (1.0 + _rng.randf_range(-0.01, 0.01))
	var p := _play_key_ret(key, vol, pitch)
	if p != null and not _bronze_seal_players.has(p):
		_bronze_seal_players.append(p)
	if with_haptic:
		haptic(12, 0.32 if light_press else 0.42, "bronze_seal", 1)

func cancel_bronze_seal_audio() -> void:
	for p: AudioStreamPlayer in _bronze_seal_players:
		if is_instance_valid(p) and p.playing:
			p.stop()
	_bronze_seal_players.clear()

func play_card_tick(seq_idx: int = 0) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tick_ms < 45:
		return
	_last_tick_ms = now
	var pitch := clampf(0.96 + float(seq_idx % 6) * 0.03 + _rng.randf_range(-0.015, 0.015), 0.90, 1.18)
	_play_key("card_tick", -7.5, pitch)
	haptic(8, 0.25, "tick", 0)

func play_page_turn(dir: int = 1) -> void:
	var pitch := (1.03 if dir >= 0 else 0.94) + _rng.randf_range(-0.02, 0.02)
	_play_key("page_turn", -4.5, pitch)
	haptic(14, 0.35, "page", 1)

func play_chain(chain_level: int) -> void:
	var lv := clampi(chain_level, 1, 6)
	_play_key("chain_%d" % lv, -2.0 + float(mini(lv - 1, 3)) * 0.4, 1.0)
	haptic(25 if lv >= 3 else 12, clampf(0.45 + float(lv - 1) * 0.12, 0.45, 0.95), "chain", 2)

func play_bell_clutch() -> void:
	_play_key("bell_clutch", -0.5, 1.0)
	haptic(40, 1.0, "damage_warn", 4)

func play_boss_warning() -> void:
	# A restrained low bell marks the half-health phase without invoking the
	# full bell-clutch slow-motion response.
	_play_key("bell_clutch", -5.0, 0.68)

func play_fusion() -> void:
	_play_key("fusion", -1.5, 1.0)
	haptic(25, 0.95, "fusion", 2)

func play_ultimate(star_level: int = 2) -> void:
	var key := "ultimate_3" if star_level >= 3 else "ultimate_2"
	_play_key(key, -1.2 if star_level >= 3 else -2.0, 1.0)
	haptic(40 if star_level >= 3 else 25, 0.85 if star_level >= 3 else 0.65, "ultimate", 2)

func play_wave_clear() -> void:
	_play_key("wave_clear", -3.0, 1.0)
	haptic(35, 0.60, "wave_clear", 2)

func play_deny() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_deny_ms < 120:
		return
	_last_deny_ms = now
	_play_key("deny", -5.5, _rng.randf_range(0.96, 1.03))
	haptic(10, 0.45, "deny", 2)
	_deny_haptic2_t = 0.065

func play_core_hit() -> void:
	_play_key("core_hit", -1.5, _rng.randf_range(0.96, 1.02))
	haptic(60, 1.0, "damage_warn", 4)

func play_ui_click() -> void:
	_play_key("ui_click", -8.0, _rng.randf_range(0.97, 1.04))

func play_attack(element: String = "default") -> void:
	var now := Time.get_ticks_msec()
	if now - _last_attack_ms < 95:
		return
	_last_attack_ms = now
	var key := "attack"
	match element:
		"ice":
			key = "attack_ice"
		"lightning":
			key = "attack_lightning"
		"poison":
			key = "attack_poison"
		"heavy":
			key = "attack_heavy"
	_play_key(key, -12.0, _rng.randf_range(0.92, 1.10))

func play_enemy_kill() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_kill_ms < 80:
		return
	_last_kill_ms = now
	_play_key("enemy_kill", -9.5, _rng.randf_range(0.88, 1.12))

func play_race_sonic(big: bool = false) -> void:
	_play_key("race_sonic_big" if big else "race_sonic_sm", -1.5 if big else -3.0, _rng.randf_range(0.97, 1.04))
	haptic(32 if big else 18, 0.90 if big else 0.62)

func play_race_thunder() -> void:
	_play_key("race_thunder", -2.0, _rng.randf_range(0.94, 1.06))
	haptic(28, 0.78)

func play_race_shackle() -> void:
	_play_key("race_shackle", -3.0, _rng.randf_range(0.95, 1.06))
	haptic(18, 0.55)

func play_race_aegis(shatter: bool = false) -> void:
	_play_key("race_aegis_break" if shatter else "race_aegis_on", -2.5, _rng.randf_range(0.97, 1.04))
	haptic(22 if shatter else 14, 0.70 if shatter else 0.45)

func play_race_gate() -> void:
	_play_key("race_gate", -3.5, _rng.randf_range(0.98, 1.04))
	haptic(16, 0.50)

func play_race_finish(rank_i: int = 1) -> void:
	_play_key("race_finish_win" if rank_i <= 1 else "race_finish", -1.5, 1.0)
	haptic(40 if rank_i <= 1 else 24, 0.95 if rank_i <= 1 else 0.65)

func play_race_chest(stage: int = 0) -> void:
	_play_key("race_chest_open" if stage >= 1 else "race_chest_charge", -1.5 if stage >= 1 else -3.5, 1.0)
	haptic(38 if stage >= 1 else 16, 0.92 if stage >= 1 else 0.55)

func play_title_enter() -> void:
	_play_key("title_enter", -2.0, 1.0)
	haptic(22, 0.65)

func play_victory() -> void:
	_play_key("victory_fanfare", -1.5, 1.0)
	haptic(40, 0.90)

func play_defeat() -> void:
	_play_key("defeat_toll", -1.5, 1.0)
	haptic(45, 0.85)

func play_metal_tension() -> void:
	_play_key("metal_tension", -6.5, _rng.randf_range(0.98, 1.03))

func cancel_delayed_ui_sfx() -> void:
	# 切页/跳过/离场时撤销挂起的二次触感与短促 UI 余响（不影响正在播的 BGM）
	_deny_haptic2_t = 0.0
	cancel_bronze_seal_audio()

func _play_key(key: String, vol_db: float, pitch: float) -> void:
	_play_key_ret(key, vol_db, pitch)

func _play_key_ret(key: String, vol_db: float, pitch: float) -> AudioStreamPlayer:
	if DisplayServer.get_name() == "headless" or muted or not _cache.has(key) or _players.is_empty():
		return null
	var stream: AudioStream = _cache[key] as AudioStream
	if stream == null:
		return null
	var p := _players[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _players.size()
	p.stop()
	p.stream = stream
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()
	return p

func _build_wav(samples: PackedFloat32Array, fade_in_ms: float = 4.0, fade_out_ms: float = 20.0, rate: int = SAMPLE_RATE) -> AudioStreamWAV:
	var count := samples.size()
	var fade_in := mini(count, int(float(rate) * fade_in_ms / 1000.0)) if fade_in_ms > 0.0 else 0
	var fade_out := mini(count, int(float(rate) * fade_out_ms / 1000.0)) if fade_out_ms > 0.0 else 0
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var s := samples[i]
		if fade_in > 0 and i < fade_in:
			s *= float(i) / float(fade_in)
		if fade_out > 0 and i >= count - fade_out:
			s *= float(count - 1 - i) / float(maxi(1, fade_out - 1))
		# 软限幅防削波爆音
		s = tanh(s * 0.85) * 0.58
		var pcm := clampi(int(roundf(s * 32767.0)), -32767, 32767)
		bytes.encode_s16(i * 2, pcm)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav

# 暗黑哥特钟楼低频氛围底噪（8 秒无缝循环，D 小调和声铺底 + 远景钟鸣泛音）
func _gen_ambient_loop() -> AudioStreamWAV:
	var dur := 8.0
	var n := int(float(AMBIENT_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	# 所有频率均为 1/8 = 0.125 Hz 的整数倍，保证首尾相位完全连续无接缝
	var inv_r := 1.0 / float(AMBIENT_RATE)
	var f_d2 := 73.375
	var f_a2 := 110.0
	var f_d3 := 146.875
	var f_f3 := 174.625
	var f_a3 := 220.0
	var f_e4 := 329.625
	var f_bell1 := 440.0
	var f_bell2 := 349.25
	for i in range(n):
		var t := float(i) * inv_r
		var breath := 0.78 + 0.22 * sin(TAU * 0.125 * t)
		var drift := 0.65 + 0.35 * sin(TAU * 0.25 * t + 1.1)
		var pad := (
			sin(TAU * f_d2 * t) * 0.34
			+ sin(TAU * f_a2 * t + 0.4) * 0.22
			+ sin(TAU * f_d3 * t + 0.9) * 0.18 * breath
			+ sin(TAU * f_f3 * t + 1.7) * 0.13 * drift
			+ sin(TAU * f_a3 * t + 2.3) * 0.09 * breath
			+ sin(TAU * f_e4 * t + 0.2) * 0.045 * (0.5 + 0.5 * sin(TAU * 0.125 * t + 2.6))
		)
		# 两声极轻的远景钟楼泛音，衰减在循环边界内归零
		var b1_env := exp(-pow((t - 1.8) / 0.72, 2.0)) * 0.075
		var b2_env := exp(-pow((t - 5.6) / 0.85, 2.0)) * 0.06
		var bells := (
			(sin(TAU * f_bell1 * t) * 0.75 + sin(TAU * f_bell1 * 2.0 * t) * 0.25) * b1_env
			+ (sin(TAU * f_bell2 * t) * 0.75 + sin(TAU * f_bell2 * 2.0 * t) * 0.25) * b2_env
		)
		buf[i] = (pad + bells) * 0.62
	var wav := _build_wav(buf, 0.0, 0.0, AMBIENT_RATE)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav

func _gen_environment_loop(state: String) -> AudioStreamWAV:
	if state == "prep":
		return _gen_ambient_loop()
	var dur := 8.0
	var n := int(float(AMBIENT_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var inv_r := 1.0 / float(AMBIENT_RATE)
	var is_boss := state == "boss"
	var root := 55.0 if is_boss else 65.406
	var fifth := 82.407 if is_boss else 97.999
	for i in range(n):
		var t := float(i) * inv_r
		var pulse := 0.5 + 0.5 * sin(TAU * (0.5 if is_boss else 0.25) * t)
		var sub := sin(TAU * root * t) * (0.26 + 0.16 * pulse)
		sub += sin(TAU * fifth * t + 0.35) * (0.15 + 0.08 * pulse)
		var throb := sin(TAU * (root * 2.0) * t) * 0.08 * pulse
		var bell := 0.0
		if is_boss:
			# Four heavy tower strikes with enough tail to read above the battle mix.
			for strike in [1.2, 3.3, 5.25, 7.15]:
				var dt := t - float(strike)
				if dt >= 0.0:
					var env := exp(-dt * 2.8)
					bell += (sin(TAU * 73.375 * dt) * 0.18 + sin(TAU * 146.75 * dt) * 0.07) * env
		buf[i] = (sub + throb + bell) * (0.62 if is_boss else 0.44)
	var wav := _build_wav(buf, 0.0, 0.0, AMBIENT_RATE)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav

# 石雕落位：低沉石块轻叩声
func _gen_unit_place() -> AudioStreamWAV:
	var dur := 0.14
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var prev_noise := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var freq := lerpf(138.0, 60.0, pow(clampf(t / dur, 0.0, 1.0), 0.55))
		phase += TAU * freq / float(SAMPLE_RATE)
		var body := sin(phase) * exp(-t * 28.0) * 0.95
		var body2 := sin(phase * 1.92) * exp(-t * 48.0) * 0.25
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var filt_n := raw_n * 0.35 + prev_noise * 0.65
		prev_noise = filt_n
		var knock := filt_n * exp(-t * 140.0) * 0.55
		buf[i] = body + body2 + knock
	return _build_wav(buf, 2.5, 18.0)

# 盖卡落位：短促纸牌摩擦声
func _gen_trap_place() -> AudioStreamWAV:
	var dur := 0.105
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var last_n := 0.0
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var hp := raw_n - last_n * 0.78
		last_n = raw_n
		# 双段纸面刷擦包络
		var env1 := exp(-pow((t - 0.018) / 0.016, 2.0))
		var env2 := exp(-pow((t - 0.056) / 0.022, 2.0)) * 0.65
		phase += TAU * 175.0 / float(SAMPLE_RATE)
		var tap := sin(phase) * exp(-t * 60.0) * 0.22
		buf[i] = hp * (env1 + env2) * 0.42 + tap
	return _build_wav(buf, 2.0, 16.0)

# 发卡/抽卡：轻脆丝滑的纸牌滑切声
func _gen_card_deal() -> AudioStreamWAV:
	var dur := 0.078
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var prev1 := 0.0
	var prev2 := 0.0
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var bp := (raw_n - prev1 * 0.72) * 0.65 + prev2 * 0.25
		prev2 = prev1
		prev1 = raw_n
		var env := pow(clampf(t / 0.012, 0.0, 1.0), 0.7) * exp(-maxf(0.0, t - 0.010) * 46.0)
		var freq := lerpf(580.0, 1240.0, clampf(t / dur, 0.0, 1.0))
		phase += TAU * freq / float(SAMPLE_RATE)
		var shimmer := sin(phase) * exp(-t * 62.0) * 0.14
		buf[i] = bp * env * 0.50 + shimmer
	return _build_wav(buf, 1.5, 14.0)

# Cover-Flow 切牌拨动：短促精致的羊皮纸棘轮轻响
func _gen_card_tick() -> AudioStreamWAV:
	var dur := 0.038
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var prev := 0.0
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var hp := raw_n - prev * 0.80
		prev = raw_n
		var freq := lerpf(920.0, 520.0, clampf(t / dur, 0.0, 1.0))
		phase += TAU * freq / float(SAMPLE_RATE)
		var click := sin(phase) * exp(-t * 135.0) * 0.36
		var flick := hp * exp(-t * 110.0) * 0.30
		buf[i] = click + flick
	return _build_wav(buf, 1.0, 8.0)

# 翻牌连锁：随 chain_level 逐层升调的金属共鸣与电弧雷鸣
func _gen_chain(level: int) -> AudioStreamWAV:
	var idx := clampi(level - 1, 0, CHAIN_NOTES.size() - 1)
	var dur := 0.28 + float(idx) * 0.035
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var base_f := CHAIN_NOTES[idx]
	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var p_sub := 0.0
	var last_n := 0.0
	var sub_gain := 0.22 + float(maxi(0, level - 1)) * 0.08
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		p1 += TAU * base_f / float(SAMPLE_RATE)
		p2 += TAU * (base_f * 2.0) / float(SAMPLE_RATE)
		p3 += TAU * (base_f * 2.76) / float(SAMPLE_RATE)
		var sub_f := lerpf(110.0 + float(idx) * 10.0, 48.0, clampf(t / dur, 0.0, 1.0))
		p_sub += TAU * sub_f / float(SAMPLE_RATE)
		var ring := (sin(p1) * 0.62 + sin(p2) * 0.26 + sin(p3) * 0.16) * exp(-t * (8.5 - float(idx) * 0.45))
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var crack := (raw_n - last_n * 0.6) * exp(-t * 48.0) * (0.34 + float(idx) * 0.05)
		last_n = raw_n
		var thunder := sin(p_sub) * exp(-t * 10.5) * sub_gain
		buf[i] = ring + crack + thunder
	return _build_wav(buf, 3.0, 32.0)

# 黑金金钟保命音。保留 0.45 s 的长尾，给慢动作和中心音浪留出空间。
func _gen_bell_clutch() -> AudioStreamWAV:
	var dur := 0.45
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phases: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var freqs: Array[float] = [73.375, 146.75, 220.125, 293.5]
	var gains: Array[float] = [0.52, 0.28, 0.16, 0.10]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var env := clampf(t / 0.012, 0.0, 1.0) * exp(-t * 4.9)
		var value := 0.0
		for k in range(freqs.size()):
			phases[k] += TAU * freqs[k] / float(SAMPLE_RATE)
			value += sin(phases[k]) * gains[k]
		var strike := sin(TAU * lerpf(120.0, 46.0, clampf(t / dur, 0.0, 1.0))) * exp(-t * 13.0) * 0.18
		buf[i] = (value * env + strike) * 1.18
	return _build_wav(buf, 2.0, 55.0)

# 融合/献祭：厚重铜钟和弦共鸣
func _gen_fusion() -> AudioStreamWAV:
	var dur := 0.56
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var freqs: Array[float] = [98.0, 196.0, 293.66, 392.0, 493.88]
	var gains: Array[float] = [0.34, 0.30, 0.24, 0.20, 0.16]
	var phases: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var attack := clampf(t / 0.025, 0.0, 1.0)
		var decay := exp(-t * 3.8)
		var val := 0.0
		for k in range(freqs.size()):
			var vib := 1.0 + sin(TAU * 4.5 * t) * 0.002
			phases[k] += TAU * freqs[k] * vib / float(SAMPLE_RATE)
			val += sin(phases[k]) * gains[k]
		buf[i] = val * attack * decay * 1.15
	return _build_wav(buf, 6.0, 45.0)

# 奥义释放：圣堂铜管冲击 + 高频星辉泛音（三星冠位更恢宏）
func _gen_ultimate(star_level: int) -> AudioStreamWAV:
	var is_crown := star_level >= 3
	var dur := 0.62 if is_crown else 0.46
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var freqs: Array[float] = []
	var gains: Array[float] = []
	if is_crown:
		freqs = [146.83, 220.0, 293.66, 440.0, 659.25]
		gains = [0.30, 0.26, 0.24, 0.20, 0.16]
	else:
		freqs = [146.83, 220.0, 293.66, 440.0]
		gains = [0.30, 0.25, 0.22, 0.16]
	var phases: Array[float] = []
	phases.resize(freqs.size())
	var sub_p := 0.0
	var last_n := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var sweep := 1.0 + 0.025 * exp(-t * 16.0)
		var val := 0.0
		for k in range(freqs.size()):
			phases[k] += TAU * freqs[k] * sweep / float(SAMPLE_RATE)
			val += sin(phases[k]) * gains[k]
		var sub_f := lerpf(130.0, 52.0, clampf(t / 0.22, 0.0, 1.0))
		sub_p += TAU * sub_f / float(SAMPLE_RATE)
		var boom := sin(sub_p) * exp(-t * 9.0) * (0.42 if is_crown else 0.30)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var whoosh := (raw_n - last_n * 0.65) * exp(-t * 24.0) * 0.24
		last_n = raw_n
		var env := clampf(t / 0.018, 0.0, 1.0) * exp(-t * (3.6 if is_crown else 4.6))
		buf[i] = val * env * 1.15 + boom + whoosh
	return _build_wav(buf, 4.0, 48.0)

# 波次清场：三音渐起古铜钟和弦
func _gen_wave_clear() -> AudioStreamWAV:
	var dur := 0.72
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var notes: Array[float] = [293.66, 440.0, 587.33]
	var starts: Array[float] = [0.0, 0.085, 0.17]
	var phases: Array[float] = [0.0, 0.0, 0.0]
	var over_p: Array[float] = [0.0, 0.0, 0.0]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var val := 0.0
		for k in range(notes.size()):
			if t >= starts[k]:
				var dt := t - starts[k]
				phases[k] += TAU * notes[k] / float(SAMPLE_RATE)
				over_p[k] += TAU * (notes[k] * 2.0) / float(SAMPLE_RATE)
				var env := clampf(dt / 0.014, 0.0, 1.0) * exp(-dt * 4.2)
				val += (sin(phases[k]) * 0.72 + sin(over_p[k]) * 0.24) * env * 0.42
		buf[i] = val
	return _build_wav(buf, 3.0, 55.0)

# 拒绝/不可操作：低沉双顿闷响
func _gen_deny() -> AudioStreamWAV:
	var dur := 0.13
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	var p2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f1 := lerpf(168.0, 128.0, clampf(t / 0.055, 0.0, 1.0))
		var f2 := lerpf(134.0, 96.0, clampf((t - 0.055) / 0.075, 0.0, 1.0))
		p1 += TAU * f1 / float(SAMPLE_RATE)
		p2 += TAU * f2 / float(SAMPLE_RATE)
		var e1 := exp(-pow((t - 0.018) / 0.016, 2.0)) * 0.58
		var e2 := exp(-pow((t - 0.078) / 0.020, 2.0)) * 0.65
		buf[i] = sin(p1) * e1 + sin(p2) * e2
	return _build_wav(buf, 2.0, 18.0)

# 敌人抵达底线扣道心：低频闷鼓声
func _gen_core_hit() -> AudioStreamWAV:
	var dur := 0.28
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var prev_n := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f := lerpf(96.0, 40.0, pow(clampf(t / dur, 0.0, 1.0), 0.5))
		phase += TAU * f / float(SAMPLE_RATE)
		var boom := sin(phase) * exp(-t * 11.5) * 1.05
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var thud_n := (raw_n * 0.2 + prev_n * 0.8) * exp(-t * 45.0) * 0.45
		prev_n = thud_n
		buf[i] = boom + thud_n
	return _build_wav(buf, 2.5, 28.0)

# 极轻黄铜拨片点击音
func _gen_ui_click() -> AudioStreamWAV:
	var dur := 0.032
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	var p2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		p1 += TAU * 860.0 / float(SAMPLE_RATE)
		p2 += TAU * 1420.0 / float(SAMPLE_RATE)
		buf[i] = (sin(p1) * 0.45 + sin(p2) * 0.25) * exp(-t * 150.0)
	return _build_wav(buf, 1.5, 8.0)

# 守卫普攻：克制的木刻弦弹微响
func _gen_attack() -> AudioStreamWAV:
	var dur := 0.055
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var prev_n := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f := lerpf(540.0, 260.0, clampf(t / dur, 0.0, 1.0))
		phase += TAU * f / float(SAMPLE_RATE)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var snap := (raw_n - prev_n * 0.72) * exp(-t * 120.0) * 0.30
		prev_n = raw_n
		buf[i] = sin(phase) * exp(-t * 72.0) * 0.42 + snap
	return _build_wav(buf, 1.5, 10.0)

# 敌方击杀：轻柔碎墨消散声
func _gen_enemy_kill() -> AudioStreamWAV:
	var dur := 0.095
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var prev_n := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f := lerpf(240.0, 95.0, clampf(t / dur, 0.0, 1.0))
		phase += TAU * f / float(SAMPLE_RATE)
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var puff := (raw_n * 0.4 + prev_n * 0.6) * exp(-t * 42.0) * 0.45
		prev_n = puff
		buf[i] = sin(phase) * exp(-t * 36.0) * 0.36 + puff
	return _build_wav(buf, 2.0, 18.0)

# 古籍羊皮翻页：两段纸张摩擦沙沙声 + 尾音一缕微弱黄铜星铃
func _gen_page_turn() -> AudioStreamWAV:
	var dur := 0.24
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var prev1 := 0.0
	var prev2 := 0.0
	var p_chime := 0.0
	var p_chime2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var u := clampf(t / dur, 0.0, 1.0)
		var raw := _rng.randf_range(-1.0, 1.0)
		# 带通近似：让白噪呈现羊皮纸翻卷的柔滑沙沙质感
		var lp := prev1 * 0.68 + raw * 0.32
		var bp := lp - prev2 * 0.55
		prev1 = lp
		prev2 = lp
		var paper_env := sin(u * PI) * (0.65 + 0.35 * sin(u * PI * 2.2))
		var paper := bp * paper_env * 0.72
		# 翻过中缝瞬间的极轻鎏金微铃（D6 + A6）
		var chime := 0.0
		if t >= 0.07:
			var ct := t - 0.07
			p_chime += TAU * 1174.66 / float(SAMPLE_RATE)
			p_chime2 += TAU * 1760.0 / float(SAMPLE_RATE)
			chime = (sin(p_chime) * 0.14 + sin(p_chime2) * 0.07) * exp(-ct * 20.0)
		buf[i] = clampf(paper + chime, -0.95, 0.95)
	return _build_wav(buf, 4.0, 26.0)

func _gen_attack_ice() -> AudioStreamWAV:
	var dur := 0.13
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	var p2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f1 := 1480.0 + 360.0 * exp(-t * 36.0)
		p1 += TAU * f1 / float(SAMPLE_RATE)
		p2 += TAU * (f1 * 1.498) / float(SAMPLE_RATE)
		var crystal := (sin(p1) * 0.55 + sin(p2) * 0.28) * exp(-t * 28.0)
		var frost := _rng.randf_range(-1.0, 1.0) * 0.28 * exp(-t * 52.0)
		buf[i] = clampf(crystal + frost, -0.95, 0.95)
	return _build_wav(buf, 2.0, 18.0)

func _gen_attack_lightning() -> AudioStreamWAV:
	var dur := 0.12
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f1 := 1120.0 * exp(-t * 18.0) + 240.0
		p1 += TAU * f1 / float(SAMPLE_RATE)
		var zap := (1.0 if sin(p1) >= 0.0 else -1.0) * 0.24 * exp(-t * 30.0)
		var crackle := _rng.randf_range(-1.0, 1.0) * 0.52 * exp(-t * 42.0)
		buf[i] = clampf(zap + crackle, -0.95, 0.95)
	return _build_wav(buf, 1.5, 16.0)

func _gen_attack_poison() -> AudioStreamWAV:
	var dur := 0.14
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	var prev := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f1 := 320.0 + 180.0 * sin(t * 72.0)
		p1 += TAU * f1 / float(SAMPLE_RATE)
		var raw := _rng.randf_range(-1.0, 1.0)
		var lp := prev * 0.55 + raw * 0.45
		prev = lp
		var hiss := (raw - lp) * 0.55 * exp(-t * 22.0)
		var bubble := sin(p1) * 0.34 * exp(-t * 24.0)
		buf[i] = clampf(hiss + bubble, -0.95, 0.95)
	return _build_wav(buf, 2.0, 22.0)

func _gen_attack_heavy() -> AudioStreamWAV:
	var dur := 0.16
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p1 := 0.0
	var p2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f1 := 165.0 * exp(-t * 16.0) + 58.0
		p1 += TAU * f1 / float(SAMPLE_RATE)
		p2 += TAU * 420.0 / float(SAMPLE_RATE)
		var thud := sin(p1) * 0.72 * exp(-t * 18.0)
		var clang := sin(p2) * 0.24 * exp(-t * 36.0)
		var grit := _rng.randf_range(-1.0, 1.0) * 0.26 * exp(-t * 54.0)
		buf[i] = clampf(thud + clang + grit, -0.95, 0.95)
	return _build_wav(buf, 2.0, 24.0)

# ── 星轨飞升专属合成音效 ──────────────────────────────────────────────────────
func _gen_race_sonic(big: bool) -> AudioStreamWAV:
	var dur := 0.48 if big else 0.30
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p_sub := 0.0
	var p_shimmer := 0.0
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var u := t / dur
		var f_sub := lerpf(190.0 if big else 155.0, 46.0, pow(u, 0.55))
		p_sub += TAU * f_sub / float(SAMPLE_RATE)
		var sub := sin(p_sub) * exp(-t * (6.5 if big else 10.5)) * (0.76 if big else 0.58)
		# 带通破风呼啸气浪
		var raw := _rng.randf_range(-1.0, 1.0)
		var cut := clampf(0.08 + sin(u * PI) * (0.42 if big else 0.30), 0.04, 0.65)
		lp = lp + (raw - lp) * cut
		var whoosh := (raw - lp * 0.65) * sin(u * PI) * exp(-t * 2.8) * (0.52 if big else 0.38)
		# 破音障清亮金芒尾音
		p_shimmer += TAU * (lerpf(520.0, 1040.0, u)) / float(SAMPLE_RATE)
		var chim := sin(p_shimmer) * exp(-t * 8.0) * (0.24 if big else 0.12)
		buf[i] = clampf(sub + whoosh + chim, -0.95, 0.95)
	return _build_wav(buf, 2.0, 32.0)

func _gen_race_thunder() -> AudioStreamWAV:
	var dur := 0.46
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	var p_zap := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var raw := _rng.randf_range(-1.0, 1.0)
		lp = lp * 0.88 + raw * 0.12
		var crack := raw * exp(-t * 26.0) * 0.82
		var rumble := lp * exp(-t * 4.2) * (0.85 + 0.35 * sin(t * 28.0))
		p_zap += TAU * (1480.0 * exp(-t * 14.0) + 180.0) / float(SAMPLE_RATE)
		var arc := (1.0 if sin(p_zap) >= 0.0 else -1.0) * exp(-t * 22.0) * 0.22
		buf[i] = clampf(crack + rumble + arc, -0.95, 0.95)
	return _build_wav(buf, 1.0, 40.0)

func _gen_race_shackle() -> AudioStreamWAV:
	var dur := 0.28
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var freqs: Array[float] = [940.0, 1510.0, 2380.0, 3420.0]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var env1 := exp(-t * 24.0)
		var t2 := maxf(0.0, t - 0.072)
		var env2 := exp(-t2 * 20.0) if t >= 0.072 else 0.0
		var s := 0.0
		for fi in range(freqs.size()):
			var amp := 0.32 / float(fi + 1)
			s += sin(TAU * freqs[fi] * t) * env1 * amp
			if env2 > 0.0:
				s += sin(TAU * (freqs[fi] * 0.88) * t2) * env2 * amp * 1.15
		s += _rng.randf_range(-1.0, 1.0) * (exp(-t * 85.0) * 0.28 + (exp(-t2 * 75.0) * 0.24 if t >= 0.072 else 0.0))
		buf[i] = clampf(s, -0.95, 0.95)
	return _build_wav(buf, 1.0, 22.0)

func _gen_race_aegis(shatter: bool) -> AudioStreamWAV:
	var dur := 0.36 if shatter else 0.34
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var notes: Array[float] = [1318.5, 1760.0, 2217.5, 2960.0]
	if not shatter:
		notes = [440.0, 554.37, 659.25, 880.0]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var s := 0.0
		for ni in range(notes.size()):
			var off := float(ni) * (0.022 if shatter else 0.032)
			if t >= off:
				var dt := t - off
				var decay := 18.0 if shatter else 9.0
				s += sin(TAU * notes[ni] * dt) * exp(-dt * decay) * (0.28 if shatter else 0.24)
		if shatter:
			s += _rng.randf_range(-1.0, 1.0) * exp(-t * 32.0) * 0.34
		buf[i] = clampf(s, -0.95, 0.95)
	return _build_wav(buf, 1.5, 28.0)

func _gen_race_gate() -> AudioStreamWAV:
	var dur := 0.38
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var s := sin(TAU * 587.33 * t) * exp(-t * 8.5) * 0.34
		s += sin(TAU * 880.0 * t) * exp(-t * 7.2) * 0.28
		if t >= 0.055:
			var dt := t - 0.055
			s += sin(TAU * 1174.66 * dt) * exp(-dt * 6.5) * 0.34
			s += sin(TAU * 1760.0 * dt) * exp(-dt * 9.0) * 0.16
		buf[i] = clampf(s, -0.95, 0.95)
	return _build_wav(buf, 2.0, 35.0)

func _gen_race_finish(win: bool) -> AudioStreamWAV:
	var dur := 0.68 if win else 0.48
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var chord: Array[float] = [293.66, 369.99, 440.0, 587.33, 880.0]
	if not win:
		chord = [293.66, 349.23, 440.0, 587.33]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var s := 0.0
		for ci in range(chord.size()):
			var off := float(ci) * 0.045
			if t >= off:
				var dt := t - off
				s += (sin(TAU * chord[ci] * dt) * 0.78 + sin(TAU * chord[ci] * 2.0 * dt) * 0.22) * exp(-dt * (3.6 if win else 5.2)) * 0.24
		buf[i] = clampf(s, -0.95, 0.95)
	return _build_wav(buf, 2.0, 55.0)

func _gen_race_chest(stage: int) -> AudioStreamWAV:
	var open := stage >= 1
	var dur := 0.65 if open else 0.34
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	if not open:
		var ph := 0.0
		for i in range(n):
			var t := float(i) / float(SAMPLE_RATE)
			var u := t / dur
			var f := lerpf(95.0, 220.0, u * u)
			ph += TAU * f / float(SAMPLE_RATE)
			var trem := 0.55 + 0.45 * sin(TAU * 18.0 * t)
			buf[i] = clampf(sin(ph) * (0.25 + 0.55 * u) * trem, -0.95, 0.95)
		return _build_wav(buf, 4.0, 18.0)
	var arp: Array[float] = [440.0, 554.37, 659.25, 880.0, 1108.73, 1318.51]
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var s := sin(TAU * 146.83 * t) * exp(-t * 5.0) * 0.36
		for ai in range(arp.size()):
			var off := float(ai) * 0.042
			if t >= off:
				var dt := t - off
				s += (sin(TAU * arp[ai] * dt) * 0.8 + sin(TAU * arp[ai] * 2.0 * dt) * 0.2) * exp(-dt * 4.8) * 0.22
		buf[i] = clampf(s, -0.95, 0.95)
	return _build_wav(buf, 2.0, 55.0)

# 发牌空中侧立换面：极短促柔和纸面刷声
func _gen_card_flip_brush() -> AudioStreamWAV:
	var dur := 0.048
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var prev1 := 0.0
	var prev2 := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var raw := _rng.randf_range(-1.0, 1.0)
		var hp := (raw - prev1 * 0.78) * 0.65 - prev2 * 0.18
		prev2 = prev1
		prev1 = raw
		var env := sin(PI * clampf(t / dur, 0.0, 1.0)) * exp(-t * 36.0)
		buf[i] = hp * env * 0.44
	return _build_wav(buf, 1.2, 10.0)

# 古铜三连印：三次轻重不同的古铜叩印声（idx 0=轻起 / 1=中承 / 2=稳收）
func _gen_bronze_seal(idx: int) -> AudioStreamWAV:
	var dur := 0.24 if idx >= 2 else 0.18
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var base_freqs: Array[float] = [392.0, 440.0, 329.63]
	var weights: Array[float] = [0.68, 0.84, 1.0]
	var f0: float = base_freqs[clampi(idx, 0, 2)]
	var wt: float = weights[clampi(idx, 0, 2)]
	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var prev_n := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		p1 += TAU * f0 / float(SAMPLE_RATE)
		p2 += TAU * (f0 * 2.03) / float(SAMPLE_RATE)
		p3 += TAU * (f0 * 3.12) / float(SAMPLE_RATE)
		var metal := (sin(p1) * 0.56 + sin(p2) * 0.28 + sin(p3) * 0.14) * exp(-t * (14.5 if idx < 2 else 10.5))
		var raw_n := _rng.randf_range(-1.0, 1.0)
		var thud_n := (raw_n * 0.30 + prev_n * 0.70) * exp(-t * 130.0) * 0.55
		prev_n = thud_n
		var body := sin(TAU * lerpf(155.0, 74.0, clampf(t / 0.05, 0.0, 1.0)) * t) * exp(-t * 48.0) * (0.40 + 0.18 * float(idx))
		buf[i] = (metal + thud_n + body) * wt
	return _build_wav(buf, 1.5, 24.0)

# 19 日蚀终局面具绷紧细声（160 ms 高频泛音轻拉）
func _gen_metal_tension() -> AudioStreamWAV:
	var dur := 0.16
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var ph := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var u := t / dur
		var freq := lerpf(620.0, 1080.0, u * u)
		ph += TAU * freq / float(SAMPLE_RATE)
		var env := sin(PI * u) * (0.45 + 0.55 * u)
		buf[i] = (sin(ph) * 0.55 + sin(ph * 1.98) * 0.25) * env * 0.42
	return _build_wav(buf, 4.0, 20.0)
