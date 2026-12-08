extends StaticBody2D

@onready var interactable: Interactable = $Interactable

func _ready() -> void:
	_check_unlock()
	ProgressionManager.updated.connect(_check_unlock)
	interactable.interacted.connect(_on_interacted)
	
func _check_unlock() -> void:
	if ProgressionManager.level >= 5:
		queue_free()
	
func _on_interacted() -> void:
	var prompt := get_tree().current_scene.get_node_or_null("UILayer/InteractionPrompt") as Label
	if prompt:
		prompt.text = "VIP requires Level 5! (You are Lv. %d)" % ProgressionManager.level
