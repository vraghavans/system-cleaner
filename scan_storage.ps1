$base = "C:\Users\Lenovo\CrossDevice\Vijay's OnePlus (1)\storage"
Write-Host "=== Storage Subfolders ===" -ForegroundColor Cyan
Get-ChildItem $base -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $sub = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    if ($sub) { Write-Host "$($_.Name): $([math]::Round($sub/1GB,2)) GB" }
}
