extends Control

# First level of the game, the same as Level.levels[0].
const FIRST_LEVEL := "res://Scenes/basicEventFlow.tscn"

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var settings_button: Button = $VBoxContainer/SettingsButton
@onready var quit_button: Button = $VBoxContainer/QuitButton


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	# There is no settings screen yet, keep the button visible but disabled.
	settings_button.disabled = true
	settings_button.tooltip_text = "Coming soon"
	# A browser tab can't be closed by the game, so hide Quit on the web build.
	quit_button.visible = not OS.has_feature("web")
	start_button.grab_focus()


func _on_start_pressed() -> void:
	AudioManager.play_click_end()
	Level.levelind = 0
	Level.initialise()
	ConveyerController.initialise()
	get_tree().change_scene_to_file(FIRST_LEVEL)


func _on_quit_pressed() -> void:
	get_tree().quit()
