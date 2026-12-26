extends Control

@onready var cd_name_label: Label = $title/reportname

@onready var f_ctrls: HBoxContainer = $fcpanel/filctrls
@onready var dbtn:Button = $fcpanel/filctrls/dbtn
@onready var tbtn:Button = $fcpanel/filctrls/tbtn
@onready var close_btn:Button = $fcpanel/filctrls/closebtn
@onready var vbtn:Button = $fcpanel/filctrls/vbtn

@onready var report_stream = load(Globals.current_report.file)
@onready var play_pause_btn: Button = $explorer/playpause
@onready var time_slider: HSlider = $streambarbox/tracktimeslider/tracker
@onready var current_time_lbl: Label = $iteminfo/starttime
@onready var total_time_lbl: Label = $iteminfo/maxlength

var play_icon = preload("res://assets/gfx/gui/icons/Play Button.png")
var pause_icon = preload("res://assets/gfx/gui/icons/Pause Button.png")
var keyboard_seek_step: float = 2.0 # Adjust this to change seek speed (in seconds)

var btn_pressed:bool = false

var is_user_dragging: bool = false
signal file_closed

func _ready() -> void:
	var buttons: Array[Button] = []
	for i in f_ctrls.get_children():
		if i.get_child(0) is Button:
			buttons.append(i.get_child(0))
			
	for i in buttons:
		i.pressed.connect($cfmsnd.play)
		i.focus_entered.connect($navsnd.play)
		
	# Configure slider step for native arrow-key seeking
	time_slider.step = 0.01
	time_slider.value_changed.connect(_on_slider_value_changed)
	
	setup_labels()
	dbtn.pressed.connect(show_disclaimer)
	tbtn.pressed.connect(show_tutorial)
	close_btn.pressed.connect(close_doc)
	vbtn.pressed.connect(show_voting_page)
	
	# 1. Wire UI events up cleanly
	play_pause_btn.pressed.connect(_on_play_pause_pressed)
	time_slider.drag_started.connect(_on_slider_drag_started)
	time_slider.drag_ended.connect(_on_slider_drag_ended)
	
	# 2. Pre-calculate total track duration if media exists
	if Musicmanager.stream:
		var duration = Musicmanager.stream.get_length()
		time_slider.max_value = duration
		total_time_lbl.text = _format_time(duration)
	else:
		total_time_lbl.text = "00:00:000"
		
	Musicmanager.fade_to_bgm(report_stream)
	
	time_slider.grab_focus.call_deferred()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not btn_pressed:
		btn_pressed = true
		close_doc()
		get_viewport().set_input_as_handled()
	elif time_slider.has_focus():
		if event.is_action_pressed("ui_right"):
			_seek_relative(keyboard_seek_step)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_left"):
			_seek_relative(-keyboard_seek_step)
			get_viewport().set_input_as_handled()
			
func _seek_relative(offset: float) -> void:
	var target = clamp(Musicmanager.get_playback_position() + offset, 0.0, time_slider.max_value)
	Musicmanager.seek(target)
	time_slider.set_value_no_signal(target)
	current_time_lbl.text = _format_time(target)

func setup_labels() -> void:
	cd_name_label.text  = Globals.current_report.title
	
func _process(_delta: float) -> void:
	# FIX: Update slider value and time label when playing and NOT dragging
	if Musicmanager.playing and not is_user_dragging:
		var current_time = Musicmanager.get_playback_position()
		time_slider.set_value_no_signal(current_time)
		current_time_lbl.text = _format_time(current_time)
	
	# FIX: If the user IS dragging, update text label to show real-time target timestamp 
	elif is_user_dragging:
		current_time_lbl.text = _format_time(time_slider.value)

func _on_play_pause_pressed() -> void:
	if not Musicmanager.playing and not Musicmanager.stream_paused:
		# Direct play from the start if it has stopped entirely
		Musicmanager.play()
		play_pause_btn.icon = pause_icon
	elif Musicmanager.stream_paused:
		# Unpause right where it was held
		Musicmanager.stream_paused = false
		play_pause_btn.icon = pause_icon
	else:
		# Pause the track in its tracks
		Musicmanager.stream_paused = true
		play_pause_btn.icon = play_icon

# Stop updating slider via _process while the mouse drags it
func _on_slider_drag_started() -> void:
	is_user_dragging = true

# Snap audio timeline to exactly where the user drops the handle
func _on_slider_drag_ended(value_changed: bool) -> void:
	is_user_dragging = false
	if value_changed:
		Musicmanager.seek(time_slider.value)
		current_time_lbl.text = _format_time(time_slider.value)

func _on_slider_value_changed(new_value: float) -> void:
	# Only seek immediately if changed via keyboard/controller (not while mouse-dragging)
	if not is_user_dragging and time_slider.has_focus():
		Musicmanager.seek(new_value)
		current_time_lbl.text = _format_time(new_value)

# Utility helper to turn raw floats like 124.5 into formatted "02:04"
func _format_time(time_in_seconds: float) -> String:
	var hours:int = int(time_in_seconds / 3600)
	var minutes: int = int(time_in_seconds / 60)
	var seconds: int = int(time_in_seconds) % 60
	return "%02d:%02d:%02d" % [hours, minutes, seconds]
	
func close_doc():
	#stops playing file
	if Musicmanager.playing:
		Musicmanager.stop()
	
	#returns to the folder it was in...
	Globals.current_dir = Globals.current_report.resource_path.get_base_dir() 
	Globals.current_report = null

	file_closed.emit()

func show_disclaimer():	
	var DISCLAIMERPRELOAD: PackedScene = preload("res://scenes/app/disclaimer/disclaimer.tscn")
	var disclaimer: Control = DISCLAIMERPRELOAD.instantiate()	
	add_child(disclaimer)
	
func show_tutorial():
	var TUTORIALPRELOAD: PackedScene = preload("res://scenes/app/tutorials/2/scene/tutorial2.tscn")
	var tutorial: Control = TUTORIALPRELOAD.instantiate()
	add_child(tutorial)
	
func show_voting_page():
	var VOTINGPANELPRELOAD: PackedScene = preload("res://scenes/app/vpanel/vpanel.tscn")
	var voting_panel: Control = VOTINGPANELPRELOAD.instantiate()
	add_child(voting_panel)
