extends Node2D
## The mission gameplay scene. Spawns the player aircraft with the
## hangar-selected AircraftStats already assigned (so AircraftBase._ready()
## sees real stats instead of running once against nothing), shows the
## mission briefing, then hands off to MissionManager for objectives/enemies.

var mission: MissionResource
var player: PlayerAircraft

func _ready() -> void:
	get_tree().paused = false
	mission = load(GameManager.selected_mission_path) as MissionResource

	var aircraft_stats := load(GameManager.selected_aircraft_path) as AircraftStats
	player = preload("res://scenes/aircraft/player_aircraft.tscn").instantiate()
	player.stats = aircraft_stats
	add_child(player)

	var pause_menu := preload("res://scenes/ui/pause_menu.tscn").instantiate()
	add_child(pause_menu)

	MissionManager.begin_mission(mission, self)

	var briefing := preload("res://scenes/ui/mission_briefing.tscn").instantiate()
	briefing.setup(mission)
	briefing.continue_pressed.connect(_on_briefing_continue)
	$HUD.add_child(briefing)

	EventBus.mission_complete.connect(_on_mission_end)
	EventBus.mission_failed.connect(_on_mission_end)
	EventBus.player_died.connect(_on_player_died)

func _on_briefing_continue() -> void:
	MissionManager.start()
	# hook point: AudioManager.play_music(<per-mission track>) once audio assets exist

func _on_player_died() -> void:
	MissionManager.fail_mission("player_destroyed")

func _on_mission_end(_a = null, _b = null) -> void:
	var complete_screen := preload("res://scenes/ui/mission_complete.tscn").instantiate()
	complete_screen.setup(MissionManager.mission_state == MissionManager.MissionState.COMPLETE)
	$HUD.add_child(complete_screen)
