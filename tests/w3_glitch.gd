extends SceneTree
func _init() -> void:
	_go.call_deferred()
func _snap(n: Node, d: Dictionary) -> void:
	if n is Node3D:
		d[str(n.get_path())] = (n as Node3D).global_transform
	for c in n.get_children():
		_snap(c, d)
func _go() -> void:
	var ids := [21,22,23,24,25,26,27,28,29,30]
	for id in ids:
		var rt := LevelRuntime.new()
		rt.skip_intro = true
		root.add_child(rt)
		var def = LevelCatalog.get_level(id)
		rt.load_level(def)
		for i in 5: await physics_frame
		var s0 := {}
		for m in rt.built.mech_list: _snap(m, s0)
		# immediate release
		rt.marble.release()
		var maxv := 0.0
		var moved := 0.0
		var p0 := rt.marble.global_position
		for i in 60:
			await physics_frame
			maxv = maxf(maxv, rt.marble.linear_velocity.length())
			moved = maxf(moved, rt.marble.global_position.distance_to(p0))
		print("%d immediate-release maxv=%.2f maxmove=%.2f" % [id, maxv, moved])
		rt.restart()
		for i in 3: await physics_frame
		# run solution then restart mid-run
		rt.run_script(def["solution"])
		for i in 240: await physics_frame
		rt.restart()
		for i in 3: await physics_frame
		var s1 := {}
		for m in rt.built.mech_list: _snap(m, s1)
		var bad := 0
		for k in s0:
			if s1.has(k) and not (s0[k] as Transform3D).is_equal_approx(s1[k]):
				if bad < 3: print("   diff ", k, " ", s0[k].origin, " ", s1[k].origin)
				bad += 1
		print("%d restart: mechdiffs=%d held=%s pos=%s start=%s" % [id, bad, rt.marble.held, rt.marble.global_position, rt.built.start_pos])
		rt.queue_free()
		await process_frame
	quit()
