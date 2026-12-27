# First Hunt • verification record

## 0.3.0 candidate · 26 December 2026

Four builders used separate worktrees from the [0.2.0 candidate](https://github.com/mrcalzon02/Crimson-Sonata/commit/1c478adf5de40d1ee078fd6efab8b1ab4f6489d2), tree `ed4a2adc30ae73afb8ba4e9e4ddaefc42d4313cd`. All seven baseline suites passed before construction. Damage values, action windows, stamina costs and the checkpoint format are unchanged.

### Checkout results

Run `node tests/gate.cjs` in a clean clone with the tools listed below. The gate refused an uncommitted integration tree during its negative test. The candidate suite comprises ten tests.

| Area | Verified behavior |
|---|---|
| Simulation | Original rules, timing, body contact, direction and replay. Tested both walls, exact range boundaries for all attacks, short and full rolls, Mirror, Passing Cut, Bell and Undertow. |
| Encounter comparison | Four unchanged scripts still clear with full health, no blood spent and both flasks unused. |
| Browser | Training, cue rendering, input isolation, synthetic display cadence and the full hunt through delivery, forging and reload. The cue suite includes 78 checks across left and right attacks, wall clipping, freeze, stagger and impact results. |

The same roll and retreat sequence produced identical duel state at synthetic 30, 60 and 120 Hz. Hook missed behind the Hunter on tick 266. Crush missed at distance on tick 379. With no roll, the Hunter had 100 HP on tick 265 and 55 on tick 266. Inspected the windup, contact and crossing in the integrated 1280 × 720 replay. These checks exercise the browser timing loop with supplied timestamps. Hardware performance and human reaction times remain unmeasured.

### Change from the previous build

| Unmodified route | 0.2.0 ticks | 0.3.0 ticks | 0.3.0 seconds |
|---|---:|---:|---:|
| Mixed melee | 3072 | 3072 | 51.20 |
| Throw only | 2053 | 2054 | 34.23 |
| Light only | 3394 | 3394 | 56.57 |
| Heavy only | 3812 | 3812 | 63.53 |

Nine throws again delivered 18 hits. The collision change alone did little to change the advantage in this script. Compare varied starting distances, missed returns and human approaches before adjusting damage.

### Next hands-on check

Ask a first-time player to identify which way the Hook will land. Observe a forward roll with landing room and another near a wall. Compare the player's explanation of a failed dodge with the exact recorded impact. Test the difference between walking out of reach and evading in place. Keep production gates open until hands-on review.

## 0.2.0 candidate · 26 December 2026

The four builders started from [5216a25](https://github.com/mrcalzon02/Crimson-Sonata/commit/5216a257a669acf8f63754976808842f9b5d488c). The archive tree matched `fd9deda703fc1853f429505bd4a872a568898e2f`. The original rules and browser smoke tests passed before integration. The checkpoint format and weapon damage values are unchanged.

### Reproduce the checks

Run `node tests/checkout.cjs` from the repository. Node 24.24.0, Playwright 1.62.1 and headless Chromium 158.0.8127.0 were used. The browser suites need the Playwright module and a compatible Chromium. Set CHROME to the executable path if using a separate binary. Set SHOTS to an existing directory outside the checkout for optional captures. The game itself has no dependency on these tools.

| Check | Result |
|---|---|
| Rules | Passed graph, spending, refund, 20 individual keystones and weapon flight tests |
| Combat | Passed nine-tick buffer boundary, crossing, two walls, roll catch on tick 43, overkill, flask interruption and same-tick resolution |
| Replay | Passed wraparound, trace retention, immutable history, cancellation, quarter speed and resume against a control duel |
| Strategies | All four scripted routes below cleared both phases |
| Training display | Passed target feedback, timing labels, stable paused frame and canvas transform |
| Integrated controls | Passed keeper lock, reset, trial isolation, damage beyond 320 without rewards, playback input suppression, exit and retry |
| Original hunt | Passed Ward, Hive, death, retry, victory, replay while carrying cargo, delivery, forge and reload |

The first visual review showed the painted hunter behind the playable figure and an interaction label obscured by the character. The playable Hive now crops the painting and places labels above the scythe. Reviewed the revised 1280 × 720 capture.

### Scripted encounter comparison

Run `node tests/strategies.test.js`. Each hunter starts with no investments or forge upgrade. The script dodges with at most ten windup ticks left, attacks during recovery and reserves stamina for one dodge. The melee routes approach during recovery. Throw uses the same defensive rule and allows throws at close range. Every run ended with 100 HP, one unused blood charge and both flasks.

| Route | Ticks | Simulation seconds | Attacks | Hits |
|---|---:|---:|---:|---:|
| Mixed melee | 3072 | 51.20 | 12 | 12 |
| Throw only | 2053 | 34.22 | 9 | 18 |
| Light only | 3394 | 56.57 | 18 | 18 |
| Heavy only | 3812 | 63.53 | 9 | 9 |

Both passes landed on all nine throws. Perfect timing and the chosen recovery thresholds favor specific routes. These runs establish repeatable clears and a reason to check the return paths with players. They do not establish player difficulty or the optimal strategy.

### Hands-on review still open

Observe a new player finding training, identifying the return hit, recognizing an interrupted drink and recovering from death. Record which attacks felt unreadable, which were mistimed and whether the player could predict a catch during a roll. Repeat with melee and throws. Confirm directional cues, controller behavior and display latency separately. No production gate was closed by this checkout.

## 0.1.0 baseline

### Source and art

On 26 December 2026 the two original project documents were copied byte for byte into [foundation](foundation/) at commit c28d2a30a29f8363e48362c546d2c31e73f2dd56. Both Git blob IDs were verified before removing the original working copies from the prior project's branch. Historical wording in the archive describes the planning stage. The current plan supersedes it.

| Foundation file | Git blob |
|---|---|
| DESIGN_BIBLE.md | f9db5b1fee6ced57e833aa3ccd21c683a76b528d |
| MASTER_DEVELOPMENT_PLAN.md | 89712d2eb13a87d53b782b78107608094bf95d76 |

Seven original AI-generated concept sheets were made for this project on the same date. The five numbered sheets each contain six composition studies indexed by the [campaign atlas](ZONES.md). The Hive is a separate key painting. The Hunter sheet explores silhouette, costume and movement. These are proposals pending art review. The browser uses the Hive and two panels from 01-06 as temporary scenery. Figures, weapon and combat marks are drawn with Canvas. The prototype uses no production meshes, audio, fonts or third-party runtime packages. The [audio recordings](../audio/README.md) are stored separately for review.

### Local checks

- Run `node tests/rules.test.js` from the repository root. Passed under Node 24.24.0. Checks reciprocal links, point budget, disconnected refunds, frame windows, all 20 individual keystones, throw travel, moving catch, wall reversal and hit limits.
- Optional integration test needs Playwright and Chromium. Run `node tests/browser.cjs` with Playwright available to Node and set CHROME to an executable if the default bundled browser is absent. Set SHOTS to an existing directory for screenshots. Passed in headless Chromium using an external test-only browser binary. The test drives menu inputs and advances the simulation directly. It is not a real-time human playtest.
- The automatic hunter died on idle, retried, then cleared both phases, returned cargo, lit the clinic, honed the scythe and reloaded the save. Trial points remained separate. An earlier version at 27 stamina/second stalled in phase two using this strategy. At 38 the strategy completed the encounter. Reassess with players before treating this as balance evidence.

### Open at baseline

The prototype compresses two zones and a refuge into three screens. There is one enemy, one contract, one forged improvement and one local checkpoint save. Blood is an encounter allowance refreshed on retry. The prototype does not yet model corpse harvesting, factions, economy, backup recovery, full 3D movement, real cloth or body simulation, controller support or audio. A local save can be lost if browser data is cleared. Practice builds are intentionally temporary. Validate every combined keystone interaction before content lock.

Next manual run should measure time from input to first pose, directional dodge readability, heavy commitment, throw catch visibility and repeat-attempt fatigue. Compare melee-only and throw-heavy runs. Check text at 1280×720 and 1920×1080. Observe a new player reaching the keeper and finding the restored forge without verbal coaching.
