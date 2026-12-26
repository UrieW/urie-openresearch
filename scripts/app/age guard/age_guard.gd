extends Control

@onready var age_prompt: LineEdit = $qbox/ageinput
@onready var ok_btn: Button = $qbox/Panel/okay
@onready var y_btn: Button = $confirm/cfmmargs/pwin/pwinmargs/vbox/btnmargs/votes/Panel/Yes
@onready var n_btn: Button = $confirm/cfmmargs/pwin/pwinmargs/vbox/btnmargs/votes/Panel2/No
@onready var confirmpreload: PackedScene = preload("res://scenes/app/confirm/confirm.tscn")
@onready var confirm: Control = confirmpreload.instantiate()
@onready var main: Node2D = get_tree().root.get_node("main")

const SAVE_PATH := "user://options.cfg"

var age:int = 0

func _ready() -> void:
	age_prompt.text_submitted.connect(_on_okay_pressed)
	ok_btn.pressed.connect(_on_okay_pressed)
	ok_btn.focus_entered.connect($navsnd.play)
	ok_btn.pressed.connect($cfmsnd.play)
	
	y_btn.pressed.connect(on_yes_pressed)
	y_btn.focus_entered.connect($navsnd.play)
	y_btn.pressed.connect($cfmsnd.play)
	
	n_btn.pressed.connect(on_no_pressed)
	n_btn.focus_entered.connect($navsnd.play)
	n_btn.pressed.connect($cfmsnd.play)
	
	age_prompt.text_change_rejected.connect(erase_text)
	
	age_prompt.grab_focus()
	

func _on_okay_pressed() -> void:
	if age_prompt.text == str(int(age_prompt.text)):
		age = int(age_prompt.text)
		add_child(confirm)
		y_btn.grab_focus()
	else:
		age_prompt.text_change_rejected.emit()
		
func erase_text()->void:
	age_prompt.text = ""
	
func on_yes_pressed()->void:
	save_age()
	if main.has_signal("disc_opened"):
		main.disc_opened.emit()
	
func on_no_pressed()->void:
	confirm.queue_free()
	age_prompt.text_change_rejected.emit()
	age_prompt.grab_focus()
	
func save_age()->void:
	var config = ConfigFile.new()
	config.load(SAVE_PATH)
	
	config.set_value("SafetyChecks", "age", age)
	config.save(SAVE_PATH) 
