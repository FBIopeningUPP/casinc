extends Control
signal closed

const BET_AMOUNT: int = 50
const SYMBOLS: Array[String] = ["7", "BAR", "CHERRY", "BELL", "GEM"]

@onready var reel_1: Label = $ColorRect/VBoxContainer/Reels/Reel1
@onready var reel_2: Label = $ColorRect/VBoxContainer/Reels/Reel2
@onready var reel_3: Label = $ColorRect/VBoxContainer/Reels/Reel3
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var spin_button: Button = $ColorRect/VBoxContainer/SpinButton
@onready var close_button: Button = $ColorRect/VBoxContainer/CloseButton

func _ready() -> void:
	spin_button.pressed.connect(_on_spin_pressed)
	close_button.pressed.connect(_on_close_pressed)

func _on_spin_pressed() -> void:
	if not EconomyManager.spend_chips(BET_AMOUNT):
		result_label.text = "NOT ENOUGH CHP"
		return
	
	var r1: String = SYMBOLS.pick_random()
	var r2: String = SYMBOLS.pick_random()
	var r3: String = SYMBOLS.pick_random()
	
	reel_1.text = r1
	reel_2.text = r2
	reel_3.text = r3
	
	if r1 == r2 and r2 == r3:
		EconomyManager.add_chips(250)
		result_label.text = "JACKPOT! +250 CHP"
	elif r1 == r2 or r2 == r3 or r1 == r3:
		EconomyManager.add_chips(75)
		result_label.text = "NICE! +75 CHIPS"
	else:
		result_label.text = "TRY AGAIN LAWL"

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
