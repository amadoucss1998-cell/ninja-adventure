extends State
class_name FormationState
## Holds a relative offset to a lead aircraft — for escort/formation
## missions. `lead` is assigned at runtime (no authored mission uses it yet;
## it's here per the design doc's AI section, ready for an escort mission).

@export var offset: Vector2 = Vector2(-120, 0)
@export var formation_speed_ratio: float = 0.9

var lead: Node2D = null

func physics_update(_delta: float) -> void:
	var ai := state_machine.get_parent() as AIAircraft
	if ai == null or lead == null:
		return
	var target := lead.global_position + offset.rotated(lead.rotation)
	ai.steer_toward(target, formation_speed_ratio)
