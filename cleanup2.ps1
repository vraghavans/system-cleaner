# Delete CrossDevice and re-scan
Write-Host '=== Deleting CrossDevice folder ===' -ForegroundColor Red
Remove-Item 'C:\Users\Lenovo\CrossDevice' -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Done — CrossDevice removed"

Write-Host ''
Write-Host '=== Re-scanning C: Drive ===' -ForegroundColor Cyan
$drives = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
if ($drives) {
    Write-Host "Total GB: $([math]::Round($drives.Size/1GB,1))"
    Write-Host "Free GB:  $([math]::Round($drives.FreeSpace/1GB,1))"
    $usedPct = [math]::Round(($drives.Size - $drives.FreeSpace) / $drives.Size * 100, 1)
    Write-Host "Used %:   $usedPct%"
}

Write-Host ''
Write-Host '=== Remaining Cleanable Items ===' -ForegroundColor Cyan
$ut = $env:TEMP
$utSize = (Get-ChildItem $ut -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "User Temp: $([math]::Round($utSize,1)) MB"

$cc = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
$ccSize = if (Test-Path $cc) { (Get-ChildItem $cc -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Chrome Cache: $([math]::Round($ccSize,1)) MB"

$ec = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
$ecSize = if (Test-Path $ec) { (Get-ChildItem $ec -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Edge Cache: $([math]::Round($ecSize,1)) MB"

$rbSize = 0
try {
    $shell = New-Object -ComObject Shell.Application
    $rbNS = $shell.NameSpace(0xa)
    $items = $rbNS.Items()
    if ($items.Count -gt 0) { $rbSize = ($items | ForEach-Object { $_.Size } | Measure-Object -Sum).Sum / 1MB }
} catch { $rbSize = 0 }
Write-Host "Recycle Bin: $([math]::Round($rbSize,1)) MB"

$cleanTotal = $utSize + $ccSize + $ecSize + $rbSize
Write-Host ""
Write-Host "REMAINING CLEANABLE: $([math]::Round($cleanTotal,1)) MB"
