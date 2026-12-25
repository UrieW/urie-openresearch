extends Button

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var title: Control = owner

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title.btn_pressed = false
	if OS.has_feature("web"):
		get_parent().visible = false # Hides Panel3 so the menu collapses cleanly
		$"../../Panel4/crdbtn".focus_neighbor_bottom = $"../../Panel4/crdbtn".get_path()
		return

func _on_pressed() -> void:
	if main.has_signal("exit_opened"):
		main.exit_opened.emit()

	
