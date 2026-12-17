extends VBoxContainer

@onready var status_label: Label = $StatusLabel
@onready var refresh_button: Button = $RefreshButton
@onready var coins_list: VBoxContainer = $CoinsList

func _ready() -> void:
	refresh_button.pressed.connect(_on_refresh_pressed)
	MarketData.crypto_updated.connect(_on_crypto_updated)
	MarketData.request_failed.connect(_on_request_failed)
	status_label.text = "Loading Prices"
	MarketData.fetch_crypto()

func _on_request_failed(msg: String) -> void:
	status_label.text = msg

func _on_refresh_pressed() -> void:
	status_label.text = "Refreshing..."
	MarketData.fetch_crypto(true)

func _on_crypto_updated(data: Dictionary) -> void:
	var now_str := Time.get_time_string_from_system().substr(0, 5)
	status_label.text = "Live USD * UPDATED %s" % now_str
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
	
	if data.has("bitcoin"):
		var btc_chg: float = data["bitcoin"].get("usd_24h_change", 0)
		_add_mini_chart(btc_chg)

func _add_mini_chart(change_pct: float) -> void:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(280, 64)
	var line := Line2D.new()
	line.width = 2.5
	line.default_color = Color(0.4, 1, 0.5) if change_pct >= 0 else Color(1, .45, 0.45)
	
	var y := 48 if change_pct >= 0 else 16
	for i in range(8):
		var step := -4 if change_pct >= 0 else 4
		y = clampf(y + step + randf_range(-6, 6), 6, 58)
		line.add_point(Vector2(i + 38, y))
	
	holder.add_child(line)
	coins_list.add_child(holder)
