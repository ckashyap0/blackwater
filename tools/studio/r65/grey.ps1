# Grey pictures of a kit. Waits for the Blender slot (one job at a time on this PC), then runs at low priority.
# powershell -File tools/studio/r65/grey.ps1 hall_lift_a inside 50
param([string]$Kit, [string]$Out, [int]$WaitMinutes = 50)
Set-Location (Resolve-Path "$PSScriptRoot\..\..\..")
$dir = "art\hq\out\$Out"
New-Item -ItemType Directory -Force $dir | Out-Null
python art/hq/assemble.py "art/hq/kits/$Kit.py" "art/hq/out/$Kit.py" | Out-Null
if ($LASTEXITCODE) { "assemble failed"; exit 2 }
$end = (Get-Date).AddMinutes($WaitMinutes)
while (Get-Process blender -ErrorAction SilentlyContinue) {
    if ((Get-Date) -gt $end) { "Blender still busy after $WaitMinutes minutes, not started"; exit 4 }
    Start-Sleep 5
}
$p = Start-Process 'C:\Program Files\Blender Foundation\Blender 5.2\blender.exe' -PassThru -WindowStyle Hidden `
    -ArgumentList '-b', '--factory-startup', '--python-exit-code', '1', '--python', "art/hq/out/$Kit.py", '--', "art/hq/out/$Out", '--clay' `
    -RedirectStandardOutput "$dir\clay.log" -RedirectStandardError "$dir\clay.err"
$null = $p.Handle
try { $p.PriorityClass = 'BelowNormal' } catch { }
if (-not $p.WaitForExit(900000)) { $p.Kill(); "stopped after 15 minutes" }
"exit $($p.ExitCode)"
Get-Content "$dir\clay.log" | Select-String 'TRIS|Error|Traceback|File "' | Select-Object -Last 14 | ForEach-Object { $_.Line.Substring(0, [Math]::Min(160, $_.Line.Length)) }
Get-Content "$dir\clay.err" -Tail 5
Get-ChildItem $dir -Recurse -Include *.png, *.jpg | ForEach-Object { "$($_.Name) $($_.Length)" }
