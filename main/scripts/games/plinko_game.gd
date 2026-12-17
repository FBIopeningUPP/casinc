extends Control

signal closed

const BET_AMOUNT: int = 50
const PAYOUTS: Array[int] = [150, 75, 25, 10, 25, 75, 150]

@onready var result_label: Label = $ColorRect/ResultLabel
@onready var board: Node2D = $ColorRect/Board
@onready var drop_button: Button = $ColorRect/Buttons/DropButton
@onready var close_button: Button = $ColorRect/Buttons/CloseButton

func _ready() -> void:
	drop_button.pressed.connect(_on_drop_pressed)
	close_button.pressed.connect(_on_close_pressed)
	drop_button.modulate = Color(1.0, 0.92, 0.55)
	close_button.modulate = Color(0.82, 0.82, 0.88, 0.9)
	_build_walls()
	_build_pegs()
	_build_buckets()


func _build_walls() -> void:
	for x_pos in [72.0, 448.0]:
		var wall := StaticBody2D.new()
		wall.position = Vector2(x_pos, 235.0)
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(12, 310)
		shape.shape = rect
		wall.add_child(shape)
		board.add_child(wall)

func _build_pegs() -> void:
	var rows := 6
	var start_y := 120
	var row_gap := 40
	var col_gap := 44
	
	for row in range(rows):
		var count := 3 + row
		var start_x := 260.0 - ((count - 1) * col_gap) / 2.0
		for col in range(count):
			var peg := StaticBody2D.new()
			peg.position = Vector2(start_x + col * col_gap, start_y + row * row_gap)
			
			var shape := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = 5
			shape.shape = circle
			peg.add_child(shape)
			
			var dot := ColorRect.new()
			dot.size = Vector2(8, 8)
			dot.position = Vector2(-4, -4)
			dot.color = Color(0.95, 0.85, 0.45, 1)
			peg.add_child(dot)
			
			board.add_child(peg) 

func _build_buckets() -> void:
	var gap := 48
	var start_x := 260.0 - ((PAYOUTS.size() - 1) * gap) / 2.0
	for i in range(PAYOUTS.size()):
		var payout := PAYOUTS[i]
		var bucket := Area2D.new()
		bucket.position = Vector2(start_x + i * gap, 365)
		
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(42, 24)
		shape.shape = rect
		bucket.add_child(shape)
		
		var bg := ColorRect.new()
		bg.size = Vector2(42, 24)
		bg.position = Vector2(-21, -12)
		if payout >= 150:
			bg.color = Color(0.75, 0.2, 0.2, 1)
		elif payout >= 75:
			bg.color = Color(0.75, 0.45, 0.15, 1)
		elif payout >= 25:
			bg.color = Color(0.2, 0.45, 0.3, 1)
		else:
			bg.color = Color(0.2, 0.25, 0.35, 1)
		bucket.add_child(bg)

		var lbl := Label.new()
		lbl.text = str(payout)
		lbl.size = Vector2(42, 24)
		lbl.position = Vector2(-21, -12)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		bucket.add_child(lbl)
		bucket.body_entered.connect(_on_bucket_entered.bind(payout))
		board.add_child(bucket)

		if i < PAYOUTS.size() - 1:
			var divider := StaticBody2D.new()
			divider.position = Vector2(start_x + i * gap + gap / 2.0, 365.0)
			var d_shape := CollisionShape2D.new()
			var d_rect := RectangleShape2D.new()
			d_rect.size = Vector2(6, 28)
			d_shape.shape = d_rect
			divider.add_child(d_shape)
			var d_vis := ColorRect.new()
			d_vis.size = Vector2(4, 28)
			d_vis.position = Vector2(-2, -14)
			d_vis.color = Color(0.6, 0.65, 0.75, 1)
			divider.add_child(d_vis)
			board.add_child(divider)

func _on_bucket_entered(body: Node2D, payout: int) -> void:
	body.queue_free()
	EconomyManager.add_chips(payout)
	if payout >= 150:
		AudioManager.play("jackpot")
	result_label.text = "Won +%d CHP!" % payout

func _on_drop_pressed() -> void:
	if not EconomyManager.spend_chips(BET_AMOUNT):
		result_label.text = "NOT ENOUGH CHP"
		return
	
	var ball := RigidBody2D.new()
	ball.position = Vector2(260 + randf_range(-10, 10), 85)
	var mat := PhysicsMaterial.new()
	mat.bounce = .45
	mat.friction = .1
	ball.physics_material_override = mat
	
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8
	shape.shape = circle
	ball.add_child(shape)
	
	var dot := ColorRect.new()
	dot.size = Vector2(12, 12)
	dot.position = Vector2(-6, -6)
	dot.color = Color(1, 0.8, 0.2, 1)
	ball.add_child(dot)
	
	board.add_child(ball)

func _on_close_pressed() -> void:
	closed.emit()
	queue_free()
