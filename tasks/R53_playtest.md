# R53 | Floor 3 playtest | 22 December, 5:08 to 5:42 PM | session floor3

Game, solo, Studio Play, runtime light, real key and mouse input. **Saved v1790, not published.** Pictures: `R53_playtest_shots/`.

`Level3Checks`: **14 of 14 pass.** First run 11 of 14: two were a new booth check that wrote to a frozen config, one (dosing kickback) had been out of date since 12 December, when an early press became free. The game was right in all three.

## Dosing Room, played by hand (numbers from R53_dosing.md)

| # | Criterion | Result |
|---|---|---|
| 1 | Torch never dies before SET | **Pass.** Lit for about 15 s at the pump, film asleep |
| 2 | From the pump, see the film reach the first lamp and the lamp go out | **Pass.** Film moves 1.1 s after SET, covers the valve at 3.1 s, lamp dies at 11.8 s (two runs). The bar names the switch only then |
| 3 | From the switch, see the second lamp light and the film leave | **Pass.** Lamp, wheel and film all in view |
| 4 | Solo finish on the first lamp cycle, with one early press | **Not met.** 2 of 3 turns, timed by script. The film needs about 6 s to clear, three clean turns take 4.8 s, the lamp lasts 11 s. Turns are kept, so one more flip finishes it. A person may do better |
| 5 | Two players, no stuck state or flicker | **Not tested** (one player) |
| 6 | Phone prompts | **Not tested** |
| 7 | Vent starts after the third turn, console clean | **Pass** for the stage. Console: no errors from these scripts, many missing-asset warnings that were there before (texture ids "No asset content representation") |
| 8 | Marty on the landing, passage shut until line 8 | **Pass.** Opened 32.7 s into the talk, as line 8 started |
| 9 | Marty gone when the crew comes back, nobody sees him go | **Pass** for leaving unseen (he went as the player walked off). Nobody walked back to look |
| 10 | No roof Marty while he is on the landing | **Pass** for a short stay (roof Marty Hidden until he left) |
| 11 | Turn started just before the lamp dies still finishes | **Not proven.** The turn landed 0.1 s before the lamp died. `Level3Checks` covers the rule |
| 12 | Four players and the tag | **Not tested.** The tag is not placed yet |

The real test, a person who has never played it, has not been done.

## The film under the skid (the open question)

**It can be seen. The path does not need to move.** From the pump it shows on both sides of the skid and is hidden only under it (`film_left_of_skid`, `film_runs_to_lamp1`). It does look poor: a flat, pure black strip with square corners. An art pass on the film (soft edge, wet sheen) would do more than a new path.

## Booth: Marty has no head

The figure is off (`Config.Level3.Grey.Figure=false`). Forced on in a playtest only: no pale outline, but the top of the window cuts him off at the chin (`booth_compare`, left). With `MartyStand` 1.45 studs lower his face is framed from both spots tried, and the sill hides his legs (right). Nothing was moved in the place. **Needs Chinmay:** lower him and switch him on, or leave the booth empty.

## Vents 31 to 36

All six traverse in both directions with E and W (`tools/studio/r53/vent_walk.py`). OPEN VENT from the room worked at 31A, 31B, 32A, 32B, 33A, 34A, 34B, 35B, 36B, and from inside at 33B and 36A. **Not tried from the room:** 33B, 35A, 36A. A fallen cover never caught the player. Phone not tested.

## Also seen
- The PRESSURE board hides the wheel, and with it the prompt, when you stand right under it (`board_hides_valve`). The straight lines from the switch and the door are clear.
- The payoff cut plays after the bypass opens.
- Pump tag, switch v2 and hats are not placed yet (art turn).
