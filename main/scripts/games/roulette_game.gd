extends Control

signal closed

const BET_OPTIONS: Array[int] = [10, 50, 100, 250]
const RED_NUMBERS: Array[int] = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
var bet_amount: int = 50
var _wheel: Control

@onready var wheel_label: Label = $ColorRect/VBoxContainer/WheelLabel
@onready var result_label: Label = $ColorRect/VBoxContainer/ResultLabel
@onready var red_button: Button = $ColorRect/VBoxContainer/HBoxContainer/RedButton
@onready var black_button: Button = $ColorRect/VBoxContainer/HBoxContainer/BlackButton
@onready var close_button: Button = $ColorRect/VBoxContainer/HBoxContainer/CloseButton

func _ready() -> void:
	_add_wheel_ui()
	_add_bet_bar()
	red_button.pressed.connect(func(): _spin("red"))
	black_button.pressed.connect(func(): _spin("black"))
	close_button.pressed.connect(_on_close_pressed)

func _add_wheel_ui() -> void:
	var holder := CenterContainer.new()
	var stack := Control.new()
	stack.custom_minimum_size = Vector2(200, 210)
	
	_wheel = RouletteWheel.new()
	_wheel.size = Vector2(180, 180)
	_wheel.position = Vector2(10, 22)
	_wheel.pivot_offset = Vector2(90, 90)
	stack.add_child(_wheel)
	
	var pointer := Label.new()
	pointer.text = "▼"
	pointer.position = Vector2(90, 0)
	pointer.add_theme_font_size_override("font_size", 22)
	pointer.modulate = Color(1, 0.85, 0.2)
	stack.add_child(pointer)
	
	holder.add_child(stack)
	$ColorRect/VBoxContainer.add_child(holder)
	$ColorRect/VBoxContainer.move_child(holder, 1)

func _add_bet_bar() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for amt in BET_OPTIONS:
		var b := Button.new()
		b.text = "%d" % amt
		b.pressed.connect(func():
			bet_amount = amt
			result_label.text = "Bet: %d CHP" % bet_amount
		)
		row.add_child(b)
	$ColorRect/VBoxContainer.add_child(row)
	$ColorRect/VBoxContainer.move_child(row, 2)

func _spin(choice: String) -> void:
	if not EconomyManager.spend_chips(bet_amount):
		result_label.text = "Not enough CHP"
		return
	red_button.disabled = true
	black_button.disabled = true
	close_button.disabled = true
	result_label.text = "Spinning..."
	
	var number: int = randi_range(0, 36)
	var slice_angle := TAU / 37
	var target_rot := _wheel.rotation + 4 * TAU + fposmod(-number * slice_angle - _wheel.rotation, TAU)
	
	var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_wheel, "rotation", target_rot, 2.2)
	await tw.finished
	
	red_button.disabled = false
	black_button.disabled = false
	close_button.disabled = false
	
	var color_name := "green"
	if number != 0:
		color_name = "red" if number in RED_NUMBERS else "black"
	wheel_label.text = "%d (%s)" % [number, color_name.to_upper()]
	
	if color_name == choice:
		EconomyManager.add_chips(bet_amount * 2)
		result_label.text = "You win! +%d CHP" % (bet_amount * 2)
	else:
		result_label.text = "You lose!"
		AudioManager.play("lose")
		ProgressionManager.reset_streak()

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()

class RouletteWheel extends Control:
	const RED_NUMS: Array[int] = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
	func _draw() -> void:
		var center := size / 2
		var r := minf(size.x, size.y) * 0.48
		var step := TAU / 37
		draw_circle(center, r + 4, Color(0.85, 0.7, 0.2))
		for i in range(37):
			var a0 := -PI / 2.0 + (i - 0.5) * step
			var a1 := a0 + step
			var col := Color(0.1, 0.65, 0.25) if i == 0 else (Color(0.8, 0.15, 0.15) if i in RED_NUMS else Color(0.12, 0.12, 0.14))
			draw_colored_polygon(PackedVector2Array([
				center,
				center + Vector2.from_angle(a0) * r,
				center + Vector2.from_angle(a1) * r,
			]), col)
		draw_circle(center, r * 0.35, Color(0.25, 0.18, 0.1))
		draw_circle(center, r * 0.15, Color(0.85, 0.7, 0.2))
