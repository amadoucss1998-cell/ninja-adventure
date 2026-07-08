extends Area2D
class_name Pickup

@export var pickup_type: String = "health"
@export var heal_amount: float = 25.0

func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	shape.shape = circle
	add_child(shape)
	var star := Polygon2D.new()
	star.polygon = _star_points(22.0, 9.0)
	star.color = Color(0.5, 0.85, 1.0, 0.95)
	add_child(star)

func _star_points(r_out: float, r_in: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var r := r_out if i % 2 == 0 else r_in
		var a := PI * i / 5 - PI / 2
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player_aircraft"):
		return
	if pickup_type == "health" and body.has_method("heal"):
		body.heal(heal_amount)
	EventBus.pickup_collected.emit(pickup_type)
	queue_free()
