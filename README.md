# sampleps

Small PowerShell scripts that each do one basic thing on Windows.

| Script | What it does |
| --- | --- |
| [`Open-YouTube.ps1`](Open-YouTube.ps1) | Opens YouTube in the default browser. |
| [`Notepad-HelloWorld.ps1`](Notepad-HelloWorld.ps1) | Opens Notepad and types "Hello, World!" into it. |
| [`Terminal-HelloWorld.ps1`](Terminal-HelloWorld.ps1) | Opens a new PowerShell window that prints "Hello, World!". |
| [`Speak-HelloWorld.ps1`](Speak-HelloWorld.ps1) | Says "Hello, World!" aloud with the built-in Windows voice. |
| [`Download-Duck.ps1`](Download-Duck.ps1) | Downloads a PNG of a duck and saves it to the desktop as `duck.png`. |

## Pranks

Harmless, reversible pranks. Each changes nothing lasting, cleans up after itself, and downloads nothing.

| Script | What it does |
| --- | --- |
| [`Matrix-WakeNeo.ps1`](Matrix-WakeNeo.ps1) | Green-on-black console that types out the "Wake up, Neo..." scene. Close the window to end it. |
| [`Matrix-Rain.ps1`](Matrix-Rain.ps1) | Green "Matrix" digital rain in the console until you press a key. Optional `-Seconds` to stop on its own. |
| [`Prank-HackedWallpaper.ps1`](Prank-HackedWallpaper.ps1) | Sets a black "YOU HAVE BEEN HACKED" wallpaper it draws itself, then puts the old one back (`-Seconds`, default 45). |
| [`Prank-DesktopDuck.ps1`](Prank-DesktopDuck.ps1) | A little duck waddles across the screen on a see-through window (`-Seconds`, default 30; `-Count`). Click it to dismiss. |
| [`Prank-MinimizeAll.ps1`](Prank-MinimizeAll.ps1) | Minimises every window again and again for a short while (`-Seconds`, default 20). Nothing is closed. |

Only run these on a computer you own or have permission to use.

## Running a script

From a copy of this repository:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Open-YouTube.ps1"
```

Or download one straight from GitHub and run it, without cloning anything. Paste this into PowerShell and
change the name on the first line to the script you want:

```powershell
$name = "Open-YouTube.ps1"
$file = Join-Path $env:TEMP $name
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
(New-Object Net.WebClient).DownloadFile("https://raw.githubusercontent.com/offport/sampleps/main/$name", $file)
powershell -ExecutionPolicy Bypass -File $file
```

It saves the script to your temp folder and runs it from there. Read a script before you run it: the links
in the table above open each one on GitHub.

`Download-Duck.ps1` takes an optional `-Path`: a file name, or a folder to put `duck.png` in. Without it the
picture goes to your desktop, wherever Windows keeps it (OneDrive and moved desktops included).

## Compatibility

The scripts use only what Windows PowerShell 2.0 already had, so they run on Windows 7 through Windows 11, on
Windows Server, and under PowerShell 7. `Notepad-HelloWorld.ps1` handles both the classic Notepad and the
Windows 11 one, in any display language.

The duck is the duck emoji from [Twemoji](https://github.com/twitter/twemoji), licensed CC-BY 4.0.
