# System Cleaner - Master Script
# Designed to free disk space on C: drive without removing installed applications (including Camtasia)
# Run as Administrator for best results

param(
    [int]$TargetFreeGB = 50,
    [switch]$StatusOnly,
    [switch]$DeepClean
)

$ErrorActionPreference = "SilentlyContinue"

function Get-FreeSpace {
    $vol = Get-Volume -DriveLetter C -ErrorAction SilentlyContinue
    if ($vol) {
        [math]::Round($vol.SizeRemaining / 1GB, 2)
    } else {
        $d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
        [math]::Round($d.FreeSpace / 1GB, 1)
    }
}

function Clean-UserTemp {
    Write-Host "`n=== Clearing User Temp ===" -ForegroundColor Cyan
    $ut = $env:TEMP
    Get-ChildItem $ut -Recurse -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Done"
}

function Clean-WindowsTemp {
    Write-Host "=== Clearing Windows Temp ===" -ForegroundColor Cyan
    Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Done"
}

function Clean-BrowserCaches {
    Write-Host "=== Clearing Browser Caches ===" -ForegroundColor Cyan
    $cc = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
    if (Test-Path $cc) { Remove-Item "$cc\*" -Recurse -Force -ErrorAction SilentlyContinue }
    
    $ec = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
    if (Test-Path $ec) { Remove-Item "$ec\*" -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Host "Done"
}

function Clean-SystemCaches {
    Write-Host "=== Clearing System Caches ===" -ForegroundColor Cyan
    Remove-Item "C:\Windows\Prefetch\*" -Force -ErrorAction SilentlyContinue
    $tc = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
    if (Test-Path $tc) { 
        Remove-Item "$tc\t*.*" -Force -ErrorAction SilentlyContinue
        Remove-Item "$tc\thumbcache_*" -Force -ErrorAction SilentlyContinue
    }
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    
    # Additional system caches
    Remove-Item "$env:LOCALAPPDATA\D3DSCache\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:LOCALAPPDATA\CrashDumps\*" -Recurse -Force -ErrorAction SilentlyContinue
    
    # AI/LLM caches that are safe to clear
    if (Test-Path "$env:LOCALAPPDATA\Packages\Claude_pzs8sxrjxfjjc\LocalCache") {
        Remove-Item "$env:LOCALAPPDATA\Packages\Claude_pzs8sxrjxfjjc\LocalCache\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  Claude cache cleared"
    }
    
    Write-Host "Done"
}

function Clean-WindowsUpdate {
    Write-Host "=== Clearing Windows Update Cache ===" -ForegroundColor Cyan
    $wuPath = "C:\Windows\SoftwareDistribution\Download"
    if (Test-Path $wuPath) { Remove-Item "$wuPath\*" -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Host "Done"
}

function Clean-WinSxS {
    Write-Host "=== Cleaning WinSxS Component Store ===" -ForegroundColor Cyan
    Try {
        Dism /Online /Cleanup-Image /StartComponentCleanup /ResetBase | Out-Null
        Write-Host "WinSxS cleanup completed" -ForegroundColor Green
    } Catch {
        Write-Host "WinSxS cleanup skipped (may need admin): $_" -ForegroundColor Yellow
    }
}

function Clean-CBSLogs {
    Write-Host "=== Cleaning CBS/System Logs ===" -ForegroundColor Cyan
    $logPaths = @(
        "C:\Windows\Logs\CBS\CBS.log",
        "C:\Windows\Logs\CBSIDLog\CBSIDLog*",
        "C:\Windows\Panther\*.log",
        "C:\Windows\inf\setupapi.dev.log",
        "C:\Windows\Logs\DISM\*"
    )
    foreach ($p in $logPaths) {
        Remove-Item $p -Force -ErrorAction SilentlyContinue
    }
    Write-Host "Done"
}

function Clean-NpmYarnCache {
    Write-Host "=== Clearing npm/yarn/pip Caches ===" -ForegroundColor Cyan
    Remove-Item "$env:LOCALAPPDATA\npm-cache\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:LOCALAPPDATA\yarn\cache\*" -Recurse -Force -ErrorAction SilentlyContinue
    pip cache purge 2>$null
    Write-Host "Done"
}

function Show-Status {
    Write-Host "=== SYSTEM HEALTH CHECK ===" -ForegroundColor Cyan
    Write-Host ""
    
    $d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
    Write-Host "C: Drive:" -ForegroundColor Yellow
    Write-Host "  Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
    Write-Host "  Total: $([math]::Round($d.Size/1GB,1)) GB"
    Write-Host "  Used: $([math]::Round(($d.Size-$d.FreeSpace)/1GB,1)) GB ($([math]::Round(($d.Size-$d.FreeSpace)/$d.Size*100,1))%)"
    
    $crossPath = 'C:\Users\Lenovo\CrossDevice'
    Write-Host ""
    Write-Host "CrossDevice folder:" -ForegroundColor Yellow
    if (Test-Path $crossPath) {
        $size = (Get-ChildItem $crossPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
        Write-Host "  EXISTS: $([math]::Round($size,2)) GB (Cloud-protected)"
    } else { Write-Host "  DELETED" }
    
    Write-Host ""
    Write-Host "WinSxS component store:" -ForegroundColor Yellow
    $winsxs = Get-ChildItem "C:\Windows\WinSxS" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
    Write-Host "  Size: $([math]::Round($winsxs.Sum/1GB,2)) GB"
    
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
    if ((@($camtasiaPaths | Where-Object { Test-Path $_ }).Count) -eq 0) {
        Write-Host "  NOT FOUND" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Phone Link status:" -ForegroundColor Yellow
    $phoneSvc = Get-Service 'PhoneSvc' -ErrorAction SilentlyContinue
    if ($phoneSvc) { Write-Host "  Service: $($phoneSvc.Status)" }
    $yourPhone = Get-AppxPackage -Name '*YourPhone*' -ErrorAction SilentlyContinue
    if ($yourPhone) { Write-Host "  App: INSTALLED" } else { Write-Host "  App: UNINSTALLED" }
    
    # Deep clean status
    if ($DeepClean) {
        Write-Host ""
        Write-Host "=== DEEP CLEAN ANALYSIS ===" -ForegroundColor Cyan
        $bigFolders = @()
        
        # Check user profile folders
        Get-ChildItem "$env:USERPROFILE" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $size = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            if ($size -gt 100MB) {
                $bigFolders += [PSCustomObject]@{Folder=$_.Name; SizeGB=[math]::Round($size/1GB,2)}
            }
        } | Sort-Object SizeGB -Descending
        
        # Check Packages cache
        Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $size = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            if ($size -gt 100MB) {
                $bigFolders += [PSCustomObject]@{Folder="Packages\$($_.Name)"; SizeGB=[math]::Round($size/1GB,2)}
            }
        }
        
        if ($bigFolders) {
            $bigFolders | Sort-Object SizeGB -Descending | ForEach-Object {
                Write-Host "  $($_.Folder): $($_.SizeGB) GB"
            }
        }
    }
    
    Write-Host ""
    Write-Host "Current free space: $((Get-FreeSpace)) GB" -ForegroundColor Green
    Write-Host "Target free space: $TargetFreeGB GB"
    $needed = $TargetFreeGB - [double](Get-FreeSpace)
    if ($needed -gt 0) {
        Write-Host "Still need: $([math]::Round($needed,2)) GB" -ForegroundColor Yellow
    } else {
        Write-Host "Target reached!" -ForegroundColor Green
    }
}

# Main execution
if ($StatusOnly) {
    Show-Status
    exit
}

Write-Host "=== SYSTEM CLEANER ===" -ForegroundColor White
Write-Host "Target: $TargetFreeGB GB free space" -ForegroundColor Gray
Write-Host ""

Clean-UserTemp
Clean-WindowsTemp
Clean-BrowserCaches
Clean-SystemCaches
Clean-WindowsUpdate
Clean-WinSxS
Clean-CBSLogs
Clean-NpmYarnCache

Write-Host ""
Write-Host "=== CLEANUP COMPLETE ===" -ForegroundColor Green
Write-Host "Free space now: $((Get-FreeSpace)) GB" -ForegroundColor Green

if ([double](Get-FreeSpace) -lt $TargetFreeGB) {
    Write-Host "WARNING: Target of $TargetFreeGB GB not reached." -ForegroundColor Yellow
    Write-Host "Consider running with -DeepClean flag to see larger items."
}
