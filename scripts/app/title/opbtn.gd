extends Button

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var title: Control = owner

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title.btn_pressed = false

func _on_pressed() -> void:
	
	if main.has_signal("options_opened"):
		main.options_opened.emit()
