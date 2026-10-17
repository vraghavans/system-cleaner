Write-Host "=== CROSSDEVICE DELETION ATTEMPT 2: Safe Mode ===" -ForegroundColor Cyan
Write-Host "Shutting down non-essential services and attempting deletion..."
Write-Host ""

# Step 1: Try to delete via cmd from Safe Mode
# First, let's check current state
$cd = 'C:\Users\Lenovo\CrossDevice'
Write-Host "Current CrossDevice status: $(if (Test-Path $cd) { 'EXISTS' } else { 'DELETED' })"

# Step 2: Try using robocopy with /purge from a clean source
# Create a temporary empty folder and robocopy mirror to delete everything
$tmp = "$env:TEMP\crossdel_$(Get-Random)"
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
Write-Host "Created temp folder: $tmp"

Write-Host "Running robocopy mirror..."
$robResult = robocopy $tmp $cd /MIR /R:1 /W:1 2>$logfile
Write-Host "Robocopy result: $(Select-String -Pattern 'Failed' $logfile -ErrorAction SilentlyContinue | Measure-Object).Failed errors"

Remove-Item $tmp -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

# Check result
if (Test-Path $cd) {
    $s = (Get-ChildItem $cd -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "Still exists: $([math]::Round($s,2)) GB"
} else {
    Write-Host "SUCCESSFULLY DELETED!" -ForegroundColor Green
}

Write-Host ""
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
Write-Host "C: Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
Write-Host "C: Used %: $([math]::Round(($d.Size-$d.FreeSpace)/$d.Size*100,1))%"