Write-Host "=== Users Folder Breakdown ===" -ForegroundColor Cyan
$folder = "cache"
$path = "C:\Users\Lenovo\$folder"
if (Test-Path $path) {
    $s = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "cache: $([math]::Round($s,1)) MB"
}

$folder = "vscode"
$path = "C:\Users\Lenovo\$folder"
if (Test-Path $path) {
    $s = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "vscode: $([math]::Round($s,1)) MB"
}

$folder = "Documents"
$path = "C:\Users\Lenovo\$folder"
if (Test-Path $path) {
    $s = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "Documents: $([math]::Round($s,1)) MB"
}

Write-Host ""
Write-Host "=== CrossDevice ===" -ForegroundColor Cyan
$cd = 'C:\Users\Lenovo\CrossDevice'
if (Test-Path $cd) {
    $s = (Get-ChildItem $cd -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "CrossDevice: $([math]::Round($s,2)) GB"
} else {
    Write-Host "CrossDevice: NOT FOUND"
}

Write-Host ""
Write-Host "=== Need Analysis ===" -ForegroundColor Cyan
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
$current = [math]::Round($d.FreeSpace/1GB,1)
$target = 50
$need = $target - $current
Write-Host "Current free: $current GB"
Write-Host "Target: $target GB"
Write-Host "Need: $need GB more"
Write-Host ""
Write-Host "Potential sources:" -ForegroundColor Yellow
Write-Host "CrossDevice: 15.5 GB (cloud-protected, needs special approach)"
Write-Host "Documents user files: ~12.8 GB (review manually)"
Write-Host ".vscode: 3.8 GB (extensions/cache)"
Write-Host "Other caches: ~1.6 GB"
Write-Host "Already cleaned: ~3.4 GB (temp/cache/recycle)"
Write-Host "Total potential if CrossDevice deletable: ~39.5 GB"
Write-Host "Still short of 50 GB by: $([math]::Round($need - 39.5,1)) GB"