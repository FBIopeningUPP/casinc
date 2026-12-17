extends VBoxContainer

@onready var balance_label: Label = $BalanceLabel
@onready var daily_button: Button = $DailyButton
@onready var history_list: VBoxContainer = $HistoryScroll/HistoryList

func _ready() -> void:
	daily_button.pressed.connect(_on_daily_pressed)
	EconomyManager.balance_changed.connect(_on_balance_changed)
	_refresh()

func _on_balance_changed(_b: int) -> void:
	_refresh()

func _refresh() -> void:
	balance_label.text = "Balance: %d CHP" % EconomyManager.balance
	if not EconomyManager.daily_claimed:
		daily_button.disabled = false
		daily_button.text = "Claim Daily (+200 CHP)"
	elif EconomyManager.can_claim_bailout():
		daily_button.disabled = false
		daily_button.text = "Bailout (+100 CHP)"
	else:
		daily_button.disabled = true
		daily_button.text = "Daily Claimed"
	
	for child in history_list.get_children():
		child.queue_free()
	
	for entry in EconomyManager.transactions:
		var lbl := Label.new()
		lbl.text = entry
		lbl.add_theme_font_size_override("font_size", 20)
		history_list.add_child(lbl)
	
func _on_daily_pressed() -> void:
	if not EconomyManager.daily_claimed:
		EconomyManager.claim_daily()
	elif EconomyManager.can_claim_bailout():
		EconomyManager.claim_bailout()
	_refresh()
