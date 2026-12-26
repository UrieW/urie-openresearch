extends Control

signal dialogue_finished

@export var typing_speed := 0.03
@export var blip_frequency: int = 2 # Plays a blip every 2nd character

@onready var speaker_label: Label = $namepanel/name
@onready var body_label: RichTextLabel = $Panel/body
@onready var portrait: TextureRect = $oava/ownerpic
@onready var timer: Timer = $lettertimer
@onready var blip_player: AudioStreamPlayer2D = $talk
@onready var cfm_snd: AudioStreamPlayer2D = $cfmsnd

var _lines: Array[Dictionary] = []
var _index := 0
var _is_typing := false
var char_count: int = 0

func _ready() -> void:
	timer.wait_time = typing_speed
	timer.timeout.connect(_on_letter_timer_timeout)
	hide()
	
	var lines: Array[Dictionary] = [
		{"speaker": "Guard", "text": "Halt. State your business."},
		{"speaker": "Guard", "text": "Actually, you look harmless. Head on through."}
	]
	start_dialogue(lines)

func _on_letter_timer_timeout() -> void:
	if body_label.visible_characters >= body_label.get_total_character_count():
		_finish_typing()
		return

	body_label.visible_characters += 1
	char_count += 1

	var parsed_text: String = body_label.get_parsed_text()
	var current_char: String = parsed_text[body_label.visible_characters - 1]

	# Skip spaces and punctuation
	if current_char in [" ", ".", ",", "!", "?", "\n"]:
		return

	if char_count % blip_frequency == 0:
		blip_player.pitch_scale = randf_range(0.9, 1.1)
		blip_player.play()

func start_dialogue(lines: Array[Dictionary]) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_index = 0
	show()
	_show_line()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _is_typing:
			_finish_typing()
		else:
			cfm_snd.play()
			_index += 1
			if _index < _lines.size():
				_show_line()
			else:
				hide()
				dialogue_finished.emit()

func _show_line() -> void:
	var line := _lines[_index]
	speaker_label.text = line.get("speaker", "")
	portrait.texture = line.get("portrait", null)
	portrait.visible = portrait.texture != null

	body_label.text = line.get("text", "")
	body_label.visible_characters = 0
	char_count = 0
	_is_typing = true
	timer.wait_time = typing_speed
	timer.start()

func _finish_typing() -> void:
	timer.stop()
	blip_player.stop()
	body_label.visible_characters = -1
	_is_typing = false

#example: attach to whatever speaks
#@onready var dialog_box := $DialogBox

#func talk() -> void:
#	var lines: Array[Dictionary] = [
#		{"speaker": "Guard", "text": "Halt. State your business."},
#		{"speaker": "Guard", "text": "Actually, you look harmless. Head on through."}
#	]
#	dialogue_box.start_dialogue(lines)
