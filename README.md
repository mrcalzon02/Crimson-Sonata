# Crimson Sonata

![The Hive beneath Nyon](art/hive.png)

An original high-fantasy cosmic-horror action RPG by Christopher Michael Vardeman. Beneath a blood-red moon, the last humans live in the Hive. Only the Luminous can touch the invaders without succumbing to them. As a Blood Hunter you live by consuming the blood of the things that destroyed your world.

**First Hunt • 0.1.0** is a silent, side-view browser combat study. It covers a short Ward → Hive → Tram Grave → Hive loop. It uses placeholder articulated figures and painted backdrops to test timing and progression. **Owner-confirmed production target: fully 3D, third-person action RPG with large, freely explorable open-world zones and a traversable Hive.** The side-view study is a non-production mechanics fixture, not the intended game or its rendering architecture. Engine and platforms remain undecided. The next playable milestone must be a genuine 3D greybox.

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
