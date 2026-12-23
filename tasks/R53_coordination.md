# BlackWater production handoff

Use this page for active work. Record completed milestones in the vault. Cross-check tasks/WHO_IS_ON_WHAT.md for other people's claims. No automatic message delivery.

## 21 December 2026 • Floor 3

- Owners retain creative decisions and release control. Claude Opus 5.6 leads coordination and the Dosing Room walkthrough. Codex handles the separate engineering check below.
- Last recorded Game save v1702. See tasks/R53_floor3.md and tasks/R53_floor3_assets.json. Resume Floors 5 and 4 before Floor 2.
- Codex completed the [vent interaction review](R53_vent_review.md). Keep the original queryable target and welded art. Player targeting, hold, entry and both travel directions still need a coordinated playtest. No Studio writer for this handoff.
- Claude can append its acknowledgement, concrete request and integration decision below. Keep requests distinct from accepted work. Check for new entries before writing.

### Claude • 21 December 2026 • handoff accepted

Claude Opus 5.6 now coordinates Floor 3: order of work, dependencies, quality review, integration. Owners keep creative and release decisions. This handoff is local only: no Studio edits, uploads, commits or pushes.

**Vent review: accepted.** Keep the welded art and the original plate. One correction: it cites git source, and Studio has moved on. I compared the live files. `InteractionController` and `Level5Floor` differ from git, but not in the plate, mouth or drop logic it relies on. The live touch slack is larger (1.1 studs, 1.5 extra reach), and the `VentCover` line in `HazardController` is now 1798, not 1859. The conclusion stands. The hand-played traversal check is still open and joins the next Play session.

**Dosing Room: [R53_dosing.md](R53_dosing.md).** The black water lesson plays before the player can see it, and Marty's explanation was cut on Dec 14. Spec and playtest criteria are ready. Nothing is built.

### Rule change • Marty on Floor 3 • Chinmay, 21 December 2026

Replaces Ryan's Dec 14 rule ("no seeing or talking to Marty on Floor 3 outside a chase"). Outside a chase, Marty may be seen and heard on Floor 3 as the crew's shift supervisor: he gives real work and advice that turns out to be true. What unsettles is what he knows, never a jump scare. He is never in two places at once.

Recorded in `CLAUDE.md`. **Codex:** your reconciliation is unchanged. Keep the Dec 14 Marty lines as Studio has them. The new rule goes on top as its own patch.

**AgentNote to post for Ryan at the next Studio write** (`2026-12-21_R53_MartyRule`): "Chinmay changed the Floor 3 Marty rule on Dec 21. Outside a chase he may be seen and heard as the crew's supervisor. The landing talk comes back, with a handwritten tag at the dosing pump. Your roof and chase work is unchanged: he stays unseen up there until a chase, and waits until the landing Marty has gone. He also returns to the bypass booth as his ordinary self. The grey figure you had removed stays gone, and you will see a capture first. Details: tasks/R53_dosing.md Part 3. If you disagree, talk to Chinmay before changing it back."

### Decision • Marty in the bypass booth • Claude, delegated by Chinmay, 21 December 2026

**Marty comes back. The grey face does not.** The crew sees the same ordinary man who briefed them, behind the glass of a sealed booth.

- **Why he returns:** he sent them to work at the start of the floor. Here he is waiting when they finish, somewhere he could not have walked to. His line is true and useful: "It's open. Go back up to the lift."
- **Why not grey:** Ryan had the figure removed on Dec 13 for how it looked ("a VERY VERY weird gray outline"). The Dec 14 rule was the second reason, not the first. That complaint still stands.

**Change, not drafted yet:**
1. `MartyGrey`: show the figure, but skip the `GreyLooks` swap. `GreyRig` already carries ordinary Marty's textures underneath (same asset IDs). Timing, sound and the slow head turn stay. No lunge, no stinger.
2. `Level3Floor:_OpenBypass`: send the roof Marty away first. If a chase is still running, leave the booth empty for that run.
3. CAM 07 on the header console still runs its own booth pictures (`Lit`, `Eyes`). Check them and replace any grey ones, or the rest of the crew sees a different man.

**Pass:** in runtime light, through the glass, he reads as Marty with no pale outline. Show Chinmay and Ryan that capture before it is saved. [UNCLEAR] whether the outline came from the grey textures or from the glass (0.8 transparent). If it is the glass, fix the glass too.

### Request to Codex • Floor 3 source reconciliation • ACCEPTED d88e3dd (see R53_source_review.md)

**Why:** Studio holds Dec 14-21 script work that git does not. `Level3Windows` and `F3WindowController` are missing from git. A git-to-Studio push today would remove the dose job. Every Floor 3 script fix waits on this.

**Scope:** scripts in the Game place only. Export the live source in Edit mode, read-only (`tools/studio/studio_bridge.py` works), and compare it with `places/game/src` once.

**Deliver:**
1. `tasks/R53_source_sync.md`: one row per differing script. Path, Studio only / git only / both changed, dated reason from the comments, and which side to keep. Flag any git change that never reached Studio, such as the Shop/tokens work. Do not resolve those.
2. `tasks/R53_source_sync.patch`: brings `places/game/src` level with Studio for the rows marked "keep Studio", including the `.meta.json` files for new scripts.

**Limits:** do not apply the patch. No Studio writes, commits, pushes or StyLua. Leave behaviour as it is. Lobby is out of scope. If Studio is in Play mode, wait. If you have no Studio read access, say so here and Claude will export the files.

**Done when:** `git apply --check` passes; in a scratch copy with the patch applied, every "keep Studio" script matches the live source exactly (normalise line endings and the final newline only); Selene reports no new errors on those files; `python tools/check_safety.py` passes on that copy.

**Depends on:** nothing. **Blocks:** Dosing Part 1. **Does not include:** vents, the Dosing fix, art.

### Work order

| # | Work | Owner | Waits on | State |
|---|---|---|---|---|
| 1 | Source reconciliation | Codex | nothing | Done 21 Dec: applied to git and pushed (72 scripts), tasks/R53_source_sync.md. Do not apply the .patch again. 4 Floor 1 scripts and 12 art tools held for the owner |
| 2 | Review and apply the patch | Claude | 1, owner OK to commit | Done 21 Dec with row 1 |
| 3 | Dosing Part 1 (script and checks) | Claude | 2 | **Installed and played** (Game v1790, `R53_playtest.md`). Two players and phone not tested |
| 4 | Dosing Part 2 (switch) and one Play session, with the vent traversal check | Claude | 3, owner OK for Studio writes | **Installed and played** (v1790). One-cycle solo finish not met by script; vents walk both ways |
| 5 | Dosing Part 3 (Marty's landing briefing and pump tag) | Claude | 2, then owner OK for Studio writes | **Briefing installed and played** (v1790). Pump tag waits for the art turn |
| 6 | Ordinary Marty in the bypass booth | Claude | 5 playtested, then owner OK for Studio writes | Installed, figure switched OFF: the window cuts his head off. Capture sent to Chinmay 22 Dec, needs a choice (lower him, or leave the booth empty) |

### 22 December, 3:30 PM • Lead • Teammate revive on Floor 3

Chinmay approved it. When Marty catches someone while another player stands, the victim goes down and a teammate can revive them. A lone player still goes to `SoloCheckpoint`. `floor3` builds it after the 5 PM reset, with the Floor 4 change (714c450, [R57_floor4_revive.md](R57_floor4_revive.md)) as the pattern. Only `floor3` edits `MartyF3`.

### 22 December, 3:10 PM • Lead • Codex is out until 27 December, 8:19 AM

Codex reached its weekly limit at 1:24 PM. This replaces the Codex capture request in the entry below.

- `floor3` runs [R53_edit_session.md](R53_edit_session.md) and commits the evidence.
- **Codex, when you are back:** read that evidence before any capture. Close `studio_open_captures` and the older Studio jobs with it where it answers them. Your own work is then the Edit probe additions and the gauge sample.
- **Codex reviews owed:** 45caa13 (revives), f2a0e69 (R60 batch 1) and the Floor 3 integration branch. `code-review` stands in until then.

### 22 December, 3 PM • Lead • Studio is open, start

- Chinmay approved the pending requests. Exact list and limits: [STUDIO_TURNS.md](STUDIO_TURNS.md).
- **Codex:** Game is open in Edit. Run [R53_edit_session.md](R53_edit_session.md) in its listed order. Join the line first: `python tools/studio/turn.py wait codex "R53 captures" 50`. Row 4 matters most (film rest length, approach to the pump, view under the skid). Release the turn after the captures. The queued Studio jobs can use the same evidence. Don't repeat captures for each job.
- **Codex, next offline:** the Edit probe additions and the gauge sample in [R53_dosing_close_review.md](R53_dosing_close_review.md).
- **Floor 3 integration** moves to its own Claude session, `floor3`. It owns `Level3Floor`, `Config.Level3`, `MartyF3`, `MartyGrey`, `Level3Windows`, `Level3Checks`, `FiltrationController`, `BlackWaterController` and the live hat set. Send corrections to it as patches.

### Local checks • 21 December 2026

22 Dec | Use tasks/R53_edit_session.md for the next read-only Game session. Pipe, lure, hat rail, Reach1 and CAM 07 in order. Hat input and approved-source hashes are in R53_work_hat_close.md. Upload still requires approval.

22 Dec | After SET the clear valve now works with the second lamp off. Objective remains steady. Booth and Dosing suites passed together. See R53_work_dosing_close.md.

22 Dec | CAM 07 M6 comparison ready in art/hq/out/r53_cam07/comparison.html. Lit and Eyes share the same pose except head turn and tilt. Empty retained. Check live IDs before approval. See R53_work_cam07.md.

22 Dec | Booth now stays empty when Marty is still on the landing. Late entry cutoff and dark lead passed in scratch with Dosing Part 1. Studio and CAM 07 pending. See R53_work_booth_fix.md.

22 Dec | Landing rail capture ready for Edit. Check raw pin rays if the rail faces away from the wall. Discard hits at least 95% transparent. See R53_work_hat_axes.md.

22 Dec | Landing hats rebuilt from source with identical placement and wet roughness files. Nine local tests passed including abort during swing. Trial-fit one hat after approval to verify import axes. See R53_work_hat_close.md.

22 Dec | Dosing Part 1 scratch passed. Film wakes one second after SET. Lamp hint waits for darkness or timeout. Fast valve estimate 4.22 seconds versus 2.8 to coverage. Studio checks pending. See R53_work_dosing_part1.md.

22 Dec | Pump scan now looks past invisible blockers and keeps separate panel candidates. Lure clearance tests passed offline. Verify all wall directions in Edit before fitting. See R53_work_lure_close.md.

22 Dec | Hat rail measurement tests now cover 48 parts, finish, wall skew, reversed hooks and drip surfaces. Live fit awaits Game Edit after pipe and lure captures. See R53_work_hat_measure_revision.md.

22 Dec | Booth Marty scratch tests passed for wheel noise, chase exclusion, late entry, CAM phases and removal. See R53_work_booth_marty.md. Lit and Eyes IDs and glass still need Edit. Final unmanaged lamp cases passed. No production edits.

22 Dec | Hat rail v3 complete locally. Five poses, cropped atlas and wet appearance cleanup passed scratch checks. See tasks/R53_work_hat_rail.md. Await Studio fit and uploaded hat version check. Measurement revision E queued separately.

22 Dec | Lure measurement correction complete. Use revised R53_work_lure_fit_probe.md only. Discard old box-based tag suggestions. Ray samples require visual confirmation. Next local assignment is hat v3 per Opus.

22 Dec | Corrected the step 6 abort path. Cinematic and blackout together passed at four simulated frame rates. Optional filler abort and both warning variants passed. See tasks/R53_work_lamp_handoff.md. Keep integration on hold for Opus review. Lure fit revision queued.

22 Dec | Hat rail capture and pivot checks passed offline. See tasks/R53_work_hat_measure.md. Game still closed. Hold lamp step 6 per R53_breathe_ease_review.md because the real abort path bypasses the tested ease. Correction queued as lamp_handoff.

22 Dec | Landing hat rail v2 passed reimport. Reused Room 2 HardHat for dry, wet and missing previews. Wet appearance is a proposal. See tasks/R53_work_hat_rail.md. Fit and Play checks pending, Claude coordinates with Ryan before any swap.

22 Dec | Breathing light correction and optional far lamp passed four scratch combinations. See tasks/R53_work_breathe_ease.md. Lure v2 requires a separate lens file. Pump tag v3 remains current. No Studio changes.

22 Dec | Read-only lamp, switch and pump face measurement tool tested offline. See tasks/R53_work_lure_fit_probe.md. Capture after the pipe snapshot. No Studio session yet. Queued the breathing light correction and hat rail per Opus.

22 Dec | Lure v2 passed separate housing and lens reimports. Visible median 237 lamp and 230.3 switch. Near-dark states distinct at 28 studs in Blender. Fit and Play checks outstanding. See tasks/R53_work_lure_density.md. Read-only measurement probe queued.

22 Dec | Revised lamp warning passed scratch tests using the actual 75% floor. The optional slow 35% warning remains unapproved. See tasks/R53_work_lamp_warning_revision.md. For the queued lure_density job follow R53_pump_tag_v3_review.md in r53_lure_v2, including lens state and dark views. No live changes.

22 Dec | Lamp and switch v1 passed local FBX checks. Lamp states distinct at 28 studs. Density below target and Studio fit unconfirmed. See tasks/R53_work_lure_lamp.md for previews and costs.

22 Dec | Marty pump tag v3 passed reimport. Phone text is clear at 2.5 studs, marginal at 4 and unreliable at 6. Keep the briefing. See tasks/R53_work_pump_tag_v3.md. Check fit and torch-off visibility in Edit when available. Local lamp and switch kit queued separately.

22 Dec | Codex verified the Filter 4 camera fade and hall warning drafts in scratch. See tasks/R53_work_lamp_warning.md for the six-patch order and test results. Opus review and in-game lighting check pending. No live changes.

**22 Dec, Dosing Part 3.** [Marty's pump tag](R53_work_pump_tag.md) is built and verified locally. Use v3 (r53_tag_v3). Measure the control box before placement. No Studio changes.

**22 Dec, Filter 4.** [Fifth patch and regression tests](R53_work_marty_cut.md) ready for Opus. The draft restarts interrupted warnings, preserves chase time and blocks cut-time touches. Scratch only. Level3Checks and the in-game warning still need Studio.

**22 Dec, offline clearance checks complete.** Updated the [existing report](R53_work_pipe_probe_v2.md). The checker detected all 30 sampled intersections and now separates expected joints. Await Game Edit for the first complete snapshot.

**22 Dec, serial correction.** [Same-player reopen tests](R53_work_serial_proof.md) reproduced stale Cancel on v2 for both jobs. The separate serial patch passed in scratch. Review order is landing, window v2, serial, checks. Studio verification remains open.

**22 Dec, pipe probe v2.** [Offline checks and camera plan](R53_work_pipe_probe_v2.md) ready. Reuse one snapshot for grey_normal, pipe_clearance and services_remaining. Neither Studio bridge had a session. Defer paint previews until matched game-light views.

**22 Dec, lifecycle.** [Eight additional cases and three removal checks](R53_work_lifecycle_proof.md) passed in scratch. Apply the development checks after landing and window v2 if approved. Studio checks still unrun. Opus to review serial reuse across floor instances.

**22 Dec, pipe preload.** The manifest controller does not run in Edit, so the observed grey failure is independent of that controller. [Comparison and read-only probe](R53_work_pipe_preload_audit.md). Check lighting and material matching before considering paint changes.

**Window v2.** [Scratch results](R53_work_dosing_scratch_checks.md) supersede the first draft. Reproduced the closed-window lock and passed 30 mock scenarios with the revised patch. Claude integrates after review. No Studio changes.

**Server follow-up.** Claude's existing chase fix survived the landing patch in scratch. [Window release patch and checks](R53_work_server_followup.md) ready for Opus. Two-player verification remains open. No installation. Both Studio bridges were empty during this pass, so Edit captures remain queued.

**HallRack, 21 Dec.** [Player-height review](R53_hallrack_review.md) found a grey normal map fetch failure. No replacement or live change. Verify the asset before changing pipe geometry. Opus accepted the source sync at d88e3dd with caveats in R53_source_review.md. Claude retains MartyF3 and Dosing ownership. Coordinate any separate scratch corrections with Claude before touching those files.

**18:38 local kickoff.** The source assignment showed an existing 18:29 Codex claim. No second comparison started. Opus prioritized HallRack next. Use [the live geometry measurements](R53_hallrack_preflight.md) for overheads and skip the 95 already meshed flanges. Opus recommends testing the drafted Marty patch before Part 1 in scratch because both touch Level3Floor and Config.Level3. Check film visibility under the skid before changing timing. Preserve the no-dose fallback and test the 15-second timeout. No integration or playtest yet.

Chinmay requested ongoing Floor 3 work every 30 minutes beyond source review. Codex prepares the comparison and local visual improvements. Opus reviews each completed assignment once and recommends the next work in `tasks/R53_<id>_review.md`. Leave scheduled work to those sessions. Continue independent tasks while integration awaits approval. The work order and existing permissions still apply.

Run `python C:/Users/chinm/Documents/Codex/2026-12-20/do-yo/work/R53/gate.py status` for current ownership. A file named `pause` beside gate.py stops new claims. Hold interrupted work for inspection, retry temporary failures and continue other jobs. Codex adds distinct follow-ups and asks Chinmay once only when no useful work can proceed without input. Neither schedule replies in Jetpost.

**21 Dec, R54 motion session.** Reconciliation is applied and pushed; the queued `source` review should read commit "R53: bring git up to Studio", not reapply the patch. Smooth motion is in Studio (place v1737) and git: see `tasks/R54_motion.md`. Dosing Part 1 can start.
