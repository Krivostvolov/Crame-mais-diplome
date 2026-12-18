extends AudioStreamPlayer

const DEFAULT_CLICK : AudioStream = preload("res://audio/sound_fx/ui_click.mp3")

func play_effect(effect: AudioStream = null)->void:
	stream = effect if effect != null else DEFAULT_CLICK
	play()
	
func _ready()->void:
	bus=&"SFX"
