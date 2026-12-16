extends Node

signal u_arrow_disabled
signal u_arrow_enabled
signal d_arrow_disabled
signal d_arrow_enabled

@onready var u_arrow: Label = $uparrow
@onready var d_arrow: Label = $dwnarrow

@onready var navsnd: AudioStreamPlayer2D = $navsnd


func _ready() -> void:
	u_arrow_disabled.connect(gray_out.bind(u_arrow))
	d_arrow_disabled.connect(gray_out.bind(d_arrow))
	
	u_arrow_enabled.connect(normalize.bind(u_arrow))
	d_arrow_enabled.connect(normalize.bind(d_arrow))
	
func light_up(target:Label)->void:
	target.modulate = Color.YELLOW
	navsnd.play(0.0)
	get_tree().create_timer(0.05).timeout.connect(normalize.bind(target))
	
func gray_out(target:Label)->void:
	fade_to(target, Color(0.66, 0.66, 0.66, 0.3), 0.3)
	
func normalize(target:Label)->void:
	fade_to(target, Color.WHITE)
	
func fade_to(target: Label, target_color: Color, duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "modulate", target_color, duration)
