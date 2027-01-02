# R74, Dec 27 (Ryan): Floor 3 scares, sounds, models. Game place saved v2121

## Scares
- Start ("The lamps", `F3OldShift`): one man under the only lit lamp. Seen, the lamp dies; he is under the next, mid-run; then the nearest; then his face. 1.35 s in all.
- Stairs (`F3Abstract` Runner): he sprints down at you on two legs, is all over the screen for half a second, goes through you. No damage. Either stair, once a run, only when `F3Pacing` is ready (18 s after the start, 26 to 50 s after another event).
- Hatch (`Ladder`): let down upside down through the hatch. Hole: a black man-shaped gap with eyes that swallows the screen.
- Closet: 2.05 s, black and white, laugh (one licensed clip, layered).
- Hunts: on all fours once a run, then running upright. He never sits still with nobody to chase. Open floor needs no path up to 70 studs.
- Catch: gets up from the pose he is in, then grabs. 2.3 s. Alone = death screen. With a friend Downed, the last one standing still goes to SoloCheckpoint.

## Traps found
- ColorCorrection saturation adds up over all effects. Below -1 the colours invert (blue face, orange shirt). `F3Mono` corrects for it each frame.
- A freshly parented rig is drawn once in rest pose. That was the "stands up for a split second". `MartyCatch` hides it for two steps.
- `Sounds.crawl` was a clip of lapping water, and his crawl contacts were hand claps and shoe stomps. Now body foley, cloth drag, sheet metal (`MartyNoise.Limb/Drag/Duct`), muffled through walls. Black water uses `Sounds.lap`.
- Invisible Glass still cuts a hole in transparent things behind it (`PuddleReflect` is SmoothPlastic now).
- The bypass key's SurfaceAppearance never packed, so it was plain grey. Its picture is on TextureID.
- `PreloadAsync` with id strings reports Failure for pictures that draw fine. Don't trust it.

## Models
Key board 1.6x, key on its own hook. Fan room duct: blank plate and flange. Four oil drums off the tray rim. Puddles and stains on Floors 5 and 3 are painted sheets (`ArtTools.R74_Puddles`, source `Assets/Textures/BW_Puddle*`). Overlap pass over 771 Floor 3 props: only the tank on its scale and the lever on its console.

## Checked
Level3Checks 25/25. Watched on video in Play: start, both stairs, hatch, hole, closet (scene run by hand), crawl, catch, death screen. Not checked: sound by ear, phones, two real players, mopping the new puddles.

Backups: `ServerStorage.BackupR74`, `BW_ScriptBackups.BackupR74`.
