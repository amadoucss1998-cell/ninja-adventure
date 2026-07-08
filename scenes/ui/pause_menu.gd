extends CanvasLayer

@onready var resume_button: Button = $Panel/VBox/ResumeButton
@onready var quit_button: Button = $Panel/VBox/QuitButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(func(): GameManager.resume_game())
	quit_button.pressed.connect(func(): GameManager.goto_main_menu())
	EventBus.game_paused.connect(func(): visible = true)
	EventBus.game_resumed.connect(func(): visible = false)
