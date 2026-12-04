class_name DioramaView
extends SubViewportContainer
## A small self-contained 3D showcase machine in its own viewport (menu background + world cards).
## A marble animates analytically along a spiral track; the camera orbits slowly. No physics, cheap on mobile.

var world := 1
var orbit_speed := 0.14
var cam_dist := 11.0
var cam_elev := 0.5
var cam_target := Vector3(0, 1.7, 0.4)
var fov := 38.0
var cam_offset_y := 0.0
var vp: SubViewport
var cam: Camera3D
var marble: MeshInstance3D
var _path: PathSamples
var _s := 0.0
var _yaw := 0.8
var _built := false
var _speed := 1.6

func setup(w: int, orbit := 0.14, dist := 11.0, target := Vector3(0, 1.7, 0.4)) -> void:
	world = w
	orbit_speed = orbit
	cam_dist = dist
	cam_target = target
	if is_inside_tree() and not _built:
		_build()

func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _ready() -> void:
	if not _built:
		_build()

func _styles() -> Dictionary:
	match world:
		2: return {"track": "pink", "alt": "sky", "post": "chrome", "accent": "icing", "gate": "rose"}
		3: return {"track": "teal", "alt": "ivory", "post": "brass_dark", "accent": "brass", "gate": "brass"}
	return {"track": "turq", "alt": "mint", "post": "wood_dark", "accent": "cream", "gate": "wood"}

func _build() -> void:
	_built = true
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(vp)
	var q := Quality.get_params()
	q["shadows"] = true
	vp.add_child(EnvFactory.build(world, q))
	var st := _styles()
	var pts := [[-3.2, 3.8, -2.0], [2.8, 3.3, -2.0], [2.8, 2.5, 0.4], [-2.8, 1.8, 0.4], [-2.8, 1.1, 2.4], [2.2, 0.6, 2.4]]
	var parts: Array = [{"t": "track", "pts": pts, "style": st["track"], "r": 0.9}]
	# decorative second track (tube in world 2, wood/alt otherwise) crossing behind
	parts.append({"t": "track", "pts": [[-3.4, 2.6, -3.4], [3.4, 1.6, -3.4], [3.4, 1.0, -1.2]], "style": st["alt"], "tube": world == 2, "r": 0.8})
	parts.append({"t": "gateframe", "pos": [0.0, 3.28, -2.0], "dir": [1, 0], "style": st["gate"]})
	parts.append({"t": "plate", "pos": [-3.6, 3.7, -2.0], "size": [0.9, 1.0], "dir": [1, 0], "style": st["alt"], "rails": "nsw"})
	parts.append({"t": "bumper", "pos": [1.2, 0.0, 3.6], "r": 0.3, "h": 0.6})
	parts.append({"t": "block", "pos": [-1.0, 0.25, -0.9], "size": [1.1, 0.5, 0.9], "style": st["accent"]})
	var vis: Dictionary = {}
	var bounds := AABB()
	var first := true
	for pd in parts:
		var g := PartBuilder.build(pd)
		for e in g.visuals:
			if not vis.has(e["style"]):
				vis[e["style"]] = MeshData.new()
			(vis[e["style"]] as MeshData).append(e["md"])
		if pd["t"] == "track" and pd == parts[0]:
			_path = g.path
		if g.support and g.path != null:
			LevelBuilder._add_supports(g, vis)
		var bb := g.compute_bounds()
		bounds = bb if first else bounds.merge(bb)
		first = false
	var root := Node3D.new()
	vp.add_child(root)
	for style in vis.keys():
		var mi := MeshInstance3D.new()
		mi.mesh = (vis[style] as MeshData).to_mesh(Materials.get_mat(style))
		root.add_child(mi)
	var base_style: String = ["wood_dark", "icing", "darkwood"][clampi(world - 1, 0, 2)]
	var slab := MeshInstance3D.new()
	slab.mesh = MeshFactory.rounded_box(Vector3(10.5, 0.3, 9.5), 0.1, 4, Color.WHITE, 0.6).to_mesh(Materials.get_mat(base_style))
	slab.position = Vector3(0, -0.15, 0)
	root.add_child(slab)
	var cup := MeshInstance3D.new()
	cup.mesh = MeshFactory.cup(0.75, 0.3, 0.55, 0.06, 28).to_mesh(Materials.get_mat("ceramic_pink" if world == 2 else "ceramic"))
	cup.position = Vector3(3.2, 0.0, 2.4)
	root.add_child(cup)
	marble = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.2
	sm.height = 0.4
	marble.mesh = sm
	marble.material_override = MarbleSkin.make_material("classic")
	root.add_child(marble)
	cam = Camera3D.new()
	cam.fov = fov
	cam.keep_aspect = Camera3D.KEEP_HEIGHT if size.x > size.y * 0.9 else Camera3D.KEEP_WIDTH
	vp.add_child(cam)
	_update_cam()

func _update_cam() -> void:
	var off := Vector3(sin(_yaw) * cos(cam_elev), sin(cam_elev), cos(_yaw) * cos(cam_elev)) * cam_dist
	cam.position = cam_target + off
	cam.look_at(cam_target, Vector3.UP)

func _process(dt: float) -> void:
	if not _built or not is_visible_in_tree():
		return
	_yaw += orbit_speed * dt
	_update_cam()
	if _path and _path.length > 0.1:
		_s += _speed * dt * (0.5 + 0.9 * (1.0 - clampf(_s / _path.length, 0.0, 1.0)) * 0.0 + 0.6)
		if _s > _path.length + 1.2:
			_s = 0.0
		var d := minf(_s, _path.length)
		var p := _path.pos_at(d)
		var pos := p + Vector3(0, 0.21, 0)
		if _s > _path.length:
			var t := (_s - _path.length)
			pos = _path.pos_at(_path.length) + Vector3(t * 0.9, 0.21 - t * t * 0.9, 0)
			pos = Vector3(minf(pos.x, 3.2), maxf(pos.y, 0.1), pos.z) if t < 0.9 else Vector3(3.2, 0.1, 2.4)
		marble.position = pos
		marble.rotate_x(dt * 4.0)
