extends Node2D

const SLOTS_SCENE: PackedScene = preload("res://scenes/games/slots_game.tscn")
const BLACKJACK_SCENE: PackedScene = preload("res://scenes/games/blackjack_game.tscn")
const ROULETTE_SCENE: PackedScene = preload("res://scenes/games/roulette_game.tscn")
const DICE_SCENE: PackedScene = preload("res://scenes/games/dice_game.tscn")
const PLINKO_SCENE: PackedScene = preload("res://scenes/games/plinko_game.tscn")

@onready var ui_layer: CanvasLayer = $UILayer
@onready var interactable: Interactable = $Interactable
@onready var blackjack_interactable: Interactable = $BlackJackInteractable
@onready var roulette_interactable: Interactable = $RouletteInteractable
@onready var dice_interactable: Interactable = $DiceInteractable
@onready var plinko_interactable: Interactable = $PlinkoInteractable
@onready var vip_slot_interactable: Interactable = $VipSlotInteractable
@onready var info_board_interactable: Interactable = $InfoBoardInteractable
var _info_index: int = 0
@onready var player: CharacterBody2D = $Player
@onready var interaction_prompt: Label = $UILayer/InteractionPrompt
@onready var balance_label: Label = $UILayer/BalanceLabel
@onready var smartphone: Control = $UILayer/Smartphone
@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer
@onready var decor_layer: TileMapLayer = $DecorLayer

func _ready() -> void:
	_build_map()
	interactable.interacted.connect(_on_interactable_interacted)
	$SlotMachine2.interacted.connect(_on_interactable_interacted)
	$SlotMachine3.interacted.connect(_on_interactable_interacted)
	blackjack_interactable.interacted.connect(_on_blackjack_interacted)
	roulette_interactable.interacted.connect(func(): _open_game(ROULETTE_SCENE))
	dice_interactable.interacted.connect(func(): _open_game(DICE_SCENE))
	plinko_interactable.interacted.connect(func(): _open_game(PLINKO_SCENE))
	vip_slot_interactable.interacted.connect(_on_vip_slot_interacted)
	info_board_interactable.interacted.connect(_on_info_board_interacted)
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


func _on_vip_slot_interacted() -> void:
	var game := _open_game(SLOTS_SCENE)
	if game:
		game.set_stakes(200, 1500, 350, "VIP SLOTS")


func _on_info_board_interacted() -> void:
	var tips := [
		"Move: WASD / Arrows | Interact: E | Phone: Tab or P",
		"Claim +200 CHP daily in your Phone -> Wallet!",
		"Reach Level 5 to unlock the VIP Corner & High-Stakes Slots!",
	]
	interaction_prompt.text = tips[_info_index % tips.size()]
	_info_index += 1

var is_game_open: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_phone") and not is_game_open:
		smartphone.toggle()

func _build_map() -> void:
	# Ornate carved stone floor across 60x34 tiles (1920x1088)
	for x in range(60):
		for y in range(34):
			floor_layer.set_cell(Vector2i(x, y), 1, Vector2i(10, 10))

	# Carpets (source 0): burgundy (0,2), green (5,2), gold (0,6), blue (5,6)
	_fill_carpet(Rect2i(2, 3, 19, 12), Vector2i(0, 2))   # Slots Area
	_fill_carpet(Rect2i(2, 17, 19, 15), Vector2i(0, 2))  # Main Lobby
	_fill_carpet(Rect2i(23, 14, 35, 10), Vector2i(5, 2)) # Table Games
	_fill_carpet(Rect2i(23, 26, 35, 6), Vector2i(5, 6))  # Arcade Corner
	_fill_carpet(Rect2i(39, 3, 19, 9), Vector2i(0, 6))   # VIP Corner

	# Top wall along rows 0..2 (source 1: red luxury paneling 9,0..2, green at tables)
	for x in range(60):
		var col := 9 if x < 38 else 11
		wall_layer.set_cell(Vector2i(x, 0), 1, Vector2i(col, 0))
		wall_layer.set_cell(Vector2i(x, 1), 1, Vector2i(col, 1))
		wall_layer.set_cell(Vector2i(x, 2), 1, Vector2i(col, 2))

	# Doors (source 2) & Posters (source 3) on top wall
	for dx in [0, 1]:
		for dy in [0, 1]:
			decor_layer.set_cell(Vector2i(10 + dx, 1 + dy), 2, Vector2i(3 + dx, 2 + dy)) # Stained glass entrance
			decor_layer.set_cell(Vector2i(48 + dx, 1 + dy), 2, Vector2i(3 + dx, dy))     # VIP wood door

	var poster_xs := [4, 7, 15, 20, 26, 31, 42, 53]
	for i in range(poster_xs.size()):
		decor_layer.set_cell(Vector2i(poster_xs[i], 1), 3, Vector2i(i % 5, i / 5))


func _fill_carpet(rect: Rect2i, atlas: Vector2i) -> void:
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			floor_layer.set_cell(Vector2i(x, y), 0, atlas)


func _open_game(game_scene: PackedScene) -> Control:
	if is_game_open:
		return null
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
	return game
