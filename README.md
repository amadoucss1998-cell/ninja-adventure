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

## Playing it in the browser (Vercel)

This repo auto-exports a Web (HTML5/WASM) build on every push via
`.github/workflows/deploy-web.yml`, committed to `build/web/`. To get a live
URL:

1. Push/land a commit on `claude/ninja-adventures-game-3oyz5m` (already
   done — check the **Actions** tab on GitHub for "Export Web Build" and
   confirm it finished green; it commits `build/web/index.html` etc. back
   to the branch when it succeeds).
2. In the [Vercel dashboard](https://vercel.com/new), **Add New →
   Project**, import `amadoucss1998-cell/ninja-adventure`.
3. Set **Root Directory** to `build/web`, **Framework Preset** to `Other`
   (it's a static site — no build command needed).
4. Set the **Production Branch** (Project Settings → Git) to
   `claude/ninja-adventures-game-3oyz5m` if that's not your repo's default.
5. Deploy. Every future push to this branch re-exports the build and
   Vercel redeploys automatically — no tokens or secrets change hands.

I don't have Vercel access myself (no account, no API/CLI), which is why
this is a one-time manual step on your side rather than something I can do
end-to-end. I also don't have the Godot editor, so **I have not verified the
Actions workflow actually succeeds** — check the Actions tab after this
lands, and if the export step fails, paste me the log and I'll fix it.

If the game loads but shows a blank canvas or a WASM error in the browser
console, the most likely culprits are: the export step didn't actually run
(check Actions), or the browser blocked `.wasm` due to a wrong MIME type
(`build/web/vercel.json` sets one explicitly, but I couldn't verify Vercel
honors it without a live deploy to test against).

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
6. **The renderer is forced to `gl_compatibility`** (project.godot
   `[rendering]`) rather than Godot 4's default Forward+. Forward+ isn't
   supported on the Web export target at all, so this was required once a
   browser build entered scope — it's also the lighter-weight renderer,
   which suits this project's flat vector art fine.
7. **The Web export workflow (`.github/workflows/deploy-web.yml`) is
   unverified.** I don't have the Godot editor or network access to
   godotengine.org/GitHub release binaries in the environment I authored
   this from, so I could not run the export myself even once. The workflow
   is written from the current, documented CLI/Action contracts (verified
   via web search, not execution) — check the Actions tab after this lands.

Everything else — the autoload set, the data-driven mission system, the
shared `FlightController` for player/AI, the `StateMachine` + steering-based
enemy AI, the chase camera with zoom/look-ahead, the `EventBus`-only HUD —
is implemented as specified, following the suggested §17 build order.
