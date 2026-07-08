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

func _unhandled_input(event: InputEvent) -> void:
	# Lives at PROCESS_MODE_ALWAYS so this keeps working even while the tree
	# is paused — it's the only reliable place to un-pause from a key press,
	# since everything else stops processing once get_tree().paused is true.
	if not event.is_action_pressed("ui_cancel"):
		return
	if GameManager.state == GameManager.State.PAUSED:
		GameManager.resume_game()
	elif GameManager.state == GameManager.State.IN_MISSION:
		GameManager.pause_game()
