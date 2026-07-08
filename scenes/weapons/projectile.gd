extends Area2D
class_name Projectile
## Simple projectile: travels in a straight line, damages the first
## AircraftBase it touches (that isn't its own firer), and frees itself
## after `lifetime` or on impact.

@export var speed: float = 900.0
@export var lifetime: float = 2.0

var _damage: float = 10.0
var _owner_aircraft: Node = null
var _age: float = 0.0
var _velocity: Vector2 = Vector2.ZERO

func launch(heading: float, damage: float, owner_aircraft: Node) -> void:
	rotation = heading
	_velocity = Vector2.RIGHT.rotated(heading) * speed
	_damage = damage
	_owner_aircraft = owner_aircraft

func _ready() -> void:
	body_entered.connect(_try_hit)
	area_entered.connect(_try_hit)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	global_position += _velocity * delta

func _try_hit(node: Node) -> void:
	if node == _owner_aircraft:
		return
	if node is AircraftBase:
		node.take_damage(_damage, _owner_aircraft)
		queue_free()
