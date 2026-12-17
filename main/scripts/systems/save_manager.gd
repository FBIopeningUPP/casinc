extends Node

const SAVE_PATH := "user://save_data.json"
var phone_theme: String = "Midnight"

func _ready() -> void:
	load_game()
	EconomyManager.balance_changed.connect(func(_b): save_game())
	ProgressionManager.updated.connect(save_game)


func save_game() -> void:
	var data := {
		"balance": EconomyManager.balance,
		"daily_claimed": EconomyManager.daily_claimed,
		"transactions": EconomyManager.transactions,
		"level": ProgressionManager.level,
		"xp": ProgressionManager.xp,
		"games_played": ProgressionManager.games_played,
		"wins_count": ProgressionManager.wins_count,
		"total_won": ProgressionManager.total_won,
		"achievements": ProgressionManager.achievements,
		"claimed_missions": ProgressionManager.claimed_missions,
		"win_streak": ProgressionManager.win_streak,
		"phone_theme": phone_theme,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	
	EconomyManager.balance = parsed.get("balance", 1000)
	EconomyManager.daily_claimed = parsed.get("daily_claimed", false)
	EconomyManager.transactions.assign(parsed.get("transactions", []))
	
	ProgressionManager.level = parsed.get("level", 1)
	ProgressionManager.xp = parsed.get("xp", 0)
	ProgressionManager.games_played = parsed.get("games_played", 0)
	ProgressionManager.wins_count = parsed.get("wins_count", 0)
	ProgressionManager.total_won = parsed.get("total_won", 0)
	ProgressionManager.achievements.assign(parsed.get("achievements", []))
	ProgressionManager.claimed_missions.assign(parsed.get("claimed_missions", []))
	ProgressionManager.win_streak = parsed.get("win_streak", 0)
	phone_theme = parsed.get("phone_theme", "Midnight")


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func reset_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	EconomyManager.balance = 1000
	EconomyManager.daily_claimed = false
	EconomyManager.transactions.clear()
	ProgressionManager.level = 1
	ProgressionManager.xp = 0
	ProgressionManager.games_played = 0
	ProgressionManager.wins_count = 0
	ProgressionManager.total_won = 0
	ProgressionManager.achievements.clear()
	ProgressionManager.claimed_missions.clear()
	ProgressionManager.win_streak = 0
	save_game()
