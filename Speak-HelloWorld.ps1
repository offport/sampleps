# Says "Hello, World!" aloud with the voice that is built into Windows.
# Works on Windows PowerShell 2.0 and later, and on PowerShell 7.
$ErrorActionPreference = "Stop"
$text = "Hello, World!"

if ($env:OS -ne "Windows_NT") {
    Write-Host "This script is for Windows."
    exit 1
}

try {
    # The speech engine every Windows version since XP carries.
    $voice = New-Object -ComObject SAPI.SpVoice
    [void]$voice.Speak($text)
}
catch {
    # Fallback: the .NET speech library (not present under PowerShell 7).
    try {
        Add-Type -AssemblyName System.Speech
        $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
        try { $synth.Speak($text) } finally { $synth.Dispose() }
    }
    catch {
        Write-Host "Could not speak: $($_.Exception.Message) Is a voice installed and a sound device connected?"
        exit 1
    }
}
