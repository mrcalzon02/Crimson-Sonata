# Crimson Sonata

![The Hive beneath Nyon](art/hive.png)

An original high-fantasy cosmic-horror action RPG by Christopher Michael Vardeman. Beneath a blood-red moon, the last humans live in the Hive. Only the Luminous can touch the invaders without succumbing to them. As a Blood Hunter you live by consuming the blood of the things that destroyed your world.

**First Hunt • 0.3.0 candidate** is a silent, side-view browser combat study. It covers a short Ward → Hive → Tram Grave → Hive loop. It uses placeholder articulated figures and painted backdrops to test timing and progression. The production camera, engine and platforms remain undecided.

## Try the combat changes

At the Tram Grave, watch the arrow above the Tollkeeper. Once it raises a weapon, it commits to that side. You can walk out of reach or roll past it if there is room to land. Press **P**, then **]** to jump to the strike. Step back a frame with **←** to see exactly where you were before impact.

After speaking to the ward keeper, press **T** in the Hive. Tap **R** once and watch the two hits on the brass effigy. Press **P** to replay the last six seconds at quarter speed. Try again with a dodge as the blade returns. The display shows simulation ticks at 60 Hz. The effigy grants no rewards and leaves the checkpoint intact.

## Play locally

[Download the source ZIP](https://github.com/mrcalzon02/Crimson-Sonata/archive/refs/heads/development.zip), extract the whole folder and open **index.html** in a desktop browser. No build or network connection is needed. For a stable save origin use a local server such as `python -m http.server 8080 --bind 127.0.0.1` and open http://127.0.0.1:8080. Browser storage for local files can vary.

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
| Q / F | Spend blood / drink a flask. An early hit interrupts the drink and costs the flask. |
| E / Enter | Interact or retry after death |
| G | Blood Atlas in the Hive after meeting the keeper |
| T | Enter training from the Hive after meeting the keeper, or reset the drill |
| P | Review the latest combat, including a death or victory. P or Esc resumes early. |
| Space during replay | Pause or resume playback |
| ← / → during replay | Step one frame. Hold Shift to move 15 frames. |
| [ / ] during replay | Jump to the previous or next Tollkeeper strike and pause. |
| Esc | Exit training, leave the Atlas or abandon a hunt and its unbanked cargo |

## Development record

Run `node tests/checkout.cjs` with Playwright and Chromium available to test the current files. In a clean Git clone, use `node tests/gate.cjs` to test a detached checkout of the committed tree. See [the four builder roles and checkout process](MASTER_DEVELOPMENT_PLAN.md#four-builder-roles) and [the measured runs](docs/RECORD.md).

- [Current master development plan](MASTER_DEVELOPMENT_PLAN.md) · scope, stages, decisions and next playable
- [Campaign and concept gallery](docs/ZONES.md) · 30 zones, levels 1–60, plus the Hive
- [Combat and Blood Atlas](docs/SYSTEMS.md) · timing, progression, keystones and risks
- [Original design bible](docs/foundation/DESIGN_BIBLE.md) · [original proposed plan](docs/foundation/MASTER_DEVELOPMENT_PLAN.md)
- [Audio recordings](audio/README.md) · seven songs
- [Verification log and provenance](docs/RECORD.md)

![Blood Hunter silhouette and attack studies](art/hunter.png)
