class_name MenuBackground
extends Control
## Animated 3D diorama behind the menu screens (own viewport, world 1 showcase machine, slow orbit).
var view: DioramaView
func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	view = DioramaView.new()
	view.setup(1, 0.10, 19.0, Vector3(0, 1.5, 0.3))
	add_child(view)
