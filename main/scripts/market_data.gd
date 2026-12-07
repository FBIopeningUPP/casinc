extends Node

signal crypto_updated(data: Dictionary)
signal request_failed(message: String)
signal rates_updated(rates: Dictionary)
signal markets_updated(rates: Dictionary)

const CRYPTO_URL := "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana,dogecoin&vs_currencies=usd&include_24hr_change=true"
const RATES_URL := "https://open.er-api.com/v6/latest/USD"
const MARKET_SYMBOLS: Array[String] = ["%5EGSPC", "%5EIXIC", "%5ENSEI", "AAPL"]
const CACHE_SECONDS := 60

var crypto_cache: Dictionary = {}
var last_crypto_fetch: float = 0
var is_fetching_crypto: bool = false

var rates_cache: Dictionary = {}
var last_rates_fetch: float = 0
var is_fetching_rates: bool = false

var markets_cache: Dictionary = {}
var last_markets_fetch: float = 0.0
var is_fetching_markets: bool = false
var _pending_symbols: Array[String] = []
var _markets_temp: Dictionary = {}

func fetch_crypto(force: bool = false) -> void:
	var now := Time.get_unix_time_from_system()
	if not force and not crypto_cache.is_empty() and (now - last_crypto_fetch) < CACHE_SECONDS:
		crypto_updated.emit(crypto_cache)
		return
	if is_fetching_crypto:
		return
	
	is_fetching_crypto = true
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_crypto_completed.bind(http))
	var err := http.request(CRYPTO_URL)
	if err != OK:
		is_fetching_crypto = false
		http.queue_free()
		request_failed.emit("Network request failed")

func _on_crypto_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	is_fetching_crypto = false
	http.queue_free()
	
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		request_failed.emit("API ERROR (%d)" % code)
		return
	
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		request_failed.emit("inavlid data")
		return
	
	crypto_cache = parsed
	last_crypto_fetch = Time.get_unix_time_from_system()
	crypto_updated.emit(crypto_cache)

func fetch_rates(force: bool = false) -> void:
	var now := Time.get_unix_time_from_system()
	if not force and not rates_cache.is_empty() and (now - last_rates_fetch) < CACHE_SECONDS:
		rates_updated.emit(rates_cache)
		return
	if is_fetching_rates:
		return
	
	is_fetching_rates = true
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_rates_completed.bind(http))
	var err := http.request(RATES_URL)
	if err != OK:
		is_fetching_rates = false
		http.queue_free()
		request_failed.emit("network rewquest failed")

func _on_rates_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	is_fetching_rates	= false
	http.queue_free()
	
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		request_failed.emit("API ERROR (%d)" % code)
		return
	
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("rates"):
		request_failed.emit("invalid rate data")
		return
	
	rates_cache = parsed["rates"]
	last_rates_fetch = Time.get_unix_time_from_system()
	rates_updated.emit(rates_cache)
	
func fetch_markets(force: bool = false) -> void:
	var now := Time.get_unix_time_from_system()
	if not force and not markets_cache.is_empty() and (now - last_markets_fetch) < CACHE_SECONDS:
		markets_updated.emit(markets_cache)
		
		return
		
	if is_fetching_markets:
		return
	
	is_fetching_markets = true
	_markets_temp = {}
	_pending_symbols = MARKET_SYMBOLS.duplicate()
	_fetch_next_symbol()


func _fetch_next_symbol() -> void:
	if _pending_symbols.is_empty():
		is_fetching_markets = false
		markets_cache = _markets_temp
		last_markets_fetch = Time.get_unix_time_from_system()
		markets_updated.emit(markets_cache)
		return

	var sym: String = _pending_symbols.pop_front()
	var url := "https://query1.finance.yahoo.com/v8/finance/chart/%s?interval=1d&range=2d" % sym
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_market_symbol_completed.bind(sym, http))
	var err := http.request(url, ["User-Agent: Mozilla/5.0"])
	if err != OK:
		http.queue_free()
		_fetch_next_symbol()


func _on_market_symbol_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, sym: String, http: HTTPRequest) -> void:
	http.queue_free()
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_DICTIONARY:
			var chart: Dictionary = parsed.get("chart", {})
			var results: Array = chart.get("result", [])
			if not results.is_empty():
				var meta: Dictionary = results[0].get("meta", {})
				var price: float = meta.get("regularMarketPrice", 0.0)
				var prev: float = meta.get("chartPreviousClose", price)
				var pct := ((price - prev) / prev) * 100.0 if prev > 0.0 else 0.0
				_markets_temp[sym] = {"price": price, "change": pct}
	_fetch_next_symbol()
