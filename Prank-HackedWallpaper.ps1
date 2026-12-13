# Sets the desktop wallpaper to a black "YOU HAVE BEEN HACKED" picture it draws itself, then puts the
# old wallpaper back after a while. Harmless and reversible: it saves the current wallpaper first and
# restores it automatically, and never downloads anything.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
#   -Seconds   how long the prank wallpaper stays before the old one is restored. Default 45. 0 = leave it.
#   -Message   the big line of text. Default "YOU HAVE BEEN HACKED".
param(
    [int]$Seconds = 45,
    [string]$Message = "YOU HAVE BEEN HACKED"
)
$ErrorActionPreference = "Stop"

# Hide this script's console window so only the wallpaper changes.
try {
    Add-Type -Name Win -Namespace P -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern System.IntPtr GetConsoleWindow();
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);
'@
    [void][P.Win]::ShowWindow([P.Win]::GetConsoleWindow(), 0)
}
catch { }

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

$spi = Add-Type -PassThru -Name Wp -Namespace Pr -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll", CharSet=System.Runtime.InteropServices.CharSet.Auto)]
public static extern int SystemParametersInfo(int a, int u, string p, int w);
'@
$SET = 20; $GET = 19; $UPDATE = 3

# Remember the current wallpaper so it can be put back. The registry value is the reliable source;
# SystemParametersInfo(GET) returns empty on some machines (transcoded or slideshow wallpapers).
$oldPath = ""
$oldStyle = $null
$oldTile = $null
try {
    $rk = Get-ItemProperty "HKCU:\Control Panel\Desktop" -ErrorAction Stop
    $oldPath = [string]$rk.Wallpaper
    $oldStyle = $rk.WallpaperStyle
    $oldTile = $rk.TileWallpaper
}
catch { }
if (-not $oldPath) {
    $sb = New-Object System.Text.StringBuilder 600
    [void]$spi::SystemParametersInfo($GET, $sb.Capacity, $sb, 0)
    $oldPath = $sb.ToString()
}

# Draw the picture at the size of the whole virtual screen.
$screen = [System.Windows.Forms.SystemInformation]::VirtualScreen
$w = [Math]::Max(800, $screen.Width)
$h = [Math]::Max(600, $screen.Height)

$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Black)
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

$green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 255, 70))
$dim   = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(0, 120, 30))
$fmt = New-Object System.Drawing.StringFormat
$fmt.Alignment = [System.Drawing.StringAlignment]::Center
$fmt.LineAlignment = [System.Drawing.StringAlignment]::Center

$big = New-Object System.Drawing.Font "Consolas", ([int]($w / 26)), ([System.Drawing.FontStyle]::Bold)
$sub = New-Object System.Drawing.Font "Consolas", ([int]($w / 90))
$rectBig = New-Object System.Drawing.RectangleF 0, ($h * 0.30), $w, ($h * 0.25)
$rectSub = New-Object System.Drawing.RectangleF 0, ($h * 0.58), $w, ($h * 0.10)
$g.DrawString($Message, $big, $green, $rectBig, $fmt)
$g.DrawString("// system compromised // all your base are belong to us //", $sub, $dim, $rectSub, $fmt)
$g.Dispose()

$pngPath = Join-Path $env:TEMP "hacked_wallpaper.bmp"
$bmp.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Bmp)
$bmp.Dispose()

[void]$spi::SystemParametersInfo($SET, 0, $pngPath, $UPDATE)

if ($Seconds -gt 0) {
    Start-Sleep -Seconds $Seconds
    if ($oldPath) {
        try {
            if ($null -ne $oldStyle) { Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name WallpaperStyle -Value $oldStyle }
            if ($null -ne $oldTile) { Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name TileWallpaper -Value $oldTile }
        }
        catch { }
        [void]$spi::SystemParametersInfo($SET, 0, $oldPath, $UPDATE)
    }
}
