extends Node
signal updated
signal leveled_up(new_level: int)
signal achievement_unlocked(title: String)

var level: int = 1
var xp: int = 0
var games_played: int = 0
var wins_count: int = 0
var total_won: int = 0
var achievements: Array[String] = []
var claimed_missions: Array[String] = []
var win_streak: int = 0
func xp_needed() -> int:
	return level * 100

func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		leveled_up.emit(level)
		AudioManager.play("levelup")
	if level >= 5:
		_unlock("VIP Member(lvl 5)")
	updated.emit()

func record_bet() -> void:
	games_played += 1
	_unlock("First Bet")
	add_xp(15)

func record_win(amount: int) -> void:
	wins_count += 1
	total_won += amount
	if EconomyManager.balance >= 1500:
		_unlock("HIGH ROLLER 1500 +CHP")
	add_xp(25)
	win_streak += 1
	if win_streak >= 3:
		_unlock("hot streak (3wins)")

func reset_streak() -> void:
	if win_streak > 0:
		win_streak = 0
		updated.emit()

func claim_mission(mission_id: String, reward_chp: int, reward_xp: int) -> bool:
	if mission_id in claimed_missions:
		return false
	claimed_missions.append(mission_id)
	EconomyManager.add_chips(reward_chp, "Mission Reward")
	add_xp(reward_xp)
	updated.emit()
	return true
	
func _unlock(title: String) -> void:
	if not title in achievements:
		achievements.append(title)
		achievement_unlocked.emit(title)
