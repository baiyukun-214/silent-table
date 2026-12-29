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

static func configure_inspector_shader(shader_material: ShaderMaterial, time_sec: float, tilt: Vector2, accent: Color, star_level: int) -> void:
	var warm_gold := accent.lerp(CardData.COL_GOLD_BRIGHT, 0.45)
	var mirror_str := 0.96 if star_level >= 3 else 0.88
	var sparkle_str := 0.86 if star_level >= 3 else 0.72
	configure_portrait_shader(shader_material, time_sec, tilt, warm_gold, mirror_str, sparkle_str)

static func build_dossier_summary(card_id: String, data: Dictionary, codex_d: Dictionary, custom_fusion: Dictionary, preview_star: int, detail_hint: String, is_preview_mode: bool = false) -> Dictionary:
	var base_id := CardData.base_card_id(card_id)
	var ctype := int(data.get("type", CardData.CardType.UNIT))
	var is_unit := (ctype == CardData.CardType.UNIT)
	var is_custom_omni := (not custom_fusion.is_empty() and not bool(custom_fusion.get("is_mythic", true)))
	var display_name := str(data.get("name", card_id))
	var short_name := str(data.get("short", "")).strip_edges()

	# 3★ 预览态：基于临时副本直接复用 CardData.ascend_fusion，不修改原始卡牌字典与战斗数据
	var display_data: Dictionary = data
	var cur_star := int(data.get("star", data.get("tier", 1)))
	if is_unit and is_preview_mode and preview_star >= 3 and cur_star < 3:
		var temp_base: Dictionary = CardData.make_mythic_unit_fusion(base_id)
		if temp_base.is_empty():
			temp_base = data.duplicate(true)
		var sac_id := "knight"
		for f_rec: Dictionary in CardData.FUSIONS:
			if str(f_rec.get("result", "")) == base_id:
				sac_id = str(f_rec.get("a", "knight"))
				break
		var ascended := CardData.ascend_fusion(temp_base, sac_id)
		if not ascended.is_empty():
			display_data = ascended

	# 1) 稳定的档案编号（storm_eagle 默认映射 042 呼应设计稿，其余按卡牌键序稳定生成）
	var dossier_idx := 42
	if base_id != "storm_eagle":
		var keys: Array = CardData.CARDS.keys()
		keys.sort()
		var pos := keys.find(base_id)
		dossier_idx = 1 + (pos if pos >= 0 else absi(base_id.hash()) % 99)
	var dossier_no := "DOSSIER NO. %03d" % dossier_idx

	# 2) 左上撕纸品阶标签（支持形态预览时明确标注「预览」，不暗示触发战斗升级）
	var tier := int(data.get("tier", 1))
	var tier_badge := ""
	var type_cn := "秘仪"
	if is_unit:
		type_cn = "神兽" if tier >= 2 else "守卫"
		if is_preview_mode:
			tier_badge = ("冠位预览 · %d★" % preview_star) if preview_star >= 3 else ("原典预览 · %d★" % preview_star)
		else:
			tier_badge = ("原典合体 · %d★" % preview_star) if tier >= 2 else ("守卫档案 · %d★" % preview_star)
	elif ctype == CardData.CardType.WEAPON:
		type_cn = "圣器"
		tier_badge = "圣器武装 · 铭刻"
	elif ctype == CardData.CardType.TRAP:
		type_cn = "暗牌"
		tier_badge = "暗牌陷阱 · 连锁"
	else:
		type_cn = "术法"
		tier_badge = "星象术法 · 秘仪"

	# 3) 下方卷宗顶部配方/称号
	var formula_parts: Array[String] = []
	var formula_heading := ""
	if is_unit and not is_custom_omni:
		for f: Dictionary in CardData.FUSIONS:
			if str(f.get("result", "")) == base_id:
				var aid := str(f.get("a", ""))
				var bid := str(f.get("b", ""))
				var aname := str(CardData.CARDS.get(aid, {}).get("name", aid))
				var bname := str(CardData.CARDS.get(bid, {}).get("name", bid))
				formula_parts = [aname, bname, display_name]
				formula_heading = "%s × %s = %s" % [aname, bname, display_name]
				break
	if formula_heading == "":
		if is_unit and not codex_d.is_empty() and not is_custom_omni:
			var t_str := str(codex_d.get("title", "")).strip_edges()
			formula_heading = (t_str + " · " + display_name) if t_str != "" else display_name
		elif is_custom_omni and detail_hint.strip_edges() != "":
			formula_heading = detail_hint.strip_edges()
		else:
			formula_heading = display_name

	# 4) 三枚古铜蜡封圆章真实数值（守卫使用攻/速/射程，避免 0 费神兽尴尬的「灵气 0」）
	var stat_medals: Array = []
	if is_unit:
		var atk_val := int(roundf(float(display_data.get("dmg", display_data.get("atk", 0)))))
		var rate_val := maxf(0.25, float(display_data.get("rate", 1.0)))
		var spd_val := 1.0 / rate_val
		var rng_val := float(display_data.get("range", 0.0))
		stat_medals = [
			["攻", str(atk_val)],
			["速", "%.1f" % spd_val],
			["射程", "%.1f格" % rng_val],
		]
	else:
		stat_medals = [
			["灵气", str(int(display_data.get("cost", 0)))],
			["牌点", CardData.get_poker_label(card_id)],
			["品阶", type_cn],
		]

	# 5) 底部撕纸技能条 + 精炼档案补充
	var skill_line := ""
	var lore_line := ""
	if is_unit and not codex_d.is_empty() and not is_custom_omni:
		var badge_txt := short_name if short_name != "" else display_name
		var raw_note := str(codex_d.get("crown_note" if preview_star >= 3 else "deploy_line", "")).strip_edges()
		raw_note = raw_note.replace("「", "").replace("」", "")
		skill_line = "【%s】%s" % [badge_txt, raw_note if raw_note != "" else detail_hint]
		lore_line = str(codex_d.get("dossier", "")).strip_edges()
		if lore_line.length() > 56:
			var p_end := lore_line.find("。")
			if p_end >= 12 and p_end <= 56:
				lore_line = lore_line.substr(0, p_end + 1)
			else:
				lore_line = lore_line.substr(0, 55) + "…"
	else:
		var badge_txt2 := short_name if short_name != "" else type_cn
		skill_line = "【%s】%s" % [badge_txt2, detail_hint.strip_edges()]
		lore_line = str(CardData.CARD_LORE.get(base_id, CardData.CARD_LORE.get(card_id, ""))).strip_edges()
		if lore_line.length() > 56:
			var p_end2 := lore_line.find("。")
			if p_end2 >= 12 and p_end2 <= 56:
				lore_line = lore_line.substr(0, p_end2 + 1)
			else:
				lore_line = lore_line.substr(0, 55) + "…"

	return {
		"dossier_no": dossier_no,
		"tier_badge": tier_badge,
		"formula_heading": formula_heading,
		"formula_parts": formula_parts,
		"stat_medals": stat_medals,
		"skill_line": skill_line,
		"lore_line": lore_line,
		"type_cn": type_cn,
	}

static func draw_portrait_fallback(ci: CanvasItem, texture: Texture2D, rect: Rect2, tint: Color = Color.WHITE) -> void:
	if ci == null or texture == null or rect.size.x <= 1.0 or rect.size.y <= 1.0:
		return
	ci.draw_texture_rect_region(texture, rect, portrait_source_rect(texture), tint)
