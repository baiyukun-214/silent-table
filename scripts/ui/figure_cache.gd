class_name FigureCache
extends RefCounted

## 棋盘守卫抠图预处理缓存：
## 首次请求某 (unit_id, star>=3) 时执行一次紧包围裁剪、底部线性渐隐与纯白剪影生成，
## 缩放到约 256px 高度并生成 Mipmap；运行期 _draw 零 Image 操作、零额外分配。

const TARGET_HEIGHT := 256
const DEFAULT_FADE_RATIO := 0.16

## 逐单位视觉微调表（基于 12 个基础守卫及冠位变体的 alpha 包围盒实测校准）
## - scale: 相对基准身高的倍率
## - offset: 脚锚点微调像素偏移（x 修正构图重心偏斜，y 微调嵌入底座深度）
## - fade: 底部线性透明渐隐占比（胸像/宽底构图适当加大，配合脚底属性雾自然融台）
## - crop_bottom: 底部硬裁切占比（裁去胸像构图最下缘多余平切段）
const FIGURE_TUNE: Dictionary = {
	"knight":          {"scale": 1.04, "offset": Vector2(-2.0, 2.0), "fade": 0.16, "crop_bottom": 0.00},
	"wolf":            {"scale": 1.00, "offset": Vector2(-4.0, 2.0), "fade": 0.20, "crop_bottom": 0.00},
	"eagle":           {"scale": 1.04, "offset": Vector2(-1.0, 0.0), "fade": 0.14, "crop_bottom": 0.00},
	"owl":             {"scale": 0.98, "offset": Vector2( 2.0, 3.0), "fade": 0.22, "crop_bottom": 0.02},
	"stag":            {"scale": 1.06, "offset": Vector2( 0.0, 1.0), "fade": 0.12, "crop_bottom": 0.00},
	"scorpion":        {"scale": 1.02, "offset": Vector2( 1.0, 2.0), "fade": 0.14, "crop_bottom": 0.00},
	"gargoyle":        {"scale": 1.02, "offset": Vector2( 0.0, 2.0), "fade": 0.16, "crop_bottom": 0.00},
	"storm_eagle":     {"scale": 1.06, "offset": Vector2( 1.5, 0.0), "fade": 0.14, "crop_bottom": 0.00},
	"colossus":        {"scale": 1.08, "offset": Vector2(-2.0, 2.0), "fade": 0.18, "crop_bottom": 0.00},
	"prophet":         {"scale": 0.96, "offset": Vector2( 2.5, 4.0), "fade": 0.24, "crop_bottom": 0.04},
	"plague_hydra":    {"scale": 1.04, "offset": Vector2(-1.0, 3.0), "fade": 0.22, "crop_bottom": 0.02},
	"obsidian_seraph": {"scale": 1.06, "offset": Vector2(-1.0, 0.0), "fade": 0.16, "crop_bottom": 0.00},
}

const DEFAULT_TUNE: Dictionary = {
	"scale": 1.0,
	"offset": Vector2.ZERO,
	"fade": DEFAULT_FADE_RATIO,
	"crop_bottom": 0.0,
}

static var _cache: Dictionary = {}

static func get_tune(unit_id: String) -> Dictionary:
	var bid := CardData.base_card_id(unit_id)
	if FIGURE_TUNE.has(bid):
		return FIGURE_TUNE[bid]
	return DEFAULT_TUNE

static func get_entry(unit_id: String, star_level: int = 1) -> Dictionary:
	var bid := CardData.base_card_id(unit_id)
	var is_t3 := star_level >= 3
	var cache_key := "%s_%d" % [bid, 3 if is_t3 else 1]
	if _cache.has(cache_key):
		return _cache[cache_key]

	var src_tex: Texture2D = TarotRenderer.unit_texture(bid, 3 if is_t3 else 1)
	if src_tex == null:
		return {}

	var tune: Dictionary = get_tune(bid)
	var src_img: Image = src_tex.get_image()
	if src_img == null:
		var fallback := {
			"body_tex": src_tex,
			"sil_tex": src_tex,
			"size": src_tex.get_size(),
			"aspect": float(src_tex.get_width()) / maxf(1.0, float(src_tex.get_height())),
			"tune": tune,
		}
		_cache[cache_key] = fallback
		return fallback

	var img := src_img.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)

	# 1. 裁剪至非透明像素紧包围盒
	var used: Rect2i = img.get_used_rect()
	if not used.has_area():
		used = Rect2i(0, 0, img.get_width(), img.get_height())

	# 2. 按单位配置裁去底部多余平切段
	var crop_bot := clampf(float(tune.get("crop_bottom", 0.0)), 0.0, 0.30)
	if crop_bot > 0.001 and used.size.y > 16:
		var trim_px := int(roundf(float(used.size.y) * crop_bot))
		used.size.y = maxi(16, used.size.y - trim_px)

	var body_img: Image = img.get_region(used)

	# 3. 缩放到 ~256px 高度，避免原图过大占显存并加速像素级渐隐
	var cur_w := body_img.get_width()
	var cur_h := body_img.get_height()
	if cur_h > TARGET_HEIGHT and cur_w > 0:
		var scale_f := float(TARGET_HEIGHT) / float(cur_h)
		var dst_w := maxi(1, int(roundf(float(cur_w) * scale_f)))
		body_img.resize(dst_w, TARGET_HEIGHT, Image.INTERPOLATE_LANCZOS)

	var w := body_img.get_width()
	var h := body_img.get_height()

	# 4. 底部线性 alpha 渐隐（让半身/胸像底部柔和融入站台脚底雾光）
	var fade_ratio := clampf(float(tune.get("fade", DEFAULT_FADE_RATIO)), 0.0, 0.45)
	var fade_h := clampi(int(roundf(float(h) * fade_ratio)), 0, h)
	var fade_start := h - fade_h
	if fade_h > 0:
		for y in range(fade_start, h):
			var mult := clampf(float(h - 1 - y) / float(maxi(1, fade_h)), 0.0, 1.0)
			for x in range(w):
				var c := body_img.get_pixel(x, y)
				if c.a > 0.0:
					c.a *= mult
					body_img.set_pixel(x, y, c)

	# 5. 生成纯白等透明剪影图（用于 8 向外轮廓描边与受击/大招白闪）
	var sil_img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var a := body_img.get_pixel(x, y).a
			if a > 0.0:
				sil_img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))

	body_img.generate_mipmaps()
	sil_img.generate_mipmaps()
	var body_tex := ImageTexture.create_from_image(body_img)
	var sil_tex := ImageTexture.create_from_image(sil_img)

	var entry := {
		"body_tex": body_tex,
		"sil_tex": sil_tex,
		"size": Vector2(float(w), float(h)),
		"aspect": float(w) / maxf(1.0, float(h)),
		"tune": tune,
	}
	_cache[cache_key] = entry
	return entry

static func prewarm_units(unit_ids: Array[String], include_t3: bool = false) -> void:
	for uid: String in unit_ids:
		get_entry(uid, 1)
		if include_t3:
			get_entry(uid, 3)

static func prewarm_all(include_t3: bool = false) -> void:
	var ids: Array[String] = []
	for k in FIGURE_TUNE.keys():
		ids.append(str(k))
	prewarm_units(ids, include_t3)

static func clear_cache() -> void:
	_cache.clear()
