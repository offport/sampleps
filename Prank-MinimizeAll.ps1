# Minimises every open window again and again for a short while, so windows will not seem to stay open.
# Harmless: it only minimises windows (nothing is closed or lost) and stops on its own.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
#   -Seconds    how long to keep minimising. Default 20.
#   -Interval   seconds between each sweep. Default 1.5.
param(
    [int]$Seconds = 20,
    [double]$Interval = 1.5
)

# Hide this script's console window so the prank is not obvious.
try {
    Add-Type -Name Win -Namespace P -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern System.IntPtr GetConsoleWindow();
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);
'@
    [void][P.Win]::ShowWindow([P.Win]::GetConsoleWindow(), 0)
}
catch { }

$shell = New-Object -ComObject Shell.Application
$stop = (Get-Date).AddSeconds([Math]::Max(1, $Seconds))
while ((Get-Date) -lt $stop) {
    try { $shell.MinimizeAll() } catch { }
    Start-Sleep -Milliseconds ([int]($Interval * 1000))
}
