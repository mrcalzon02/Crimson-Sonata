# First Hunt • combat and the Blood Atlas

## Scythe

All times are ticks at 60 Hz. Inputs buffer for nine simulation ticks. Costs apply on start. Dodge protection starts on tick 3 and lasts 12 ticks before modifiers. Neutral stamina recovery is 38 per second, capped at 100 before upgrades. Locked actions prevent passive recovery.

| Input | First effect / duration | Cost | Base behavior |
|---|---|---|---|
| J · light | 7 / 21 | 16 stamina | 18 damage, 146 reach |
| K · heavy | 22 / 48 | 31 stamina | 39 damage, 172 reach |
| R · Returning Crescent | 8 / 16 plus flight | 28 stamina | 14 outward, 23 inbound. One hit per pass. |
| Space · dodge | 3 / 29 | 24 stamina | Travel 175 over the first 18 ticks |
| Q · blood | 12 / 38 | 1 charge | 60 direct damage at any range |
| F · flask | 25 / 52 | 1 flask | Restore 45 health up to cap. A wound before tick 25 consumes the flask and cancels the heal. On tick 25 the heal resolves first. |

The keeper grants Returning Crescent automatically before the first Atlas point can be spent. This core art is outside the 400 optional nodes. The weapon travels 17 units per tick for up to 25 ticks or until the arena boundary. It comes back at 23 units per tick toward the current hand position. After release recovery, move or dodge to change the return line. No melee or second throw until caught. The forge adds five damage to each standard melee hit. No charged input or other weapon is implemented.

The Tollkeeper has 320 health. Above half it alternates Hook (39 ticks, 45 damage) with Crush (67, 70). At half it cycles Backlash, Hook, Backlash, Crush. Backlash takes 28 ticks and deals 39. Recovery windows are 45, 62 and 29 respectively for Hook, Crush and Backlash. The floor bar and arrow show the committed side. Hook reaches 166 units, Crush 218 and Backlash 187. The outermost point counts as a hit. The next windup aims again.

The Hunter stops 60 units from the Tollkeeper when walking. A roll can pass through if there are at least 60 units of landing room on the far side. A roll that ends inside the body settles on the side it reached during recovery. The brass effigy remains passable. A Hunter behind the attack or beyond its reach causes a miss. In-range invulnerability produces an evasion. Only the latter triggers Mirror. A windup interrupted by Bell has no impact. The project still needs terrain-aware projectile sweeps for production.

## Training and replay

Press T in the Hive after the keeper grants Returning Crescent. The brass target stays fixed even under Undertow. Each drill starts with fresh encounter resources and the active build. Damage accumulates without awarding cargo or experience. T resets the drill. Esc returns to the same place in the Hive.

A duel retains the latest 256 events. Input time is the number of completed simulation ticks when the action was requested. Pose time is the tick when the action begins. A free action starts one tick later. A buffered action can take up to nine ticks. This measures simulation response only. Browser scheduling, rendering and display latency require separate measurement.

P pauses play and shows up to 360 recorded frames at quarter speed. P or Esc ends review early. The replay uses recorded positions, blade state, resources, animation clock and events. Combat commands during playback are ignored. Press movement keys again after review. Retry, a fresh drill or returning to the Hive discards the recording. Nothing is written to the save.

During replay press Space to pause or play. Left and right step through individual ticks. Hold Shift while stepping to move 15 ticks. The square bracket keys jump between resolved enemy strikes. A square marks a wound, a circle an evasion and a dash a miss. The caption distinguishes the two ways to miss. Each recorded impact retains its original position even if Undertow subsequently moves the enemy.

## Atlas rules

Twenty spokes of twenty nodes. The central crescent is a free root. Invest one point per node, moving radially or crossing an adjacent spoke at depths 5, 10 or 15. Refund only if every remaining node still reaches the root. The three bridge depths give triple increments. Depth 20 changes a rule. The current 320 minors and 60 notables deliberately repeat numeric effects within a discipline. The 20 keystones carry the distinct mechanics.

The proposed campaign grants one point at level 1 and one per subsequent level. Sixty points buy 15% of the graph, three complete independent spokes. Crossing near the rim can reach additional keystones at lower cost. For example, take Vessel to depth 20, cross at 15 into Thorn and follow Thorn out to 20. This costs 26 points. Trial mode has an isolated 60-point allocation and cannot grant contract rewards. Switching back restores the saved hunter.

## Keystone register

| Discipline | Keystone | Effect |
|---|---|---|
| Vessel | Second Pulse | Once per hunt, survive a fatal blow with 30 health. |
| Thorn | Briar Crown | Reflect 35 damage on each unguarded wound. |
| Reap | Red Dividend | Heavy hits restore 12 health. Flasks stop working. |
| Fervor | Last Light | Double scythe damage below 35% health. |
| Silk | Slipstream | Dodging costs no stamina. Halve dodge travel. |
| Fang | Passing Cut | Deal 22 when a dodge crosses the enemy. |
| Thread | Seam Ripper | Cancel an attack into dodge after impact. |
| Wake | Ghost Step | Gain 8 invulnerable frames but dodging costs 12 more. |
| Steel | Black Anchor | Heavy windup reduces incoming damage by 75%. |
| Bell | Toll | Heavy hits interrupt a windup once per enemy phase. |
| Orbit | Long Eclipse | Triple heavy reach. Add 14 frames of windup. |
| Flurry | Whirlwind | Light cuts strike twice for 65% each, 8 frames apart. |
| Hunger | Open Vein | Cast with 22 health when blood is empty. Cannot kill you. |
| Choir | Still Choir | Casting freezes the enemy for 80 frames instead of hurting it. |
| Suture | Transfusion | Casting heals 55 instead of dealing damage. |
| Mirror | Return Stroke | Evading a hit automatically counters for 38. |
| Vow | Glass Saint | Cap health at 1. Triple all direct attack damage. |
| Hearth | Last Refuge | Flasks replenish all stamina and grant 45 frames of safety. |
| Tide | Undertow | Casting pulls the target into melee and deals damage. |
| Dawn | Sunless | Start each hunt with two extra blood charges but no flasks. |

## Interaction tests to extend

- Glass Saint sets maximum health to one after bonuses. Revival respects that cap. Health-funded casting cannot spend the last point.
- Still Choir and Transfusion can both trigger. Either suppresses cast damage. Undertow still moves the enemy. Add a warning before spending into a redundant damage path.
- Red Dividend turns off flasks even if Last Refuge is selected. Sunless removes both flasks. Preview incompatible investments before production.
- Slipstream waives the baseline roll cost. Ghost Step still charges its 12-point surcharge. Long Eclipse extends only heavy reach.
- Later gear proposals include a light rig for distance and a plated rig for recovery under pressure. Compare time to kill, hit rate, stamina starvation, blood spending and unused points. Keep early clear routes viable with no keystones.
