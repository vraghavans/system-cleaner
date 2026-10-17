$basePath = 'C:\Users\Lenovo\CrossDevice'
Write-Host '=== CrossDevice Structure ===' -ForegroundColor Cyan
$rootSize = (Get-ChildItem $basePath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "Total: $([math]::Round($rootSize,1)) GB"
Write-Host ''

$items = Get-ChildItem $basePath -ErrorAction SilentlyContinue
foreach ($item in $items) {
    if ($item.PSIsContainer) {
        $s = (Get-ChildItem $item.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $mb = [math]::Round($s/1MB,1)
        if ($s -and $mb -gt 0) {
            Write-Host "$($item.Name): $mb MB"
            # List sub-items
            Get-ChildItem $item.FullName -ErrorAction SilentlyContinue | Select-Object -First 10 | ForEach-Object {
                if ($_.PSIsContainer) {
                    $sub = (Get-ChildItem $_.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum / 1MB
                    Write-Host "  [$($_.Name)] $([math]::Round($sub,1)) MB"
                } else {
                    Write-Host "  [$($_.Name)] $([math]::Round($_.Length/1MB,1)) MB"
                }
            }
        }
    } else {
        Write-Host "$($item.Name): $([math]::Round($item.Length/1MB,1)) MB"
    }
}
