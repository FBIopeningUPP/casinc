extends VBoxContainer

const NEWS_URL := "https://min-api.cryptocompare.com/data/v2/news/?lang=EN"
const CASINO_NEWS: Array[String] = [
	"[CASINC] Claim +200 CHP daily in your wallet!",
	"[CASINC] VIP Lounge unlocks at Level 5",
	"[CASINC] Try Plinko for up to 150 CHP!",
]

@onready var refresh_button: Button = $RefreshButton
@onready var news_list: VBoxContainer = $NewsScroll/NewsList

func _ready() -> void:
	refresh_button.pressed.connect(_load_news)
	_load_news()
	
func _load_news() -> void:
	_show_items(CASINO_NEWS + ["Loading market news..."])
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_news_completed.bind(http))
	if http.request(NEWS_URL) != OK:
		http.queue_free()
		_show_items(CASINO_NEWS + ["Offline: market news unavailable"])

func _on_news_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	http.queue_free()
	var items: Array[String] = CASINO_NEWS.duplicate()
	
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_DICTIONARY and parsed.has("Data"):
			var articles: Array = parsed["Data"]
			for i in range(min(5, articles.size())):
				var a: Dictionary = articles[i]
				items.append("[%s] %s" % [a.get("source", "NEWS"), a.get("title", "")])
	else:
		items.append("(Could not load market news)")
	_show_items(items)
func _show_items(items: Array[String]) -> void:
	for child in news_list.get_children():
		child.queue_free()
	for text in items:
		var ibl := Label.new()
		ibl.text = " " + text
		ibl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ibl.add_theme_font_size_override("font_size", 18)
		news_list.add_child(ibl)
