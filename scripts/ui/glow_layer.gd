extends Node2D

## 局部加法光晕。纸牌与法术印记只在底层画一次。
var owner_main: Node2D = null

func _ready() -> void:
	z_index = 6
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat

func _draw() -> void:
	if owner_main == null:
		return
	var ph: int = int(owner_main.get("phase"))
	# 动态对齐 main.gd 的 Phase 枚举（经 Script 常量表读取，避免在 Node2D 实例上直接索引枚举报错）
	var prep_id := 7
	var battle_id := 9
	var owner_script := owner_main.get_script() as Script
	if owner_script != null:
		var phase_enum: Variant = owner_script.get_script_constant_map().get("Phase")
		if phase_enum is Dictionary:
			prep_id = int((phase_enum as Dictionary).get("PREP", prep_id))
			battle_id = int((phase_enum as Dictionary).get("BATTLE", battle_id))
	if ph != prep_id and ph != battle_id:
		return
	if bool(owner_main.get("reduced_motion")):
		return
	if bool(owner_main.get("codex_open")) or float(owner_main.get("codex_open_t")) > 0.01 or str(owner_main.get("inspect_card_id")) != "" or bool(owner_main.get("menu_open")):
		return
	var shake: Vector2 = owner_main.get("_frame_shake")
	draw_set_transform(shake, 0.0, Vector2.ONE)
	var vfx_ref = owner_main.get("vfx")
	if vfx_ref != null and vfx_ref.has_method("draw_additive_glow"):
		vfx_ref.draw_additive_glow(self)
