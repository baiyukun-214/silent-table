extends RefCounted
class_name VfxTextures

## 程序化软笔触灰度粒子贴图库（启动首次按需生成并缓存于内存）
## 彻底替代扁平 draw_circle / draw_arc，且不向 assets/ 写入任何新 PNG 文件

static var _cache: Dictionary = {}

static func prewarm() -> void:
	soft_glow()
	star_flare()
	smoke_puff()
	spark_streak()
	rune_ring()

static func soft_glow() -> ImageTexture:
	if _cache.has("soft_glow"):
		return _cache["soft_glow"]
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var dx := (float(x) + 0.5 - half) / half
			var dy := (float(y) + 0.5 - half) / half
			var d := sqrt(dx * dx + dy * dy)
			var a := exp(-d * d * 4.2) * clampf(1.0 - smoothstep(0.76, 1.0, d), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_cache["soft_glow"] = tex
	return tex

static func star_flare() -> ImageTexture:
	if _cache.has("star_flare"):
		return _cache["star_flare"]
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var dx := absf((float(x) + 0.5 - half) / half)
			var dy := absf((float(y) + 0.5 - half) / half)
			var d := sqrt(dx * dx + dy * dy)
			var core := exp(-d * d * 12.0)
			var cross_h := exp(-dy * 14.0) * exp(-dx * 2.8)
			var cross_v := exp(-dx * 14.0) * exp(-dy * 2.8)
			var a := clampf((core * 0.95 + (cross_h + cross_v) * 0.72) * (1.0 - smoothstep(0.80, 1.0, d)), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_cache["star_flare"] = tex
	return tex

static func smoke_puff() -> ImageTexture:
	if _cache.has("smoke_puff"):
		return _cache["smoke_puff"]
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	var lobes := [
		Vector3(0.0, 0.0, 0.54),
		Vector3(-0.24, -0.14, 0.42),
		Vector3(0.24, -0.10, 0.40),
		Vector3(-0.14, 0.22, 0.40),
		Vector3(0.20, 0.20, 0.36),
	]
	for y in range(sz):
		for x in range(sz):
			var px := (float(x) + 0.5 - half) / half
			var py := (float(y) + 0.5 - half) / half
			var v := 0.0
			for lb: Vector3 in lobes:
				var d := Vector2(px - lb.x, py - lb.y).length() / lb.z
				v = maxf(v, clampf(1.0 - d * d, 0.0, 1.0))
			# 叠一层细腻波纹扰动，模拟手绘烟雾笔触
			var ripple := 0.84 + 0.16 * sin(px * 9.0 + py * 7.0) * cos(py * 11.0 - px * 5.0)
			var edge := 1.0 - smoothstep(0.75, 1.0, sqrt(px * px + py * py))
			var a := clampf(pow(v, 1.45) * ripple * edge, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_cache["smoke_puff"] = tex
	return tex

static func spark_streak() -> ImageTexture:
	if _cache.has("spark_streak"):
		return _cache["spark_streak"]
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var px := (float(x) + 0.5 - half) / half
			var py := (float(y) + 0.5 - half) / half
			# 沿 +X 方向的流星针芒（头部圆润高亮、尾部尖细拖尾）
			var width_env := clampf(1.0 - absf(px - 0.15) * 0.92, 0.04, 1.0)
			var ny := absf(py) / (0.28 * width_env)
			var body := exp(-ny * ny * 3.5) * smoothstep(-1.0, -0.1, px) * (1.0 - smoothstep(0.45, 1.0, px))
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(body, 0.0, 1.0)))
	var tex := ImageTexture.create_from_image(img)
	_cache["spark_streak"] = tex
	return tex

static func rune_ring() -> ImageTexture:
	if _cache.has("rune_ring"):
		return _cache["rune_ring"]
	var sz := 96
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var px := (float(x) + 0.5 - half) / half
			var py := (float(y) + 0.5 - half) / half
			var d := sqrt(px * px + py * py)
			var ang := atan2(py, px)
			var organic := 0.84 + 0.16 * sin(ang * 8.0) * cos(ang * 5.0)
			var main_band := exp(-pow((d - 0.78) / 0.046, 2.0)) * organic
			var inner_band := exp(-pow((d - 0.62) / 0.028, 2.0)) * 0.27
			var a := clampf((main_band + inner_band) * (1.0 - smoothstep(0.92, 1.0, d)), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_cache["rune_ring"] = tex
	return tex
