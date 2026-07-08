extends Control

@onready var play_button: Button = $VBox/PlayButton
@onready var quit_button: Button = $VBox/QuitButton

func _ready() -> void:
	play_button.pressed.connect(func(): GameManager.goto_hangar())
	quit_button.pressed.connect(func(): get_tree().quit())
