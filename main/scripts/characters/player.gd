extends CharacterBody2D

signal interactable_entered(prompt_text: String)
signal interactable_exited

@export var speed: float = 160

@onready var interaction_detector: Area2D = $InteractionDetector
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var current_interactable: Interactable = null

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	if direction.x != 0.0:
		sprite.flip_h = direction.x < 0.0
	sprite.play("walk" if direction.length() > 0.0 else "idle")
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interactable:
		current_interactable.interact()

func _ready() -> void:
	interaction_detector.area_entered.connect(_on_area_entered)
	interaction_detector.area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		current_interactable = area
		interactable_entered.emit(area.prompt_text)
	
func _on_area_exited(area: Area2D) -> void:
	if area == current_interactable:
		current_interactable = null
		interactable_exited.emit()
