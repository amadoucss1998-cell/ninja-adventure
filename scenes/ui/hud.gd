extends CanvasLayer
## Pure listener HUD (design doc §12) — never polls aircraft state directly,
## only reacts to EventBus signals.

@onready var speed_label: Label = $SpeedLabel
@onready var altitude_bar: ProgressBar = $AltitudeBar
@onready var health_bar: ProgressBar = $HealthBar
@onready var objective_label: Label = $ObjectiveLabel
@onready var damage_vignette: ColorRect = $DamageVignette

func _ready() -> void:
	EventBus.speed_changed.connect(_on_speed_changed)
	EventBus.altitude_changed.connect(_on_altitude_changed)
	EventBus.player_damaged.connect(_on_player_damaged)
	EventBus.player_healed.connect(_on_player_damaged.unbind(1))
	EventBus.objective_progress.connect(_on_objective_progress)
	damage_vignette.modulate.a = 0.0

func _on_speed_changed(value: float) -> void:
	speed_label.text = "SPD %d" % int(value)

func _on_altitude_changed(value: float) -> void:
	altitude_bar.value = value * 100.0

func _on_player_damaged(_amount: float = 0.0) -> void:
	var players := get_tree().get_nodes_in_group("player_aircraft")
	if players.is_empty():
		return
	var player: AircraftBase = players[0]
	if player.stats == null:
		return
	var ratio := player.health / max(player.stats.max_health, 1.0)
	health_bar.value = ratio * 100.0
	damage_vignette.modulate.a = clamp(1.0 - ratio, 0.0, 0.6)

func _on_objective_progress(objective_id: String, current: int, required: int) -> void:
	objective_label.text = "Objective %s: %d / %d" % [objective_id, current, required]
