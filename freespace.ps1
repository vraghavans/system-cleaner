$d = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DeviceID -eq 'C:' }
Write-Host "Free: $([math]::Round($d.FreeSpace/1GB,1)) GB"
Write-Host "Total: $([math]::Round($d.Size/1GB,1)) GB"