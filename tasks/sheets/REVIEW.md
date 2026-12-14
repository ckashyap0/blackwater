# Floors 2 and 1: room sheets for review (2026-12-14)

Nothing has been built from these yet. Once you approve, Floor 2 is rebuilt first, one room at a time. For each room I take Play-mode screenshots, run a blind critic, run the float/overlap check and walk every path, and show you the room before starting the next. Floor 1 follows the same way.

## Decisions for you
1. **Floor 1 size.** The valve hall is at your 60 x 30 x 50 target, which leaves Floor 1 at about 130 x 50 x 90, smaller than Floors 5 and 4. Recommended: grow the valve hall to 80 x 40 x 64 (wheels stay 24 apart) and the floor to about 200 x 60 x 170, so the last room is the biggest of the game.
2. **Floor 2 has two cells.** The crew drains Cell 1 and walks on its floor. Cell 2 stays full all floor as the still mirror where Marty is seen, and the walk back runs along the wall between them. Recommended: yes.
3. **New jobs replace the plain holds:**
   - Floor 1:
     - Sump: lift a seized float rod and turn the selector.
     - Breakers: crank the breaker in, then throw the switch.
     - Valve: balance the bypass gauge before the wheels will turn.
     - Pod: ring the 3-1 bell code.
     - Shaft: two players heave the hatch.
   - Floor 2:
     - Arrival: answer the CONTROL intercom.
     - Chlorine room: find the leaking cylinder with the ammonia bottle.

   The Floor 2 drain, pump and outlet jobs stay as built. Recommended: yes to all.
4. **Control's voice.** I'll make 2 or 3 Kokoro or Piper samples for you to pick from before Floor 2's voice lines go in. A real reader is better if you have one.

Research behind these sheets: tasks/research/floor2_real_reference.md, floor1_real_reference.md and horror_level_design.md, plus your image picks in the vault (Floors/Floor 2 References.md).

---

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

---

# Floor 2, the Clearwell: room sheets

Read `00_shared_look.md` first. Research: `tasks/research/floor2_real_reference.md`, `horror_level_design.md`, vault `Floors/Floor 2 References.md` (owner image picks). Owner decisions and room targets: `tasks/Floor2_build_sheet.md` (end of file).

## Floor plan (new scale)
Today's Level2 is 180 x 40 x 122. The new floor is about **400 x 60 x 230** (Level3 is 410 x 90 x 290; Floors 5 and 4 are 351 x 229 and 312 x 205), with real height in the tank.

```
 x=0        64                                              304            404
  +---------+-------------------- CLEARWELL ------------------+-------------+
  |         |  N gallery (+24)  [DrainA]        [DrainB]  [Inlet PS-1]    |
  |  LIFT   |  .  .  .  .  CELL 1 (drained in play)  .  .  .  |  PUMP HALL |
  |  + ARR- |  .  .==baffle====================  .  .  .  .  |  (floor -6)|
  |  IVAL   |  .  .  .  .  [CHLORINE ROOM off N wall, +6]  .  |  HLP 1 2 3  |
  |  CORR-  |  .  .  .  ====================baffle==  .  .  . |  card post |
  | IDOR -> |  W gallery    ===== DIVISION WALL walk (+26) ======|-[outlet sump]
  |  (+24)  |  .  .  .  .  CELL 2 (stays full: the mirror)  .  |  E gallery |
  |         |  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  | [WheelA][WheelB]
  +---------+---------------------------------------------------+-------------+
 z: 0 (south) ............................................... 230 (north)
 '.' = column (2.5 studs square, mushroom capital), 18-stud grid, about 13 x 12 = 150 columns
```
- Heights: tank floor 0, full water 20 (about 6 m), gallery decks 24, division-wall walk 26, roof slab soffit 34, roof void and manholes to 46. Pump hall floor -6 (flooded suction, below the water), ceiling 36.
- Two cells (Ten States: two compartments so one can drain while the other works). Cell 1 (north) is drained by the crew and is the walking route. Cell 2 (south) stays full all floor: the still mirror. A wall-top walk runs between them, with full black-glass water on one side and the drained floor on the other.
- Two baffle walls in Cell 1, with openings at alternate ends and a doorway mid-length, break the hall into three lanes: real flow-path detail, and it gives the drained floor corridors, sightline breaks and alcoves (prospect and refuge).
- Fog ends at about 110 studs, so the far columns fade into dark from every viewpoint.

Job verbs in order (no two in a row the same): ANSWER (intercom) -> TURN + WAIT (drain valves, air-lock gauge) -> SEARCH + PULL (chlorine) -> PRIME + TIME (pumps, order read aloud) -> RUN (refill) -> CRANK together (outlet) -> walk back past Cell 2.

Systems to rescale (Astra job): flood `Stages` (today "7;0;2.5;5;8") become about 20 / 0 / 6 / 12 / 18 with `FailRise` 21, every Ref position, the reach `Points` along the new lanes, camera markers, the gallery checkpoint, the mirror figures, and `Level2Checks`.

---

## 1. Arrival corridor and landing (Arrival)
**Layout:** 64 long x 12 wide x 12 high at gallery height (+24), from the lift to a pair of doors (8 wide) onto the west gallery. Two side doors (single, wired-glass vision panels): a locked control room (lit, glimpsed through the glass, chart recorders still turning) and a stair down to the tank floor.

**Hero props:** the CONTROL intercom box (grey steel, a chrome grille, a red call lamp, a push-to-talk bar) on a post at the landing. A cast bronze dedication plaque (MAYOR, COUNCIL, CONSULTING ENGINEERS, CONTRACTOR, BLACKWATER WATER WORKS 1962). Framed black-and-white commissioning photos (ribbon cutting, the empty pump hall, the clearwell full and lit). A fire point: a dented extinguisher on a bracket, a pull station, a hose reel. Pipe runs along the ceiling in their 1962 colours with flow arrows (dark blue finished water, yellow chlorine, grey other).

**Materials and wear:** cream gloss block above a green enamel dado (4 studs), green floor paint with a worn walking line, a coved base. It is the cleanest place in the game, and that feels wrong: wear only at the edges: a few curling tiles, a ceiling tile with a rust ring, the plaque dark with verdigris in the letters, the photos faded cyan with a mould spot.

**Light:** surface fluorescents with yellowed wraparound diffusers (dead insects inside), even and calm. The control room glows behind its glass.

**Sound:** almost nothing: a deep water hum through the slab, one ballast buzz, the door closer clunk behind the crew. The quiet is the point after Floor 3.

**Moment:** the call lamp flashes. Control answers by name, politely, from the grille.

**Job (new):** ANSWER: press and hold the talk bar while the lamp flashes (radio is off on this floor, so the intercom is the voice). Control gives the first order. Every later Control line comes from the nearest wall horn as 3D sound.

---

## 2. The Clearwell (Drain, Flood, the mirror beats): the centrepiece
**Layout:** see the plan. Columns 2.5 studs square with flared mushroom capitals and drop panels under a flat slab; stencilled grid numbers on each column (A1 to M12); enamel depth markers on the column rows nearest the gallery (0.5 m steps). The gallery is solid checker plate with toe boards over water (Ten States), galvanised grating only where it is over the dry stair well, yellow two-rail pipe handrails. Two roof manholes per cell with fixed steel ladders, one hatch open: a dim warm shaft of light from Floor 3 above falls on the columns.

**Hero props:** the inlet flume and penstock (sheet 5), the outlet sump with a silt stop and bellmouth (sheet 5), a float-and-counterweight level board on the west wall reading the clearwell level, overflow box with a flap valve, the drain valves A and B on the north gallery (handwheels on floor stands with gauges), the stair and two ladders down into Cell 1, smooth-nosed sampling taps on the gallery, 1996 festoon work lamps strung between columns on sagging cable (most dead: these are the pillar lamps).

**Full (start):** still, very clear water, blue-green with depth, the column bases and floor faintly visible. Every column is doubled in the surface (mirrored geometry under it). Slow caustic light on the ceiling near the open hatch. Condensation drips plink into the water and leave rings.

**Drained (after Drain):** grey-brown silt film in the low corners and around the sump, puddles in hollows, slippery green-black biofilm where the hatch light falls, tide lines on every column and wall (dark below, pale above, several old bands), rust tears under embedded steel, white soda straws hanging from roof joints, flowstone down the walls, rimstone on the floor. Lost things: a hand lamp, a 1974 glove, a hard hat. A ladder rung below the floor line in the sump.

**Light:** almost none inside, as in a real clearwell: caged bulkheads on the gallery, the hatch shaft, a few working festoon lamps, the sodium lamp on the outlet penstock at the far end as the landmark everyone can see down the column rows. No more than about 20 studs of dark between pools on the route.

**Sound:** full = near silence, slow drips, the inlet trickle, a long reverb. Draining = a deep gurgle and vortex, the drain coughing air. Drained = drips into puddles, footsteps echoing for seconds. Refill = the inlet roar and a ratchet tick from the level board.

**Moments:**
- THE MIRROR: from the gallery, looking down into still Cell 2, a player whose lamp is lit sees the reflections of the crew, and one more figure standing among them. Only that player. Splashing or moving breaks it.
- The walk back: after the outlet, the crew returns along the division-wall walk with full Cell 2 beside them. THE RECKONING: the reflection behind the last player's reflection is closer.
- The drained floor: the crew walks lanes that were under 6 m of water a minute ago, and black water moves in the floor channels toward their torches.

**Jobs:**
- Drain (exists, keep): TURN each drain valve in steps; each turn throws the gauge needle up (air lock) and the crew must WAIT for it to settle. The level board ticks down and the hall audibly empties.
- Pillar lamps: a junction-box switch on two festoon lines draws a reach off the route (lights both help and lure).
- Flood: RUN. After the pumps, the inlet opens and Cell 1 refills in steps with pauses; lamps go out under the water; anyone caught fades out and wakes on the gallery checkpoint unhurt (PushBack).

---

## 3. Chlorine room (Chlorine, forced)
**Layout:** 40 x 16 x 18, off Cell 1's north wall, up 6 steps behind a gas-tight steel door that opens outward with panic hardware. A shatter-resistant inspection window looks back into the tank. Fan and light switches outside the door by the window, with a fan-running lamp.

**Hero props:** two (or four) ton containers lying on yellow scale racks with roller trunnions, each about 2.5 x 7 studs, chimed ends, the two valves lined up vertically under a removable steel hood, fusible plugs, the tare weight stencilled on the far end; a round scale dial per rack. The connection train: container valve with the short wrench left on it, yoke clamp, auxiliary valve, coiled copper pigtail, header valve, manifold with a 0-200 psi gauge, vacuum regulator, vent line out. A wall chlorinator cabinet (glass rotameter with a float, V-notch knob, two vacuum gauges). A monorail with a hand-chain hoist and a lifting beam. A gas detector box (green lamp, 0.0 PPM). PPE lockers, an SCBA case, an emergency shower and eyewash, a red Kit B box, a crusted ammonia bottle on a shelf. The chlorinator isolator lever, with the 1962 notice in a frame beside it: DO NOT ISOLATE.

**Materials and wear:** white glazed tile walls with yellow-stained grout, chlorine-eaten metal: thick orange-brown flaking rust on every bare steel part, green-blue brass, black-green copper, bright yellow rust tears under fittings, clouded gauge glass, cracked gaskets and a split SCBA mask, brown scale in the eyewash bowl. Yellow chlorine pipe, DANGER - CHLORINE GAS on the door.

**Light:** two vapour-tight bulkheads (`ChlorLamp1/2`). They go out on cue (beat ChlorineOff).

**Sound:** the exhaust fan roar and the injector hiss, the rotameter float ticking. When the lamps die: silence, then a shuffle and a lap of water in the dark back corner (`ChlorCorner`).

**Moment:** the crew shuts off the chlorine that keeps the town's water safe, beside a 1962 notice that tells them never to do it, because Control says so. Then the lights go out.

**Job (new):** SEARCH and PULL. Take the ammonia bottle, wave it along the pigtails: the leaking container shows a thin white fume. Close that container's valve with its wrench (short strokes). Then pull the chlorinator isolator (one long pull, forced: no refuse path).

---

## 4. High-lift pump hall (Pumps)
**Layout:** 100 x 44 x 42 (floor at -6, below the clearwell water, so the pumps have flooded suction). Reached from Cell 1's east end through the outlet sump corridor and down a stair. An iron gallery wraps two sides at +12 with stairs (Great Engines Hall). The suction header runs along the clearwell wall, the discharge header (dark blue) along the far wall to the town main.

**Hero props:** three horizontal split-case pumps on plinths, about 16 x 5 studs each with motor, 10 studs apart, HLP 1 / 2 / 3 stencilled large on the casings: casing halves with flange bolts, gland bolts, a coupling guard, cast-iron bedplates with drip rims, a vent cock on top (the priming point), suction and discharge gauges, bearing housings with grease cups. Drip-proof motors with fan cowls and brass nameplates. On each discharge, a swing check valve with an outside lever and counterweight, then an isolating gate valve. A grey motor control lineup with round ammeters and red and green lamps, a mimic panel with a lamp per pump and valve, circular chart recorders (flow, pressure, clearwell level) with curled mouldy chart paper. A 10 t bridge crane on runway beams, SWL 10 TON on the girder, the hook mid-room with an orange chain. The PUMP CARD on a post by the corridor door, facing away from the pumps (a third player reads the order aloud). Paper P2, the 1962 shift log, on the wall.

**Materials and wear:** red deck paint worn to bare concrete along the walkways, pumps in Navy grey, rust from the gland bolts filling the drip rims with brown sludge and crust, oil stains under the bearings, fogged gauges with stuck needles, cracked lamp lenses, a lock-out tag on one motor, EAR PROTECTION REQUIRED and DANGER HIGH VOLTAGE signs.

**Light:** high-bay RLM domes on long stems, one bank mercury vapour (blue-green), the mimic panel glow.

**Sound:** idle = drips into the drip trays, contactor clicks, transformer buzz. Running = a deep hum with a 120 Hz tone, fan whoosh, pipe roar, felt vibration, very loud. A pump stopping = the check valve bang. Loud next to the silent clearwell on purpose.

**Moment:** the hall wakes pump by pump, the roar shuts out every other sound, and the clearwell level on the chart recorder starts to climb before anyone expects it.

**Job (exists, keep and dress):** PRIME each pump with strokes on its vent cock and hand primer, then TIME the START while the sweeping needle is in the green. The order comes from the pump card that a third player reads out; a wrong order trips all three (the check valves bang shut).

---

## 5. Inlet mouth and outlet (Flood trigger, Outlet)
**Inlet (north-west of Cell 1):** a concrete flume about 4 wide entering high in the north wall with an access plate and grating, a weir plate at the entry, a stilling baffle below. Penstock PS-1 CLEARWELL INLET: a ribbed cast-iron frame through a wall thimble, a rising stem with bronze-bushed guides, a headstock on a pedestal with a 2-stud handwheel (rim polished bare), a stem cover tube with an open/shut indicator, grease turned to black tar, a lock-out chain and padlock. An enamel E-pattern staff gauge on the wall beside it (white with black marks, chipped into black-ringed rust blooms, slimed below a tide line). When it opens on its own: the stem squeals, the gate grinds up, and a roar and spray come out of the mouth (`InletMouth`).

**Outlet (east, over the outlet sump):** the outlet sump with a silt stop and bellmouth, and above it on the east gallery two penstocks, `OutletWheelA` and `OutletWheelB`, 40 studs apart, each with one caged lamp so the crew is split between two pools of light with dark between. The TRUNK MAIN pressure dial (`OutletGauge`) between them over the outlet pipe, with an alarm bell. Same penstock kit as the inlet, plus geared wheels (2:1 crank).

**Light:** one lamp per wheel; the sodium lamp over the outlet is the landmark seen down the column rows from the whole hall.

**Sound:** gears clank, the stems squeal, water hisses through a leaking seat; the outlet roars when it opens, then the trunk main thumps as it takes pressure.

**Moment:** two players 40 studs apart, each in a pool of light, turning together on a call they can only hear, with the dark full Cell 2 between them and the rest of the crew.

**Job (exists, keep):** CRANK both outlet wheels together: a wheel slips back a turn if the other has not been turned by someone else in the last 6 s (the rule lifts after 45 s so an idle player never locks the floor).

---

# Floor 1, the Main Valve: room sheets

Read `00_shared_look.md` first. Research: `tasks/research/floor1_real_reference.md`, `horror_level_design.md`. Owner decisions and room targets: `tasks/Floor1_build_sheet.md` (end of file).

## Floor plan
Lift -> Landing -> Sump gallery (left, 2 steps down) and Feed gallery (right) -> Valve hall (the centrepiece) -> Pod bay (ending A) or Overflow shaft (ending B) -> Town at dawn -> Kitchen.

Size: the build today is about 130 x 50 x 90 studs, with the valve hall at the owner's 60 x 30 x 50. Floors 5 and 4 are 351 x 229 and 312 x 205 on the ground. **Question for the owner:** keep 60 x 30 x 50, or grow the valve hall to 80 x 40 x 64 (the valve gets taller, the wheels stay 24 apart) and the floor to about 200 x 60 x 170? Recommended: grow, so the last room is the biggest room of the game.

Job verbs in order (no two in a row the same): READ (crew board) -> SYNC LIFT + TURN (sump pumps) -> CRANK + THROW (breakers) -> BALANCE (bypass gauge) -> CRANK together (wheels) or BREAK THE SEAL (isolator) -> SIGNAL (pod bell) or HEAVE (shaft hatch).

---

## 1. Landing (Arrival)
**Layout:** 24 x 14 x 20. The lift opens onto a concrete landing that falls toward a floor drain. Knee-deep water (flood stage 3, 2.6 studs). The crew board on the left wall, the clipboard on a dry crate on the right, doorways left (sump, 2 steps down) and right (feed). Straight ahead, a closed steel door with a small wired-glass window and warm light behind it: the valve hall, seen before it can be reached.

**Hero props:** cork board 3 x 4 studs in a wood frame with rusted pins: sheets 1962, 1974, 1996 (mimeograph purple-grey, curling), and a crisp white NEW CREW - TODAY sheet with the players' names. A synchronous wall clock behind a wire guard, stopped at 3:12 (the moment the power failed). Marty's clipboard face down on a crate. A fire point with a dented extinguisher.

**Floating debris:** a hard hat, logbook pages, a foam cup, a cigarette pack, a pallet slat, foam scum gathered in the corners. All bob slowly.

**Materials and wear:** two-tone block (cream over dark green dado), chequer-plate stair nosings, painted pipe rails. A dark tide line about 2 studs above the water with two fainter older bands above it. Paint peeling below the old line. Oily rainbow sheen against the walls. One fluorescent fitting hangs by its conduit.

**Light:** two T12 strips; one flickers and glows orange at the ends. Warm light through the valve hall door window. Low lamps are BWLamp (they go out if the water rises).

**Sound:** bed = drip echo and the 120 Hz ballast hum. Spots: the failing starter ticking, water lapping on the steps, the clock's dead silence (no tick).

**Moment:** the crew reads their own names on a sheet that should not exist, under three older crews' sheets. Nobody tells them to; the board is lit and on the walking line.

**Job:** READ: walking up to the board shows the TODAY sheet close (no hold). The objective then points to the pumps.

---

## 2. Sump gallery (Drain)
**Layout:** 20 x 12 x 24 (grow to 28 x 14 x 30 if the floor grows). Down 2 steps. A wet well along the back wall under chequer plate, with two pump openings 6 studs apart. Floor slopes toward the pit.

**Hero props:** two vertical column sump pumps: motors on square base plates over the pit (cast-iron frames with cooling fins, a top eyebolt, a side conduit box), column pipes down into the dark, a discharge elbow, check valve and gate valve on each. Rod float switches: a rod through the cover with stop collars and a switch box on top, the copper ball float below. A HAND-OFF-AUTO selector plate per pump. Lay-flat canvas hoses with brass cam-lock couplings running up the steps (the 1996 refit).

**Materials and wear:** machinery grey paint, stencils SUMP PUMP NO. 1 / NO. 2 and HIGH WATER ALARM. Rust tears from every flange, calcite straws on the ceiling, float rods crusted with scale, blistered paint around legible motor nameplates. Stacked tide bands on the pit walls.

**Light:** one RLM dome over the pumps, one dead strip. Pump motor pilot lamps (red, then green).

**Sound:** bed = gurgle from the pit. Spots: the motor's clunk and rising whine, pump snoring (air roar) as the pit nears empty, the check valve slamming shut. After the pumps: three knocks on the pipes that answer them (`PipeKnock1..3`), then one deep knock from below the grating (`DeepKnock`).

**Moment:** the water drops visibly across the landing and the gallery; freshly exposed wall stays shiny and wet for a minute, then dulls. The knocks answer from somewhere lower than the floor.

**Job (new):** each pump's float rod is seized with scale. One player lifts the rod and holds it up (HOLD UP, the float switch clicks) while another turns the selector from AUTO to HAND (TURN). Solo: lift the rod, it stays up for 6 s, turn the selector in time. Two pumps, either order.

---

## 3. Feed gallery (Power)
**Layout:** 16 x 10 x 40 (grow to 16 x 10 x 60). Low and narrow, a drain channel down the centre under grating. Ladder cable trays on wall brackets near the ceiling. At the far end, a lineup of metal-clad switchgear cubicles, two of them labelled POD FEED A and POD FEED B.

**Hero props:** cubicle fronts with hinged steel doors, glass windows, round black-bezel ammeters, red and green lamps, pistol-grip TRIP/CLOSE switches, engraved plates (PUMP NO. 2 - 4160 V, INCOMING LINE, TIE BREAKER, POD FEED A/B). A racking crank on a hook. Motor controllers with big front handles and padlock hasps. Floor trenches with chequer lids, water standing in them.

**Materials and wear:** light grey cubicles (ANSI 61), chrome handles, white and green bloom on the copper bus behind an open door, rust at the cubicle bases, cracked meter glass, faded lamp lenses, brown soft lockout tags, a DANGER HIGH VOLTAGE sign bleached pink. Rodent nest in a tray.

**Light:** jelly-jar fittings with cast guards, most dead. Blue arcs flash inside one open cubicle (implied ozone). The far cubicles have their own lamp so the goal reads from the landing.

**Sound:** bed = 60 Hz transformer hum. Spots: arc crackle, the spring-charged clack of a closing breaker, a buzzing contactor.

**Moment:** in the dark corridor the black water moves along the floor channel toward lit torches and snuffs them (reaches 1 and 2). The crew learns that light both helps and draws it, one room before the valve.

**Job (new):** each feed breaker sits in its TEST position. CRANK it in with the racking crank (Crank mode, a few turns, the breaker visibly slides forward), then THROW the pistol grip to CLOSE (Lever, loud clack, lamp red to green, meters swing). Two feeds.

---

## 4. Valve hall (Valve, Choice): the centrepiece
**Layout:** owner target 60 x 30 x 50 (recommended 80 x 40 x 64). Brick or board-marked concrete with pilasters carrying a crane rail. The town main runs through a concrete trench across the hall and leaves through the back wall as a 6-stud pipe with a sight glass. The main valve stands in the middle on a concrete pier in a shallow black pool. Grated walkways at pipe-crown height along both sides, with stairs down.

**Hero props:**
- The main valve: a 48 in gate valve lying on its side, about two storeys of cast iron: a bevel gear case, a rising-stem housing, flanges about 5 studs across with 44 rust-swollen bolts each, a 4 in bypass valve bolted on the side with its own small wheel and gauge, two great 1962-red handwheels (4 studs) 24 studs apart, chipped to grey primer where hands went. A cast bronze plate: BLACKWATER TOWN MAIN, 150 LB W.P., 1962, OPENS LEFT with an arrow, 640 TURNS (invent the maker name).
- A 10 t hand-chain overhead crane on an I-beam bridge, hook rusted fixed, a chain loop hanging and slowly swinging.
- The isolator: a steel box 1.5 x 2 studs, mesh door, red T-handle held by a lead-and-wire tamper seal, stencil EMERGENCY ISOLATION - BREAK SEAL. A laminated notice beside it.
- `MainSightGlass` on the town main, cyan-grey until ending A.

**Materials and wear:** green-black patina on the bronze, rust tubercles on cast iron, weeping packing glands with white mineral beards, droppings under the beams, water trickling down the trench.

**Light:** six high-bay RLM domes on long stems (`VH1`..`VH6`), dark at the start, coming up bank by bank for the reveal. One mercury-vapour dome stays blue-green. Red beacons on the walls (ending B).

**Sound:** bed = near silence after the feed gallery hum, one drip into the pool. Spots: the gear case grind and click, a metallic groan as the gate moves, bolts ticking under pressure, rising flow roar, water hammer on a hard close.

**Water:** the pool round the pier is black from the start (Marty stands in it). It uses the full water kit: the mirrored valve underneath, ripple textures, a caustic shimmer on the pier. `PoolReflect` shows one figure too many.

**Moment:** the reveal. Lamps come up bank by bank; Marty stands ankle deep, head down, between the two wheels. The wide shot shows the crew small at the door, the wheels, the isolator, and in the pool one reflection too many. Then the choice, and it splits the crew if they disagree.

**Jobs (new):**
- BALANCE: before the gate can move, someone cracks the bypass valve and watches its gauge until the two needles meet (read a gauge; opening early is refused: "Pressure not balanced").
- Ending A: CRANK both wheels together (Crank, 2+ crew inside the sync window; a lone wheel slips back).
- Ending B: BREAK THE SEAL on the isolator (Lever pull through the lead seal; one player can do it against the crew).
- The valve lamp switch (`ValveLamp`) draws the black water off a covered wheel (players 3 and 4).

---

## 5. Pod bay (ending A)
**Layout:** 20 x 16 x 18, through a door behind the valve. A shaft rises out of the ceiling; rails on its back wall.

**Hero props:** an escape car about 7.5 x 3.5 x 7 studs (the Burrinjuck car scaled): open steel frame, expanded-metal sides, a hinged mesh gate, a folding bench for four, a grab rail, guide rollers on the rails, a rope socket and safety-catch frame on top, a caged bulkhead lamp, a control box (UP / DOWN / STOP, red mushroom stop), a signal bell with a pull cord. A stencilled bell code plate: 1 STOP, 2 LOWER, 3 RAISE, 3-1 MEN.

**Materials and wear:** safety yellow chipped to grey, rusted through at the floor plate, a brown rope, the rails greased black and gritty.

**Light:** one dim amber lamp; `PodGlow` comes up inside the car for ending A.

**Sound:** winch drum rumble, rope sing, rollers clattering at rail joints, the bell.

**Moment:** the crew rides up in a cage that clatters at every joint while, below them, the sight glass has gone black.

**Job (new):** SIGNAL: ring 3-1 on the bell cord (tap pattern, the plate shows it), then pull the UP lever. Wrong code: the winch answers with a single stop ring.

---

## 6. Overflow shaft (ending B)
**Layout:** 12 x 46 x 12 (grow to 16 x 50 x 16). Steel stairs bolted to the wall on brackets, switching back every 4 studs, landings 4 x 5, grating treads, pipe rails at about 3.3 studs. A two-leaf steel hatch at the top, 4 x 5 studs, daylight leaking at its edges.

**Hero props:** the stairs and brackets (some rusted to thin blades, a bolt missing), a wall horn on a bracket, a rotating beacon (amber dome, mirror round the bulb), an ALARM stencil, a bulkhead lamp per landing (most dead, one working).

**Materials and wear:** water streaming down the walls, calcite curtains, moss and algae on the upper landings where daylight reaches.

**Light:** lamps under the rising water lit from below as they sink (BWLamp), the beacon sweeping, a white line of daylight round the hatch growing as the crew climbs.

**Sound:** hollow long echo, footsteps ringing on grating, the horn, wind whistling at the hatch, rain hiss above.

**Moment:** a climb against rising water with the light at the top getting brighter. PushBack sets anyone caught on the checkpoint landing above stage 6.

**Job (new):** HEAVE the hatch: two players push the two leaves together (Sync); solo, one long push. The hold-open arm clicks and daylight floods in.

---

## 7. The town at dawn (both endings)
**What is seen:** a cut, not a playable space. From high over the works at sunrise, across fields and a reservoir with low mist, to a town of about 2,700: two-lane asphalt patched black with gravel edges, clapboard houses with porches and screen doors, mailboxes on posts, wooden power poles (crossarms, glass insulators, a can transformer, a guy wire with a yellow guard), orange sodium lamps still on, a steel multi-leg water tower with BLACKWATER in block letters, rust streaks under the seams and a red aircraft light.

**The sign (held about 3 s):** a weathered green road sign, white letters in Highway Gothic: BLACKWATER / CITY LIMITS / POP 2,724 / ELEV 412. About 6 x 3 studs on two galvanised U-channel posts, bottom edge 5 studs above the verge, 6 studs off the shoulder. Wear: chalky faded green, cracked sheeting at the edges, two or three bullet dings (dents with bright rims and starred sheeting), one sticker, a slight lean from frost heave, a post bent by a mower, rain streaks below the bolts. Wet with dew.

**Light:** the DAWN sky preset (ClockTime 6.25, warm low sun, long fog), mist layers as large soft billboards, wet road shine.

**Sound:** birdsong, a dog, a distant truck, power-line hum, dripping eaves.

**Moment:** after the dark floors, a whole ordinary town at peace, and the sign gives it a population: 2,724 people drinking this water.

**To build:** the CITY LIMITS sign (missing today), mist billboards, porches and poles as Blender kits (the current houses are part-built).

---

## 8. The kitchen at sunrise (both endings)
**What is seen:** a cut. A small kitchen in one of the town's houses: an enamelled cast-iron sink under the window (chips showing black iron), a 1990s single-lever tap with an aerator, aluminium Venetian blinds with a few bent slats, a dusty sill with a plant, a plastic-coated wire dish rack on a rubber tray, a clock radio, a wall phone with a coiled cord.

**The shot:** someone half awake, only a hand and a sleeve in frame, holds a glass under the tap. Macro on the glass filling. Ending A: the water comes out black and fills the glass; the cut goes to black before they look down. Ending B: it fills clear and they drink.

**Light:** low warm sun through the blinds in hard bars across the sink and the hand.

**Sound:** the aerator hiss, the rising pitch as the glass fills, fridge hum, quiet AM weather on the radio.

**To build:** a hand and sleeve (Blender, posed, no white hands), a glass with an animated fill (a rising inner cylinder in Blender with a meniscus), the black and clear water materials, the blinds' light bars (SurfaceLight or a slatted shadow caster).
