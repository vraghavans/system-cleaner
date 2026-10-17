Write-Host '=== User Folder Breakdown ===' -ForegroundColor Cyan
Get-ChildItem 'C:\Users' -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $s = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    if ($s -gt 100) { Write-Host "$($_.Name): $([math]::Round($s,1)) MB" }
}

Write-Host ''
Write-Host '=== Lenovo User Subfolders ===' -ForegroundColor Cyan
Get-ChildItem 'C:\Users\Lenovo' -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $s = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    if ($s -gt 50) { Write-Host "$($_.Name): $([math]::Round($s,1)) MB" }
}

Write-Host ''
Write-Host '=== WinSxS (Component Store) ===' -ForegroundColor Cyan
$ws = (Get-ChildItem 'C:\Windows\WinSxS' -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "WinSxS: $([math]::Round($ws,1)) GB"

Write-Host ''
Write-Host '=== Windows Logs ===' -ForegroundColor Cyan
$logs1 = 'C:\Windows\Logs'
if (Test-Path $logs1) {
    $ls = (Get-ChildItem $logs1 -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "Windows\Logs: $([math]::Round($ls,1)) MB"
}
$logs2 = 'C:\Windows\System32\LogFiles'
if (Test-Path $logs2) {
    $ls2 = (Get-ChildItem $logs2 -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "System32\LogFiles: $([math]::Round($ls2,1)) MB"
}

Write-Host ''
Write-Host '=== Large Folders in C:\Users\Lenovo ===' -ForegroundColor Cyan
Get-ChildItem 'C:\Users\Lenovo' -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $s = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    if ($s -gt 500) { Write-Host "$($_.Name): $([math]::Round($s,1)) MB" }
}
