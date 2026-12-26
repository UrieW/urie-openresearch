extends Control

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var scroll_container: ScrollContainer = $scrolls

@onready var y_btn: Button = $agreequestion/cfmmargs/pwin/pwinmargs/vbox/btnmargs/votes/Panel/Yes
@onready var n_btn: Button = $agreequestion/cfmmargs/pwin/pwinmargs/vbox/btnmargs/votes/Panel2/No
@onready var confirmpreload: PackedScene = preload("res://scenes/app/agree question/agree_question.tscn")
@onready var confirm: Control = confirmpreload.instantiate()
const SAVE_PATH := "user://options.cfg"

var current_page: int = 0
const TOTAL_PAGES: int = 4
const PAGE_WIDTH: int = 640 # 600px panel width + 40px HBox separation
var _previous_focus: Control = null

func _ready() -> void:
	_previous_focus = get_viewport().gui_get_focus_owner()
	# Jump to a specific pixel position
	scroll_container.scroll_horizontal = 0
	y_btn.pressed.connect(on_yes_pressed)
	y_btn.focus_entered.connect($navsnd.play)
	y_btn.pressed.connect($cfmsnd.play)
	
	n_btn.pressed.connect(on_no_pressed)
	n_btn.focus_entered.connect($navsnd.play)
	n_btn.pressed.connect($cfmsnd.play)
	grab_focus()

func smooth_scroll_to(target_x: int, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(scroll_container, "scroll_horizontal", target_x, duration)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		$cfmsnd.play()
		current_page += 1
		if current_page < TOTAL_PAGES:
			smooth_scroll_to(current_page * PAGE_WIDTH)
		elif Globals.first_time:
			add_child(confirm)
			y_btn.grab_focus()
		else:
			smooth_fade_to_and_kill(0)
			_previous_focus.grab_focus()
		get_viewport().set_input_as_handled()

func smooth_fade_to_and_kill(op: int, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", op, duration)
	tween.finished.connect(queue_free)

func on_yes_pressed()->void:
	if Globals.age < 18:
		if Globals.first_time:
			smooth_fade_to_and_kill(0)
	elif main.has_signal("title_opened"):
		main.title_opened.emit()
		
func on_no_pressed()->void:
	if Globals.first_time:
		smooth_fade_to_and_kill(0)
		
func age_first_time()->void:
	Globals.first_time = false
	var config = ConfigFile.new()
	config.load(SAVE_PATH)
	
	config.set_value("SafetyChecks", "first_time", false)
	config.set_value("SafetyChecks", "tried_again", Globals.tried_again + 1 )
	config.save(SAVE_PATH) 
	
func age_tries()->void:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		Globals.tried_again = config.get_value("SafetyChecks", "tried_again", 0)
		if Globals.tried_again < 10:
			config.set_value("SafetyChecks", "tried_again", Globals.tried_again + 1 )
			config.save(SAVE_PATH) 
		else:
			if main.has_signal("psa_opened"):
				main.psa_opened.emit()
	
	
