extends CharacterBody2D
class_name AircraftBase
## Shared logic for player and AI aircraft: health/damage/destruction,
## weapon firing, and wiring FlightController output into the animator,
## engine audio, and contrail particles. PlayerAircraft and AIAircraft each
## extend this and add their own input source (design doc §6.3).

@export var stats: AircraftStats

@onready var flight_controller: FlightController = $FlightController
@onready var animator: AircraftAnimator = $Animator
@onready var engine_audio: AudioStreamPlayer2D = $EngineAudio
@onready var contrail: GPUParticles2D = $ContrailEmitter
@onready var mount_left: Marker2D = $WeaponMounts/MountLeft
@onready var mount_right: Marker2D = $WeaponMounts/MountRight

var health: float = 100.0
var _fire_cooldown: float = 0.0
var _next_mount_is_left: bool = true
var _destroyed: bool = false

func _ready() -> void:
	if stats:
		health = stats.max_health
		flight_controller.setup(stats)
		$Silhouette.modulate = stats.tint

func _physics_process(delta: float) -> void:
	if _destroyed:
		return
	_fire_cooldown = max(_fire_cooldown - delta, 0.0)
	_update_presentation(delta)

func _update_presentation(delta: float) -> void:
	animator.update(delta, flight_controller.bank_amount, flight_controller.is_stalling())
	# EngineAudio.stream is not assigned (no audio asset ships with this
	# scaffold) — pitch is kept in sync so a looping engine sample can be
	# dropped in later with no further code changes.
	engine_audio.pitch_scale = lerp(0.8, 1.4, flight_controller.speed_ratio())
	contrail.amount_ratio = clamp(0.15 + flight_controller.speed_ratio(), 0.0, 1.0)
	if is_in_group("player_aircraft"):
		EventBus.speed_changed.emit(flight_controller.speed)
		EventBus.altitude_changed.emit(flight_controller.altitude)
		EventBus.bank_changed.emit(flight_controller.bank_amount)

func apply_input(turn_input: float, throttle_input: float, climb_input: float, delta: float) -> void:
	flight_controller.physics_process(delta, turn_input, throttle_input, climb_input, self)

func try_fire() -> void:
	if _destroyed or _fire_cooldown > 0.0 or stats == null:
		return
	_fire_cooldown = 1.0 / max(stats.fire_rate, 0.01)
	var mount := mount_left if _next_mount_is_left else mount_right
	_next_mount_is_left = not _next_mount_is_left
	var projectile := preload("res://scenes/weapons/projectile.tscn").instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = mount.global_position
	projectile.launch(flight_controller.velocity_heading, stats.projectile_damage, self)
	_spawn_muzzle_flash(mount.global_position)
	# hook point: AudioManager.play_sfx(<weapon fire AudioStream>) once audio assets exist

func _spawn_muzzle_flash(pos: Vector2) -> void:
	var flash := preload("res://scenes/effects/muzzle_flash.tscn").instantiate()
	get_tree().current_scene.add_child(flash)
	flash.global_position = pos

func take_damage(amount: float, _source: Node = null) -> void:
	if _destroyed:
		return
	health = max(health - amount, 0.0)
	if is_in_group("player_aircraft"):
		EventBus.player_damaged.emit(amount)
	EventBus.entity_damaged.emit(self, amount)
	if health <= 0.0:
		_destroy()

func heal(amount: float) -> void:
	if stats:
		health = min(health + amount, stats.max_health)
		EventBus.player_healed.emit(amount)

func _destroy() -> void:
	_destroyed = true
	animator.play_explosion_visual()
	var explosion := preload("res://scenes/effects/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position
	EventBus.entity_destroyed.emit(self)
	if is_in_group("player_aircraft"):
		EventBus.player_died.emit()
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	await get_tree().create_timer(0.05).timeout
	queue_free()
