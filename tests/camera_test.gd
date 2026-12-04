extends SceneTree
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var rt := LevelRuntime.new()
	rt.skip_intro = true
	root.add_child(rt)
	rt.load_level(LevelCatalog.get_level(26))
	await physics_frame
	var c: OrbitCamera = rt.cam
	for i in 50: c.orbit(0.0, -400.0)
	for i in 50: c.orbit(3000.0, 0.0)
	for i in 50: c.zoom(1.5)
	for i in 50: c.pan(900.0, 900.0)
	print("CAM pitch=%.3f (min %.3f) yaw_off=%.2f dist=%.1f (home %.1f max %.1f) pan_off=%.2f" % [c._t_pitch, c.min_pitch(), absf(c._t_yaw - c.home["yaw"]), c._t_dist, c.home["dist"], c.max_dist, (c._t_target - c.home["target"]).length()])
	for i in 50: c.zoom(0.5)
	print("CAM zoom-in dist=%.1f min=%.1f" % [c._t_dist, c.min_dist])
	quit()
