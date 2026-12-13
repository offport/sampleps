# A little yellow duck waddles across the bottom of the screen, over and over, on a see-through window.
# Harmless: it draws itself, sits on top of everything, and changes nothing. It closes on its own, or
# click the duck to dismiss it. Nothing is downloaded.
# Needs Windows PowerShell with .NET (WPF) - Windows 7 and later. Also runs on PowerShell 7 on Windows.
#   -Seconds   how long the duck walks before it leaves. Default 30. 0 = until you click it.
#   -Count     how many ducks. Default 1.
param(
    [int]$Seconds = 30,
    [int]$Count = 1
)

# Hide this script's console window so only the duck shows.
try {
    Add-Type -Name Win -Namespace P -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern System.IntPtr GetConsoleWindow();
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);
'@
    [void][P.Win]::ShowWindow([P.Win]::GetConsoleWindow(), 0)
}
catch { }

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

$area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$size = 110.0

# A duck drawn from simple shapes as XAML, so no image is needed.
$duckXaml = @"
<Canvas xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' Width='110' Height='100'>
  <Ellipse Canvas.Left='8'  Canvas.Top='45' Width='78' Height='52' Fill='#FFD400'/>
  <Path Fill='#FFD400' Data='M78,52 C104,40 108,72 86,80 C80,70 78,62 78,52 Z'/>
  <Ellipse Canvas.Left='62' Canvas.Top='18' Width='40' Height='40' Fill='#FFD400'/>
  <Path Fill='#FF9800' Data='M96,34 L116,40 L96,48 Z'/>
  <Ellipse Canvas.Left='84' Canvas.Top='28' Width='8' Height='8' Fill='#222222'/>
  <Path Stroke='#E6A800' StrokeThickness='6' StrokeStartLineCap='Round' StrokeEndLineCap='Round' Data='M34,96 L30,100 M54,96 L58,100'/>
</Canvas>
"@

$windows = @()
$timers  = @()
$stop = if ($Seconds -gt 0) { (Get-Date).AddSeconds($Seconds) } else { $null }

for ($i = 0; $i -lt [Math]::Max(1, $Count); $i++) {
    $win = New-Object System.Windows.Window
    $win.WindowStyle = "None"
    $win.AllowsTransparency = $true
    $win.Background = [System.Windows.Media.Brushes]::Transparent
    $win.Topmost = $true
    $win.ShowInTaskbar = $false
    $win.Width = $size
    $win.Height = $size
    $win.ResizeMode = "NoResize"
    $win.Left = -$size
    $win.Top = $area.Bottom - $size - ($i * 10)

    $duck = [System.Windows.Markup.XamlReader]::Parse($duckXaml)
    $win.Content = $duck
    $win.Add_MouseDown({ $this.Close() })

    $state = @{ Win = $win; Area = $area; Size = $size; Dir = 1 }
    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(16)
    $timer.Tag = $state
    $timer.Add_Tick({
        $s = $this.Tag
        $w = $s.Win
        $x = $w.Left + (3.0 * $s.Dir)
        # A gentle waddle bob.
        $bob = [Math]::Sin($x / 18.0) * 6.0
        $w.Top = $s.Area.Bottom - $s.Size - $bob
        if ($x -gt $s.Area.Right) {
            $x = -$s.Size
        }
        $w.Left = $x
        # Lean the duck slightly as it bobs.
        $w.Content.RenderTransform = New-Object System.Windows.Media.RotateTransform (($bob / 6.0) * 4.0)
        $w.Content.RenderTransformOrigin = New-Object System.Windows.Point 0.5, 0.8
    })
    $win.Add_Loaded({ param($src, $e) $src.Tag.Start() })
    $win.Tag = $timer

    $windows += $win
    $timers  += $timer
}

# One dispatcher timer closes every duck when the time is up.
if ($stop) {
    $closer = New-Object System.Windows.Threading.DispatcherTimer
    $closer.Interval = [TimeSpan]::FromMilliseconds(250)
    $closer.Tag = @{ Stop = $stop; Wins = $windows }
    $closer.Add_Tick({
        if ((Get-Date) -ge $this.Tag.Stop) {
            foreach ($w in $this.Tag.Wins) { try { $w.Close() } catch { } }
            $this.Stop()
        }
    })
    $closer.Start()
}

foreach ($w in $windows) { [void]$w.Show() }
[System.Windows.Threading.Dispatcher]::Run()
