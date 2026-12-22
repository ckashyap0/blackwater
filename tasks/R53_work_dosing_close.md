# Dosing valve correction | 22 December

[Patch](R53_dosing_part1.patch) and [reproduction](R53_work_dosing_part1.md). Once the dose is set, the valve follows actual coverage. The objective continues pointing to the lamp if the film moves away while the second lamp is off. This supersedes the earlier restriction on the valve prompt.

Reapplied all ten patches in scratch at 45caa13. Both the event and timeout tests passed with a covered valve under a lit lamp, a dry valve when the second lamp expired, returning film and simulated diversion with both lamps off. The booth suite passed. Selene matched baseline with 19 warnings and zero errors. Safety passed for 104 lobby and 264 game scripts.

Studio checks now include completing a turn after the second lamp goes out while the film is away. They have not run. The simulated arrival is an input. Before judging torch safety, measure Reach1 and the approach to the pump because even sleeping film can snuff the torch. No production edits.
