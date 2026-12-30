extends Control

signal dialogue_finished

@export var typing_speed := 0.03
@export var blip_frequency: int = 2
@export var max_visible_lines: int = 3

@onready var speaker_label: Label = $namepanel/name
@onready var body_label: RichTextLabel = $Panel/body
@onready var next_arrow: Control = $Panel/nextarrow
@onready var portrait: TextureRect = $oava/ownerpic
@onready var timer: Timer = $lettertimer
@onready var blip_player: AudioStreamPlayer2D = $talk
@onready var cfm_snd: AudioStreamPlayer2D = $cfmsnd

var _lines: Array[Dictionary] = []
var _index := 0
var _is_typing := false
var _waiting_for_page := false
var _current_page := 0
var _blink_tween: Tween
var char_count: int = 0

func _ready() -> void:
	body_label.scroll_following = false
	next_arrow.hide()
	timer.wait_time = typing_speed
	timer.timeout.connect(_on_letter_timer_timeout)
	hide()

func _on_letter_timer_timeout() -> void:
	if body_label.visible_characters >= body_label.get_total_character_count():
		_finish_typing()
		return

	body_label.visible_characters += 1
	
	var max_allowed_lines := (_current_page + 1) * max_visible_lines
	if body_label.get_visible_line_count() > max_allowed_lines:
		body_label.visible_characters -= 1
		timer.stop()
		_is_typing = false
		_waiting_for_page = true
		_start_arrow_blink()
		return

	char_count += 1
	var parsed_text: String = body_label.get_parsed_text()
	var current_char: String = parsed_text[body_label.visible_characters - 1]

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
			_finish_current_page()
		elif _waiting_for_page:
			cfm_snd.play()
			_advance_page()
		else:
			cfm_snd.play()
			_index += 1
			if _index < _lines.size():
				_show_line()
			else:
				_stop_arrow_blink()
				hide()
				dialogue_finished.emit()

func _show_line() -> void:
	_stop_arrow_blink()
	var line := _lines[_index]
	speaker_label.text = line.get("speaker", "")
	portrait.texture = line.get("portrait", null)
	portrait.visible = portrait.texture != null

	body_label.text = line.get("text", "")
	body_label.visible_characters = 0
	body_label.get_v_scroll_bar().value = 0
	_current_page = 0
	char_count = 0
	_waiting_for_page = false
	_is_typing = true
	timer.wait_time = typing_speed
	timer.start()

func _advance_page() -> void:
	_stop_arrow_blink()
	_current_page += 1
	_waiting_for_page = false
	_is_typing = true
	
	var line_height := body_label.size.y / float(max_visible_lines)
	body_label.get_v_scroll_bar().value = _current_page * (line_height * max_visible_lines)
	
	timer.start()

func _finish_current_page() -> void:
	timer.stop()
	blip_player.stop()
	var max_allowed_lines := (_current_page + 1) * max_visible_lines
	var total := body_label.get_total_character_count()
	
	while body_label.visible_characters < total:
		body_label.visible_characters += 1
		if body_label.get_visible_line_count() > max_allowed_lines:
			body_label.visible_characters -= 1
			_is_typing = false
			_waiting_for_page = true
			_start_arrow_blink()
			return
			
	_finish_typing()

func _finish_typing() -> void:
	timer.stop()
	blip_player.stop()
	body_label.visible_characters = -1
	_is_typing = false
	_waiting_for_page = false
	_start_arrow_blink()

func _start_arrow_blink() -> void:
	next_arrow.show()
	next_arrow.modulate.a = 1.0
	if _blink_tween and _blink_tween.is_valid():
		_blink_tween.kill()
	_blink_tween = create_tween().set_loops()
	_blink_tween.tween_property(next_arrow, "modulate:a", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	_blink_tween.tween_property(next_arrow, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)

func _stop_arrow_blink() -> void:
	if _blink_tween and _blink_tween.is_valid():
		_blink_tween.kill()
	next_arrow.hide()

#example: attach to whatever speaks
#@onready var dialog_box := $DialogBox

#func talk() -> void:
#	var lines: Array[Dictionary] = [
#		{"speaker": "Guard", "text": "Halt. State your business."},
#		{"speaker": "Guard", "text": "Actually, you look harmless. Head on through."}
#	]
#	dialogue_box.start_dialogue(lines)
