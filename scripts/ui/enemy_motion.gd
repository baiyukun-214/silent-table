extends RefCounted

# All impact state is visual. Dictionary identity distinguishes enemies sharing a cell.
const ASH := preload("res://assets/shaders/enemy_ash.gdshader")
const StrikeArt := preload("res://scripts/ui/strike_art.gd")
const MAX_FADES := 12
const MAX_DETAILED_HITS := 8
const VOLLEY_WINDOW := 0.065
const ARMOR := ["golem", "boss", "boss_final"]
const BOSS := ["boss", "boss_final"]
const AIR := ["raven", "wraith"]
enum Mark { FEATHER, ICE, STORM, VENOM, BLADE, STONE, SEAL }
var _pending: Array[Dictionary] = []
var _new_contact := false
var _limited := false
var _hits: Array[Dictionary] = []
var _fades: Array[Dictionary] = []
var _pool: Array[Sprite2D] = []

func setup(clip: Control) -> void:
	for i in range(MAX_FADES):
		var sprite := Sprite2D.new()
		var mat := ShaderMaterial.new()
		mat.shader = ASH
		sprite.material = mat
		sprite.z_index = 1
		sprite.visible = false
		clip.add_child(sprite)
		_pool.append(sprite)

func reset() -> void:
	_pending.clear()
	_new_contact = false
	_hits.clear()
	_fades.clear()

func advance(dt: float) -> void:
	if dt <= 0:
		return
	for list in [_hits, _fades]:
		for i in range(list.size() - 1, -1, -1):
			var fx: Dictionary = list[i]
			fx.age += dt
			if fx.age >= fx.duration:
				list.remove_at(i)
	_resolve_contacts(dt)

func _find(list: Array[Dictionary], enemy: Dictionary) -> int:
	for i in range(list.size()):
		if is_same(list[i].enemy, enemy):
			return i
	return -1

func _mark(source: String) -> int:
	match source:
		"owl": return Mark.FEATHER
		"wolf", "time_snare": return Mark.ICE
		"eagle", "storm_eagle", "keys": return Mark.STORM
		"scorpion", "plague_hydra", "poison": return Mark.VENOM
		"knight", "obsidian_seraph", "spike_trap": return Mark.BLADE
		"gargoyle", "colossus": return Mark.STONE
	return Mark.SEAL

func _tone(mark: int, source: String) -> Color:
	match mark:
		Mark.FEATHER: return CardData.COL_IVORY_LIGHT
		Mark.ICE: return CardData.COL_ICE
		Mark.STORM: return CardData.COL_STORM
		Mark.VENOM: return CardData.COL_POISON
		Mark.BLADE: return CardData.COL_UI_DANGER if source == "obsidian_seraph" else CardData.COL_GOLD_FX
		Mark.STONE: return CardData.COL_BRASS_LIGHT
	return CardData.COL_STORM if source == "prophet" else CardData.COL_AMBER

func _aim(origin: Vector2, target: Vector2) -> Vector2:
	var d := origin.direction_to(target) if origin.is_finite() else Vector2.UP
	return Vector2.UP if d.is_zero_approx() else d

# Merge hits on arrival. A slow arrow being fired must not erase melee recoil
# or delay a faster arrow that was already about to make contact.
func _resolve_contacts(dt: float) -> void:
	if not _new_contact and dt <= 0.0:
		return
	_new_contact = false
	for k in range(_pending.size() - 1, -1, -1):
		var fx := _pending[k]
		fx.age += dt
		if fx.age < 0.0 and not fx.enemy.get("dead", false):
			continue
		_pending.remove_at(k)
		if fx.enemy.get("dead", false) or fx.age >= fx.duration:
			continue
		fx.dir = _aim(fx.origin, fx.enemy.pos)
		var i := _find(_hits, fx.enemy)
		if i >= 0:
			var prev := _hits[i]
			if absf(float(prev.age) - float(fx.age)) < VOLLEY_WINDOW:
				# Preserve the first contact frame and the strongest stroke.
				if prev.power >= fx.power:
					prev.age = maxf(prev.age, fx.age)
					continue
				fx.age = maxf(prev.age, fx.age)
			elif fx.age > prev.age:
				# A long frame can deliver two hits out of launch order.
				continue
			_hits.remove_at(i)
		_hits.append(fx)

func impact(enemy: Dictionary, origin: Vector2, source: String, strong: bool, lethal: bool) -> void:
	var kind: String = enemy.kind
	var mark := _mark(source)
	var tone := _tone(mark, source)
	if not lethal:
		_new_contact = true
		_pending.append({"enemy": enemy, "age": 0.0, "duration": 0.26 if kind in ARMOR else 0.21,
			"origin": origin, "mark": mark, "tone": tone, "strong": strong,
			"power": (1.26 if strong else 1.0) * (1.13 if mark == Mark.STONE else 1.0)})
		return
	var i := _find(_hits, enemy)
	if i >= 0:
		_hits.remove_at(i)
	for k in range(_pending.size() - 1, -1, -1):
		if is_same(_pending[k].enemy, enemy):
			_pending.remove_at(k)
	var boss := kind in BOSS
	if _fades.size() >= MAX_FADES:
		var discard := 0
		for k in range(_fades.size()):
			if _fades[k].kind not in BOSS:
				discard = k
				break
		_fades.remove_at(discard)
	var p: Vector2 = enemy.pos
	var size := TarotRenderer.enemy_size(kind) * TarotRenderer.enemy_scale(enemy)
	_fades.append({"enemy": enemy, "kind": kind, "dir": _aim(origin, p), "pos": p,
		"center": p + TarotRenderer.enemy_bob(kind, enemy.wobble) - Vector2.DOWN * size * 0.02,
		"mark": mark, "power": 1.35 if boss else 1.16, "strong": true,
		"size": size, "tone": tone, "age": 0.0, "duration": 0.62 if boss else (0.43 if kind in ARMOR else 0.37),
		"seed": fposmod(p.x * 0.11 + p.y * 0.37 + float(enemy.wobble), 67.0)})

# The damage has been applied. Hold the visible contact until its missile arrives.
func await_contact(enemy: Dictionary, seconds: float) -> bool:
	var list := _fades if enemy.get("dead", false) else _pending
	for i in range(list.size() - 1, -1, -1):
		if is_same(list[i].enemy, enemy) and list[i].age == 0.0:
			list[i].age = -seconds
			return true
	return false

func pose(enemy: Dictionary) -> Vector4:
	_resolve_contacts(0.0)
	var i := _find(_hits, enemy)
	if i < 0:
		return Vector4.ZERO
	var fx := _hits[i]
	var u := float(fx.age) / float(fx.duration)
	var kind: String = enemy.kind
	var heavy := kind in ARMOR
	var force := 0.34 if kind in BOSS else (0.51 if heavy else (1.18 if kind in AIR else 1.0))
	var light := 1.0 - smoothstep(0.035, 0.42, u)
	if _limited:
		return Vector4(0.0, 0.0, 0.0, 0.30 * light)
	# Hit, displacement, then a short counterweight as the feet catch.
	var pulse := smoothstep(-0.04, 0.26 if heavy else 0.16, u) * (1.0 - smoothstep(0.24, 0.75, u))
	var rebound := smoothstep(0.53, 0.72, u) * (1.0 - smoothstep(0.72, 1.0, u))
	var kick := (pulse - rebound * (0.08 if heavy else 0.15)) * force * float(fx.power)
	var v: Vector2 = fx.dir
	var offset := v * kick * 8.5
	if not heavy:
		offset.y -= sin(PI * u) * (3.0 if kind in AIR else 1.5)
	var tilt := (v.x * 0.115 + v.y * 0.031) * kick
	return Vector4(offset.x, offset.y, tilt, light * (1.0 if fx.strong else 0.80))

# Let the last silhouette burn through before the reward screen covers the board.
func finishing() -> bool:
	for fx: Dictionary in _fades:
		if fx.age < fx.duration * 0.74:
			return true
	return false

func sync(visible: bool, offset: Vector2, motion_limited: bool = false) -> void:
	_limited = motion_limited
	_resolve_contacts(0.0)
	for i in range(_pool.size()):
		var sprite := _pool[i]
		sprite.visible = visible and i < _fades.size()
		if not sprite.visible:
			continue
		var fx := _fades[i]
		var u := maxf(0.0, float(fx.age) / float(fx.duration))
		var d: Vector2 = fx.dir
		var heavy: bool = fx.kind in ARMOR
		var drift := 0.0 if _limited else smoothstep(0, 0.36, u) * (6.0 if heavy else 12.0)
		var fall := 0.0 if _limited else (-19.0 if fx.kind in AIR else 14.0) * u * u
		sprite.position = fx.center + offset + d * drift + Vector2.DOWN * fall
		sprite.rotation = (d.x + d.y * 0.25) * drift * 0.014
		sprite.texture = TarotRenderer.get_tex("res://assets/enemies/%s.png" % fx.kind)
		if sprite.texture == null:
			sprite.visible = false
			continue
		sprite.scale = Vector2.ONE * float(fx.size) / sprite.texture.get_width()
		var mat := sprite.material as ShaderMaterial
		mat.set_shader_parameter("progress", u)
		mat.set_shader_parameter("seed", fx.seed)
		mat.set_shader_parameter("tone", fx.tone)
		mat.set_shader_parameter("axis", d if fx.kind not in AIR else Vector2.UP)
		mat.set_shader_parameter("armored", heavy)
		var heat := 0.0 if _limited or fx.age < 0.0 else 1.0 - smoothstep(0.0, 0.21, u)
		sprite.modulate = Color(1.0 + heat * 0.38, 1.0 + heat * 0.28, 1.0 + heat * 0.16, 0.90 if fx.kind == "wraith" else 1.0)

# The larger trails and bursts belong to VfxEngine. Keep this stroke on the
# near side of the body so the contact survives overlapping spell effects.
func draw_hit_slices(ci: CanvasItem, reduced_motion: bool = false) -> void:
	_resolve_contacts(0.0)
	var budget := MAX_DETAILED_HITS
	for list in [_fades, _hits]:
		for k in range(list.size() - 1, -1, -1):
			var fx: Dictionary = list[k]
			var duration := 0.176 if fx.strong else 0.142
			if fx.age < 0.0 or fx.age >= duration or (not fx.has("pos") and fx.enemy.get("dead", false)):
				continue
			var u := float(fx.age) / duration
			var p: Vector2 = fx.get("pos", fx.enemy.pos)
			var d: Vector2 = fx.dir
			var col: Color = fx.tone
			var a := 1.0 - smoothstep(0.09, 1.0, u)
			if reduced_motion or _limited or budget <= 0:
				ci.draw_line(p - d * 17, p + d * 6, Color(col, a * 0.63), 3, true)
				continue
			budget -= 1
			_draw_contact(ci, fx, p, d, col, u, a)

func _draw_contact(ci: CanvasItem, fx: Dictionary, p: Vector2, d: Vector2, tone: Color, u: float, alpha: float) -> void:
	var side := d.orthogonal()
	var intensity: float = fx.power
	var reach := 1.0 - pow(1.0 - u, 3.0)
	var center := p - d * (9.0 - 7.0 * reach)
	var highlight := tone.lerp(Color.WHITE, 0.81)
	var length := (12.0 + 15.0 * reach) * intensity
	var glow := Vector2.ONE * (19.0 + 9.0 * reach) * intensity
	ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(center - glow, glow * 2.0), false, Color(tone, 0.78 * alpha))
	if fx.strong:
		# A short crescent on the incoming edge gives heavy blows a second beat.
		var front := d.angle() + PI
		ci.draw_arc(p, 9 + 18 * reach, front - 0.88, front + 0.88, 10, Color(tone, 0.82 * alpha), 2.2, true)
	match fx.mark:
		Mark.STORM:
			for sign_y: float in [-1.0, 1.0]:
				var branch := side * sign_y * length
				var bolt := PackedVector2Array([center, center + branch * 0.46 - d * 6.0,
					center + branch * 0.53 + d * 2.5, center + branch + d * 9.0])
				ci.draw_polyline(bolt, Color(tone, 0.60 * alpha), 4.4, true)
				ci.draw_polyline(bolt, Color(highlight, alpha), 1.65, true)
		Mark.ICE:
			# Three splinters rebound against the incoming direction.
			for k in range(-1, 2):
				var ray := -d.rotated(k * 0.80)
				var tip := center + ray * length * (0.86 if k else 1.1)
				StrikeArt.facet(ci, center + ray * 7.0 * reach, tip, 4.3 - u * 2.3, tone, alpha)
		Mark.VENOM:
			for k in range(3):
				var ray := -d.rotated(float(k - 1) * 1.21)
				var at := center + ray * length * (0.70 + 0.12 * k) + Vector2.DOWN * (22 * u * u - 14 * u)
				var radius := (4.7 - k * 0.65) * (1.0 - 0.40 * u)
				ci.draw_circle(at, radius, Color(tone, 0.95 * alpha), true, -1.0, true)
				ci.draw_circle(at - Vector2.ONE * radius * 0.32, radius * 0.43, Color(highlight, alpha), true, -1.0, true)
		Mark.BLADE, Mark.STONE:
			var cut := d.rotated(0.80 if fx.mark == Mark.BLADE else -1.28)
			var extent := cut * length * 1.13
			var width := 5.3 if fx.mark == Mark.STONE else 2.9
			StrikeArt.facet(ci, center - extent, center + extent, width, tone, alpha)
			StrikeArt.facet(ci, center + extent * 0.68, center - extent, width * 0.72, highlight, alpha)
		Mark.FEATHER:
			# Split barbs stay visible as the ivory shaft disappears.
			for sign_y: float in [-1.0, 1.0]:
				var tip := center + (side * sign_y - d) * length * 0.72
				StrikeArt.facet(ci, center - d * 3, tip, 2.5, tone, alpha)
		Mark.SEAL:
			StrikeArt.facet(ci, center - side * length * 0.60, center + side * length * 0.60, 3.5, tone, alpha)
	ci.draw_line(center - d * length * 0.74, center + d * length * 0.53, Color(highlight, alpha), 2.2 * intensity, true)

func draw_fragments(ci: CanvasItem, reduced_motion: bool = false) -> void:
	if reduced_motion or _limited:
		return
	for fx: Dictionary in _fades:
		var u := float(fx.age) / float(fx.duration)
		if u < 0.07:
			continue
		var heavy: bool = fx.kind in ARMOR
		var boss: bool = fx.kind in BOSS
		var p: Vector2 = fx.pos
		var tone: Color = fx.tone
		var size: float = fx.size
		var smoke := Vector2(size * 0.50, size * 0.27)
		var loc := p + Vector2.DOWN * size * 0.20
		ci.draw_texture_rect(VfxTextures.smoke_puff(), Rect2(loc - smoke, smoke * 2), false,
			Color(CardData.COL_INK, 0.63 * sin(PI * u)))
		# Large group kills share a fixed particle budget. The last few embers
		# lift off behind the ash edge after the initial spray has dissipated.
		var chips := 20 if boss else (12 if heavy else 9)
		if not boss:
			chips = mini(chips, maxi(4, floori(54.0 / _fades.size())))
		for k in range(chips):
			var phase := float(fx.seed) + float(k) * 2.40
			var ember := k % 4 == 0
			var lag := 0.30 if ember else 0.08
			var t := clampf((u - lag - 0.09 * cos(phase)) * (1.55 if ember else 1.35), 0, 1)
			var alpha := sin(t * PI)
			if alpha < 0.03:
				continue
			var v := Vector2.from_angle(phase)
			var reach := size * (0.30 + 0.12 * sin(phase * 4)) * (0.24 + 1.0 - pow(1.0 - t, 2.0))
			var at: Vector2 = p + (v + fx.dir * 0.30) * reach
			if ember:
				at += Vector2(5 * sin(phase + t * 4), -33 * t * t)
			else:
				at.y += (62.0 * t * t - 20.0 * t) if heavy else -t * (48.0 if fx.kind in AIR else 29.0)
			var length := (7.5 if heavy else 4.2) * (1.0 - t * 0.7)
			var dir := v.rotated(t * 3) if heavy else Vector2(sin(phase + t * 4.0) * 0.55, -1)
			var light := tone.lerp(CardData.COL_UI_TEXT, 0.62)
			var tip := at + dir * length
			var edge := dir.orthogonal() * length * (0.70 if heavy else 0.38)
			ci.draw_polygon(PackedVector2Array([tip, at - edge, at - dir * length, at + edge]),
				PackedColorArray([Color(light, alpha), Color(tone, alpha), Color(CardData.COL_INK, alpha), Color(tone, alpha * 0.34)]))
			if ember:
				ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(at - Vector2(8,8), Vector2(16,16)), false, Color(tone, alpha * 0.71))
