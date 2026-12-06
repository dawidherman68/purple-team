# 3. Entra ID enumeration

Goal: who am I, what do I own, and which identity is one step above me.

> Entra ID reads are not in the audit log. Only `MicrosoftGraphActivityLogs` (if enabled) shows enumeration through Graph. Most tenants do not have it on.

## Who am I

```bash
az ad signed-in-user show
az ad signed-in-user list-owned-objects -o jsonc
```
**Owned objects are the first thing to check.** Owning an app or group is often a direct privilege escalation path.

```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/me/memberOf"
az rest --method get --uri "https://graph.microsoft.com/v1.0/me/licenseDetails"
```

### My directory roles, including scoped ones
```bash
MYID=$(az ad signed-in-user show --query id -o tsv)
az rest --method get --uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments?\$filter=principalId eq '$MYID'&\$expand=roleDefinition" \
  --query "value[].{role:roleDefinition.displayName,scope:directoryScopeId}" -o table
```
`directoryScopeId = /` is tenant wide. `/administrativeUnits/<ID>` means the role only works on that AU.

## Users and groups

```bash
az ad user list --query "[].{upn:userPrincipalName,id:id}" -o table
az ad group list --query "[].{name:displayName,id:id}" -o table
az ad group member list --group "<GROUP>" --query "[].userPrincipalName" -o tsv
az ad group owner list --group "<GROUP>" --query "[].userPrincipalName" -o tsv
az ad group show --group "<GROUP>" --query "{security:securityEnabled,mail:mailEnabled,types:groupTypes}"
```
`groupTypes` with `Unified` = Microsoft 365 group. `DynamicMembership` = rule based.

### Dynamic groups (membership rules you might satisfy)
```powershell
Get-MgGroup -Filter "groupTypes/any(c:c eq 'DynamicMembership')" -All | Select DisplayName, MembershipRule
```

## Directory roles and who holds them

```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/directoryRoles?\$expand=members" \
  --query "value[].{role:displayName,members:members[].userPrincipalName}" -o json
```

## Administrative Units

```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/directory/administrativeUnits"
az rest --method get --uri "https://graph.microsoft.com/v1.0/directory/administrativeUnits/<AU_ID>/members"
az rest --method get --uri "https://graph.microsoft.com/v1.0/directory/administrativeUnits/<AU_ID>/scopedRoleMembers"
```
A scoped admin can reset passwords for every user in the AU.

## Applications and service principals

```bash
az ad app list --query "[].{name:displayName,appId:appId,id:id}" -o table
az ad app owner list --id <APP_OBJECT_ID> --query "[].userPrincipalName" -o tsv
az ad app credential list --id <APP_ID>
az ad sp list --all --query "[].{name:displayName,appId:appId,id:id}" -o table
az ad sp owner list --id <SP_OBJECT_ID>
```

### What Graph permissions does a service principal hold
```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/servicePrincipals/<SP_OBJECT_ID>/appRoleAssignments" \
  --query "value[].appRoleId" -o tsv
az ad sp show --id 00000003-0000-0000-c000-000000000000 --query "appRoles[?id=='<ROLE_ID>'].value" -o tsv
```
Second command turns a role GUID into a name. Look for `RoleManagement.ReadWrite.Directory`, `AppRoleAssignment.ReadWrite.All`, `Application.ReadWrite.All`: each is close to Global Admin.

### What an app asks for (requiredResourceAccess)
```bash
az ad app show --id <APP_ID> --query requiredResourceAccess
```
`Role` = application permission, `Scope` = delegated. Resolve scopes with `oauth2PermissionScopes` instead of `appRoles`.

## Conditional Access and devices

```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies"
az rest --method get --uri "https://graph.microsoft.com/v1.0/devices"
```
CA policies need `Policy.Read.All`. Look for excluded users, apps and locations. That is where the gaps are.

## Microsoft 365 data

```bash
az rest --method get --uri "https://graph.microsoft.com/v1.0/me/drive/root/children"
az rest --method get --uri "https://graph.microsoft.com/v1.0/users/<USER_ID>/drive/root/children"
```
Second one needs `Files.Read.All` (often an app permission). Config files with secrets live here more often than you think.

**Detect:** app-only file downloads in the Unified Audit Log: [threat-hunting-azure/spl/h4_credential_files_downloaded_by_app.spl](../../threat-hunting-azure/spl/h4_credential_files_downloaded_by_app.spl)

## Bulk collection

```bash
roadrecon auth -u <UPN> -p <PASSWORD>
roadrecon gather
roadrecon gui
```
Everything in one local database with a browser UI.

```bash
./azurehound -u "<UPN>" -p "<PASSWORD>" list --tenant "<TENANT>" -o azurehound.json
```
Import into BloodHound and ask for paths to Global Admin.

**Detect:** bulk tools make thousands of Graph calls in minutes. With `MicrosoftGraphActivityLogs` on, count requests per user or app per 10 minutes and alert on spikes.
