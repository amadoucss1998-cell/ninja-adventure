extends State
class_name PursueState
## Steers toward the player's current position; gives up and returns to
## Patrol if the player gets too far away, or breaks off into Evade if the
## player is dangerously close behind.

@export var pursue_speed_ratio: float = 1.0
@export var give_up_range: float = 1400.0

func physics_update(_delta: float) -> void:
	var ai := state_machine.get_parent() as AIAircraft
	if ai == null or ai.player_ref == null:
		return
	var to_player := ai.player_ref.global_position - ai.global_position
	if to_player.length() > give_up_range:
		state_machine.change_state("Patrol")
		return
	if ai.should_evade():
		state_machine.change_state("Evade")
		return
	ai.steer_toward(ai.player_ref.global_position, pursue_speed_ratio)
