# Findings, draft (code part). Merged into R56_floor4_audit.md after the walk and the council.
Severity: S1 = stops, kills or loses a first-timer. S2 = confuses, bores or breaks the fiction. S3 = rough edge. V = verified (code or live), I = inferred.
L4F = Level4Floor.luau, MF4 = server MartyFloor4.luau, CF4 = client MartyFloor4.luau, CORE = MartyF4Core.luau, CRC = ControlRoomController.luau, CFG = Config/Level4.luau

Bar lines (L, M, G, R and H numbers) are defined in bar.md. Chinmay, 22 Dec: judge everything against that bar; the bar for replacing is low.

| ID | Sev | Finding | Evidence | What the player experiences | V/I |
|---|---|---|---|---|---|
| P1 | S1 | Four of five jobs are flat 2D windows, two of them (Upload, Radio) one button and a wait | CRC:639-866, L4F:334-360 | You stop being in the room. Floors 5 and 3 use the world itself | V |
| P2 | S1 | 28 s of standing still in the core room | CFG RebootSeconds=28; L4F:_RebootStep | The climax is a progress bar | V |
| P3 | S1 | The walk to the core after the blackout is empty | MF4:1415 `if false and`; CORE:517, 574, 877-880 RED_QUIET | The best set-up on the floor pays nothing | V |
| P4 | S2 | All five jobs open together, no order, no reason, no link between them | L4F:86-93, CFG Jobs | A checklist. Nothing says what the room does or why it needs these | V |
| P5 | S2 | Tune the radio does nothing: the radio is off on this floor | CRC:419-420 | You fix a radio and hear silence | V |
| P6 | S2 | The upload has no failure and no input after one click | L4F:193, CRC:646-696 | 8 s of reading a bar | V |
| P7 | S2 | Dials lock themselves, no failure | CRC:777-820 | Hold plus until it stops | V |
| P8 | S2 | Breakers: a wrong lever resets all five silently at a glance, costs only time | L4F:169-176 | Brute force is cheap, no scare, no consequence | V |
| P9 | S2 | Chase objective is `...` | CFG Chase='...' | A first-timer who has not learned the way has no instruction. The outline on the lift control is the only help | V |
| P10 | S1 | BEING REPLACED. Chinmay decided on 22 Dec that the teammate revive comes back; motion is building it. Until then one touch is death and teammates cannot revive | MF4:953 bypassDowned | A lone player still goes straight to Dead after the change, unless motion changes that too: SurvivalService sends you there when nobody else is up | V |
| P11 | S2 | One idle player blocks the restart | L4F:378-381 | Crew of 4 waits on whoever is in a menu | V |
| P12 | S2 | A downed player keeps a job locked for up to 120 s | L4F:463-468 | 'Busy' with nobody there | V |
| P13 | S2 | Hint says "Stay close to the core", the zone is the whole room | CFG RebootRoom, StarterGui RestartBar | Players huddle for no reason | V |
| P14 | S2 | Job text says "Control Room walkway"; the breaker bank is on the control room floor | CFG Jobs[3].room, bank at (22,-90) | You look for a walkway that is not there | V |
| P15 | S3 | The job count shows three times: bar, list, restart bar and percentage | L4F Publish, StarterGui | Noise | V |
| P16 | S2 | Terminal in the world says PRESS E on phone and pad | StarterGui/UploadTerminal text | Wrong instruction | V |
| P17 | S2 | Close button 22x22, text 10-14 px in the windows | UI dump | Too small for a thumb | V (size), I (feel) |
| P18 | S2 | Crew of 4: one player per job for about a minute, then all stand for 28 s | step log | No shared moment. Nobody needs anybody | V |
| P19 | S3 | Config.Work.Breaker=.6, ShowRadioSubtitles=true, CLAUDE.md "Lever jobs" are stale | CFG, L4F:366 | None. Misleads the next builder | V |
| N1 | S2 | Marty's arrival talk was written for after the power returns; it plays on arrival | MartyTalk L41 | "You weren't normal back there" refers to the lift scare only if the player connects the two | V |
| N2 | S1 | His second line, "Lift's right there. Go on.", sends you back to the lift you just left | MartyTalk L42 | Wrong direction from the one person you ask | V |
| N3 | S2 | He gives no work, no reason, no warning | L41 | Your supervisor meets you and says nothing about the job | V |
| N4 | S2 | Floor 3 opens with "Your arms were black", which never happens on Floor 4 | MartyTalk L3A1; death cut shows a black mouth | A reference to a scene nobody saw | V |
| N5 | S2 | No readable lore on the floor | L4F:389, CRC:419 | Mercer, 1962 and 3:12 never reach the player here | V |
| H1 | S2 | CCTV scare searches at the authored height, the floor plays 150 studs higher | CF4:1359, 1368, 1443 | Expected: the picture never appears. CHECK LIVE | I |
| H2 | S2 | Footprints and the last-light reveal need MartyLastPos, which is normally nil now | CF4:240, 1331, 1560 | Two effects never fire | V (code) |
| H3 | S3 | About 400 lines of hunt, grab and neck code cannot be reached; WakeSpots and DroppedTorches wired for it | MF4 | Four torches lie about for no reason | V |
| H4 | S2 | He starts the final chase from a corner of the room you stand in | ChaseSpawns x +-34, z -158/-177 | Reads as a pop-in; you never see him arrive | V (positions), I (feel) |
| T1 | S2 | Ambient radio picker has no repeat guard | L4F:476-478 | Moot while the radio is off; fix before it returns | V |
| T2 | S2 | 175 lights, most of them PointLights, 52 with shadows | lights.csv | The most expensive light type, on the densest floor | V |
- P10 note: final by Ryan's choice (Dec 4 c: "the scare IS the death"). The comment block above MF4:_Kill still promises a 30 s downed state: stale. Both real chasers (MartyF3:608, MF4:953) pass bypassDowned.

## Bar lines the code findings already fail (rooms and models wait for captures)
| Bar line | Findings | State |
|---|---|---|
| G1 different physical action per job | P1, P2, P6, P7, P8 | FAIL. Four of five jobs are windows; Dials and Radio are both "hold a button"; the breakers are the same .8 s hold five times |
| G2 next goal readable from the world | P4, P9, P14, N2, N3 | FAIL. No arrows, floor plan or signs beyond the room plates; the chase bar says `...` |
| L2 no block props within 10 studs | inventory.csv plain parts: MainControlDesk 109, Radios 108, UploadTerminal 63 | FAIL by part count; the visual verdict waits for captures |
| L6 sound in every room | P5 | Not verified by ear |
| H2, H4 crew and leaver | P11, P12, P18 | FAIL in code; no crew run done |
| H3 phone | P16, P17 | FAIL by size; not tried on a phone |

## The returning teammate revive: can a rescue work here?
Read from the current rules. Motion's version may change them. Facts: down for 30 s, hold 4 s to revive, one revive per player per floor, 3 s of protection after it (SurvivalConfig). Marty goes back to the chase as soon as he lets go. He runs at 9.5 rising to 14.25; players walk at 12 and sprint at 18 for about 5 s.

| ID | Sev | Finding | V/I |
|---|---|---|---|
| R1 | S1 | A downed player holds up the lift: ElevatorPolicy.luau:17 returns RescueRequired while a connected player is down. The crew waits until the rescue, or until the 30 s run out and the player is dead | V |
| R2 | S1 | From the lift, a rescue in the core room is about 340 studs there and back: 28 s at a walk plus the 4 s hold, against a 30 s timer. Reaching the body alone takes about 14 s, so the revive fits, but the way back is under chase. It is realistic only when a teammate is already close | I |
| R3 | S1 | The 4 s hold needs Marty busy with somebody else. I found nothing on the floor that lets a teammate draw him off | I |
| R4 | S2 | A second catch of the same player on this floor is final (RevivesPerFloor=1). Whether any text says so is not checked | V (rule) |
| R5 | S2 | If somebody goes down while the doors close, the doors reopen (ElevatorService.luau:444) | V |

For the plan: test each row with 2 players once motion's version is in. Candidate fixes: a clear lift message, and a way to draw him off long enough for the hold.
