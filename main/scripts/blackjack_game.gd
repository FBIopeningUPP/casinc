extends Control

signal closed

const BET_AMOUNT: int = 50

@onready var dealer_label: Label = $ColorRect/VBoxContainer/DealerLabel
@onready var player_label: Label = $ColorRect/VBoxContainer/PlayerLabel
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var deal_button: Button = $ColorRect/VBoxContainer/HBoxContainer/DealButton
@onready var hit_button: Button = $ColorRect/VBoxContainer/HBoxContainer/HitButton
@onready var stand_button: Button = $ColorRect/VBoxContainer/HBoxContainer/StandButton
@onready var close_button: Button = $ColorRect/VBoxContainer/CloseButton


var player_hand: Array[int] = []
var dealer_hand: Array[int] = []
var in_round: bool = false

func _ready() -> void:
	deal_button.pressed.connect(_on_deal_pressed)
	hit_button.pressed.connect(_on_hit_pressed)
	stand_button.pressed.connect(_on_stand_pressed)
	close_button.pressed.connect(_on_close_pressed)
	_set_round_active(false)

func _draw_card() -> int:
	return [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10, 11].pick_random()

func _hand_value(hand: Array[int]) -> int:
	var total := 0
	var aces := 0
	for card in hand:
		total += card
		if card == 11:
			aces += 1
	
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total

func _set_round_active(active: bool) -> void:
	in_round = active
	deal_button.disabled = active
	hit_button.disabled = not active
	stand_button.disabled = not active
	
func _update_labels(hide_dealer: bool) -> void:
	player_label.text = "You: %d %s" % [_hand_value(player_hand), str(player_hand)]
	if hide_dealer:
		dealer_label.text = "Dealer: %d + ?" % dealer_hand[0]
	else:
		dealer_label.text = "Dealer: %d %s" % [_hand_value(dealer_hand), str(dealer_hand)]
	
func _on_deal_pressed() -> void:
	if not EconomyManager.spend_chips(BET_AMOUNT):
		result_label.text = "Not enough CHP"
		return
	player_hand = [_draw_card(), _draw_card()]
	dealer_hand = [_draw_card(), _draw_card()]
	_set_round_active(true)
	_update_labels(true)
	result_label.text = "Hit or stand?"
	if _hand_value(player_hand) == 21:
		_on_stand_pressed()

func _on_hit_pressed() -> void:
	player_hand.append(_draw_card())
	_update_labels(false)
	if _hand_value(player_hand) > 21:
		_set_round_active(false)
		_update_labels(false)
		result_label.text = "BUST U LOSE HEHEHEHE"

func _on_stand_pressed() -> void:
	_set_round_active(false)
	while _hand_value(dealer_hand) < 17:
		dealer_hand.append(_draw_card())
	_update_labels(false)
	
	var p := _hand_value(player_hand)
	var d := _hand_value(dealer_hand)
	if d > 21 or p > d:
		EconomyManager.add_chips(BET_AMOUNT * 2)
		result_label.text = "You win! +%d CHP" % (BET_AMOUNT * 2)
	elif p == d:
		EconomyManager.add_chips(BET_AMOUNT)
		result_label.text = "Push! +%d CHP" % BET_AMOUNT
	else:
		result_label.text = "Dealer wins!"


func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
