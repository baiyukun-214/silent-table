extends SceneTree
## Compare policies on the actual classic game. Run inside an isolated QA project copy.
## godot --headless --path . --script res://tests/tower_defense_compare.gd -- 6 storm_oath stack,shift,spread,mixed,only
const Cards = preload("res://scripts/data/card_data.gd")
const DT := 0.05
const CELLS := [Vector2i(1,2),Vector2i(3,2),Vector2i(2,4),Vector2i(1,0),Vector2i(3,0),Vector2i(1,4),Vector2i(3,4),Vector2i(2,2),Vector2i(2,0),Vector2i(2,3),Vector2i(2,1),Vector2i(1,1),Vector2i(3,1),Vector2i(1,3),Vector2i(3,3)]
class Probe extends "res://scripts/main.gd":
	var leaks := 0
	var lamps := 0
	var perfect_breaks := 0
	var breach_damage := 0
	var portals := 0
	var casts := 0
	var canceled := 0
	func record_routes() -> void:
		for enemy: Dictionary in enemies:
			if not enemy.get("counted_route", false) and enemy.get("shortcut_used", false):
				enemy["counted_route"] = true
				portals += 1
			if enemy.has("cast_state") and enemy.cast_state != "charging" and not enemy.get("counted_cast", false):
				enemy["counted_cast"] = true
				casts += int(enemy.cast_state == "resolved")
				canceled += int(enemy.cast_state == "interrupted")

	func _on_lantern_raider_breached(e: Dictionary) -> void:
		var before := leaks
		super._on_lantern_raider_breached(e)
		lamps += leaks - before
	func _break_boss_armor(e: Dictionary, layers: int) -> void:
		if layers >= BOSS_ARMOR_LAYERS:
			perfect_breaks += 1
		super._break_boss_armor(e, layers)

	func _take_core_damage(amount: int) -> void:
		leaks += 1
		breach_damage += amount
		super._take_core_damage(amount)

var g
var errors := 0
var active_policy := ""
var base_dir := ""

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	var count := int(args[0]) if args.size() > 0 else 3
	var pact := str(args[1]) if args.size() > 1 else "storm_oath"
	var modes = args[2].split(",") if args.size() > 2 else ["stack","spread","mixed"]
	var seed0 := int(args[3]) if args.size() > 3 else 12000
	if count < 1 or pact not in ["storm_oath", "wax_pact", "temple_iron"]:
		printerr("Unknown pact or invalid run count")
		quit(2)
		return
	for policy in modes:
		if policy not in ["stack", "spread", "mixed", "only", "manual", "shift"]:
			printerr("Unknown policy")
			quit(2)
			return
	if not str(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")).begins_with("SilentTable-QA-"):
		printerr("Requires isolated SilentTable-QA- project")
		quit(2)
		return
	base_dir = "/tmp/m7-runs-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(base_dir) != OK or not ProjectSettings.get_setting("application/config/use_custom_user_dir",false):
		printerr("Use a QA project copy with a custom user directory")
		quit(2)
		return
	print("COMPARE dir=",base_dir," user=",OS.get_user_data_dir())
	for policy in modes:
		var won := 0
		var leaked := 0
		var lamps := 0
		var perfect_breaks := 0
		var damage := 0
		var final_hp := 0
		var untouched := 0
		var zero_until_5 := 0
		for k in count:
			active_policy = policy
			var sample = _sample(seed0+k,pact)
			print("RESULT ",JSON.stringify(sample))
			leaked += sample.leaks
			lamps += sample.lamps
			perfect_breaks += sample.perfect_breaks
			damage += sample.breach_damage
			final_hp += sample.hp
			won += int(sample.win)
			untouched += int(sample.leaks==0 and sample.win)
			zero_until_5 += int(sample.waves.size()>=5 and sample.waves[4][2]==0)
			g.queue_free()
			await process_frame
		print("TOTAL policy=",policy," pact=",pact," n=",count," won=",won," noleak=",untouched," noleak_w5=",zero_until_5," leaks=",leaked," lamps=",lamps," gates=",leaked-lamps," perfect_breaks=",perfect_breaks," breach_dmg=",damage," sum_hp=",final_hp)
	print("DONE errors=",errors)
	quit(1 if errors else 0)

func _sample(s: int,pact: String) -> Dictionary:
	seed(s)
	var main = load("res://scripts/main.gd")
	for what in ["adventure","meta","run"]:
		main.set("override_"+what+"_save_path",base_dir.path_join("%s_%s_%d.json"%[what,active_policy,s]))
	g = Probe.new()
	g.name = "Main"
	root.add_child(g)
	g.set_process(false)
	g.suppress_run_save = true
	g.interactive_tutorial_done = true
	g.reduced_motion = true
	g.rng.seed = s
	g._start_new_game(pact,false)
	var stages := []
	var failed := false
	for w in range(1,11):
		if not _prepare() or g.wave != w:
			failed = true
			break
		_deploy()
		if active_policy == "shift":
			_cover_lantern()
		if g.wave_preview_is_boss:
			g.boss_wager_tier = 0
			g.boss_wager_resolved_wave = w
		# Keep enemy placement RNG aligned per wave. Card and loot RNG may diverge after different actions.
		g.rng.seed = s*100 + w
		g._start_wave()
		var tick := 0
		while g.phase == g.Phase.BATTLE and tick < 3000:
			if active_policy == "mixed" or active_policy == "manual":
				_timing()
			g._update_battle(DT)
			g.record_routes()
			g.vfx.update(DT,DT,720.0,1280.0)
			g.chain_decay_timer = maxf(0.0,g.chain_decay_timer-DT)
			if g.chain_decay_timer <= 0.0:
				g.chain_count = 0
			tick += 1
		stages.append([w,g.hp,g.leaks,g.total_fusions,g.grid_units.size(),g.mana,g.run_perfect_seals,tick])
		if g.phase == g.Phase.DEFEAT or g.phase == g.Phase.TRUE_ENDING or g.phase == g.Phase.VICTORY:
			break
		if tick == 0 or tick >= 3000:
			failed = true
			break
	var win = g.phase == g.Phase.TRUE_ENDING or g.phase == g.Phase.VICTORY
	if failed or not (win or g.phase == g.Phase.DEFEAT):
		errors += 1
		printerr("FAIL invalid phase ",g.phase," wave ",g.wave)
	return {"policy":active_policy,"seed":s,"pact":pact,"win":win,"portals":g.portals,"casts":g.casts,"canceled":g.canceled,"last":g.wave,"hp":g.hp,"leaks":g.leaks,"lamps":g.lamps,"perfect_breaks":g.perfect_breaks,"breach_damage":g.breach_damage,"kills":g.total_kills,"waves":stages}

func _prepare() -> bool:
	for loop in range(8):
		match g.phase:
			g.Phase.PREP:
				return true
			g.Phase.CHAPTER_CARD:
				g._exit_chapter_card(true)
			g.Phase.RELIC_PICK:
				var rid = g.relic_choices[0]
				g.relics.append(rid)
				g._mark_discovered(rid,true)
				g._finish_blessing("")
			g.Phase.CARD_PICK:
				var pick = 0
				for i in g.card_choices.size():
					if g._card_def(g.card_choices[i]).type == Cards.CardType.UNIT:
						pick = i
						break
				var cid = g.card_choices[pick]
				g._mark_discovered(cid,false)
				g.draw_pile.append(cid)
				g.card_choices.clear()
				g._advance_to_next_wave("")
			g.Phase.EVENT_NODE:
				g._apply_event_choice(g.current_event.choices[-1].id)
			g.Phase.WORKSHOP:
				g._open_chapter_or_prep("")
			_:
				return false
	return false

func _slot() -> Vector2i:
	var floor_n := 1
	if active_policy == "spread":
		floor_n = 15
	elif active_policy == "mixed":
		floor_n = 3
	if g.grid_units.size() >= floor_n:
		for c in CELLS:
			if g.grid_units.has(c) and g._unit_star(g.grid_units[c]) < 3:
				return c
	for c in CELLS:
		if not g.grid_units.has(c):
			return c
	return Vector2i(-1,-1)

func _deploy() -> void:
	for loop in range(35):
		var acted := false
		for kind in [Cards.CardType.UNIT,Cards.CardType.WEAPON,Cards.CardType.TRAP,Cards.CardType.SPELL]:
			for i in g.hand.size():
				if active_policy == "only" and kind != Cards.CardType.UNIT:
					continue
				var d = g._card_def(g.hand[i])
				if d.type != kind or int(d.cost)>g.mana:
					continue
				var dst := Vector2i(-1,-1)
				if kind == Cards.CardType.UNIT:
					dst = _slot()
				elif kind == Cards.CardType.WEAPON:
					for c in CELLS:
						if g.grid_units.has(c) and g.grid_units[c].get("weapons",[]).size() < Cards.MAX_EQUIP_WEAPONS:
							dst = c
							break
				elif kind == Cards.CardType.TRAP:
					var path = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,0]
					if active_policy in ["mixed","spread"]:
						path = [7,9,12,3,5,1,10,13,11,6,4,8,14,0,2]
					for n in path:
						if not g.grid_traps.has(g.U_ROAD_CELLS[n]):
							dst = g.U_ROAD_CELLS[n]
							break
				else:
					if Cards.base_card_id(g.hand[i]) not in ["trap_echo","overload","draw_tome"]:
						continue
					dst = Vector2i(2,2)
				if dst.x < 0: continue
				var before = g.hand.duplicate()
				g._try_play_card(i,dst)
				if g.hand != before:
					acted = true
					break
			if acted: break
		if not acted:
			if g.hand.size() < g.MAX_HAND and g.mana >= g.DRAW_COST+2:
				g.mana -= g.DRAW_COST
				g._draw_cards(1)
			else:
				break

# Follow the stack policy, then move just one idle guard to an uncovered lane.
func _cover_lantern() -> void:
	var lanes: Dictionary = g.lantern_state.get("lanes", {})
	var active_posts := []
	var target := Vector2i(-1, -1)
	for lane in lanes:
		var posts := LanternDefense.guard_cells_for_lane(lane)
		active_posts.append_array(posts)
		var shortage := int(lanes[lane].total)
		for c in posts:
			if g.grid_units.has(c):
				shortage -= 1
		if shortage > 0 and target.x < 0:
			for c in posts:
				if not g.grid_units.has(c):
					target = c
					break
	if target.x < 0:
		return
	for c in CELLS:
		if g.grid_units.has(c) and not active_posts.has(c):
			g.try_prep_reposition(c, target)
			return

func _timing() -> void:
	# Keep mixed on the original baseline timing. Manual taps the first gold ring.
	var threshold: float = g.CELL_W * 0.575 if active_policy == "mixed" else g._perfect_seal_radius()
	for c in g.grid_traps.keys():
		var p = g._cell_center(c)
		for e in g.enemies:
			if not e.dead and p.distance_to(e.pos) < threshold:
				g._try_swipe_detonate_at(p)
				return
