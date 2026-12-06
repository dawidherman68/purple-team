# 4. Azure Resource Manager enumeration

Goal: which subscriptions, which roles, which resources hold secrets or run code.

> ARM **reads** (`list`, `show`, `GET`) are never in the Activity Log. Only writes and actions are. Recon here is invisible.

## Subscriptions and roles

```bash
az account list --all -o table
az role assignment list --assignee <PRINCIPAL_ID> --all --query "[].{role:roleDefinitionName,scope:scope}" -o table
az role definition list --name "<ROLE>" --query "[].permissions"
```
Custom roles matter most. Read their `actions` and look for `*/write`, `roleAssignments/write`, `runCommand/action`, `listKeys/action`.

### What exactly can I do on one resource
```bash
az rest --method get --uri "https://management.azure.com/<RESOURCE_ID>/providers/Microsoft.Authorization/permissions?api-version=2022-04-01"
```

## Resources

```bash
az resource list --query "[].{name:name,type:type,rg:resourceGroup}" -o table
```

### Deployment history (secrets in parameters)
```bash
az deployment group list -g <RG> -o table
az deployment group show -g <RG> -n <DEPLOYMENT> --query properties.parameters
```
Old deployments often keep passwords passed as plain parameters.

## Key Vault

```bash
az keyvault list -o table
az keyvault secret list --vault-name <KV> -o table
az keyvault secret show --vault-name <KV> --name <SECRET> --query value -o tsv
```
Listing the vault is control plane. Reading the secret is data plane and needs its own role or access policy.

**Detect:** `AzureDiagnostics` (Key Vault) `OperationName = SecretGet`, with diagnostic settings on. Alert on a new caller per vault.

## Storage

```bash
az storage account list --query "[].{name:name,rg:resourceGroup}" -o table
az storage container list --account-name <SA> --auth-mode login -o table
az storage blob list --account-name <SA> -c <CONTAINER> --auth-mode login -o table
az storage blob download --account-name <SA> -c <CONTAINER> -n <BLOB> -f out.bin --auth-mode login
az storage account keys list -n <SA>
```
`--auth-mode login` uses your token (needs a Storage Blob Data role). `keys list` needs a control plane role like Contributor and gives full access.

**Detect:** `listKeys` is an action, so it is logged: `MICROSOFT.STORAGE/STORAGEACCOUNTS/LISTKEYS/ACTION` in `AzureActivity`. Blob reads with a stolen token: [azure-entra/sigma/azure_blob_oauth_cli_client.yml](../../azure-entra/sigma/azure_blob_oauth_cli_client.yml)

## Virtual machines

```bash
az vm list -o table
az vm list-ip-addresses -o table
az vm identity show -g <RG> -n <VM>
```
A VM with a managed identity is a token you can steal once you get code execution on it.

## App Services and Functions

```bash
az webapp list --query "[].{name:name,rg:resourceGroup,host:defaultHostName}" -o table
az webapp config appsettings list -g <RG> -n <APP>
az webapp config connection-string list -g <RG> -n <APP>
```
App settings are a classic place for secrets.

## Automation Accounts

```bash
az automation account list -o table
az automation runbook list --automation-account-name <AA> -g <RG> -o table
az rest --method get --uri "https://management.azure.com/subscriptions/<SUB>/resourceGroups/<RG>/providers/Microsoft.Automation/automationAccounts/<AA>/runbooks/<RUNBOOK>/content?api-version=2023-11-01"
az rest --method get --uri "https://management.azure.com/subscriptions/<SUB>/resourceGroups/<RG>/providers/Microsoft.Automation/automationAccounts/<AA>/variables?api-version=2023-11-01"
```
Read the runbook source. Look for what it accepts as input and which identity it runs as.

## Logic Apps

```bash
az logic workflow list -o table
az rest --method get --uri "https://management.azure.com/subscriptions/<SUB>/resourceGroups/<RG>/providers/Microsoft.Logic/workflows/<LA>/triggers?api-version=2016-06-01"
az rest --method get --uri "https://management.azure.com/subscriptions/<SUB>/resourceGroups/<RG>/providers/Microsoft.Logic/workflows/<LA>?api-version=2019-05-01" --query "{identity:identity, definition:properties.definition}"
```
Trigger names, the managed identity, and what the workflow does with the request body.
