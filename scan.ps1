# C: Drive Space Scanner

Write-Host "=== C: Drive Status ===" -ForegroundColor Cyan
$drives = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
if ($drives) {
    Write-Host "Total GB: $([math]::Round($drives.Size/1GB,1))"
    Write-Host "Free GB:  $([math]::Round($drives.FreeSpace/1GB,1))"
    $usedPct = [math]::Round(($drives.Size - $drives.FreeSpace) / $drives.Size * 100, 1)
    Write-Host "Used %:   $usedPct%"
}

Write-Host ""
Write-Host "=== Cleanable Temp Folders ===" -ForegroundColor Cyan

# User temp
$ut = $env:TEMP
$utSize = (Get-ChildItem $ut -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "User Temp ($ut): $([math]::Round($utSize,1)) MB  --  Safe to delete: browser/App temp files"

# Windows temp
$wt = '\Windows\Temp'
$wtSize = (Get-ChildItem $wt -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "Windows Temp ($wt): $([math]::Round($wtSize,1)) MB  --  Safe to delete: installer/system temp"

# Browser caches
$cc = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
$ccSize = if (Test-Path $cc) { (Get-ChildItem $cc -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Chrome Cache: $([math]::Round($ccSize,1)) MB  --  Safe to delete: cached web pages/images"

$ec = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
$ecSize = if (Test-Path $ec) { (Get-ChildItem $ec -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Edge Cache: $([math]::Round($ecSize,1)) MB  --  Safe to delete: cached web pages/images"

# Windows Update
$wu = '\Windows\SoftwareDistribution\Download'
$wuSize = if (Test-Path $wu) { (Get-ChildItem $wu -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Win Update Cache: $([math]::Round($wuSize,1)) MB  --  Safe to delete: downloaded update files"

# Prefetch
$pf = '\Windows\Prefetch'
$pfSize = (Get-ChildItem $pf -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "Prefetch: $([math]::Round($pfSize,1)) MB  --  Safe to delete: app launch cache (rebuilds automatically)"

# Thumbnail cache
$tc = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
$tcSize = if (Test-Path $tc) { (Get-ChildItem $tc -Filter 'thumbcache_*' -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB } else { 0 }
Write-Host "Thumbnail Cache: $([math]::Round($tcSize,1)) MB  --  Safe to delete: image/video preview cache"

# Recycle Bin
$rbSize = 0
try {
    $shell = New-Object -ComObject Shell.Application
    $rbNS = $shell.NameSpace(0xa)
    $items = $rbNS.Items()
    if ($items.Count -gt 0) { $rbSize = ($items | ForEach-Object { $_.Size } | Measure-Object -Sum).Sum / 1MB }
} catch { $rbSize = 0 }
Write-Host "Recycle Bin: $([math]::Round($rbSize,1)) MB  --  Safe to delete: permanently removes deleted files"

$cleanTotal = $utSize + $wtSize + $ccSize + $ecSize + $wuSize + $pfSize + $tcSize + $rbSize
Write-Host ""
Write-Host "TOTAL CLEANABLE: $([math]::Round($cleanTotal,1)) MB" -ForegroundColor Green

Write-Host ""
Write-Host "=== Large Folders on C:\ (>500MB) ===" -ForegroundColor Cyan
$folders = @(
    'Users', 'Program Files', 'Program Files (x86)', 'Windows',
    'ProgramData', 'inetpub', 'PerfFiles'
)
foreach ($f in $folders) {
    $p = "C:\$f"
    if (Test-Path $p) {
        $s = (Get-ChildItem $p -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
        if ($s -gt 500) { Write-Host "C:\$f : $([math]::Round($s,1)) MB" }
    }
}

Write-Host ""
Write-Host "=== Downloads Folder ===" -ForegroundColor Cyan
$dl = "$env:USERPROFILE\Downloads"
if (Test-Path $dl) {
    $dlSize = (Get-ChildItem $dl -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    $dlCount = (Get-ChildItem $dl -File -ErrorAction SilentlyContinue).Count
    Write-Host "Downloads: $([math]::Round($dlSize,1)) MB  ($dlCount files)  --  Review manually before deleting"
}
