# Floor 4 pump knob (`DialKnob`): painted, gates 3 and 4 (24 December)

**The fourth round was the last one.** Chinmay said yes to one last paint round (24 December, through the lead) and then judges by eye. No fifth round.
**Gate 3 (numbers): passed**, `bar.py`, with the new line M14 (nothing inside out). **Gate 4 (eyes):** B+, B+, FAIL, and B+ in the last round. A part the player holds needs A-.
Nothing here is in Studio, placed, played, saved or published. All pictures are Blender renders with a stand-in desk and gauge.

- Old paint beside new paint: `batch4_knob_painted.jpg`.
- Delivery on this PC: `Downloads/BlackWaterModels/F4_R64/knob` (FBX, four maps, manifest).
- Build again: `python art/hq/assemble.py art/hq/kits/f4_hands_on.py <out.py>`, then Blender with `-- <folder> --look` (about 4 minutes).

## Numbers
| What | Measured | Limit |
|---|---|---|
| Triangles | 886 (block and screws 314, knob 572) | 900 |
| Sharpness, lowest visible | 426 px per stud | 256 |
| Hard edges, coarse round parts | 0% and 0% | 2% and 6% |
| Gap between knob and block, full turn | .024 stud | .02 |
| Stacked texture | none | .05% |
| Faces that point inward (M14) | none, both meshes read | none |

## What the critics said
| Try | Grade | Main faults | What I changed after it |
|---|---|---|---|
| 1 | B+ | Chips of equal size in a row, chips on the sheltered back edge, grip too clean, corners and skirt with flat pieces, grainy dust | Chips placed one by one, each with a cause. Grip worn. More sides. The grip's nose hung .02 above the skirt: closed |
| 2 | B+ | Pale dashes on the skirt, rust run like a painted strip, flat steel in the chip, hard line between grip and skirt | Dashes out, rust fades, brown bloom on the steel, a moulded foot on the grip, screws further in |
| 3 | **FAIL** | From 3 studs: chips look like stickers (flat grey, even red rim, no paint thickness), a black nick in the white line, only two screws, a scratch that is too straight | Only the nick, see below |
| 4, the last | B+ | From 3 studs: a thin bright line round every chip, the nose of the grip melts into the skirt. The scratches look like hairs (1 stud) | Nothing. No more rounds |

- **The nick was a shape fault.** The nose of the grip was too narrow for its rounded edge, so the surface crossed itself. I made the nose wider after the third look.
- **"Only two screws"** is what our own table row asks for.
- **All four read it at once** as a black pointer knob in a control room, 1950 to 1965. That does not count as a blind answer: the critic agents see our project notes, and three of the four said so. This holds for every critic we start from this project.

## Round 4: only the chips and the scratch
- **Chips.** The old step at the edge of the paint was thinner than one pixel, so a chip had no thickness. Now each chip is drawn as a mask: flakes with corners, a step .008 stud wide and 1.05 mm deep, a pale broken edge, dirt under it, a primer shelf that is wide in one place and gone in the next, brown rust over all the bare steel, a few cracks and a little rust water below. Same three places as before.
- **Scratch.** Two short curved strokes that skip and fade, with dirt in them. The old one was one straight line.
- Everything else is as it was.

**What came of it.** From 3 studs the scratch is no longer named and the chips no longer count as stickers, but their pale edge does count ("embossed by a filter"). From 1 stud the scratches still have "no believable cause". The nose and the grip's foot are shape, not part of this round, and as in try 3.

**The critic's answer, as it came:**

> **Not a blind reading:** my context held your project notes, which name the object and an earlier grade. Discount answer 1.
>
> **1. Object.** A rotary selector switch: black pointer knob on a chipped cream metal box. It suits a plant or pumping station control room, about 1955 to 1965.
>
> **2. Faults** (pixel positions)
>
> Visible from 3 studs:
> - **Chip edges.** A thin, bright, even outline follows every chip, so they look embossed by a filter. p3 (410,640) and (545,665); p4 (420,740); p5 (280,545).
> - **Pointer nose.** It melts unevenly into the round skirt. The white line kinks, changes width and ends as a lump. p3 (525,448), p4 (625,380), p5 (260,365), p6 (535,500).
>
> Visible only from 1 stud:
> - **Grip base.** The lower edge is wavy, with a chopped, angular corner. p4 (320,450), p5 (330 to 550,380).
> - **Skirt step.** A crescent has a crisp edge on one side and fades out on the other. p4 (310 to 550,500), p5 (460,400).
> - **Specks around the chips.** They look like raised crumbs, not flaked paint. p4 (285,630), (500,760).
> - **Chip rust.** Heavy rust leaves no stain on the clean paint below, though the left screw has a run. p5 (280,580), p4 (420,780).
> - **Scratches.** Two pale curved lines at the brass screw look like hairs. p4 (515,655), (495,692); p6 (540,585).
> - **Box corners.** Short straight segments show. p4 (795,350), (90,560).
>
> From 8 studs: none. I see no repeated mark, stretching or floating.
>
> **3. Wear**
> - Edge chips: knocks. Believable.
> - Rusty left screw and run: damp. Believable.
> - Clean brass screw: a replacement. Believable.
> - Brown smears on the white line: fingers. Believable.
> - Grime around the skirt and box base: missed in cleaning. Believable.
> - Small nick in the skirt rim (p2 (370,500), p5 (600,460)): a knock. Believable.
> - Curved scratches: **no believable cause.** A slipped screwdriver leaves a short, straighter gouge.
>
> **4. Grade: B+.** Two faults show from 3 studs and none from 8. Six more at 1 stud rule out A-.
>
> **Most useful change:** remove the bright outline around the chips. Give the paint edge an uneven thickness, lit on one side only, and let a little rust stain the paint below. The nose and its white line come next.

## For placing
- The model is upright: the shaft is its up axis, the origin is the middle of the shaft. Put both parts at the shaft (.355 above the desk, block middle at z -100.7) and tilt both back by 20 degrees. Then the knob turns on its shaft without a wobble.
- Three copies stand side by side. The middle one needs a second paint (`seed`), or the same chips show twice in one view.
- The six ticks match the six notches in `Config.Level4.DialNotches`.

## The radio knob
Six lobes fit in 500 triangles, but it looks like a garden tap. Eight lobes with ten sides each are round and take **576**. The lead raised the row to 600 on 24 December. Grey picture: `batch4_floor4_rough.jpg`.
