extends VBoxContainer

@onready var status_label: Label = $StatusLabel
@onready var refresh_button: Button = $RefreshButton
@onready var coins_list: VBoxContainer = $CoinsList

func _ready() -> void:
	refresh_button.pressed.connect(_on_refresh_pressed)
	MarketData.crypto_updated.connect(_on_crypto_updated)
	status_label.text = "Loading Prices"
	MarketData.fetch_crypto()

func _on_refresh_pressed() -> void:
	status_label.text = "Refreshing..."
	MarketData.fetch_crypto(true)

func _on_crypto_updated(data: Dictionary) -> void:
	status_label.text = "LIVE USD PRICES"
	for child in coins_list.get_children():
		child.queue_free()
	
	var names := {
		"bitcoin": "BTC",
		"ethereum": "ETH",
		"solana": "SOL",
		"dogecoin": "DOGE",
	}
	
	for coin_id in names.keys():
		if not data.has(coin_id):
			continue
		var info: Dictionary = data[coin_id]
		var price: float = info.get("usd", 0)
		var change: float = info.get("usd_24h_change", 0)
		var sign_str := "+" if change >= 0 else ""
		
		var ibl := Label.new()
		ibl.text = "%s: $%.2f (%s%.2f%%)" % [names[coin_id], price, sign_str, change]
		ibl.add_theme_font_size_override("font_size", 20)
		ibl.modulate = Color(0.4, 1, 0.5) if change >= 0 else Color(1, .45, .45)
		coins_list.add_child(ibl)
