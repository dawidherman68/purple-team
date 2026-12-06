# Azure and Entra ID pentest cheat sheet, with the blue side

A cheat sheet for Azure red team labs and certs (AzRTS, CARTP, MCRTP and similar), ordered by attack phase.

What makes it different: **every technique comes with a "Detect" line** that says what the defender sees (log, operation name) and links to a rule in this repo when there is one. Learn the attack, then write the detection.

> For authorized testing and labs only. Commands use placeholders like `<TENANT>`, `<APP_ID>`, `<RG>`.

## Phases

| # | Phase | File |
|---|---|---|
| 0 | Setup and tooling | [00-setup.md](00-setup.md) |
| 1 | Recon from the outside | [01-recon.md](01-recon.md) |
| 2 | Authentication and tokens | [02-auth-and-tokens.md](02-auth-and-tokens.md) |
| 3 | Entra ID enumeration | [03-enum-entra.md](03-enum-entra.md) |
| 4 | Azure Resource Manager enumeration | [04-enum-arm.md](04-enum-arm.md) |
| 5 | Privilege escalation | [05-privesc.md](05-privesc.md) |
| 6 | Persistence | [06-persistence.md](06-persistence.md) |

## How to read it

```
### Technique name
command
One line on what it does.
Detect: log source | operation | link to rule
```

## Mindset in three lines

1. **The identity is the address.** No VPN, no IP to scan. You attack what an identity can do.
2. **Ownership is privilege.** Owner of an app, editor of a runbook, admin of an Administrative Unit: all admins in disguise.
3. **Control plane vs data plane.** A role that manages a resource does not always read its data, and the other way round.

## Notes

- The `AzureAD` and `MSOnline` PowerShell modules are retired. Use Azure CLI, Az PowerShell and Microsoft Graph PowerShell (or raw Graph REST).
- Recent Az PowerShell versions return the `Get-AzAccessToken` token as a SecureString. In PowerShell 7 convert it with `ConvertFrom-SecureString -AsPlainText`.
- Inspired by [sabrinalupsan/pentesting-azure-ad](https://github.com/sabrinalupsan/pentesting-azure-ad), rebuilt by phase with current tooling and the detection side.
