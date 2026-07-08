class_name ObjectiveResource
extends Resource

enum Type { REACH_WAYPOINT, FLY_THROUGH_RINGS, ESCORT, RECON_PHOTO, DESTROY_TARGETS, SURVIVE_TIME }

@export var type: Type
@export var target_positions: PackedVector2Array
@export var required_count: int = 1
@export var description: String
