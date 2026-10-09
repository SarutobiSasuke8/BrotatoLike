# ROADMAP

## v0.1 — Prototype ✅

Core gameplay loop is playable end-to-end.

- [x] Player movement (8-directional)
- [x] Auto-fire weapon targeting nearest enemy
- [x] 3 enemy types (normal, speeder, tank) with wave scaling
- [x] Wave spawner with escalating difficulty
- [x] Gold + XP drops and pickups
- [x] Shop with randomised upgrade pool
- [x] HUD (health, gold, wave, XP bar, timer)
- [x] Game Over screen
- [x] GameState singleton (stats, gold, XP, upgrades)

---

## v0.2 — Foundations ✅

Clean architecture and complete game flow.

- [x] HUD extracted out of Game.gd (`scripts/ui/HUD.gd`, procedural)
- [x] Shop extracted out of Game.gd (`scripts/ui/Shop.gd`, procedural)
- [x] Main menu
- [x] Character select (3 characters, each with unique stat bias + starting weapon)
- [x] Pause menu
- [x] Win screen
- [x] Full scene flow: Menu → Select → Arena → Shop → Win/Death → Menu

---

## v0.3 — Audio & Feel ✅

The game should feel good to play.

- [x] AudioManager autoload
- [x] SFX: shoot, hit, enemy death, player damage, pickup, level-up, shop buy (placeholder WAVs via `tools/generate_audio.py`)
- [x] Background music (arena loop, menu)
- [x] Screen shake on damage taken
- [x] Hit-stop on kill
- [x] Particle effects: death burst
- [ ] XP orb trail, level-up flash

---

## v0.4 — Content (current)

More stuff to discover and synergise.

- [x] 3 weapon types (Pistol, Shotgun, SMG — per-character starting weapons)
- [x] 5 enemy types (normal, speeder, tank, brute, charger)
- [ ] More weapon types (sniper, flamethrower, etc.)
- [ ] Multiple weapon slots (up to 6 simultaneously)
- [ ] Weapons purchasable in the shop
- [ ] Item system — passive upgrades separate from stat boosts
- [ ] 10+ character options

---

## v0.5 — Art Pass

Replace placeholder rendering with real assets.

- [ ] Player sprite sheet (idle + walk, 4 directions)
- [ ] Enemy sprites (one per type)
- [ ] Bullet sprites
- [ ] Arena tileset / background
- [ ] UI skin / polish

---

## v0.6 — Systems

Late-game depth and persistence.

- [x] SaveSystem — settings persistence + run history
- [x] Run history screen (past runs, stats, records)
- [ ] Unlockable characters / weapons
- [ ] Wave cap and difficulty curve tuning

---

## v1.0 — Release

- [ ] Web export (HTML5, itch.io ready)
- [ ] Desktop export (Windows / Linux)
- [x] Settings screen (volume, fullscreen)
- [ ] Credits screen
- [ ] Final balance pass
