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
	under_button.modulate = Color(0.85, 0.95, 1.1)
	over_button.modulate = Color(1.1, 0.92, 0.65)
	close_button.modulate = Color(0.82, 0.82, 0.88, 0.9)

func _add_bet_bar() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var btns: Array[Button] = []
	var refresh := func():
		for i in range(BET_OPTIONS.size()):
			btns[i].modulate = Color(1.2, 0.95, 0.35) if BET_OPTIONS[i] == bet_amount else Color.WHITE
	for amt in BET_OPTIONS:
		var b := Button.new()
		b.text = "%d CHP" % amt
		b.pressed.connect(func():
			bet_amount = amt
			result_label.text = "Bet: %d CHP" % bet_amount
			AudioManager.play("click")
			refresh.call()
		)
		btns.append(b)
		row.add_child(b)
	refresh.call()
	$ColorRect/VBoxContainer.add_child(row)
	$ColorRect/VBoxContainer.move_child(row, 2)

func _roll(choice: String) -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "Not enough CHP"
		return
	
	var dice: int = randi_range(1, 6)
	roll_label.text = "Rolled: %d" % dice
	dice_icon.texture = load("res://assets/games/dice/Dice Normal/Components/pips_%d.png" % dice)
	dice_icon.pivot_offset = dice_icon.size / 2
	dice_icon.scale = Vector2(1.2, 1.2)
	create_tween().tween_property(dice_icon, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_OUT)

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
