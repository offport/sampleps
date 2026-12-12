# Opens YouTube in the default browser.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
$ErrorActionPreference = "Stop"
$url = "https://www.youtube.com"

if ($env:OS -ne "Windows_NT") {
    Write-Host "This script is for Windows."
    exit 1
}

try {
    # The normal way: Windows hands the address to whatever browser is the default.
    Start-Process $url
}
catch {
    # Fallback for systems where the shell refuses the address (no association registered for https).
    try {
        $rundll = Join-Path $env:SystemRoot "System32\rundll32.exe"
        Start-Process -FilePath $rundll -ArgumentList "url.dll,FileProtocolHandler", $url
    }
    catch {
        Write-Host "Could not open $url. Is a web browser installed? ($($_.Exception.Message))"
        exit 1
    }
}
