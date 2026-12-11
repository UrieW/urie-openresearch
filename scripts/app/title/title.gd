extends Control
signal menu_opened

@onready var start_prompt: Label = $startp

@onready var menu_scene: Control = $mainmenu # Update to your menu path
var is_menu_open: bool = false

func _input(event: InputEvent) -> void:
	if is_menu_open:
		return
		
	# Trigger on any keyboard press, controller button, or mouse click (ignores mouse movement)
	if (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton) and event.pressed and not event.is_echo():
		is_menu_open = true
		get_viewport().set_input_as_handled()
		open_menu()

func open_menu() -> void:
	# Hide the prompt
	start_prompt.hide()	
	# Instantiate and fade in the menu on top of the title scene
	menu_scene.show()
	
	menu_opened.emit()
