class_name SilentTableCardShowcase
extends RefCounted

## Shared resource and portrait helpers for the card inspector, world hub and
## end-screen MVP showcase. Keeping the cache work here lets main.gd focus on
## phase state and input while preserving the existing visual nodes.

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

static func portrait_source_rect(texture: Texture2D) -> Rect2:
	# Several painted portraits include intentional transparent breathing room.
	# Cropping that room at draw time keeps the visible character height aligned
	# across cards, the hub showcase and the result MVP frame without touching the
	# source art or changing any resource paths.
	if texture == null:
		return Rect2()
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

static func make_portrait_atlas(texture: Texture2D) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = portrait_source_rect(texture)
	return atlas

static func configure_portrait_sprite(sprite: Sprite2D, texture: Texture2D, rect: Rect2, shader_material: ShaderMaterial, time_sec: float, accent: Color) -> void:
	if sprite == null or texture == null:
		return
	var source := portrait_source_rect(texture)
	sprite.texture = make_portrait_atlas(texture)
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
