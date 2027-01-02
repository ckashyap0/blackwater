# R63: the bar for everything new on Floor 3

**Chinmay, 23 December:** "just make sure the additions are true to the game and every single new model or aspect is set to a very high bar of quality. Emphasize this, and dont make the bar vague."

This covers every model, script, sound, light, word and movement added by `R60_floor3_action_plan.md`. Where the two disagree, the stricter one counts. "Close enough" is a fail. A piece that fails one line goes back. It does not go into the game "for now".

![](R63_bar/pass_fail.jpg)

**The one-sentence test.** Put the new piece in a picture beside the four PASS pieces above and the reference shots (vault `Attachments/QualityBar_2026-12-15`). If someone who has never seen the game can pick it out as the weak one, it fails.

## How a piece gets in
| Gate | Who | What has to be true |
|---|---|---|
| 1. Reference | Builder | Three photos of the real thing found first, one of them British, and at least one dated 1975 or earlier or showing equipment from then. Links, year and the real size in cm go in `R63_bar/refs.md`. No photo, no model |
| 2. Rough | Builder | Plain grey at the right size, in the right place, played. The job works before anyone paints it |
| 3. Numbers | `python art/hq/bar.py <delivery>` | Prints `ready for the eye checks`. Any FAIL stops here. It measures M2, M3, M5, M6, M8, M10 and M12, and the triangle limit |
| 4. Eyes | A fresh critic who sees pictures only | Grade A- for what a player uses or reads, B+ for the rest (grades below) |
| 5. First one | Chinmay | The first finished model of each batch goes to Chinmay as one picture, beside its photo and a PASS piece. The rest of that batch waits for the answer |
| 6. In the game | Lead | Runs gate 3 again, reads the captures, checks every line below. The builder never signs off their own work |

**Grades.** A fault is anything the critic can point an arrow at.
- **A-**: at most two faults seen from 1 stud, none from 3 studs.
- **B+**: at most two faults seen from 3 studs, none from 8 studs.
- Anything else fails. Three tries, then stop and tell the lead what does not work.

**The packet for each piece:** the photo links, the `bar.py` output, and six pictures from Play in the game's own light: 1, 3 and 8 studs, the way a player walks up to it, torch on and torch off. Missing picture = fail.

# 1. True to the game
| # | Line | Test |
|---|---|---|
| T1 | It could have stood in a British water works on 4 March 1974. The works opened in 1962 | No flat screen, keypad, digital number, barcode, or yellow triangle sign (that standard is from 1976). Name the photo that proves it |
| T2 | It comes from the same works as what is there | Colours from the plan's list: cream (196,186,160), works green (86,104,92), dark steel (56,57,56), oxide red (118,38,30). Print is Arimo. The same bolts, flanges, handwheels and plates as its neighbours. No new colour without the lead |
| T3 | It has a purpose, an owner and an age | One written sentence for each: what it does, who touched it last, what the years did to it. All three must be visible |
| T4 | The job is what a worker would do | Name the real task. The player does it at the machine, with the part a worker would hold |
| T5 | It keeps the story | No new fact about Marty, 1962, 1974 or 1996 without a line in the vault to back it. Never say on this floor that bad water reaches a town. Marty is helpful, right, and knows too much. No jump scare |
| T6 | The black water has one rule: it goes for light | No new power, no new weakness, no second monster |
| T7 | Quiet and dim: "realistic, but not too realistic" | No bright pure colour, no glow without a lamp, nothing that bounces |

**Proof for T1 to T3:** show the critic the 3-stud picture with every sign covered and ask three questions: what is it, what kind of building, roughly what year. All three right (year within 1955 to 1980), or it goes back.

# 2. Models
| # | Line | Number |
|---|---|---|
| M1 | Real proportions | Every main measure within 10% of the real thing at 28 cm a stud. Print and handles may be larger so a phone can use them: write down which |
| M2 | No sharp edges | Every outer edge a player can see is bevelled and shaded smooth. One step will do up to .06 stud wide, two or more above that. A sheet rim thinner than .03 stud needs none. The script allows 2% of the edge length without a bevel. Our Room 1 pieces measure 0 to .7%, the old entry kit 5 to 97% |
| M3 | Round things are round | Sides by width: to .12 stud 8, to .3 stud 12, to 1 stud 24, to 3 studs 32, to 6 studs 48, above that 64. Six-sided nuts and bolts are fine. The script allows 15% fewer sides, and 6% of the round edge length below that. No corner visible on an outline from 3 studs: the critic checks it |
| M4 | Modelled, not painted on | Anything that sticks out .03 stud or more is geometry: bolts, handles, hinges, rims, pipes, dial frames. A bolt head drawn on a flat face fails |
| M5 | Sharp up close | Pixels per stud at the worst visible spot: **hand 256** (used, held or read), **machine 128** (can be walked up to), **large 64** (more than 8 studs up, or never closer than 10). The class is in the table below. A builder may not lower it |
| M6 | **No repeated picture** | A model has its own maps and no part of them is used twice (stacked texture .05% at most). One exception, in writing: the large tanks and machines listed under "Repainted, not rebuilt". Today 377 of the 593 textured meshes on Floor 3 fail this. High pixels per stud means nothing without it |
| M7 | Big things | One 2048 map covers 141 square studs at 128, or 35 at 256. Above that, split the model, or use the big-tank method in the plan (E1). Never stretch one map over it |
| M8 | Four maps | Colour, normal, roughness, metal. Middle brightness of the paint 50 or more out of 255 (our first jacket went black in game light). Roughness spread .15 or more on machines, so dry paint, bare metal and grease shine differently |
| M9 | Wear with a cause | At least four of these, each where it would happen: chips on edges, bare metal where a hand goes, rust runs down from a bolt or seam, dust on top, a tide line, grease at a bearing, a repair. The critic names the cause of each. No mark appears twice on one object |
| M10 | Copies differ | Four or more copies: two sets of maps, the second as a prop of the same name with a `B` at the end. Two copies side by side never show the same face the same way |
| M11 | It stands somewhere | Gap .05 stud at most, overlap .1 at most (`PropCheck`). Feet, bolts or brackets show how it is fixed. Pipes and cables end in a machine, a wall sleeve or a capped flange |
| M12 | Moving parts are right | Its own model, pivot on the hinge or shaft, stops at a real end stop, clears everything by .02 stud over the whole travel. The manifest says how it moves (`moves`, explained at the top of `art/hq/shape.py`), and the script turns it through 25 positions |
| M13 | Nobody gets stuck | Box collision. 5 studs of free path beside it. A walk past it from both sides, no snag |
| M14 | Nothing is inside out | Every surface faces outward. Blender draws both sides and hides the mistake, Roblox draws one, so the part looks hollow. The script (`art/hq/inside_out.py`) allows no visible face the wrong way round. Flat sheets have no inside: look at those in the game. Added 24 December 2026, after a wheel with inside-out spokes passed 57 checks |

## Every new model, its class and its limit
`bar.py` reads this table. The name is the `Prop` name in the kit. Parts a hand touches are props of their own, so they get the hand class. Need a model that is not here? Add its row first, and the lead agrees to it.

**Four copies or more (M10):** `PedestalBody`, `PedestalWheel`, `PedestalScale`, `GaugeCase`, `BreakerHandle`, `WashTableBody`, `WashTableTop`, `HideLocker`, `DuctSection`, `FilmEdge`

**Has to move (M12):** `SamplePointTaps`, `PedestalWheel`, `PedestalScale`, `BreakerHandle`, `WashTableTop`, `BypassWheel`, `HeaderLever`, `FanStarterControls`, `FanRotor`, `DialKnob`, `DialSet`, `RadioKnob`

**More than 30% of the area really is out of sight, so `bar.py` may leave it out (hidden):** `GateTrack` (its underside lies on the ground)

**Judged by eye for M2 and M3 (cloth):** `WorkJacket`

| Prop | Class | Most triangles | Colour test | Plan | Fails without |
|---|---|---|---|---|---|
| FilmA | machine | 300 | no | D4 | A ragged rim and a slow swell in the surface. No straight side longer than .5 stud |
| FilmB | machine | 300 | no | D4 | As FilmA, a different outline |
| FilmC | machine | 300 | no | D4 | As FilmA, a different outline |
| FilmHead | machine | 300 | no | D4 | Three thin fingers of different length, thicker at the tip |
| FilmPool | machine | 300 | no | D4 | The drain grating shows at its edge |
| FilmEdge | machine | 300 | no | D3 | Ragged front, meets its copies without a seam |
| SampleBottleClear | hand | 900 | no | B1 | Glass stopper, paper label with a handwritten time, a water line |
| SampleBottleRaw | hand | 900 | no | B1 | As above, black settled at the bottom |
| SamplePointBoard | machine | 2,400 | yes | B3 | Enamel trough with a rolled edge, limescale under each tap, drain with a trap, bottle crate of bent wire |
| SamplePointTaps | hand | 1,600 | yes | B3 | Three brass taps, green where they drip, worn bright on the lever |
| PedestalBody | machine | 2,000 | yes | B4 | Cast foot with four bolts, gearbox with its own cover screws, a casting line |
| PedestalWheel | hand | 1,100 | yes | B4 | Spokes that thicken into the rim, paint worn off where hands turn it |
| PedestalScale | hand | 400 | yes | B4 | Engraved OPEN and SHUT, a pointer with a real slot, number plate with two screws |
| GaugeCase | hand | 900 | yes | B5 | Deep rim, glass set back, a printed scale, a needle with a shadow, a pipe into the back |
| BreakerHandle | hand | 700 | no | B5 | Black grip with a moulding line, steel plate with ON and OFF, a hole for a padlock |
| ComparatorCabinet | machine | 1,500 | yes | C1 | Steel door with hinges and a catch, chemical drips down the front |
| ComparatorUnit | hand | 4,500 | yes | C1 | Two tubes before lit milk glass, two dials with marks, chart paper with a pen. No screen |
| FilterPanel | hand | 5,000 | yes | C2 | Raised lines and symbols for the six filters, lamps with bezels, engraved plates |
| WashTableBody | machine | 2,400 | yes | C3 | Cast desk with a drip edge, three pipes that reach floor and wall, water marks |
| WashTableTop | hand | 2,600 | yes | C3 | Two levers in slotted plates, a gauge, a sight glass with brass ends and a white float |
| BypassMain | machine | 8,000 | yes | D1 | Rivet rows, flanges with every bolt, saddles, wall collars, a lit port with a thick rim. Three lengths, a 2048 set each |
| BypassGateValve | machine | 6,000 | yes | D1 | Bonnet, gland with two nuts, rising spindle with a thread, a maker's plate |
| BypassStandBody | machine | 2,400 | yes | D1 | As PedestalBody, twice the width |
| BypassWheel | hand | 1,600 | yes | D1 | As PedestalWheel, 2.4 across |
| HeaderDesk | machine | 3,000 | yes | D2 | Sloping top, doors with catches, two pipes into the wall, a ring from a mug |
| HeaderDial | hand | 900 | yes | D2 | The largest dial on the floor, readable from 12 studs |
| HeaderLever | hand | 700 | yes | D2 | A forged arm on a visible pin, grip worn bright |
| KeyCabinet | hand | 3,000 | yes | D2 | Open door on hinges, five hooks, four paper tags with handwriting |
| FanStarterBody | machine | 3,000 | yes | E3 | Cast door with an edge, hinge bolts, conduit out of the top |
| FanStarterControls | hand | 1,500 | yes | E3 | Pump handle on a pin, green knob, red lamp in a brass ring |
| FanRotor | hand | 3,000 | yes | E3 | Six twisted blades, a cast hub, dust on the leading edges |
| FanHousing | hand | 4,000 | yes | E3 | Rolled lip, wire guard with real welds, mounting feet |
| HideLocker | machine | 2,500 | yes | E4 | Louvred door ajar, a hook, a coat inside. A person fits: 2 wide, 6.5 high inside |
| WallPhoneBlack | hand | 3,400 | no | E4 | The Room 1 phone in black: handset, dial, curled cord |
| GaugeBoard | hand | 1,800 | yes | E4 | Three different scales, needles that are not all at rest |
| EyewashBowl | hand | 2,500 | yes | E4 | Two nozzles with caps, a push plate, rust under the bowl |
| HoseReelBrass | machine | 2,000 | yes | E4 | Hose wound in layers, a brass nozzle in a clip |
| DuctSection | machine | 400 | yes | E4 | Standing seams, a flange each end, a dent |
| BypassHatchLid | machine | 2,500 | yes | E4 | Kerb, hinged lid held by a stay, worn yellow edge |
| LampPost | machine | 900 | yes | E4 | Channel post, base plate with bolts, cable in clips |
| OfficePartition | machine | 2,000 | yes | E4 | Glazing bars, one cracked pane taped over |
| OfficeShiftBoard | hand | 600 | yes | E4 | Handwritten names and times from 4 March, pins, an old corner torn off |
| SignPlate | hand | 120 | no | F1 | Bevelled edge, two screws, cream with black letters pressed or painted in |

## Yard (R55), three copies each
| Prop | Class | Most triangles | Colour test | Plan | Fails without |
|---|---|---|---|---|---|
| LightTowerBody | machine | 9,000 | yes | R55 | Pressed canopy doors with louvres, slatted radiator, a switch panel with two dials |
| LightTowerFrame | machine | 11,000 | no | R55 | Tyres with tread, ring hitch, four screw jacks, leaf springs |
| LightTowerMast | machine | 5,000 | yes | R55 | Lattice, a hand winch with its cable |
| LightTowerHead | large | 5,500 | yes | R55 | Two more lattice sections, four tipped lamp cases on a crosshead |
| GatePier | machine | 1,500 | yes | R65 | Cast concrete with a day joint, cap with a drip groove, a broken corner with the bar showing |
| GatePierTop | large | 700 | yes | R65 | Upper lift from the day joint at 9 studs, cap with a drip groove |
| GateSignalHead | machine | 2,500 | yes | R65 | Three ribbed round lenses in deep hoods, cast case, bracket, cable entry |
| GateSignalHeadB | machine | 2,500 | yes | R65 | As GateSignalHead with its own paint, on the same sheet |
| GateHingeE | machine | 1,050 | yes | R65 | Plate with two rows of bolts, two lugs, a short pin with a washer and split pin |
| GateHingeW | machine | 1,050 | yes | R65 | As GateHingeE, the other hand |
| GateTrack | machine | 900 | yes | R65 | Cast sill flush for cars, wheel ruts, centre stop with the drop bolt socket |
| GateSignBoard | hand | 500 | yes | R65 | Steel plate on two rails, one loose corner with a hard fold, text readable from the car |
| GateReader | hand | 2,000 | no | R65 | Keypad with real keys, swipe slot, rain hood, conduit |

## Floor 4, hands on the machines (R64)
Three copies of DialKnob and DialMark, one of the rest.
| Prop | Class | Most triangles | Colour test | Plan | Fails without |
|---|---|---|---|---|---|
| DialKnob | hand | 900 | no | C1 | Block leaning to the player, skirt, grip with a white line, two screws |
| DialSet | hand | 900 | no | C1 | Ball on a collar, fork with a pin, slot, four screws |
| DialMark | hand | 60 | no | C1 | Point towards the scale |
| RadioKnob | hand | 600 | no | C2 | Finger notches, metal screw, white line, covers the old knob. Limit was 500 until 24 Dec 2026: raised by the lead, eight round notches need 576 |
| WireBoxBody | machine | 3,430 | no | C3 | Folded lip, cream plate on screws, laced wires, terminal strip, conduits to the ceiling, cable loop |
| WireBoxDoor | machine | 1,040 | no | C3 | Two hinges, catch, stiffening ribs |
| WireBoxTerminals | hand | 1,530 | no | C3 | Porcelain blocks with brass screws, a tag on two screws beside each |

## Repainted, not rebuilt (E1)
These keep their shape and get new surfaces. **The class, triangle limit and gate 3 apply to them like to any new model.**

**Own maps.** Small enough for one set at 128 px per stud.

| Prop | Class | Most triangles | Colour test | Plan | Maps |
|---|---|---|---|---|---|
| F3BottleCrate | machine | 1,200 | no | E1, 6d | Own maps, 1024, two sets (12 copies) |
| F3DamperSection | machine | 3,900 | yes | E1, 6c | Own maps, 2048 |
| F3DosingPumpSkid | machine | 5,200 | yes | E1, 6b | Own maps, 2048 |
| F3JunctionBox | machine | 300 | yes | E1, 6d | Own maps, 1024, two sets (59 copies) |
| F3LabFridge | machine | 800 | yes | E1, 6c | Own maps, 2048, two sets (6 copies) |
| F3LouvreVent | machine | 300 | yes | E1, 6c | Own maps, 1024, two sets (13 copies) |
| F3PartsWasher | machine | 3,300 | yes | E1, 6c | Own maps, 2048 |
| F3PressureVessel | machine | 1,800 | yes | E1, 6b | Own maps, 2048, two sets (14 copies) |
| F3SpillBin | machine | 600 | yes | E1, 6c | Own maps, 1024, two sets (9 copies) |
| F3SpillKit | machine | 1,300 | yes | E1, 6c | Own maps, 2048 |

**Paint plus stains.** Too large for one map: they would need about 130 sets. This is the only exception to M6.
- **Paint:** four plain tiling paints (cream, works green, grey, dark steel), one 2048 set each over 16 studs. Test: `python art/hq/bar.py --tile <Color.png>`. No patch may differ from the middle of the paint by more than 12%. Our yard asphalt measures 7%. `BW3_TankPoly`, an older tank paint of ours, measures 41%, and there you see the grid.
- **Stains:** two shared 2048 sheets with at least 16 different marks each, on thin patches .02 stud off the surface, only where a cause is: under a flange, a seam, a bolt, a hatch. The patches have to reach 128 px per stud, 64 above 8 studs. Never one see-through skin around the whole tank: that is where the blur came from.
- **No mark twice on one object, and no mark twice in one view from 20 studs.** The critic gets that view and looks for a pair.
- One bulk tank first, seen in Play, before the other 22. If the layers flicker or shine wrong, stop and tell the lead.

| Prop | Class | Most triangles | Colour test | Plan | Layouts |
|---|---|---|---|---|---|
| F3AirHandlerStains | machine | 600 | no | E1, 6b | One layout |
| F3BeltPressStains | machine | 600 | no | E1, 6b | One layout |
| F3BlowerStains | machine | 600 | no | E1, 6b | One layout |
| F3BulkTankStains | machine | 600 | no | E1, 6a | One layout |
| F3CentrifugalFanStains | machine | 600 | no | E1, 6b | One layout |
| F3ChemTankStains | machine | 600 | no | E1, 6a | One layout |
| F3CompressorStains | machine | 600 | no | E1, 6b | One layout |
| F3CoolingCoilStains | machine | 600 | no | E1, 6b | One layout |
| F3DayTankStains | machine | 600 | no | E1, 6a | Two layouts (11 copies) |
| F3DuctSilencerStains | machine | 600 | no | E1, 6b | One layout |
| F3EvaporatorStains | machine | 600 | no | E1, 6b | One layout |
| F3FilterBankStains | machine | 600 | no | E1, 6b | One layout |
| F3FumeHoodStains | machine | 600 | no | E1, 6b | One layout |
| F3HorizTankStains | machine | 600 | no | E1, 6a | Two layouts (4 copies) |
| F3IBCStains | machine | 600 | no | E1, 6b | One layout |
| F3MixTankStains | machine | 600 | no | E1, 6b | One layout |
| F3PolymerUnitStains | machine | 600 | no | E1, 6b | Two layouts (4 copies) |
| F3ScrubberStains | machine | 600 | no | E1, 6b | One layout |
| F3SiloStains | machine | 600 | no | E1, 6a | One layout |
| F3SkipStains | machine | 600 | no | E1, 6b | One layout |
| F3SludgeScrewStains | machine | 600 | no | E1, 6b | One layout |
| F3TransformerStains | machine | 600 | no | E1, 6b | Two layouts (7 copies) |
| F3TreatVesselStains | machine | 600 | no | E1, 6a | Two layouts (8 copies) |

## Already good enough
| Prop | Class | Most triangles | Colour test | Plan | Use |
|---|---|---|---|---|---|
| DeskLamp | hand | 5,300 | yes | E4 | Site office |
| OperatorMug | hand | 1,500 | no | E4 | Site office |
| OperatorChair | machine | 6,200 | yes | E4 | Site office |
| ShiftLogbook | hand | 1,200 | no | E4 | Site office |
| WallPhone | hand | 3,400 | yes | E4 | The shape for WallPhoneBlack |

These five are in `ServerStorage.R51_Kits`, pass gate 3 and cost nothing. Use them first, then the shapes and paints in `art/hq/kits/f2_room4_pumphall.py` (gate valve, pump gauge, starter panel, header pipe, mimic panel) as the start for D1, B5, E3, D2 and C2. Three of our own fail and need a rebake first: the coat (stacked texture .45%), the pump gauge (.44%) and the filing cabinet (93 px per stud, needs 128). The pump hall shapes are a start, not a finish: the gate valve has 12% sharp edges and 44% coarse round parts, so give it more sides before D1.

# 3. Jobs
| # | Line | Number |
|---|---|---|
| J1 | It answers at once | Something moves or sounds within .15 s of the press, on the player's own screen |
| J2 | Three signs for every step | One seen on the machine, one heard from the machine, one in the prompt or bar. With the sound off, and with the bar covered, a player still knows the step landed |
| J3 | The machine moves | Every hold moves a part by 15 degrees or .25 stud at least. It eases, reaches its place within .6 s of the step, and never jumps |
| J4 | Time | No hold shorter than .8 s or longer than 3 s. No wait over 6 s with nothing to do or watch |
| J5 | Not the same thing twice | Two jobs in a row never use the same movement on the same kind of handle |
| J6 | Failing teaches | A mistake shows its cause on the machine and costs 10 s at most |
| J7 | Found without the bar | With the bar and outline off, two of three fresh critics point to the right machine in a picture from the room's entrance. The first crew test confirms it with people |
| J8 | Everyone works | Two players finish C3 in 65% of the solo time or less. Nobody waits more than 20 s with no job, except in Marty's talk |
| J9 | Nothing breaks it | Alone, two, four. Someone leaves, goes down, or joins at every step. Two press in the same frame. No dead state in any of them |
| J10 | The floor as a whole | Solo hands-on time from 27 s to 55 s or more, walking from 277 s to 235 s or less. Worked out from the plan, not played: measure both after batch 4 |

# 4. Movement, sound, light
| # | Line | Number |
|---|---|---|
| V1 | Weight | Heavy things start slowly and stop hard. Wheels .35 to .6 s a step, small levers .15 to .3 s. Sine or Quart easing, no Back, Bounce or Elastic. Needles overshoot by 3 to 5% and settle |
| V2 | Smooth | No visible step at 60 frames a second. Movement drawn on the player's screen, not sent from the server frame by frame |
| S1 | Its own sound | Each new moving part has a start, a stop, and a loop if it runs. No sound shared with another kind of machine. No stand-in |
| S2 | From the right place | Plays from the part that makes it. Heard within 60 studs at most, pitch varied by 5% so a repeat is not identical |
| S3 | Quiet floor | The black water, Marty and the lamps are heard over every machine. Chinmay or Ryan listens to the whole floor with headphones before it counts. No agent can hear |
| L1 | Readable without the torch | From 15 studs in game light, torch off: the part to use has a mean brightness of 20 or more and its brightest tenth reaches 60, out of 255 (our fire point: 23 and 74, readable. Our cabinet corner: 9 and 21, not). Exceptions: the blackout, and the sight glass in C3 |
| L2 | A lamp you can see | All light comes from a fitting in the picture. Too dark? Fix the paint or hang a lamp. Do not raise the light of the whole floor |
| L3 | Shadows | No new shadow lamp unless one goes. Every new model shows a contact shadow where it stands |

# 5. Words, signs, screens
| # | Line | Number |
|---|---|---|
| W1 | Objectives | Sentence case, two lines at most at 375 px wide, says what to do and where. Every one is true |
| W2 | Sounds like people | Chinmay reads each new line aloud once without stumbling. No long dash. Run the `humanizer` skill on every new line |
| W3 | Signs (option A) | Sizes from the table in `R59_floor3_signs.md`. Fixed to the wall, door or machine they name. A sign says what a thing **is**, never what to do. No hanging board |
| W4 | Plates | Capitals, black on cream, the way the photos show them: noun first, then the number. `FILTER 4` and `FILTER 6` stay word for word, a script reads them |
| W5 | Readable | Letters .16 stud high or more, read from 8 studs on a 375 px wide screen |
| W6 | Outlines | White, on the exact part to use, only the next one. Never on a person |
| W7 | Windows | Lobby style, buttons 44 px or more, text 16 px or more, nothing cut off at 375 x 812 and 812 x 375, no bounce |

# 6. It still runs
| # | Line | Number |
|---|---|---|
| P1 | Baseline first | Frame rate measured before batch 2 (`R61_frame_rate_and_room_light.md`). No baseline, no batch. **Read 23 December, 1:38 PM, to be repeated in a fresh Studio right before batch 2 goes in** (reason at the top of that section): Floor 3 takes 16.6 to 21.1 ms a frame (47 to 60 a second) in a Studio playtest on this PC. Repeat the test exactly as that file says |
| P2 | Each batch | .3 ms a frame at most at the busiest spot, same PC, same load. Never under 60 on Chinmay's PC or 30 on a real phone |
| P3 | Triangles | Never above the baseline at the same spot: 2.90 million in the hall from the mezzanine while the camera turns, shadows included. Below 2.1 million after E5 |
| P4 | Maps | Six new 2048 sets a batch at most (a 1024 set counts as a quarter). Batches 5 and 6 of the plan are split so that each part fits. Texture memory (`GraphicsTexture`) written down before and after each |
| P5 | Scripts | No new loop for each part or each frame when an event will do. Every connection is cleaned up. No error and no new warning in the console from lift to lift |
| P6 | Server decides | Stage, distance and Alive checked on every completion, then the server review from `CLAUDE.md` |

# What counts as done
A batch is done when all of this is in `R63_bar/<batch>.md`:
1. Every line above that applies, with PASS and its proof. "Not tested" is written as "Not tested" and counts as open, never as a pass.
2. The packet for every model, and the captures before and after from the same spots.
3. A full solo run and a two-player run from lift to lift, with times. Stand-ins count only for the script lines.
4. The ten worst things a blind critic found, and what happened to each.
5. The old models in `ServerStorage.BackupR60.<Batch>`, the save version, and "not published".

**Not possible today**
- **No picture from Studio:** gates 4 to 6, the six-picture packet, the picture proof for T1 to T3, J7, V2, L1, L3, W5, P1 and P2. Without P1 there is no batch 2.
- **No real phone:** W5, W7 and the phone half of P2.
- **No second player:** J8, and the real leave, down and join cases of J9. Stand-ins count for the script only.
- **No ears:** S1 to S3 and W2 wait for a person.

These lines stay open until then, and no batch is done.

# How the numbers were set
- **Open, needs Chinmay:** P2 cannot be met as written. "Never under 60" fails today, before anything new is placed, and .3 ms is smaller than the noise between two readings (up to 3.4 ms). Proposal: no spot slower or heavier than the baseline, .3 ms measured by switching old and new back and forth in one playtest, and 60 a second in the published game when the plan is done.
- Measured on 23 December from our own PASS pieces: the 10 props of Room 1 kit B (worst visible spot 174 to 1,954 px per stud, stacked texture 0% except the coat), the Room 1 console (129 or more), the pump hall kit, the Floor 3 radio, torch and clock.
- Sizes in the E1 tables: surfaces measured from the game's meshes, one 2048 set at 55% use. The 12% for tiling paint comes from 28 of our own textures: asphalt and gravel measure 7 to 8%, paints with stains in them 40% or more. It is for plain paint only, a slab with joints measures 13 to 15%.
- Sharp and coarse limits: measured on 12 Room 1 props, the Room 1 console, the pump hall kit and our two older Floor 3 kits. An earlier version of M2 and M3 asked for more than our own best pieces have, so it was corrected before anything was built.
- Repeats on Floor 3: `R60_floor3/texel.csv`. The live tool reads a 2048 map as 1024, so judge sharpness from the delivery, not from that file.
- Roblox shows maps up to 4096 since 30 January 2026 (`research/R51_props.md`). We have not confirmed it with our own eyes: do it with the first pedestal, close up in Play.
- The grades, J1, J4, J8, V1, S2, P2 and P4 are the lead's judgement, not measured. Change them only with Chinmay's OK, in this file.
