extends Node

signal crypto_updated(data: Dictionary)
signal request_failed(message: String)

const CRYPTO_URL := "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana,dogecoin&vs_currencies=usd&include_24hr_change=true"
const CACHE_SECONDS := 60

var crypto_cache: Dictionary = {}
var last_crypto_fetch: float = 0
var is_fetching_crypto: bool = false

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
