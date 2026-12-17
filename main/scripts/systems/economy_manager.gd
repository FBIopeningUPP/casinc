extends Node

signal balance_changed(new_balance: int)
var balance: int = 1000
var transactions: Array[String] = []
var daily_claimed: bool = false

func can_afford(amount: int) -> bool:
	return amount > 0 and balance >= amount

func add_chips(amount: int, reason: String = "Win") -> void:
	if amount <= 0:
		return
	balance += amount
	if reason not in ["Daily Reward", "Emergency Bailout", "Mission Reward"]:
		ProgressionManager.record_win(amount)
	_log_tx("+%d CHP (%s)" % [amount, reason])
	balance_changed.emit(balance)
	AudioManager.play("win")

func spend_chips(amount: int, reason: String = "Bet") -> bool:
	if not can_afford(amount):
		return false
	balance -= amount
	ProgressionManager.record_bet()
	_log_tx("-%d CHP (%s)" % [amount, reason])
	balance_changed.emit(balance)
	AudioManager.play("click")
	return true

func claim_daily() -> bool:
	if daily_claimed:
		return false
	daily_claimed = true
	add_chips(200, "Daily Reward")
	return true
	
func can_claim_bailout() -> bool:
	return balance < 10 and daily_claimed

func claim_bailout() -> bool:
	if not can_claim_bailout():
		return false
	add_chips(100, "Emergency Bailout")
	return true

func _log_tx(entry: String) -> void:
	transactions.push_front(entry)
	if transactions.size() > 20:
		transactions.pop_back()
