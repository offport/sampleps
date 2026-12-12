# Downloads a PNG of a duck and saves it to the desktop (or to -Path).
# The picture is the duck emoji from Twemoji (CC-BY 4.0, https://github.com/twitter/twemoji).
param(
    [string]$Path = (Join-Path ([Environment]::GetFolderPath("Desktop")) "duck.png")
)
$url = "https://raw.githubusercontent.com/twitter/twemoji/master/assets/72x72/1f986.png"
Invoke-WebRequest -Uri $url -OutFile $Path -UseBasicParsing
Write-Host "Saved the duck to $Path"
