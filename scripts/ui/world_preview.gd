class_name WorldPreview
extends Control
## World card preview: a 3D showcase machine in its own small viewport. `WorldPreview.new()` then `setup(world)`.

var world: int = 1
var view: DioramaView

func setup(w: int) -> void:
	world = w
	if view:
		view.queue_free()
	view = DioramaView.new()
	view.setup(w, 0.35, 20.0, Vector3(0, 1.8, 0.3))
	add_child(view)
	view.set_anchors_preset(Control.PRESET_FULL_RECT)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(300, 300)
	clip_contents = true
