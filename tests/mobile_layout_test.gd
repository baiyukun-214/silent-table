extends SceneTree

## godot --headless --path . --script res://tests/mobile_layout_test.gd
## 从物理像素模拟手机安全区，经过真实主场景绘制和触控入口验证。使用隔离存档。
var game
var failures := 0
var checks := 0

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("[FAIL] ", message)

func _run() -> void:
	var dir := "/tmp/silent_table_layout_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(dir)
	var script: GDScript = load("res://scripts/main.gd")
	for key in ["meta", "run", "adventure"]:
		script.set("override_" + key + "_save_path", dir.path_join(key + ".json"))
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.transition_director.set_process(false)
	game.reduced_motion = true
	game.safe_area_poll_timer = -1000.0
	await _device(Vector2(1179, 2556), 177, 102) # 灵动岛
	await _device(Vector2(1170, 2532), 141, 102) # 刘海
	await _device(Vector2(750, 1334), 0, 0) # 16:9
	await _device(Vector2(1080, 1920), 84, 108) # 预留系统导航键的短屏
	game._apply_display_layout(Vector2(720, 1280), Vector2.ZERO, Rect2())
	_check(game.transform.is_equal_approx(Transform2D.IDENTITY), "无有效系统数据时回到默认尺寸")
	game.queue_free()
	await process_frame
	print("Mobile layout: %d PASSED, %d FAILED" % [checks - failures, failures])
	quit(1 if failures else 0)

func _tap(point: Vector2) -> void:
	for down in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = game.transform * point
		touch.pressed = down
		game._input(touch)

func _hit(view: Node2D, id: String) -> Rect2:
	for item in view.get_hit_items():
		if item.id == id:
			return item.rect
	_check(false, "没有绘制热区 " + id)
	return Rect2()

func _device(px: Vector2, top: float, bottom: float) -> void:
	print("Window ", px, " insets ", top, " / ", bottom)
	var vp := Vector2(720, roundf(720.0 * px.y / px.x))
	var safe := Rect2(0, top, px.x, px.y - top - bottom)
	game._apply_display_layout(vp, px, safe)
	var bounds := Rect2(0, top * vp.y / px.y, 720, safe.size.y * vp.y / px.y).grow(0.01)
	_check(bounds.encloses(game.transform * Rect2(0, 0, 720, 1280)), "固定舞台超出安全区")
	_check((game.transform * game._screen_rect).is_equal_approx(Rect2(Vector2.ZERO, vp)), "背景没有铺满")
	var nav_y: float = game._hub_nav_bottom_y()
	var prev := Rect2()
	game.resume_available = true
	for idx in range(5):
		var slot := TarotRenderer.hub_nav_slot_rect(idx, 720, nav_y)
		_check(bounds.encloses(game.transform * slot) and not prev.intersects(slot), "底栏热区越界或重叠")
		_check(not slot.intersects(game._hub_new_rect()), "重开新局被底栏覆盖")
		prev = slot
	game._enter_vera_story("opening")
	await process_frame
	await process_frame
	var back := _hit(game.vera_view, "header_back")
	var primary := _hit(game.vera_view, "act_to_ink_0")
	_check(back.position.x < 72 and back.size.y >= 80 and primary.size.y >= 80, "返回和主操作的触控面积")
	for item in game.vera_view.get_hit_items():
		if not item.get("in_scroll", false):
			_check(bounds.encloses(game.transform * item.rect), "剧情按钮越界 " + str(item.id))
	_check(game.vera_view.get_scroll_state().clip_rect.end.y <= primary.position.y, "正文压住主操作")
	_tap(primary.get_center())
	await process_frame
	await process_frame
	_check(game.vera_view.get_last_layout_snapshot().node == "ink", "检查第三行")
	_tap(back.get_center())
	_check(game.phase == game.Phase.CHRONICLE, "从剧情返回残章")
	_tap(TarotRenderer.hub_nav_slot_rect(1, 720, nav_y).get_center())
	_check(game.phase == game.Phase.ARCHIVE, "残章跳转牌典")
	_tap(game.BTN_ARCHIVE_ADV_DECK.get_center())
	await process_frame
	await process_frame
	var editor: Node2D = game.adventure_deck_editor
	var save := _hit(editor, "save_draft")
	var drawer := _hit(editor, "toggle_drawer")
	_check(bounds.encloses(game.transform * save) and not save.intersects(drawer), "牌组底栏")
	_tap(drawer.get_center())
	_check(editor._drawer_open, "收藏抽屉")
	_tap(_hit(editor, "back").get_center())
	_check(game.phase == game.Phase.ARCHIVE, "返回牌典")
	game._enter_ash_bridge("map")
	await process_frame
	await process_frame
	_check(bounds.encloses(game.transform * _hit(game.ash_bridge_view, "back")), "灰烬桥返回")
	game._start_vera_gate_encounter(false)
	var speed: Rect2 = game._battle_button(game.BTN_SPEED)
	var old_speed: float = game.battle_speed
	_tap(speed.get_center())
	_check(game.battle_speed != old_speed, "倍速触控")
	_check(game._is_drag_cancel_zone(speed.get_center()), "拖回取消未跟随底栏")
	game._exit_vera_gate_to_story(true)
