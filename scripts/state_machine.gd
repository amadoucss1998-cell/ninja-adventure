extends Node
class_name StateMachine
## Generic finite state machine, reusable across any actor. Child nodes are
## State instances; this node owns which one is active and forwards
## physics_update() to it each tick. Used today by AIAircraft, but nothing
## here is AI-specific.

@export var initial_state: String = ""

var current_state: State
var _states: Dictionary = {}

func _ready() -> void:
	for child in get_children():
		if child is State:
			_states[child.name] = child
			child.state_machine = self
	var start := initial_state
	if start == "" and not _states.is_empty():
		start = _states.keys()[0]
	if start != "":
		change_state(start)

func change_state(state_name: String) -> void:
	if not _states.has(state_name):
		push_warning("StateMachine: unknown state '%s'" % state_name)
		return
	if current_state == _states[state_name]:
		return
	if current_state:
		current_state.exit()
	current_state = _states[state_name]
	current_state.enter()

func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
