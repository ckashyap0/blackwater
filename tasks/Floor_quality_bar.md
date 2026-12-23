# Floor quality bar (owner, 2026-12-13)
> **For new work on Floor 3, `R63_quality_bar.md` (23 December) comes on top of this: numbers, tests and pictures for every new piece. The stricter line counts.**

Applies to Floors 2 and 1, and to any future rebuild. The owner wants each floor to clearly beat the bare minimum, not just avoid flaws. A floor counts as done only once every line below is proven, with evidence.

## Look: what "vivid and realistic" means here
- Real plant, real age. Every room answers three questions: what it is for, who worked here, and how long it has been neglected. Show the answer in props: worn paint at hand height, rust runs under bolts, limescale at pipe joints, tide lines on walls, taped-over labels, a mug on a ledge, a 1996 rota still pinned up.
- No block props. Every prop a player can walk within 10 studs of is a Blender mesh with chamfered edges, real proportions and Blender textures (colour plus normal plus roughness). Parts are fine only for flat walls, floors and colliders.
- Pipes run somewhere: every run starts and ends at equipment, a wall sleeve or a flange cap. Supports every 8 to 12 studs. Valves have handwheels, tags and lockout hasps.
- Layering: big shapes (tanks, columns, walkways), then medium shapes (pumps, panels, ladders, rails, cable trays), then small detail (signs, bolts, gauges, papers, puddles, drips). Each room gets all three layers.
- Light: practical sources only, warm pools fading to dark, with some light visible from every point so players always have a next goal. Volumetric haze where water is. Shadows on.
- Sound: every room has a bed (hum, drip, flow, ventilation) and 2 or 3 spot sounds placed on real objects.
- Water: layered animated surfaces, Blender ripple and caustic textures, wet darkening on nearby floors and walls, drips with splash rings, and fake reflections from mirrored geometry under the surface. Never Glass and never high Reflectance.
- Motion: something moves in every room (fan, gauge needle, swinging chain, dripping, flickering tube, water flow).

## Play
- Each job is a different physical action that fits the room (crank, lever, pump, sync, read a gauge, follow a pipe, carry a part). No two jobs in a row use the same verb.
- Players always know the next goal from the world itself (light, sound, signs), not only from the objective bar.
- Traversal: no snag edges, no invisible bumps, stairs and ladders that work first try for R15, phone and gamepad, doorways at least 8 studs wide where the crew walks together, and no spot where a player can fall out of the map or get stuck.

## Proof required before "done"
1. Play-mode screenshots from fixed camera spots in every room, compared against the reference images and the Floor 3 dosing room. Report each one.
2. A script check finds 0 floating, sunk or overlapping props (gap under 0.05 studs, overlap under 0.1).
3. Count block parts against mesh parts per room, with no player-reachable block props left.
4. A scripted walk of every path, plus a full run solo and a 4-player run in Studio, with phone controls tested.
5. A blind critic agent sees only the screenshots and lists the 10 worst things. Fix them and repeat until the critic finds nothing major.
6. Console clean, dev checks pass, and the next floor loads.
Build one room at a time and show the owner each room before starting the next.


## Process (owner, 2026-12-13)
- Research first: before building a floor, research real water-plant rooms (clearwells, pump halls, valve chambers, chlorine rooms, how 30 years of neglect looks) and great horror level design. Write a one-page reference sheet per room (layout, hero props, materials, wear, light, sound, the moment it creates). Show the owner before building.
- Agents: use them for Blender prop kits per room (in parallel), research, the blind screenshot critic, and the traversal walker. Only one session places things in Studio.
- Codex: use gpt-6.3-astra (OpenAI, Dec 2026) much more on these floors: review every floor script, the tricky logic (rising water, valve choice, PushBack, traversal), camera and water math, and a second read of the traversal test results. Read-only or in a worktree, as CLAUDE.md says. It cannot touch Studio or Blender. Check the CLI accepts the id first (codex exec -m gpt-6.3-astra).
