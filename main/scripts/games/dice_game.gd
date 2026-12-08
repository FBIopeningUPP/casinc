extends Control

signal closed

const BET_AMOUNT: int = 50

@onready var roll_label: Label = $ColorRect/VBoxContainer/RollLabel
@onready var dice_icon: TextureRect = $ColorRect/VBoxContainer/DiceIcon/PipsOverlay
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var under_button: Button = $ColorRect/VBoxContainer/HBoxContainer/UnderButton
@onready var over_button: Button = $ColorRect/VBoxContainer/HBoxContainer/OverButton
@onready var close_button: Button = $ColorRect/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	under_button.pressed.connect(func(): _roll("under"))
	over_button.pressed.connect(func(): _roll("over"))
	close_button.pressed.connect(_on_close_pressed)

func _roll(choice: String) -> void:
	if not EconomyManager.spend_chips(BET_AMOUNT):
		result_label.text = "Not enough CHP"
		return
	
	var dice: int = randi_range(1, 6)
	roll_label.text = "Rolled: %d" % dice
	dice_icon.texture = load("res://assets/games/dice/Dice Normal/Components/pips_%d.png" % dice)
	
	var won := (choice == "under" and dice <= 3) or (choice == "over" and dice >= 4)
	if won:
		EconomyManager.add_chips(BET_AMOUNT * 2)
		result_label.text = "You win! +%d CHP" % (BET_AMOUNT * 2)
	else:
		result_label.text = "You lose!"

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
