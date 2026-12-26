extends Node2D

#file open signals
signal text_opened
signal audio_opened
#credits open signal
signal credits_opened
#app open signal
signal app_opened
#app close signal
signal app_closed
#options opened signal
signal options_opened
#title open signal
signal title_opened
#exit open signal
signal exit_opened
#verify question opening signals
signal disc_opened
signal age_guard_opened
signal agree_quest_opened
signal psa_opened

const SAVE_PATH := "user://options.cfg"

#scrolling bkg, yay, fixed, XD!
@onready var s_bkg = $sbkg

# Reference to the container node where the scene will be injected
@onready var container = $subscnbox

# Preload the sub-scenes you want to swap between
var age_guard = preload("res://scenes/app/age guard/age_guard.tscn")
var agree_quest = preload("res://scenes/app/agree question/agree_question.tscn")
var disc = preload("res://scenes/app/disclaimer/disclaimer.tscn")
var title = preload("res://scenes/app/title/title.tscn")
var exitscene = preload("res://scenes/app/exit/exit.tscn")
var scene_a = preload("res://scenes/app/explorers/file_explorer.tscn")
var scene_b = preload("res://scenes/app/explorers/audio_explorer.tscn")
var scene_c = preload("res://scenes/app/explorers/text_explorer.tscn")
var credits = preload("res://scenes/app/credits/credits.tscn")
var options = preload("res://scenes/app/options/options.tscn")
var psa = preload("res://scenes/app/psa/psa.tscn")

# This variable tracks the currently active sub-scene instance
var current_sub_scene = null

func _ready() -> void:
	# Load the default scene when starting
	if Globals.first_time:
		switch_sub_scene(age_guard)
	elif Globals.age < 18:
			return
	else:
		reset_first_time()
		switch_sub_scene(title)
			
	app_closed.connect(on_app_closed)
	text_opened.connect(on_text_opened)
	audio_opened.connect(on_audio_opened)
	credits_opened.connect(on_credits_opened)
	options_opened.connect(on_options_opened)
	app_opened.connect(on_app_opened)
	title_opened.connect(on_title_opened)
	exit_opened.connect(on_exit_opened)
	disc_opened.connect(on_disc_opened)
	age_guard_opened.connect(on_age_guard_opened)
	agree_quest_opened.connect(on_agree_quest_opened)
	psa_opened.connect(on_psa_opened)

func switch_sub_scene(new_scene: PackedScene, delay: float = 0.5) -> void:
	# 1. Safely remove the existing sub-scene if there is one
	if is_instance_valid(current_sub_scene):
		if current_sub_scene.scene_file_path == scene_b.resource_path:
			audio_opened.emit()
		elif current_sub_scene.scene_file_path == scene_c.resource_path:
			text_opened.emit()
			
		fade_and_remove_child(current_sub_scene)
	
	# Wait for the fade-out (0.5s) PLUS your custom delay before continuing
	await get_tree().create_timer(0.5 + delay).timeout
	
	# 2. Create an instance of the new scene
	current_sub_scene = new_scene.instantiate()
	if current_sub_scene.has_signal("file_closed"):
		current_sub_scene.file_closed.connect(on_file_closed)
	
	# 3. Add it as a child of your container node
	fade_and_add_child(current_sub_scene)

## Smoothly fades out a specified child node and destroys it
func fade_and_remove_child(child_node: CanvasItem, duration: float = 0.3) -> void:
	# 1. Validation check to prevent crashes if the child was already freed elsewhere
	if not is_instance_valid(child_node):
		return
		
	# 2. Bind a new tween to the parent's lifecycle
	var tween = create_tween()
	
	# 3. Target the specific child's alpha property
	tween.tween_property(child_node, "modulate:a", 0.0, duration)
	
	# 4. Tell the tween to free the child node the instant the animation ends
	tween.tween_callback(child_node.queue_free)

func fade_and_add_child(child_node: CanvasItem, duration: float = 0.3)->void:
	if not is_instance_valid(child_node):
		return
		
	child_node.modulate.a = 0.0
	container.add_child(child_node)
	
	# 2. Bind a new tween to the parent's lifecycle
	var tween = create_tween()
	
	# 3. Target the specific child's alpha property
	tween.tween_property(child_node, "modulate:a", 1.0, duration)
	
func on_file_closed()->void:
	s_bkg.transition_to_background(s_bkg.bkgt1)
	switch_sub_scene(scene_a)

func on_audio_opened()->void:
	s_bkg.transition_to_background(s_bkg.bkgt2)
	switch_sub_scene(scene_b)

func on_text_opened()->void:
	s_bkg.transition_to_background(s_bkg.bkgt3)
	switch_sub_scene(scene_c)
	
func on_app_closed()->void:
	if is_instance_valid(scene_a):
		switch_sub_scene(title)
	elif is_instance_valid(title):
		if OS.get_name() == "Android" or OS.has_feature("steam") or OS.has_feature("pc"):
			get_tree().quit()
		else:
			return
	
func on_credits_opened()->void:
	switch_sub_scene(credits)

func on_options_opened()->void:
	switch_sub_scene(options)
		
func on_app_opened()->void:
	switch_sub_scene(scene_a)
#	if Globals.version > 0.01:
#		var latestaepreload: PackedScene = preload(latest_ae[0])
#		switch_sub_scene(latestaepreload)
#	else:
#		switch_sub_scene(scene_a)

func on_title_opened()->void:
	switch_sub_scene(title)

func on_exit_opened()->void:
	switch_sub_scene(exitscene)

func on_disc_opened()->void:
	switch_sub_scene(disc)
	
func on_age_guard_opened()->void:
	switch_sub_scene(age_guard)

func on_agree_quest_opened()->void:
	switch_sub_scene(agree_quest)
	
func on_psa_opened()->void:
	switch_sub_scene(psa)

func reset_first_time()->void:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		Globals.first_time = config.get_value("SafetyChecks", "first_time", true)
		var version: float = config.get_value("SafetyChecks", "version", 0.01)
		if not Globals.first_time and version < Globals.version:
			Globals.first_time = true
			config.set_value("SafetyChecks", "first_time", true)
			config.set_value("SafetyChecks", "version", Globals.version)
			config.set_value("SafetyChecks", "tried_again", 0)
			config.save(SAVE_PATH) 
		else:
			return
	
