# sampleps

Small PowerShell scripts that each do one basic thing on Windows.

| Script | What it does |
| --- | --- |
| `Open-YouTube.ps1` | Opens YouTube in the default browser. |
| `Notepad-HelloWorld.ps1` | Opens Notepad and types "Hello, World!" into it. |
| `Terminal-HelloWorld.ps1` | Opens a new PowerShell window that prints "Hello, World!". |
| `Download-Duck.ps1` | Downloads a PNG of a duck and saves it to the desktop as `duck.png`. |

## Running a script

```powershell
powershell -ExecutionPolicy Bypass -File .\Open-YouTube.ps1
```

`Download-Duck.ps1` takes an optional `-Path` to save the picture somewhere else.

The duck is the duck emoji from [Twemoji](https://github.com/twitter/twemoji), licensed CC-BY 4.0.
