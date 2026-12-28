# Crimson Sonata • master development plan

**Planning revision 0.2.2 • 28 December 2026**  
[Design bible](docs/foundation/DESIGN_BIBLE.md) · [First Hunt](README.md) · [Zone atlas](docs/ZONES.md) · [Combat and builds](docs/SYSTEMS.md)

Crimson Sonata is independent. This plan supersedes the original scheduling assumptions and incorporates the owner's confirmed scythe, adult female lead, punishing combat, 30 zones, 60 levels and roughly 400 connected skills. The first upgrade is a spinning throw that returns to the hand. Light and heavy attacks are standard. Additional weapons and charge mechanics are deferred. No release date has been set.

## Binding production format (owner correction, 26 December 2026)

Crimson Sonata is a fully three-dimensional, third-person action RPG with open-world zones. This is a fixed requirement, not an engine comparison variable. The campaign retains 30 zones, level 60 and the roughly 400-node Blood Atlas. The Hive is a physical, explorable 3D settlement. Surface zones are substantial freely navigable spaces, not single-axis routes, corridor-only stages or disconnected combat screens. Regional access can remain gated by story progression; inside an open zone, exploration, alternate paths, optional discoveries, elevation and encounters should support player-directed travel. A single seamless planetary map is not required by this decision.

The existing HTML/Canvas First Hunt 0.1.0 is a disposable mechanics reference. Preserve its rules, tests, art references and recorded findings; do not extend its 2D renderer or claim it as a production playable milestone. Engine choice remains open; Godot 3D is a candidate, not an approved selection. Do not require production art before a 3D greybox passes.

## Direction

The first sound in the ward should be a call bell. No one answers. The first trip to the surface should explain why the clinic is silent. When the Hunter brings the cells home, the pumps restart and someone answers the next bell. That change is the measure of the first excursion.

- **Hunter.** Adult woman with a slender frame, long limbs, narrow waist and deliberately exaggerated bust and rounded hips. Keep the large crescent and the wrist leading the catch readable in silhouette. The silver ponytail, armored bodice and split red coat in the [study](art/hunter.png) are proposals. Animate planted foot, hips, shoulders, hands and weapon as a coordinated sequence. Test secondary motion for hair, clothing and body independently, with adjustable damping, collision limits and reduced motion. Preserve identical gameplay volumes across costumes.
- **Combat.** A light input must be visible on the next simulation tick. The heavy attack commits. Damage should be severe enough to kill an ordinary build in two or three clear mistakes. Every hit must have an identifiable cue and a viable response. Do not scale enemies to erase a good build. Death should return control quickly. Record unreadable hits separately from mistimed responses.
- **RPG.** One connected allocation graph, limited points, competing gear and blood decisions, factions with conflicting uses for the same cargo. Luminous immunity remains absolute. The costs of consuming blood are tactical and political.
- **World.** Keep a recognizably modern ruin beneath each alien intrusion. The surface changes from invasion at street scale to broken planetary geography. The refuge changes at human scale. Use the five regional sheets to maintain a distinct horizon, route, combat lesson and return consequence in each zone.

## Current 3D implementation

[First Hunt 0.2.2](docs/3D_CHECKS.md) is the active Godot candidate. The table below retains the initial study as a baseline. Use the 3D test record for current evidence. The cloud tests now cover traversal, camera collision, combat, the Atlas, save recovery, the clinic and a repeatable hunt. The four builders used the Hunter, Hive and 01–06 studies for the procedural cast, Ward and Tram Grave scenery, illustrated journal and title screen. The first cargo decision changes the ward, forge, scythe and objective chain. Checkpoints retain the choice. The next review should follow both deliveries with a controller and verify the Hunter silhouette, scythe arc, resident prompts and clinic lighting against the studies. Desktop export, visual review and hardware qualification are still open.

Next, capture four live views on Windows and inspect camera recovery, warning sectors and the Atlas at both 720p and 1080p. Repeat the Linux suite on the Hub. Measure both routes with a first-time player before expanding the next district.

## Eight gates

A passing fixture is evidence for a specific behavior. Gates close after integrated hands-on review. Current evidence is [logged separately](docs/RECORD.md).

| Gate | Initial study | Next deliverable and acceptance |
|---|---|---|
| G00 Definition | Foundations migrated, art references, scope, browser test harness | Qualify a genuine third-person 3D greybox in a candidate engine (Godot 3D is proposed); record engine and platform decision, reproducible launch, 3D meshes and colliders, independent camera, target hardware performance and export. The browser fixture is only a rules reference. |
| G01 Movement | Single-axis locomotion, facing and dodge | Implement camera-relative movement on a 3D ground plane, gravity, slopes, stairs, collision, orbit/zoom, obstruction recovery, lock-on/off and controller bindings. Run corner, slope and behind-target tests at 30/60/120 display Hz. |
| G02 Combat | Light, heavy, Returning Crescent, dodge, two-phase Tollkeeper | Add authored anticipation and impact poses, 3D enemy body collision and directional hit volumes, terrain-aware spinning throw and moving-hand catch, and controller buffer tests. Demonstrate a no-blood clear and document each death from a blind playtest. |
| G03 Blood and builds | 400 selectable nodes, 20 implemented keystones, finite encounter charges, forge reward | Replace automatic resupply with a single-use blood harvest. Add typed equipment, upgrade alternatives and explicit conflict previews. Verify every resource debit, retry and refund. |
| G04 Hive | Walkable study, keeper, clinic and forge | Stage waking animation, survivor conversations and two competing claimants for cargo. Persist dialogue knowledge and show different clinic occupancy after each outcome. |
| G05 Expedition | One arena, single cache and return, restart on death | Build a 15–25 minute fully 3D Ward/Hive/Tram Grave slice with a freely explorable open district, branching paths, elevation, optional discoveries, normal enemies, ladder shortcut, checkpoint, boss approach and physical extraction. Verify loss, recovery, retreat and replay without duplication. |
| G06 Presentation | Seven reference sheets, generated figures, browser save | Produce one rig, scythe socket/flight/catch, layered environments, original effects and audio, remaps, reduced motion, save backup and migration. Reopen an interrupted save. |
| G07 Review | Automated smoke test | Observe first-time players without hints. Capture reaction timing, failed reads, build paths, return comprehension, performance and motion comfort. Review before funding regional production. |

## Delivery order

1. **Next iteration — 3D foundation and feel.** First establish a reproducible 3D third-person greybox, with independent camera, camera-relative locomotion, collision, vertical routes and at least two viable paths through an open-zone test space. Only then capture button-to-pose and hit timestamps, add a training target and slow replay. Test throwing into a wall, turning through an enemy, interrupted healing, and catch during dodge. Compare close-range and ranged-only attempts. Keep R a tap, without hold-to-charge.
2. **Integrated slice — stakes.** Build the Ward and Tram Grave route with one meaningful detour. The ward keeper knows the missing manifest, the engineer knows the pump fault, and neither knows the origin of immunity. Prove the player can understand a changed Hive without a reward screen.
3. **Regional production — gated by G07.** Finish 03–06 before 07–12. Then build 13–18, 19–24 and 25–30 in order. Each batch ships internally with six traversal routes per complete region, six mastery encounters, a regional boss, a supply decision and persistent lift. Audit each batch for repeated layouts and difficulty spikes. Keep the next region at concept stage until the current one is traversable end to end.
4. **Full campaign qualification.** Run fresh, underlevelled and specialist builds, all faction outcomes, accessibility settings, save upgrades and checkpoint recovery across 30 zones. Test level 60 without repeat grinding. Resolve ending, asset rights, platform support and release packaging before distribution.

## Four coordinated builder lanes

Responsibility map for the requested quad-builder arrangement. No standing workers or remote jobs are implied.

| Lane | Owns next | Review |
|---|---|---|
| Lane 1 — Runtime and camera | Engine qualification, 3D locomotion, camera, input, reproducible build | Lane 4 |
| Lane 2 — World and level design | 3D Hive, Ward, open-zone Tram Grave, geometry, navigation, routes and shortcuts | Lane 1 |
| Lane 3 — Combat and progression | 3D melee, dodge, Returning Crescent, enemies, Blood Atlas rules port | Lane 4 |
| Lane 4 — Integration and validation | Save/contract state, test harness, performance, independent gate evidence and regression | Lane 2 |

Coordinate integration through shared interfaces and gated checkouts; no new 2D gameplay implementation counts toward production gates. Record source, test method, remaining failures and next decision per checkpoint. Production risks include a dominant ranged loop, expensive bespoke animation, combinatorial skill interactions and repeating zone geometry. Resolve these with a working slice and measured comparisons before scaling content.
