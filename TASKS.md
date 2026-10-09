# TASKS

Granular technical tasks. More detailed than TODO.md — use this when prompting an AI or breaking work into dev sessions.

Everything from the previous version of this file (UI extraction, menus, AudioManager,
SaveSystem, Shotgun, Charger, Brute, shake/hit-stop/particles) is **done** — see
ROADMAP.md and the session logs. These are the next-milestone tasks (v0.4 Content).

---

## Weapon-Slot System (the big one)

### WeaponManager on Player
- New `scripts/components/WeaponManager.gd` (`class_name WeaponManager`, extends Node2D)
- Holds up to `MAX_SLOTS := 6` weapon children, arranged in a ring around the player
- API: `add_weapon(key: String) -> bool` (false when full), `get_weapon_keys() -> Array[String]`
- Player instantiates it in `_ready()` and seeds it with the character's starting weapon
- Keep per-weapon logic inside the weapon scripts — the manager only owns slots/positions

### Weapon registry
- Move the `WEAPON_SCENES` dictionary out of `Player.gd` into `GameState` (or a new
  `scripts/WeaponDB.gd`) so the shop can offer weapons by key
- Each entry: scene, display name, price, short description

### Shop weapon offers
- `Shop._build()` — mix 1 weapon offer into the 3 upgrade offers when slots are free
- Buying calls `weapon_manager.add_weapon(key)` via the player reference the shop already has
- Show "Slots: n/6" in the shop header

## New Content

### Ranged enemy: Spitter
- `scenes/enemies/Spitter.tscn` + `.gd` — keeps ~250px distance, lobs a slow projectile
  every 2s (reuse Bullet.gd with a `target_group` parameter, or a new EnemyBullet.gd)
- Unlocks at wave 7, low HP, distinct color
- Player projectiles must NOT collide with enemy projectiles

### More characters (target 6)
- Add to `GameState.CHARACTERS` (existing dict shape: name, desc, tags, color,
  stat_overrides, weapon, weapon_name)
- Ideas: Sniper (↑ bullet_speed/damage, ↓ fire_rate), Merchant (↑↑ gold_mult, ↓ damage),
  Scholar (↑↑ xp_mult, ↓ max_health)

### Shop reroll
- Button in Shop: cost = 2 + wave, refreshes the 3 offers, cost doubles per reroll in
  the same visit

## Polish / Fixes

### XP orbs
- Enemies drop an orb (Area2D, `_draw()` circle) that drifts toward the player and
  grants XP on contact, instead of instant XP on kill

### Difficulty curve
- Review `Enemy.setup_type` scaling (`1.0 + wave * 0.15` HP) past wave 10 — consider
  exponential HP after wave 12 and a spawn-interval floor below 0.3s

### Audio
- Replace `tools/generate_audio.py` placeholders with real assets (same filenames in
  `assets/sounds/` — no code changes needed)
