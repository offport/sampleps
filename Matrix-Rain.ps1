# Fills its own console window with green "Matrix" digital rain until a key is pressed.
# Harmless: it only draws characters in its own window and changes nothing on the computer.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
#   -Seconds   stop on its own after this many seconds (0 = run until a key is pressed). Default 0.
param(
    [int]$Seconds = 0
)

try {
    $ui = $Host.UI.RawUI
    $ui.BackgroundColor = "Black"
    $ui.ForegroundColor = "Green"
    $ui.WindowTitle = "Matrix"
}
catch { }
Clear-Host

$rand  = New-Object System.Random
$chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ0123456789@#$%&*+=-<>".ToCharArray()
$stop  = if ($Seconds -gt 0) { (Get-Date).AddSeconds($Seconds) } else { $null }

try {
    [Console]::CursorVisible = $false
    $w = [Console]::WindowWidth
    $h = [Console]::WindowHeight
    # One falling "drop" per column; 0 means the column is idle.
    $drop = New-Object 'int[]' $w

    while ($true) {
        if ([Console]::KeyAvailable) { [void][Console]::ReadKey($true); break }
        if ($stop -and (Get-Date) -ge $stop) { break }

        for ($x = 0; $x -lt $w; $x++) {
            if ($drop[$x] -eq 0) {
                if ($rand.Next(0, 100) -lt 3) { $drop[$x] = 1 }
                continue
            }
            $y = $drop[$x]

            # Bright white head.
            if ($y -lt $h) {
                try {
                    [Console]::SetCursorPosition($x, $y)
                    [Console]::ForegroundColor = "White"
                    [Console]::Write($chars[$rand.Next(0, $chars.Length)])
                }
                catch { }
            }
            # Dim green body a few rows up.
            $ty = $y - 1
            if ($ty -ge 0 -and $ty -lt $h) {
                try {
                    [Console]::SetCursorPosition($x, $ty)
                    [Console]::ForegroundColor = "Green"
                    [Console]::Write($chars[$rand.Next(0, $chars.Length)])
                }
                catch { }
            }
            # Erase the tail so the drop looks like it is falling.
            $ey = $y - 8
            if ($ey -ge 0 -and $ey -lt $h) {
                try { [Console]::SetCursorPosition($x, $ey); [Console]::Write(" ") } catch { }
            }

            $drop[$x]++
            if ($drop[$x] -gt ($h + 8)) { $drop[$x] = 0 }
        }
        Start-Sleep -Milliseconds 45
    }
}
finally {
    try {
        [Console]::ForegroundColor = "Green"
        [Console]::CursorVisible = $true
        Clear-Host
        [Console]::SetCursorPosition(0, 0)
    }
    catch { }
}
