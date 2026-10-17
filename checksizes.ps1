# Check current folder sizes in C:\Users\Lenovo

Write-Host "=== Checking Current Folder Sizes ===" -ForegroundColor Cyan

# Hidden folders (cache, codex, etc.)
$hidden_folders = @('cache', 'codex', 'grok', 'lmstudio', 'claude', 'vscode')
foreach ($f in $hidden_folders) {
    $path = "C:\Users\Lenovo\$f"
    if (Test-Path $path) {
        $s = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
        Write-Host "$f: $([math]::Round($s,1)) MB EXISTS" -ForegroundColor Yellow
    } else {
        Write-Host "$f: DELETED" -ForegroundColor Green
    }
}

# Documents
$docs_path = "C:\Users\Lenovo\Documents"
if (Test-Path $docs_path) {
    $s = (Get-ChildItem $docs_path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "Documents: $([math]::Round($s,1)) MB EXISTS" -ForegroundColor Yellow
} else {
    Write-Host "Documents: DELETED" -ForegroundColor Green
}

# CrossDevice
$cd = 'C:\Users\Lenovo\CrossDevice'
if (Test-Path $cd) {
    $s = (Get-ChildItem $cd -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "CrossDevice: $([math]::Round($s,2)) GB EXISTS" -ForegroundColor Yellow
} else {
    Write-Host "CrossDevice: DELETED" -ForegroundColor Green
}

# Total free space
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
$free = [math]::Round($d.FreeSpace/1GB,1)
Write-Host ""
Write-Host "Current C: Free space: $free GB" -ForegroundColor Cyan

# Calc potential
$need = 50 - $free
Write-Host "Need for 50 GB target: $need GB more" -ForegroundColor Cyan

# If CrossDevice deletable + user folder cleanups
Write-Host ""
Write-Host "If CrossDevice (15.5 GB) deletable:" -ForegroundColor Yellow
Write-Host "  + .vscode (if still exists) + other caches + Documents cleanup"
Write-Host "  Could exceed 50 GB depending on Documents cleanup"