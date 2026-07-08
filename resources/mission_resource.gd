class_name MissionResource
extends Resource

@export var mission_id: String
@export var title: String
@export var briefing_text: String
@export var objectives: Array[ObjectiveResource]
@export var enemy_spawns: Array[EnemySpawnResource]
@export var environment_preset: String = "clear_day"
@export var time_limit: float = 0.0      # 0 = untimed
