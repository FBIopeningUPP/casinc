extends Control

const WALLET_SCENE: PackedScene = preload("res://scenes/phone/wallet_app.tscn")
const CRYPTO_SCENE: PackedScene = preload("res://scenes/phone/crypto_app.tscn")
const CONVERTER_SCENE: PackedScene = preload("res://scenes/phone/converter_app.tscn")
const MARKETS_SCENE: PackedScene = preload("res://scenes/phone/markets_app.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/phone/settings_app.tscn")
const NEWS_SCENE: PackedScene = preload("res://scenes/phone/news_app.tscn")
const PROFILE_SCENE: PackedScene = preload("res://scenes/phone/profile_app.tscn")
const MISSIONS_SCENE: PackedScene = preload("res://scenes/phone/missions_app.tscn")

@onready var title_label: Label = $PhoneBody/Layout/TopBar/TitleLabel
@onready var back_button: Button = $PhoneBody/Layout/TopBar/BackButton
@onready var home_grid: GridContainer = $PhoneBody/Layout/HomeGrid
@onready var app_container: Control = $PhoneBody/Layout/AppContainer

@onready var wallet_button: Button = $PhoneBody/Layout/HomeGrid/WalletButton
@onready var crypto_button: Button = $PhoneBody/Layout/HomeGrid/CryptoButton
@onready var markets_button: Button = $PhoneBody/Layout/HomeGrid/MarketsButton
@onready var converter_button: Button = $PhoneBody/Layout/HomeGrid/ConverterButton
@onready var settings_button: Button = $PhoneBody/Layout/HomeGrid/SettingsButton
@onready var news_button: Button = $PhoneBody/Layout/HomeGrid/NewsButton
@onready var profile_button: Button = $PhoneBody/Layout/HomeGrid/ProfileButton
@onready var missions_button: Button = $PhoneBody/Layout/HomeGrid/MissionsButton

func _ready() -> void:
	back_button.pressed.connect(_show_home)
	wallet_button.pressed.connect(func(): _open_app("Wallet", WALLET_SCENE))
	crypto_button.pressed.connect(func(): _open_app("Crypto", CRYPTO_SCENE))
	converter_button.pressed.connect(func(): _open_app("Converter", CONVERTER_SCENE))
	markets_button.pressed.connect(func(): _open_app("Markets", MARKETS_SCENE))
	settings_button.pressed.connect(func(): _open_app("Settings", SETTINGS_SCENE))
	news_button.pressed.connect(func(): _open_app("News", NEWS_SCENE))
	profile_button.pressed.connect(func(): _open_app("Proofile", PROFILE_SCENE))
	missions_button.pressed.connect(func(): _open_app("Mission", MISSIONS_SCENE))
	_show_home()

func _show_home() -> void:
	title_label.text = "CASINC OS"
	home_grid.show()
	app_container.hide()
	back_button.hide()
	for child in app_container.get_children():
		child.queue_free()

func _open_placeholder(app_name: String) -> void:
	_clear_app()
	title_label.text = app_name
	home_grid.hide()
	app_container.show()
	back_button.show()
	
	var ibl := Label.new()
	ibl.text = "%s app coming soon..." % app_name
	app_container.add_child(ibl)

func _open_app(app_name: String, scene: PackedScene) -> void:
	_clear_app()
	title_label.text = app_name
	home_grid.hide()
	app_container.show()
	back_button.show()
	app_container.add_child(scene.instantiate())

func _clear_app() -> void:
	for child in app_container.get_children():
		child.queue_free()
	
