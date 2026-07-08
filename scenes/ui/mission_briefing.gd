extends CanvasLayer

signal continue_pressed

@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var body_label: Label = $Panel/VBox/BodyLabel
@onready var start_button: Button = $Panel/VBox/StartButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	start_button.pressed.connect(_on_start_pressed)

func setup(mission: MissionResource) -> void:
	title_label.text = mission.title
	body_label.text = mission.briefing_text

func _on_start_pressed() -> void:
	get_tree().paused = false
	continue_pressed.emit()
	queue_free()
