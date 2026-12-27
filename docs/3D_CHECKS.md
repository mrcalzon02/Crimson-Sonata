# First Hunt 0.2.0 · Godot 4.8

Run `godot --headless --fixed-fps 60 --path prototype --script check.gd` from the repository root.

Ten checks passed on Linux headless. The test drives the player capsule through the Ward exit and checks camera activation and keeper interaction. It repositions the Hunter for combat, checks both throw passes, death and retry, verifies the cache stays locked and takes a Bell wave at the patrol edge. It injects roll timing and queues throws to defeat the boss, then repositions for pickup and delivery. This checks gameplay state. Walking both routes with normal inputs and judging camera comfort require a graphical session.

The first automated clear exposed a safe spot outside the patrol area. The Tollkeeper now telegraphs a narrow Bell wave there. Verify readability and balance with a player.

The Hunter study guided the silver hair, armor, split coat and crescent. The Hive study guided amber galleries and the suspended lift. The first two panels of 01–06 guided the curtained ward beds and arched tram wreck. All geometry is procedural. Ward and Hive share one compact space. The galleries are scenery.

G00–G02 and G04–G05 have partial evidence. All gates remain open. Next verify shaders, framing, both routes, collisions and performance on a display, then test a desktop export. Full controller support, stairs, authored animation, normal enemies, shortcut, persistence, campaign systems and audio remain open.
