extends Control

signal closed

const BET_OPTIONS: Array[int] = [10, 50, 100, 250]
const RED_NUMBERS: Array[int] = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
var bet_amount: int = 50

@onready var wheel_label: Label = $ColorRect/VBoxContainer/WheelLabel
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var red_button: Button = $ColorRect/VBoxContainer/HBoxContainer/RedButton
@onready var black_button: Button = $ColorRect/VBoxContainer/HBoxContainer/BlackButton
@onready var close_button: Button = $ColorRect/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	_add_bet_bar()
	red_button.pressed.connect(func(): _spin("red"))
	black_button.pressed.connect(func(): _spin("black"))
	close_button.pressed.connect(_on_close_pressed)

func _add_bet_bar() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER   
	for amt in BET_OPTIONS:
		var b := Button.new()
		b.text = "%d" % amt
		b.pressed.connect(func():
			bet_amount = amt
			result_label.text = "Bet: %d CHP" % bet_amount
		)
		row.add_child(b)
	$ColorRect/VBoxContainer.add_child(row)
	$ColorRect/VBoxContainer.move_child(row, 1)

func _spin(choice: String) -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "Not enough CHP"
		return
	
	red_button.disabled = true
	black_button.disabled = true
	close_button.disabled = true
	result_label.text = "Spinning..."
	for i in range(10):
		wheel_label.text = "Wheel: %d..." % randi_range(0, 36)
		await get_tree().create_timer(0.08).timeout
	red_button.disabled = false
	black_button.disabled = false
	close_button.disabled = false
	
	var number: int = randi_range(0, 36)
	var color_name := "green"
	if number != 0:
		color_name = "red" if number in RED_NUMBERS else "black"
	wheel_label.text = "%d (%s)" % [number, color_name.to_upper()]
	
	if color_name == choice:
		EconomyManager.add_chips(bet_amount * 2)
		result_label.text = "You win! +%d CHP" % (bet_amount * 2)
	else:
		result_label.text = "You lose!"
		AudioManager.play("lose")
		ProgressionManager.reset_streak()

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
