# Crimson Sonata • master development plan

**Revision 0.1.0 • 26 December 2026**  
[Design bible](docs/foundation/DESIGN_BIBLE.md) · [First Hunt](README.md) · [Zone atlas](docs/ZONES.md) · [Combat and builds](docs/SYSTEMS.md)

Crimson Sonata is independent. This plan supersedes the original scheduling assumptions and incorporates the owner's confirmed scythe, adult female lead, punishing combat, 30 zones, 60 levels and roughly 400 connected skills. The first upgrade is a spinning throw that returns to the hand. Light and heavy attacks are standard. Additional weapons and charge mechanics are deferred. No release date has been set.

## Direction

The first sound in the ward should be a call bell. No one answers. The first trip to the surface should explain why the clinic is silent. When the Hunter brings the cells home, the pumps restart and someone answers the next bell. That change is the measure of the first excursion.

- **Hunter.** Adult woman with a slender frame, long limbs, narrow waist and deliberately exaggerated bust and rounded hips. Keep the large crescent and the wrist leading the catch readable in silhouette. The silver ponytail, armored bodice and split red coat in the [study](art/hunter.png) are proposals. Animate planted foot, hips, shoulders, hands and weapon as a coordinated sequence. Test secondary motion for hair, clothing and body independently, with adjustable damping, collision limits and reduced motion. Preserve identical gameplay volumes across costumes.
- **Combat.** A light input must be visible on the next simulation tick. The heavy attack commits. Damage should be severe enough to kill an ordinary build in two or three clear mistakes. Every hit must have an identifiable cue and a viable response. Do not scale enemies to erase a good build. Death should return control quickly. Record unreadable hits separately from mistimed responses.
- **RPG.** One connected allocation graph, limited points, competing gear and blood decisions, factions with conflicting uses for the same cargo. Luminous immunity remains absolute. The costs of consuming blood are tactical and political.
- **World.** Keep a recognizably modern ruin beneath each alien intrusion. The surface changes from invasion at street scale to broken planetary geography. The refuge changes at human scale. Use the five regional sheets to maintain a distinct horizon, route, combat lesson and return consequence in each zone.

## Eight gates

A passing fixture is evidence for a specific behavior. Gates close after integrated hands-on review. Current evidence is [logged separately](docs/RECORD.md).

| Gate | Existing work | Next deliverable and acceptance |
|---|---|---|
| G00 Definition | Foundations migrated, art references, scope, browser test harness | Compare a third-person Godot greybox with the browser baseline for latency, animation iteration, collision, target hardware and export. Record production engine and platform decision before full asset production. |
| G01 Movement | Single-axis locomotion, facing and dodge | Implement free movement, lock-on/off, camera obstruction recovery and controller bindings. Run corner, slope and behind-target tests at 30/60/120 display Hz. |
| G02 Combat | Light, heavy, Returning Crescent, dodge, two-phase Tollkeeper | Add authored anticipation and impact poses, enemy body collision, directional attacks and controller buffer tests. Demonstrate a no-blood clear and document each death from a blind playtest. |
| G03 Blood and builds | 400 selectable nodes, 20 implemented keystones, finite encounter charges, forge reward | Replace automatic resupply with a single-use blood harvest. Add typed equipment, upgrade alternatives and explicit conflict previews. Verify every resource debit, retry and refund. |
| G04 Hive | Walkable study, keeper, clinic and forge | Stage waking animation, survivor conversations and two competing claimants for cargo. Persist dialogue knowledge and show different clinic occupancy after each outcome. |
| G05 Expedition | One arena, single cache and return, restart on death | Expand to a 15–25 minute Ward and Tram Grave slice. Add a normal enemy, optional side room, ladder shortcut, checkpoint, boss approach and a physical extraction. Verify loss, recovery, retreat and replay without duplication. |
| G06 Presentation | Seven reference sheets, generated figures, browser save | Produce one rig, scythe socket/flight/catch, layered environments, original effects and audio, remaps, reduced motion, save backup and migration. Reopen an interrupted save. |
| G07 Review | Automated smoke test | Observe first-time players without hints. Capture reaction timing, failed reads, build paths, return comprehension, performance and motion comfort. Review before funding regional production. |

## Delivery order

1. **Next iteration — feel.** Capture button-to-pose and hit timestamps, add a training target and slow replay. Test throwing into a wall, turning through an enemy, interrupted healing, and catch during dodge. Compare close-range and ranged-only attempts. Keep R a tap, without hold-to-charge.
2. **Integrated slice — stakes.** Build the Ward and Tram Grave route with one meaningful detour. The ward keeper knows the missing manifest, the engineer knows the pump fault, and neither knows the origin of immunity. Prove the player can understand a changed Hive without a reward screen.
3. **Regional production — gated by G07.** Finish 03–06 before 07–12. Then build 13–18, 19–24 and 25–30 in order. Each batch ships internally with six traversal routes per complete region, six mastery encounters, a regional boss, a supply decision and persistent lift. Audit each batch for repeated layouts and difficulty spikes. Keep the next region at concept stage until the current one is traversable end to end.
4. **Full campaign qualification.** Run fresh, underlevelled and specialist builds, all faction outcomes, accessibility settings, save upgrades and checkpoint recovery across 30 zones. Test level 60 without repeat grinding. Resolve ending, asset rights, platform support and release packaging before distribution.

## Six work lanes

Responsibility map only. No standing workers or remote jobs are implied.

| Lane | Owns next | Review |
|---|---|---|
| B27 Operator | Reproducible local build, engine comparison, target hardware record | B46 |
| B29 Design | Hunter rig brief, Ward blocking, NPC knowledge and environmental readability | B38 |
| B38 Combat | Input trace, animation windows, throw collision and catch, lock-on | B44 |
| B43 Integration | Contract state machine, cargo, save migration and recovery | B46 |
| B44 Systems | Keystones, enemy patterns, build economy and encounter telemetry | B38 |
| B46 Continuity | Regression suite, manual test script and independent acceptance log | B27 |

B01 coordinates review. Record source, test method, remaining failures and next decision per checkpoint. Production risks include a dominant ranged loop, expensive bespoke animation, combinatorial skill interactions and repeating zone geometry. Resolve these with a working slice and measured comparisons before scaling content.
