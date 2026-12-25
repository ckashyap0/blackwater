# Grey pictures of a kit. Waits for the Blender slot (one job at a time on this PC), then runs.
# powershell -File tools/studio/r65/grey.ps1 hall_lift_a inside 50
param([string]$Kit, [string]$Out, [int]$WaitMinutes = 50)
Set-Location (Resolve-Path "$PSScriptRoot\..\..\..")
$dir = "art\hq\out\$Out"
New-Item -ItemType Directory -Force $dir | Out-Null
# one Blender at a time on this PC, and none while someone plays in Studio (lead, 25 December)
python tools/studio/r65/pc_free.py $WaitMinutes
if ($LASTEXITCODE) { "PC still busy after $WaitMinutes minutes, not started"; exit 4 }
# after the wait, so that edits made while waiting count
python art/hq/assemble.py "art/hq/kits/$Kit.py" "art/hq/out/$Kit.py" | Out-Null
if ($LASTEXITCODE) { "assemble failed"; exit 2 }
$p = Start-Process 'C:\Program Files\Blender Foundation\Blender 5.2\blender.exe' -PassThru -WindowStyle Hidden `
    -ArgumentList '-b', '--factory-startup', '--python-exit-code', '1', '--python', "art/hq/out/$Kit.py", '--', "art/hq/out/$Out", '--clay' `
    -RedirectStandardOutput "$dir\clay.log" -RedirectStandardError "$dir\clay.err"
$null = $p.Handle
# Normal priority on purpose: at BelowNormal it got 4 s of processor time in 5 minutes and blocked the slot for everybody (25 December)
if (-not $p.WaitForExit(900000)) { $p.Kill(); "stopped after 15 minutes" }
"exit $($p.ExitCode)"
Get-Content "$dir\clay.log" | Select-String 'TRIS|Error|Traceback|File "' | Select-Object -Last 14 | ForEach-Object { $_.Line.Substring(0, [Math]::Min(160, $_.Line.Length)) }
Get-Content "$dir\clay.err" -Tail 5
Get-ChildItem $dir -Recurse -Include *.png, *.jpg | ForEach-Object { "$($_.Name) $($_.Length)" }
