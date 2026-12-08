class_name Interactable
extends Area2D

signal interacted

@export var prompt_text: String = "Press E to interact"

func interact() -> void:
	interacted.emit()
