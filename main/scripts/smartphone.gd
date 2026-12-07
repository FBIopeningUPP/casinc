extends Control
@onready var title_label: Label = $PhoneBody/Layout/TopBar/TitleLabel
@onready var back_button: Button = $PhoneBody/Layout/TopBar/BackButton
@onready var home_grid: GridContainer = $PhoneBody/Layout/HomeGrid
@onready var app_container: Control = $PhoneBody/Layout/AppContainer

@onready var wallet_button: Button = $PhoneBody/Layout/HomeGrid/WalletButton
@onready var crypto_button: Button = $PhoneBody/Layout/HomeGrid/CryptoButton
@onready var converter_button: Button = $PhoneBody/Layout/HomeGrid/ConverterButton
@onready var settings_button: Button = $PhoneBody/Layout/HomeGrid/SettingsButton

func _ready() -> void:
	back_button.pressed.connect(_show_home)
	wallet_button.pressed.connect(func(): _open_placeholder("Wallet"))
	crypto_button.pressed.connect(func(): _open_placeholder("Crypto"))
	converter_button.pressed.connect(func(): _open_placeholder("Converter"))
	settings_button.pressed.connect(func(): _open_placeholder("Settings"))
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

func _clear_app() -> void:
	for child in app_container.get_children():
		child.queue_free()
	
