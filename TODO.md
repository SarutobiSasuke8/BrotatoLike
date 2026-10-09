# TODO

Immediate next actions. Ordered by priority.

---

## Now

- [ ] Weapon-slot system — player holds up to 6 weapons; weapons offered in the shop
- [ ] Ranged enemy type (keeps distance, fires projectiles at the player)
- [ ] More characters (target 6+, each with a distinct stat bias + starting weapon)

## Next

- [ ] Item system — passive effects separate from flat stat upgrades
- [ ] Shop reroll button (spend gold to refresh offers)
- [ ] XP pickup orbs that drift toward the player (currently XP is granted instantly on kill)
- [ ] Difficulty curve pass — wave 10+ currently scales linearly; review HP/damage multipliers

## Soon

- [ ] Replace placeholder `tools/generate_audio.py` WAVs with real SFX/music
- [ ] Replace all `_draw()` placeholder art with sprites (v0.5 art pass)
- [ ] Unlockable characters/weapons driven by run history
- [ ] Web export and HTML5 build test

## Done (recent)

- [x] WASD + arrow movement via proper input map (`move_*` actions)
- [x] Per-character starting weapons: Brawler→Shotgun, Runner→SMG, Tank→Pistol
- [x] SMG weapon (rapid fire, low damage, spray)
- [x] Kill counter — HUD, end screens, run history
- [x] Run History screen on main menu (best wave, wins, per-run rows)
- [x] Placeholder SFX + menu/arena music generated and hooked up
- [x] Death-screen bug fixed (player no longer re-dies → duplicate Game Over / save entries)
- [x] Pause "Quit Run" now returns to the main menu (was restarting the run)
- [x] Pause disabled after win/death; Escape in Settings no longer un-pauses underneath
- [x] Win screen wave count off-by-one fixed
- [x] `SaveSystem.gd` autoload — persist settings and run history
- [x] `AudioManager.gd` autoload + SFX hooks on every major action
- [x] Screen shake, hit-stop, death particles
- [x] Full UI flow: Menu → Select → Arena → Shop → Win/Death → Menu
- [x] Settings screen (volume sliders, fullscreen)
