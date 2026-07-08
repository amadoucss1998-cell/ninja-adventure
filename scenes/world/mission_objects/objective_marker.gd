extends Area2D
class_name ObjectiveMarker
## Recon-photo capture point: fly close enough and it counts.

@export var capture_radius: float = 140.0

func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = capture_radius
	shape.shape = circle
	add_child(shape)
	var marker := Polygon2D.new()
	marker.polygon = _diamond_points(24.0)
	marker.color = Color(0.4, 0.9, 1.0, 0.85)
	add_child(marker)

func _diamond_points(r: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -r), Vector2(r, 0), Vector2(0, r), Vector2(-r, 0)])

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player_aircraft"):
		return
	MissionManager.report_recon_captured(self)
	queue_free()
