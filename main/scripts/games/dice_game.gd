extends Control

signal closed

const BET_OPTIONS: Array[int] = [10, 50, 100, 250]
var bet_amount: int = 50
@onready var roll_label: Label = $ColorRect/VBoxContainer/RollLabel
@onready var dice_icon: TextureRect = $ColorRect/VBoxContainer/DiceIcon/PipsOverlay
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var under_button: Button = $ColorRect/VBoxContainer/HBoxContainer/UnderButton
@onready var over_button: Button = $ColorRect/VBoxContainer/HBoxContainer/OverButton
@onready var close_button: Button = $ColorRect/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	_add_bet_bar()
	under_button.pressed.connect(func(): _roll("under"))
	over_button.pressed.connect(func(): _roll("over"))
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
	$ColorRect/VBoxContainer.move_child(row, 2)

func _roll(choice: String) -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "Not enough CHP"
		return
	
	var dice: int = randi_range(1, 6)
	roll_label.text = "Rolled: %d" % dice
	dice_icon.texture = load("res://assets/games/dice/Dice Normal/Components/pips_%d.png" % dice)

	var won := (choice == "under" and dice <= 3) or (choice == "over" and dice >= 4)
	if won:
		EconomyManager.add_chips(bet_amount * 2)
		result_label.text = "You win! +%d CHP" % (bet_amount * 2)
	else:
		result_label.text = "You lose!"
		AudioManager.play("lose")
		ProgressionManager.reset_streak()
	
func _on_close_pressed() -> void:
	closed.emit()
	queue_free()  
