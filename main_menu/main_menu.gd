extends Control

@export var next_scene: PackedScene
@export var settings_sound: AudioStream

@onready var start_button: Button = $Margin/Layout/Center/Menu/Startbutton
@onready var settings_button: Button = $Margin/Layout/Center/Menu/SettingsButton
@onready var exit_button: Button = $Margin/Layout/Center/Menu/ExitButton

@onready var settings_dialog: AcceptDialog = $Margin/SettingsDialog
@onready var music_volume: HSlider = $Margin/SettingsDialog/SettingsContent/MusicVolume
@onready var sfx_volume: HSlider = $Margin/SettingsDialog/SettingsContent/SFXVolume
@onready var music_on_off: CheckBox = $Margin/SettingsDialog/SettingsContent/MusicOnOff
@onready var sfx_on_off: CheckBox = $Margin/SettingsDialog/SettingsContent/SFXOnOff

func _ready()->void:
	start_button .pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	_setup_audio_controls(&"Music", music_on_off, music_volume)
	_setup_audio_controls(&"SFX", sfx_on_off, sfx_volume)
	
	settings_dialog.confirmed.connect(SoundFX.play_effect.bind(settings_sound))
	settings_dialog.canceled.connect(SoundFX.play_effect.bind(settings_sound))
	
func _on_start_pressed()->void:
	if next_scene == null:
		push_warning("Asign Next Scene in the MainMenu Inspector")
		return
	
	var error := get_tree().change_scene_to_packed(next_scene)
	if error != OK:
		push_error("Unable to open the next scene : %s" %error)
	
	start_button.disabled = true;
	settings_button.disabled = true;
	exit_button.disabled = true;
	SoundFX.play_effect(settings_sound)
	
func _on_settings_pressed()->void:
	SoundFX.play_effect(settings_sound)
	settings_dialog.popup_centered(Vector2i(420,240))

	
func _setup_audio_controls(bus_name: StringName, checkbox: CheckBox, slider: HSlider)->void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index <0:
		push_error("Audio bus missing: %s"%bus_name)
		return
	checkbox.set_pressed_no_signal(not AudioServer.is_bus_mute(bus_index))
	slider.set_value_no_signal(AudioServer.get_bus_volume_linear(bus_index)*100.0)
	
	checkbox.toggled.connect(_on_audio_toggled.bind(bus_index))
	
	slider.value_changed.connect(_on_audio_volume_changed.bind(bus_index))
	
func _on_audio_toggled(enabled: bool, bus_index: int)->void:
	AudioServer.set_bus_mute(bus_index, not enabled)

func _on_audio_volume_changed(value: float, bus_index: int)->void:
	AudioServer.set_bus_volume_linear(bus_index, value/100.0)
	
func _on_exit_pressed() -> void:
	start_button.disabled = true
	settings_button.disabled = true
	exit_button.disabled = true

	MusicPlayer.stop()

	SoundFX.play_effect(settings_sound)
	await SoundFX.finished
	get_tree().quit()
