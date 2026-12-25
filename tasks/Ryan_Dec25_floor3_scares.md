# Ryan's agent, 25 December, late: Floor 3 scares, hiding, ladder, light

Saved, **not published**. Studio Play does not start on Ryan's PC, so none of this is play tested. Checked in Edit: every new scene run start to end with a stand-in player (`ArtTools.BeatTest`), and the floor's server side (arrival, ladder, 15 hiding places in and out).

## Ryan's orders (replace the 21 December rule on Floor 3)
- Nobody stands on the landing to talk to. `Config.Level3.Arrival.Marty=false` (true brings the talk back).
- Marty may be seen outside a chase, on the walls and roof too. `Config.Level3.Scares`.

## New scenes (client, once a run, slow fades only)
- `Utilities.F3OldShift` arrival. Seven of him, backs turned; the way in opens after `Arrival.ShiftSeconds`.
- `F3Beats.Hush` time stops in the hall. `F3Beats.Swimmer` under the bed water (seen from the upper walkway or the stairs). `F3Beats.Climber` up a wall and across the roof. `F3Beats.GasMan` in the fan room fumes.
- `Utilities.F3Figure` poses a Marty copy on any surface. The older beats bed, dust, fingers, window and closet can play again.
- Debug: player attribute `EHF3Beat` = `hush`, `swimmer`, `climber`, `gasman`.

## Also
- `Floors.Glide` (server) + `Utilities.GlideMove` (client): smooth way into closets, under the six hide tables and along the hatch ladder (CLIMB DOWN / CLIMB UP). The hatch opening has an invisible plug.
- Closets: open body and two door leaves (attribute `Leaf`). The parts HideDoor, HideLeave and HideSeat that the model pass had removed (v2040 to v2043) are back.
- `MartyStages.PeekRig`: Skin and Outfit are new meshes (asset 105442170237972): arms no longer come through the sleeves. Old rig in `BackupF3_Ryan.PeekRig_before_Dec25`.
- Ride to Floor 3 is 10 s (was 5). Key is VALVE KEY, mezzanine is UPPER WALKWAY.
- `F3HallLook`: lamps of different ages, floor bounce, grey haze, lower exposure. Finished, please take your pictures now. `BW5_HighBayR` no longer casts shadows.
- New surfaces `BW3N_RoofSlab`, `BW3N_BedTile`, `BW3N_TideWall`, `BW3N_PitFloor` (old name in `Dec25OldVariant`). Round dial faces on 18 gauge models. Sill at the top of the big stair.
- Floor 4 signs: codes such as 4.03 hidden (`OldText`).
- `Level3Checks`: the three landing Marty tests are skipped while `Arrival.Marty=false`.
- Old parts: `ServerStorage.BackupF3_Ryan.Dec25Late`. Scripts: `BW_ScriptBackups.Dec25_F3Scares_ryan`, `Dec25_F3Hall_ryan`.
