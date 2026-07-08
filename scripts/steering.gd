extends RefCounted
class_name Steering
## Classic Reynolds "seek" steering reduced to a single heading value, since
## FlightController only wants a -1..1 turn_input rather than a force vector.

static func seek_turn_input(from_position: Vector2, from_heading: float, target_position: Vector2, turn_rate: float, delta: float) -> float:
	var desired_heading := (target_position - from_position).angle()
	var diff := wrapf(desired_heading - from_heading, -PI, PI)
	var max_step := turn_rate * delta
	return clamp(diff / max(max_step, 0.0001), -1.0, 1.0)
