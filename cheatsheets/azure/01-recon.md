# 1. Recon from the outside

No credentials yet. Most of this is invisible to the target, which is exactly why it is popular.

### Tenant ID from a domain
```bash
curl -s https://login.microsoftonline.com/<DOMAIN>/.well-known/openid-configuration | jq -r .issuer
```
The GUID in the issuer URL is the tenant ID.

### Managed or federated
```bash
curl -s "https://login.microsoftonline.com/getuserrealm.srf?login=user@<DOMAIN>&xml=1"
```
`NameSpaceType` Managed = cloud auth, Federated = ADFS or another IdP (different attack paths).

### Full outsider recon
```powershell
Invoke-AADIntReconAsOutsider -DomainName <DOMAIN> | Format-Table
```
Tenant name, ID, all verified domains, SSO and auth details.

### User enumeration
```powershell
Invoke-AADIntUserEnumerationAsOutsider -UserName "user@<DOMAIN>"
Get-Content users.txt | Invoke-AADIntUserEnumerationAsOutsider
```
Checks which accounts exist.

### Azure services by name
```powershell
Invoke-EnumerateAzureSubDomains -Base <COMPANY>
Invoke-EnumerateAzureBlobs -Base <COMPANY>
```
Finds `*.blob.core.windows.net`, `*.azurewebsites.net`, `*.vault.azure.net` and public blob containers.

**Detect:** almost nothing on your side for recon. What you can see is the next step: password spraying shows up in `SigninLogs` as many `50126` (bad password) or `50053` (locked) results across users from one IP. Public blob access shows in `StorageBlobLogs` as `AuthenticationType = Anonymous`.

### Password spray (only with written permission)
Use a tool with low and slow settings, one password across many users.

**Detect:** `SigninLogs` failures, many users, one IP or ASN, short window. Smart lockout helps, so plan the spray around it.
