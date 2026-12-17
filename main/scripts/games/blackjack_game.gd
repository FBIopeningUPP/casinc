extends Control

signal closed

const BET_OPTIONS: Array[int] = [10, 50, 100, 250]
var bet_amount: int = 50
const CARD_BACK: Texture2D = preload("res://assets/games/cards/card_pngs/card_backs/card_back_1.png")
const SUITS: Array[String] = ["clubs", "diamonds", "hearts", "spades"]
const RANKS: Array[String] = ["2", "3", "4", "5", "6", "7", "8", "9", "10", "jack", "queen", "king", "ace"]

@onready var dealer_label: Label = $ColorRect/VBoxContainer/DealerLabel
@onready var dealer_cards: HBoxContainer = $ColorRect/VBoxContainer/DealerCards
@onready var player_label: Label = $ColorRect/VBoxContainer/PlayerLabel
@onready var player_cards: HBoxContainer = $ColorRect/VBoxContainer/PlayerCards
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var deal_button: Button = $ColorRect/VBoxContainer/HBoxContainer/DealButton
@onready var hit_button: Button = $ColorRect/VBoxContainer/HBoxContainer/HitButton
@onready var stand_button: Button = $ColorRect/VBoxContainer/HBoxContainer/StandButton
@onready var close_button: Button = $ColorRect/VBoxContainer/CloseButton

var player_hand: Array[Dictionary] = []
var dealer_hand: Array[Dictionary] = []
var in_round: bool = false


func _ready() -> void:
	deal_button.pressed.connect(_on_deal_pressed)
	hit_button.pressed.connect(_on_hit_pressed)
	stand_button.pressed.connect(_on_stand_pressed)
	close_button.pressed.connect(_on_close_pressed)
	deal_button.modulate = Color(1.0, 0.92, 0.55)
	close_button.modulate = Color(0.82, 0.82, 0.88, 0.9)
	_add_bet_bar()
	_set_round_active(false)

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
			if not in_round:
				bet_amount = amt
				deal_button.text = "Deal (%d)" % bet_amount
				result_label.text = "Bet: %d CHP" % bet_amount
				AudioManager.play("click")
				refresh.call()
		)
		btns.append(b)
		row.add_child(b)
	refresh.call()
	$ColorRect/VBoxContainer.add_child(row)
	$ColorRect/VBoxContainer.move_child(row, 4)


func _draw_card() -> Dictionary:
	var rank: String = RANKS.pick_random()
	var suit: String = SUITS.pick_random()
	var val: int = 11 if rank == "ace" else (10 if rank in ["10", "jack", "queen", "king"] else int(rank))
	return {"rank": rank, "suit": suit, "val": val}


func _hand_value(hand: Array[Dictionary]) -> int:
	var total := 0
	var aces := 0
	for card in hand:
		total += card["val"]
		if card["val"] == 11:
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


func _render_hand(container: HBoxContainer, hand: Array[Dictionary], hide_second: bool) -> void:
	for child in container.get_children():
		child.queue_free()
	for i in range(hand.size()):
		var tex_rect := TextureRect.new()
		tex_rect.custom_minimum_size = Vector2(48, 68)
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if hide_second and i == 1:
			tex_rect.texture = CARD_BACK
		else:
			var c := hand[i]
			tex_rect.texture = load("res://assets/games/cards/card_pngs/card_faces/%s_of_%s.png" % [c["rank"], c["suit"]])
		container.add_child(tex_rect)


func _update_labels(hide_dealer: bool) -> void:
	player_label.text = "You: %d" % _hand_value(player_hand)
	dealer_label.text = "Dealer: %d + ?" % dealer_hand[0]["val"] if hide_dealer else "Dealer: %d" % _hand_value(dealer_hand)
	_render_hand(player_cards, player_hand, false)
	_render_hand(dealer_cards, dealer_hand, hide_dealer)


func _on_deal_pressed() -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "Not enough CHP!"
		return
	player_hand = [_draw_card(), _draw_card()]
	dealer_hand = [_draw_card(), _draw_card()]
	_set_round_active(true)
	_update_labels(true)
	result_label.text = "Hit or Stand?"
	if _hand_value(player_hand) == 21:
		_on_stand_pressed()


func _on_hit_pressed() -> void:
	player_hand.append(_draw_card())
	_update_labels(true)
	if _hand_value(player_hand) > 21:
		_set_round_active(false)
		_update_labels(false)
		result_label.text = "Bust! You lose."
		AudioManager.play("lose")
		ProgressionManager.reset_streak()


func _on_stand_pressed() -> void:
	_set_round_active(false)
	while _hand_value(dealer_hand) < 17:
		dealer_hand.append(_draw_card())
	_update_labels(false)

	var p := _hand_value(player_hand)
	var d := _hand_value(dealer_hand)
	if d > 21 or p > d:
		EconomyManager.add_chips(bet_amount * 2)
		result_label.text = "You win! +%d CHP" % (bet_amount * 2)
	elif p == d:
		EconomyManager.add_chips(bet_amount)
		result_label.text = "Push! +%d CHP" % bet_amount
	else:
		result_label.text = "Dealer wins!"
		AudioManager.play("lose")
		ProgressionManager.reset_streak()


func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
