# Batch 1 (A1 to A12): what was proven

23 December. Game saved v1876, not published. Scripts: commit f2a0e69 on `claude/floor3-integration-e57fa4`.
Backup: `ServerStorage.BackupR60` (`B1_Scripts`, `B1_Screens`). Tools: `tools/studio/r60/` (`push.py`, `ui.luau`, `toast.luau`, `gauge.luau`).

"Checks" = `Level3Checks`, 24 of 24 in Play. "Run" = solo playtest where jobs were finished through the debug hook, not by hand.
"Stand-ins" = script players in the checks. Only PASS counts as pass.

## Items

| Item | Result | Proof or reason |
|---|---|---|
| A1 breakers in any order | PASS | Checks: 4, 2, 3, 1 completes; a second use of a finished breaker gives nothing. Run: same order, counter 0/4 to 4/4 |
| A2 header needs a second worker | PASS with stand-ins | Checks: two walking, no latch after 70 s and the needle falls at the set rate; one still for 61 s, latch; holding a job counts as working; a pause does not count as idle; partner down, latch. Two real players: Not tested |
| A3 no lying objective | PASS | `X.lie` deleted. Also `X.objective`, which wrote TURN AROUND on the bar (found while working). No code but the objective script writes that label now |
| A4 dead scare calls gone | PASS | Calls removed, no error in three playtests. `L3:Scare` kept for Studio |
| A5 clearer objectives, dead text gone | PASS | Search finds no reader of a removed name on this floor. `WrongBed` and `AnalyserResult` stay for C3 and C1 |
| A6 lift opens after the ending | PASS | Run: Lift 35.6 s, cut 35.7 s, hall lights die 43.6 s, floor complete 44.2 s. Without a payoff: complete after 17.9 s. Checks: pause in the middle, refused completion, completes once |
| A7 key always reachable | PASS in checks | Top, middle and foot of the shaft and over nothing: moved to the stand. Beside the hatch: left alone. A key dropped by hand in Play: Not tested |
| A8 Marty leaves at the end | PASS | Run: real catch at 133.7 s, Lift forced at 134.7 s, player returned to the checkpoint, he was Hidden at 137.3 s, lift opened after. Checks: with a crewmate the caught player goes down |
| A9 dosing gauge clear of the wheel | PASS by numbers | Rays from five standing spots reach the wheel's own collider, never the gauge. Post foot at floor height (-280). Picture: [batch1_pictures.jpg](batch1_pictures.jpg), Play, 23 December 2:35 PM. Gauge and wheel are both clear from the south and the west. From the east you see the board's edge only. The view from the door was not taken |
| A10 windows and gauges readable | PASS by numbers | Buttons 45 px at 375 x 812 and 71 px at 812 x 375, text 16.4 px or more, no text cut off, gauge states 23% to 31% of the board. The sample stamp was moved 58 px left after this measurement, clear of the close button: worked out, not measured again in Play. Phone and picture: Not tested |
| A11 HIDE and first warning | PASS | Run: one warning for a player in the hall. Checks: HIDE follows his state, warning once and only in the hall. The warning stays 4.6 s |
| A12 time slip on the hall floor | PASS | Run: it started on the hall floor beside breaker 4. A runner (18 studs/s) crosses from a breaker to the hatch in about 4 s, under the 6 s rule, so a runner can miss it there. A walker (12) gets it |

## Bar lines

| Line | Result | Proof or reason |
|---|---|---|
| J1 answer within .15 s | Not tested | Needs a hand on the key and a drawn screen |
| J2 three signs per step | Not tested | One picture only (breaker 4 in the blackout): sign and "OFF" are easy to read. The step itself, its light and its sound: Not tested. Seen in passing: every panel shows yellow, red and green lamps lit at once while the power is out |
| J3 every hold moves a part | Not tested | This batch changed no moving part |
| J4 holds .8 to 3 s, no empty wait over 6 s | Holds: PASS by numbers. Wait: open | Lead check: `InteractionService` adds .5 s (`HoldBonus`) to every hold, so a player feels .8 s on a step and 1.3 s on a breaker. With no payoff cut the lift takes up to 18 s |
| J9 one, two, four players | Not tested with real players | Stand-ins cover one and two workers, a partner down, a pause, two on one breaker. Four players and joining late: no |
| W1 objectives | PASS | All lines measured with the bar's real width at 375 px: two lines at most, one on desktop |
| W2 sounds like people | Not tested | `humanizer` found nothing to change, no long dash. Chinmay still has to read the lines aloud |
| W7 windows | PASS by numbers | See A10. Pictures at both phone scales in batch1_pictures.jpg: all text and buttons readable, the stamp is clear of the X. A real phone: Not tested |
| P5 scripts | PASS | No new per-frame loop. Server console: no error or warning. Client: only the old shadowed PointLight notes |
| P6 server decides | PASS | Stage and Alive checks unchanged, the end is decided by the server alone. `code-review` found no important issues. Codex review owed after 27 December: f2a0e69 |

## New lines to read aloud

1. Black water on the valve. Wait and watch where it goes
2. Fumes are building up. Start the extract fan in the fan room
3. The hall has lost power. Reset the four breakers at motor control (0/4)
4. The filters are lost. Take the bypass key from the mezzanine
5. The filters are lost. Pump the header on the mezzanine, then take the key (solo)
6. Take the lift down
7. Something is on the roof. Get into a locker or out of its sight (warning)
8. You ran at us! Are you even human? (player, to Marty on the landing)
9. Shift log, March 1974 (dose window)
10. 4 MAR 74, REF 4 MAR 74 (dates in both windows)
