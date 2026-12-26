# Crimson Sonata — foundational game design bible

**Working title:** Crimson Sonata  
**Genre:** third-person high-fantasy cosmic-horror action RPG / Soulslike (third-person presentation proposed)  
**Owner concept:** Christopher Michael Vardeman, recorded December 26, 2026  
**Status:** original project concept and development planning; no engine selected, code written, assets produced, or release date committed.

## 1. The world: owner-established premise

Nyon is a world already lost to an invading force from beyond the moon. The invaders are otherworldly, tentacled abominations from another dimension; their corruption spreads through everything they touch. Humanity has been driven from the pale, dark upper world, where a blood-red moon shines over the remnants of a destroyed twenty-first-century civilization. The surviving world is a collision of high fantasy, civilization in ruin, and cosmic horror.

The **Luminous** are immune to the corrupting essence. Those who learn to hunt and destroy the invaders become **Blood Hunters**. They consume the blood of their defeated enemies to fuel their own supernatural powers and bring the invaders to heel. The central tension is not simply survival: the only people able to fight back are sustained by the very creatures that would consume humanity, Nyon, and ultimately the universe.

The protagonist is an adult woman, conceived as a scythe-wielding hunter (provisional interpretation of dictated “side wielding”). She awakens in an ancient medical ward amid the dead. Who she was, why she survived, and why her awakening occurred are unanswered questions. She encounters the remaining survivors and discovers **the Hive**, a subterranean structure that shelters the last of humanity. It becomes her refuge, a living community and the operational hub for excursions to the surface.

Her mission takes her through many and varied lands on Nyon. She hunts monsters, explores ruined settlements and wilderness, develops her weaponry and armor, grows as an RPG character, and builds or damages relationships with the Hive's competing factions. Some missions involve guarding or destroying supply shipments and returning scarce materials from the surface. The survival of the Hive depends in part on her successes.

## 2. Experience pillars

1. **A hunter's dance:** deliberate weapon movement, readable danger, precise timing and demanding but fair encounters. The scythe's broad gestures and recovery are part of her recognizable silhouette. Each style should have distinct timing, reach and resource trade-offs in purely fictional game systems.
2. **Blood as power and temptation:** defeated creatures create a finite opportunity to gather blood, which fuels active supernatural abilities. The Luminous are genuinely immune to the corruption; don't quietly undo that established lore with a generic corruption meter. The danger can come from resource scarcity, escalating enemy attention or political consequences instead.
3. **A living refuge:** the Hive is a traversable human settlement, not a menu. People remember the hunter's choices; supply arrivals, repairs, occupied rooms and conversations show the state of the community.
4. **Expedition and return:** choose a destination or contract, descend into danger or travel to the surface, fight/explore/scavenge, then return before losing what matters. The return is a payoff: people, supplies, new paths and opportunities rather than just a currency deposit.
5. **An impossible world:** modern ruins and fantastical forms coexist. Architecture and artifacts hint at the life Nyon once supported. The invaders should have an alien aesthetic and ecology instead of a familiar monster catalogue painted red.
6. **Original identity:** ominous, elegant and strange; a game that borrows a genre's discipline but establishes its own voice, world, combat, visuals, sound and terminology.

## 3. Proposed gameplay loop

Hive planning → choose mission, route, equipment and supplies → upper world expedition → deliberate combat and exploration → obtain blood, scarce resources, discoveries or mission cargo → return/extract → upgrade equipment, invest RPG points, interact with factions → witness changed Hive services or story → next excursion.

Combat resources (proposed, to be tested): vitality, exertion/stamina, and a distinct blood reserve. Blood reserve replenishment follows authored enemy/encounter rules; avoid infinite harvesting from harmless repeated spawns. Active skills offer different tactical options, not just a damage multiplier. Basic combat must remain viable without a full blood reserve.

Combat verbs: movement, lock-on, dodge, light/heavy attack patterns, guard or parry if the selected style allows it, charged or special ability, healing interaction, and readable status effects. Build a small high-quality set before expanding. All weapon behavior is fictional software/game animation; not physical construction guidance.

Equipment and RPG systems (proposed):
- Weapon identities, armor silhouette, meaningful upgrade branches, and a limited set of abilities; upgrades change decisions, not only numbers.
- A readable character sheet with health, stamina, blood capacity and style-related attributes; explicit per-level costs and reversible test tuning.
- Mission-earned consumables and inventory, with scarce materials that have clear origins and destinations. The player must be able to see why a resource is valuable.
- Failure should preserve earned narrative state while putting excursion resources or an authored recovery opportunity at risk. Exact death/checkpoint rules remain undecided until tested. Do not use permanent losses or excessive travel to conceal a lack of challenge.

## 4. Adult protagonist and character art direction

The owner's visual concept is a stylized, striking, voluptuous adult female lead with a curvy silhouette, pronounced bust and hips, and expressive secondary motion. Keep her immediately recognizable, physically expressive and distinctive even at a distance. She is a capable Blood Hunter rather than a passive object in the story.

Proposed implementation: a configurable secondary-motion system for body, hair, fabric and accessories. Amount, damping and collision are artistic animation parameters; design movement to look cohesive with locomotion and combat, with no clipping or distracting camera behavior. Provide a reduced-motion option and preserve costume/armor fit, clear attack silhouettes and combat readability. Outfit range can include practical field wear, ornate high-fantasy armor and more flamboyant cosmetic variants without changing the player's ability to read threats. Identity, name, age beyond adulthood, voice and specific character history remain open.

## 5. The Hive

Owner-established: underground structure holding the last human survivors. Proposed initial sections:
- **Medical ward:** awakening, early survival and mystery; a credible place where humans once fought to remain alive.
- **Common refuge:** survivor NPCs, public notices, everyday life, dialogue and reputational feedback.
- **Workshop and quartermaster:** equipment repair/upgrades, expedition purchases and returning cargo.
- **Hunting muster:** contract board and route selection; Luminous or Blood Hunter contacts.
- **Stores and logistics:** finite shipments of food, salvage and rare materials, visible arrivals and expenditures.
- **Sealed/neglected areas:** narrative discoveries and later expansion.

Faction roles, not yet canonical names: medical custodians, expedition hunters, logistics collective, craftsmen and a political or spiritual authority. Faction reputation must affect meaningful mission or dialogue choices, material access or community outcomes. Avoid a single abstract approval meter that every faction shares. Provide visible consequences, allow competing loyalties, and avoid trapping players into one optimal faction through hidden requirements. No full settlement simulation in the first playable slice.

## 6. Regions and enemies

Owner-established: many distinct lands under the blood-red moon, remnants of a destroyed 21st-century world. Proposed regions for later development:
- **Waking Ward and breach:** intimate tutorial space, ruined clinical architecture, early signs of corruption.
- **Ruined urban district:** hollow towers, deserted transit spaces, overgrown streets, a survivor cache.
- **Pale woodland:** twisted plant forms, scattered dwellings, changing sightlines and ambushes.
- **Flooded industrial basin:** half-submerged human infrastructure and a different traversal rhythm.
- **Moonward wastes:** alien geometry increasingly intrudes into familiar space. Reserved for later story and exploration.

Enemy concept families (proposed, unnamed in canon): corrupted former inhabitants, quick stalkers, rooted or terrain-bound growths, large alien forms and unique bosses. The enemies should differ in how they move, signal danger, react to the hunter and transform the spaces around them. The first boss should teach the Blood Hunter's key skills while offering readable recovery windows. Any enemy name or backstory here is a proposal, not owner-confirmed lore.

## 7. Expedition contracts and resource economy

Each contract has a reason, issuer, route, required objective, optional discovery, risk and return consequence. Categories:
- Hunt an invader that cuts off access to a resource or route.
- Carry back a finite salvage cache or rare materials, with limited carrying capacity.
- Escort a supply convoy or survivor through the upper world.
- Disrupt an enemy-controlled or rival shipment where narrative and faction context justify it.
- Survey a new region, retrieve a missing record, investigate a survivor report.
- Protect or reopen a threatened access route.

A supply mission should change what the Hive has available: a completed delivery is reflected in inventory/services or visible activity. A player who declines one mission should not automatically lose a week of progress. First implement one escorted or retrieved shipment with a meaningful observable result, then build more contracts on the same authored state model.

## 8. Story, tone and world knowledge

The opening ward introduces a mystery through environmental detail and dialogue, not an encyclopedic exposition speech. The protagonist is learning what happened, as is the player. The survivors do not all know the same things. Record who knows what, how they learned it, and how faction allegiances shape their claims. Reveal the origin of the Luminous and the invaders progressively. Avoid making every character prescient about the player's later revelations.

Visual tone: red moon, pale and dark surface landscapes, warm human light underground, aged architecture and unsettling supernatural contrast. Music direction: wholly original dark orchestral and ambient textures, haunting recurring motifs and restrained environmental sound; no copied music. Cinematic effects should enhance readability rather than obscure it.

## 9. Open owner decisions

- Is “scythe” the intended signature weapon, and should other families later be playable?
- How does Nyon relate to Earth, if at all? The ruined 21st-century civilization is canon; its ultimate identity remains open.
- Why are the Luminous immune, and what exactly makes a Blood Hunter?
- Is the protagonist uniquely special, or one of many Blood Hunters? What is her name and pre-awakening history?
- What is the role and origin of the moon and the invading dimension? What public myths contradict the true answer?
- Desired campaign scale, platform and engine; relationship to Reverie VR or other projects if any.
- Death/recovery rules, co-op versus strictly single-player, accessibility and final rating targets.
- Faction names, complete world map, enemy/boss cosmology and eventual ending.

The [master development plan](MASTER_DEVELOPMENT_PLAN.md) turns this premise into staged implementation and acceptance. Future additions distinguish confirmed canon from proposals and protect the central identity of the project.
