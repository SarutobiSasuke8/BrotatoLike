# AGENTS.md
**AI Agent Guidance for BrotatoLike**

This file is for any AI agent (Claude, GPT-4o, Grok, Cursor, Copilot, etc.) working on this project.

---

## Start Here

Read [GODOT_PROJECT_GUIDE.md](GODOT_PROJECT_GUIDE.md) first. It is the authoritative spec — architecture, coding standards, scene responsibilities, and build status are all defined there. Do not contradict it.

Also read [CLAUDE.md](CLAUDE.md) for a quick-reference summary of the current project state.

---

## Project Status at a Glance

**Working:** Full game loop and meta flow — menu, character select (3 characters with starting weapons), arena with 5 enemy types, 3 weapon types (Pistol/Shotgun/SMG), shop, pause, settings, win/death screens, run history. AudioManager (placeholder SFX + music in `assets/sounds/`), SaveSystem (`user://save.json`), screen shake, hit-stop, death particles, kill tracking. Input: WASD + arrows.

**Not built yet:** Weapon-slot system (one weapon per run), weapons/items in the shop, ranged enemies, unlockables, sprite assets, web export.

**Art:** All visuals are currently drawn procedurally with `_draw()` — circles and arcs. No imported sprites yet. Audio is procedurally generated placeholder (`py tools/generate_audio.py`).

---

## Rules for All Agents

1. **Read before writing.** Always read the target file(s) before modifying them.
2. **Extend, don't rewrite.** The core loop works. Build on top of it.
3. **Match the existing style.** Fully typed GDScript, signals for communication, `@export` for tweakables. See Section 4 of the guide.
4. **Use `GameState` for all run data.** Do not store wave/gold/health state anywhere else.
5. **One scene, one responsibility.** If a scene is getting large, split it — don't consolidate.
6. **No magic numbers.** Use `const` or `@export`.
7. **Test the happy path.** After generating code, trace through the logic mentally for the common case.

---

## Key Files to Know

| File | Role |
|---|---|
| `scripts/GameState.gd` | Single source of truth for all run state |
| `scenes/game/Game.gd` | Wave spawning + run flow (shop/win/death) |
| `scenes/player/Player.gd` | Player controller, instantiates starting weapon |
| `scenes/enemies/Enemy.gd` | Enemy base — normal/speeder/tank/brute stat variants |
| `scenes/enemies/Charger.gd` | Dash enemy with wind-up state machine |
| `scenes/weapons/Weapon.gd` | Pistol auto-fire logic (Shotgun.gd / SMG.gd variants alongside) |
| `scenes/weapons/Bullet.gd` | Projectile |
| `scripts/ui/*.gd` | All UI screens — procedural `_build()`, instanced via `ClassName.new()` |
| `scripts/autoload/` | AudioManager, SaveSystem |

---

## How to Prompt Effectively

Always start with:

> "Follow GODOT_PROJECT_GUIDE.md exactly. Current task: [your request]"

Good prompt patterns:
- "Extract the HUD from `scenes/game/Game.gd` into a standalone `scenes/ui/hud.tscn` scene"
- "Add a pause menu that pauses `get_tree()` and shows resume / quit buttons"
- "Create a new enemy type called Charger: fast, low HP, deals high contact damage"
- "Implement `AudioManager.gd` as an autoload with `play_sfx(key: String)` and `play_music(key: String)`"

---

## What Not to Do

- Do not change `GameState.gd`'s public API without updating all callers
- Do not introduce `get_parent()` — use signals
- Do not add C# scripts
- Do not import assets to paths outside `assets/`
- Do not hardcode resolution — use `get_viewport_rect()` or design for 1152×648 with stretch
