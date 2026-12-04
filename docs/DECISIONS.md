# Decision Log

Approved design and technical decisions. Newest last. Any change to an entry must be discussed and logged as a new entry that supersedes it.

| # | Date | Area | Decision |
|---|---|---|---|
| D01 | 2026-11-21 | Engine | Godot 4.7, GDScript, **Forward+** renderer (needed for 2D HDR/glow and layered depth). |
| D02 | 2026-11-21 | Language | All code, identifiers, comments and commits in **English**. In-game text localized **ES/EN** via translation keys. |
| D03 | 2026-11-21 | Perspective | **Side-view 2D with gravity** (Cuphead-like). Art direction inspired by Cult of the Lamb; depth via parallax layers, foreground, 2D lighting and atmosphere (Silksong-like). |
| D04 | 2026-11-21 | Controls | **One button per action**; direction only aims/orients. Space: jump/double jump · Shift: dodge · N: dash · K: short · L: medium · I: long. Gamepad mapping centralized; **key remapping in MVP**. |
| D05 | 2026-11-21 | Aiming | Cuphead-style: **W aims up, S crouches / aims diagonally down**, attacks usable while moving and airborne. |
| D06 | 2026-11-21 | Input | Input buffer (~100 ms) + coyote time; explicit priority rules so no action swallows another. |
| D07 | 2026-11-21 | Dash vs dodge | **Dodge:** short, longer i-frames, usable in air, triggers perfect-dodge effects. **Dash:** long, few i-frames, repositioning. All values tunable. |
| D08 | 2026-11-21 | Perfect dodge | A dodge is "perfect" when an enemy hitbox overlaps AVI during dodge i-frames. Triggers SURGE passive. |
| D09 | 2026-11-21 | Attack slots | **Typed slots:** short / medium / long, one button each. Player equips **1–3 attacks** (empty slot = inactive button). Default: all 3. |
| D10 | 2026-11-21 | Passives | Player equips **1–3 passives** freely (no category restriction). Default: all 3. |
| D11 | 2026-11-21 | Content | Start: 3 attacks + 3 passives. Each main boss unlocks 1 attack + 1 passive → **6 + 6**. BUG unlocks double jump (separate movement ability, not a passive slot). |
| D12 | 2026-11-21 | Ability names | Same names in ES and EN (single voice-over take). See table below. |
| D13 | 2026-11-21 | Boss phases | **First fight: phases 1–2. Rematch: phases 1–3** (phase 3 = abstract true form). |
| D14 | 2026-11-21 | Fight length | Target **3–4 min** first fight, **4–5 min** rematch (tunable). |
| D15 | 2026-11-21 | Retry | **Instant retry** (Cuphead-style). Defeat screen shows progress reached. |
| D16 | 2026-11-21 | BUG unlock | Defeat **each of the 3 main bosses at least 2 times**. |
| D17 | 2026-11-21 | Art pipeline | **Cutout animation in Godot** (Skeleton2D/AnimationPlayer) from separated parts generated with Gemini. Passive visuals are **attachments** on anchor points. AVI's binary body is a **shader**. |
| D18 | 2026-11-21 | Intro | Built **in Godot** from still illustrations + camera moves + screen-dive shader (no AI video). |
| D19 | 2026-11-21 | Voice | Ability shouts recorded by the author. |
| D20 | 2026-11-21 | Resolution | Base **1920×1080**, stretch `canvas_items`, aspect `expand`. Target 60 FPS. |
| D21 | 2026-11-21 | Camera | Fixed single-screen arenas with screen shake (pending confirmation per arena). |
| D22 | 2026-11-21 | Saves | **3 save slots**, each individually deletable. Versioned JSON in `user://`. |
| D23 | 2026-11-21 | Git | `main` + feature branches per deliverable; Conventional Commits; tags per stage. |
| D24 | 2026-11-21 | License | Code **MIT**; assets all rights reserved; AI use disclosed in README. |
| D25 | 2026-11-25 | Minions | Minions are small red-code flying insects ("glitch bugs") that **wander at random** inside the arena and deal **small contact damage**. Spawned by boss patterns and optional ambient waves, capped by `max_alive`, always telegraphed, despawned on phase change. They don't chase AVI. HONEYPOT lures them. Details in ARCHITECTURE.md. |
| D26 | 2026-11-26 | Crouch | `look_down` (S) **on the ground crouches**: lower hurtbox, AVI stops moving, attacks are still allowed. **Airborne** it does not crouch; it only affects aiming (scheme pending, see open questions). |
| D27 | 2026-11-26 | Aiming | **Hybrid aiming by range.** Short attacks are not aimed: they hit forward, up (W) or down while airborne (S). Medium and long attacks use **free aim**: mouse on keyboard+mouse, right stick on gamepad, and **8-way digital aim + aim lock** on keyboard-only. The aim source follows the last device used. With free aim AVI faces the aim direction and backpedals when moving away from it. Supersedes the aiming part of D05. |
| D28 | 2026-11-30 | Combat model | AVI has a continuous **100 HP** bar. Reference damage: heavy boss hit 15–25, light hit 10, minion 5, boss body contact lighter than its attacks. On hit: knockback + **0.25 s hitstun**, then **1 s of invulnerability** (blinking). Integer damage, no floating damage numbers. Feedback: short hitstop (~0.05 s), white hit flash, small screen shake when AVI is hurt. Boss HP calibrated in stage 4 against D14. |
| D29 | 2026-11-30 | Attacks | Attacks run on an **attack layer parallel to locomotion**: they never root AVI (run, jump and crouch while attacking). Dodge/dash cancel attack startup and recovery, not the active frames. **SCAN** = 3-hit combo (third hit stronger), no cooldown, ~110 px reach, aimed per D27. A downward air hit that connects makes AVI **bounce (pogo)** and refreshes air dodge/dash. |
| D30 | 2026-11-30 | Art specs | Palette and sizes from the art brief approved: AVI ≈190 px tall on screen (96×190 body), exported at 2×; minions ≈56 px; bosses 450–750 px; arena floor at y ≈ 900. |
| D31 | 2026-12-03 | Attack system | **FIREWALL**: straight projectile (~650 px, 18 dmg) that leaves a fire barrier on the floor below its end point for 1.5 s (4 dmg every 0.25 s); the barrier destroys small enemy projectiles, not big boss attacks; cooldown 1.5 s. **PING**: very fast pulse (~2400 px/s) across the screen, 14 dmg, no pierce, cooldown 1.0 s. Closer = more DPS (SCAN > FIREWALL > PING). One attack at a time, but any attack can cancel another's recovery. Player projectiles stop on world geometry. Ability shout signal on every cast with a ~3 s voice cooldown per ability. Empty slots do nothing. HUD bottom-left: health bar, 3 attack slots with radial cooldown and device-aware input prompt, dodge/dash indicators; boss bar reserved top-center. |
| D32 | 2026-12-03 | Arenas | Arenas are **not all flat floors**: each world has its own layout and platforming challenge (e.g. small moving platforms that can carry AVI off-screen, so falling is a risk), in the spirit of Cuphead/Rayman. Exact layout per boss and the fall penalty are open questions, settled per boss starting in stage 4. |
| D33 | 2026-12-03 | Fall penalty | Falling off-screen is **not** an instant defeat: AVI takes damage (~20, a heavy hit per D28, tunable) and **respawns on a safe spot** of the arena with the normal hurt i-frames. If that damage is lethal, it counts as a regular defeat. |
| D34 | 2026-12-03 | Platforms | Floating platforms are **one-way**: AVI jumps through them from below and lands on top. Solid ground and walls stay solid. Drop-through input still open. |
| D35 | 2026-12-03 | Arena layouts | Platforming difficulty rises per boss. **TROJAN**: flat solid floor (wooden fortress) with 1–2 fixed platforms to clear its charge. **RANSOMWARE**: solid dungeon floor where the space closes in (walls/bars that move, cells that block zones, platforms that appear or vanish with chains); no pits. **PHISHING**: floating or moving platforms over an abyss, no full floor; some platforms can be fake and sink (D33 applies). **BUG**: vertical play against a flying boss on **temporary platforms** at different heights: two kinds that vanish after AVI lands on them, **fast (2 s)** and **slow (5 s)**, visually distinct and blinking as a warning. A capped number of platforms is on screen at once and new ones keep appearing elsewhere, forcing AVI to reposition (values tunable). Supersedes the open part of D32. |
| D36 | 2026-12-03 | Drop-through | **Down + jump** (S + Space, down + A on gamepad) while standing on a one-way platform drops AVI through it. Completes D34. |
| D37 | 2026-12-03 | TROJAN | **Phase 1:** telegraphed charge across the screen (scrapes the floor first), back kick if AVI stays behind it, light body contact. **Phase 2:** adds spitting 2–3 minions and an arc of wood splinters. **Phase 3 (rematch):** abstract form with floor code waves to jump over, splinter bursts from its wings and minions. Starting HP **~1200**, split evenly per phase, tuned in playtests toward D14. |
| D38 | 2026-12-03 | Boss bar | Boss health bar top-center with **notches at phase thresholds**. |

## Ability roster (D12)

### Attacks

| Slot | Starting | Unlock (boss) |
|---|---|---|
| Short (K) | **SCAN**: fast melee combo, no cooldown | **PURGE**: heavy spinning strike, cooldown (Trojan) |
| Medium (L) | **FIREWALL**: projectile that leaves a small fire barrier | **HONEYPOT**: decoy that lures minions and explodes (Phishing) |
| Long (I) | **PING**: fast long-range pulse | **DECRYPT**: piercing beam that breaks shields/chains (Ransomware) |

### Passives

| Effect | Name | Visual attachment | Source |
|---|---|---|---|
| Damage reduction | **ENCRYPTION** | Shield | Starting |
| Move speed | **OVERCLOCK** | Boots | Starting |
| Cooldown reduction | **CACHE** | Glowing chest core | Starting |
| Critical chance | **EXPLOIT** | Red-green blade/claw | Trojan |
| Pulse on perfect dodge | **SURGE** | Pulse aura | Phishing |
| Regeneration | **BACKUP** | Cape / tunic | Ransomware |
| Double jump | **DEBUG** | Insect wings | BUG |

## Open questions

- Reward for beating the 3-phase rematch, beyond counting toward BUG?
- BUG phase count and attack patterns.
- Exact difficulty scaling for rematches (balance pending).
