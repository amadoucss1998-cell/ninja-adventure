extends State
class_name PatrolState
## Cycles through the enemy type's patrol_points at cruise speed; switches
## to Pursue once the player enters detection range.

@export var cruise_speed_ratio: float = 0.6
@export var arrival_radius: float = 120.0

var _index: int = 0

func enter() -> void:
	_index = 0

func physics_update(_delta: float) -> void:
	var ai := state_machine.get_parent() as AIAircraft
	if ai == null or ai.enemy_type == null or ai.enemy_type.patrol_points.is_empty():
		return
	var target: Vector2 = ai.enemy_type.patrol_points[_index]
	ai.steer_toward(target, cruise_speed_ratio)
	if ai.global_position.distance_to(target) <= arrival_radius:
		_index = (_index + 1) % ai.enemy_type.patrol_points.size()
	if ai.player_in_detection_range():
		state_machine.change_state("Pursue")
