# Safe temp/cache cleanup
Write-Host '=== Clearing User Temp ===' -ForegroundColor Cyan
$ut = $env:TEMP
Get-ChildItem $ut -Recurse -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing Windows Temp ===' -ForegroundColor Cyan
Remove-Item '\Windows\Temp\*' -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing Chrome Cache ===' -ForegroundColor Cyan
$cc = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
if (Test-Path $cc) { Remove-Item "$cc\*" -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host "Done"

Write-Host '=== Clearing Edge Cache ===' -ForegroundColor Cyan
$ec = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
if (Test-Path $ec) { Remove-Item "$ec\*" -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host "Done"

Write-Host '=== Clearing Prefetch ===' -ForegroundColor Cyan
Remove-Item '\Windows\Prefetch\*' -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing Thumbnail Cache ===' -ForegroundColor Cyan
$tc = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
if (Test-Path $tc) { Remove-Item "$tc\t*.*" -Force -ErrorAction SilentlyContinue; Remove-Item "$tc\thumbcache_*" -Force -ErrorAction SilentlyContinue }
Write-Host "Done"

Write-Host '=== Emptying Recycle Bin ===' -ForegroundColor Cyan
Clear-RecycleBin -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing Jetty Temp (if any) ===' -ForegroundColor Cyan
$jetty = "$env:TEMP\jetty*"
Remove-Item $jetty -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing npm/yarn/pip cache ===' -ForegroundColor Cyan
Remove-Item "$env:LOCALAPPDATA\npm-cache\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\yarn\cache\*" -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Done"

Write-Host '=== Clearing pip cache ===' -ForegroundColor Cyan
pip cache purge 2>$null
Write-Host "Done"

# Clean WinSxS component store (requires admin)
Write-Host '=== Cleaning WinSxS Component Store ===' -ForegroundColor Cyan
# Use DISM to remove old components; may take time
Try {
    Dism /Online /Cleanup-Image /StartComponentCleanup /ResetBase | Out-Null
    Write-Host "WinSxS cleanup completed" -ForegroundColor Green
} Catch {
    Write-Host "WinSxS cleanup failed: $_" -ForegroundColor Red
}

# Clear Windows Update download cache
Write-Host '=== Clearing Windows Update Download Cache ===' -ForegroundColor Cyan
$wuPath = "C:\Windows\SoftwareDistribution\Download"
if (Test-Path $wuPath) { Remove-Item "$wuPath\*" -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host "Done"

Write-Host '=== Complete ===' -ForegroundColor Green
