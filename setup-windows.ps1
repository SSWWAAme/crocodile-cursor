param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'crocodile-cursor-Windows.zip'
    $expected = 'd4ab48a44de9293d7c5cae21781505f2423d3597c5d883c7daffc8ff3b308508'
    $parts = @(
        ,@('crocodile-cursor-Windows.zip.001','0183bfeef789e9751ba0927694de83072f2178c868ad9878fd5dd3a4f054913d')
        ,@('crocodile-cursor-Windows.zip.002','c609657c9559511f6c7297ffd8af2b462ae884538bc53cfdcf593a34503a696e')
        ,@('crocodile-cursor-Windows.zip.003','2787954aefd645868701fd05da935101f6d33b96560c021027d7621447c3a736')
        ,@('crocodile-cursor-Windows.zip.004','1575a4dcb0457422acce0b6d9e71b95a14cbb921e9ecdb4585bb4d5f70fab39b')
        ,@('crocodile-cursor-Windows.zip.005','1feadb83d67b94b74ad6fe2c5d689e90dd32a5c9b25717033f0b0c0f423cf798')
        ,@('crocodile-cursor-Windows.zip.006','f2afc028a6ee59723fe7eea6bfe1f3e018917a97672d69771d50cc0ceaf0a57d')
        ,@('crocodile-cursor-Windows.zip.007','fa97240ae16cb707dae0b30356e8f327dab501385c5b61a9cf9415908e5534a8')
        ,@('crocodile-cursor-Windows.zip.008','90ce296a1c5bf12c2a1b69a0711b87ce02f1f1ae79f252436f058005ba43cc85')
        ,@('crocodile-cursor-Windows.zip.009','c3f9290dd0ad3d5f82304dc4c233576f175fcfdf08914fbebd46b33913f20eb1')
        ,@('crocodile-cursor-Windows.zip.010','ad9f303b992cc6618967402d8c98bfbfdff640b35c4aefee69314697f8be06db')
        ,@('crocodile-cursor-Windows.zip.011','5bedb23fa20819cb39d1ea06107330755a5670d6ce0c3cbda1c31b4f85034073')
        ,@('crocodile-cursor-Windows.zip.012','2b0b107d65623c557bff13498eeb341b0ad3affb8657f81da9a89901497553ee')
        ,@('crocodile-cursor-Windows.zip.013','42206e5f729bf5c6073dbc1cfb65896b160a40b6e6ee7de2a36600bd37f6bb69')
        ,@('crocodile-cursor-Windows.zip.014','7736ffd942b70a008ccd9d20313e2a9e70afb81ffcefb75bd3c7c1a4e39b37f7')
        ,@('crocodile-cursor-Windows.zip.015','dafcc2f7267f94adc2f0ff58dce6d4c6f70ef5b435f623ce688b22cf819bdb07')
        ,@('crocodile-cursor-Windows.zip.016','bde1d72aeedd12c8f26d3e2921930a1bc44bbd2712ba19c8033e90f0009c9368')
        ,@('crocodile-cursor-Windows.zip.017','04d6fbe4f7cf84135e78fcc20abb797356e8400889a1b1d1cabb23440dcc0226')
        ,@('crocodile-cursor-Windows.zip.018','b992feb910023ec7f4e68413b0c874f83d0846eb98fdff366628841059128d2c')
        ,@('crocodile-cursor-Windows.zip.019','66ba08c3a1d8b9f2b8415371601cdc8ab02b43a09fa7769c27038963012cf2dc')
        ,@('crocodile-cursor-Windows.zip.020','fc28e57c98ab036f25e82e7c1364a9ea3a42b3efb93a393b3d49c2a9e89dbff3')
        ,@('crocodile-cursor-Windows.zip.021','b55f4a44dca2fe1e4a8fe708c2dfc96f5e8dd202149ad05c8eab4dddfbcc4a38')
        ,@('crocodile-cursor-Windows.zip.022','ffbb8b4579b87eae3bd274622739f44468a120abde49f6a560d755cba4f855a1')
        ,@('crocodile-cursor-Windows.zip.023','53dc2add18a785d88557b91784d534e64ef8ee70a5be987a667aa17c78b32795')
        ,@('crocodile-cursor-Windows.zip.024','94d5b5c9a7536f5452e84252f1e0ebcdc6803bec83176b621c914daeec0f3f71')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\crocodile-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/crocodile-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
