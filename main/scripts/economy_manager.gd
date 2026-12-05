extends Node

signal balance_changed(new_balance: int)
var balance: int = 1000

func can_afford(amount: int) -> bool:
	return amount > 0 and balance >= amount

func add_chips(amount: int) -> void:
	if amount <= 0:
		return
	balance += amount
	balance_changed.emit(balance)

func spend_chips(amount: int) -> bool:
	if not can_afford(amount):
		return false
	balance -= amount
	balance_changed.emit(balance)
	return true
