extends Control

# First level of the game, the same as Level.levels[0].
const FIRST_LEVEL := "res://Scenes/basicEventFlow.tscn"

# Kuack blinks by going through these frames and back.
const KUACK_OPEN := preload("res://Kuack/Frame 10.png")
const KUACK_HALF := preload("res://Kuack/frame 11.png")
const KUACK_CLOSED := preload("res://Kuack/frame 12.png")

@onready var start_button: Button = $Content/Buttons/StartButton
@onready var settings_button: Button = $Content/Buttons/SettingsButton
@onready var quit_button: Button = $Content/Buttons/QuitButton
@onready var kuack: Sprite2D = $Kuack


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	# There is no settings screen yet, keep the button visible but disabled.
	settings_button.disabled = true
	settings_button.tooltip_text = "Coming soon"
	# A browser tab can't be closed by the game, so hide Quit on the web build.
	quit_button.visible = not OS.has_feature("web")
	start_button.grab_focus()
	_blink_kuack()
	# Wait one frame so the containers have placed the buttons.
	await get_tree().process_frame
	_align_kuack()
	_bob_kuack()


# Put Kuack's feet on the same line as the bottom of the last button.
func _align_kuack() -> void:
	var last_button := quit_button if quit_button.visible else settings_button
	var target_y := last_button.get_global_rect().end.y
	# The picture has empty space under the feet, so measure where they end.
	var picture := kuack.texture.get_image()
	var feet_y := picture.get_used_rect().end.y - picture.get_height() / 2.0
	kuack.global_position.y = target_y - feet_y * kuack.global_scale.y


func _on_start_pressed() -> void:
	AudioManager.play_click_end()
	Level.levelind = 0
	Level.initialise()
	ConveyerController.initialise()
	get_tree().change_scene_to_file(FIRST_LEVEL)


func _on_quit_pressed() -> void:
	get_tree().quit()


# Slow up and down float, like Kuack is idling.
func _bob_kuack() -> void:
	var start_y := kuack.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(kuack, "position:y", start_y - 10.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(kuack, "position:y", start_y, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# Blink every few seconds. The tween belongs to this node, so it stops on its
# own when the menu is closed.
func _blink_kuack() -> void:
	kuack.texture = KUACK_OPEN
	var tween := create_tween().set_loops()
	tween.tween_interval(3.5)
	for frame in [KUACK_HALF, KUACK_CLOSED, KUACK_HALF, KUACK_OPEN]:
		tween.tween_callback(kuack.set_texture.bind(frame))
		tween.tween_interval(0.06)
