# Opens Notepad and types "Hello, World!" into it.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7; with the classic Notepad and the Windows 11 one,
# in any display language. If the typing is not possible (Notepad never comes to the front), the text is put in
# a temporary file and that file is opened in Notepad instead, so the greeting always shows.
$ErrorActionPreference = "Stop"
$text = "Hello, World!"

if ($env:OS -ne "Windows_NT") {
    Write-Host "This script is for Windows."
    exit 1
}

# Find Notepad: on the PATH (this also finds the Windows 11 app), else in the Windows folder.
$notepad = $null
$cmd = Get-Command "notepad.exe" -ErrorAction SilentlyContinue
if ($cmd) {
    $notepad = @($cmd)[0].Definition
}
else {
    foreach ($dir in @((Join-Path $env:SystemRoot "System32"), $env:SystemRoot)) {
        $candidate = Join-Path $dir "notepad.exe"
        if (Test-Path -LiteralPath $candidate) { $notepad = $candidate; break }
    }
}
if (-not $notepad) {
    Write-Host "Notepad is not installed on this PC."
    exit 1
}

function Get-NotepadWindows {
    # Notepad processes that have a window on the screen.
    @(Get-Process -Name "notepad" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 })
}

$before = @(Get-NotepadWindows | ForEach-Object { $_.Id })
Start-Process -FilePath $notepad

# Wait (up to 10 seconds) for the new window. The Windows 11 Notepad may reuse a process that was already
# running, so when no new process shows up, a Notepad that was already there is used.
$target = $null
foreach ($i in 1..50) {
    Start-Sleep -Milliseconds 200
    $new = @(Get-NotepadWindows | Where-Object { $before -notcontains $_.Id })
    if ($new.Count -gt 0) { $target = $new[0]; break }
}
if (-not $target) {
    $any = @(Get-NotepadWindows)
    if ($any.Count -gt 0) { $target = $any[0] }
}

# Bring it to the front by process id (the window title differs per language) and type.
$typed = $false
if ($target) {
    try {
        $shell = New-Object -ComObject WScript.Shell
        foreach ($i in 1..15) {
            if ($shell.AppActivate($target.Id)) {
                Start-Sleep -Milliseconds 400
                # Ctrl+N first: a fresh, empty document (a new tab on Windows 11), so text that Notepad restored
                # from an earlier session is never typed into.
                $shell.SendKeys("^n")
                Start-Sleep -Milliseconds 400
                if ($shell.AppActivate($target.Id)) {
                    $shell.SendKeys($text)
                    $typed = $true
                }
                break
            }
            Start-Sleep -Milliseconds 200
        }
    }
    catch {
        $typed = $false
    }
}

if (-not $typed) {
    # Fallback: no typing possible (no window, or it could not be brought to the front). Show the text from a file.
    try {
        $file = Join-Path ([System.IO.Path]::GetTempPath()) "HelloWorld.txt"
        [System.IO.File]::WriteAllText($file, $text)
        Start-Process -FilePath $notepad -ArgumentList ('"' + $file + '"')
    }
    catch {
        Write-Host "Could not show the text in Notepad: $($_.Exception.Message)"
        exit 1
    }
}
