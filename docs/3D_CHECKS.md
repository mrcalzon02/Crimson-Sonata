# First Hunt 0.2.1 · Godot 4.8

On 27 December 2026 the cloud Linux environment passed 75 automated checks using Godot 4.8 with a fixed 60 FPS simulation. The main scene also launched headlessly. No physical Hub or Windows result is recorded here.

| Suite | Checks | Evidence |
|---|---:|---|
| Controller | 10 | Synthetic pad inputs, camera clearance and recovery, curbs, dash and disconnect |
| World | 18 | Hunter capsule traverses both approaches, the medical tram and the deployable ramp |
| Combat | 11 | Pallbearer, harvest, cast, flask, forge and lock |
| Atlas | 12 | 400 descriptions, 440 connections, budget, refunds, restoration and stats |
| Checkpoint | 14 | Atlas input and pause, shortcut, quest, forge, recovery after truncation, practice reward isolation |
| Integrated hunt | 10 | Gate exit, moving scythe, death, retry, boss clear, cargo return and relit clinic |

## Local hardware checks

From a clean checkout with Godot 4.8 installed, run `bash tools/qualify-hub.sh` on Linux. Set GODOT to the executable path if needed. It uses an isolated temporary user directory and records test logs. The cloud run used this same script.

For Windows, use a signed-in graphical desktop and the console executable. Run `./tools/qualify-windows.ps1 -Godot 'C:\Godot\Godot_console.exe'` with the actual executable path. The script requests four PNGs and reports their checksums. The scene capture checks reject an absent renderer, blank or repeated frames, an obstructed Hunter, and a nonempty output directory. Headless refusal returned exit 1 and wrote no files. The PowerShell launcher and real renderer still need Windows execution.

## Limits

The Ward, Hive and Tram Grave are one greybox. The clock, medical tram and shortcut extend the western branch. The ramp deploys immediately. These checks use scripted movement and repositioning. The checkpoint suite simulates a boss kill to isolate the save path. The integrated hunt defeats it through combat. The game has a finite attack stamina pool and an independent dodge cooldown. Only four skill points are available. Keystones, authored animation, persistent dialogue, competing claimants, audio, hardware performance, desktop export and human playtesting remain open.

## Earlier evidence

### First Hunt 0.2.0 · Godot 4.8

Run `godot --headless --fixed-fps 60 --path prototype --script check.gd` from the repository root.

Ten checks passed on Linux headless. The test drives the player capsule through the Ward exit and checks camera activation and keeper interaction. It repositions the Hunter for combat, checks both throw passes, death and retry, verifies the cache stays locked and takes a Bell wave at the patrol edge. It injects roll timing and queues throws to defeat the boss, then repositions for pickup and delivery. This checks gameplay state. Walking both routes with normal inputs and judging camera comfort require a graphical session.

The first automated clear exposed a safe spot outside the patrol area. The Tollkeeper now telegraphs a narrow Bell wave there. Verify readability and balance with a player.

The Hunter study guided the silver hair, armor, split coat and crescent. The Hive study guided amber galleries and the suspended lift. The first two panels of 01–06 guided the curtained ward beds and arched tram wreck. All geometry is procedural. Ward and Hive share one compact space. The galleries are scenery.

G00–G02 and G04–G05 have partial evidence. All gates remain open. Next verify shaders, framing, both routes, collisions and performance on a display, then test a desktop export. Full controller support, stairs, authored animation, normal enemies, shortcut, persistence, campaign systems and audio remain open.
