extends AircraftBase
class_name AIAircraft
## Enemy aircraft: same FlightController/AircraftBase as the player, driven
## by a StateMachine (Patrol/Pursue/Evade/Formation, design doc §10) instead
## of input.

@export var enemy_type: EnemyTypeResource

@onready var state_machine: StateMachine = $StateMachine

var player_ref: Node2D = null

func _ready() -> void:
	add_to_group("enemy_aircraft")
	if enemy_type and enemy_type.stats:
		stats = enemy_type.stats
	super._ready()
	var players := get_tree().get_nodes_in_group("player_aircraft")
	if not players.is_empty():
		player_ref = players[0]

func _physics_process(delta: float) -> void:
	state_machine.physics_update(delta)
	super._physics_process(delta)

func steer_toward(target: Vector2, speed_ratio: float) -> void:
	if stats == null:
		return
	var delta := get_physics_process_delta_time()
	var turn_input := Steering.seek_turn_input(global_position, flight_controller.velocity_heading, target, stats.turn_rate, delta)
	var desired_speed := lerp(stats.min_speed, stats.max_speed, clamp(speed_ratio, 0.0, 1.0))
	var throttle_input := clamp((desired_speed - flight_controller.speed) / max(stats.acceleration, 0.01), -1.0, 1.0)
	apply_input(turn_input, throttle_input, 0.0, delta)

func player_in_detection_range() -> bool:
	if player_ref == null or enemy_type == null:
		return false
	return global_position.distance_to(player_ref.global_position) <= enemy_type.detection_range

func should_evade() -> bool:
	if player_ref == null:
		return false
	var close := global_position.distance_to(player_ref.global_position) < 220.0
	return close and randf() < 0.02
