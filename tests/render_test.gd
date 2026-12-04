extends SceneTree
## Dev render test: builds a few procedural pieces and saves a screenshot.
func _init() -> void:
	var out := "/tmp/render_test.png"
	var ua := OS.get_cmdline_user_args()
	if ua.size() > 0:
		out = ua[0]
	var root_node := Node3D.new()
	root.add_child(root_node)
	var world := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("w="): world = int(a.substr(2))
	root_node.add_child(EnvFactory.build(world))
	var cam := Camera3D.new(); root_node.add_child(cam)
	cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.fov = 60
	var cp := Vector3(7.5, 7.0, 11); var ct := Vector3(0.5, 0.0, 0.5)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("cam="):
			var f := a.substr(4).split(",")
			cp = Vector3(float(f[0]), float(f[1]), float(f[2])); ct = Vector3(float(f[3]), float(f[4]), float(f[5]))
	cam.look_at_from_position(cp, ct)
	# track with a curve and a slope
	var path := PathSamples.from_waypoints([[-3, 2.0, 0], [0, 1.2, 0], [2, 0.6, 0], [2, 0.2, 3, 0.9], [-1, 0.0, 3]], 1.0)
	var md := MeshFactory.track_mesh(path)
	var mi := MeshInstance3D.new(); mi.mesh = md.to_mesh(Materials.get_mat("turq")); root_node.add_child(mi)
	# natural wood plank
	var p2 := PathSamples.from_waypoints([[-3, 0.0, -2], [3, 0.0, -2]])
	var mi2 := MeshInstance3D.new(); mi2.mesh = MeshFactory.track_mesh(p2).to_mesh(Materials.get_mat("wood")); root_node.add_child(mi2)
	# tube
	var p3 := PathSamples.from_waypoints([[-3, 0.0, -4], [0, 0.0, -4], [1.5, 0.6, -4.0]])
	var mi3 := MeshInstance3D.new(); mi3.mesh = MeshFactory.tube_mesh(p3).to_mesh(Materials.get_mat("glass")); root_node.add_child(mi3)
	var mi3b := MeshInstance3D.new(); mi3b.mesh = MeshFactory.track_mesh(p3, true, true, 0.25).to_mesh(Materials.get_mat("brass")); mi3b.position = Vector3(0, -0.04, 0); root_node.add_child(mi3b)
	# gear, cup, box, bolt
	var g := MeshInstance3D.new(); g.mesh = MeshFactory.gear(14, 0.8, 0.62, 0.2).to_mesh(Materials.get_mat("brass")); g.position = Vector3(4, 1.0, -1); g.rotation_degrees = Vector3(90, 0, 0); root_node.add_child(g)
	var cup := MeshInstance3D.new(); cup.mesh = MeshFactory.cup(0.8, 0.35, 0.55, 0.08).to_mesh(Materials.get_mat("ceramic")); cup.position = Vector3(-2.5, 0, 3.6); root_node.add_child(cup)
	var bx := MeshInstance3D.new(); bx.mesh = MeshFactory.rounded_box(Vector3(2, 0.3, 1.5), 0.08, 3).to_mesh(Materials.get_mat("tile_pink")); bx.position = Vector3(1.5, -0.2, 5); root_node.add_child(bx)
	var bx2 := MeshInstance3D.new(); bx2.mesh = MeshFactory.rounded_box(Vector3(1.4, 0.5, 0.5), 0.1, 3).to_mesh(Materials.get_mat("sky")); bx2.position = Vector3(4.3, 0.3, 2.0); root_node.add_child(bx2)
	var sph := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.2; sm.height = 0.4; sph.mesh = sm
	var mm := ShaderMaterial.new(); mm.shader = Materials.SH_MARBLE; sph.material_override = mm; sph.position = Vector3(-2.5, 2.2, 0.0); root_node.add_child(sph)
	var sph2 := MeshInstance3D.new(); sph2.mesh = sm; sph2.material_override = mm; sph2.position = Vector3(-2.9, 2.55, 0.0); root_node.add_child(sph2)
	await process_frame
	await process_frame
	await create_timer(0.8).timeout
	root.get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()
