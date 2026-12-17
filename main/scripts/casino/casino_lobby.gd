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
@onready var player: CharacterBody2D = $Player
@onready var interaction_prompt: Label = $UILayer/InteractionPrompt
@onready var balance_label: Label = $UILayer/BalanceLabel
@onready var smartphone: Control = $UILayer/Smartphone
@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer
@onready var decor_layer: TileMapLayer = $DecorLayer
var _info_index: int = 0
var _active_game: Control = null
var _hud_level_label: Label
var _hud_xp_bar: ProgressBar
var _toast_label: Label
var _last_balance: int = 0
var _hud_phone_hint: Label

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
	_setup_hud()
	_last_balance = EconomyManager.balance
	_on_balance_changed(EconomyManager.balance)
	EconomyManager.balance_changed.connect(_on_balance_changed)
	ProgressionManager.updated.connect(_updated_hud)
	ProgressionManager.leveled_up.connect(_on_leveled_up)
	ProgressionManager.achievement_unlocked.connect(_on_achievement_unlocked)
	_updated_hud()
	
func _on_interactable_interacted() -> void:
	_open_game(SLOTS_SCENE)

func _on_interactable_entered(prompt_text: String) -> void:
	interaction_prompt.text = prompt_text
	interaction_prompt.show()

func _on_interactable_exited() -> void:
	interaction_prompt.hide()

func _on_balance_changed(new_balance: int) -> void:
	balance_label.text = "CHP: %d" % new_balance
	var diff := new_balance - _last_balance
	_last_balance = new_balance
	if diff != 0:
		_spawn_chip_popup(diff)
	_updated_hud()

func _spawn_chip_popup(diff: int) -> void:
	var pop := Label.new()
	pop.text = ("+%d CHP" % diff) if diff > 0 else ("%d CHP" % diff)
	pop.modulate = Color(0.3, 1, 0.4) if diff > 0 else Color(1, 0.35, 0.35)
	pop.add_theme_font_size_override("font_size", 22)
	pop.position = balance_label.position + Vector2(120, 0)
	ui_layer.add_child(pop)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(pop, "position:y", pop.position.y  - 35, 0.8)
	tw.tween_property(pop, "modulate:a", 0, 0.8)
	tw.chain().tween_callback(pop.queue_free)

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
	if event.is_action_pressed("ui_cancel"):
		if is_game_open and is_instance_valid(_active_game) and not _active_game.close_button.disabled:
			_active_game._on_close_pressed()
			return
		if smartphone.visible:
			smartphone.toggle()
			return
	if event.is_action_pressed("toggle_phone") and not is_game_open:
		smartphone.toggle()

func _build_map() -> void:
	for x in range(44):
		for y in range(26):
			floor_layer.set_cell(Vector2i(x, y), 1, Vector2i(10, 10))

	_fill_carpet(Rect2i(2, 3, 14, 10), Vector2i(0, 2))
	_fill_carpet(Rect2i(2, 15, 14, 9), Vector2i(0, 2))
	_fill_carpet(Rect2i(18, 11, 24, 6), Vector2i(5, 2))
	_fill_carpet(Rect2i(18, 19, 24, 5), Vector2i(5, 6))
	_fill_carpet(Rect2i(29, 3, 13, 6), Vector2i(0, 6))

	for x in range(44):
		var col := 9 if x < 28 else 11
		wall_layer.set_cell(Vector2i(x, 0), 1, Vector2i(col, 0))
		wall_layer.set_cell(Vector2i(x, 1), 1, Vector2i(col, 1))
		wall_layer.set_cell(Vector2i(x, 2), 1, Vector2i(col, 2))
		wall_layer.set_cell(Vector2i(x, 25), 1, Vector2i(9, 2))

	for y in range(26):
		wall_layer.set_cell(Vector2i(0, y), 1, Vector2i(9, 2))
		wall_layer.set_cell(Vector2i(43, y), 1, Vector2i(11 if y < 9 else 9, 2))
	for y in range(3, 9):
		wall_layer.set_cell(Vector2i(28, y), 1, Vector2i(11, 2))

	for dx in [0, 1]:
		for dy in [0, 1]:
			decor_layer.set_cell(Vector2i(8 + dx, 1 + dy), 2, Vector2i(3 + dx, 2 + dy)) # Stained glass entrance
			decor_layer.set_cell(Vector2i(35 + dx, 1 + dy), 2, Vector2i(3 + dx, dy))     # VIP wood door

	var poster_xs := [3, 6, 12, 16, 20, 25, 31, 40]
	for i in range(poster_xs.size()):
		decor_layer.set_cell(Vector2i(poster_xs[i], 1), 3, Vector2i(i % 5, i / 5))


func _fill_carpet(rect: Rect2i, atlas: Vector2i) -> void:
	for x in range(rect.position.x - 1, rect.end.x + 1):
		for y in range(rect.position.y - 1, rect.end.y + 1):
			var is_border := x < rect.position.x or x >= rect.end.x or y < rect.position.y or y >= rect.end.y
			if is_border:
				floor_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 13))
			else:
				floor_layer.set_cell(Vector2i(x, y), 0, atlas)


func _open_game(game_scene: PackedScene) -> Control:
	if is_game_open:
		return null
	is_game_open = true
	smartphone.hide()
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var game: Control = game_scene.instantiate()
	_active_game = game
	game.closed.connect(func():
		is_game_open = false
		_active_game = null
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
	)
	ui_layer.add_child(game)
	return game

func _setup_hud() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(20, 60)
	_hud_level_label = Label.new()
	_hud_level_label.add_theme_font_size_override("font_size", 20)
	_hud_xp_bar = ProgressBar.new()
	_hud_xp_bar.custom_minimum_size = Vector2(180, 16)
	_hud_xp_bar.show_percentage = false
	box.add_child(_hud_level_label)
	box.add_child(_hud_xp_bar)
	_hud_phone_hint = Label.new()
	_hud_phone_hint.add_theme_font_size_override("font_size", 18)
	_hud_phone_hint.modulate = Color(1, 0.85, 0.2)
	box.add_child(_hud_phone_hint)
	ui_layer.add_child(box)
	
	_toast_label = Label.new()
	_toast_label.position = Vector2(660, 24)
	_toast_label.custom_minimum_size = Vector2(600, 40)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 26)
	_toast_label.modulate.a = 0
	ui_layer.add_child(_toast_label)
	
func _updated_hud() -> void:
	var streak_text := " | Streak: %d" % ProgressionManager.win_streak if ProgressionManager.win_streak > 0 else ""
	_hud_level_label.text = "Lv. %d (%d/%d XP)%s" % [ProgressionManager.level, ProgressionManager.xp, ProgressionManager.xp_needed(), streak_text]
	_hud_xp_bar.max_value = ProgressionManager.xp_needed()
	_hud_xp_bar.value = ProgressionManager.xp
	
	var has_reward := (not EconomyManager.daily_claimed) or EconomyManager.can_claim_bailout()
	var mission_checks := [
		["play_5", ProgressionManager.games_played >= 5],
		["win_2", ProgressionManager.wins_count >= 2],
		["play_25", ProgressionManager.games_played >= 25],
		["win_1000", ProgressionManager.total_won >= 1000],
	]
	for m in mission_checks:
		if m[1] and not (m[0] in ProgressionManager.claimed_missions):
			has_reward = true
	_hud_phone_hint.text = "[i] Reward ready in phone (Tab/P)" if has_reward else "Phone: Tab / P"

func _on_leveled_up(lv: int) -> void:
	_show_toast("LEVEL UP! You are now Lv. %d!" % lv)

func _on_achievement_unlocked(title: String) -> void:
	_show_toast("Achievement: %s" % title)

func _show_toast(msg: String) -> void:
	_toast_label.text = msg
	var tw := create_tween()
	tw.tween_property(_toast_label, "modulate:a", 1, 0.2)
	tw.tween_interval(2)
	tw.tween_property(_toast_label, "modulate:a", 0, 0.4)
