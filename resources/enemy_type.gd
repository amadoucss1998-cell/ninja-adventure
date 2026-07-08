class_name EnemyTypeResource
extends Resource

@export var display_name: String = "Enemy"
@export var stats: AircraftStats
@export var patrol_points: PackedVector2Array = PackedVector2Array()
@export var detection_range: float = 700.0
@export var aggression: float = 1.0
