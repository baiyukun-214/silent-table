class_name SilentTableCardShowcase
extends RefCounted

const BoardFigures = preload("res://scripts/ui/figure_cache.gd")

## Shared resource and portrait helpers for the card inspector, world hub and
## end-screen MVP showcase. Keeping the cache work here lets main.gd focus on
## phase state and input while preserving the existing visual nodes.

# Centre of the face and half-width of a close-up, in uncropped texture UVs.
# The board, race and cut-in share the same artwork, including crown variants.
const PORTRAIT_FOCUS := {
	"knight": Vector3(0.51, 0.24, 0.162),
	"eagle": Vector3(0.445, 0.325, 0.182),
	"obsidian_seraph": Vector3(0.50, 0.39, 0.158),
	"plague_hydra": Vector3(0.49, 0.285, 0.157),
	"storm_eagle": Vector3(0.59, 0.41, 0.142),
	"prophet": Vector3(0.52, 0.38, 0.275),
	"wolf": Vector3(0.47, 0.24, 0.208),
	"colossus": Vector3(0.49, 0.22, 0.164),
	"gargoyle": Vector3(0.46, 0.365, 0.175),
	"scorpion": Vector3(0.54, 0.318, 0.205),
	"owl": Vector3(0.484, 0.30, 0.236),
	"stag": Vector3(0.47, 0.248, 0.165),
}

# Only fade cut edges of floating portraits. Leave framed cards and all
# complete silhouettes intact, including the fine tips of the painted wings.
const CUT_EDGES := {
	"owl": Vector3(0.055, 0, 0.135),
	"wolf": Vector3(0, 0.10, 0.11),
	"eagle": Vector3(0, 0, 0.08),
	"scorpion": Vector3(0, 0, 0.085),
	"obsidian_seraph": Vector3(0.038, 0, 0.08),
	"prophet": Vector3(0.043, 0.035, 0),
}

static func is_crown_portrait(texture: Texture2D) -> bool:
	return texture != null and texture.resource_path.ends_with("_t3.webp")

static func portrait_focus(uid: String, texture: Texture2D = null) -> Vector3:
	var focus: Vector3 = PORTRAIT_FOCUS.get(uid.trim_suffix("_t3"), Vector3(0.50, 0.32, 0.26))
	if is_crown_portrait(texture):
		# Keep the eyes in frame while allowing room for the new headpieces.
		focus.y -= 0.025
		focus.z *= 1.12
	return focus

static func prewarm_resources() -> void:
	var warm_paths: Array[String] = [
		"res://assets/shaders/portrait_alive.gdshader",
		"res://assets/shaders/table_atmosphere.gdshader",
		"res://assets/ui/card_base_t1.png",
		"res://assets/ui/card_base_t2.png",
		"res://assets/units/obsidian_seraph.png",
		"res://assets/units/prophet.png",
		"res://assets/units/storm_eagle.png",
		"res://assets/units/wolf.png",
		"res://assets/units/owl.png",
	]
	for resource_path: String in warm_paths:
		ResourceLoader.load(resource_path, "", ResourceLoader.CACHE_MODE_REUSE)
	# 预热棋盘守卫抠图站台缓存（1★/2★ 基础立绘），避免首次出牌掉帧
	BoardFigures.prewarm_all(false)

static func portrait_source_rect(texture: Texture2D) -> Rect2:
	# Several painted portraits include intentional transparent breathing room.
	# Cropping that room at draw time keeps the visible character height aligned
	# across cards, the hub showcase and the result MVP frame without touching the
	# source art or changing any resource paths.
	if texture == null:
		return Rect2()
	# The new crown ornaments use the margins of the original portraits.
	if is_crown_portrait(texture):
		return Rect2(Vector2.ZERO, texture.get_size())
	var key := texture.resource_path.get_file().get_basename().trim_suffix("_t3")
	var crops := {
		"colossus": Rect2(0.0, 12.0, 626.0, 942.0),
		"gargoyle": Rect2(0.0, 40.0, 640.0, 920.0),
		"plague_hydra": Rect2(0.0, 30.0, 624.0, 920.0),
		"prophet": Rect2(0.0, 116.0, 640.0, 814.0),
		"scorpion": Rect2(0.0, 40.0, 640.0, 920.0),
		"stag": Rect2(0.0, 5.0, 640.0, 955.0),
		"storm_eagle": Rect2(0.0, 12.0, 640.0, 948.0),
		"wolf": Rect2(56.0, 28.0, 584.0, 932.0),
	}
	return crops.get(key, Rect2(0.0, 0.0, float(texture.get_width()), float(texture.get_height())))

static func make_portrait_atlas(texture: Texture2D, region := Rect2()) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = region if region.has_area() else portrait_source_rect(texture)
	return atlas

static func configure_portrait_sprite(sprite: Sprite2D, texture: Texture2D, rect: Rect2, shader_material: ShaderMaterial, time_sec: float, accent: Color, unframed: bool = false, region := Rect2()) -> void:
	if sprite == null or texture == null:
		return
	var source := region if region.has_area() else portrait_source_rect(texture)
	var current_atlas := sprite.texture as AtlasTexture
	if current_atlas == null or current_atlas.atlas != texture or current_atlas.region != source:
		sprite.texture = make_portrait_atlas(texture, source)
		if shader_material != null:
			var uid := texture.resource_path.get_file().get_basename().trim_suffix("_t3")
			shader_material.set_shader_parameter("edge_fade", CUT_EDGES.get(uid, Vector3.ZERO) if unframed else Vector3.ZERO)
	sprite.position = rect.get_center()
	# Preserve the painted proportions while normalising visible height. A small
	# amount of side overhang is intentional for the broken-frame presentation.
	var portrait_scale := rect.size.y / maxf(1.0, source.size.y)
	sprite.scale = Vector2(portrait_scale, portrait_scale)
	sprite.visible = true
	if shader_material != null:
		shader_material.set_shader_parameter("time_sec", time_sec)
		shader_material.set_shader_parameter("glint_pos", sin(time_sec * 0.55) * 0.8)
		shader_material.set_shader_parameter("mirror_strength", 0.82)
		shader_material.set_shader_parameter("sparkle_strength", 0.62)
		shader_material.set_shader_parameter("glint_color", accent)

static func configure_portrait_shader(shader_material: ShaderMaterial, time_sec: float, tilt: Vector2, accent: Color, mirror_strength: float = 0.78, sparkle_strength: float = 0.62) -> void:
	if shader_material == null:
		return
	shader_material.set_shader_parameter("time_sec", time_sec)
	shader_material.set_shader_parameter("glint_pos", clampf(tilt.x * 0.90 + tilt.y * 0.45, -1.4, 1.4))
	shader_material.set_shader_parameter("mirror_strength", mirror_strength)
	shader_material.set_shader_parameter("sparkle_strength", sparkle_strength)
	shader_material.set_shader_parameter("glint_color", accent)

static func draw_portrait_fallback(ci: CanvasItem, texture: Texture2D, rect: Rect2, tint: Color = Color.WHITE) -> void:
	if ci == null or texture == null or rect.size.x <= 1.0 or rect.size.y <= 1.0:
		return
	ci.draw_texture_rect_region(texture, rect, portrait_source_rect(texture), tint)
