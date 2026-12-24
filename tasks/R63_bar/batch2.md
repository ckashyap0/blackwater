# Batch 2, D4: the black water film. Offline part (23 December 2026)

**Try 4 failed the picture critic (23 December, 11:35 PM). Stopped.** Nothing is in Studio and nothing is merged to main. No fifth try and no Studio test without Chinmay. Picture: [batch2_first_look.jpg](batch2_first_look.jpg) (now try 4).

## Try 4: `bar.py` 47 of 47, film checks 5 of 5, critic: FAIL
- Front: one slanting sheet, nothing sticks out of it. Stain narrower than the film, without the second line. Drops smaller and flatter. FilmA, B, C differ more. The flat grey middle and the edge pieces for D3 are untouched on purpose.
- The lead asked for two or three thin threads. All versions tried read as a body part (pincers, horns, a snout or tail, a fin), so there are none. The critic now counts that as a fault (8).
- Two fresh critics on quick renders of earlier versions said "a spill of thick black oil or tar creeping across the floor" and "a thick spill of black oil or tar creeping across concrete".

The critic's first guess on the full bake: "a flat spill of black oil on concrete, with a blunt slug-like head at the leading end." Faults, worst first. In brackets: how far away a player would notice, in studs.
1. Torch, left end, and stain picture: a rounded snout, a pinched neck and two glints, like a slug or seal head (8)
2. Torch, centre: a flat grey translucent sheet, like smoked plastic (8). Left for Roblox light on purpose
3. Stain: a crisp pale map-shaped decal, not the trail of this much wider body (8)
4. Front, upper third: the sides step in and out in near-mirrored notches (8)
5. The middle pieces share the same pinch-and-bulge sides (3)
6. Torch, upper centre: the edge of one piece lies visibly over another (3). **Checked, true:** the head's end shows on the body piece under it
7. A broken whitish rim, like a sticker border (3)
8. No threads or distinct bulges, only one smooth tongue (8)
9. Fine rings in the shine (1). **Checked, true.** Probably steps from the 8-bit normal map, not proven
10. The drops look like placed pebbles (1)

Against try 3: the claw, the notch and the second margin round the front are gone. The stain is no longer too wide, but now reads as too narrow.

## Try 3: `bar.py` 47 of 47, film checks 5 of 5, critic: FAIL
What changed since try 2:
- The edge is painted from an exact distance picture. In try 2 it came from the corners of the coarse mesh, which cut the threads away and left straight facets.
- All normals point straight up and the shine comes from the normal map alone, so no triangle shows.
- The front is one broad mass and one winding rivulet, with loose drops. Streams side by side read as fingers, a bare spot read as an eye (both seen in outlines or quick renders and dropped).
- FilmA, B and C differ in width and in where they bulge. The box of each piece is even left and right, because Roblox places a part by the middle of its box.
- The stain has a darker ragged edge and an uneven middle.
- Script: `COVER` 5.9, `AIM` 7.75, `STAIN_ALPHA` .2. The checks use sizes measured on the painted outline.

Not checked: Play, Roblox light, two players, a phone, frame rate. The loose drops are part of the front piece, so they slide along with it. Nobody has seen that move.

## Gate 4
| Try | Grade | Faults |
|---|---|---|
| 1 | No critic was run. The lead and Chinmay sent it back | The three above |
| 2 | **FAIL** (one critic, five Blender pictures, 23 December). First guess: a dark animal or leather limb lying on the floor | See below |
| 3, rough render | "What is this?" asked twice, to two fresh critics | "A puddle of dark liquid, like oil or black water" and "a spill of thick black oil or sludge on concrete" |
| 3, full bake | **FAIL** (one critic, five Blender pictures, same wording as in try 2). First guess: "a spill of black oil or tar whose front looks like a reaching claw or a slug-headed limb" | See below |
| 4, full bake | **FAIL** (one critic, five Blender pictures, same wording) | At the top |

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

Try 3, the critic's faults, worst first. In brackets: how far away a player would notice, in studs.
1. Front: a blunt thumb, a U-shaped notch and one long finger with a swollen tip, like a pincer or a head on a neck. No thin threads (8)
2. Torch, middle: a flat grey sheet with a thin even bright line round it, like a sticker (8)
3. Front, upper third: the sides step in ledges at nearly regular distances (3)
4. Stain: a broad slab with straight sides and a squared end, wider than the liquid (8)
5. The three body pieces share the same wavy sides and nearly the same width (3)
6. The big edge pieces (for D3): a row of small, even, pointed teeth (3)
7. Stain picture: a second faint margin round the front, so one layer shows on another (3)
8. The loose drops look like beetles or pebbles, one has a white stripe (3)

## Proposal after try 3 (all four were done in try 4)
1. Close the notch: one broad, slanting front with low bulges and two or three thin threads of different length. The notch between two arms is what makes the claw.
2. Judge the middle of the sheet in Roblox light before changing it again. The flat grey under the torch may be Blender's.
3. Make the stain narrower than the film and round its far end.
4. Smaller, flatter drops, and rounder tongues on the edge pieces.

## In Studio since v1921 (23 December, 11:40 PM): scripts in, kit in storage, old look showing
The lead said go for a look in the game (Chinmay agreed to that test). No fifth try in Blender.
- `BlackWaterFilm`, `BlackWaterController`, `Level3Checks` and `FiltrationController` are in. Old copies: `ServerStorage.BackupR60.D4_Scripts`.
- The kit is built and waits in `BackupR60.D4_Kit`. `python tools/studio/r60b2/install_film.py on` shows the new look, `off` brings the old one back.
- Checked: film checks 5 of 5 in Edit, and one playtest to Floor 3 in which the floor loaded and no film part appeared. **Not seen:** the client draws 0 frames, so neither look could run on screen.
- **Left, once the 3D view draws:** frame rate before and after, the pictures (torch from the side, torch from above, work lamp, stain, moving front, old and new from the same spot), a close look at the piece edges and the rings in the shine, the critic on those pictures, then `off`, save, message the lead.

## The first plan for this (steps 1 and 2 are done)
1. Take a Studio turn, read the Floor 3 frame rate in a fresh Studio. Upload the kit to `ReplicatedStorage.Game.Assets.BlackWaterFilm` (FilmA, FilmB, FilmC, FilmHead, FilmPool, StainLook with the stain map).
2. Put in `BlackWaterFilm`, `BlackWaterController`, `Level3Checks`.
3. Run all five reaches in Play. Look at the bends and the stain, read the frame rate again.

# Breaker panel lamps (approved script fix, on this branch, not in Studio)
The 12 pilot lamps on the four `F3MCC` panels now go dark with the hall and come back with the last breaker (`FiltrationController`, 2 lines in `_Bind`). Tested in memory in Edit on copies of the real panels: brightest lamp 1 before, .09 in the blackout, back to within .02 after. The breakers and their signs did not change. Not seen in Play.
**Corrected 23 December, late:** the rule matched all 15 `F3MCC` cabinets on the floor (45 lamps), not only the four with breakers. It now asks for the `NorthStrip` group. `F3HallLook` is in Studio since v1915, so the whole file goes in.

## Seen in the game, 24 December (Game v1966, kit back in storage)

Picture, old beside new from the same moment: [batch2_in_game.jpg](batch2_in_game.jpg).

- Works: uneven wet edge, bright rim by the lamp, loose drops, front moves without a jump or a gap.
- Stain: hardly visible. It lies only where the body was (16 studs), the front leaves none, and on the dark, patchy concrete nobody will notice it.
- Body is pure black except the rim. In the blackout hall the torch shows an edge and one glint; the old water shows a brown disc there.
- From straight above, beside the dosing skid, one step shows where two pieces overlap.
- Cost: too small to read (6 visible pieces of about 200 triangles each, 64 pieces in all). Frame time varies 18 to 27 ms from run to run with and without it.
- Not judged: a phone, two players, the critic on these pictures.
