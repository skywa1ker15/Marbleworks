extends SceneTree
## Renders a level: args: out.png id [t=seconds to simulate] [yaw=] [pitch=] [dist=]
func _init() -> void:
	var ua := OS.get_cmdline_user_args()
	var out: String = ua[0]
	var id := int(ua[1])
	var t := 0.0
	var opts := {}
	for a in ua.slice(2):
		var kv := String(a).split("=")
		opts[kv[0]] = float(kv[1])
	_start.call_deferred(ua, out, id, opts)
func _start(ua, out, id, opts) -> void:
	var rt := LevelRuntime.new()
	rt.skip_intro = true
	root.add_child(rt)
	rt.load_level(LevelCatalog.get_level(id))
	if opts.has("yaw"): rt.cam._t_yaw = opts["yaw"]; rt.cam.yaw = opts["yaw"]
	if opts.has("pitch"): rt.cam._t_pitch = opts["pitch"]; rt.cam.pitch = opts["pitch"]
	if opts.has("dist"): rt.cam._t_dist = opts["dist"]; rt.cam.dist = opts["dist"]
	if LevelCatalog.get_level(id).has("solution") and opts.get("sim", 0.0) > 0.0:
		rt.run_script(LevelCatalog.get_level(id)["solution"])
	_go(rt, out, opts.get("sim", 0.0))
func _go(rt, out, sim) -> void:
	var n := int(sim * 60.0)
	for i in range(n + 6):
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(out)
	quit()
