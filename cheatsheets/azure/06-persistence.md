# 6. Persistence

Access that survives a password reset. In Entra ID that usually means a workload identity.

### Extra secret or certificate on an app
```bash
az ad app credential reset --id <APP_ID> --append --display-name "<NAME>"
az ad app credential reset --id <APP_ID> --append --cert @cert.pem
```
Certificates are less visible than secrets in most admin reviews.

**Detect:** [azure-entra/sigma/azure_app_credentials_added.yml](../../azure-entra/sigma/azure_app_credentials_added.yml). In the audit diff, a client secret shows as `KeyType=Password`, a certificate as `AsymmetricX509Cert`.

### Federated identity credential (no secret at all)
```bash
az ad app federated-credential create --id <APP_ID> --parameters fic.json
```
```json
{"name":"<NAME>","issuer":"<ISSUER_YOU_CONTROL>","subject":"<SUBJECT>","audiences":["api://AzureADTokenExchange"]}
```
Trusts tokens from an external issuer (for example a GitHub Actions workflow). No secret to find or rotate.

**Detect:** `AuditLogs` "Update application" with `FederatedIdentityCredentials` in modified properties. Review every issuer that is not your own CI.

### Add yourself as owner of an app
```bash
az ad app owner add --id <APP_ID> --owner-object-id <MY_OBJECT_ID>
```
Ownership lets you add secrets later, whenever you want.

**Detect:** `AuditLogs` "Add owner to application".

### Role assignment on a quiet scope
```bash
az role assignment create --assignee <PRINCIPAL_ID> --role Contributor --scope /subscriptions/<SUB>/resourceGroups/<RG>
```
A resource group nobody looks at is a good hiding place.

**Detect:** every role assignment outside PIM and IaC is worth a look. [azure-arm](../../azure-arm/)

### Runbook on a schedule or webhook
A runbook that runs as a managed identity on a schedule, or behind a webhook URL, is a backdoor that looks like automation.

**Detect:** new schedules, webhooks and runbook publishes in `AzureActivity` (`MICROSOFT.AUTOMATION/AUTOMATIONACCOUNTS/WEBHOOKS/WRITE`, `.../SCHEDULES/WRITE`, `.../RUNBOOKS/PUBLISH/ACTION`).

## Cleanup checklist for the blue team

When you find one of these, check for the others. Attackers rarely leave just one door.

- [ ] New secrets, certificates and federated credentials on all apps
- [ ] New owners on apps and service principals
- [ ] Role assignments (Entra and ARM) created in the incident window
- [ ] New runbooks, schedules, webhooks, Logic App triggers
- [ ] Conditional Access changes and new named locations
