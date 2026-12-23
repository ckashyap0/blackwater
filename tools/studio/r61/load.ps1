# CPU load, free memory and any Blender bake, once a second until the time is up. Usage: load.ps1 <seconds> <out.csv>
param([int]$Seconds = 60, [string]$Out = "load.csv")
"time,cpu,freeGB,blenderCPUs" | Out-File $Out -Encoding utf8
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
  $c = (Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average
  $f = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2)
  $b = (Get-Process blender -ErrorAction SilentlyContinue | Measure-Object CPU -Sum).Sum
  "$(Get-Date -Format HH:mm:ss),$c,$f,$b" | Add-Content $Out
  Start-Sleep -Milliseconds 700
}
