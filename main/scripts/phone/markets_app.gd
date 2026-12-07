extends VBoxContainer

@onready var status_label: Label = $StatusLabel
@onready var refresh_button: Button = $RefreshButton
@onready var indices_list: VBoxContainer = $IndicesList

func _ready() -> void:
	refresh_button.pressed.connect(_on_refresh_pressed)
	MarketData.markets_updated.connect(_on_markets_updated)
	status_label.text = "Loading markets..."
	MarketData.fetch_markets()

func _on_refresh_pressed() -> void:
	status_label.text = "Refreshing..."
	MarketData.fetch_markets(true)
	
func _on_markets_updated(data: Dictionary) -> void:
	for child in indices_list.get_children():
		child.queue_free()
	
	if data.is_empty():
		status_label.text = "Could not load market data"
		return
	
	status_label.text = "Live Markets"
	var labels := {
		"%5EGSPC": "S&P 500",
		"%5EIXIC": "NASDAQ",
		"%5ENSEI": "NIFTY 50",
		"AAPL": "AAPL",
	}
	
	for sym in labels.keys():
		if not data.has(sym):
			continue
		var info: Dictionary = data[sym]
		var price: float = info.get("price", 0)
		var change: float = info.get("change", 0)
		var sign_str := "+" if change >= 0 else ""
		
		var ibl := Label.new()
		ibl.text = "%s: %.2f (%s%.2f%%)" % [labels[sym], price, sign_str, change]
		ibl.add_theme_font_size_override("font_size", 20)
		ibl.modulate = Color(0.4, 1, 0.5) if change >= 0 else Color(1, 0.45, 0.45)
		indices_list.add_child(ibl)
