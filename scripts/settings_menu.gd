class_name CaveSettingsMenu
extends Control

signal back_requested

@onready var preferences: CavePreferences = get_node("/root/Preferences")
@onready var master: HSlider = %Master
@onready var effects: HSlider = %Effects
@onready var ambient: HSlider = %Ambient
@onready var vibration: Button = %Vibration
@onready var camera_shake: Button = %CameraShake
@onready var status: Label = %Status


func _ready() -> void:
	_sync_controls()
	master.value_changed.connect(_on_master_changed)
	effects.value_changed.connect(_on_effects_changed)
	ambient.value_changed.connect(_on_ambient_changed)
	vibration.toggled.connect(_on_vibration_changed)
	camera_shake.toggled.connect(_on_camera_shake_changed)
	%Reset.pressed.connect(_on_reset_pressed)
	%Back.pressed.connect(_on_back_pressed)
	master.grab_focus()


func _sync_controls() -> void:
	master.set_value_no_signal(preferences.master_volume * 100.0)
	effects.set_value_no_signal(preferences.effects_volume * 100.0)
	ambient.set_value_no_signal(preferences.ambient_volume * 100.0)
	vibration.set_pressed_no_signal(preferences.vibration_enabled)
	camera_shake.set_pressed_no_signal(preferences.camera_shake_enabled)
	%MasterValue.text = "%d%%" % roundi(master.value)
	%EffectsValue.text = "%d%%" % roundi(effects.value)
	%AmbientValue.text = "%d%%" % roundi(ambient.value)


func _on_master_changed(value: float) -> void:
	preferences.master_volume = value / 100.0
	_save()


func _on_effects_changed(value: float) -> void:
	preferences.effects_volume = value / 100.0
	_save()


func _on_ambient_changed(value: float) -> void:
	preferences.ambient_volume = value / 100.0
	_save()


func _on_vibration_changed(enabled: bool) -> void:
	preferences.vibration_enabled = enabled
	_save()


func _on_camera_shake_changed(enabled: bool) -> void:
	preferences.camera_shake_enabled = enabled
	_save()


func _save() -> void:
	_sync_controls()
	_show_save_result(preferences.apply_and_save())


func _on_reset_pressed() -> void:
	_show_save_result(preferences.reset_settings())
	_sync_controls()


func _show_save_result(saved: bool) -> void:
	status.text = "Settings saved" if saved else "Settings could not be saved"


func _on_back_pressed() -> void:
	back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
