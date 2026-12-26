# Crimson Sonata — master development plan

**Recorded:** December 26, 2026. **Owner:** Christopher Michael Vardeman. **Status:** proposed project; design and source documentation only. **Canon:** [foundational design bible](DESIGN_BIBLE.md). This is a new, separate development line; Aster Reach remains on its own existing January critical path. No engine, platform, development budget, active build or delivery date is implied. Use the user's existing runner and repository governance for future execution; no cloud-hosted development or public deployment unless specifically authorized.

## Product goal and first meaningful deliverable

An original Soulslike expedition RPG in the world of Nyon, with an adult Blood Hunter protagonist, scythe-oriented action, a corrupted moonlit surface and a living underground refuge. Design the game around challenging action and a meaningful return to the Hive, not dozens of empty RPG mechanics.

**Vertical slice target:** a 15–25 minute repeatable experience, from awakening in the ancient medical ward to meeting survivors, taking a small supply contract, entering a ruined surface area, defeating a distinctive threat, returning with finite materials, and witnessing one visible result in the Hive. One unique boss or miniboss, one basic upgrade and one faction interaction. This is the first milestone, not a release promise or full game.

## Development lanes (prospective roster, not dispatched)

| Durable builder | Responsibility | First concrete output | Counter-review |
|---|---|---|---|
| B27 Operator | Project/engine evaluation, asset pipeline, platform/export, reproducible local builds | Minimal engine project and versioned local launch receipt, after owner selects approach | B43/B46 |
| B29 Skeptic | Narrative, worldbuilding, Hive dialogue, UX and accessibility, original art direction | Canon/knowledge matrix, opening storyboards, readable encounter HUD | B38/B46 |
| B38 Builder | Player movement/combat, scythe action kit, enemy encounter and boss design | Responsive neutral prototype and one legible attack/dodge encounter | B29/B43 |
| B43 Integration | Game systems, inventory, blood reserve, mission and save flow, tools/builds | Native game state architecture; end-to-end excursion return | B27/B46 |
| B44 Model/Systems Engineer | Enemy behavior, procedural assists where worthwhile, progression and economy balancing | Bounded behavior states, finite resource rules, encounter data | B38/B46 |
| B46 Continuity | Test harness, persistence/restart, gameplay acceptance, independent review | Input/animation/AI/mission/save invariants and reproducible test traces | B01/B43 |

B01/Rook coordinates scope, owner approvals, exact repository baseline, cross-lane convergence, and day-to-day status. The identities are proposed responsibilities for a later authorized sprint; their current Aster Reach work is separate. No claim an actual worker is running on Crimson Sonata before dispatch.

## Phase and acceptance sequence

| Stage | Build objective | Required evidence and exit gate |
|---|---|---|
| CS-G00 — Definition | Establish canon, game pillars, prospective scope, engine/platform choice, original asset and license policy | Owner confirms core direction; one selected workflow, location and source baseline; no competing project or production toolchain |
| CS-G01 — Movement/visual foundation | Local playable character controller, camera, lock-on, collision, locomotion, directional dodge; adult character silhouette placeholder | Actual controller/keyboard movement, camera collision, stable hit/physics timing, usable local frame rate |
| CS-G02 — Combat | First scythe-style action set, stamina, telegraphed enemy, hit feedback, recovery, simple damage/death rules | Player can repeatedly beat a designed encounter; timing/input consistency, no impossible enemy action or unreliable collision |
| CS-G03 — Blood Hunter loop | Finite blood capture from encounter, powered ability, RPG point allocation, one equipment upgrade | Correct finite consumption and persistence; real player can use one ability and experience a distinct trade-off |
| CS-G04 — Hive and narrative | Ward opening, survivor interactions, first usable hub, basic contract, return recognition | Player discovers the story through actual dialogue/actions; quest state and knowledge continuity retained, no exposition-only prototype |
| CS-G05 — Expedition slice | One authored surface route, exploration, finite resource acquisition, escort/retrieval objective, one boss/miniboss | Complete excursion both winning and failure/recovery routes, clear resource ownership, contract success actually changes Hive state |
| CS-G06 — Presentation and stability | Original character model/armor, tasteful stylized secondary motion, original environment/audio direction, menu accessibility, save/reopen | Correct body/cloth collisions, readable attack animations, configurable motion, matching saves, stable build and no asset/license gaps |
| CS-G07 — Playtest and expansion decision | Deliver repeatable slice to approved testers on target hardware | Play sessions with observed performance, progression and feedback; attack readability, exploration interest, visible settlement consequences; prioritize next iteration from findings |

Do not expand to a dozen zones, full voice acting, large faction economies, complex character creation or procedural generation until CS-G01–05 work together. The first playable loop should be playable without final art. Art quality increases after the controls are proven, without freezing character identity.

## Subsystems and acceptance

- **Combat and locomotion:** separate input buffering, action state, animation events and hit detection. Use data-defined attack timings and enemy telegraphs, not hard-coded exceptions per encounter. Make camera and lock-on reliable. Test low frame rate and uneven timing rather than judging animation only from videos.
- **Blood and abilities:** single authoritative reserve, explicit cost and acquisition, no accidental duplicate reward after death, reconnect or repeat encounter. Abilities have an authored purpose and predictable UI.
- **RPG equipment:** small typed inventory, versioned data, finite costs and actual stat changes; no invisible or decorative upgrades. Test ordinary upgrades and invalid/insufficient transactions.
- **Expedition/missions:** contract accepted → active → resolved/failed → return or recovery. A mission owns its cargo, reward and effect on hub. Prevent repeat reward on reload and avoid state contradictions.
- **Hive:** hand-authored hub with persistent NPC dialogue, stock/reputation and visible changes. Record who knows what and when, faction relationships and story dependencies.
- **Enemy behavior and region design:** readable state transitions and recoveries, enemy-specific identities, levels with landmarks, shortcuts and intentional exploration, not random encounters every few feet. Boss tuning based on repeated actual play.
- **Art and audio:** original style bible, reference sheets, character rig and optional secondary-motion parameters, environment palettes and distinctive silhouettes, original sound and music. No copied content or unauthorized assets.
- **Persistence:** stable entity/quest/inventory IDs, versioned save schema, transactional reward commits, recovery after interrupted write, new game and continue. Measured actual file use and backup/rollback.
- **Quality and accessibility:** controls remapping, readable contrast/text, reduced camera/secondary motion, configurable assistance where appropriate, performance budgets measured on actual target hardware. No claim from a source-only fixture.

## Project organization

`DESIGN_BIBLE.md` contains the original owner intent and provisional proposals. As development advances, maintain one authoritative world/faction/knowledge workbook, one gameplay/system spec, one asset register with provenance, one accepted milestone/fixture ledger, and a versioned project source repository. Keep implementation records separate from canon and avoid duplicated speculative documents.

Every sprint reports: builder and checkout, exact source pin, changes actually delivered, verified test state (planned / authored / compiled / native playtested), present blocker, next action, and cross-examiner. Stop or narrow any line that doesn't improve a playable milestone. A complete documentation plan is not a complete game.

## Initial work order

1. Owner reviews the foundational premise and open decisions; do not make optional proposals permanent canon by accident.
2. Evaluate target platform and engine after checking available local environment, licensing, experience and target performance. Choose the smallest viable workflow for the vertical slice, not a custom engine.
3. Design a title identity and an original visual reference for the protagonist, ward, Hive and blood-red moon; use approved art methods and no copied assets.
4. Design the first playable combat/mission slice with acceptance checklist and staged source checkout. Start the six-builder implementation only when directed and available, preserving Aster Reach priorities.
5. Build, locally playtest and iterate until there is a compelling, repeatable excursion, then plan subsequent production.
