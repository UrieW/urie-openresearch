extends Control

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var vol_slider1: HSlider = $opvbox/hbox/bgmvtracker/bgmv
@onready var vol_slide_int1: Label = $opvbox/hbox/bgmvtracker/intlabel
@onready var vol_slider2: HSlider = $opvbox/hbox2/sfxvtracker/sfxv
@onready var vol_slide_int2: Label = $opvbox/hbox2/sfxvtracker/intlabel

@onready var back_btn: Button = $opvbox/Panel/back
@onready var disc_btn: Button = $opvbox/Panel2/dbtn

var bgm_volume: int = 10
var sfx_volume: int = 8

const SAVE_PATH := "user://options.cfg"

func _ready() -> void:
	# Load the saved 0-10 value (defaults to 10 if no save file exists yet)
	var saved_value1 = _load_bgm_volume()
	bgm_volume = saved_value1
	
	# Load the saved 0-10 value (defaults to 10 if no save file exists yet)
	var saved_value2 = _load_sfx_volume()
	sfx_volume = saved_value2
	
	# Apply the loaded volume immediately
	_apply_bgm_volume(saved_value1)
	_apply_sfx_volume(saved_value2)
	
	vol_slider1.value_changed.connect(_on_bgm_value_changed)
	vol_slider2.value_changed.connect(_on_sfx_value_changed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		if vol_slider1.has_focus():
			_seek_bgm_relative(-1)	
		elif vol_slider2.has_focus():
			_seek_sfx_relative(-1)	
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		if vol_slider1.has_focus():
			_seek_bgm_relative(1)	
		elif vol_slider2.has_focus():
			_seek_sfx_relative(1)	
		get_viewport().set_input_as_handled()

func _seek_bgm_relative(offset: int) -> void:
	var target = clamp(bgm_volume + offset, 0, 10)
	vol_slider1.set_value_no_signal(target)
	
func _seek_sfx_relative(offset: int) -> void:
	var target = clamp(sfx_volume + offset, 0, 10)
	vol_slider2.set_value_no_signal(target)
	
func _on_back_pressed() -> void:
	if main.has_signal("exit_opened"):
		main.exit_opened.emit()

func _on_dbtn_pressed() -> void:
	show_disclaimer()
	
func show_disclaimer()->void:
	var DISCLAIMERPRELOAD: PackedScene = preload("res://scenes/app/disclaimer/disclaimer.tscn")
	var disclaimer:Control = DISCLAIMERPRELOAD.instantiate()
	add_child(disclaimer)

func _on_bgm_value_changed(new_value: int) -> void:
	_apply_bgm_volume(new_value)
	_save_bgm_volume(new_value)
	
func _on_sfx_value_changed(new_value: int) -> void:
	_apply_sfx_volume(new_value)
	_save_sfx_volume(new_value)

func _apply_bgm_volume(val: int) -> void:
	if vol_slide_int1:
		vol_slide_int1.text = str(val)
		
func _apply_sfx_volume(val: int) -> void:
	if vol_slide_int2:
		vol_slide_int2.text = str(val)

func _save_bgm_volume(val: int) -> void:
	var config = ConfigFile.new()
	# Load existing file first so we don't overwrite other audio buses (e.g., Music vs SFX)
	config.load(SAVE_PATH)
	
	config.set_value("Audio", "bgm_volume", val)
	config.save(SAVE_PATH)
	
func _save_sfx_volume(val: int) -> void:
	var config = ConfigFile.new()
	# Load existing file first so we don't overwrite other audio buses (e.g., Music vs SFX)
	config.load(SAVE_PATH)
	
	config.set_value("Audio", "sfx_volume", val)
	config.save(SAVE_PATH)
	
func _load_bgm_volume() -> int:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		return config.get_value("Audio", "bgm_volume", 10)
	return 10
	
func _load_sfx_volume() -> int:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		return config.get_value("Audio", "sfx_volume", 8)
	return 8
