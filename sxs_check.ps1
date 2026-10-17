Write-Host "=== SxS (Component Store) ===" -ForegroundColor Cyan
$ws = (Get-ChildItem 'C:\Windows\WinSxS' -Recurse | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "WinSxS: $([math]::Round($ws,1)) GB"

Write-Host ""
Write-Host "=== Windows Logs ===" -ForegroundColor Cyan
$logs1 = 'C:\Windows\Logs'
if (Test-Path $logs1) {
    $ls = (Get-ChildItem $logs1 -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "Windows\Logs: $([math]::Round($ls,1)) MB"
}
$logs2 = 'C:\Windows\System32\LogFiles'
if (Test-Path $logs2) {
    $ss = (Get-ChildItem $logs2 -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "System32\LogFiles: $([math]::Round($ss,1)) MB"
}

Write-Host ""
Write-Host "=== Current Free Space ===" -ForegroundColor Cyan
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
$free = [math]::Round($d.FreeSpace/1GB,1)
Write-Host "C: Free: $free GB"
$target = 50
$need = $target - $free
Write-Host "Need for 50 GB: $need GB more"