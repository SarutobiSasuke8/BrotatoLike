# CLAUDE.md
**Claude Code project configuration for BrotatoLike**

The full master specification is in [GODOT_PROJECT_GUIDE.md](GODOT_PROJECT_GUIDE.md). Read it before generating any code.

---

## Quick Facts

| Property | Value |
|---|---|
| Engine | Godot 4.6 |
| Language | GDScript (fully typed only) |
| Renderer | GL Compatibility |
| Resolution | 1152×648 |
| Physics | 2D, gravity = 0 (top-down) |
| Main scene | `scenes/ui/MainMenu.tscn` |
| Global state | `scripts/GameState.gd` (autoload) |

---

## What Already Exists

All core gameplay AND the full UI/meta flow are functional. Do not rewrite working systems — extend them.

| File | What it does |
|---|---|
| `scripts/GameState.gd` | Run state: stats dict, gold, XP, kills, wave, characters, upgrade pool, signals |
| `scenes/game/Game.gd` | Wave spawning, run flow (shop / win / death), arena background |
| `scenes/player/Player.gd` | 8-dir movement (WASD + arrows), health, damage flash, instantiates the character's starting weapon |
| `scenes/enemies/Enemy.gd` | 4 stat variants (normal/speeder/tank/brute), wave scaling, loot, death particles, hit-stop |
| `scenes/enemies/Charger.gd` | State-machine enemy: approach → wind-up (telegraph) → dash → recover |
| `scenes/weapons/Weapon.gd` | Pistol — auto-targets nearest enemy, fires bullets |
| `scenes/weapons/Shotgun.gd` | 5-pellet spread, slower fire, lower damage per pellet |
| `scenes/weapons/SMG.gd` | Rapid fire, low damage, slight spray |
| `scenes/weapons/Bullet.gd` | Projectile, 3s lifetime, deals damage on hit |
| `scripts/ShakeCamera.gd` | Trauma-based screen shake (group `shake_camera`) |
| `scripts/autoload/AudioManager.gd` | SFX pool + music, loads `assets/sounds/{key}.wav/.ogg/.mp3`, missing files skip silently |
| `scripts/autoload/SaveSystem.gd` | `user://save.json` — settings + run history (capped at 50) |
| `scripts/ui/*.gd` | HUD, Shop, MainMenu, CharacterSelect, PauseMenu, Settings, GameOver, WinScreen, RunHistory — all procedural `_build()` UI |
| `assets/sounds/*.wav` | Procedural placeholder SFX + music (regenerate via `py tools/generate_audio.py`) |

Scene flow: MainMenu → CharacterSelect → Game → (Shop between waves) → WinScreen/GameOver → back.

---

## What's Missing (Priority Order)

1. Sprite assets — everything is still drawn with `_draw()` (v0.5 art pass)
2. Multiple weapon slots (player holds one weapon; Brotato allows 6)
3. Weapons/items purchasable in the shop (shop only sells stat upgrades)
4. More characters (3 exist; roadmap wants 10+)
5. Ranged enemy type (all enemies are melee)
6. Unlockable characters/weapons tied to run history
7. Web export test (HTML5)

---

## Coding Rules

- Fully typed GDScript — every variable, parameter, and return type annotated
- Signals for all cross-node communication (no `get_parent()`)
- `@export` on every editor-tweakable value
- `class_name` on every reusable script
- `snake_case` variables/functions, `PascalCase` class names and scene names
- No magic numbers — use `const` or `@export`
- `enum` for state machines

---

## GameState.gd API (do not break this)

```gdscript
# Stats dict keys: max_health, speed, damage, fire_rate, bullet_speed, armor, xp_mult, gold_mult
GameState.stats: Dictionary
GameState.wave: int
GameState.gold: int
GameState.xp: int
GameState.player_level: int
GameState.kills: int
GameState.selected_character: Dictionary  # entry from GameState.CHARACTERS
GameState.CHARACTERS: Array   # name, desc, tags, color, stat_overrides, weapon, weapon_name
GameState.UPGRADES: Array     # label, stat, value, cost

GameState.select_character(character: Dictionary) -> void
GameState.apply_upgrade(upgrade: Dictionary) -> void
GameState.add_xp(amount: int) -> void
GameState.add_gold(amount: int) -> void
GameState.add_kill() -> void
GameState.reset() -> void

# Signals
GameState.health_changed(current: int, maximum: int)
GameState.gold_changed(amount: int)
GameState.xp_changed(current: int, next_level: int)
GameState.kills_changed(total: int)
```

---

## Common Tasks

**Run the game:** Open Godot 4.6, load `project.godot`, press F5  
**Main scene:** `scenes/ui/MainMenu.tscn` (arena is `scenes/game/Game.tscn`)  
**Add an autoload:** Project → Project Settings → Autoload  
**Regenerate placeholder audio:** `py tools/generate_audio.py`  
**Web export:** Project → Export → HTML5 (requires export templates)
