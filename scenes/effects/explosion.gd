extends Node2D
class_name Explosion
## One-shot explosion burst: a few concentric rings that grow and fade, plus
## a particle scatter. No texture assets required.

@export var duration: float = 0.5
@export var colors: Array[Color] = [Color(1, 0.95, 0.7), Color(1, 0.6, 0.2), Color(0.7, 0.2, 0.1)]

var _elapsed: float = 0.0

func _ready() -> void:
	var particles := get_node_or_null("Particles") as GPUParticles2D
	if particles:
		particles.emitting = true
	for i in colors.size():
		var poly := Polygon2D.new()
		poly.polygon = _circle_points(8.0)
		poly.color = colors[i]
		poly.name = "Ring%d" % i
		add_child(poly)

func _circle_points(radius: float, segments: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * i / segments
		pts.append(Vector2(cos(a), sin(a)) * radius)
	return pts

func _process(delta: float) -> void:
	_elapsed += delta
	var t := clamp(_elapsed / duration, 0.0, 1.0)
	for i in colors.size():
		var ring := get_node_or_null("Ring%d" % i) as Polygon2D
		if ring == null:
			continue
		var r := 10.0 + t * (60.0 - i * 12.0)
		ring.polygon = _circle_points(r)
		ring.modulate.a = 1.0 - t
	if t >= 1.0:
		queue_free()
