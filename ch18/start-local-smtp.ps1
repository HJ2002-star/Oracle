$ErrorActionPreference = 'Stop'
$folder = Join-Path $PSScriptRoot 'received-mail'
New-Item -ItemType Directory -Force $folder | Out-Null
$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 2525)
$listener.Start()
Write-Host 'SMTP READY: 127.0.0.1:2525'
Write-Host "Mail folder: $folder"
Write-Host 'Keep this window open. Press Ctrl+C to stop.'
try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $reader = [IO.StreamReader]::new($stream, [Text.Encoding]::ASCII)
            $writer = [IO.StreamWriter]::new($stream, [Text.Encoding]::ASCII)
            $writer.NewLine = "`r`n"
            $writer.AutoFlush = $true
            $writer.WriteLine('220 localhost test SMTP')
            while ($null -ne ($line = $reader.ReadLine())) {
                if ($line -match '^(EHLO|HELO)\b') { $writer.WriteLine('250 localhost') }
                elseif ($line -match '^(MAIL FROM:|RCPT TO:|RSET|NOOP)') { $writer.WriteLine('250 OK') }
                elseif ($line -eq 'DATA') {
                    $writer.WriteLine('354 End with a dot on its own line')
                    $body = [Text.StringBuilder]::new()
                    while ($null -ne ($data = $reader.ReadLine())) {
                        if ($data -eq '.') { break }
                        if ($data.StartsWith('..')) { $data = $data.Substring(1) }
                        [void]$body.Append($data).Append("`r`n")
                    }
                    if ($null -eq $data) { break }
                    $path = Join-Path $folder ((Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.eml')
                    [IO.File]::WriteAllText($path, $body.ToString(), [Text.Encoding]::ASCII)
                    Write-Host "RECEIVED: $path"
                    Write-Host $body.ToString()
                    $writer.WriteLine('250 Message saved locally')
                }
                elseif ($line -eq 'QUIT') { $writer.WriteLine('221 Bye'); break }
                else { $writer.WriteLine('502 Unsupported command') }
            }
        } finally { $client.Close() }
    }
} finally { $listener.Stop() }