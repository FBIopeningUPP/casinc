extends VBoxContainer

@onready var balance_label: Label = $BalanceLabel
@onready var daily_button: Button = $DailyButton
@onready var history_list: VBoxContainer = $HistoryScroll/HistoryList

func _ready() -> void:
	daily_button.pressed.connect(_on_daily_pressed)
	EconomyManager.balance_changed.connect(func(_b): _refresh())
	_refresh()

func _refresh() -> void:
	balance_label.text = "Balance: %d CHP" % EconomyManager.balance
	daily_button.disabled = EconomyManager.daily_claimed
	if EconomyManager.daily_claimed:
		daily_button.text = "Daily Claimed"
	
	for child in history_list.get_children():
		child.queue_free()
	
	for entry in EconomyManager.transactions:
		var ibl := Label.new()
		ibl.text = entry
		ibl.add_theme_font_size_override("font_size", 20)
		history_list.add_child(ibl)
	
func _on_daily_pressed() -> void:
	EconomyManager.claim_daily()
	_refresh()
