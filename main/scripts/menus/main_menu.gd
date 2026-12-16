extends Control

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var quit_button: Button = $VBoxContainer/QuitButton

func _ready() -> void:
	if SaveManager.has_save():
		play_button.text = "Continue"
		var new_btn := Button.new()
		new_btn.text = "New Game"
		new_btn.pressed.connect(func():
			SaveManager.reset_save()
			_on_play_pressed()
		)
		$VBoxContainer.add_child(new_btn)
		$VBoxContainer.move_child(new_btn, 1)
	
	var controls_label := Label.new()
	controls_label.text = "Move: WASD / Arrows | Interact: E | Phone: Tab / P | Close: Esc"
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls_label.visible = false
	$VBoxContainer.add_child(controls_label)
	
	var help_btn := Button.new()
	help_btn.text = "Controls"
	help_btn.pressed.connect(func(): controls_label.visible = not controls_label.visible)
	$VBoxContainer.add_child(help_btn)
	$VBoxContainer.move_child(help_btn, $VBoxContainer.get_child_count() - 2)
	
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/casino/casino_lobby.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
