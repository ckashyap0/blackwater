# R76 (Dec 27, Ryan): Floor 3, no scare twice, no flash frames, the lab

Saved in Studio (Game place). NOT published. Lobby untouched.

**Every scare once a run.** `F3Scenes`: each scene plays once, families (`KIND`) never twice running, never within 24 studs of the last three places. Rest 8-20 s, 18-34 s after a loud one (`F3Pacing`). `F3Ahead` scenes: Cross, Tilt, Pass, Turn, Nearer, Walkoff, Peek, Edge, Beside, Ajar, Above, Bolt, Steam, Door. Echo, Lunge and Behind are gone.

**No flash frames.** A rig is drawn once in its rest pose when it is parented: always show one through `F3Figure.Reveal`. Lamps, shade and Blink ease; nothing is cut.

**The lab** (`Floors.MartyF3:_LabHunt`): HIDE on the frame the stage changes, he runs in through the door from outside, chase 24 s at most, search 9 s, then he walks out (`MF3LabLeftAt`). The next time someone goes out by a lab door: `F3Ahead.Door`.
**After the breakers** (`_Prowl`, attribute `MF3Prowl`): not a chase. He walks to the last lever and listens. For the first 7 s he only notices someone within 13 studs.
**Filter 4** is still the chase. The word on screen is RUN there, HIDE everywhere else.

**Places he may appear** (`hallSpots`, `_PlaceFor`): only on the hall floor itself and only spots with a path out. Some old ones were on bed walls or between beds, where he stood still.

**Sound**: `Noise.Play` slopes in and is muffled by walls; `Fear.Soft` turns placed stings into swells on this floor. Only the scream and the grab hit at full.

**Model**: `06_Props.HideSpots.Closet_Concourse` moved 3.2 studs (it overlapped the opening at the top of the grand stair). Original in `ServerStorage.BackupR76`. Old scripts: `BW_ScriptBackups.BackupR76` to `BackupR76f`.

**Checked**: Level3Checks 26/26. Two live runs with a walking test player: 8 scenes in 150 s, then 2 more later on, none repeated. Not filmed after the last edits: Ajar, Peek, Runner, Ladder. Film of Walkoff, Edge, Beside, Nearer, Pass, Turn, Cross, Door, the lab hunt and the prowl run through a one-frame-flash detector: clean. **Not tested**: two real players, phones, sound by ear.
