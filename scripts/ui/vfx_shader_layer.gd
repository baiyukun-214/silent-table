extends Node2D
class_name VfxShaderLayer

## GPU 着色器特效层（GL Compatibility 原生池化实现）
## 承载三大核心实时 Shader 特效，零逐帧节点分配：
## 1. 屏幕空间折射冲击波（vfx_shockwave.gdshader）
## 2. 噪声侵蚀焦边鎏金爆发（vfx_dissolve_burst.gdshader）
## 3. 双层 UV 滚动噪声光束/闪电链（vfx_energy_beam.gdshader）

const MAX_BURSTS := 10
const MAX_BEAMS := 12
const FX_BOARD := Rect2(0, VfxEngine.BOARD_TOP, 720, VfxEngine.BOARD_BOTTOM - VfxEngine.BOARD_TOP)

var _shockwave_rect: ColorRect = null
var _shockwave_mat: ShaderMaterial = null
var _burst_rects: Array[ColorRect] = []
var _burst_mats: Array[ShaderMaterial] = []
var _beam_lines: Array[Line2D] = []
var _beam_mats: Array[ShaderMaterial] = []
var _world_root: Node2D = null

func _ready() -> void:
	z_index = 5
	# Both colour passes stay inside the stone playing surface.
	visible = false
	var clip := Control.new()
	clip.position = FX_BOARD.position
	clip.size = FX_BOARD.size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	_world_root = Node2D.new()
	clip.add_child(_world_root)

	# 1. 池化噪声侵蚀爆发块
	var burst_shader := load("res://assets/shaders/vfx_dissolve_burst.gdshader") as Shader
	if burst_shader != null:
		for _i in range(MAX_BURSTS):
			var mat := ShaderMaterial.new()
			mat.shader = burst_shader
			var cr := ColorRect.new()
			cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cr.material = mat
			cr.visible = false
			_world_root.add_child(cr)
			_burst_rects.append(cr)
			_burst_mats.append(mat)

	# 2. 池化 UV 滚动噪声光束 Line2D
	var beam_shader := load("res://assets/shaders/vfx_energy_beam.gdshader") as Shader
	if beam_shader != null:
		for _i in range(MAX_BEAMS):
			var mat := ShaderMaterial.new()
			mat.shader = beam_shader
			var ln := Line2D.new()
			ln.texture_mode = Line2D.LINE_TEXTURE_STRETCH
			ln.begin_cap_mode = Line2D.LINE_CAP_ROUND
			ln.end_cap_mode = Line2D.LINE_CAP_ROUND
			ln.antialiased = true
			ln.material = mat
			ln.visible = false
			_world_root.add_child(ln)
			_beam_lines.append(ln)
			_beam_mats.append(mat)

	# 3. 屏幕空间折射冲击波层（空闲时自动隐藏，零 GPU 负载）
	var shock_shader := load("res://assets/shaders/vfx_shockwave.gdshader") as Shader
	if shock_shader != null:
		_shockwave_mat = ShaderMaterial.new()
		_shockwave_mat.shader = shock_shader
		_shockwave_mat.set_shader_parameter("board_size", FX_BOARD.size)
		_shockwave_rect = ColorRect.new()
		_shockwave_rect.position = FX_BOARD.position
		_shockwave_rect.size = FX_BOARD.size
		_shockwave_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shockwave_rect.z_index = 2
		_shockwave_rect.material = _shockwave_mat
		_shockwave_rect.visible = false
		add_child(_shockwave_rect)

func sync_from_vfx(vfx_ref: VfxEngine, shake: Vector2, time_sec: float) -> void:
	if vfx_ref == null or (vfx_ref.dissolve_bursts.is_empty() and vfx_ref.shader_beams.is_empty() and vfx_ref.shockwaves.is_empty()):
		visible = false
		return
	visible = true
	_world_root.position = shake - FX_BOARD.position

	# 1. 同步噪声侵蚀爆发块
	var bursts: Array = vfx_ref.dissolve_bursts
	var b_count := mini(bursts.size(), _burst_rects.size())
	for i in range(_burst_rects.size()):
		var cr := _burst_rects[i]
		if i >= b_count:
			cr.visible = false
			continue
		var db: Dictionary = bursts[i]
		var max_t := maxf(0.01, float(db.get("max_t", 0.45)))
		var prog := clampf(1.0 - float(db.get("t", 0.0)) / max_t, 0.0, 1.0)
		var rad := float(db.get("r", 96.0))
		var pos: Vector2 = db.get("pos", Vector2.ZERO)
		cr.position = pos - Vector2(rad, rad)
		cr.size = Vector2(rad * 2.0, rad * 2.0)
		var mat := _burst_mats[i]
		mat.set_shader_parameter("progress", prog)
		mat.set_shader_parameter("seed", float(db.get("seed", 1.0)))
		mat.set_shader_parameter("core_color", db.get("core_col", CardData.COL_GOLD_BRIGHT))
		mat.set_shader_parameter("rim_color", db.get("rim_col", CardData.COL_WAX_LIGHT))
		cr.visible = true

	# 2. 同步双层噪声滚动光束/闪电
	var sbeams: Array = vfx_ref.shader_beams
	var l_count := mini(sbeams.size(), _beam_lines.size())
	for i in range(_beam_lines.size()):
		var ln := _beam_lines[i]
		if i >= l_count:
			ln.visible = false
			continue
		var sb: Dictionary = sbeams[i]
		var a_pos: Vector2 = sb.get("a", Vector2.ZERO)
		var b_pos: Vector2 = sb.get("b", Vector2.ZERO)
		var max_t := maxf(0.01, float(sb.get("max_t", 0.24)))
		var fade := clampf(float(sb.get("t", 0.0)) / max_t, 0.0, 1.0)
		ln.points = PackedVector2Array([a_pos, b_pos])
		ln.width = float(sb.get("w", 18.0)) * (0.65 + 0.35 * fade)
		var mat := _beam_mats[i]
		mat.set_shader_parameter("time_sec", time_sec + float(sb.get("seed", 0.0)))
		mat.set_shader_parameter("alpha_fade", fade)
		mat.set_shader_parameter("jaggedness", 0.85 if bool(sb.get("jagged", true)) else 0.22)
		mat.set_shader_parameter("outer_color", sb.get("col", CardData.COL_GOLD_BRIGHT))
		ln.visible = true

	# 3. 同步屏幕空间折射冲击波（取最新一条活跃波）
	if _shockwave_rect != null and _shockwave_mat != null:
		var waves: Array = vfx_ref.shockwaves
		if waves.is_empty():
			_shockwave_rect.visible = false
		else:
			var sw: Dictionary = waves[waves.size() - 1]
			var max_t := maxf(0.01, float(sw.get("max_t", 0.42)))
			var prog := clampf(1.0 - float(sw.get("t", 0.0)) / max_t, 0.0, 1.0)
			var pos: Vector2 = sw.get("pos", FX_BOARD.get_center()) + shake
			_shockwave_mat.set_shader_parameter("origin_px", pos - FX_BOARD.position)
			_shockwave_mat.set_shader_parameter("progress", prog)
			_shockwave_mat.set_shader_parameter("radius_px", minf(316.0, 732.0 * float(sw.get("max_r", 0.34))))
			_shockwave_mat.set_shader_parameter("displacement_px", minf(6.0, 185.0 * float(sw.get("strength", 0.026))))
			_shockwave_mat.set_shader_parameter("rim_color", sw.get("col", CardData.COL_GOLD_BRIGHT))
			_shockwave_rect.visible = true
