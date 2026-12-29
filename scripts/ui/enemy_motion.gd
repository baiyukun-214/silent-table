extends RefCounted

# All impact state is visual. Dictionary identity distinguishes enemies sharing a cell.
const ASH := preload("res://assets/shaders/enemy_ash.gdshader")
const MAX_FADES := 12
const ARMOR := ["golem", "boss", "boss_final"]
const BOSS := ["boss", "boss_final"]
const AIR := ["raven", "wraith"]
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

func _find(list: Array[Dictionary], enemy: Dictionary) -> int:
	for i in range(list.size()):
		if is_same(list[i].enemy, enemy):
			return i
	return -1

func impact(enemy: Dictionary, origin: Vector2, source: String, strong: bool, lethal: bool) -> void:
	var kind: String = enemy.kind
	var i := _find(_hits, enemy)
	var aim := origin.direction_to(enemy.pos) if origin.is_finite() else Vector2.UP
	if aim.is_zero_approx():
		aim = Vector2.UP
	var power := 1.24 if strong else 1.0
	if i >= 0:
		var previous := _hits[i]
		if not lethal and previous.age >= 0 and previous.age < 0.065:
			# A simultaneous volley is one readable recoil.
			previous.power = maxf(previous.power, power)
			return
		_hits.remove_at(i)
	if not lethal:
		_hits.append({"enemy": enemy, "age": 0.0, "duration": 0.26 if kind in ARMOR else 0.21,
			"dir": aim, "power": power, "strong": strong})
		return
	var boss := kind in BOSS
	if _fades.size() >= MAX_FADES:
		var discard := 0
		for k in range(_fades.size()):
			if _fades[k].kind not in BOSS:
				discard = k
				break
		_fades.remove_at(discard)
	var tone := CardData.COL_AMBER
	if boss or source == "obsidian_seraph":
		tone = CardData.COL_WAX_LIGHT
	elif source in ["wolf", "storm_eagle"] or enemy.get("freeze", 0.0) > 0.0:
		tone = CardData.COL_ICE
	elif source in ["scorpion", "plague_hydra", "poison"]:
		tone = CardData.COL_POISON
	elif kind in AIR:
		tone = CardData.COL_STORM
	var p: Vector2 = enemy.pos
	var size := TarotRenderer.enemy_size(kind) * TarotRenderer.enemy_scale(enemy)
	_fades.append({"enemy": enemy, "kind": kind, "dir": aim, "pos": p,
		"center": p + TarotRenderer.enemy_bob(kind, enemy.wobble) - Vector2.DOWN * size * 0.02,
		"size": size, "tone": tone, "age": 0.0, "duration": 0.62 if boss else (0.43 if kind in ARMOR else 0.37),
		"seed": fposmod(p.x * 0.11 + p.y * 0.37 + float(enemy.wobble), 67.0)})

# The damage has been applied. Hold the visible contact until its missile arrives.
func await_contact(enemy: Dictionary, seconds: float) -> bool:
	var list := _fades if enemy.get("dead", false) else _hits
	var i := _find(list, enemy)
	if i < 0 or list[i].age > 0:
		return false
	list[i].age = -seconds
	return true

func pose(enemy: Dictionary) -> Vector4:
	var i := _find(_hits, enemy)
	if i < 0 or _hits[i].age < 0:
		return Vector4.ZERO
	var fx := _hits[i]
	var u := float(fx.age) / float(fx.duration)
	var kind: String = enemy.kind
	var heavy := kind in ARMOR
	var force := 0.34 if kind in BOSS else (0.51 if heavy else (1.18 if kind in AIR else 1.0))
	var pulse := smoothstep(-0.06, 0.26 if heavy else 0.18, u) * (1.0 - smoothstep(0.19, 1.0, u))
	var kick := pulse * force * float(fx.power)
	var v: Vector2 = fx.dir
	var offset := v * kick * 8.5
	if not heavy:
		offset.y -= sin(PI * u) * (3.0 if kind in AIR else 1.5)
	var tilt := (v.x * 0.115 + v.y * 0.031) * kick
	return Vector4(offset.x, offset.y, tilt, 1.0 - smoothstep(0.03, 0.49, u))

# Let the last silhouette burn through before the reward screen covers the board.
func finishing() -> bool:
	for fx: Dictionary in _fades:
		if fx.age < fx.duration * 0.74:
			return true
	return false

func sync(visible: bool, offset: Vector2) -> void:
	for i in range(_pool.size()):
		var sprite := _pool[i]
		sprite.visible = visible and i < _fades.size()
		if not sprite.visible:
			continue
		var fx := _fades[i]
		var u := maxf(0.0, float(fx.age) / float(fx.duration))
		var d: Vector2 = fx.dir
		var heavy: bool = fx.kind in ARMOR
		var drift := smoothstep(0, 0.40, u) * (6.0 if heavy else 12.0)
		var fall := (-19.0 if fx.kind in AIR else 14.0) * u * u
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
		sprite.modulate.a = 0.90 if fx.kind == "wraith" else 1.0

# 飞弹/打击命中时的偏来向短切光（0–130 ms，清晰表达受击来向）
func draw_hit_slices(ci: CanvasItem, reduced_motion: bool = false) -> void:
	for fx: Dictionary in _hits:
		var age := float(fx.get("age", -1.0))
		if age < 0.0 or age > 0.13:
			continue
		var enemy: Dictionary = fx.enemy
		if enemy.is_empty():
			continue
		var p: Vector2 = enemy.get("pos", Vector2.ZERO)
		var d: Vector2 = fx.dir
		var u := clampf(age / 0.13, 0.0, 1.0)
		var a := (1.0 - u) * (0.55 if reduced_motion else 0.92)
		var pwr := float(fx.get("power", 1.0))
		var len_px := lerpf(16.0, 30.0, clampf(pwr - 0.6, 0.0, 1.0)) * (0.65 + 0.35 * (1.0 - u))
		var side := d.orthogonal()
		var center := p - d * 10.0
		var tip_f := center + d * (len_px * 0.55) + side * (len_px * 0.38)
		var tip_b := center - d * (len_px * 0.55) - side * (len_px * 0.38)
		ci.draw_line(tip_b, tip_f, Color(CardData.COL_GOLD_BRIGHT, a * 0.55), 4.6 * (1.0 - u * 0.5), true)
		ci.draw_line(tip_b, tip_f, Color(1.0, 0.97, 0.90, a), 1.9, true)

func draw_fragments(ci: CanvasItem, reduced_motion: bool = false) -> void:
	if reduced_motion:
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
		for k in range(23 if boss else (13 if heavy else 10)):
			var phase := float(fx.seed) + float(k) * 2.40
			var t := clampf((u - 0.08 - 0.13 * cos(phase)) * 1.35, 0, 1)
			var alpha := sin(t * PI)
			if alpha < 0.03:
				continue
			var v := Vector2.from_angle(phase)
			var reach := size * (0.30 + 0.12 * sin(phase * 4)) * (0.24 + 1.0 - pow(1.0 - t, 2.0))
			var at: Vector2 = p + (v + fx.dir * 0.30) * reach
			at.y += (62.0 * t * t - 20.0 * t) if heavy else -t * (48.0 if fx.kind in AIR else 29.0)
			var length := (7.5 if heavy else 4.2) * (1.0 - t * 0.7)
			var dir := v.rotated(t * 3) if heavy else Vector2(sin(phase + t * 4.0) * 0.55, -1)
			var light := tone.lerp(CardData.COL_UI_TEXT, 0.62)
			var tip := at + dir * length
			var edge := dir.orthogonal() * length * (0.70 if heavy else 0.38)
			ci.draw_polygon(PackedVector2Array([tip, at - edge, at - dir * length, at + edge]),
				PackedColorArray([Color(light, alpha), Color(tone, alpha), Color(CardData.COL_INK, alpha), Color(tone, alpha * 0.34)]))
			if k % 3 == 0:
				ci.draw_texture_rect(VfxTextures.soft_glow(), Rect2(at - Vector2(8,8), Vector2(16,16)), false, Color(tone, alpha * 0.71))
