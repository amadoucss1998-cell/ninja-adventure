extends AircraftBase
class_name PlayerAircraft
## Reads keyboard (physical key codes, so layout doesn't matter) and gamepad
## input and feeds it into the shared FlightController. See README for the
## full control list. Pause (Escape) is handled globally by PauseMenu, which
## keeps processing while the tree is paused — this script doesn't, so it
## can't be the thing that un-pauses.

func _ready() -> void:
	add_to_group("player_aircraft")
	super._ready()

func _physics_process(delta: float) -> void:
	var turn_input := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		turn_input -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		turn_input += 1.0

	var throttle_input := 0.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		throttle_input += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		throttle_input -= 1.0

	var climb_input := 0.0
	if Input.is_physical_key_pressed(KEY_SPACE):
		climb_input += 1.0
	if Input.is_physical_key_pressed(KEY_CTRL):
		climb_input -= 1.0

	if Input.get_connected_joypads().size() > 0:
		turn_input = clamp(turn_input + Input.get_joy_axis(0, JOY_AXIS_LEFT_X), -1.0, 1.0)
		climb_input = clamp(climb_input - Input.get_joy_axis(0, JOY_AXIS_LEFT_Y), -1.0, 1.0)
		throttle_input = clamp(throttle_input - Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y), -1.0, 1.0)

	apply_input(turn_input, throttle_input, climb_input, delta)

	if Input.is_physical_key_pressed(KEY_X) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_A):
		try_fire()

	super._physics_process(delta)
