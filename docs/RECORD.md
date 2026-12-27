# First Hunt • 0.1.0 verification record

## Source and art

On 26 December 2026 the two original project documents were copied byte for byte into [foundation](foundation/) at commit c28d2a30a29f8363e48362c546d2c31e73f2dd56. Both Git blob IDs were verified before removing the original working copies from the prior project's branch. Historical wording in the archive describes the planning stage. The current plan supersedes it.

| Foundation file | Git blob |
|---|---|
| DESIGN_BIBLE.md | f9db5b1fee6ced57e833aa3ccd21c683a76b528d |
| MASTER_DEVELOPMENT_PLAN.md | 89712d2eb13a87d53b782b78107608094bf95d76 |

Seven original AI-generated concept sheets were made for this project on the same date. The five numbered sheets each contain six composition studies indexed by the [campaign atlas](ZONES.md). The Hive is a separate key painting. The Hunter sheet explores silhouette, costume and movement. These are proposals pending art review. The browser uses the Hive and two panels from 01-06 as temporary scenery. Figures, weapon and combat marks are drawn with Canvas. The prototype uses no production meshes, audio, fonts or third-party runtime packages. The [audio recordings](../audio/README.md) are stored separately for review.

## Local checks

- Run `node tests/rules.test.js` from the repository root. Passed under Node 24.24.0. Checks reciprocal links, point budget, disconnected refunds, frame windows, all 20 individual keystones, throw travel, moving catch, wall reversal and hit limits.
- Optional integration test needs Playwright and Chromium. Run `node tests/browser.cjs` with Playwright available to Node and set CHROME to an executable if the default bundled browser is absent. Set SHOTS to an existing directory for screenshots. Passed in headless Chromium using an external test-only browser binary. The test drives menu inputs and advances the simulation directly. It is not a real-time human playtest.
- The automatic hunter died on idle, retried, then cleared both phases, returned cargo, lit the clinic, honed the scythe and reloaded the save. Trial points remained separate. An earlier version at 27 stamina/second stalled in phase two using this strategy. At 38 the strategy completed the encounter. Reassess with players before treating this as balance evidence.

## Still open

The prototype compresses two zones and a refuge into three screens. There is one enemy, one contract, one forged improvement and one local checkpoint save. Blood is an encounter allowance refreshed on retry. The prototype does not yet model corpse harvesting, factions, economy, backup recovery, full 3D movement, real cloth or body simulation, controller support or audio. A local save can be lost if browser data is cleared. Practice builds are intentionally temporary. Validate every combined keystone interaction before content lock.

Next manual run should measure time from input to first pose, directional dodge readability, heavy commitment, throw catch visibility and repeat-attempt fatigue. Compare melee-only and throw-heavy runs. Check text at 1280×720 and 1920×1080. Observe a new player reaching the keeper and finding the restored forge without verbal coaching.

## Owner format correction — 26 December 2026

The owner confirmed full 3D, third-person presentation and open-world zones. The 0.1.0 Canvas study is now classified as a non-production mechanics fixture; its existing verification remains valid only for that fixture. Production G00–G07 require 3D evidence. No 3D runtime or playable zone has yet been qualified. The archival foundation documents remain byte-for-byte unchanged; the current plan supersedes their tentative camera wording.
