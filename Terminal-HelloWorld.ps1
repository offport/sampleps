# Opens a new PowerShell terminal window that prints "Hello, World!" and stays open.
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Write-Host 'Hello, World!'"
