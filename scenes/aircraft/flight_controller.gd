extends Node
class_name FlightController
## Arcade flight model, shared by PlayerAircraft and AIAircraft — the same
## script instance type drives both, fed different input sources, which is
## what keeps player and enemy flight feel identical for free. Deliberately
## has no HUD/EventBus side effects: AircraftBase decides what to broadcast
## and only does so for the player, so AI aircraft don't spam player HUD
## signals.

@export var stats: AircraftStats

var velocity_heading: float = 0.0   # radians
var speed: float = 200.0
var altitude: float = 0.5           # 0..1, drives scale-as-depth
var bank_amount: float = 0.0        # -1..1, purely visual, drives the animator

func setup(from_stats: AircraftStats) -> void:
	stats = from_stats
	speed = stats.min_speed + (stats.max_speed - stats.min_speed) * 0.3

func physics_process(delta: float, turn_input: float, throttle_input: float, climb_input: float, body: CharacterBody2D) -> void:
	if stats == null:
		return
	turn_input = clamp(turn_input, -1.0, 1.0)
	throttle_input = clamp(throttle_input, -1.0, 1.0)
	climb_input = clamp(climb_input, -1.0, 1.0)

	speed = clamp(speed + throttle_input * stats.acceleration * delta, stats.min_speed, stats.max_speed)
	velocity_heading += turn_input * stats.turn_rate * delta / max(stats.mass_feel, 0.01)
	altitude = clamp(altitude + climb_input * (stats.climb_rate / 1000.0) * delta, 0.0, 1.0)

	var target_bank := turn_input  # -1..1
	bank_amount = lerp(bank_amount, target_bank, stats.bank_lerp_speed * delta)

	body.velocity = Vector2.RIGHT.rotated(velocity_heading) * speed
	body.move_and_slide()

func speed_ratio() -> float:
	if stats == null:
		return 0.0
	return FlightMath.speed_ratio(speed, stats.min_speed, stats.max_speed)

func is_stalling() -> bool:
	return stats != null and speed <= stats.min_speed + 0.5
