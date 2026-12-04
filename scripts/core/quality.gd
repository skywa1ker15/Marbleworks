class_name Quality
## Graphics presets. The 3D side reads Quality.get_params(); viewport-level settings are applied here.
## 0 Low, 1 Medium, 2 High.

const PRESETS := [
	{"msaa": 0, "shadow_size": 1024, "render_scale": 0.75, "glow": false, "particle_scale": 0.4, "decor_level": 0},
	{"msaa": 2, "shadow_size": 2048, "render_scale": 0.9, "glow": true, "particle_scale": 0.7, "decor_level": 1},
	{"msaa": 4, "shadow_size": 4096, "render_scale": 1.0, "glow": true, "particle_scale": 1.0, "decor_level": 2},
]
const NAMES := ["Low", "Medium", "High"]

static var current: int = 1

static func get_params() -> Dictionary:
	return (PRESETS[clampi(current, 0, 2)] as Dictionary).duplicate()

## Applies a preset (msaa, 3D resolution scale, shadow atlas) to the root viewport.
static func apply(preset: int, viewport: Viewport = null) -> void:
	current = clampi(preset, 0, 2)
	var p: Dictionary = PRESETS[current]
	var vp: Viewport = viewport
	if vp == null:
		var ml := Engine.get_main_loop()
		if ml is SceneTree:
			vp = (ml as SceneTree).root
	if vp == null:
		return
	match int(p["msaa"]):
		0: vp.msaa_3d = Viewport.MSAA_DISABLED
		2: vp.msaa_3d = Viewport.MSAA_2X
		_: vp.msaa_3d = Viewport.MSAA_4X
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = float(p["render_scale"])
	RenderingServer.directional_shadow_atlas_set_size(int(p["shadow_size"]), true)

## Heuristic first-launch preset from GPU name, core count and RAM.
static func detect() -> int:
	var adapter := RenderingServer.get_video_adapter_name().to_lower()
	var cores := OS.get_processor_count()
	var mem := OS.get_memory_info()
	var phys_mb: float = float(mem.get("physical", -1)) / 1048576.0
	var weak_gpu := false
	for k in ["llvmpipe", "lavapipe", "swiftshader", "software", "mali-4", "mali-t", "mali-g3", "mali-g5", "adreno (tm) 3", "adreno (tm) 4", "adreno (tm) 5", "powervr", "videocore"]:
		if adapter.contains(k):
			weak_gpu = true
	if weak_gpu or cores <= 4 or (phys_mb > 0.0 and phys_mb < 3000.0):
		return 0
	var strong_gpu := false
	for k in ["adreno (tm) 7", "adreno (tm) 8", "mali-g7", "mali-g9", "immortalis", "apple", "nvidia", "radeon", "geforce", "intel(r) iris", "xclipse"]:
		if adapter.contains(k):
			strong_gpu = true
	if strong_gpu and cores >= 8 and (phys_mb < 0.0 or phys_mb >= 5500.0):
		return 2
	return 1
