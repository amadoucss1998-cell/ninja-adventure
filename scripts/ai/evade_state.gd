extends State
class_name EvadeState
## Banks hard away from the player for a short window, then resumes pursuit.

@export var evade_speed_ratio: float = 1.0
@export var evade_duration: float = 1.2

var _timer: float = 0.0

func enter() -> void:
	_timer = 0.0

func physics_update(delta: float) -> void:
	var ai := state_machine.get_parent() as AIAircraft
	if ai == null:
		return
	_timer += delta
	var away_dir := (ai.global_position - (ai.player_ref.global_position if ai.player_ref else ai.global_position)).normalized()
	if away_dir == Vector2.ZERO:
		away_dir = Vector2.RIGHT
	var away := ai.global_position + away_dir.rotated(deg_to_rad(45)) * 600.0
	ai.steer_toward(away, evade_speed_ratio)
	if _timer >= evade_duration:
		state_machine.change_state("Pursue")
