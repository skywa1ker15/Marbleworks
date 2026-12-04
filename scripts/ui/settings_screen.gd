class_name SettingsScreen
extends ScreenBase

func _init() -> void:
	super()
	screen_name = "settings"

func handle_back() -> bool:
	Game.go_menu()
	return true

func build(col: Control) -> void:
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 18)
	col.add_child(vb)
	vb.add_child(header("SETTINGS", Game.go_menu))
	vb.add_child(scroll_of(SettingsPanel.new()))
