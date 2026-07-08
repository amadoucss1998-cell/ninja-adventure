extends CanvasLayer

@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var continue_button: Button = $Panel/VBox/ContinueButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	continue_button.pressed.connect(func(): GameManager.goto_hangar())

func setup(success: bool) -> void:
	title_label.text = "Mission Complete" if success else "Mission Failed"
