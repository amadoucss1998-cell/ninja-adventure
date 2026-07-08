extends RefCounted
class_name FlightMath
## Small math helpers shared by the flight model and camera/animation code.

## Maps aircraft speed to a 0..1 "how fast does this feel" ratio.
static func speed_ratio(speed: float, min_speed: float, max_speed: float) -> float:
	return clamp((speed - min_speed) / max(max_speed - min_speed, 0.0001), 0.0, 1.0)

## Scale-as-depth: maps 0..1 altitude to a sprite scale multiplier — climbing
## shrinks the sprite (reads as moving away), diving grows it.
static func altitude_to_scale(altitude: float, min_scale: float = 0.75, max_scale: float = 1.15) -> float:
	return lerp(max_scale, min_scale, clamp(altitude, 0.0, 1.0))

## Scale-as-depth companion: parallax scroll speed multiplier from altitude —
## higher altitude scrolls the world slightly faster underneath, reinforcing
## the "moving away from terrain" illusion.
static func altitude_to_parallax_boost(altitude: float) -> float:
	return lerp(1.0, 1.25, clamp(altitude, 0.0, 1.0))
