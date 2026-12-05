extends Node2D

@onready var interactable: Interactable = $Interactable
@onready var player: CharacterBody2D = $Player
@onready var interaction_prompt: Label = $UILayer/InteractionPrompt

func _ready() -> void:
	interactable.interacted.connect(_on_interactable_interacted)
	player.interactable_entered.connect(_on_interactable_entered)
	player.interactable_exited.connect(_on_interactable_exited)

func _on_interactable_interacted() -> void:
	print("Interacted")

func _on_interactable_entered(prompt_text: String) -> void:
	interaction_prompt.text = prompt_text
	interaction_prompt.show()

func _on_interactable_exited() -> void:
	interaction_prompt.hide()
