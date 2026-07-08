extends ParallaxLayer
class_name TerrainScroller
## Procedurally-jagged terrain silhouette, positioned as a distant ground
## band beneath the flight area — visual only, no collision (open sky per
## design doc §8: the camera follows free flight, parallax sells depth).

@export var band_width: float = 4000.0
@export var base_y: float = 1400.0
@export var seed: int = 3
@export var color: Color = Color(0.18, 0.23, 0.19, 1.0)

func _ready() -> void:
	motion_mirroring = Vector2(band_width, 0)
	motion_scale = Vector2(0.8, 0.8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pts := PackedVector2Array()
	pts.append(Vector2(-band_width * 0.5, base_y + 400))
	var x := -band_width * 0.5
	var peak := base_y
	while x <= band_width * 0.5:
		peak = clamp(peak + rng.randf_range(-140, 140), base_y - 260, base_y + 120)
		pts.append(Vector2(x, peak))
		x += rng.randf_range(160, 320)
	pts.append(Vector2(band_width * 0.5, base_y + 400))
	var poly := Polygon2D.new()
	poly.polygon = pts
	poly.color = color
	add_child(poly)
