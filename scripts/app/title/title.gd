extends Control
signal menu_opened

@onready var tbox: VBoxContainer = $tbox
@onready var start_prompt: Label = $startp
@onready var menu_scene: Control = $mainmenu
@onready var ct_lab_box: Node = $mainmenu/ctlsgnbox
@onready var mm_scrolls: ScrollContainer = $mainmenu/mscroll
@onready var v_btnbox: VBoxContainer = %btnvbox
@onready var title_stream = preload("res://assets/snd/bgm/Electric Exodus v1_0 (Low Bandwidth).ogg")

var btn_pressed = false
var is_menu_open: bool = false
var menu_child_count: int = 0
var last_focused_index: int = 0
var is_prompt_triggered: bool = false
var prompt_tween: Tween
var prompt_timer: SceneTreeTimer

func _ready() -> void:
	menu_scene.hide()
	ct_lab_box.u_arrow.hide()
	ct_lab_box.d_arrow.hide()
	
	tbox.position.x = 660
	get_tree().create_timer(1.0).timeout.connect(smooth_fly_to)
	
	prompt_timer = get_tree().create_timer(3.0)
	prompt_timer.timeout.connect(func():
		if not is_prompt_triggered:
			blink_prompt(start_prompt)
	)
	
	menu_child_count = v_btnbox.get_child_count()
	
	for i in menu_child_count:
		var btn: Button = v_btnbox.get_child(i).get_child(0)
		btn.focus_entered.connect(_on_button_focused.bind(i))
	
	Musicmanager.play_bgm(title_stream)

func _on_button_focused(index: int) -> void:
	smooth_scroll_to(index * 42)
	
	# Up arrow logic
	if index == 0:
		ct_lab_box.u_arrow_disabled.emit()
	else:
		ct_lab_box.u_arrow_enabled.emit()
		if index < last_focused_index:
			ct_lab_box.light_up(ct_lab_box.u_arrow)
		
	# Down arrow logic
	if index == menu_child_count - 1:
		ct_lab_box.d_arrow_disabled.emit()
	else:
		ct_lab_box.d_arrow_enabled.emit()
		if index > last_focused_index:
			ct_lab_box.light_up(ct_lab_box.d_arrow)
			
	last_focused_index = index

func _input(event: InputEvent) -> void:
	if not is_menu_open:
		if (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton) and event.pressed and not event.is_echo():
			is_prompt_triggered = true
			is_menu_open = true
			hide_prompt()
			get_viewport().set_input_as_handled()
			
	elif event.is_action_pressed("ui_accept") and not btn_pressed:
		for i in v_btnbox.get_children():
			if i.get_child(0) is Button and i.get_child(0).has_focus():
				btn_pressed = true
				i.get_child(0).pressed.emit()
				$mainmenu/mscroll/mainmainmenu/cfmsnd.play()
				get_viewport().set_input_as_handled()

func open_menu() -> void:
	start_prompt.hide()
	menu_scene.show()
	ct_lab_box.u_arrow.show()
	ct_lab_box.d_arrow.show()
	# Give the first button focus so navigation and arrow states initialize immediately
	if menu_child_count > 0:
		v_btnbox.get_child(0).get_child(0).grab_focus()
		
	menu_opened.emit()
	
func blink_prompt(target: CanvasItem, flashes: int = 20, interval: float = 1.2) -> void:
	if not target.visible:
		target.show()
	prompt_tween = create_tween()
	for i in flashes:
		prompt_tween.tween_property(target, "modulate:a", 0.25, interval)
		prompt_tween.tween_property(target, "modulate:a", 1.0, interval)
	prompt_tween.finished.connect(func(): target.modulate.a = 1.0)

func blink_fast(target: CanvasItem, flashes: int = 15, interval: float = 0.3) -> void:
	var tween := create_tween()
	for i in flashes:
		tween.tween_property(target, "modulate:a", 0.25, interval)
		tween.tween_property(target, "modulate:a", 1.0, interval)
	tween.finished.connect(func(): target.modulate.a = 1.0)
	
func smooth_scroll_to(target_y: int, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(mm_scrolls, "scroll_vertical", target_y, duration)

func smooth_fly_to(target_x: int = 154, duration: float = 0.5) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(tbox, "position:x", target_x, duration)
	
func hide_prompt()->void:
	if prompt_tween and prompt_tween.is_valid():
		prompt_tween.kill()
	start_prompt.show()
	start_prompt.modulate.a = 1.0
	blink_fast(start_prompt)
	$mainmenu/mscroll/mainmainmenu/cfmsnd.play()
	get_tree().create_timer(0.6).timeout.connect(open_menu)
