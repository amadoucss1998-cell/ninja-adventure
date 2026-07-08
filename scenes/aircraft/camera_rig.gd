extends Camera2D
class_name CameraRig
## Chase camera for the player aircraft (design doc §13): built-in position
## smoothing, dynamic zoom-out with speed (zoom-in during a stall for
## tension), and a look-ahead offset toward the current heading.

@onready var _flight_controller: FlightController = get_parent().get_node("FlightController")

@export var base_zoom: float = 1.0
@export var max_zoom_out: float = 0.25
@export var look_ahead_distance: float = 160.0

func _ready() -> void:
	current = true
	position_smoothing_enabled = true
	position_smoothing_speed = 5.0
	zoom = Vector2.ONE * base_zoom

func _process(delta: float) -> void:
	if _flight_controller == null or _flight_controller.stats == null:
		return
	var ratio := _flight_controller.speed_ratio()
	var target_zoom := base_zoom - ratio * max_zoom_out
	if _flight_controller.is_stalling():
		target_zoom = base_zoom + 0.15
	zoom = zoom.lerp(Vector2.ONE * target_zoom, 4.0 * delta)
	var look_ahead := Vector2.RIGHT.rotated(_flight_controller.velocity_heading) * look_ahead_distance * ratio
	offset = offset.lerp(look_ahead, 3.0 * delta)
