# Downloads a PNG of a duck and saves it to the desktop as duck.png.
#   -Path  save it somewhere else: a file name, or a folder (duck.png is put in it).
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7. The desktop is asked from Windows, so a desktop
# that was moved (OneDrive, another drive, a network folder) is found; paths with spaces or [brackets] are fine.
# The picture is the duck emoji from Twemoji (CC-BY 4.0, https://github.com/twitter/twemoji).
param(
    [string]$Path = ""
)
$ErrorActionPreference = "Stop"
$url = "https://raw.githubusercontent.com/twitter/twemoji/master/assets/72x72/1f986.png"
$name = "duck.png"

$target = $Path
try {
    # Where to save.
    if ($Path) {
        # A relative path counts from PowerShell's current folder; wildcard characters are taken literally.
        $target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
        $endsInSlash = $Path.EndsWith("\") -or $Path.EndsWith("/")
        if ($endsInSlash -or [System.IO.Directory]::Exists($target)) {
            $target = Join-Path $target $name
        }
    }
    else {
        # The desktop as Windows knows it; then the usual places; last, the current folder.
        $folder = $null
        $candidates = @()
        try { $candidates += [Environment]::GetFolderPath("Desktop") } catch { }
        if ($env:USERPROFILE) { $candidates += (Join-Path $env:USERPROFILE "Desktop") }
        if ($env:OneDrive) { $candidates += (Join-Path $env:OneDrive "Desktop") }
        foreach ($c in $candidates) {
            if ($c -and [System.IO.Directory]::Exists($c)) { $folder = $c; break }
        }
        if (-not $folder) {
            $folder = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(".")
            Write-Host "No desktop folder was found; saving to $folder instead."
        }
        $target = Join-Path $folder $name
    }

    $dir = [System.IO.Path]::GetDirectoryName($target)
    if ($dir -and -not [System.IO.Directory]::Exists($dir)) {
        [void][System.IO.Directory]::CreateDirectory($dir)
    }

    # Older Windows versions do not offer TLS 1.2 unless asked; GitHub accepts nothing older.
    try {
        [System.Net.ServicePointManager]::SecurityProtocol =
            [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]3072
    }
    catch { }

    $client = New-Object System.Net.WebClient
    $client.Proxy = [System.Net.WebRequest]::DefaultWebProxy
    if ($client.Proxy) { $client.Proxy.Credentials = [System.Net.CredentialCache]::DefaultCredentials }
    try { $bytes = $client.DownloadData($url) } finally { $client.Dispose() }

    # A PNG starts with these eight bytes; anything else (an error page, a cut-off download) is not saved.
    $png = 137, 80, 78, 71, 13, 10, 26, 10
    $ok = $bytes -and $bytes.Length -gt 8
    if ($ok) { foreach ($i in 0..7) { if ($bytes[$i] -ne $png[$i]) { $ok = $false } } }
    if (-not $ok) { throw "what was downloaded is not a PNG picture" }

    [System.IO.File]::WriteAllBytes($target, $bytes)
    Write-Host "Saved the duck to $target"
}
catch {
    Write-Host "Could not save the duck to ${target}: $($_.Exception.Message)"
    exit 1
}
