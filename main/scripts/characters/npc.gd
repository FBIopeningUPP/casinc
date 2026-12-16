extends CharacterBody2D

@export var is_dealer: bool = false
@export var npc_color: Color = Color(0.3, 0.7, 0.95, 1)
@export var custom_frames: SpriteFrames
@export var move_speed: float = 40
@export var dialogue_lines: Array[String] = [
	"Good luck tonight",
	"Have u tried plinko yet",
	"the vip lounge unlocks at level 5"
]

@onready var visual: AnimatedSprite2D = $AnimatedSprite2D
@onready var interactable: Interactable = $Interactable

var _move_dir: Vector2 = Vector2.ZERO
var _timer: float = 0
var _home_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	_home_pos = global_position
	if custom_frames:
		visual.sprite_frames = custom_frames
	visual.modulate = npc_color
	interactable.interacted.connect(_on_interacted)
	if not is_dealer:
		_pick_next_move()

func _physics_process(delta: float) -> void:
	if is_dealer:
		return
	_timer -= delta
	if _timer <= 0.0:
		_pick_next_move()
	velocity = _move_dir * move_speed
	if _move_dir.x != 0.0:
		visual.flip_h = _move_dir.x < 0.0
	visual.play("walk" if _move_dir.length() > 0.0 else "idle")
	move_and_slide()

func _pick_next_move() -> void:
	_timer = randf_range(1.5, 3.0)
	if global_position.distance_to(_home_pos) > 120.0:
		_move_dir = (_home_pos - global_position).normalized()
	elif randf() < 0.4:
		_move_dir = Vector2.ZERO
	else:
		_move_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()

func _on_interacted() -> void:
	var prompt := get_tree().current_scene.get_node_or_null("UILayer/InteractionPrompt") as Label
	if prompt and not dialogue_lines.is_empty():
		prompt.text = dialogue_lines.pick_random()
