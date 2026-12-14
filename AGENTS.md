# AGENTS.md: rules for Codex in the BlackWater repo

Codex reads this file on every run. CLAUDE.md is the full project guide; this file holds what every Codex run must follow, above all for visual and level work.

## The owner's standard
The owner cannot stress enough how lacking first iterations usually are. Floors must be genuinely amazing, with real depth: not artificial, not superficial, not decoration piled on. Nothing anywhere may look cheap or blocky. That covers shell walls, floors, columns and trims as well as props. Use bevelled or meshed edges, real materials and textures, and wear. A surface that reads as a flat Roblox part is not finished.

You cannot see what you make. For any visual or level output:
- Check it against the room's reference sheet (named in the prompt, under tasks/) and against the quality bar below before you hand back.
- List what you could not judge without seeing it.
- In a review, flag anything that would read as blocky, flat, empty, floating, sunk, overlapping or unpolished, not only bugs.

## Code rules
- New files use `--!strict`. Existing files keep their type mode.
- Run StyLua and Selene only on files you change. Never format the whole tree: it breaks the Studio and git checksum checks.
- Inside the sandbox the Rokit shims fail. Use the real executables: `C:\Users\chinm\.rokit\tool-storage\kampfkarren\selene\0.33.0\selene.exe` and `C:\Users\chinm\.rokit\tool-storage\johnnymorganz\stylua\2.6.0\stylua.exe`.
- Never touch the `BW28_*` work or `Workspace.BlackWater_Floor4_Props`. Never edit unrelated scripts.
- Never Studio, never Blender, no network, no commits on the working branch, no pushes. The server validates everything a client sends: pair networking or data work with the security rules in CLAUDE.md.
- Studio-only debug helpers must never be reachable by players: server-only, behind `RunService:IsStudio()`.

## Floor quality bar (owner, 2026-12-13)
Applies to Floors 2 and 1, and to any future rebuild. The owner wants each floor to clearly beat the bare minimum, not just avoid flaws. A floor counts as done only once every line below is proven, with evidence.

### Look: what "vivid and realistic" means here
- Real plant, real age. Every room answers three questions: what it is for, who worked here, and how long it has been neglected. Show the answer in props: worn paint at hand height, rust runs under bolts, limescale at pipe joints, tide lines on walls, taped-over labels, a mug on a ledge, a 1996 rota still pinned up.
- No block props. Every prop a player can walk within 10 studs of is a Blender mesh with chamfered edges, real proportions and Blender textures (colour plus normal plus roughness). Parts are fine only for flat walls, floors and colliders.
- Pipes run somewhere: every run starts and ends at equipment, a wall sleeve or a flange cap. Supports every 8 to 12 studs. Valves have handwheels, tags and lockout hasps.
- Layering: big shapes (tanks, columns, walkways), then medium shapes (pumps, panels, ladders, rails, cable trays), then small detail (signs, bolts, gauges, papers, puddles, drips). Each room gets all three layers.
- Light: practical sources only, warm pools fading to dark, with some light visible from every point so players always have a next goal. Volumetric haze where water is. Shadows on.
- Sound: every room has a bed (hum, drip, flow, ventilation) and 2 or 3 spot sounds placed on real objects.
- Water: layered animated surfaces, Blender ripple and caustic textures, wet darkening on nearby floors and walls, drips with splash rings, and fake reflections from mirrored geometry under the surface. Never Glass and never high Reflectance.
- Motion: something moves in every room (fan, gauge needle, swinging chain, dripping, flickering tube, water flow).

### Play
- Each job is a different physical action that fits the room (crank, lever, pump, sync, read a gauge, follow a pipe, carry a part). No two jobs in a row use the same verb.
- Players always know the next goal from the world itself (light, sound, signs), not only from the objective bar.
- Traversal: no snag edges, no invisible bumps, stairs and ladders that work first try for R15, phone and gamepad, doorways at least 8 studs wide where the crew walks together, and no spot where a player can fall out of the map or get stuck.

### Proof required before "done"
1. Play-mode screenshots from fixed camera spots in every room, compared against the reference images and the Floor 3 dosing room. Report each one.
2. A script check finds 0 floating, sunk or overlapping props (gap under 0.05 studs, overlap under 0.1).
3. Count block parts against mesh parts per room, with no player-reachable block props left.
4. A scripted walk of every path, plus a full run solo and a 4-player run in Studio, with phone controls tested.
5. A blind critic agent sees only the screenshots and lists the 10 worst things. Fix them and repeat until the critic finds nothing major.
6. Console clean, dev checks pass, and the next floor loads.
Build one room at a time and show the owner each room before starting the next.


### Process (owner, 2026-12-13)
- Research first: before building a floor, research real water-plant rooms (clearwells, pump halls, valve chambers, chlorine rooms, how 30 years of neglect looks) and great horror level design. Write a one-page reference sheet per room (layout, hero props, materials, wear, light, sound, the moment it creates). Show the owner before building.
- Agents: use them for Blender prop kits per room (in parallel), research, the blind screenshot critic, and the traversal walker. Only one session places things in Studio.
- Codex: use gpt-6.3-astra (OpenAI, Dec 2026) much more on these floors: review every floor script, the tricky logic (rising water, valve choice, PushBack, traversal), camera and water math, and a second read of the traversal test results. Read-only or in a worktree, as CLAUDE.md says. It cannot touch Studio or Blender. Check the CLI accepts the id first (codex exec -m gpt-6.3-astra).

## Floor 1 (the Main Valve and the ending)
### Owner decisions (2026-12-13)
These answer the open questions above. They win over any earlier recommendation.
1. Marty is gone after the choice in both endings. No third chase.
2. One player can break the valve against the crew.
3. Coins on top of the normal escape bonus: ending A (open, pod) +10, ending B (break, climb) +30.
4. Town ending, both endings: a detailed town scene at dawn with mist, held on a weathered green road sign reading BLACKWATER / CITY LIMITS / POP 2,724 / ELEV 412 (about 3 s). Then cut to a kitchen at sunrise: someone half awake fills a glass at the tap. In ending A the glass fills with black water and the shot cuts to black before they notice. In ending B the same shot fills the glass with clear water.
5. Water must look realistic: layered animated surfaces, Blender ripple and caustic textures, lighting. Roblox has no fluid simulation, and Reflectance only mirrors the sky, so fake reflections with mirrored geometry under the surface.
Voice (tape, radio mimic): same route as Floor 2: a real person reads the lines, or a free local text-to-speech model (Kokoro or Piper). Make the muffle and hiss in Roblox.

### Room targets (vivid brief, owner 2026-12-13)
Read Floors/Floor Quality Bar.md in the vault first. It holds the bar and the proof list.
- Landing: knee-deep water, oily and dark, with floating debris (a hard hat, paper, a foam cup). The crew board on a cork panel holds four sheets: 1962, 1974, 1996, and a fresh NEW CREW - TODAY sheet with the players own names. Marty clipboard lies face down on a dry crate. A flickering tube, a broken clock stopped at 3:12.
- Sump gallery: two sump pumps with discharge hoses, float switches, oily rainbow sheen on the water, rust tears down the walls. Pumping visibly lowers the water and leaves a wet tide line.
- Feed gallery: low, dark, a tangle of cable trays and old switchgear with brass labels, ozone smell implied by blue arcs. Black water moves along floor channels toward torches. Breakers are heavy throw levers that clunk.
- Valve hall (centrepiece, 60x30x50): a cathedral of iron. The main valve is huge, two storeys of flange and bolts, two great handwheels 24 studs apart, painted 1962 red now chipped to grey primer, a brass plate BLACKWATER TOWN MAIN. Lamps come up bank by bank for the reveal. Black water ankle deep around the base. An isolator lever in a caged wall box with a broken seal.
- Pod bay: a small rusted escape car on rails, a dim amber lamp, a seat for four, a lever with a worn grip.
- Overflow shaft: a tall wet concrete shaft with steel stairs bolted to the wall, rising water lit from below by sinking lamps, an alarm horn and spinning beacon, a gate at the top.
- Town (ending): a small American town at dawn in mist: wet road, power lines, porches, a water tower reading BLACKWATER. The green CITY LIMITS sign is crisp, slightly bent, with bullet dings and a sticker. Kitchen: morning light through blinds, a dish rack, a radio, a hand filling a glass at the tap; macro shot of the glass filling.

## Floor 2 (the Clearwell)
### Owner decisions (2026-12-13)
These answer the open questions above. They win over any earlier recommendation.
1. Theme: the Clearwell, centred on one thing. Every job must be purposeful and new (no repeated holds). The whole floor is hyperdetailed, and the jobs must fit together and be fun.
2. Marty is "Control": a muffled intercom voice that does not sound flat. The owner has no paid voice plan. Voice sources, in order: a real person reads the lines, or a free local text-to-speech model with an open licence (Kokoro or Piper), tested in 2 or 3 voices for the owner to pick. Make the muffle and the tape hiss in Roblox with sound effects (Equalizer, Distortion), not in the file. Use the same route for the shift tapes and any other voice.
3. A player the refill catches fades out and wakes on the gallery unhurt (PushBack). Nobody goes down.
4. The chlorine job is forced. The crew cannot refuse, because a refuse path would need a second ending. The 1962 notice stays beside the lever.
Quality bar: no block-built props, nothing floating or sunk, no awkward movement anywhere. The floor must clearly beat the Floor 3 dosing room.

### Room targets (vivid brief, owner 2026-12-13)
Read Floors/Floor Quality Bar.md in the vault first. It holds the bar and the proof list.
- Arrival landing: a clean painted corridor that feels wrong after the floors above. Cream gloss walls to waist height, a green floor with a worn walking line, a CONTROL intercom box with a grille and a red call lamp, a framed 1962 commissioning photo, and a fire point with a dented extinguisher. Quiet except a deep water hum.
- Clearwell (centrepiece): a vast dim cathedral of concrete columns standing in still, glass-clear water. Rows of columns fade into darkness. Mirrored column bases under the surface, slow caustic light on the ceiling, depth markers painted on columns (0.5 m steps), a gallery walkway with galvanised grating and yellow handrails, condensation drips plinking into the water. After draining: wet sheen on the floor, silt in the corners, puddles, a lost torch and a 1974 glove on the floor.
- Chlorine room: tiled walls, ton cylinders on a weighing scale, cylinder valves with yokes, a gas detector reading 0.0 ppm with a green lamp, PPE lockers, an emergency shower, the 1962 DO NOT ISOLATE notice in a frame beside the lever, yellow-stained grout. Goes dark on cue.
- High-lift pump hall: three big blue pumps on plinths, motors with fan cowls, pressure gauges, priming cups, a mimic panel with lamps, cable trays overhead, an overhead crane rail, a drip tray under every gland. Vibration and a rising whine as pumps start.
- Inlet mouth and outlet: a huge penstock gate with a geared wheel, rusty guides, a staff gauge, and a flow that roars when open. The two outlet wheels are 40 studs apart and lit by one lamp each, so the crew is split between two pools of light.

## Taste (from CLAUDE.md)
- Grounded, dim, worn and quietly uncanny: "realistic, but not too realistic."
- Detailed believable props placed with intent, and uncluttered UI. Never strip finished scenery.
- Props sit on the ground. Nothing floats, sinks or overlaps. Pipes connect, with flange caps on open ends.
- Practical lights only: warm pools fading into dark. Walls and floors greyer, with only a little green.
- Clean HUD with centered, even text, in the lobby UI style. Short Quart fades, no bouncy easing.
- No visible white first-person hands. Lobby stays third-person. Game stays first-person.
- Player text: short objectives, darker and longer lore, light gore.
