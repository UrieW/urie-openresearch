extends Control

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var scroll_container: ScrollContainer = $scrolls

var current_page: int = 0
const TOTAL_PAGES: int = 4
const PAGE_WIDTH: int = 640 # 600px panel width + 40px HBox separation
var _previous_focus: Control = null

func _ready() -> void:
	_previous_focus = get_viewport().gui_get_focus_owner()
	# Jump to a specific pixel position
	scroll_container.scroll_horizontal = 0
	grab_focus()

func smooth_scroll_to(target_x: int, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(scroll_container, "scroll_horizontal", target_x, duration)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_disclaimer_interact"):
		current_page += 1
		if current_page < TOTAL_PAGES:
			smooth_scroll_to(current_page * PAGE_WIDTH)
		elif Globals.first_time:
			if main.has_signal("title_opened"):
				main.title_opened.emit()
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
