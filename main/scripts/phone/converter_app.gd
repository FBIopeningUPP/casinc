extends VBoxContainer

const CURRENCIES: Array[String] = ["USD", "INR", "EUR", "JPY"]

@onready var amount_input: LineEdit = $AmountInput
@onready var from_option: OptionButton = $CurrencyRow/FromOption
@onready var to_option: OptionButton = $CurrencyRow/ToOption
@onready var convert_button: Button = $ConvertButton
@onready var result_label: Label = $ResultLabel

var rates: Dictionary = {}

func _ready() -> void:
	for c in CURRENCIES:
		from_option.add_item(c)
		to_option.add_item(c)
	from_option.select(0)
	to_option.select(1)

	convert_button.pressed.connect(_convert)
	MarketData.rates_updated.connect(_on_rates_updated)
	MarketData.request_failed.connect(_on_request_failed)
	
	result_label.text = "Loading rates"
	MarketData.fetch_rates()

func _on_request_failed(msg: String) -> void:
	result_label.text = msg
	
func _on_rates_updated(new_rates: Dictionary) -> void:
	rates = new_rates
	_convert()

func _convert() -> void:
	if rates.is_empty():
		result_label.text = "Rates not laoded yet"
		return
	
	var amount := float(amount_input.text)
	var from_curr := CURRENCIES[from_option.selected]
	var to_curr := CURRENCIES[to_option.selected]
	
	var from_rate: float = rates.get(from_curr, 1)
	var to_rate: float = rates.get(to_curr, 1)
	var converted := (amount / from_rate) * to_rate
	
	result_label.text = "%.2f %s = %.2f %s" % [amount, from_curr, converted, to_curr]
