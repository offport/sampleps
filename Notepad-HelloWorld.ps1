# Opens Notepad and types "Hello, World!" into it.
Start-Process notepad
$shell = New-Object -ComObject WScript.Shell

# Wait (up to 5 seconds) for the Notepad window, then bring it to the front.
$focused = $false
foreach ($i in 1..25) {
    Start-Sleep -Milliseconds 200
    if ($shell.AppActivate("Notepad")) { $focused = $true; break }
}
if (-not $focused) {
    Write-Error "Could not bring Notepad to the front; nothing was typed."
    exit 1
}
Start-Sleep -Milliseconds 300
$shell.SendKeys("Hello, World!")
