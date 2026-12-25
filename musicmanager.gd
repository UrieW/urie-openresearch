extends AudioStreamPlayer


var current_tween: Tween

func play_bgm(new_stream: AudioStream, volume: float = 0.0) -> void:
	# Prevent restarting if the same track is already playing
	if stream == new_stream and playing:
		return
	
	stream = new_stream
	self.volume_db = volume
	play()

func stop_bgm() -> void:
	stop()

func fade_to_bgm(new_stream: AudioStream, fade_time: float = 1.0, target_db: float = 0.0) -> void:
	if stream == new_stream and playing:
		return

	if current_tween:
		current_tween.kill()

	current_tween = create_tween()
	
	# Fade out current music if playing
	if playing:
		current_tween.tween_property(self, "volume_db", -80.0, fade_time)
	
	# Swap track and fade in
	current_tween.tween_callback(func():
		stream = new_stream
		volume_db = -80.0
		play()
	)
	current_tween.tween_property(self, "volume_db", target_db, fade_time)
