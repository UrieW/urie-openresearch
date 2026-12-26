extends Control

@onready var def_menu: Control = $appmenu1
var def_scrolls = preload("res://scenes/app/tutorials/1/app menu/app_menu1.tscn")
var alt_scrolls1 = preload("res://scenes/app/tutorials/1/events/event1-1.tscn")
var alt_scrolls2 = preload("res://scenes/app/tutorials/1/events/event1-2.tscn")

var current_page: int = 0
const TOTAL_PAGES: int = 12
const PAGE_WIDTH: int = 640 # 600px panel width + 40px HBox separation
var _previous_focus: Control = null

func _ready() -> void:
	_previous_focus = get_viewport().gui_get_focus_owner()
	# Jump to a specific pixel position
	set_default_focus()

func smooth_scroll_to(target_x: int, duration: float = 0.3) -> void:
	if not def_menu.scene_file_path == def_scrolls.resource_path:
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(def_menu.get_node("scrolls"), "scroll_horizontal", target_x, duration)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if def_menu.scene_file_path == alt_scrolls2.resource_path:
			def_menu.get_node("cfmsnd").play()
			current_page += 1
			if current_page < TOTAL_PAGES:
				smooth_scroll_to(current_page * PAGE_WIDTH)
			else:
				switch_to_scrolls(def_scrolls)
			get_viewport().set_input_as_handled()
		elif def_menu.scene_file_path == alt_scrolls1.resource_path:
			def_menu.get_node("cfmsnd").play()
			switch_to_scrolls(def_scrolls)
			get_viewport().set_input_as_handled()

func smooth_fade_to_and_kill(target:Control, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "modulate:a", 0, duration)
	tween.finished.connect(target.queue_free)

func switch_to_scrolls(target:PackedScene):
	smooth_fade_to_and_kill(def_menu)
	current_page = 0
	def_menu = target.instantiate()
	fade_and_add_child(def_menu)
	set_default_focus()
	
func get_to_alt1()-> void:
	switch_to_scrolls(alt_scrolls1)

func get_to_alt2()-> void:
	switch_to_scrolls(alt_scrolls2)
	
func set_default_focus()-> void:
	if def_menu.scene_file_path == def_scrolls.resource_path:
		var btn1 = def_menu.get_node("vbox/margs1/Panel/cinfo") as Button
		var btn2 = def_menu.get_node("vbox/margs2/Panel/sceneinfo") as Button
		var btn3 = def_menu.get_node("vbox/margs3/Panel/close") as Button
		
		btn1.pressed.connect(get_to_alt1)
		btn2.pressed.connect(get_to_alt2)
		btn3.pressed.connect(close_doc)
		
		btn1.pressed.connect(def_menu.get_node("cfmsnd").play)
		btn2.pressed.connect(def_menu.get_node("cfmsnd").play)
		btn3.pressed.connect(def_menu.get_node("cfmsnd").play)
		
		btn1.focus_entered.connect(def_menu.get_node("navsnd").play)
		btn2.focus_entered.connect(def_menu.get_node("navsnd").play)
		btn3.focus_entered.connect(def_menu.get_node("navsnd").play)
		
		btn1.grab_focus()
		
func close_doc()->void:
	if is_instance_valid(_previous_focus):
		_previous_focus.grab_focus()
	smooth_fade_to_and_kill(self)
	
func fade_and_add_child(child_node: CanvasItem, duration: float = 0.3)->void:
	if not is_instance_valid(child_node):
		return
		
	child_node.modulate.a = 0.0
	add_child(child_node)
	
	# 2. Bind a new tween to the parent's lifecycle
	var tween = create_tween()
	
	# 3. Target the specific child's alpha property
	tween.tween_property(child_node, "modulate:a", 1.0, duration)
