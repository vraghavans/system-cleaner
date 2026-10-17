Write-Host "=== SYSTEM HEALTH CHECK ===" -ForegroundColor Cyan
Write-Host ""

# Check C: drive
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
Write-Host "C: Drive:" -ForegroundColor Yellow
Write-Host "  Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
Write-Host "  Total: $([math]::Round($d.Size/1GB,1)) GB"
Write-Host "  Used: $([math]::Round(($d.Size-$d.FreeSpace)/1GB,1)) GB ($([math]::Round(($d.Size-$d.FreeSpace)/$d.Size*100,1))%)"

# Check CrossDevice
$crossPath = 'C:\Users\Lenovo\CrossDevice'
Write-Host ""
Write-Host "CrossDevice folder:" -ForegroundColor Yellow
if (Test-Path $crossPath) {
    $size = (Get-ChildItem $crossPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "  EXISTS: $([math]::Round($size,2)) GB"
    Write-Host "  Status: Cloud-protected files (cannot delete without Phone Link app)"
} else {
    Write-Host "  DELETED"
}

# Check Camtasia

# Check WinSxS component store
Write-Host ""
Write-Host "WinSxS component store:" -ForegroundColor Yellow
$winsxs = Get-ChildItem "C:\Windows\WinSxS" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
$winsxsSizeGB = [math]::Round($winsxs.Sum/1GB,2)
Write-Host "  Size: $winsxsSizeGB GB"

Write-Host ""
Write-Host "Camtasia 2026:" -ForegroundColor Yellow
$camtasiaPaths = @(
    'C:\Program Files\Camtasia 2026',
    'C:\Program Files (x86)\Camtasia 2026',
    "$env:LOCALAPPDATA\Camtasia"
)
foreach ($p in $camtasiaPaths) {
    if (Test-Path $p) { Write-Host "  Found: $p" }
}
$camtasiaCount = 0
foreach ($p in $camtasiaPaths) {
    if (Test-Path $p) { $camtasiaCount++ }
}
if ($camtasiaCount -eq 0) { Write-Host "  NOT FOUND (may have been deleted)" -ForegroundColor Red }

# Check Phone Link status
Write-Host ""
Write-Host "Phone Link status:" -ForegroundColor Yellow
$phoneSvc = Get-Service 'PhoneSvc' -ErrorAction SilentlyContinue
if ($phoneSvc) {
    Write-Host "  Service: $($phoneSvc.Status) (StartType: $($phoneSvc.StartType))"
}
$yourPhone = Get-AppxPackage -Name '*YourPhone*' -ErrorAction SilentlyContinue
if ($yourPhone) {
    Write-Host "  App: INSTALLED ($($yourPhone.Version))"
} else {
    Write-Host "  App: UNINSTALLED"
}
