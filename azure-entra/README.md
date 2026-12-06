# Azure and Entra ID: 5 attacks and how to detect them

Article: [link]

| # | Attack | MITRE | Sigma | KQL | SPL |
|---|---|---|---|---|---|
| 1 | Device code phishing | T1566, T1528 | [yml](sigma/azure_signin_device_code_flow.yml) | [kql](kql/01_device_code_signin.kql) | [spl](spl/01_device_code_signin.spl) |
| 2 | Secret added to an app you own | T1098.001 | [yml](sigma/azure_app_credentials_added.yml) | [kql](kql/02_app_credentials_added.kql) | [spl](spl/02_app_credentials_added.spl) |
| 3 | Dangerous role and app role grants | T1098.003 | [yml](sigma/azure_role_or_app_role_assigned.yml) | [kql](kql/03_role_and_app_role_grants.kql) | [spl](spl/03_role_and_app_role_grants.spl) |
| 4 | PIM activation outside the pattern | T1078.004 | [yml](sigma/azure_pim_activation.yml) | [kql](kql/04_pim_activation_off_hours.kql) | [spl](spl/04_pim_activation_off_hours.spl) |
| 5 | Managed identity token used outside Azure | T1528, T1550.001 | [yml](sigma/azure_blob_oauth_cli_client.yml) | [kql](kql/05_mi_token_outside_azure.kql) | [spl](spl/05_mi_token_outside_azure.spl) |

Bonus: [kql/05b_runbook_token_in_output.kql](kql/05b_runbook_token_in_output.kql) finds token-like output in Automation runbook job streams.

Also: [kql/05c_mi_token_replay_graph.kql](kql/05c_mi_token_replay_graph.kql) applies the same per-identity baseline to Microsoft Graph (`MicrosoftGraphActivityLogs`).

## The attacks in one line each

1. **Device code phishing.** The device code flow gives tokens to whoever started it, not to whoever approved it. The victim passes MFA for the attacker.
2. **Secret added to an owned app.** App owners can add credentials. If the app has strong Graph permissions, owning it is a privilege escalation path.
3. **Role and app role grants.** Some Graph app permissions (`RoleManagement.ReadWrite.Directory`, `AppRoleAssignment.ReadWrite.All`) are as strong as Global Admin. Roles scoped to an Administrative Unit still allow password resets.
4. **PIM activation.** PIM removes standing access, but a stolen eligible account can activate the role too.
5. **Managed identity token replayed.** Code running as a managed identity (for example a runbook) can print its token. The token works from anywhere until it expires. Managed identities are predictable, so the rule baselines each identity's caller IP and user agent and alerts on a new combination. That catches replay from a home IP and from an attacker's own Azure VM, which an "outside Azure IP ranges" check would miss.

## Logging you need (mostly off by default)

| Signal | Sentinel table | Turn on in |
|---|---|---|
| User sign-ins | `SigninLogs`, `AADNonInteractiveUserSignInLogs` | Entra ID diagnostic settings |
| Directory changes | `AuditLogs` | Entra ID diagnostic settings |
| Managed identity sign-ins | `AADManagedIdentitySignInLogs` | Entra ID diagnostic settings |
| Runbook jobs | `AzureDiagnostics` (JobLogs, JobStreams) | Automation Account diagnostic setting |
| Blob access | `StorageBlobLogs` | Storage account diagnostic setting (blob) |

## Prevention beats detection

- Block device code flow with Conditional Access for everyone who does not need it.
- Review app owners. Prefer certificates or federated credentials over client secrets.
- Keep role assignments inside PIM, with MFA and approval for high roles.
- Put storage behind a firewall or private endpoint. A stolen token from outside is then refused.

## Before you use these

- Field names depend on collection mode (legacy `AzureDiagnostics` vs resource-specific tables) and on how logs reach Splunk. Check with `getschema` (KQL) or `fieldsummary` (SPL).
- Sigma field names for Azure differ between backends. Check SigmaHQ `rules/cloud/azure/` for an existing rule before you ship your own.
- `StorageBlobLogs` is not in the SigmaHQ taxonomy, so rule 5 uses a custom logsource.
