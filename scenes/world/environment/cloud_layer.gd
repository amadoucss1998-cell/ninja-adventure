extends ParallaxLayer
class_name CloudLayer
## Procedurally scatters soft cloud blobs across a wide band and relies on
## ParallaxLayer motion_mirroring for infinite horizontal repetition —
## vector placeholder art, easy to swap for a texture later.

@export var cloud_count: int = 14
@export var band_width: float = 4000.0
@export var band_height: float = 900.0
@export var min_radius: float = 40.0
@export var max_radius: float = 120.0
@export var cloud_alpha: float = 0.55
@export var seed: int = 1

func _ready() -> void:
	motion_mirroring = Vector2(band_width, 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in cloud_count:
		var cx := rng.randf_range(-band_width * 0.5, band_width * 0.5)
		var cy := rng.randf_range(-band_height * 0.5, band_height * 0.5)
		_spawn_blob(cx, cy, rng)

func _spawn_blob(cx: float, cy: float, rng: RandomNumberGenerator) -> void:
	var group := Node2D.new()
	group.position = Vector2(cx, cy)
	add_child(group)
	var puffs := rng.randi_range(3, 5)
	for _p in puffs:
		var poly := Polygon2D.new()
		var r := rng.randf_range(min_radius, max_radius)
		poly.polygon = _circle_points(r)
		poly.position = Vector2(rng.randf_range(-r, r), rng.randf_range(-r * 0.3, r * 0.3))
		poly.color = Color(1, 1, 1, cloud_alpha)
		group.add_child(poly)

func _circle_points(radius: float, segments: int = 14) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * i / segments
		pts.append(Vector2(cos(a), sin(a)) * radius)
	return pts
