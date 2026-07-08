extends Node
class_name AircraftAnimator
## Drives the aircraft's vector silhouette (scale/rotation/modulate) from
## FlightController values: banking squash + tilt, a hit-flash flicker, a
## stall-dive pose, and a victory-flourish spin.
##
## This stands in for a hand-authored AnimationTree state machine +
## BlendSpace1D (design doc §7.1/§7.4) — that graph is a nested resource
## normally built interactively in the Godot editor's Animation panel, and
## authoring one blind (no editor access in this environment) risks a
## broken, non-loading resource. This gives the same runtime behavior
## (continuous bank blend, non-blocking hit-flash overlay, stall silhouette,
## celebratory spin) via plain code, and is a straightforward thing to
## replace with a real AnimationTree later without touching any other system
## — everything else reads bank_amount/is_stalling() from FlightController,
## not from this component.

@onready var silhouette: Node2D = get_parent().get_node("Silhouette")
@onready var body_shape: Polygon2D = silhouette.get_node("Body")

@export var max_bank_tilt_deg: float = 20.0
@export var max_bank_squash: float = 0.55

enum Overlay { NONE, HIT_FLASH, VICTORY }

var _overlay: Overlay = Overlay.NONE
var _overlay_timer: float = 0.0
var _victory_elapsed: float = 0.0
var _base_modulate: Color = Color.WHITE

func _ready() -> void:
	_base_modulate = body_shape.modulate
	EventBus.player_damaged.connect(func(_amount): play_hit_flash())

func update(delta: float, bank_amount: float, is_stalling: bool) -> void:
	if _overlay == Overlay.VICTORY:
		_victory_elapsed += delta
		var t := clamp(_victory_elapsed / 0.6, 0.0, 1.0)
		silhouette.rotation = t * TAU
		if t >= 1.0:
			_overlay = Overlay.NONE
			silhouette.rotation = 0.0
		return

	if _overlay == Overlay.HIT_FLASH:
		_overlay_timer = max(_overlay_timer - delta, 0.0)
		body_shape.modulate = Color(1, 0.3, 0.3) if fmod(_overlay_timer, 0.08) < 0.04 else _base_modulate
		if _overlay_timer <= 0.0:
			body_shape.modulate = _base_modulate
			_overlay = Overlay.NONE

	if is_stalling:
		silhouette.rotation = lerp(silhouette.rotation, deg_to_rad(80.0), 4.0 * delta)
		silhouette.scale.x = lerp(silhouette.scale.x, 0.9, 4.0 * delta)
		return

	silhouette.rotation = lerp(silhouette.rotation, deg_to_rad(bank_amount * max_bank_tilt_deg), 8.0 * delta)
	silhouette.scale.x = lerp(silhouette.scale.x, 1.0 - abs(bank_amount) * max_bank_squash, 8.0 * delta)
	silhouette.scale.y = lerp(silhouette.scale.y, 1.0, 8.0 * delta)

func play_hit_flash() -> void:
	_overlay = Overlay.HIT_FLASH
	_overlay_timer = 0.2

func play_victory_flourish() -> void:
	_overlay = Overlay.VICTORY
	_victory_elapsed = 0.0

func play_explosion_visual() -> void:
	silhouette.visible = false
