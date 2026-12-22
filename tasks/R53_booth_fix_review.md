# Booth Marty correction: lead review

**Verdict: accept, and stop offline booth work.** All three script problems from `R53_booth_marty_review.md` are fixed in `R53_booth_marty.patch`. What remains needs Studio: real lighting, first-frame textures and multiplayer timing.

I read the handoff, patch, test, landing, cut and Dosing patches, the current git source and the Edit session page. I also looked at the two new CAM 07 images. I ran nothing: no tests, `git apply`, Selene or Studio.

## Against the assignment

| Asked for | Result |
|---|---|
| Booth stays empty while the landing Marty is there | **Met** (patch `:11`). He is not removed in front of players |
| Model built in the dark, only when reserved | **Met** (`:132-137`). CAM 07 shows him only from the reveal (`:175`) |
| No figure or caption from 3.5 seconds on | **Met** (`:133-134`, `:174`). The booth stays dark until 4.3 |
| Removal during the lead leaves nothing behind | **Met.** Losing the reservation is handled too |
| Tests use the real entry loop and `build` | **Present.** Entry at 3.49, 3.5 and 3.9 is covered |
| `Level3Checks`: normal, landing and chase cases | **Written, not run in Studio** |
| Full stack rechecked with Dosing | **Reported.** The booth suite was also reported passing after the later valve fix |
| Document corrections | **Met** |
| No production changes | **Met at session start.** Git status listed nothing under `places/` |

**Reported by Codex, not rerun:** booth and Dosing tests, clean stack application, Selene, and the safety check (104 lobby and 264 game scripts).

**My checks, by reading:**
- The server publishes the reservation before the reveal time, with no yield between the checks and stopping the roof Marty.
- After he is stopped, the Lift stage can relabel him `Hidden`. His step function still exits immediately, so he can't return.
- The scripted header-screen reflection is already cut in normal play, so it adds no second Marty.
- The test contains eight roof states and twelve viewer runs, as reported.
- Line counts match in the `Level3Floor`, `BlackWaterController` and `Level3Checks` hunks.

## Verified findings

None of these blocks integration.

1. **A torch may reveal him early.** He now stands in the unlit booth for up to 2.7 seconds. The test checks only that the booth light is off. This fits the original idea that he was already standing there, but it needs a look in Play.
2. **The texture test is narrow.** Its mock jacket has only a `TextureID`, with no `SurfaceAppearance`. The patch leaves those alone, but the live `GreyRig` materials are unconfirmed.
3. **A missing rig fails silently.** If `GreyRig` or its marker is missing, the wheel player sees an empty booth while teammates see Marty on CAM 07. Check that both exist before installation. No new fallback is needed.
4. **The booth patch depends on the landing patch.** It calls `_OnLanding()`, which only that patch adds. Installed alone, it would error when the bypass opens.

## Player-visible quality and cost

- **Booth:** the dark lead gives the model time to load before the light. There are no new lights, geometry or textures. The cost is one temporary model on the wheel player's screen.
- **CAM 07 first look:** the new pair matches in framing, his face and shirt are readable, and I see no pale outline. One wire crosses close to his mouth. This is not a full review of that job.

## Corrections to the documents

- **`R53_work_booth_fix.md`:**
  - state the landing patch dependency
  - say that the texture check covers a mock `TextureID` only
- **`R53_work_booth_marty.md`, shot list:** take the "one second before light" shot twice, torch off and torch on.
- **`R53_coordination.md`, row 6:** change to "Reviewed and accepted in scratch, Studio checks pending".

## Limitations

- Glass, outline, caption, textures and final framing are unseen in the game.
- Attribute arrival and two-player timing are simulated.
- The live CAM 07 image IDs are unknown.

## Dependencies

- **Integration (Claude):** the full patch order in `R53_work_dosing_part1.md`, compared with live source first. Git also holds R54 fixes marked as not yet in Studio.
- **Dosing:** the valve code in the current patch matches the fix I asked for. I haven't reviewed its new tests here.
- **Booth approval:** the landing playtest, then the booth captures.

## Next Codex assignment

### 1. Small addition to the Edit session
Extend `R53_edit_cam.luau`, read-only, to record:

- whether `ReplicatedStorage.MartyStages.GreyRig` and its `PrimaryPart` exist
- each visible rig part's `TextureID`, and its `SurfaceAppearance` maps where readable
- the names inside `GreyLooks`
- whether `MartyMarker_L3Booth.MartyStand` exists
- the booth glass path, material, transparency and reflectance

Report missing items instead of stopping. Update its mock test and row 5 of `R53_edit_session.md`. This will help show whether the old pale outline came from the grey textures or the glass. Make the document corrections above in the same pass.

### 2. Main job: the job gauges
I found no gauge files or claim yet. Follow `R53_hat_axes_review.md`, "Next Codex assignment", sections 1 and 2:

- **Capture:** write and mock-test the read-only gauge probe, then add it as row 6 of the Edit session.
- **Sample:** build one worn 1970s housing that frames the live display, covering both the moving-needle and text-only types.
- **Budget:** one shared mesh, at most 1,500 triangles, one 1024 texture set and no new lights.

**Done when** the probe tests pass and the title, state and needle stay readable at 3 and 8 studs, in dim light and by torch. Mark the size as assumed, and make no variants before live measurements.

**Limits for both:** scratch and local files only. No Studio writes, uploads, commits or production edits.

**If Game is free in Edit first:** run the existing session in its listed order. Add the new checks if they are ready.

## Claude's work

1. Finish the CAM 07 review.
2. Check the added Dosing tests.
3. Prepare the combined patch against live source.

## Owner decisions

**None are needed for the local work.** Later:

1. **Chinmay and Ryan:** approve the booth capture before it is saved, and any CAM 07 replacement before upload.
2. **Chinmay:** approve the commit and the combined Studio write.
3. **Chinmay:** decide whether a torch may reveal Marty early, only if Play shows that it does.
