extends Node
## Loads a MissionResource, spawns its content into the active World scene,
## and tracks objective completion. World calls begin_mission() then start()
## once the briefing screen is dismissed.

enum MissionState { BRIEFING, IN_PROGRESS, COMPLETE, FAILED }

var current_mission: MissionResource
var mission_state: MissionState = MissionState.BRIEFING
var objective_progress: Dictionary = {} # objective index -> current count
var _world: Node = null
var _start_time: float = 0.0

func begin_mission(mission: MissionResource, world: Node) -> void:
	current_mission = mission
	_world = world
	mission_state = MissionState.BRIEFING
	objective_progress.clear()
	for i in current_mission.objectives.size():
		objective_progress[i] = 0
	if not EventBus.entity_destroyed.is_connected(_on_entity_destroyed):
		EventBus.entity_destroyed.connect(_on_entity_destroyed)
	if not EventBus.pickup_collected.is_connected(_on_pickup_collected):
		EventBus.pickup_collected.connect(_on_pickup_collected)

func start() -> void:
	mission_state = MissionState.IN_PROGRESS
	_start_time = Time.get_ticks_msec() / 1000.0
	EventBus.mission_started.emit(current_mission.mission_id)
	_spawn_mission_objects()
	_spawn_enemies()

func _spawn_mission_objects() -> void:
	if _world == null or current_mission == null:
		return
	var container := _world.get_node_or_null("MissionObjects")
	if container == null:
		return
	for objective in current_mission.objectives:
		match objective.type:
			ObjectiveResource.Type.REACH_WAYPOINT, ObjectiveResource.Type.FLY_THROUGH_RINGS:
				for pos in objective.target_positions:
					var ring := preload("res://scenes/world/mission_objects/waypoint_ring.tscn").instantiate()
					ring.global_position = pos
					container.add_child(ring)
			ObjectiveResource.Type.RECON_PHOTO:
				for pos in objective.target_positions:
					var marker := preload("res://scenes/world/mission_objects/objective_marker.tscn").instantiate()
					marker.global_position = pos
					container.add_child(marker)
			_:
				pass # DESTROY_TARGETS / ESCORT / SURVIVE_TIME resolved via enemy_spawns / timers

func _spawn_enemies() -> void:
	if _world == null or current_mission == null:
		return
	var container := _world.get_node_or_null("AIAircraft")
	if container == null:
		return
	for spawn in current_mission.enemy_spawns:
		var enemy := preload("res://scenes/aircraft/ai_aircraft.tscn").instantiate()
		if spawn.enemy_type:
			enemy.enemy_type = spawn.enemy_type
		container.add_child(enemy)
		enemy.global_position = spawn.position

func report_waypoint_reached(_ring: Node) -> void:
	_advance_first_matching(func(o): return o.type == ObjectiveResource.Type.REACH_WAYPOINT or o.type == ObjectiveResource.Type.FLY_THROUGH_RINGS)

func report_recon_captured(_marker: Node) -> void:
	_advance_first_matching(func(o): return o.type == ObjectiveResource.Type.RECON_PHOTO)

func _on_entity_destroyed(target: Node) -> void:
	if not target.is_in_group("enemy_aircraft"):
		return
	_advance_first_matching(func(o): return o.type == ObjectiveResource.Type.DESTROY_TARGETS)

func _on_pickup_collected(_type: String) -> void:
	pass # hook point for pickup-linked objectives if a future mission needs one

func _advance_first_matching(predicate: Callable) -> void:
	if mission_state != MissionState.IN_PROGRESS:
		return
	for i in current_mission.objectives.size():
		var objective: ObjectiveResource = current_mission.objectives[i]
		if not predicate.call(objective):
			continue
		if objective_progress[i] >= objective.required_count:
			continue
		objective_progress[i] += 1
		EventBus.objective_progress.emit(str(i), objective_progress[i], objective.required_count)
		if objective_progress[i] >= objective.required_count:
			EventBus.objective_completed.emit(str(i))
		break
	_check_mission_complete()

func _check_mission_complete() -> void:
	for i in current_mission.objectives.size():
		var objective: ObjectiveResource = current_mission.objectives[i]
		if objective_progress[i] < objective.required_count:
			return
	_complete_mission()

func _complete_mission() -> void:
	if mission_state != MissionState.IN_PROGRESS:
		return
	mission_state = MissionState.COMPLETE
	var elapsed := Time.get_ticks_msec() / 1000.0 - _start_time
	EventBus.mission_complete.emit(current_mission.mission_id, {"time": elapsed})

func fail_mission(reason: String) -> void:
	if mission_state != MissionState.IN_PROGRESS:
		return
	mission_state = MissionState.FAILED
	EventBus.mission_failed.emit(current_mission.mission_id, reason)

func _process(delta: float) -> void:
	if mission_state != MissionState.IN_PROGRESS or current_mission == null:
		return
	if current_mission.time_limit > 0.0:
		var elapsed := Time.get_ticks_msec() / 1000.0 - _start_time
		if elapsed >= current_mission.time_limit:
			fail_mission("time_limit")
			return
	for i in current_mission.objectives.size():
		var objective: ObjectiveResource = current_mission.objectives[i]
		if objective.type == ObjectiveResource.Type.SURVIVE_TIME and objective_progress[i] < objective.required_count:
			objective_progress[i] = int(min(objective.required_count, objective_progress[i] + delta))
			EventBus.objective_progress.emit(str(i), objective_progress[i], objective.required_count)
	_check_mission_complete()
