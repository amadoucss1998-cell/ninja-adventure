extends Node
## Owns the current high-level game state and scene transitions.

enum State { BOOT, MAIN_MENU, HANGAR, IN_MISSION, PAUSED, RESULTS }

var state: State = State.BOOT
var selected_aircraft_path: String = "res://resources/aircraft_stats/starter_prop.tres"
var selected_mission_path: String = "res://resources/missions/mission_01_first_flight.tres"

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const HANGAR_SCENE := "res://scenes/hangar/hangar.tscn"
const WORLD_SCENE := "res://scenes/world/world.tscn"

func _ready() -> void:
	EventBus.mission_complete.connect(_on_mission_complete)
	EventBus.mission_failed.connect(_on_mission_failed)

func goto_main_menu() -> void:
	state = State.MAIN_MENU
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func goto_hangar() -> void:
	state = State.HANGAR
	get_tree().paused = false
	get_tree().change_scene_to_file(HANGAR_SCENE)

func start_mission(mission_path: String) -> void:
	selected_mission_path = mission_path
	state = State.IN_MISSION
	get_tree().change_scene_to_file(WORLD_SCENE)

func pause_game() -> void:
	if state != State.IN_MISSION:
		return
	state = State.PAUSED
	get_tree().paused = true
	EventBus.game_paused.emit()

func resume_game() -> void:
	if state != State.PAUSED:
		return
	state = State.IN_MISSION
	get_tree().paused = false
	EventBus.game_resumed.emit()

func select_aircraft(path: String) -> void:
	selected_aircraft_path = path

func _on_mission_complete(_mission_id: String, _stats: Dictionary) -> void:
	state = State.RESULTS

func _on_mission_failed(_mission_id: String, _reason: String) -> void:
	state = State.RESULTS
