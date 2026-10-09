# Session log — 2026-05-15

## Goal
Complete every autonomous task with no further input — content additions, polish, and persistence layer.

## What changed

### Bug fix
- `Player.gd` now emits `health_changed`/`gold_changed`/`xp_changed` in `_ready()` so the HUD reflects the chosen character's real `max_health` instead of always reading `100/100`.

### New autoload — `SaveSystem`
- `scripts/autoload/SaveSystem.gd` — persists settings (sfx volume, music volume, fullscreen) and run history to `user://save.json`. History capped at 50 entries.
- Registered in `project.godot` after `AudioManager` so volume sync works during init.

### New content
- **Shotgun** (`scenes/weapons/Shotgun.gd` + `.tscn`) — 5 pellets, 35° spread, 0.45× fire rate, 0.65× damage per pellet. Standalone scene; not yet wired into a starting-weapon selector.
- **Charger** (`scenes/enemies/Charger.gd` + `.tscn`) — state machine: APPROACH → WINDUP (locked aim, yellow tell line) → CHARGE (480 px/s) → RECOVER. 1.5× contact damage during the dash. Self-contained `CharacterBody2D`.
- **Brute** — added as a stat variant inside `Enemy.gd` (160 HP, 35 dmg, 12 gold, slow).

### Feel polish
- `scripts/ShakeCamera.gd` — trauma model (offset + small rotation, quadratic falloff). Added to `Game.tscn` at viewport center.
- `Player.take_damage` calls `cam.shake(0.55)` via group lookup `shake_camera`.
- Enemy death now triggers a brief hit-stop (`Engine.time_scale = 0.15` for 60 ms real-time, ignoring scale on the timer). Guarded so simultaneous kills don't compound into a long freeze.
- `CPUParticles2D` burst on enemy death, colored to the enemy body color.

### Flow / UX
- `project.godot` main scene → `scenes/ui/MainMenu.tscn`. Game flow is now Menu → Character Select → Arena → Shop/Death/Win.
- `scripts/ui/Settings.gd` — sliders for SFX/music + fullscreen checkbox, wired to `SaveSystem` setters.
- Settings button added to `MainMenu.gd` and `PauseMenu.gd`.
- `WinScreen` and `GameOver` now call `SaveSystem.append_run({outcome, wave, level, gold, character})`.

### Spawn rebalance (`Game.gd`)
- Charger unlocks at wave 3 (12% roll, separate scene).
- Brute unlocks at wave 5 (20% roll inside the Enemy pool).

## What I deliberately did not do
- Sprite assets — no art direction yet.
- HealthComponent extraction — refactor with no behavior change; current code is clean.
- Standalone `.tscn` files for HUD/Shop/PauseMenu/etc. — the procedural `_build()` pattern is consistent across all UI and works fine.

## Notes for next session
- Shotgun exists but isn't selectable. Either: shop drop, character-specific starting weapon, or weapon-slot system (ROADMAP v0.4).
- Camera shake operates in world space. `Player.gd` clamps against `get_viewport_rect()` which shifts slightly with the camera — visually fine, but worth a `WorldArea` constant if shake intensity is ever cranked up.
- Hit-stop guard uses `Engine.time_scale` itself as the lock. If anything else ever tweaks time_scale (slowmo powerups?) this guard needs revisiting.
