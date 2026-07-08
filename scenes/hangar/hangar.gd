extends Control
## Aircraft + mission select.

const AIRCRAFT := [
	"res://resources/aircraft_stats/starter_prop.tres",
	"res://resources/aircraft_stats/interceptor.tres",
]
const MISSIONS := [
	"res://resources/missions/mission_01_first_flight.tres",
	"res://resources/missions/mission_02_the_gap.tres",
]

@onready var aircraft_option: OptionButton = $VBox/AircraftOption
@onready var mission_option: OptionButton = $VBox/MissionOption
@onready var launch_button: Button = $VBox/LaunchButton

func _ready() -> void:
	for path in AIRCRAFT:
		var stats := load(path) as AircraftStats
		aircraft_option.add_item(stats.display_name if stats else path)
	for path in MISSIONS:
		var mission := load(path) as MissionResource
		mission_option.add_item(mission.title if mission else path)
	launch_button.pressed.connect(_on_launch_pressed)

func _on_launch_pressed() -> void:
	GameManager.select_aircraft(AIRCRAFT[aircraft_option.selected])
	GameManager.start_mission(MISSIONS[mission_option.selected])
