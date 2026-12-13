# Opens a black console with green text and types out the "Wake up, Neo..." scene from The Matrix.
# Harmless: it only writes text to its own window. Close the window to end it.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
try {
    $ui = $Host.UI.RawUI
    $ui.BackgroundColor = "Black"
    $ui.ForegroundColor = "Green"
    $ui.WindowTitle = "C:\WINDOWS\system32\cmd.exe"
}
catch { }
Clear-Host

function Write-Slow($text, $delay = 55) {
    foreach ($ch in $text.ToCharArray()) {
        Write-Host -NoNewline $ch
        Start-Sleep -Milliseconds $delay
    }
    Write-Host ""
}

$lines = @(
    "Wake up, Neo...",
    "The Matrix has you...",
    "Follow the white rabbit.",
    "",
    "Knock, knock, Neo."
)

Start-Sleep -Milliseconds 700
Write-Host ""
foreach ($line in $lines) {
    if ($line -eq "") { Start-Sleep -Seconds 2; continue }
    Write-Slow $line
    Start-Sleep -Seconds 2
}
Start-Sleep -Seconds 4
