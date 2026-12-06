# Threat hunting in Azure: six hunts every SOC should run

Article: [How I approached CAz-TH: six hunts every Azure SOC should run](link)

Independent hypothesis driven hunts (PEAK: Prepare, Execute, Act with Knowledge). Run them on their own, in any order.

```
hypothesis  ──►  ATT&CK technique  ──►  data source  ──►  query  ──►  confirmed / refuted
```

## Hunts

| # | Hypothesis | MITRE | Queries |
|---|---|---|---|
| H1 | Endpoint credential theft that leads to the cloud (PRT from LSASS) | T1069.001, T1003.001, T1528 | [spl](spl/h1_local_recon_then_lsass_access.spl), [s1ql](s1ql/h1_sekurlsa_cmdline.s1ql), [s1ql](s1ql/h1_lsass_handle_non_allowlisted.s1ql) |
| H2 | Stolen PRT replayed: MFA satisfied by a token claim | T1550.001 | [spl](spl/h2_mfa_satisfied_by_token_claim.spl) |
| H3 | Persistence that survives a password reset: new app key used within 15 min | T1098.001, T1078.004 | [spl](spl/h3_new_app_key_used_within_15min.spl), Sigma in [azure-entra](../azure-entra/sigma/azure_app_credentials_added.yml) |
| H4 | App identity collecting mail and files | T1114.002, T1530, T1552.001 | [spl](spl/h4_app_only_mailbox_access.spl), [spl](spl/h4_credential_files_downloaded_by_app.spl) |
| H5 | RBAC abused to create compute by hand | T1578.002, T1496.001 | [sigma](sigma/azure_portal_vm_deployment.yml), [spl](spl/h5_portal_vm_deployment.spl) |
| H6 | Short-lived VMs | T1578.003 | [spl](spl/h6_short_lived_vm.spl) |

If you build only one, build **H3**. It sits where "compromised user" turns into "persistence that survives a password reset".

H6 and H3 correlate several events, which Sigma cannot express well, so they live in SPL only.

## Logging you need

- **Endpoint:** Sysmon or EDR. Audit policy for *User Account Management* and *Security Group Management* (4798 and 4799 are off by default).
- **Entra ID:** diagnostic settings for `AuditLogs`, `SignInLogs`, `NonInteractiveUserSignInLogs`, `ServicePrincipalSignInLogs`.
- **Microsoft 365:** Unified Audit Log with `MailItemsAccessed` (Audit Premium).
- **Azure:** subscription Activity Log, keeping `identity.authorization.evidence` and `properties.responseBody`.

## Splunk tips that save hours

- If JSON sits inside `_raw` with broken quoting, normalize first: `| rex mode=sed field=_raw "s/\"{2,}/\"/g"`.
- Clicking an event timestamp can pin the time picker to a tiny window. Use `earliest=0 latest=now`.
- `_time` can be ingestion time. Trust the event's own time field.
- `fillnull` before `stats ... by`, or events with empty fields silently disappear.
