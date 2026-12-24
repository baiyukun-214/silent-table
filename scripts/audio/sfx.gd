class_name TarotSfx
extends Node

const SAMPLE_RATE := 44100
const POOL_SIZE := 8
const CHAIN_RATIOS: Array[float] = [1.0, 1.1892, 1.3348, 1.4983, 1.7818, 2.0]

var muted: bool = false
var _players: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _last_attack_ms: int = 0
var _last_kill_ms: int = 0

func _ready() -> void:
	_rng.seed = 20261224
	for _i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.volume_db = -3.0
		add_child(p)
		_players.append(p)
	_pregenerate_all()

func _pregenerate_all() -> void:
	_cache["unit_place"] = _gen_unit_place()
	_cache["trap_place"] = _gen_trap_place()
	_cache["fusion"] = _gen_fusion()
	_cache["core_hit"] = _gen_core_hit()
	_cache["ui_click"] = _gen_ui_click()
	_cache["attack"] = _gen_attack()
	_cache["enemy_kill"] = _gen_enemy_kill()
	_cache["card_deal"] = _gen_card_deal()
	for lvl in range(1, 7):
		_cache["chain_%d" % lvl] = _gen_chain(lvl)

func is_muted() -> bool:
	return muted

func set_muted(v: bool) -> void:
	muted = v
	if muted:
		for p: AudioStreamPlayer in _players:
			if p.playing:
				p.stop()

func toggle_mute() -> bool:
	set_muted(not muted)
	return muted

func play_unit_place() -> void:
	_play_key("unit_place", -2.5, _rng.randf_range(0.96, 1.04))

func play_trap_place() -> void:
	_play_key("trap_place", -4.0, _rng.randf_range(0.95, 1.06))

func play_card_deal(seq_idx: int = 0) -> void:
	var pitch := clampf(0.98 + float(seq_idx) * 0.035 + _rng.randf_range(-0.015, 0.015), 0.92, 1.24)
	_play_key("card_deal", -6.5, pitch)

func play_chain(chain_level: int) -> void:
	var lv := clampi(chain_level, 1, 6)
	_play_key("chain_%d" % lv, -2.0 + float(mini(lv - 1, 3)) * 0.4, 1.0)

func play_fusion() -> void:
	_play_key("fusion", -1.5, 1.0)

func play_core_hit() -> void:
	_play_key("core_hit", -1.5, _rng.randf_range(0.96, 1.02))

func play_ui_click() -> void:
	_play_key("ui_click", -8.0, _rng.randf_range(0.97, 1.04))

func play_attack() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_attack_ms < 95:
		return
	_last_attack_ms = now
	_play_key("attack", -12.0, _rng.randf_range(0.90, 1.12))

func play_enemy_kill() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_kill_ms < 80:
		return
	_last_kill_ms = now
	_play_key("enemy_kill", -9.5, _rng.randf_range(0.88, 1.12))

func _play_key(key: String, vol_db: float, pitch: float) -> void:
	if muted or not _cache.has(key) or _players.is_empty():
		return
	var stream: AudioStreamWAV = _cache[key]
	if stream == null:
		return
	var p := _players[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _players.size()
	p.stop()
	p.stream = stream
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()

func _build_wav(samples: PackedFloat32Array, fade_in_ms: float = 4.0, fade_out_ms: float = 20.0) -> AudioStreamWAV:
	var count := samples.size()
	var fade_in := mini(count, maxi(1, int(float(SAMPLE_RATE) * fade_in_ms / 1000.0)))
	var fade_out := mini(count, maxi(1, int(float(SAMPLE_RATE) * fade_out_ms / 1000.0)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var s := samples[i]
		if i < fade_in:
			s *= float(i) / float(fade_in)
		if i >= count - fade_out:
			s *= float(count - 1 - i) / float(maxi(1, fade_out - 1))
		# 软限幅防削波爆音
		s = tanh(s * 0.85) * 0.58
		var pcm := clampi(int(roundf(s * 32767.0)), -32767, 32767)
		bytes.encode_s16(i * 2, pcm)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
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

# 翻牌连锁：随 chain_level 逐层升调的金属共鸣与电弧雷鸣
func _gen_chain(level: int) -> AudioStreamWAV:
	var idx := clampi(level - 1, 0, CHAIN_RATIOS.size() - 1)
	var dur := 0.28 + float(idx) * 0.035
	var n := int(float(SAMPLE_RATE) * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var base_f := 330.0 * CHAIN_RATIOS[idx]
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
