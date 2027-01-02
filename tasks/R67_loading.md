# R67 part D: no visible loading (plan, step 1)

## Result of step 2.1: played and filmed (2 January 2027, place v2359)
One solo playtest from the live place on Chinmay's PC, graphics on Automatic, window 1106 x 764. **Nothing changed, saved or published.** Studio had been opened fresh (40 MB of textures in Edit), so late surfaces could show. Picture: `tasks/r67_pictures/late_surfaces.jpg` (left the first moment, right about 2 s later).

**Seen: yes, surfaces still arrive late on Floors 3 and 4.** They are not blank. A blurred version is there first, the sharp one follows while you look.

| | First look | Second look at the same spots |
|---|---|---|
| Floor 4, ten spots | own surface late at 5 of 10, for .3 to 2.0 s; something in view still loading after half a second at 8 of 10 | own surface late at 0 of 10 |
| Floor 3, ten spots | own surface late at 10 of 10, for .5 to 2.6 s | 0 of 10 |
| Lift, seen from Floor 4, ten spots | own surface late at 0 of 10, small things near it for up to 1 s at 2 | 0 of 10 |
| Lift, seen from Floor 3 | 0 of 10 | not repeated |

How: the camera jumps to a spot about 3 studs from a large object it has not seen yet and stays 2.6 s. Every frame writes down texture memory and whether the surface is still loading. A jump is harder than walking. **Walking up** at 12 studs a second to four more objects on Floor 3: 2 of 4 still came late, one of them during the last 10 studs and for half a second in front of it.

**Question 1: are surfaces prepared too small? Yes.**
- While Floor 4 was prepared on Floor 5, the surfaces reported as loaded rose from 78 to 261 of 275, but texture memory rose by only 2 MB. One look at the first ten spots then added about 150 MB.
- "Loaded" is no proof. Every surface said "Success" before the camera came, then went back to "Loading" for the sharper version.
- Small test on Floor 3 with surfaces not seen before: shown large beforehand (6 studs at 7 studs, about 470 px) 0 of 4 late; medium (about 200 px) 1 of 4; not shown again 2 of 4. Few cases, and a neighbour may already have loaded the same surface, so this is a good sign, not a proof.

**Question 2: does the lift lose its surfaces after the first floor? Not on this PC,** about 1 and 6 minutes after arrival on a floor. Cause 2 drops to the bottom of the list. A phone with little memory may differ: not tested.

**Also seen**
- The yard has the same fault: when the opening drive comes up, surfaces that count as loaded fall from 112 to 75 of 133, and texture memory rises by about 50 MB in 3 s.
- Looking closely at 26 spots on Floor 3 took texture memory from 274 to about 600 MB. **So "prepare everything sharp" is no answer for phones.**
- Lists against the live floors: no mesh and no surface missing. Materials missing: 1 on Floor 3 (`BW5_P_PaperOld`), 9 on Floor 2. Not on any list: 5 meshes and 1 surface each of `SpookMarty` and `PeekRig`, the 3 `GripHands`, 1 mesh of `GreyRig` (all in ReplicatedStorage).
- Meshes on the lists that only hidden models use: 194 of 653 on Floor 5, 211 of 613 on Floor 4.
- Packs on Floors 3, 4 and the lift: 446 of 452 built. Not built: `BW3_BedWater`. No pack id readable: `BW5_TimecardTray`, `Gantry_Hoist`, `BW5_MaintenanceCart`, `BW4N_SheetPanel`. One gave no answer.

**Still a guess:** that this blur is what Chinmay meant by "shaders". The lamp shadows of Floor 3 (cause 5) were not tested. **Not tested:** graphics level 3, a phone, a slow line, a real join, the published game, more than one run.

### Proposal to Ryan's side (their file, `AssetWarmupController`)
1. **Show surfaces as large as the player will see them.** In `_ShowQuietly` a copy is .9 studs at 7 studs, 48 to a page. For surfaces worn by something over 6 studs: about 6 studs, one or two to a page. That is 92 surfaces on Floor 4 and 108 on Floor 3; the small ones stay as they are.
2. **Not all at once.** At 1 s each that is about 1.5 minutes, too long behind the doors. So: behind the doors only what stands nearest to the lift (attribute `D` is there already), the rest while the crew is on the floor, always the nearest not yet seen, one a second. That also keeps memory down.
3. **Stay until it is sharp.** Keep a page until its surfaces stop loading (limit 3 s), not a fixed .9 s.
4. **Phones:** half the size and only within about 60 studs, until somebody has measured memory on a real one.
5. Skip models that are hidden for good when the list is built (numbers above), and add the materials and Marty parts that are missing.

Check afterwards with `tools/studio/r67/late_probe.luau`, same spots. Target: own surface late at no more than 1 of 10 on each floor. We can write it if Ryan's side prefers.

## Check against today's main (1 January 2027, for the R107 catch-up)
Read only, from git. Studio is newer than git in places, so every "still needed" is to be confirmed there first.

| Our piece of 25 December or earlier | Today | Proof |
|---|---|---|
| Highlight that made every floor draw double | **Done by Ryan's side** | `InteractionController` 29 and 30: `FocusEdge` is a copy that lives with the screen, not under Workspace |
| Light of the filter bed hall | **Changed by Ryan's side**, still there, off with `BWHallLook = false` | `Utilities.F3HallLook`, used in `FiltrationController` 24 |
| Long loading card, kick during loading | **Worked on by Ryan's side** (R70 to R73): yard put out at server start, old backups out of the place, a typing slip that stopped the game's start fixed. Their note: not timed in a real join | `Ryan_Dec27_loading.md` |
| Surfaces that arrive late | **Partly done** (R89), see the causes below | `AssetWarmupController:_ShowQuietly` |
| Our draft "first wait only for what the drive shows" | **Still needed, must be written again.** The card and the drive still wait for the whole yard and lift list | `AssetWarmupController` 385 to 393; `LoadingScreen` 90; `ArrivalDrive` 496 |
| Our draft "hidden old models off the list" | **Still needed as far as git shows** | `ArtTools/WarmHolders.luau` has no check for the marks of hidden models |
| Shared yard textures, 252 shadows off, double paints | **Not known.** The yard was partly rebuilt in R91 | Studio only |
| Texture swap on Floor 5 | **No longer fits**, dropped on 25 December | `R65_loading_fps.md` |

**What of Chinmay's complaint is covered**

| | Floor 4 | Floor 3 | Lift |
|---|---|---|---|
| Surfaces loaded before you arrive | yes, twice (R89), perhaps too small (cause 1) | the same | only once, at the start (cause 2) |
| Doors wait for them | yes, 20 s at most | the same | does not apply |
| Shadows that switch as you walk | solved (23 December) | **open** | **open** |
| Seen on screen by us since | no | no | no |

**What of the draft on `claude/r65-loading` is still useful.** The branch no longer merges (9 conflict places), so nothing goes in as it is.
- *Order of loading by what the drive shows* (marks from `drive_size.luau`): the idea is useful, the code must be written again on today's script. Today the black waits at most 6 s after the last line (R70), then the drive starts, ready or not. On a slow line the yard can still fill in during the drive.
- *Skip hidden old models*: useful. Today's tool even turns hidden models visible for the list (`h.Transparency=0`, no check before it). About 15 lines.
- `warm_sim.py` (calculates waits for a given line speed): useful, needs the new lists.
- *Waiting 3 s before the next floor loads*: drop it, Ryan's side chose .75 s.

New since then: the yard is 27,000 objects sent whole to every player (their count, R72, before R91). That is a cost at the start that our tables never covered.

**First, once the lead gives the word:** step 2.1 below. **Could not check:** anything on screen, times, megabytes, Studio's own version of the lists, a phone, a real join.

## The plan
Session motion, 1 January 2027. Read from the scripts on main (975a8b1) and from `R65_loading_fps.md`. **Studio was closed: nothing was measured, seen or changed today.** Each cause says whether it is read in the code or a guess that needs a test.

Chinmay's complaint is from 25 December. Ryan's agent changed the loading on 28 December (R89): every surface of a floor is now drawn once in a nearly invisible picture during the floor above, and again behind the closed lift doors. **I found no note that anybody on our side has looked at Floors 3, 4 and the lift for this since then.** So the first job is to look again, not to build.

## What loads now
1. Start: yard and lift, then Floor 5 in the background. On floor N the next floor loads, after floor N has arrived.
2. Meshes are loaded by request, eight batches at once. Surfaces are only fetched when something draws them.
3. Lift doors wait until the floor reports ready, 18 s at most on the player's side, 20 s on the server. After that they open, ready or not.

## Causes, most likely first
| | Cause | Known or guess | Where you would see it | Proof | Fix | File owner |
|---|---|---|---|---|---|---|
| 1 | **The hidden picture shows each surface small.** A copy of .9 studs at 7 studs covers about 9% of the screen height (at a 70 degree view): about 100 px on a 1080p screen, 35 to 70 px on a phone. Roblox picks the texture size by size on screen, so a sharper version may still have to load when you stand in front of it. "Arrived" in the script does not say which size arrived. | Sizes: read in the code. That only a small version loads: guess | Floors 3 and 4, big walls and machines first | One fresh start per case: surface shown at 100 px, at 500 px, not at all. Then jump the camera to 3 studs and film the first 2 s | Show large surfaces large (fewer per page), small ones as now | Ryan's agent |
| 2 | **The lift is prepared once, at the start, and never shown again.** Only `LevelN` gets the second showing behind the doors. | Read in the code. That this is what Chinmay saw: guess | Lift, every ride | Film the first 3 s in the cabin after 10 minutes on a floor | Show the lift again just before the crew can enter it | Ryan's agent |
| 3 | **Each page stays .9 s, arrived or not.** 48 surfaces a page. On a slow line the page is gone before they are there. | Read in the code | Slow internet, every floor | Count "not arrived" at the end of each page with a slowed line | Keep the page until its surfaces are there, with a limit | Ryan's agent |
| 4 | **Phone memory.** Surfaces nobody draws can be thrown out again. The next floor is prepared minutes before you see it. | Guess | Phones, Floors 4 and 3 | Texture memory and reloads on a real phone. The simulator cannot show this | Fewer and smaller surfaces (below), second showing stays | both |
| 5 | **Lamp shadows switch with distance on Floor 3, in the lift and in the yard.** PC: nearest 6 lamps within 110 studs. Phone: 2. When a shadow comes on, the shine on a wet floor or steel changes too, which can look like reflections loading. **Not on Floor 4** (every lamp is decided once) and on Floor 5 only out of sight. | Where it switches: read in the code (`SEAMLESS`, `STABLE`). That this is his "reflections": guess | Long halls of Floor 3, lift | Same walk twice, once with the shadow choice frozen | Give Floor 3 the rule of Floor 5 or 4. Small change, the code is there | Ryan's agent |
| 6 | **Quality step.** The tier drops when the middle frame time over 10 s is above 30 ms, and Roblox's own graphics level moves too. Much changes at once. | Read in the code | Weak devices, after a heavy room | Write down tier and level while walking | Hold the tier during a floor | Ryan's agent |
| 7 | **Models the list does not know.** `WarmHolders.Build()` reads only the seven built areas. Models that scripts bring in from elsewhere (scares, Marty, scenes) are not on it, and neither is art placed after the last build. R89 found 47 missing Floor 3 meshes that way. | The gap: read in the code. How many, and whether another script loads them: unknown | At a scare, at a new prop | Compare list, floors and scene models in Edit (step 2.1) | Build the list again, add the scene models | both |
| 8 | **Low-detail stand-ins** on props under 6 studs (`RenderFidelity` Automatic). | Read in the code | Small props when you walk closer | Same film | Precise for the few that show it | us |
| 9 | **Packs Roblox never built.** 23 December: 36 of 425 on Floors 5, 4, 3 and the lift. | Old count | Blank or late surfaces | `pack_built.py Level3 Level4 Elevator` | New upload on a fresh surface (a fresh upload did not cure the yard's in December) | us |

## Numbers
Packs per floor from the list in git (25 December, the live list is newer):

| | Packs | Not loaded by an earlier floor |
|---|---|---|
| Yard + lift | 137 | 132 |
| Floor 5 | 198 | 162 |
| Floor 4 | 276 | 176 |
| Floor 3 | 192 | 129 |

**Rough download size.** The only measurement is the first visit: about 110 MB in 1,192 files, 92 KB a file. Meshes counted on 25 December: 658, 614 and 689 (Floor 3 has changed since). If files are about that size on the floors too, each of Floors 5, 4 and 3 needs about 70 to 75 MB: about 60 s at 10 Mbit/s, 12 s at 50 Mbit/s. An estimate, to be replaced in step 2.1.
- So at 10 Mbit/s the ride plus the door limit (about 18 to 20 s) can never load a floor. It has to happen while the floor above is played, and that is enough time if it starts early and is not interrupted.
- A crew that rushes a floor in under a minute will see late surfaces on such a line. Only smaller files help there.

**What gets smaller**
- Hidden old models off the list: Floor 5 658 to 522 meshes and 25 packs fewer, Floor 4 614 to 520 and 22 packs fewer (counted 25 December, draft on `claude/r65-loading`, must be redone on the live script). By the estimate about 15 MB and 10 MB.
- Yard first, the rest during the drive: first wait at 10 Mbit/s down to 28 s (calculated, draft on the same branch, written before R89).
- Sharing doubled textures on Floors 5 and 4: little left on visible parts. Drop it.

**Memory.** Floor 3 used 348 MB of textures in Studio on 23 December. If cause 1 is real, its fix loads larger versions, so memory goes UP. Proposed limit: no more than 50 MB above today on a phone, else large versions only for what stands within 30 studs of the path.

## Step 2, in this order
1. **Look and count (one Studio turn, about 30 min, no change, no save).** Live list against live floors, unbuilt packs, megabytes per floor. Then film Floors 4, 3 and the lift from a fresh start at graphics level 21 and 3, walking up to ten fixed spots per floor, and count the surfaces that change in the first 2 s. This is the "before". Studio shares memory between Edit and Play, so Studio restarts before each film. If nothing changes any more, R89 has solved it on a PC and only causes 3 to 6 stay.
2. **Test cause 1** with the three cases above. It decides whether the rest is worth building.
3. **Word with Ryan's agent** (note on main): `AssetWarmupController`, `LoadingScreen`, `LightingTiersController`, `WarmHolders`, `FloorReadyGate` are theirs. We bring films and numbers and ask who writes causes 1, 2 and 3. No change of ours before the answer.
4. Causes 1, 2, 3 as one small change, then 7 and 9, then 5 and 6.
5. **After:** the same films. Target: 0 of the ten spots change on a PC at 21 and 3; at 10 Mbit/s the doors never open on the limit when the floor above lasted over 2 minutes.

**What Studio cannot prove:** a real phone, a slow line in the published game, a first visit with an empty store. Those need Chinmay or Ryan for about ten minutes on a phone, before and after.
