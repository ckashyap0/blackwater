# Floors 2 and 1: the shared look (one page)

Both floors are the bottom of the same 1962 works. Floor 2 is the clean-water end (the clearwell and the pumps that send water to town). Floor 1 is below it: the valve that decides what reaches the town. Players should feel they are going deeper into one building, not visiting two themes.

Scale: 1 stud is about 0.3 m. Walkways, doors and stairs are built about 1.3x real size so four R15 players and phone thumbs fit (doors at least 8 studs wide where the crew walks together, stairs 6 wide, risers 0.8, no ladders on the main route).

## One building, one age
- Built 1962, last refit 1996 (single-lever taps, later float switches, lay-flat hoses, a few plastic labels over brass ones). Abandoned since: 30 years of damp.
- Every room answers three questions in props: what it is for, who worked here (a mug, a rota, a hand-written tag), how long it has been left (tide lines, rust runs, scale, sagging paper).

## Materials (Blender, colour + normal + roughness per kit)
| Surface | 1962 finish | 30 years on |
|---|---|---|
| Walls (rooms) | painted block, two-tone: cream or pale green above a dark green or grey dado about 4 studs high | paint peeling in sheets below about 5 studs, white efflorescence, black mould in corners above the waterline |
| Walls (water halls) | board-marked cast concrete | tide-line bands (several, the oldest faintest), calcite straws and curtains, wet dark streaks under every joint |
| Floors | power-floated concrete, green or red floor paint in rooms, worn walking lines | silt in corners, oily sheen against walls, wet darkening near water |
| Steel | machinery grey or Navy grey, valves and handwheels 1962 red, rails safety yellow | red chipped to grey primer at hand height, rust tears from every bolt and flange, tubercles on cast iron |
| Brass and bronze | nameplates, valve plates, gauge bezels | green-black patina, still legible |
| Grating | galvanised | dull grey, brown at the bolts |
| Signs | white plates with red DANGER / yellow CAUTION / green SAFETY FIRST / blue NOTICE bands, stencilled room names | bleached, red gone pink, one sign hanging by one screw |
No part-built props within 10 studs of a player. Parts only for flat walls, floors and colliders, and those get chamfered trims, skirting and wear decals.

## Light
- Practical sources only: T12 fluorescent strips with enamel reflectors in rooms (4100 K, flat, some flickering, tube ends black), RLM domes on long stems in big halls (incandescent warm, or one bank of blue-green mercury vapour per hall), caged bulkheads on stairs and shafts.
- Warm pools fading to dark. No more than about 20 studs of dark between pools on the route. Light the far wall, not only the floor, so dark column silhouettes read against it.
- Fog darker than the lit surfaces (never bright grey fog). Haze only near water.
- The next goal always has its own light (a lamp over the door, a lit gauge, a glowing panel).

## Sound
- Each room: one bed (ballast hum, deep water hum, drip echo, ventilation) plus 2 or 3 spot sounds on real objects (a ticking starter, a dripping gland, a check valve slamming).
- Loud rooms sit next to near-silent ones on purpose (the pump hall beside the clearwell; the valve hall after the feed gallery hum). When a machine cuts, the silence is the warning.

## Water (both floors use the same kit)
- Two layers only: an opaque dark depth part plus one surface part (SmoothPlastic, transparency .2 to .5). Never Glass, Reflectance .2 or less.
- Two scrolling ripple Textures on the surface (different tiles, opposite directions, modulo wrap). Blender ripple and caustic sprites.
- Fake reflections: a Blender-mirrored copy of the room's big shapes (columns, lamps, the valve) under the surface. Static only. This is also where Marty lives.
- Caustics on crossed Beams or scrolling Textures on walls and ceilings near open water.
- Drips with splash rings, pours as Beams with streak textures plus a splash emitter.
- Falling water leaves a dark wet band that dries over about 60 s; rising water puts lamps out (BWLamp).

## Black water
- Always the same: an oily, light-hungry film that runs along drains toward lit torches and snuffs them (Floor 3's rule). It never kills. On Floors 2 and 1 it is quieter and closer: it waits in channels and pools, and the crew learns that light both helps and draws it.

## Marty
- Floor 2: "Control", a calm intercom voice from wall horns (3D sound from the nearest horn, sometimes from a horn nobody is near). Procedural and polite, knows things it should not, slips once per scene into 1974. Glitches before it lies. Never shouts.
- Floor 1: in person, ankle deep in the black pool at the valve, then gone after the choice.
- Voice: a real reader or Kokoro/Piper, 2 or 3 voices for the owner to pick; muffle and hiss made in Roblox (Equalizer, Distortion).

## Horror rules (from the research)
- Show less: the figure lives under the water line, seen by one player at a time.
- Teach before pressure: the crew walks each room calm before anything happens in it.
- A room changes on return (drained floor, tide lines, a lost glove).
- Scares are driven by state (looking down, lamp lit, still water), not by a fixed timeline.
- No safe corner during a set piece, no pointless branches, no constant silence or constant noise.
