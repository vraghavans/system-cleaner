$cross = 'C:\Users\Lenovo\CrossDevice'
$phone = "$cross\Vijay's OnePlus (1)"

Write-Host "=== Deleting cloud reparse point ===" -ForegroundColor Red
Write-Host "Path: $phone"

# Check if it exists
if (Test-Path $phone) {
    $item = Get-Item $phone -Force
    Write-Host "Type: $($item.GetType().Name)"
    Write-Host "Attributes: $($item.Attributes)"
    
    # Try different delete methods
    Write-Host ""
    Write-Host "Method 1: Remove-Item" -ForegroundColor Yellow
    Remove-Item $phone -Recurse -Force -ErrorAction SilentlyContinue
    
    Start-Sleep -Seconds 2
    if (Test-Path $phone) {
        Write-Host "Method 1 failed, trying Method 2..." -ForegroundColor Yellow
        
        # Method 2: Use fsutil to delete reparse point
        Write-Host "Method 2: fsutil reparsepoint delete" -ForegroundColor Yellow
        fsutil reparsepoint delete $phone 2>&1
        
        Start-Sleep -Seconds 2
        if (Test-Path $phone) {
            Write-Host "Method 2 failed, trying Method 3..." -ForegroundColor Yellow
            
            # Method 3: Delete via cmd with different quoting
            Write-Host "Method 3: cmd rmdir" -ForegroundColor Yellow
            cmd /c "rmdir /s /q `"$phone`"" 2>&1
            
            Start-Sleep -Seconds 2
            if (Test-Path $phone) {
                Write-Host "Method 3 failed, trying Method 4..." -ForegroundColor Yellow
                
                # Method 4: Robocopy mirror from empty
                $tmp = "$env:TEMP\rmdir_$(Get-Random)"
                New-Item -ItemType Directory -Path $tmp -Force | Out-Null
                robocopy $tmp $phone /MIR /R:1 /W:1 2>&1 | Select-Object -Last 5
                Remove-Item $tmp -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
            }
        }
    }
} else {
    Write-Host "Phone folder already gone!" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== Final check ===" -ForegroundColor Cyan
if (Test-Path $phone) {
    $size = (Get-ChildItem $phone -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "Vijay's OnePlus (1): $([math]::Round($size,2)) GB REMAINS"
} else {
    Write-Host "Vijay's OnePlus (1): DELETED" -ForegroundColor Green
}

if (Test-Path $cross) {
    $crossSize = (Get-ChildItem $cross -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "CrossDevice total: $([math]::Round($crossSize,2)) GB"
} else {
    Write-Host "CrossDevice: DELETED" -ForegroundColor Green
}

$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
Write-Host ""
Write-Host "C: Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
Write-Host "C: Used: $([math]::Round(($d.Size-$d.FreeSpace)/1GB,1)) GB / $([math]::Round($d.Size/1GB,1)) GB"
Write-Host "C: Used %: $([math]::Round(($d.Size-$d.FreeSpace)/$d.Size*100,1))%"
