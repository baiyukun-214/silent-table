extends RefCounted
## Shared 720 × 1280 ornaments. Coordinates are relative to the current CanvasItem transform.

const SCREEN := Rect2(0, 0, 720, 1280)
const INK := Color("271916")
const GOLD := Color("f3d794")
const IVORY := Color("fff0d4")
const PAPER := "ui_torn_parchment_cta"
const STRIP := "ui_zine_skip_paper_btn"
const MEDAL := "ui_bronze_wax_medallion"
const MODAL := "ui_obsidian_filigree_modal"
const SERIF := preload("res://assets/fonts/NotoSerifSC-VF.ttf")
static var _fonts := {}
static var _glow: GradientTexture2D

static func serif(weight: int = 700) -> Font:
	if not _fonts.has(weight):
		var face := FontVariation.new()
		face.base_font = SERIF
		face.variation_opentype = {2003265652: weight}
		_fonts[weight] = face
	return _fonts[weight]

static func label(ci: CanvasItem, pos: Vector2, content: String, width: float, size: int, color := IVORY, weight := 700) -> void:
	var face := serif(weight)
	var measured := face.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if measured > width:
		size = maxi(10, floori(size * width / measured))
		measured = face.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := (pos + Vector2(-measured * 0.5, size * 0.36)).round()
	if color.get_luminance() > 0.26:
		ci.draw_string_outline(face, origin, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3 if size >= 28 else 2, Color(0.045, 0.025, 0.05, 0.92 * color.a))
	ci.draw_string(face, origin, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

static func art(ci: CanvasItem, key: String, box: Rect2, tint := Color.WHITE) -> void:
	var path := key if key.begins_with("res://") else "res://assets/ui/%s.png" % key
	ci.draw_texture_rect(TarotRenderer.get_tex(path), box, false, tint)

static func glow(ci: CanvasItem, center: Vector2, extent: Vector2, tint: Color) -> void:
	if _glow == null:
		_glow = GradientTexture2D.new()
		_glow.width = 128
		_glow.height = 128
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.gradient = Gradient.new()
		_glow.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	ci.draw_texture_rect(_glow, Rect2(center - extent * 0.5, extent), false, tint)

static func seal(ci: CanvasItem, center: Vector2, diameter: float) -> void:
	# The wax includes a transparent margin on both sides and a long drip below.
	art(ci, "ui_wax_seal_crimson", Rect2(center - Vector2(0.625, 0.5) * diameter, Vector2.ONE * diameter * 1.25))

static func primary(ci: CanvasItem, box: Rect2, content: String, size: int, enabled := true) -> void:
	var tint := Color.WHITE if enabled else Color(0.63, 0.60, 0.62)
	var diameter := minf(box.size.y * 0.89, box.size.x * 0.32)
	var paper := box.grow_individual(-diameter * 0.44, 0, 0, 0)
	art(ci, PAPER, paper, tint)
	seal(ci, Vector2(box.position.x + diameter * 0.54, box.get_center().y), diameter)
	var text_box := box.grow_individual(-diameter, 0, -box.size.x * 0.065, 0)
	label(ci, text_box.get_center(), content, text_box.size.x, size, INK, 900)

static func brass(ci: CanvasItem, box: Rect2, content: String, size: int, tint := Color.WHITE, text_fraction := 0.76) -> void:
	art(ci, "ui_btn_brass", box, tint)
	label(ci, box.get_center(), content, box.size.x * text_fraction, size, GOLD)

static func rule(ci: CanvasItem, center: Vector2, width: float) -> void:
	TarotRenderer.draw_fade_rule(ci, center, width, Color(GOLD, 0.7))
	art(ci, "ui_banner_scroll", Rect2(center - Vector2(41, 7), Vector2(82, 14)))

static func wager(ci: CanvasItem, rect: Rect2, selected := false, locked := false) -> void:
	var name := "ui_wager_bar_golden_selected" if selected else "ui_wager_bar_normal"
	var texture := TarotRenderer.get_tex("res://assets/ui/%s.png" % name)
	var bounds := rect.grow(7) if selected else rect
	ci.draw_texture_rect(texture, bounds, false, Color(0.64, 0.60, 0.60) if locked else Color.WHITE)
	# Tone down the parchment inside the lip, retaining its printed grain and the gold rim.
	var inset := Rect2(0.329, 0.17, 0.609, 0.66) if selected else Rect2(0.322, 0.105, 0.642, 0.79)
	var src := Rect2(texture.get_size() * inset.position, texture.get_size() * inset.size)
	var dst := Rect2(bounds.position + bounds.size * inset.position, bounds.size * inset.size)
	ci.draw_texture_rect_region(texture, dst, src, Color(0.15, 0.12, 0.17, 0.98))

static func corners(ci: CanvasItem) -> void:
	for x in [18, 702]:
		for y in [18, 1262]:
			TarotRenderer.draw_gothic_corner_flourish(ci, Vector2(x, y), signf(360 - x), signf(640 - y), 0.64)

static func chamber(ci: CanvasItem, dim: float) -> void:
	art(ci, "hub_silent_chamber_bg", SCREEN, Color(0.90, 0.88, 1.0))
	ci.draw_rect(SCREEN, Color(0.022, 0.014, 0.048, dim))

static func quote(ci: CanvasItem, content: String, y: float, size: int) -> void:
	var line := content
	if line.begins_with("「") and line.ends_with("」"):
		line = line.substr(1, line.length() - 2)
	var split := floori(line.length() * 0.5)
	var best := INF
	for i in range(1, line.length()):
		var cost := absf(float(i) - line.length() * 0.5)
		if "，。！？…—".contains(line[i - 1]):
			cost -= 7.0
		if "，。！？—…".contains(line[i]) or line[i - 1] == "「":
			cost += 10.0
		if cost < best:
			best = cost
			split = i
	var left := "「" + line.left(split)
	var right := line.substr(split) + "」"
	var fs := mini(size, floori(600.0 / maxi(left.length(), right.length())))
	label(ci, Vector2(360, y - fs * 0.67), left, 632, fs)
	label(ci, Vector2(360, y + fs * 0.67), right, 632, fs)

# Alternate dark and parchment letters on the cut-in and the draft heading.
static func headline(ci: CanvasItem, content: String, center: Vector2, width: float, angle: float, chapter := false) -> void:
	var stride := minf(134.0, width / maxi(1, content.length()))
	for i in range(content.length()):
		var offset := Vector2((i - (content.length() - 1) * 0.5) * stride, 0).rotated(angle)
		var paper := i % 2 == 0
		# Follow the sash with the baseline, keeping each cut-out nearly upright.
		var tilt := deg_to_rad(-2.4 if paper else 1.8)
		ci.draw_set_transform(center + offset, tilt if chapter else angle + tilt, Vector2.ONE)
		var r := Rect2(Vector2(-0.64, -0.62) * stride, Vector2(1.28, 1.24) * stride)
		if chapter and not paper:
			var tile := Rect2(Vector2(-0.54, -0.565) * stride, Vector2(1.08, 1.13) * stride)
			# Sample a near-square piece of paper to preserve the scale of its torn edge.
			var stock := TarotRenderer.get_tex("res://assets/ui/ui_paper_strip_rough.png")
			var cut := Rect2(885, 0, 445, 420)
			ci.draw_texture_rect_region(stock, tile.grow(1.1), cut, Color("a98a54"))
			# Compensate for the warm printed stock to keep the charcoal neutral.
			ci.draw_texture_rect_region(stock, tile, cut, Color("141118") * Color(1.08, 1.14, 1.29))
		else:
			art(ci, STRIP, r, Color.WHITE if paper else Color(0.09, 0.085, 0.11))
		var font_size := int(stride * (0.81 if chapter else 0.88))
		label(ci, Vector2.ZERO, content[i], stride * 0.99, font_size, INK if paper else IVORY, 900)
	ci.draw_set_transform(Vector2.ZERO)
