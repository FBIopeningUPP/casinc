extends Node2D

const SLOTS_SCENE: PackedScene = preload("res://scenes/slots_game.tscn")
const BLACKJACK_SCENE: PackedScene = preload("res://scenes/blackjack_game.tscn")
const ROULETTE_SCENE: PackedScene = preload("res://scenes/roulette_game.tscn")
const DICE_SCENE: PackedScene = preload("res://scenes/dice_game.tscn")
const PLINKO_SCENE: PackedScene = preload("res://scenes/plinko_game.tscn")

@onready var ui_layer: CanvasLayer = $UILayer
@onready var interactable: Interactable = $Interactable
@onready var blackjack_interactable: Interactable = $BlackJackInteractable
@onready var roulette_interactable: Interactable = $RouletteInteractable
@onready var dice_interactable: Interactable = $DiceInteractable
@onready var plinko_interactable: Interactable = $PlinkoInteractable
@onready var player: CharacterBody2D = $Player
@onready var interaction_prompt: Label = $UILayer/InteractionPrompt
@onready var balance_label: Label = $UILayer/BalanceLabel
@onready var smartphone: Control = $UILayer/Smartphone

func _ready() -> void:
	interactable.interacted.connect(_on_interactable_interacted)
	blackjack_interactable.interacted.connect(_on_blackjack_interacted)
	roulette_interactable.interacted.connect(func(): _open_game(ROULETTE_SCENE))
	dice_interactable.interacted.connect(func(): _open_game(DICE_SCENE))
	plinko_interactable.interacted.connect(func(): _open_game(PLINKO_SCENE))
	player.interactable_entered.connect(_on_interactable_entered)
	player.interactable_exited.connect(_on_interactable_exited)
	_on_balance_changed(EconomyManager.balance)
	EconomyManager.balance_changed.connect(_on_balance_changed)
	
func _on_interactable_interacted() -> void:
	_open_game(SLOTS_SCENE)

func _on_interactable_entered(prompt_text: String) -> void:
	interaction_prompt.text = prompt_text
	interaction_prompt.show()

func _on_interactable_exited() -> void:
	interaction_prompt.hide()

func _on_balance_changed(new_balance: int) -> void:
	balance_label.text = "CHP: %d" % new_balance

func _on_blackjack_interacted() -> void:
	_open_game(BLACKJACK_SCENE)

var is_game_open: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_phone") and not is_game_open:
		smartphone.visible = not smartphone.visible

func _open_game(game_scene: PackedScene) -> void:
	if is_game_open:
		return
	is_game_open = true
	smartphone.hide()
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var game: Control = game_scene.instantiate()
	game.closed.connect(func():
		is_game_open = false
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
	)
	ui_layer.add_child(game)
