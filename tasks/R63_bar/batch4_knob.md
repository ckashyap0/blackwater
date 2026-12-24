# Floor 4 pump knob (`DialKnob`): painted, gates 3 and 4 (24 December)

**Gate 3 (numbers): passed**, `bar.py` 12 of 12. **Gate 4 (eyes): NOT passed.** Three tries used: B+, B+, FAIL. A part the player holds needs A-. Stopped, as the bar says. No fourth try before the lead or Chinmay says so.
Nothing here is in Studio, placed, played, saved or published. All pictures are Blender renders with a stand-in desk and gauge.

- Picture without photos: `batch4_knob_painted.jpg`. With the photos beside it: `R64_pump_knob_beside_photo.jpg` in the lead's shared notes folder.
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

## What the critics said
| Try | Grade | Main faults | What I changed after it |
|---|---|---|---|
| 1 | B+ | Chips of equal size in a row, chips on the sheltered back edge, grip too clean, corners and skirt with flat pieces, grainy dust | Chips placed one by one, each with a cause. Grip worn. More sides. The grip's nose hung .02 above the skirt: closed |
| 2 | B+ | Pale dashes on the skirt, rust run like a painted strip, flat steel in the chip, hard line between grip and skirt | Dashes out, rust fades, brown bloom on the steel, a moulded foot on the grip, screws further in |
| 3 | **FAIL** | From 3 studs: chips look like stickers (flat grey, even red rim, no paint thickness), a black nick in the white line, only two screws, a scratch that is too straight | Only the nick, see below |

- **The nick was a shape fault.** The nose of the grip was too narrow for its rounded edge, so the surface crossed itself. I made the nose wider after the third look. **No critic has judged that version.**
- **"Only two screws"** is what our own table row asks for.
- **All three read it at once** as a black pointer knob in a control room, 1950 to 1965. That does not count as a blind answer: the critic agents see our project notes, and two of them said so. This holds for every critic we start from this project.

## If there is another try
1. The chips. They need a paint edge you can see (a small step in the mesh or a stronger normal map), a broken rim instead of an even red line, and brown rust over the whole bare steel.
2. Bend and break the screwdriver scratch, or take it out.
3. Decide about the rear screws. Two more cost about 200 triangles, so the row would need 1,100.

## For placing
- The model is upright: the shaft is its up axis, the origin is the middle of the shaft. Put both parts at the shaft (.355 above the desk, block middle at z -100.7) and tilt both back by 20 degrees. Then the knob turns on its shaft without a wobble.
- Three copies stand side by side. The middle one needs a second paint (`seed`), or the same chips show twice in one view.
- The six ticks match the six notches in `Config.Level4.DialNotches`.

## The radio knob
Six lobes fit in 500 triangles, but it looks like a garden tap. Eight lobes with ten sides each are round and take **576**. The table still says 500. **Please raise the row to 600.** Grey picture: `batch4_floor4_rough.jpg`.
