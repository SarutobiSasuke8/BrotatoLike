# BrotatoLike

A Brotato-inspired top-down arena survivor built in Godot 4.6.

Survive waves of enemies. Collect gold and XP. Buy upgrades between waves. Die eventually.

---

## Status

**Prototype — core loop playable.**

The core loop is complete: spawn → fight → shop → repeat, with a main menu, character select (each character has a starting weapon), pause, settings, game-over and win screens, run history, a local save system and generated sound effects. Still missing: real art assets (enemies, player and weapons are placeholder shapes) and a human-verified balance pass.

See [ROADMAP.md](ROADMAP.md) for what's planned. See [TODO.md](TODO.md) for what's next.

---

## How to Run

1. Install [Godot 4.6](https://godotengine.org/download/)
2. Open Godot and import `project.godot` from this folder
3. Press **F5** to run

The game starts directly in the arena. No main menu yet.

---

## How to Play

- **Move:** Arrow keys or WASD
- **Weapons:** Auto-fire at the nearest enemy — no input needed
- **Survive** the wave timer (60 seconds per wave)
- **Shop:** Appears between waves — spend gold on stat upgrades
- **Death:** Any enemy contact drains health. Zero health = game over.

---

## Project Structure

```
scenes/game/      — Arena, wave spawning, shop, HUD (all in Game.gd for now)
scenes/player/    — Player controller
scenes/enemies/   — Enemy types (normal, speeder, tank)
scenes/weapons/   — Weapon + Bullet
scripts/          — GameState autoload (global run data)
assets/sounds/    — SFX (empty — placeholder)
assets/sprites/   — Sprites (empty — placeholder, using _draw() for now)
```

---

## For AI Assistants

Read [GODOT_PROJECT_GUIDE.md](GODOT_PROJECT_GUIDE.md) and [AGENTS.md](AGENTS.md) before touching any code.

---

## Tech

- **Engine:** Godot 4.6
- **Language:** GDScript (fully typed)
- **Renderer:** GL Compatibility
- **Resolution:** 1152×648

## Licence

MIT. See [LICENSE](./LICENSE).
