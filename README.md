# Crimson Sonata

![The Hive beneath Nyon](art/hive.png)

An original high-fantasy cosmic-horror action RPG by Christopher Michael Vardeman. Beneath a blood-red moon, the last humans live in the Hive. Only the Luminous can touch the invaders without succumbing to them. As a Blood Hunter you live by consuming the blood of the things that destroyed your world.

## First Hunt 0.2.2 · third-person 3D prototype

[Download source](https://github.com/mrcalzon02/Crimson-Sonata/archive/refs/heads/main.zip), extract it and import **prototype/project.godot** in Godot 4.8. Press F5. From a terminal run `godot --path prototype` from the repository root. No plugins required. Press Enter or A to awaken or continue a checkpoint.

Walk north between the beds. Speak to the keeper under the cage lift with E to learn Returning Crescent. The engineer beside the forge can explain the power shortage. Explore the broken trams, follow the gold heading to the Tollkeeper and sidestep its red attack sector. Defeat the Tollkeeper and take the pump cells from the cache with E.

**Choose who gets the cells.** Return to the Hive and press E beside one of the two residents. Delivery saves the decision. Visit the forge to apply the corresponding weapon upgrade.

| Recipient | Immediate result | Weapon upgrade |
|---|---|---|
| Keeper | All six clinic lamps come on | +5 damage to light and heavy attacks |
| Engineer | The forge lights up and the clinic stays dark | +8 damage on the return flight of the scythe |

If you chose the engineer, recover the records on the western platform, in the medical tram under the station clock and in the eastern signal court. Take them to the keeper to reconnect the ward on auxiliary power. Earlier discoveries count. This restores the lamps without granting a second upgrade.

Release the platform console with E to deploy the rescue ramp. After upgrading your weapon, speak to the keeper to repeat the hunt for practice.

**Field journal** · M or controller Back pauses the hunt. Use the arrows, shoulder buttons or mouse to switch between the expedition, logs, equipment and controls. Press M, Esc or B to resume.

Move with WASD, sprint with Shift, orbit with the mouse or arrows, zoom with the wheel. Esc releases the mouse and left click recaptures it. Space dodges, J and K attack, R throws after the keeper unlocks it, Tab toggles lock and E interacts or retries. Defeat the Pallbearer and use E nearby to harvest blood once. Q casts and F drinks a flask.

**Blood Atlas** · Press G in the Hive after meeting the keeper. Click or use arrow keys to inspect the 400 nodes. Enter invests or refunds. Backspace twice resets the build. G or Esc closes the wheel. This hunt reaches level 4 on delivery, so outer keystones remain previews.

**Controller** · Left stick moves, click and hold to sprint. Right stick orbits, click to lock on. D-pad up/down zooms. A dodges, B interacts, X/Y attack, RB throws, LB casts and D-pad left heals. Start opens the Atlas. Navigate with the D-pad, select with A and close with B or Start.

**Checkpoints** · Two alternating records under Godot’s user data directory retain progression, logs, shortcut, Atlas, harvest, blood, cargo, delivery choice, auxiliary power and forge. Saves from 0.2.1 keep their original melee upgrade path. Reopening resumes in the Ward, Hive or at the cache with unbanked cells. Encounters, health and flasks reset on reload. Death before delivery forfeits carried cells and refunds any provisional cargo build. Practice kills cannot award cargo.

[3D test record](docs/3D_CHECKS.md)

## Historical study

**First Hunt • 0.1.0** is a silent, side-view browser combat study. It covers a short Ward → Hive → Tram Grave → Hive loop. It uses placeholder articulated figures and painted backdrops to test timing and progression. **Owner-confirmed production target: fully 3D, third-person action RPG with large, freely explorable open-world zones and a traversable Hive.** The side-view study is a non-production mechanics fixture, not the intended game or its rendering architecture. Engine and platforms remain undecided. Godot is under evaluation in the 3D greybox.

## Run the archived 2D mechanics study locally

[Download the source ZIP](https://github.com/mrcalzon02/Crimson-Sonata/archive/refs/heads/main.zip), extract the whole folder and open **index.html** in a desktop browser. No build or network connection is needed. For a stable save origin use a local server such as `python -m http.server 8080 --bind 127.0.0.1` and open http://127.0.0.1:8080. Browser storage for local files can vary.

1. Press Enter. Walk right to the bell and press E. Speak to the keeper at the first lamp in the Hive. The first upgrade, **Returning Crescent**, is automatic.
2. Open the **Blood Atlas** with G. Click a node, then Invest. For a practice build choose Try level 60, select a discipline and Trace path. Return to the Hive with G. Switch back to Use hunter before your contract hunt.
3. At the right lift press E. Dodge just before the pale line fills. Try a throw during the approach, then learn which openings allow a heavy attack.
4. After victory, collect the pump cells at the far right with E. The clinic lights come on. Press E at the forge to hone your weapon. Subsequent victories are practice only.

| Key | Action |
|---|---|
| A / D or ← / → | Move. Face the enemy automatically while idle. |
| J / K | Standard light cut / heavy reap. Tap once per attack. |
| R | Throw the spinning scythe. It tracks your hand on the way back. |
| Space | Dodge in movement direction, or toward the enemy from rest. |
| Q / F | Spend blood / drink a flask |
| E / Enter | Interact or retry after death |
| G | Blood Atlas in the Hive after meeting the keeper |
| Esc | Leave the Atlas or abandon a hunt and its unbanked cargo |

## Development record

- [Current master development plan](MASTER_DEVELOPMENT_PLAN.md) · scope, stages, decisions and next playable
- [Campaign and concept gallery](docs/ZONES.md) · 30 zones, levels 1–60, plus the Hive
- [Combat and Blood Atlas](docs/SYSTEMS.md) · timing, progression, keystones and risks
- [Original design bible](docs/foundation/DESIGN_BIBLE.md) · [original proposed plan](docs/foundation/MASTER_DEVELOPMENT_PLAN.md)
- [Audio recordings](audio/README.md) · seven songs
- [Verification log and provenance](docs/RECORD.md)

![Blood Hunter silhouette and attack studies](art/hunter.png)
