# WinGet Configure: benign attack telemetry

A WinGet Configuration file that makes a Windows host look compromised, without doing anything harmful. I use it in purple team sessions to check that EDR and SIEM rules fire, and to show the team what the telemetry looks like.

It also shows a technique worth detecting on its own: `winget configure` runs PowerShell DSC code from a YAML file, which can be pulled from a URL.

## What it does

| # | Action | What you should see |
|---|---|---|
| 1 | Starts `notepad.exe` | Visible process from an unusual parent |
| 2 | `curl.exe` (or `Invoke-WebRequest`) to google.com | Outbound HTTP from a script |
| 3 | `rundll32.exe url.dll,FileProtocolHandler <url>` | LOLBin proxy execution |
| 4 | `powershell.exe -EncodedCommand` (runs `whoami`) | Encoded PowerShell |
| 5 | `HKCU\...\Run` value `WingetDemo` | Registry Run key persistence |
| 6 | Scheduled task `WingetDemoLogon` at logon | Scheduled task persistence |
| 7 | `C:\Sample\lsass.dmp` with 64 KB of random bytes | File named like an LSASS dump (fake, no LSASS access) |

Everything lands in `C:\Sample`. Nothing touches LSASS or credentials.

## Run it

Lab or test VM only. Tell your SOC before you run it, or it becomes a real incident.

```powershell
# from a local file
winget configure -f .\config.yaml --accept-configuration-agreements

# or straight from a URL (this is the part worth detecting)
curl.exe -o $env:TEMP\config.yaml https://raw.githubusercontent.com/dawidherman68/purple-team/main/simulations/winget-configure-benign-telemetry/config.yaml
winget configure -f $env:TEMP\config.yaml --accept-configuration-agreements
```

## Clean up

```powershell
.\cleanup.ps1
```

## Ideas to detect

- `winget.exe` with `configure` in the command line, especially with a file from `%TEMP%` or Downloads.
- Child processes of the WinGet configuration host process (`powershell.exe`, `rundll32.exe`, `curl.exe`). Check the real parent process name in your EDR first, it can differ between WinGet versions.
- The individual steps above: each one maps to existing Sigma rules in SigmaHQ (encoded PowerShell, Run key, scheduled task, rundll32 url.dll).

## MITRE ATT&CK

T1059.001, T1218.011, T1547.001, T1053.005, T1105, T1003.001 (simulated artifact only)
