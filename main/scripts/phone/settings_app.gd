extends VBoxContainer

const THEMES: Dictionary = {
	"Midnight": Color(0.338, 0.214, 0.322, 1.0),
	"Royal Gold": Color(0.354, 0.3, 0.095, 1.0),
	"Emerald": Color(0.041, 0.181, 0.133, 1.0),
	"Crimson": Color(0.22, 0.07, 0.09, 1),
}

@onready var volume_slider: HSlider = $VolumeSlider
@onready var fullscreen_check: CheckButton = $FullscreenCheck
@onready var quit_menu_button: Button = $QuitMenuButton
@onready var theme_option: OptionButton = $ThemeOption

func _ready() -> void:
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	
	volume_slider.value_changed.connect(_on_value_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	quit_menu_button.pressed.connect(_on_quit_menu_pressed)
	
	for theme_name in THEMES.keys():
		theme_option.add_item(theme_name)
	var keys := THEMES.keys()
	var idx := keys.find(SaveManager.phone_theme)
	if idx >= 0:
		theme_option.select(idx)
	theme_option.item_selected.connect(_on_theme_selected)
	
func _on_value_changed(val: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(val))
	AudioServer.set_bus_mute(0, val <= 0.01)
	
func _on_fullscreen_toggled(enabled: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_MAXIMIZED
	)
	
func _on_quit_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")

func _on_theme_selected(idx: int) -> void:
	var theme_name := theme_option.get_item_text(idx)
	var body := get_tree().current_scene.get_node_or_null("UILayer/Smartphone/PhoneBody") as ColorRect
	if body:
		body.color = THEMES[theme_name]
		SaveManager.phone_theme = theme_name
		SaveManager.save_game()
