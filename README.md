# Windrunner

Open-sky arcade flight sim built in **Godot 4** (GDScript), per the
full 17-section architecture doc supplied for this project. Free 2D flight
(not a rail shooter), mission-driven objectives, and a shared arcade flight
model that drives both the player and enemy aircraft.

## Opening the project

1. Install **Godot 4.3+ (stable)** — minor 4.x version mismatches are fine,
   Godot will just re-save `project.godot`'s feature tag on first open.
2. `Import` this folder's `project.godot`.
3. Press **F5** (or the Play button). Main scene is `scenes/boot/boot.tscn`,
   which boots straight to the main menu.

**I have not been able to open, run, or screenshot this project** — this
environment doesn't have the Godot editor installed, only a text/shell
sandbox. Everything below was written to be internally consistent and
Godot-4-idiomatic (correct `.tscn`/`.tres` syntax, matching node paths,
resource types that exist in 4.x) and has been through a static
cross-reference pass (every `preload`/`load`/`ext_resource` path, every
`class_name`, every autoload signal/method call site, every `$NodePath`
checked against the actual scene trees). Treat the first launch as a
shakeout rather than a guarantee — if anything doesn't open cleanly, tell
me what Godot's error output says and I'll fix it fast.

## Flow

`Boot → MainMenu → Hangar (pick aircraft + mission) → World → briefing →
mission → results → back to Hangar`, matching §4 of the design doc.

## Controls

Keyboard uses **physical key codes** (`KEY_A`, not typed letters), so this
works the same on non-QWERTY layouts:

| Action | Keys | Gamepad |
|---|---|---|
| Turn | `A`/`D` or arrows | Left stick X |
| Throttle | `W`/`S` or arrows | Right stick Y |
| Climb / Dive | `Space` / `Ctrl` | Left stick Y |
| Fire | `X`, left mouse button | Face button A |
| Pause | `Escape` | — |

Pause is handled by `PauseMenu`, which runs at `PROCESS_MODE_ALWAYS` so it
keeps working while `get_tree().paused` is true — it's the only thing in
the scene that still processes input in that state, which is also why it's
the only place that toggles pause/resume rather than the aircraft script.

## Content included

- **2 aircraft**: Starter Prop (docile, `resources/aircraft_stats/`),
  Interceptor (fast, twitchy).
- **1 enemy type**: Patrol Fighter, patrolling a 4-point loop
  (`resources/enemy_types/patrol_fighter.tres`).
- **2 missions**: *First Flight* (a single `REACH_WAYPOINT`, no enemies —
  the simplest possible end-to-end proof per the doc's §17 build order) and
  *The Gap* (`FLY_THROUGH_RINGS` × 4 combined with `DESTROY_TARGETS` × 2).

## Deliberate deviations from the design doc (and why)

1. **Animation is code-driven, not a hand-authored `AnimationTree` graph.**
   §7.1/§7.4 call for an `AnimationNodeStateMachine` + `BlendSpace1D`. That's
   a nested resource graph normally built interactively in the editor's
   Animation panel — hand-serializing one blind, with no way to load-test
   it, risks shipping a broken resource. `AircraftAnimator`
   (`scenes/aircraft/aircraft_animator.gd`) gets the same *runtime*
   behavior — continuous bank blend (squash + tilt), a non-blocking
   hit-flash flicker, a stall-dive pose, a victory-flourish spin — by
   driving the silhouette's transform/modulate directly from
   `FlightController.bank_amount` / `is_stalling()`. Every other system
   reads those same two values, so swapping in a real `AnimationTree` later
   only touches this one file.
2. **All art is procedural vector placeholder** (`Polygon2D`/`Line2D`
   shapes generated in code or authored inline in `.tscn`), not sprite
   sheets or textures. This is exactly what the doc's own §17 step 1 asks
   for ("placeholder art — a rectangle/triangle is fine") — I extended it
   slightly into a recognizable banking-dart silhouette. It also sidesteps
   a real risk: I couldn't verify raster assets survive this session's file
   transport as binary-safe, so shipping everything as text keeps the
   whole repo guaranteed-correct.
3. **AI patrol paths are a flat `PackedVector2Array`**
   (`EnemyTypeResource.patrol_points`), not an embedded `Curve2D`. Godot 4's
   `Curve2D` serializes its control points in an internal binary-ish format
   that's meant to be produced by the editor's curve tool, not hand-typed —
   getting the tuple layout wrong would silently produce a broken or empty
   curve. A waypoint array with straight-line seeking gives the same
   Patrol/Pursue/Evade/Formation FSM behavior and is trivial to hand-author
   correctly.
4. **No audio assets ship.** No engine loop, SFX, or music files are
   included. The bus layout (Master/Music/SFX/Engine), `AudioManager`'s
   pooled SFX player, pitch-mapped engine sound, and music crossfade are all
   fully wired — every place that should play a sound has a `# hook point`
   comment showing exactly where to assign an `AudioStream`. Drop files in
   `audio/sfx/` or `audio/music/` and wire the one line each hook point
   names.
5. **`aircraft_base.tscn` is a standalone reference/test scene**, not wired
   into the game flow. `PlayerAircraft`/`AIAircraft` are independent scenes
   (not Godot scene-inheritance children of it) so each can attach its own
   script; open `aircraft_base.tscn` directly in the editor if you want to
   preview the shared node layout or a bare aircraft in isolation.

Everything else — the autoload set, the data-driven mission system, the
shared `FlightController` for player/AI, the `StateMachine` + steering-based
enemy AI, the chase camera with zoom/look-ahead, the `EventBus`-only HUD —
is implemented as specified, following the suggested §17 build order.
