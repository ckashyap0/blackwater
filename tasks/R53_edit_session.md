# Floor 3 | next read-only Game Edit session

Use the [coordination board](R53_coordination.md) and a fresh claim for the relevant job. Confirm Game 96605018559143 is free in Edit. Stop on Play, another inspector, a pause or a changed session. Record the latest confirmed save separately from the opening version. No placement or asset changes.

From the repo root, prepare a fresh local folder and the capture command.

~~~powershell
$dir = "tasks/R53_session_" + [DateTime]::UtcNow.ToString("yyyyMMddTHHmmssfffZ")
New-Item -ItemType Directory -Path $dir -ErrorAction Stop
function Save-R53Evidence($probe,$name) {
  $file = "$dir/$name.json"
  python tools/studio/studio_bridge.py luau "tasks/R53_$probe.luau" --place Game --dm Edit | Out-File -Encoding utf8 -NoClobber -ErrorAction Stop $file
  if ($LASTEXITCODE) { throw "Bridge failure. Keep partial." }
  $data = Get-Content -Raw $file | ConvertFrom-Json -ErrorAction Stop
  if ($data.place -ne 96605018559143) { throw "Unexpected place" }
  $data.version
}
~~~

Run each row separately. A failed check leaves that result unproven. Preserve partials and continue independent checks if the session is still valid.

| Order | Command and output under $dir | Shots and stop condition |
|---|---|---|
| 1 · [Pipes](R53_work_pipe_probe_v2.md) | `Save-R53Evidence pipe_snapshot pipes` → pipes.json. Run both linked Python checks against this file. | Grey and Blue, then normal and grazing angles for BigPlant, Entry and HallFill2. Use [verified coordinates only](R53_hallrack/shots.json). Stop on missing areas or count mismatch. A pending fetch does not prove failure. |
| 2 · [Lures and pump](R53_work_lure_fit_probe.md) | `Save-R53Evidence lure_fit lure` → lure.json. Run `python tasks/R53_lure_fit.py "$dir/lure.json"`. | Straight-on control box, lamps and switches, then oblique candidate views. Read skipped and blocked first. Check visible descendants of skipped parts. Treat affected sides as unknown. Stop fitting on ambiguous refs, invalid counts or unverified wall direction. |
| 3 · [Landing rail](R53_work_hat_measure.md) | `Save-R53Evidence hat_measure hats` → hats.json. Run `python tasks/R53_hat_measure.py "$dir/hats.json"`. | Front and side. Confirm Hook1 side and hat colour. Inspect any deviation from 48 parts. Ignore hits at least 95% transparent. Check raw pin rays if pivot rays fail. Stop fit claims if wall or floor is uncertain. |
| 4 · [Dosing path](R53_dosing_part1_review.md) | `Save-R53Evidence edit_reach reach` → reach.json. Read Points, RestLength and Asleep for the tagged Dosing reach. | Eye height at the pump facing the wheel and first lamp, plus approach. Compare resting stretch with the walk and six-stud torch range. Flag missing or ambiguous points, missing rest or hidden route. Edit cannot prove torch timing. |
| 5 · [CAM 07](R53_work_cam07.md) | `Save-R53Evidence edit_cam cam` → cam.json. Compare ChamberMonitor Lit, Eyes and Empty IDs with confirmed asset records. | Booth glass straight and oblique, plus console framing. Stop if the monitor is ambiguous or any ID is absent. Preserve matched ordinary Marty images. No replacement based on filenames. |

For each row create a separate UTF-8 shot list with unique IDs and measured camera and target coordinates following the [bridge format](../tools/studio/studio_bridge.py). Omit placeholders. For example, use `python tools/studio/studio_bridge.py shots "$dir/pipes_shots.json" "$dir/pipes_views" --place Game` for pipes. Save each frame by shot ID and check that it opens. Keep Play-only shots on the [booth list](R53_work_booth_marty.md).
