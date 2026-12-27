# Crimson Sonata • master development plan

**Revision 0.3.0 candidate • 26 December 2026**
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
| G01 Movement | Single-axis locomotion, facing, solid enemy contact and dodge crossings | Implement free movement, lock-on/off, camera obstruction recovery and controller bindings. Run corner, slope and behind-target tests at 30/60/120 display Hz. |
| G02 Combat | Light, heavy, Returning Crescent, dodge, two-phase Tollkeeper, training effigy, trace, replay, directional windups, impact poses and scripted no-blood clears | Add controller bindings and buffer tests. Observe a human no-blood attempt and document each death from a blind playtest. |
| G03 Blood and builds | 400 selectable nodes, 20 implemented keystones, finite encounter charges, forge reward | Replace automatic resupply with a single-use blood harvest. Add typed equipment, upgrade alternatives and explicit conflict previews. Verify every resource debit, retry and refund. |
| G04 Hive | Walkable study, keeper, clinic and forge | Stage waking animation, survivor conversations and two competing claimants for cargo. Persist dialogue knowledge and show different clinic occupancy after each outcome. |
| G05 Expedition | One arena, single cache and return, restart on death | Expand to a 15–25 minute Ward and Tram Grave slice. Add a normal enemy, optional side room, ladder shortcut, checkpoint, boss approach and a physical extraction. Verify loss, recovery, retreat and replay without duplication. |
| G06 Presentation | Seven reference sheets, generated figures, browser save | Produce one rig, scythe socket/flight/catch, layered environments, original effects and audio, remaps, reduced motion, save backup and migration. Reopen an interrupted save. |
| G07 Review | Ten automated suites and a detached checkout test | Observe first-time players without hints. Capture reaction timing, failed reads, build paths, return comprehension, performance and motion comfort. Review before funding regional production. |

## Delivery order

1. **Combat feel — player review pending.** Training, slow replay, input and impact timing are in the 0.3.0 candidate. The [comparison runs](docs/RECORD.md) show an advantage for the scripted throw route. Adding facing commitment and body collision changed the throw run by one tick. Next, check controller and keyboard parity, then compare player reads before tuning damage. Keep R a tap without hold-to-charge.
2. **Integrated slice — stakes.** Build the Ward and Tram Grave route with one meaningful detour. The ward keeper knows the missing manifest, the engineer knows the pump fault, and neither knows the origin of immunity. Prove the player can understand a changed Hive without a reward screen.
3. **Regional production — gated by G07.** Finish 03–06 before 07–12. Then build 13–18, 19–24 and 25–30 in order. Each batch ships internally with six traversal routes per complete region, six mastery encounters, a regional boss, a supply decision and persistent lift. Audit each batch for repeated layouts and difficulty spikes. Keep the next region at concept stage until the current one is traversable end to end.
4. **Full campaign qualification.** Run fresh, underlevelled and specialist builds, all faction outcomes, accessibility settings, save upgrades and checkpoint recovery across 30 zones. Test level 60 without repeat grinding. Resolve ending, asset rights, platform support and release packaging before distribution.

## Four builder roles

Each iteration uses one coordinating builder and three specialist builders working from the same verified source tree. This replaces the six-role proposal for active development. The roles describe work during a build session.

| Builder | 0.3.0 responsibility | Proposed next iteration |
|---|---|---|
| 1 · Integration | Wire controls, compare encounters and qualify a clean checkout | Integrate gamepad input across menus and combat. Verify keyboard fallback. |
| 2 · Combat | Facing commitment, directional ranges, body contact and wall cases | Test the nine-tick buffer with equivalent keyboard and controller commands |
| 3 · Presentation | Hook, Crush and Backlash poses, warning and outcome cues | Show the active input device and the corresponding prompts |
| 4 · Replay and verification | Preserve attack cues, time controls and strike navigation | Verify that a device switch or disconnect cannot spend resources or move a paused hunter |

### Checkout process

1. Read the source commit and verify the tree. Run existing checks before changes. Assign each specialist a separate local worktree and explicit files. Agree on the events and render inputs first.
2. Each specialist runs focused tests and submits a local commit. Integration checks the diff and repeats tests across components. Return failures to their owner and repeat the affected checks.
3. From a clean Git checkout of the combined commit run `node tests/gate.cjs`. It pins the commit and tree, creates a detached worktree, runs `node tests/checkout.cjs` and verifies both checkouts again. Failure stops the run and retains the detached checkout for inspection. A pass removes the temporary worktree and prints the tested commit and tree. The command makes no remote changes. Record scenario results, environment and unresolved risks in the verification record. Test a corrected commit from a new checkout.
4. Only advance the development candidate after those checks pass. Compare its remote tree and parent with the tested contents and expected source. Keep the reviewed build separate on main until hands-on review. An automated pass alone leaves G00–G07 open.

The next decision is whether faster throws reflect encounter geometry, the scripted approach or the weapon itself. Keep changes to attack timing, arena layout and damage separate so comparisons can identify the cause.
