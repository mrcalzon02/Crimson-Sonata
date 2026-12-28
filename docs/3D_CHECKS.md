# First Hunt 0.2.2 · Godot 4.8

On 28 December 2026 the Linux cloud workspace passed **124 checks in ten suites** at a fixed 60 FPS simulation step. The six suites below contributed 75 checks. The following four contributed 49 more.

| Suite | Checks | Evidence |
|---|---:|---|
| Character | 9 | Moving hair and coat, weapon and resident details based on the [Hunter study](../art/hunter.png) |
| Area | 14 | [Hive galleries](../art/hive.png), forge and lamps, [Ward and Tram Grave](../art/01-06.png) scenery and traversal space |
| Menu | 11 | Art loading, data, navigation, input and closing the journal |
| Decision | 15 | Entry, journal pause, engineer interaction, forge and backup feed, return hit, reload, older checkpoint and invalid state |

The decision test simulates the first boss kill and repositions the player. The integrated hunt tests the keeper route through combat. These runs used Godot's headless renderer. No new physical Hub, Windows or display result is claimed. A graphical check must still verify sky shading, menu spacing, camera comfort, NPC readability, character motion and the two power states. In particular, verify that switching journal tabs pauses combat and that neither UI text nor the scythe obscures the attack warning.

## Baseline suites from 0.2.1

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

For Windows, use a signed-in graphical desktop and the console executable. Run `./tools/qualify-windows.ps1 -Godot 'C:\Godot\Godot_console.exe'` with the actual executable path. The script requests ten PNGs covering four world views, the title, HUD and four journal tabs and reports their checksums. The scene capture checks reject an absent renderer, blank or repeated frames, an obstructed Hunter, and a nonempty output directory. Headless refusal returned exit 1 and wrote no files. The PowerShell launcher and real renderer still need Windows execution.

## Limits

The Ward, Hive and Tram Grave are one connected procedural prototype. The clock, medical tram and shortcut extend the western branch. The ramp deploys immediately. These checks use scripted movement and repositioning. The checkpoint suite simulates a boss kill to isolate the save path. The integrated hunt defeats it through combat. The game has a finite attack stamina pool and an independent dodge cooldown. Only four skill points are available. Keystones, authored animation, extended dialogue, later consequences for the cargo decision, audio, hardware performance, desktop export and human playtesting remain open.

## Earlier evidence

### First Hunt 0.2.0 · Godot 4.8

Run `godot --headless --fixed-fps 60 --path prototype --script check.gd` from the repository root.

Ten checks passed on Linux headless. The test drives the player capsule through the Ward exit and checks camera activation and keeper interaction. It repositions the Hunter for combat, checks both throw passes, death and retry, verifies the cache stays locked and takes a Bell wave at the patrol edge. It injects roll timing and queues throws to defeat the boss, then repositions for pickup and delivery. This checks gameplay state. Walking both routes with normal inputs and judging camera comfort require a graphical session.

The first automated clear exposed a safe spot outside the patrol area. The Tollkeeper now telegraphs a narrow Bell wave there. Verify readability and balance with a player.

The Hunter study guided the silver hair, armor, split coat and crescent. The Hive study guided amber galleries and the suspended lift. The first two panels of 01–06 guided the curtained ward beds and arched tram wreck. All geometry is procedural. Ward and Hive share one compact space. The galleries are scenery.

G00–G02 and G04–G05 have partial evidence. All gates remain open. Next verify shaders, framing, both routes, collisions and performance on a display, then test a desktop export. Full controller support, stairs, authored animation, normal enemies, shortcut, persistence, campaign systems and audio remain open.
