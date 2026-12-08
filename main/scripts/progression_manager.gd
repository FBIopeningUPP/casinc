extends Node

signal updated

var level: int = 1
var xp: int = 0
var games_played: int = 0
var wins_count: int = 0
var total_won: int = 0
var achievements: Array[String] = []

func xp_needed() -> int:
	return level * 100
	
func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
	if level >= 5:
		_unlock("VIP Member(lvl 5)")
	updated.emit()

func record_bet() -> void:
	games_played += 1
	_unlock("First bet")
	add_xp(15)

func record_win(amount: int) -> void:
	wins_count += 1
	total_won += amount
	if EconomyManager.balance >= 1500:
		_unlock("HIGH ROLLER 1500+ CHP")
	add_xp(25)

func _unlock(title: String) -> void:
	if not title in achievements:
		achievements.append(title)
