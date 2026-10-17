Write-Host "=== Phone/Link related services ===" -ForegroundColor Cyan
Get-Service | ForEach-Object {
    if ($_.DisplayName -like '*Phone*' -or $_.Name -like '*YourPhone*' -or $_.DisplayName -like '*Mobile*' -or $_.Name -like '*CrossDevice*') {
        Write-Host "$($_.Name) | $($_.Status) | $($_.DisplayName)"
    }
}

Write-Host ""
Write-Host "=== Phone/Link related processes ===" -ForegroundColor Cyan
Get-Process | ForEach-Object {
    if ($_.ProcessName -like '*Phone*' -or $_.ProcessName -like '*YourPhone*' -or $_.ProcessName -like '*Link*') {
        Write-Host "$($_.Id) | $($_.ProcessName) | $($_.Path)"
    }
}

Write-Host ""
Write-Host "=== CrossDevice size ===" -ForegroundColor Cyan
$path = 'C:\Users\Lenovo\CrossDevice'
if (Test-Path $path) {
    $size = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "CrossDevice: $([math]::Round($size,2)) GB"
} else {
    Write-Host "CrossDevice: NOT FOUND"
}

Write-Host ""
$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
Write-Host "C: Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
Write-Host "C: Used: $([math]::Round(($d.Size-$d.FreeSpace)/1GB,1)) GB / $([math]::Round($d.Size/1GB,1)) GB"
Write-Host "C: Used %: $([math]::Round(($d.Size-$d.FreeSpace)/$d.Size*100,1))%"
