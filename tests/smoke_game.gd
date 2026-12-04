extends Node
## Boots main scene, walks menu -> worlds -> levels -> level 1 -> release, checks no crash.
func _ready() -> void:
	_go()
func _go() -> void:
	var ms: PackedScene = load("res://scenes/main.tscn")
	var m := ms.instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(1.0).timeout
	var g = get_tree().root.get_node("Game")
	g.go_world_select(); await get_tree().create_timer(1.0).timeout
	g.go_level_select(2); await get_tree().create_timer(1.0).timeout
	g.go_collection(); await get_tree().create_timer(1.0).timeout
	g.go_stats(); await get_tree().create_timer(1.0).timeout
	g.go_settings(); await get_tree().create_timer(1.0).timeout
	g.go_menu(); await get_tree().create_timer(1.0).timeout
	var sd = get_tree().root.get_node("SaveData")
	for i in range(1, 25):
		sd.record_result(i, {"moves": 1, "time": 1.0, "gems": 0, "gems_total": 1, "star_flags": [true, false, false]})
	for id in [1, 12, 25]:
		g.current_level_id = id
		g.start_level(id)
		await get_tree().create_timer(1.0).timeout
		var scr = m.current_screen
		if scr == null or not (scr is GameScreen):
			print("SMOKE: level %d did not open (locked?)" % id)
			continue
		var rt: LevelRuntime = scr.rt
		rt.run_script(rt.def["solution"])
		var t := 0.0
		var won := false
		rt.completed.connect(func(_r): won = true)
		while t < 45.0 and not won:
			await get_tree().physics_frame
			t += 1.0 / 60.0
		print("SMOKE: level %d via GameScreen won=%s state=%d" % [id, won, rt.state])
		scr.restart()
		await get_tree().create_timer(0.5).timeout
		print("SMOKE: after restart level %d marble=%s start=%s state=%d camdist=%.1f home=%.1f camtarget=%s" % [id, rt.marble.global_position, rt.built.start_pos, rt.state, rt.cam.dist, rt.cam.home["dist"], rt.cam.target])
		g.go_menu()
		await get_tree().create_timer(1.0).timeout
	sd.reset_progress()
	print("SMOKE DONE")
	get_tree().quit()
