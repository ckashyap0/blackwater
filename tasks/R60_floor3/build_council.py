import os
H=os.path.dirname(os.path.abspath(__file__))+'/';r=lambda n:open(H+n,encoding='utf-8').read().strip()
head='''# Floor 3: council playthrough

Round R60, 23 December 2026. Five advisors played Floor 3 on paper, from `R60_floor3_evidence.md` and its pictures. Five reviewers read the answers without names. A chairman wrote the verdict. None of them saw the audit's own findings. They are language models reading a pack, not players.

**One fact in the pack was wrong.** It said a last tape, "Keep to the lamps", plays at the end. That tape is switched off. The Outsider and the Contrarian built a point on it. The pack was corrected after they answered, and the reviewers and the chairman were told to drop it.

## Claims checked against the game

| # | Claim | Check | Result |
|---|---|---|---|
| 1 | The filter order answers itself: bar and outline name the next wheel | `Level3Floor:_Publish` | ACCEPTED |
| 2 | Breakers: all four outlined, the order counts, it stands only on small boards | `_Publish`, `Prepare`. The label on the big sign is hidden | ACCEPTED |
| 3 | The header locks for good when one of two players walks away | `_HeaderAlone`, one or fewer within 40 studs | ACCEPTED from code, not seen with two players |
| 4 | Samples: 1,024 studs, nothing in the hand, 14 s of waiting, no answer | Measured walk, `Analyse.Seconds`, `AnalyserResult` never shown | ACCEPTED |
| 5 | The black water looks like a flat black card | Pictures of 22 December | ACCEPTED |
| 6 | The last tape contradicts the light rule | `MartyF3:_ShiftTape` returns at once since 13 December | REJECTED. The tape never plays |
| 7 | The objective bar lies for 6 s and copies the true last order | `X.lie` in `MartyF3Client`, about half of players get it | ACCEPTED |
| 8 | The 1974 morning misses whoever goes straight to the wheel | `TimeSlip.canRun` needs the mezzanine in the bypass stage | ACCEPTED |
| 9 | One solo catch can end the threat | 60 to 90 s without him, hunts only in Filter 4 and Power, two at most | PARTLY. Right by the numbers, not timed |
| 10 | Breakers have no visible handle | `rooms/motor_W1` | ACCEPTED |
| 11 | Blower, wash pump and jar tester are on the floor already | Part list | ACCEPTED |
| 12 | Many will miss Marty at the glass, because the bar says "Climb out" | The way out is outlined from the moment the bypass opens | ACCEPTED as a risk, not observed |
| 13 | HIDE appears without a word of explanation | No text about hiding in `Config.Level3` | ACCEPTED |
| 14 | "04.03.74" reads as April to Americans | `F3WindowController`, lines 95 and 112 | ACCEPTED |
| 15 | The walk out asks nothing of the player | The water starts 150 studs behind them, the stair is 22 studs away | ACCEPTED |
| 16 | A hunt can cut off a wash | Hunts are allowed only in Filter 4 and Power, the wash comes before both | REJECTED |

## What the plan takes, and what it does not
- **Taken:** the backwash, visible bottles, a short trip with an answer, water that looks like water, the header lock, the true objective bar, the hide line, the date, the hunt-free wash with steps that stay done, a test with two players, a phone and a frame rate number before the big job.
- **Two filters for a small crew, not one.** The chairman says one. The plan keeps two, because the player must see a wash go right before one goes wrong. Each filter has its own table, so it does not become a tour again.
- **Breakers in any order.** The chairman wants a drawn order that needs light to read. The plan's default is any order: Floor 4 has just used an ordered row, the two pools already come for a torch at motor control, and two players can split it. The owners choose (Q2).
- **The false order does not move to a sign.** Signs on this floor stay true and few (R59).

# Verdict

'''
t=head+r('council_verdict.md')+'\n\n# Transcript\n\n## The question\n\n'+r('council_question.md').replace('\n# ','\n### ').replace('\n## ','\n### ')
for l,n in zip('ABCDE',('Executor','Outsider','Expansionist','Contrarian','FirstPrinciples')): t+=f'\n\n## Advisor {l}: {n}\n\n'+r(f'council_{n}.md')
for i in range(1,6): t+=f'\n\n## Peer review {i}\n\n'+r(f'council_Review{i}.md')
open(H+'../R60_floor3_council.md','w',encoding='utf-8').write(t+'\n')
