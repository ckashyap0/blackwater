# Batch 2, D4: the black water film. Offline part (23 December 2026)

Nothing is in Studio. The first picture (commit d397d89) went back for three fixes. [batch2_first_look.jpg](batch2_first_look.jpg) is now try 2, and **try 2 failed gate 4**. No upload and no merge of the film scripts to main before Chinmay has approved the new picture.

## Try 2: baked 23 December, `bar.py` 47 of 47, critic: FAIL
| Fault in try 1 | Change |
|---|---|
| The front reads as an animal hide | Five bulges of different size, three uneven threads off the middle of three of them. The head is 12.8 long and its tail sinks into the body |
| Regular steps along the sides | FilmA, B and C are cut from one line that wanders for 12 studs. Same line and same paint on both sides of a cut. No piece is turned round any more |
| Straight band in the stain | The stain has its own map (`F3BlackWater_StainOverlay`). Two ends fade across their overlap, so together they are about one layer. The dull look starts while the head still covers the piece |

Film checks: 5 of 5 pass in memory in Edit (`python tools/studio/r60b2/film_checks.py`), with sizes measured on the new outline. Not checked: Play, two players, a phone, frame rate.

## Next steps (after Monday 28 December, 4 PM, or when the lead says go)
Try 3 is the last one the bar allows. Do all of this in the kit script, look at the outline with the see-through rim taken off, and only then bake.
1. **Threads: my mistake.** They are .16 to .20 stud from centre to edge and the see-through rim takes that much, so they are drawn but cannot be seen. Make them .30 or more, or let the rim fade over less where the layer is narrow. Add a check that measures the visible outline, not the drawn one.
2. **Front:** the bulges shrink the same way. Make them rounder and higher, with creases that also show in the surface, and avoid two equal bulges with a notch between them.
3. **Body:** it reads as a flat black hole wherever no lamp is reflected. Stronger slow swells in the normal map, and a soft sheen over more of the surface.
4. **Sides:** more difference in width and length between A, B and C. The critic judged the beat from the separate pieces and from the close-up, where the pool, body and head follow each other in three steps.
5. **Rim:** the brown band is even all round. Break it up, and drop it in places.
6. **Stain:** hold the ragged outline and a visible tide line, so that it reads as a mark and not as a shadow.
7. **Pale flecks:** the dull "skin" islands. Take them out or make them much weaker.
8. Bake `bash art/hq/looks/black_water.sh F3BlackWater`, run `bar.py`, a new critic, then the picture.

## Gate 4
| Try | Grade | Faults |
|---|---|---|
| 1 | No critic was run. The lead and Chinmay sent it back | The three above |
| 2 | **FAIL** (one critic, five Blender pictures, 23 December). First guess: a dark animal or leather limb lying on the floor | See below |

Try 2, the critic's faults, worst first. In brackets: how far away a player would notice.
1. Lamp: the front splits into two blunt knuckles with a notch and wrinkled gloss, like a paw or a glove (8 studs)
2. Torch, middle: a flat cut-out with no thickness, like a hole or a card (8)
3. Torch, tip: a pointed, jagged end like a snout or claw (8)
4. Front, upper middle: crosswise ridges and pinched waists, like slabs one after another (8)
5. Lamp and stain pictures: the body is a black void with no shine or volume (8)
6. The three body pieces have nearly the same bulge in the middle (3 to 8)
7. No thin threads, no convincing bulges, long smooth sides (3)
8. An even brown band round the outline, like a decal (3)
9. The stain reads as shadow or fog, and the wet part lies on it like another shape (3)
10. Small pale flecks that look like holes or dirt (1 to 3)

The straight band in the stain is not on the critic's list and I do not see it any more.

The six pictures from Play that gate 4 asks for do not exist before the film is in Studio, so this critic judges Blender pictures. Gate 6 has to repeat it in the game.

## After Chinmay's yes
1. Take a Studio turn, read the Floor 3 frame rate in a fresh Studio. Upload the kit to `ReplicatedStorage.Game.Assets.BlackWaterFilm` (FilmA, FilmB, FilmC, FilmHead, FilmPool, StainLook with the stain map).
2. Put in `BlackWaterFilm`, `BlackWaterController`, `Level3Checks`.
3. Run all five reaches in Play. Look at the bends and the stain, read the frame rate again.

# Breaker panel lamps (approved script fix, on this branch, not in Studio)
The 12 pilot lamps on the four `F3MCC` panels now go dark with the hall and come back with the last breaker (`FiltrationController`, 2 lines in `_Bind`). Tested in memory in Edit on copies of the real panels: brightest lamp 1 before, .09 in the blackout, back to within .02 after. The breakers and their signs did not change. Not seen in Play.
**Careful:** git's `FiltrationController` needs `F3HallLook` (motion's), which is not in Studio. Put both in, or only these 2 lines.
