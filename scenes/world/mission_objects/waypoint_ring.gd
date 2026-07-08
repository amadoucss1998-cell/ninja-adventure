extends Area2D
class_name WaypointRing
## Fly-through ring for REACH_WAYPOINT / FLY_THROUGH_RINGS objectives.

@export var radius: float = 90.0

func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var ring := Line2D.new()
	ring.points = _circle_points(radius, 32)
	ring.closed = true
	ring.width = 14.0
	ring.default_color = Color(1.0, 0.82, 0.25, 0.9)
	add_child(ring)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)

func _circle_points(radius_: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * i / segments
		pts.append(Vector2(cos(a), sin(a)) * radius_)
	return pts

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player_aircraft"):
		return
	MissionManager.report_waypoint_reached(self)
	queue_free()
