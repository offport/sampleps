# Opens a new PowerShell terminal window that prints "Hello, World!" and stays open.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
$ErrorActionPreference = "Stop"

if ($env:OS -ne "Windows_NT") {
    Write-Host "This script is for Windows."
    exit 1
}

# The PowerShell that runs this script, by its full path: found even when it is not on the PATH or Windows is
# installed somewhere unusual. Windows PowerShell in the Windows folder is the fallback.
$exe = $null
try { $exe = (Get-Process -Id $PID).Path } catch { }
if (-not $exe -or -not (Test-Path -LiteralPath $exe) -or ($exe -notmatch '(powershell|pwsh)\.exe$')) {
    $exe = Join-Path $PSHOME "powershell.exe"
}
if (-not (Test-Path -LiteralPath $exe)) {
    $exe = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
}

try {
    Start-Process -FilePath $exe -ArgumentList "-NoExit -Command `"Write-Host 'Hello, World!'`""
}
catch {
    Write-Host "Could not open a terminal: $($_.Exception.Message)"
    exit 1
}
