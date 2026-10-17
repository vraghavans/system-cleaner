Write-Host '=== CrossDevice Contents ===' -ForegroundColor Cyan
Get-ChildItem 'C:\Users\Lenovo\CrossDevice' -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $s = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum / 1MB
    if ($s -gt 10) { Write-Host "$($_.Name): $([math]::Round($s,1)) MB" }
}
Write-Host ''
Write-Host '=== Top-level items ===' -ForegroundColor Cyan
Get-ChildItem 'C:\Users\Lenovo\CrossDevice' -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.PSIsContainer) {
        $s = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum / 1MB
        Write-Host "[$($_.Name)] $([math]::Round($s,1)) MB"
    } else {
        Write-Host "[FILE] $($_.Name) - $([math]::Round($_.Length/1MB,1)) MB"
    }
}
