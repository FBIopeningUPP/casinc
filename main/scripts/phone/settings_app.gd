extends VBoxContainer

@onready var volume_slider: HSlider = $VolumeSlider
@onready var fullscreen_check: CheckButton = $FullscreenCheck
@onready var quit_menu_button: Button = $QuitMenuButton

func _ready() -> void:
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	
	volume_slider.value_changed.connect(_on_value_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	quit_menu_button.pressed.connect(_on_quit_menu_pressed)
	
func _on_value_changed(val: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(val))
	AudioServer.set_bus_mute(0, val <= 0.01)
	
func _on_fullscreen_toggled(enabled: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_MAXIMIZED
	)
	
func _on_quit_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
