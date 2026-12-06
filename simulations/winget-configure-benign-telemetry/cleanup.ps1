# Removes everything created by config.yaml
$ErrorActionPreference = 'SilentlyContinue'

Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'WingetDemo'
Unregister-ScheduledTask -TaskName 'WingetDemoLogon' -Confirm:$false
Remove-Item -Path 'C:\Sample' -Recurse -Force

Write-Host 'Cleanup done: Run key, scheduled task and C:\Sample removed. Close the demo Notepad window yourself.'
