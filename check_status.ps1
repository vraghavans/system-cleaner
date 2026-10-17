$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
$free = [math]::Round($d.FreeSpace/1GB,1)
Write-Host "Current free space: $free GB" -ForegroundColor Cyan

# Check which hidden folders still exist
$hidden = @('cache', 'codex', 'grok', 'lmstudio', 'claude', 'vscode')
foreach ($f in $hidden) {
    $path = "C:\Users\Lenovo\$f"
    $exists = Test-Path $path
    if ($exists) { Write-Host "$f: EXISTS" -ForegroundColor Yellow }
    else { Write-Host "$f: DELETED" -ForegroundColor Green }
}

# Check CrossDevice
$cd = 'C:\Users\Lenovo\CrossDevice'
$cd_exists = Test-Path $cd
Write-Host "CrossDevice: $(if ($cd_exists) { 'EXISTS' } else { 'DELETED' })" -ForegroundColor Yellow

# List all hidden folders in Users
Write-Host ""
Write-Host "All hidden folders in Users:" -ForegroundColor Cyan
Get-ChildItem "C:\Users\Lenovo" -Directory | ForEach-Object {
    Write-Host "  $($_.Name)"
}