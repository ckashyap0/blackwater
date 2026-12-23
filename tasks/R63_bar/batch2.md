# Batch 2, D4: the black water film. Offline part (23 December 2026)

Nothing is in Studio. The first picture ([batch2_first_look.jpg](batch2_first_look.jpg), commit d397d89) went back for three fixes. No upload and no merge of the film scripts to main before Chinmay has approved the new picture.

## Try 2: drawn, NOT baked, no picture yet (commit 11b0522)
| Fault in try 1 | Change |
|---|---|
| The front reads as an animal hide | Five bulges of different size, three uneven threads off the middle of three of them. The head is 12.8 long and its tail sinks into the body |
| Regular steps along the sides | FilmA, B and C are cut from one line that wanders for 12 studs. Same line and same paint on both sides of a cut. No piece is turned round any more |
| Straight band in the stain | The stain has its own map (`F3BlackWater_StainOverlay`). Two ends fade across their overlap, so together they are about one layer. The dull look starts while the head still covers the piece |

Film checks: 5 of 5 pass in memory in Edit (`python tools/studio/r60b2/film_checks.py`), with sizes measured on the new outline. Not checked: the paint, `bar.py`, any picture, Play, two players, a phone, frame rate.

## Next steps
1. Bake, once the lead allows Blender (about 10 minutes, in the background): `bash art/hq/looks/black_water.sh F3BlackWater`, then `python art/hq/bar.py art/hq/out/F3BlackWater`. The stain map and the running paint have never been run: check both in the log and the picture.
2. Look at `art/hq/out/F3BlackWater_look/sheet.jpg` and the single pictures next to it.
3. Gate 4: a fresh critic who sees the pictures only. Write the grade and every fault in the table below, fix them, bake again. Three tries at most.
4. Copy the sheet to `batch2_first_look.jpg`, commit, push the branch, report once to the lead with the picture.

## Gate 4
| Try | Grade | Faults |
|---|---|---|
| 1 | No critic was run. The lead and Chinmay sent it back | The three above |
| 2 | Not run yet | |

The six pictures from Play that gate 4 asks for do not exist before the film is in Studio, so this critic judges Blender pictures. Gate 6 has to repeat it in the game.

## After Chinmay's yes
1. Take a Studio turn, read the Floor 3 frame rate in a fresh Studio. Upload the kit to `ReplicatedStorage.Game.Assets.BlackWaterFilm` (FilmA, FilmB, FilmC, FilmHead, FilmPool, StainLook with the stain map).
2. Put in `BlackWaterFilm`, `BlackWaterController`, `Level3Checks`.
3. Run all five reaches in Play. Look at the bends and the stain, read the frame rate again.

# Breaker panel lamps (approved script fix, on this branch, not in Studio)
The 12 pilot lamps on the four `F3MCC` panels now go dark with the hall and come back with the last breaker (`FiltrationController`, 2 lines in `_Bind`). Tested in memory in Edit on copies of the real panels: brightest lamp 1 before, .09 in the blackout, back to within .02 after. The breakers and their signs did not change. Not seen in Play.
**Careful:** git's `FiltrationController` needs `F3HallLook` (motion's), which is not in Studio. Put both in, or only these 2 lines.
