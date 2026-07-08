extends Node
class_name State
## Base class for a single state used by StateMachine. Override enter(),
## exit(), and physics_update() in a child state script.

var state_machine: StateMachine

func enter() -> void:
	pass

func exit() -> void:
	pass

func physics_update(_delta: float) -> void:
	pass
