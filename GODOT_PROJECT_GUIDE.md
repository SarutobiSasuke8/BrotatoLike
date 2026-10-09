# GODOT_PROJECT_GUIDE.md
**Master Specification for LLM-Assisted Godot 4.6 Game Development**

Any LLM (Claude, GPT-4o, Grok, Cursor, etc.) that has access to this project will read this file and follow it exactly when generating, fixing, or expanding code.

---

## 1. Project Overview & Game Concept

**Game Title:** BrotatoLike  
**Genre:** Top-Down Arena Survivor / Roguelite  
**Target Platform:** Desktop + Web (HTML5) export ready  
**Art Style:** Pixel art (sprites in assets/sprites/)  
**Core Loop:** Survive waves of enemies in an arena → visit shop between waves → upgrade weapons/stats → repeat until death or victory  
**Unique Mechanic:** Multi-weapon loadout with synergistic stat scaling (damage, speed, range, harvesting, etc.)

**Full Game Concept:**  
A Brotato-inspired top-down arena survival game. The player selects a character with a unique stat profile, then survives increasingly difficult waves of enemies. Between waves, a shop offers weapons, items, and stat upgrades purchased with gold dropped by enemies. Weapons auto-fire at the nearest enemy. The run ends on death or after a set number of waves. Replayability comes from character variety, weapon synergies, and randomised shop pools.

---

## 2. Technical Specifications (Godot 4.6)

- **Engine Version:** Godot 4.6 (stable)
- **Scripting Language:** GDScript only (fully typed)
- **Renderer:** GL Compatibility
- **Project Resolution:** 1152×648 (windowed + fullscreen support)
- **Physics:** 2D, gravity = 0 (top-down — no falling)
- **Input:** Full Input Map defined in Project Settings
- **Autoloads:** Always used for global systems
- **Version Control:** `.gitignore` excludes `*.import`, `export_presets.cfg`, `.godot/`

**project.godot — Current Values:**

```ini
[display]
window/size/viewport_width = 1152
window/size/viewport_height = 648
window/stretch/mode = "canvas_items"
window/stretch/aspect = "expand"

[rendering]
renderer/rendering_method = "gl_compatibility"

[physics]
2d/default_gravity = 0
```

---

## 3. Folder Structure

```
/
├── project.godot
├── GODOT_PROJECT_GUIDE.md       ← This file
├── CLAUDE.md                    ← Claude Code project config
├── AGENTS.md                    ← AI agent guidance
├── README.md
├── ROADMAP.md
├── TODO.md
├── TASKS.md
├── .gitignore
│
├── assets/
│   ├── sounds/                  # SFX (shoot, hit, death, pickup)
│   └── sprites/                 # Sprite sheets and textures
│
├── scenes/
│   ├── game/
│   │   ├── Game.tscn            # ← Main arena scene (exists)
│   │   └── Game.gd
│   ├── player/
│   │   ├── Player.tscn          # ← (exists)
│   │   └── Player.gd
│   ├── enemies/
│   │   ├── Enemy.tscn           # ← Base enemy (exists)
│   │   └── Enemy.gd
│   ├── weapons/
│   │   ├── Weapon.tscn          # ← Auto-fire weapon (exists)
│   │   ├── Weapon.gd
│   │   ├── Bullet.tscn          # ← (exists)
│   │   └── Bullet.gd
│   ├── ui/
│   │   ├── main_menu.tscn       # (planned)
│   │   ├── character_select.tscn
│   │   ├── hud.tscn
│   │   ├── shop.tscn
│   │   ├── pause_menu.tscn
│   │   ├── game_over.tscn
│   │   └── win_screen.tscn
│   └── props/                   # Arena props, pickups, obstacles
│
└── scripts/
    ├── GameState.gd             # ← Autoload singleton (exists)
    ├── autoload/                # Future autoloads go here
    ├── components/              # Reusable: HealthComponent.gd, etc.
    ├── enemies/
    ├── weapons/
    ├── ui/
    └── utils/
```

---

## 4. Coding Standards (Strict)

- Use **fully typed GDScript** (`-> void`, `-> int`, `-> float`, etc.)
- Every script must `extend` an appropriate base node (`CharacterBody2D`, `Area2D`, `Node`, etc.)
- Use `@export` for all editor-tweakable variables
- Use **signals** for cross-node communication — never `get_parent()` chains
- Naming: `snake_case` for variables/functions, `PascalCase` for classes and scene file names
- Every reusable script must declare `class_name`
- Use `const` for fixed values — no magic numbers
- Use `enum` for all state machines
- Comments: `# TODO:`, `# NOTE:`, section headers every 20–30 lines

**Standard Script Header:**

```gdscript
class_name Player
extends CharacterBody2D

## Top-down player controller.
## Handles movement, weapon management, stat scaling, and damage reception.

@export var move_speed: float = 200.0
@export var max_health: int = 100

signal health_changed(new_health: int)
signal player_died()
```

---

## 5. Key Scenes & Responsibilities

| Scene | Status | Responsibility |
|---|---|---|
| `scenes/game/Game.tscn` | ✅ Exists | Root arena scene — wave spawning, shop, HUD, game-over |
| `scenes/player/Player.tscn` | ✅ Exists | Movement, weapon slot, health, damage flash |
| `scenes/enemies/Enemy.tscn` | ✅ Exists | 3 types (normal/speeder/tank), wave scaling, drop loot |
| `scenes/weapons/Weapon.tscn` | ✅ Exists | Auto-targets nearest enemy, fires Bullet |
| `scenes/weapons/Bullet.tscn` | ✅ Exists | Projectile, deals damage, 3s lifetime |
| `scripts/ui/HUD.gd` | ✅ Exists | Health, wave, gold, timer, level, kills, XP bar (procedural `_build()`, instanced by Game.gd) |
| `scripts/ui/Shop.gd` | ✅ Exists | Between-wave upgrade shop (procedural, emits `shop_closed`) |
| `scenes/ui/MainMenu.tscn` | ✅ Exists | Play / Settings / Run History / Quit — project main scene |
| `scenes/ui/CharacterSelect.tscn` | ✅ Exists | Pre-run character picker (stats + starting weapon) |
| `scripts/ui/PauseMenu.gd` | ✅ Exists | Escape toggles; Resume / Settings / Quit to menu |
| `scripts/ui/WinScreen.gd` | ✅ Exists | Victory screen with run summary, records run |
| `scripts/ui/GameOver.gd` | ✅ Exists | Death screen with run summary, records run |
| `scripts/ui/RunHistory.gd` | ✅ Exists | Past-run list from SaveSystem, opened from main menu |

NOTE: UI screens deliberately use procedural `_build()` construction (instanced via
`ClassName.new()`) instead of standalone `.tscn` files — keep new UI consistent with that.

---

## 6. Autoloads (Singletons)

| Singleton | File | Status | Purpose |
|---|---|---|---|
| `GameState` | `scripts/GameState.gd` | ✅ Exists | Run data: stats, gold, XP, kills, wave, characters, upgrade pool |
| `AudioManager` | `scripts/autoload/AudioManager.gd` | ✅ Exists | SFX pool + music playback, graceful missing-file handling |
| `SaveSystem` | `scripts/autoload/SaveSystem.gd` | ✅ Exists | JSON save/load (`user://save.json`), run history, settings |
| `WaveManager` | `scripts/autoload/WaveManager.gd` | ⏳ Planned | Wave definitions, spawning, signals (currently inline in Game.gd) |

**GameState.gd — Current API:**
```gdscript
# Properties
wave: int          # current wave number
gold: int          # player currency
xp: int            # current XP
player_level: int
stats: Dictionary  # max_health, speed, damage, fire_rate, bullet_speed, armor, xp_mult, gold_mult

# Methods
apply_upgrade(upgrade: Dictionary) -> void
add_xp(amount: int) -> void
add_gold(amount: int) -> void
reset() -> void

# Signals
signal health_changed
signal gold_changed
signal xp_changed
```

---

## 7. Core Systems — Build Status

- [x] Player movement (top-down, 8-directional)
- [x] Enemy AI — seek player, contact damage, 3 types with wave scaling
- [x] Wave spawner — escalating difficulty, enemy pools
- [x] Gold + XP drop and pickup system
- [x] Shop — randomised upgrade pool, purchase logic (`scripts/ui/Shop.gd`)
- [x] HUD — health, wave, gold, timer, level, kills, XP bar (`scripts/ui/HUD.gd`)
- [x] Game Over screen (`scripts/ui/GameOver.gd`)
- [x] Stat sheet — speed, max_health, damage, fire_rate, bullet_speed, armor
- [x] Character select screen (3 characters with stat biases + starting weapons)
- [x] Pause menu (Escape; disabled once the run ends)
- [x] Win screen (survive 20 waves)
- [x] Main menu (Play / Settings / Run History / Quit)
- [x] Multiple weapon types (Pistol, Shotgun, SMG — assigned per character)
- [x] Save/load system (settings + run history)
- [x] AudioManager + SFX (placeholder WAVs from `tools/generate_audio.py`)
- [x] Screen shake + hit-stop feedback
- [x] Particle effects (enemy death burst)
- [x] Kill counter (HUD, end screens, run history)
- [x] Run history screen (from main menu)
- [ ] Sprite assets (currently all drawn with _draw())
- [ ] Weapon slots (multiple weapons simultaneously)
- [ ] Weapons/items in the shop
- [ ] Ranged enemy type

---

## 8. Enemy Design Pattern

All enemies use a type enum and wave-based stat scaling:

```gdscript
class_name BaseEnemy
extends CharacterBody2D

enum Type { NORMAL, SPEEDER, TANK }

@export var move_speed: float = 80.0
@export var gold_drop: int = 1

signal died(position: Vector2, gold: int)

func setup_type(type: Type, wave: int) -> void:
    # Scale HP and damage by wave
    pass

func _physics_process(delta: float) -> void:
    # Move toward player
    pass
```

---

## 9. Weapon Design Pattern

Weapons auto-fire at the nearest enemy:

```gdscript
class_name BaseWeapon
extends Node2D

@export var damage: float = 10.0
@export var attack_speed: float = 1.0   # attacks per second
@export var range_radius: float = 200.0

var _cooldown: float = 0.0

func _process(delta: float) -> void:
    _cooldown -= delta
    if _cooldown <= 0.0:
        var target := _find_nearest_enemy()
        if target:
            _fire(target)
            _cooldown = 1.0 / attack_speed
```

---

## 10. Implementation Order

Steps already completed are marked. Continue from the first unchecked item.

- [x] Project settings + folder structure
- [x] GameState.gd autoload
- [x] Player scene — movement, health, damage flash
- [x] Enemy scene — AI, 3 types, wave scaling, loot drops
- [x] Game arena — player + enemy spawn
- [x] Weapon + Bullet scenes — auto-fire, damage
- [x] Gold/XP pickup system
- [x] Wave spawner with difficulty escalation
- [x] Shop — upgrade pool, purchase UI
- [x] HUD — health, gold, wave, timer, kills, XP
- [x] Game Over screen
- [x] Extract HUD and Shop out of Game.gd (procedural classes in `scripts/ui/`)
- [x] Main menu scene
- [x] Character select + stat profiles + starting weapons
- [x] Pause menu
- [x] Win screen (wave cap reached)
- [x] AudioManager + SFX on every major action
- [x] SaveSystem — settings persistence + run history
- [x] Multiple weapon types (Pistol / Shotgun / SMG)
- [x] Additional enemy types (Brute stat variant, Charger state machine)
- [x] Screen shake + hit-stop
- [x] Particle effects (death burst)
- [x] Input map (WASD + arrows)
- [x] Run history screen
- [ ] Weapon slots (hold multiple weapons; shop sells weapons)
- [ ] Ranged enemy type
- [ ] More characters (10+ goal)
- [ ] Sprite assets (replace _draw() placeholder rendering)
- [ ] Web export test

---

## 11. Using This Guide with an LLM

Start every message with:

> "Follow GODOT_PROJECT_GUIDE.md exactly. Current task: [your request]"

Example prompts:
- "Extract the HUD from Game.gd into a standalone scenes/ui/hud.tscn"
- "Implement the character select screen"
- "Add a pause menu with resume, settings, and quit"
- "Create an AudioManager autoload with play_sfx and play_music"
- "Add a new enemy type: fast, low-health charger"
- "Implement the SaveSystem autoload"

The LLM will stay consistent with this blueprint across all sessions.

---

**Current status: v0.2 foundations + v0.3 audio/feel complete. Next priority: weapon slots + shop weapon offers (v0.4), then sprite art pass (v0.5).**
