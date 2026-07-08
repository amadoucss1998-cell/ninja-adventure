class_name AircraftStats
extends Resource
## Small tunable stat block driving both the player and AI flight feel —
## the same FlightController script reads whichever AircraftStats it's
## given, so player and enemy aircraft share identical flight code.

@export var display_name: String = "Aircraft"
@export var tint: Color = Color(1, 1, 1, 1)
@export var max_speed: float = 420.0
@export var min_speed: float = 90.0       # stall threshold
@export var acceleration: float = 180.0
@export var turn_rate: float = 2.2        # radians/sec at full input
@export var bank_lerp_speed: float = 6.0  # how fast the sprite banks visually
@export var climb_rate: float = 60.0
@export var mass_feel: float = 1.0        # scales inertia/lag on turns
@export var max_health: float = 100.0
@export var fire_rate: float = 4.0        # shots/sec
@export var projectile_damage: float = 12.0
