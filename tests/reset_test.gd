extends SceneTree
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var rt := LevelRuntime.new()
	rt.skip_intro = true
	root.add_child(rt)
	rt.load_level(LevelCatalog.get_level(1))
	await physics_frame
	for round in 4:
		rt.run_script([{"a": "tap", "id": "lever"}, {"a": "wait", "t": 0.5}, {"a": "release"}])
		for i in 150: await physics_frame
		if round == 1:
			rt.marble.global_position = Vector3(1, -3, 1)
			for i in 40: await physics_frame
		if round == 2:
			for i in 800: await physics_frame
		if round == 3:
			rt.marble.linear_velocity = Vector3(9, -9, 3)
			for i in 6: await physics_frame
		print("round %d before restart: pos=%s state=%d" % [round, rt.marble.global_position, rt.state])
		rt.restart()
		for i in 3: await physics_frame
		print("  after restart: pos=%s held=%s frozen=%s state=%d start=%s" % [rt.marble.global_position, rt.marble.held, rt.marble.freeze, rt.state, rt.built.start_pos])
		for i in 60: await physics_frame
		print("  +0.5s: pos=%s" % rt.marble.global_position)
	quit()
