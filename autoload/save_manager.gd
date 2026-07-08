extends Node
## Persists unlocked aircraft, completed missions, and best times/scores.

const SAVE_PATH := "user://save.dat"

var unlocked_aircraft: Array[String] = ["res://resources/aircraft_stats/starter_prop.tres"]
var completed_missions: Dictionary = {} # mission_id -> {time: float}

func _ready() -> void:
	load_game()
	EventBus.mission_complete.connect(func(mission_id, stats): record_mission_result(mission_id, stats))

func unlock_aircraft(path: String) -> void:
	if path in unlocked_aircraft:
		return
	unlocked_aircraft.append(path)
	save_game()

func record_mission_result(mission_id: String, stats: Dictionary) -> void:
	var best: Dictionary = completed_missions.get(mission_id, {})
	if best.is_empty() or stats.get("time", INF) < best.get("time", INF):
		completed_missions[mission_id] = stats
	save_game()

func is_mission_complete(mission_id: String) -> bool:
	return completed_missions.has(mission_id)

func save_game() -> void:
	var data := {
		"unlocked_aircraft": unlocked_aircraft,
		"completed_missions": completed_missions,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: could not open save file for writing")
		return
	file.store_string(JSON.stringify(data))
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	if parsed.has("unlocked_aircraft"):
		unlocked_aircraft.assign(parsed["unlocked_aircraft"])
	if parsed.has("completed_missions"):
		completed_missions = parsed["completed_missions"]
