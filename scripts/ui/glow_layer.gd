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
	# 仅在牌桌备战与战斗阶段点亮棋盘魔法真辉光（7=PREP, 8=BATTLE）
	if ph != 7 and ph != 8:
		return
	if bool(owner_main.get("codex_open")) or float(owner_main.get("codex_open_t")) > 0.01 or str(owner_main.get("inspect_card_id")) != "" or bool(owner_main.get("menu_open")):
		return
	var shake: Vector2 = owner_main.get("_frame_shake")
	draw_set_transform(shake, 0.0, Vector2.ONE)
	var vfx_ref = owner_main.get("vfx")
	if vfx_ref != null and vfx_ref.has_method("draw_additive_glow"):
		vfx_ref.draw_additive_glow(self)
