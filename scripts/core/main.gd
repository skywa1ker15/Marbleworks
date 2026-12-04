extends Control
## Root screen host: menu background, current screen, iris transition overlay.

var current_screen: Control = null
var bg: MenuBackground
var holder: Control
var trans: ScreenTransition

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.build_theme()
	get_tree().quit_on_go_back = false
	bg = MenuBackground.new()
	add_child(bg)
	holder = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	trans = ScreenTransition.new()
	layer.add_child(trans)
	Game.host = self
	if not _has_arg("--no-autostart"):
		Game.go_menu()

func _has_arg(a: String) -> bool:
	return OS.get_cmdline_user_args().has(a)

## Swaps screens behind an iris. Returns false (and ignores the request) if a transition is running.
func change_screen(screen: Control, screen_name: String = "") -> bool:
	if trans.busy:
		screen.queue_free()
		return false
	trans.busy = true
	_swap(screen, screen_name)
	return true

func _swap(screen: Control, screen_name: String) -> void:
	var center := UITheme.press_pos
	if current_screen != null:
		await trans.close_iris(center)
		current_screen.queue_free()
		current_screen = null
	else:
		center = get_viewport_rect().size / 2.0
	current_screen = screen
	holder.add_child(screen)
	bg.visible = screen_name != "game"
	await get_tree().process_frame
	await trans.open_iris(center)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.handle_back()

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and (e as InputEventKey).pressed and (e as InputEventKey).keycode == KEY_ESCAPE:
		Game.handle_back()
		get_viewport().set_input_as_handled()
