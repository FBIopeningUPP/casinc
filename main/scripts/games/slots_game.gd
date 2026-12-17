extends Control
signal closed

var bet_amount: int = 50
var jackpot_payout: int = 250
var pair_payout: int = 75

const SYMBOLS: Array[String] = ["7", "BAR", "CHERRY", "BELL", "GEM"]

const SYMBOL_TEXTURES: Dictionary = {
	"7": preload("res://assets/games/slots/Icons/lucky_seven_1.png"),
	"BAR": preload("res://assets/games/slots/Icons/bar.png"),
	"CHERRY": preload("res://assets/games/slots/Icons/cherry.png"),
	"BELL": preload("res://assets/games/slots/Icons/bell.png"),
	"GEM": preload("res://assets/games/slots/Icons/diamond.png"),
}

@onready var reel_1: TextureRect = $ColorRect/VBoxContainer/MachineFrame/Reels/Reel1
@onready var reel_2: TextureRect = $ColorRect/VBoxContainer/MachineFrame/Reels/Reel2
@onready var reel_3: TextureRect = $ColorRect/VBoxContainer/MachineFrame/Reels/Reel3
@onready var title_label: Label = $ColorRect/VBoxContainer/TitleLabel
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var spin_button: Button = $ColorRect/VBoxContainer/SpinButton
@onready var close_button: Button = $ColorRect/VBoxContainer/CloseButton

func _ready() -> void:
	spin_button.pressed.connect(_on_spin_pressed)
	close_button.pressed.connect(_on_close_pressed)
	spin_button.modulate = Color(1.0, 0.92, 0.55)
	close_button.modulate = Color(0.82, 0.82, 0.88, 0.9)

func set_stakes(bet: int, jackpot: int, pair: int, title: String = "VIP SLOTS") -> void:
	bet_amount = bet
	jackpot_payout = jackpot
	pair_payout = pair
	title_label.text = title
	result_label.text = "Bet: %d CHP" % bet_amount
	spin_button.text = "Spin (%d CHP)" % bet_amount

func _on_spin_pressed() -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "NOT ENOUGH CHP"
		return
	
	spin_button.disabled = true
	close_button.disabled = true
	result_label.text = "Spinning..."

	var r1: String = SYMBOLS.pick_random()
	var r2: String = SYMBOLS.pick_random()
	var r3: String = SYMBOLS.pick_random()

	for i in range(12):
		if i < 6:
			reel_1.texture = SYMBOL_TEXTURES[SYMBOLS.pick_random()]
		elif i == 6:
			reel_1.texture = SYMBOL_TEXTURES[r1]
			_bounce(reel_1)
		if i < 9:
			reel_2.texture = SYMBOL_TEXTURES[SYMBOLS.pick_random()]
		elif i == 9:
			reel_2.texture = SYMBOL_TEXTURES[r2]
			_bounce(reel_2)
		reel_3.texture = SYMBOL_TEXTURES[SYMBOLS.pick_random()]
		await get_tree().create_timer(0.06).timeout

	reel_3.texture = SYMBOL_TEXTURES[r3]
	_bounce(reel_3)
	spin_button.disabled = false
	close_button.disabled = false
	
	if r1 == r2 and r2 == r3:
		EconomyManager.add_chips(jackpot_payout)
		AudioManager.play("jackpot")
		result_label.text = "JACKPOT! +%d CHP" % jackpot_payout
	elif r1 == r2 or r2 == r3 or r1 == r3:
		EconomyManager.add_chips(pair_payout)
		result_label.text = "NICE! +%d CHP" % pair_payout
	else:
		result_label.text = "TRY AGAIN LAWL"
		AudioManager.play("lose")
		ProgressionManager.reset_streak()

func _bounce(node: Control) -> void:
	node.pivot_offset = node.size / 2
	node.scale = Vector2(1.25, 1.25)
	create_tween().tween_property(node, "scale", Vector2.ONE, 0.15).set_ease(Tween.EASE_OUT)

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
