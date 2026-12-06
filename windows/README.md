# Windows

| Rule | What it catches | MITRE | SPL |
|---|---|---|---|
| [RDP settings modified via command line](sigma/rdp_security_settings_modified_via_cmdline.yml) | reg.exe or PowerShell enabling RDP, disabling NLA or lowering the RDP security layer | T1021.001, T1112 | [spl](spl/rdp_security_settings_modified_via_cmdline.spl) |

Tip: pair it with a registry event rule on the same keys (`fDenyTSConnections`, `UserAuthentication`, `SecurityLayer`) to also catch changes made without a command line, for example through WMI or the remote registry service.
