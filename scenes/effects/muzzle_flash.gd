extends Node2D
class_name MuzzleFlash

@export var duration: float = 0.08

func _ready() -> void:
	var flash := Polygon2D.new()
	flash.polygon = _star_points(16.0, 5.0)
	flash.color = Color(1, 0.9, 0.5, 1)
	add_child(flash)
	await get_tree().create_timer(duration).timeout
	queue_free()

func _star_points(r_out: float, r_in: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var r := r_out if i % 2 == 0 else r_in
		var a := PI * i / 5
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts
